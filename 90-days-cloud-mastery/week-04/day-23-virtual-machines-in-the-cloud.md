# How Do Virtual Machines Work in the Cloud?

> **Day:** 23 of 90 · **Time:** 90 minutes · **Level:** Beginner
> **Previous:** [Day 22](day-22-creating-cloud-accounts-safely.md) · **Next:** [Day 24: Cloud Storage](day-24-cloud-storage.md)
>
> **Cost warning:** this lab creates one small virtual machine. Small instance types may be covered by your provider's free tier or credits. Outside them, a small VM costs a few cents per hour. Follow the cleanup steps at the end the same day.

## Learning Objectives

After this lesson you will be able to:

- Name the parts of a cloud VM: image, instance type, disk, network, key, firewall.
- Launch a small Linux VM on AWS (with Google Cloud and Azure equivalents).
- Connect with SSH and install a web server.
- Delete everything you created.

## 1. Simple Explanation

A cloud VM is a virtual machine (Day 14) running in the provider's data centre. AWS calls it an **EC2 instance**. Google Cloud calls it a **Compute Engine instance**. Azure calls it a **virtual machine**.

You choose its size, its operating system and its network. You get root access. Everything inside it is your responsibility (Day 21).

## 2. Real-Life Example

Renting a car: you choose the model (instance type), it comes with an engine already installed (the image), you get the key (SSH key), and you return it when done (terminate). While you have it, fuel and parking are your problem (patching and security).

## 3. Why Do We Need It?

VMs are the most flexible compute option. Use them when you need:

- Full control of the operating system.
- Software that does not fit PaaS or containers.
- Long-running processes, special drivers or GPUs.

Many managed services also run on VMs behind the scenes. Understanding VMs helps you understand the rest.

## 4. How Does It Work?

```mermaid
flowchart LR
    You -->|SSH port 22, your IP only| FW[Security group / firewall rule]
    You -->|HTTP port 80| FW
    FW --> VM[VM: Ubuntu, t3.micro]
    VM --- D[(Boot disk 8 GB)]
    VM --- IP[Public IP]
    subgraph VPC[Default network in one region and zone]
        FW
        VM
        D
    end
```

When you launch a VM you choose:

1. **Region and zone** (Day 19).
2. **Image:** the operating system, such as Ubuntu 24.04 LTS.
3. **Instance type:** CPU and RAM (Day 1).
4. **Key pair:** your SSH public key (Day 13).
5. **Network:** which VPC and subnet, and whether it gets a public IP (Day 7).
6. **Firewall rules:** which ports are open, and to whom (Day 10).
7. **Disk:** size and type.
8. **User data / startup script** (optional): a script that runs at first boot (Day 15).

## 5. Important Components

| Concept | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| VM | EC2 instance | Compute Engine instance | Virtual machine |
| Size | Instance type, e.g. `t3.micro` | Machine type, e.g. `e2-micro` | VM size, e.g. `Standard_B1s` |
| OS template | AMI (Amazon Machine Image) | Image | Image |
| Firewall | Security group | VPC firewall rule | Network security group (NSG) |
| Disk | EBS volume | Persistent Disk | Managed disk |
| Startup script | User data | Startup script | Custom data |
| Default Ubuntu user | `ubuntu` | Your username, via gcloud | The admin user you choose |

| Term | Meaning in plain English |
| --- | --- |
| Stop | Turn off. Disk is kept and billed. Compute billing stops. |
| Terminate / delete | Destroy the VM. The boot disk is usually deleted too (check the setting). |
| Burstable instance | A small, cheap type that can use extra CPU for short bursts using credits. `t3`, `e2-micro` and `B` series are examples. |
| Instance metadata | Information the VM can read about itself from a special internal address. |

## 6. Technical Explanation

- **Security groups are stateful**: if inbound traffic is allowed, its reply is allowed out automatically.
- **Public IPs** can change when a VM stops and starts, unless you reserve a static address (which costs money when unused).
- **Instance metadata** is available at `169.254.169.254`. On AWS, require **IMDSv2** (token-based), which protects against some attacks. New AWS launches often default to it; check.
- **Images are regional.** An AMI ID in one region does not exist in another.
- Instead of SSH, AWS **Systems Manager Session Manager**, Google Cloud **IAP** and **Azure Bastion** give shell access without opening port 22.

## 7. Practical Example

A developer needs a test server for a week to try an image-processing tool. They launch a small Ubuntu VM with a user-data script that installs the tool, allow SSH only from their IP, and set a calendar reminder to terminate it on Friday. The total cost is small and predictable. Without the reminder, it might run for months.

## 8. Commands and Code

> Untested in the reference environment: needs a cloud account and creates a billable resource. Commands follow the official AWS CLI reference. Replace every `<placeholder>`.

### AWS CLI

```bash
REGION=ap-south-1
MYIP=$(curl -s https://checkip.amazonaws.com)/32

# 1. Import your SSH public key (from Day 13)
aws ec2 import-key-pair --region $REGION --key-name cm-key \
  --public-key-material fileb://~/.ssh/id_ed25519.pub

# 2. Create a security group in the default VPC, allowing SSH from your IP and HTTP from anywhere
SG=$(aws ec2 create-security-group --region $REGION --group-name cm-web-sg \
  --description "Cloud Mastery Day 23" --query GroupId --output text)
aws ec2 authorize-security-group-ingress --region $REGION --group-id $SG --protocol tcp --port 22 --cidr $MYIP
aws ec2 authorize-security-group-ingress --region $REGION --group-id $SG --protocol tcp --port 80 --cidr 0.0.0.0/0

# 3. Find the latest Ubuntu 24.04 image, using Canonical's public parameter
AMI=$(aws ssm get-parameter --region $REGION \
  --name /aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
  --query Parameter.Value --output text)

# 4. Launch a small instance that installs nginx at first boot
cat > user-data.sh <<'EOF'
#!/bin/bash
apt-get update -y
apt-get install -y nginx
echo "<h1>Hello from my first cloud VM</h1>" > /var/www/html/index.html
EOF

ID=$(aws ec2 run-instances --region $REGION --image-id $AMI --instance-type t3.micro \
  --key-name cm-key --security-group-ids $SG --user-data file://user-data.sh \
  --metadata-options HttpTokens=required \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=project,Value=cloud-mastery}]' \
  --query 'Instances[0].InstanceId' --output text)

aws ec2 wait instance-running --region $REGION --instance-ids $ID
IP=$(aws ec2 describe-instances --region $REGION --instance-ids $ID \
  --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
echo "Instance $ID at $IP"

# 5. Test (allow a minute or two for user data to finish)
curl http://$IP
ssh ubuntu@$IP "uptime && systemctl is-active nginx"
```

### Google Cloud and Azure equivalents

```bash
# Google Cloud
gcloud compute instances create cm-vm --zone=asia-south1-a --machine-type=e2-micro \
  --image-family=ubuntu-2404-lts-amd64 --image-project=ubuntu-os-cloud \
  --metadata-from-file=startup-script=user-data.sh --tags=http-server
gcloud compute firewall-rules create cm-allow-http --allow=tcp:80 --target-tags=http-server

# Azure
az group create --name cm-rg --location centralindia
az vm create --resource-group cm-rg --name cm-vm --image Ubuntu2404 --size Standard_B1s \
  --admin-username azureuser --ssh-key-values ~/.ssh/id_ed25519.pub --custom-data user-data.sh
az vm open-port --resource-group cm-rg --name cm-vm --port 80
```

## 9. Expected Output

```text
Instance i-0abc123example at 203.0.113.25
<h1>Hello from my first cloud VM</h1>
 10:15:02 up 3 min,  0 users,  load average: 0.08, 0.10, 0.04
active
```

Your instance ID and IP will differ. If `curl` fails at first, wait a minute: the user-data script may still be installing nginx.

## 10. Real-World Application

- Teams rarely launch VMs by hand in production. They use Terraform (Day 34) or auto scaling groups (Day 79). The parts are the same as today.
- Startup scripts and images ("golden images") make every new VM identical.

## 11. Common Mistakes

- **SSH open to `0.0.0.0/0`.** Use your IP (`/32`) as above.
- **Forgetting the region** in commands, then not finding resources.
- **Stopping instead of terminating** at the end of a lab.
- **Wrong username.** Ubuntu AMIs use `ubuntu`.
- **Testing before user data finishes.** Check `/var/log/cloud-init-output.log` on the VM.

## 12. Security and Best Practices

- Allow SSH only from your IP, or use Session Manager, IAP or Bastion.
- Require IMDSv2 on AWS (`HttpTokens=required`).
- Patch the VM: `sudo apt update && sudo apt upgrade`.
- Tag every resource with a project name, so you can find it during cleanup.
- This lab is educational. A production web server needs HTTPS, a load balancer and no direct SSH.

## 13. Hands-on Exercise

1. Launch the VM and view the page in your browser.
2. SSH in and run the Day 15 health-check script on it.
3. Change the page text, reload the browser.
4. Clean up, then confirm in the console that nothing remains.

## Cleanup

```bash
# AWS
aws ec2 terminate-instances --region $REGION --instance-ids $ID
aws ec2 wait instance-terminated --region $REGION --instance-ids $ID
aws ec2 delete-security-group --region $REGION --group-id $SG
aws ec2 delete-key-pair --region $REGION --key-name cm-key

# Google Cloud
gcloud compute instances delete cm-vm --zone=asia-south1-a --quiet
gcloud compute firewall-rules delete cm-allow-http --quiet

# Azure: deleting the resource group deletes everything inside it
az group delete --name cm-rg --yes
```

Then open the console's VM and disk pages in the region you used and confirm they are empty.

## 14. Knowledge Check

1. Name five choices you make when launching a VM.
2. What is the AWS name for a VM image?
3. Why allow SSH only from your own IP?
4. What is the difference between stopping and terminating?
5. What does user data do?

<details>
<summary>Answers</summary>

1. Any five of: region/zone, image, instance type, key pair, network/subnet, public IP, firewall rules, disk, user data.
2. AMI (Amazon Machine Image).
3. Bots constantly try to log in to SSH on every public IP. Limiting the source blocks them.
4. Stopping turns the VM off and keeps its disk (still billed). Terminating destroys it.
5. It runs a script at first boot, for example to install software.

</details>

## 15. Summary

- A cloud VM = image + instance type + disk + network + firewall + key.
- Lock SSH to your IP, require IMDSv2 and tag everything.
- User data automates setup at first boot.
- Terminate and delete everything when you finish.

## 16. Further Learning

- [Amazon EC2 user guide](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/concepts.html)
- [Compute Engine: Create a VM](https://cloud.google.com/compute/docs/instances/create-start-instance)
- [Azure: Create a Linux VM with the CLI](https://learn.microsoft.com/azure/virtual-machines/linux/quick-create-cli)
- Next: [Day 24: Cloud Storage](day-24-cloud-storage.md)

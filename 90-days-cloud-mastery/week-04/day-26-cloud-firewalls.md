# How Do Firewalls Work in the Cloud?

> **Day:** 26 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner to Intermediate
> **Previous:** [Day 25](day-25-cloud-networking-vpcs.md) · **Next:** [Day 27: Cloud IAM](day-27-cloud-iam.md)
>
> **Cost warning:** security groups and firewall rules are free. The optional test uses the Day 23 VM, which is billed while it runs.

## Learning Objectives

After this lesson you will be able to:

- Explain what a firewall rule contains.
- Compare AWS security groups and network ACLs, Google Cloud firewall rules and Azure NSGs.
- Explain stateful and stateless filtering.
- Design rules for a three-tier application using least privilege.

## 1. Simple Explanation

A **firewall** decides which network traffic is allowed in and out, using rules. Each rule says: from **where**, to **which port**, using **which protocol**, **allow** or **deny**.

In the cloud, firewalls are not boxes you buy. They are settings you attach to VMs, network cards or subnets.

## 2. Real-Life Example

A firewall is a security guard at a building entrance with a list:

- "Visitors for the shop on floor 1 (port 443): let anyone in."
- "Staff entrance (port 22): only people with an office badge (your IP range)."
- "Store room (database port 5432): only staff from floor 2 (the app servers)."

Anyone not on the list is turned away.

## 3. Why Do We Need It?

- Every public IP is scanned by bots within minutes of being created.
- A private subnet (Day 25) limits routes, but firewalls decide exactly which services may talk.
- Firewalls are your main defence against "open port" mistakes (Day 10).

## 4. How Does It Work?

```mermaid
flowchart LR
    I((Internet)) -->|"443 from 0.0.0.0/0"| LB[Load balancer<br/>sg-lb]
    LB -->|"8080 from sg-lb only"| APP[App servers<br/>sg-app]
    APP -->|"5432 from sg-app only"| DB[(Database<br/>sg-db)]
    ADMIN[Admin office IP] -.->|"22 from 198.51.100.0/24"| APP
```

1. A packet arrives at a resource.
2. The firewall checks the rules attached to that resource.
3. If a rule allows it, the packet passes. If no rule matches, the default applies (inbound is denied by default on security groups).
4. **Stateful** firewalls remember allowed connections and let replies back automatically.

A powerful idea: rules can refer to **other security groups** (or tags, or service accounts) instead of IP addresses. "Allow 5432 from anything in `sg-app`" keeps working when app servers come and go.

## 5. Important Components

| Feature | AWS security group | AWS network ACL | Google Cloud firewall rule | Azure NSG |
| --- | --- | --- | --- | --- |
| Attached to | Network interface (instance) | Subnet | VPC, targeted by tags or service accounts | Subnet or network interface |
| Stateful | Yes | No | Yes | Yes |
| Allow and deny | Allow only | Allow and deny | Allow and deny | Allow and deny |
| Rule order | All rules checked | Numbered, lowest first | Priority number | Priority number |

| Term | Meaning in plain English |
| --- | --- |
| Inbound / ingress | Traffic coming into the resource. |
| Outbound / egress | Traffic leaving the resource. |
| Stateful | Replies to allowed traffic are allowed automatically. |
| Stateless | Replies must be allowed by a separate rule. |
| Source | Where traffic comes from: a CIDR range, a security group, a tag. |
| Default deny | Anything not explicitly allowed is blocked. |

## 6. Technical Explanation

- **AWS security groups** default to: deny all inbound, allow all outbound. Many teams also restrict outbound.
- **Network ACLs** are stateless, so they need rules for return traffic on high (ephemeral) ports. Most teams leave them at the default and use security groups.
- **Google Cloud** has implied rules: deny all ingress and allow all egress, at the lowest priority. Default networks also come with pre-made rules that allow SSH, RDP and ICMP from anywhere; remove them on real projects.
- **Azure NSGs** include default rules allowing traffic inside the VNet and from Azure load balancers.
- **Layers:** a packet may pass a network ACL (subnet) and then a security group (instance). Both must allow it.

## 7. Practical Example

Rules for the online shop from Day 25:

| Group | Inbound rule | Source | Why |
| --- | --- | --- | --- |
| `sg-lb` | TCP 443 | `0.0.0.0/0` | Customers use HTTPS |
| `sg-lb` | TCP 80 | `0.0.0.0/0` | Redirect HTTP to HTTPS |
| `sg-app` | TCP 8080 | `sg-lb` | Only the load balancer reaches the app |
| `sg-db` | TCP 5432 | `sg-app` | Only the app reaches the database |

No rule allows SSH. Admins use Session Manager (Day 23). Nothing but the load balancer faces the internet.

## 8. Commands and Code

> Untested in the reference environment: needs an AWS account. Security groups are free. Commands follow the AWS CLI reference.

```bash
REGION=ap-south-1
VPC=<your-vpc-id>      # the default VPC or the Day 25 VPC

LB=$(aws ec2 create-security-group --region $REGION --vpc-id $VPC --group-name cm-sg-lb \
  --description "load balancer" --query GroupId --output text)
APP=$(aws ec2 create-security-group --region $REGION --vpc-id $VPC --group-name cm-sg-app \
  --description "app servers" --query GroupId --output text)
DB=$(aws ec2 create-security-group --region $REGION --vpc-id $VPC --group-name cm-sg-db \
  --description "database" --query GroupId --output text)

aws ec2 authorize-security-group-ingress --region $REGION --group-id $LB  --protocol tcp --port 443  --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --region $REGION --group-id $APP --protocol tcp --port 8080 --source-group $LB
aws ec2 authorize-security-group-ingress --region $REGION --group-id $DB  --protocol tcp --port 5432 --source-group $APP

# Review
aws ec2 describe-security-groups --region $REGION --group-ids $LB $APP $DB \
  --query "SecurityGroups[].[GroupName,IpPermissions[0].FromPort,IpPermissions[0].IpRanges[0].CidrIp,IpPermissions[0].UserIdGroupPairs[0].GroupId]" \
  --output table
```

Find risky rules: any group open to the world on SSH or RDP.

```bash
aws ec2 describe-security-groups --region $REGION \
  --filters Name=ip-permission.cidr,Values=0.0.0.0/0 \
  --query "SecurityGroups[?IpPermissions[?FromPort==\`22\` || FromPort==\`3389\`]].[GroupId,GroupName]" \
  --output table
```

Test a rule from your own machine using Day 10's tool (tested on Ubuntu 22.04):

```bash
nc -zv -w 3 <vm-public-ip> 22     # allowed from your IP: "succeeded"
nc -zv -w 3 <vm-public-ip> 5432   # not allowed: times out
```

## 9. Expected Output

```text
-----------------------------------------------------------
|                 DescribeSecurityGroups                  |
+-----------+-------+------------+------------------------+
|  cm-sg-lb |  443  |  0.0.0.0/0 |  None                  |
|  cm-sg-app|  8080 |  None      |  sg-0lbexample         |
|  cm-sg-db |  5432 |  None      |  sg-0appexample        |
+-----------+-------+------------+------------------------+
```

The risky-rule query should print an empty table. Any row is a group to fix.

A blocked port shows a **timeout** (Day 10), because security groups silently drop traffic.

## 10. Real-World Application

- Security reviews start by listing rules open to `0.0.0.0/0`.
- Infrastructure as Code keeps firewall rules in Git, so every change is reviewed (Day 31).
- Cloud security tools alert on new rules that open sensitive ports.

## 11. Common Mistakes

- **Opening SSH, RDP or database ports to the world** "temporarily".
- **Using IP ranges where group references work better.** Server IPs change. Group membership follows them.
- **Editing network ACLs without return-traffic rules.**
- **Leaving Google Cloud's default-allow rules** on the `default` network.

## 12. Security and Best Practices

- Least privilege for networks: only needed ports, only from needed sources.
- Prefer group-to-group rules inside the VPC.
- Restrict outbound traffic for sensitive tiers, such as databases.
- Review rules regularly and remove unused groups.
- Firewalls are one layer. Keep patching, IAM and encryption too.

## 13. Hands-on Exercise

1. Write the rule table for a blog with a web server, a cache (Redis, port 6379) and a database (MySQL, port 3306).
2. Create the three AWS groups above, then run the risky-rule query.
3. With the Day 23 VM, prove that a port you did not open times out.
4. Clean up.

## Cleanup

```bash
aws ec2 delete-security-group --region $REGION --group-id $DB
aws ec2 delete-security-group --region $REGION --group-id $APP
aws ec2 delete-security-group --region $REGION --group-id $LB
```

Delete in this order: a group cannot be deleted while another group's rule refers to it.

## 14. Knowledge Check

1. What does "stateful" mean for a firewall?
2. What is the default inbound behaviour of an AWS security group?
3. Why refer to a security group instead of an IP range?
4. What is the difference between a security group and a network ACL on AWS?
5. A port test times out. What is the likely cause?

<details>
<summary>Answers</summary>

1. Replies to allowed traffic are allowed back automatically.
2. Deny all inbound.
3. Server IPs change as servers are replaced. Group membership follows the servers.
4. Security groups are stateful, attach to instances and only allow. Network ACLs are stateless, attach to subnets and can allow or deny.
5. A firewall silently dropped the traffic.

</details>

## 15. Summary

- Firewall rules match source, port and protocol, then allow or deny.
- AWS security groups are stateful, allow-only and deny inbound by default.
- Use group-to-group rules and least privilege.
- Never open management or database ports to `0.0.0.0/0`.

## 16. Further Learning

- [AWS: Security groups](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-security-groups.html)
- [Google Cloud: VPC firewall rules](https://cloud.google.com/firewall/docs/firewalls)
- [Azure: Network security groups](https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview)
- Next: [Day 27: Cloud IAM](day-27-cloud-iam.md)

# What Is a VPC?

> **Day:** 25 of 90 · **Time:** 90 minutes · **Level:** Beginner to Intermediate
> **Previous:** [Day 24](day-24-cloud-storage.md) · **Next:** [Day 26: Cloud Firewalls](day-26-cloud-firewalls.md)
>
> **Cost warning:** VPCs, subnets, route tables and internet gateways are free on AWS. NAT gateways are not, and they are billed per hour even when idle. This lesson's lab does not create a NAT gateway.

## Learning Objectives

After this lesson you will be able to:

- Explain a VPC, subnets and route tables.
- Tell a public subnet from a private subnet.
- Explain internet gateways and NAT gateways.
- Build a small VPC with one public and one private subnet.

## 1. Simple Explanation

A **VPC** (Virtual Private Cloud) is your own private network inside the cloud provider. Your VMs, databases and load balancers live in it. Other customers cannot see into it.

Inside a VPC you create **subnets**: smaller address ranges (Day 7), usually one or more per availability zone.

**Route tables** decide where traffic from a subnet goes.

## 2. Real-Life Example

A VPC is like a gated housing estate.

- The estate has its own private roads (the VPC's address range).
- It is divided into streets (subnets).
- Some streets have a gate onto the main road (public subnets, with a route to the internet).
- Some streets have no gate at all. Residents can send outgoing post through a post office that hides their address (private subnets with NAT).
- Signposts at each junction (route tables) tell traffic which way to go.

## 3. Why Do We Need It?

- **Isolation.** Your resources sit in a network only you control.
- **Layered security.** Web servers can face the internet while databases stay unreachable from it.
- **Connection to other networks.** VPCs can connect to your office (Day 18) or to other VPCs, if the address ranges do not overlap.

## 4. How Does It Work?

```mermaid
flowchart TB
    I((Internet)) <--> IGW[Internet gateway]
    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph AZa["Zone a"]
            PUB["Public subnet 10.0.1.0/24<br/>Web server, NAT gateway"]
            PRI["Private subnet 10.0.11.0/24<br/>Database"]
        end
        RTpub["Public route table<br/>10.0.0.0/16 → local<br/>0.0.0.0/0 → internet gateway"]
        RTpri["Private route table<br/>10.0.0.0/16 → local<br/>0.0.0.0/0 → NAT gateway (optional)"]
    end
    IGW <--> PUB
    PUB --- RTpub
    PRI --- RTpri
    PRI -.->|outbound only| PUB
```

1. You create a VPC with a CIDR range, such as `10.0.0.0/16`.
2. You create subnets, such as `10.0.1.0/24` in zone a.
3. Every route table has a **local** route: all subnets in the VPC can reach each other.
4. A subnet is **public** if its route table sends `0.0.0.0/0` (everything else) to an **internet gateway**.
5. A subnet is **private** if it has no such route. For outbound-only internet (for example, to download updates), it routes `0.0.0.0/0` to a **NAT gateway** in a public subnet.

## 5. Important Components

| Concept | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| Private network | VPC (regional) | VPC network (global) | Virtual network, VNet (regional) |
| Subnet | Subnet (in one zone) | Subnet (regional) | Subnet (regional) |
| Routes | Route table | Routes on the VPC | Route table (user-defined routes) |
| Internet access | Internet gateway | Default internet gateway route | Built in for public IPs |
| Outbound-only internet | NAT gateway | Cloud NAT | NAT Gateway |
| Connect two networks | VPC peering, Transit Gateway | VPC Network Peering | VNet peering |

These differ in important ways. For example, a Google Cloud VPC is global and its subnets span all zones of a region, while an AWS subnet sits in exactly one zone.

| Term | Meaning in plain English |
| --- | --- |
| CIDR block | The address range of the VPC or subnet. |
| Public subnet | Has a route to an internet gateway. |
| Private subnet | No direct route from the internet. |
| NAT gateway | Lets private resources start outbound connections without being reachable from outside. |
| Peering | A private link between two networks. |

## 6. Technical Explanation

- **Public subnet + public IP** are both needed for a VM to be reachable from the internet on AWS. A subnet route alone is not enough.
- **AWS reserves 5 addresses** in every subnet (Day 7).
- **Default VPCs** exist in each AWS region for convenience, with public subnets. Good for quick labs, not for production.
- **NAT gateways cost money** per hour and per GB processed. Many production bills have a surprising NAT line. Alternatives include VPC endpoints for AWS services (free gateway endpoints exist for S3 and DynamoDB).
- **Plan CIDRs early.** Use a `/16` per VPC, non-overlapping across environments and offices.

## 7. Practical Example

An online shop's network:

| Subnet | Zone | CIDR | Contains | Route to internet |
| --- | --- | --- | --- | --- |
| public-a | a | `10.0.1.0/24` | Load balancer | Internet gateway |
| public-b | b | `10.0.2.0/24` | Load balancer | Internet gateway |
| app-a | a | `10.0.11.0/24` | App servers | NAT gateway |
| app-b | b | `10.0.12.0/24` | App servers | NAT gateway |
| db-a | a | `10.0.21.0/24` | Database primary | None |
| db-b | b | `10.0.22.0/24` | Database standby | None |

The database has no internet route at all. Even a misconfigured firewall cannot expose it directly to the internet.

## 8. Commands and Code

> Untested in the reference environment: needs an AWS account. All resources created here are free. Commands follow the official AWS CLI reference.

```bash
REGION=ap-south-1

# 1. VPC
VPC=$(aws ec2 create-vpc --region $REGION --cidr-block 10.0.0.0/16 \
  --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=cm-vpc}]' \
  --query Vpc.VpcId --output text)

# 2. Subnets in zone a
PUB=$(aws ec2 create-subnet --region $REGION --vpc-id $VPC --cidr-block 10.0.1.0/24 \
  --availability-zone ${REGION}a --query Subnet.SubnetId --output text)
PRI=$(aws ec2 create-subnet --region $REGION --vpc-id $VPC --cidr-block 10.0.11.0/24 \
  --availability-zone ${REGION}a --query Subnet.SubnetId --output text)

# 3. Internet gateway, attached to the VPC
IGW=$(aws ec2 create-internet-gateway --region $REGION --query InternetGateway.InternetGatewayId --output text)
aws ec2 attach-internet-gateway --region $REGION --vpc-id $VPC --internet-gateway-id $IGW

# 4. Public route table: default route to the internet gateway
RT=$(aws ec2 create-route-table --region $REGION --vpc-id $VPC --query RouteTable.RouteTableId --output text)
aws ec2 create-route --region $REGION --route-table-id $RT --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW
aws ec2 associate-route-table --region $REGION --route-table-id $RT --subnet-id $PUB

# 5. Inspect: the private subnet uses the VPC's main route table (local route only)
aws ec2 describe-route-tables --region $REGION --filters Name=vpc-id,Values=$VPC \
  --query "RouteTables[].Routes[].[DestinationCidrBlock,GatewayId]" --output table
```

Plan subnets with Python first (tested on Ubuntu 22.04, Python 3.10):

```bash
python3 -c '
import ipaddress
vpc = ipaddress.ip_network("10.0.0.0/16")
subnets = list(vpc.subnets(new_prefix=24))
for name, i in [("public-a",1),("public-b",2),("app-a",11),("app-b",12),("db-a",21),("db-b",22)]:
    print(f"{name:<9} {subnets[i]}")
'
```

## 9. Expected Output

```text
public-a  10.0.1.0/24
public-b  10.0.2.0/24
app-a     10.0.11.0/24
app-b     10.0.12.0/24
db-a      10.0.21.0/24
db-b      10.0.22.0/24
```

From `describe-route-tables`, you should see `10.0.0.0/16 → local` in both tables, and `0.0.0.0/0 → igw-...` only in the public one.

## 10. Real-World Application

- Every production cloud system starts with a network design like the table above.
- Terraform modules (Day 38) create VPCs with public and private subnets in every zone.
- Hub-and-spoke designs connect many VPCs through a central one (AWS Transit Gateway, Azure Virtual WAN).

## 11. Common Mistakes

- **Putting databases in public subnets.**
- **Overlapping CIDRs** with other VPCs or the office network.
- **Forgetting the NAT gateway costs**, or leaving one running after a lab.
- **Subnets too small.** Kubernetes in particular can use many IPs.
- **Assuming "private subnet" means "secure".** You still need firewall rules (Day 26).

## 12. Security and Best Practices

- Keep databases and internal services in private subnets with no internet route.
- Use VPC endpoints or private service access for cloud APIs, so traffic stays off the internet.
- Turn on VPC flow logs to record traffic for investigations.
- Combine network isolation with firewalls and IAM. No single layer is enough.

## 13. Hands-on Exercise

1. Run the Python planner. Extend it with a third zone (`public-c`, `app-c`, `db-c`).
2. Create the VPC lab on AWS and draw it, labelling each route.
3. Launch the Day 23 VM into the public subnet. Then try launching one into the private subnet with a public IP. Can you reach it? Why not?
4. Clean up.

## Cleanup

Delete in reverse order:

```bash
ASSOC=$(aws ec2 describe-route-tables --region $REGION --route-table-ids $RT \
  --query "RouteTables[0].Associations[0].RouteTableAssociationId" --output text)
aws ec2 disassociate-route-table --region $REGION --association-id $ASSOC
aws ec2 delete-route-table --region $REGION --route-table-id $RT
aws ec2 detach-internet-gateway --region $REGION --vpc-id $VPC --internet-gateway-id $IGW
aws ec2 delete-internet-gateway --region $REGION --internet-gateway-id $IGW
aws ec2 delete-subnet --region $REGION --subnet-id $PUB
aws ec2 delete-subnet --region $REGION --subnet-id $PRI
aws ec2 delete-vpc --region $REGION --vpc-id $VPC
```

Terminate any VMs in the VPC first, or the deletes will fail.

## 14. Knowledge Check

1. What makes a subnet public on AWS?
2. What does the "local" route do?
3. Why use a NAT gateway?
4. Why should database subnets have no route to the internet?
5. Name one way AWS and Google Cloud VPCs differ.

<details>
<summary>Answers</summary>

1. Its route table sends `0.0.0.0/0` to an internet gateway.
2. It lets every subnet in the VPC reach every other subnet.
3. To let private resources start outbound connections (for updates) without being reachable from the internet.
4. So they cannot be reached directly from the internet, even if a firewall rule is wrong.
5. Google Cloud VPCs are global and subnets are regional. AWS VPCs are regional and subnets are in one zone.

</details>

## 15. Summary

- A VPC is your private network in the cloud, split into subnets.
- Route tables decide where traffic goes. A route to an internet gateway makes a subnet public.
- NAT gives private subnets outbound-only internet, at a cost.
- Plan non-overlapping CIDRs before you build.

## 16. Further Learning

- [Amazon VPC user guide](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html)
- [Google Cloud VPC overview](https://cloud.google.com/vpc/docs/vpc)
- [Azure Virtual Network overview](https://learn.microsoft.com/azure/virtual-network/virtual-networks-overview)
- Next: [Day 26: Cloud Firewalls](day-26-cloud-firewalls.md)

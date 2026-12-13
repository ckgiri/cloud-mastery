# What Are Regions and Availability Zones?

> **Day:** 19 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 18](day-18-public-private-hybrid-cloud.md) · **Next:** [Day 20: Cloud Pricing](day-20-cloud-pricing-and-budgets.md)

## Learning Objectives

After this lesson you will be able to:

- Explain regions and availability zones (AZs).
- Explain why spreading across zones protects an application.
- Choose a region using four criteria.
- Read region and zone names on AWS, Google Cloud and Azure.

## 1. Simple Explanation

Cloud providers build data centres all over the world. They group them:

- A **region** is a geographic area, such as Mumbai, Frankfurt or Northern Virginia.
- An **availability zone** is one or more separate data centres inside a region, with its own power, cooling and network.

A region usually has three or more zones, a few kilometres to tens of kilometres apart. Close enough for fast connections. Far enough that a fire or power cut in one zone does not hit the others.

## 2. Real-Life Example

A bank has branches in a city. If all its money sits in one branch and that branch floods, nobody can withdraw cash. So the bank spreads cash across three branches in different parts of the city. One flood closes one branch. The other two keep serving customers.

The city is the region. The branches are the zones.

## 3. Why Do We Need It?

- **Failures happen.** Power, cooling, network links and whole buildings fail. Running in two or more zones keeps the app up when one zone fails.
- **Latency.** Users far from your region wait longer for every request (Day 6).
- **Law.** Some data must stay in a given country (data residency, Day 18).
- **Services and prices** differ by region.

## 4. How Does It Work?

```mermaid
flowchart TB
    subgraph Region["Region: ap-south-1 (Mumbai)"]
        subgraph AZ1["Zone a"]
            W1[Web server 1]
        end
        subgraph AZ2["Zone b"]
            W2[Web server 2]
        end
        subgraph AZ3["Zone c"]
            DB2[(Standby database)]
        end
        LB[Load balancer spans all zones]
        LB --> W1
        LB --> W2
    end
    U[Users] --> LB
```

1. You choose a region when you create most resources.
2. For each server or subnet you choose a zone.
3. A load balancer (Day 79) spreads traffic across servers in several zones.
4. If zone a fails, the load balancer sends all traffic to zone b.
5. Managed databases can keep a standby copy in another zone and switch to it automatically.

## 5. Important Components

| Provider | Region name example | Zone name example |
| --- | --- | --- |
| AWS | `ap-south-1` (Mumbai) | `ap-south-1a`, `ap-south-1b` |
| Google Cloud | `asia-south1` (Mumbai) | `asia-south1-a`, `asia-south1-b` |
| Azure | `centralindia` (Pune) | Zones `1`, `2`, `3` inside the region |

| Term | Meaning in plain English |
| --- | --- |
| Region | A geographic area with several isolated data centre groups. |
| Availability zone | One isolated location inside a region. |
| Multi-AZ | Running copies in two or more zones of the same region. |
| Multi-region | Running in two or more regions. Stronger protection, more cost and complexity. |
| Edge location / PoP | Small sites used by CDNs and DNS to be close to users. Not full regions. |
| Global service | A service not tied to one region, such as AWS IAM or Route 53. |

## 6. Technical Explanation

- Traffic between zones in the same region is fast (usually a few milliseconds or less) but often **billed**. Traffic between regions is slower and costs more.
- Some resources are **zonal** (a VM, a disk), some **regional** (a managed load balancer, most object storage), some **global** (IAM, DNS).
- On AWS, zone letters are mapped per account. Your `us-east-1a` may be a different building from someone else's `us-east-1a`. Use **zone IDs** such as `use1-az1` when coordinating across accounts.
- Not every Azure region has availability zones. Check before you design for them.
- **Choosing a region:** (1) latency to users, (2) legal requirements, (3) services available there, (4) price.

## 7. Practical Example

An Indian food delivery company runs its app in one zone of Mumbai. A power failure takes that zone down for two hours on a Friday night. Orders stop.

After the incident, they run servers in three zones behind a load balancer and use a database with a standby copy in another zone. The next zone failure causes a short slowdown, not an outage.

## 8. Commands and Code

> Untested in the reference environment: these need a configured cloud account. They are read-only and free. Account setup is on Day 22.

```bash
# AWS: list regions enabled for your account
aws ec2 describe-regions --query "Regions[].RegionName" --output table

# AWS: list zones in one region, with zone IDs
aws ec2 describe-availability-zones --region ap-south-1 \
  --query "AvailabilityZones[].[ZoneName,ZoneId]" --output table

# Google Cloud: list zones in a region
gcloud compute zones list --filter="region:asia-south1"

# Azure: list regions
az account list-locations --query "[].name" --output table
```

You can measure latency to regions today, without an account, using public endpoints:

```bash
# Tested on: Ubuntu 22.04 (WSL 2). Round-trip time to AWS EC2 endpoints in two regions.
curl -s -o /dev/null -w "Mumbai:    %{time_connect}s\n" https://ec2.ap-south-1.amazonaws.com
curl -s -o /dev/null -w "Frankfurt: %{time_connect}s\n" https://ec2.eu-central-1.amazonaws.com
```

## 9. Expected Output

```text
Mumbai:    0.191374s
Frankfurt: 0.450348s
```

`time_connect` is the time to open the TCP connection. It includes the DNS lookup and one round trip. Measured from India on a mobile connection, Mumbai answered in less than half the time of Frankfurt. Your numbers depend on where you are.

For `describe-availability-zones`:

```text
-------------------------------
| DescribeAvailabilityZones   |
+--------------+--------------+
|  ap-south-1a |  aps1-az1    |
|  ap-south-1b |  aps1-az3    |
|  ap-south-1c |  aps1-az2    |
+--------------+--------------+
```

The zone ID mapping in your account may differ.

## 10. Real-World Application

- Production systems almost always run in at least two zones.
- Development environments often run in one zone to save money.
- Disaster recovery plans (Day 73) often copy backups to a second region.

## 11. Common Mistakes

- **Running production in one zone.** One zone failure becomes a full outage.
- **Picking a region far from users** because it was the console default.
- **Forgetting inter-zone traffic costs** for chatty services.
- **Assuming every service exists in every region.** Check the provider's regional service list.

## 12. Security and Best Practices

- Restrict which regions your organization may use, so nobody creates resources in unexpected places. AWS Organizations, Google Cloud organization policies and Azure Policy can do this.
- Attackers who steal credentials often start crypto-mining in regions you never use. Billing alerts and region restrictions catch this.

## 13. Hands-on Exercise

1. Run the two `curl` timing commands. Add a third region near you.
2. Pick a region for: a German bank, a Brazilian online shop, a video game with players worldwide. Explain each choice.
3. Find the list of regions and their zones on each provider's website. Which region nearest you has three zones?

## 14. Knowledge Check

1. What is the difference between a region and an availability zone?
2. Why do production systems run in more than one zone?
3. Name the four criteria for choosing a region.
4. Is an AWS VM zonal, regional or global?
5. Why should an organization restrict which regions may be used?

<details>
<summary>Answers</summary>

1. A region is a geographic area. A zone is one isolated location (data centres with separate power and network) inside a region.
2. So a failure in one zone does not take the whole system down.
3. Latency to users, legal requirements, service availability, price.
4. Zonal.
5. To prevent mistakes and to make misuse with stolen credentials easier to spot and block.

</details>

## 15. Summary

- Regions are geographic areas. Zones are isolated locations inside them.
- Spread production across at least two zones.
- Choose regions for latency, law, services and price.
- Some resources are zonal, some regional, some global.

## 16. Further Learning

- [AWS: Regions and Availability Zones](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-regions-availability-zones.html)
- [Google Cloud: Geography and regions](https://cloud.google.com/docs/geography-and-regions)
- [Azure: What are availability zones?](https://learn.microsoft.com/azure/reliability/availability-zones-overview)
- Next: [Day 20: Cloud Pricing](day-20-cloud-pricing-and-budgets.md)

# How Do AWS, Google Cloud and Azure Compare?

> **Day:** 30 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner to Intermediate
> **Previous:** [Day 29](day-29-serverless-functions.md) · **Next:** Day 31, Infrastructure as Code (coming soon, see the [roadmap](../ROADMAP.md))

## Learning Objectives

After this lesson you will be able to:

- Map the core services you learned on Days 23 to 29 across the three providers.
- Explain real differences in how the providers organize accounts, networks and identity.
- Choose a provider for a project using clear criteria.
- Translate a simple architecture from one provider to another.

## 1. Simple Explanation

AWS, Google Cloud and Azure sell the same building blocks: virtual machines, storage, networks, identity, databases and functions. The ideas are the same. The names, defaults and details differ.

If you understand the idea (a private network, a firewall rule, a role), you can learn any provider's version quickly. That is why this course teaches concepts first.

## 2. Real-Life Example

Three supermarket chains all sell bread, milk and rice. The aisles are laid out differently, the store brands have different names, and each has its own loyalty card. Once you know what you want to buy, you can shop in any of them. It just takes a first visit to find the aisles.

## 3. Why Do We Need It?

- Jobs ask for experience with one provider, but teams often use two or more (Day 18).
- Certifications are provider-specific (see [Career and Certifications](../../15-career-and-certifications/README.md)).
- Translating designs between providers is common in migrations and acquisitions.
- Assuming services are identical causes outages and security gaps.

## 4. How Does It Work?

Each provider organizes resources in a hierarchy. This shapes billing, permissions and policies.

```mermaid
flowchart TB
    subgraph AWS
        AO[Organization] --> AOU[Organizational units] --> AA[Accounts] --> AR[Resources in regions]
    end
    subgraph Google Cloud
        GO[Organization] --> GF[Folders] --> GP[Projects] --> GR[Resources]
    end
    subgraph Azure
        ZT[Entra ID tenant] --> ZM[Management groups] --> ZS[Subscriptions] --> ZG[Resource groups] --> ZR[Resources]
    end
```

- **AWS:** the **account** is the main boundary for billing, security and limits.
- **Google Cloud:** the **project** is the main boundary. Projects link to a billing account.
- **Azure:** the **subscription** is the billing boundary, and **resource groups** group related resources for easy management and deletion.

## 5. Important Components

### Core services covered so far

| Need | AWS | Google Cloud | Azure | Lesson |
| --- | --- | --- | --- | --- |
| Virtual machine | EC2 | Compute Engine | Virtual Machines | [Day 23](../week-04/day-23-virtual-machines-in-the-cloud.md) |
| Object storage | S3 | Cloud Storage | Blob Storage | [Day 24](../week-04/day-24-cloud-storage.md) |
| Block disk | EBS | Persistent Disk / Hyperdisk | Managed Disks | [Day 24](../week-04/day-24-cloud-storage.md) |
| Private network | VPC (regional) | VPC (global) | Virtual Network (regional) | [Day 25](../week-04/day-25-cloud-networking-vpcs.md) |
| Firewall | Security groups, NACLs | VPC firewall rules | Network security groups | [Day 26](../week-04/day-26-cloud-firewalls.md) |
| Identity for people | IAM Identity Center | Cloud Identity / Google accounts | Microsoft Entra ID | [Day 27](../week-04/day-27-cloud-iam.md) |
| Identity for programs | IAM role | Service account | Managed identity | [Day 27](../week-04/day-27-cloud-iam.md) |
| Managed SQL | RDS, Aurora | Cloud SQL, AlloyDB | Azure Database for PostgreSQL/MySQL, Azure SQL | [Day 28](../week-04/day-28-managed-databases.md) |
| Functions | Lambda | Cloud Run functions | Azure Functions | [Day 29](day-29-serverless-functions.md) |
| CLI | `aws` | `gcloud` | `az` | [Day 22](../week-04/day-22-creating-cloud-accounts-safely.md) |

The [Cloud Platforms domain](../../06-cloud-platforms/README.md) has a wider table.

### Real differences that matter

| Topic | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| VPC scope | Regional; subnets in one zone | Global; subnets regional | Regional; subnets regional |
| Default firewall stance | SG: deny in, allow out | Implied deny in, allow out; default network adds permissive rules | NSG defaults allow VNet and load balancer traffic, deny other inbound |
| Delete "everything for a project" | No single container; use tags or separate accounts | Delete the project | Delete the resource group |
| Identity system | IAM inside each account, Identity Center for people | Google identities, IAM bound at each level | Entra ID tenant, Azure RBAC at each scope |

## 6. Technical Explanation

- **Same name, different behaviour.** "VPC" exists on AWS and Google Cloud, but a Google VPC spans regions. A design that needs one VPC per region on AWS may need one global VPC on Google Cloud.
- **Inheritance:** Google Cloud and Azure permissions flow down the hierarchy. On AWS, permissions are mainly per account, with Organizations service control policies setting outer limits.
- **Strengths are real but change fast.** Each provider leads in some areas at any given time. Compare current official documentation, not old blog posts.
- **Portability:** Kubernetes (Day 52), Terraform (Day 34) and open-source databases reduce lock-in. Proprietary services (DynamoDB, BigQuery, Cosmos DB) often bring big benefits with more lock-in. Both choices can be right.

## 7. Practical Example

Translate the Day 25 to 28 shop design:

| Part | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| Network | VPC `10.0.0.0/16`, subnets per zone | Custom-mode VPC, regional subnets | VNet `10.0.0.0/16`, subnets |
| Web tier | EC2 in two zones behind an Application Load Balancer | Managed instance group behind an external Application Load Balancer | VM Scale Set behind Application Gateway |
| App identity | Instance profile role | Service account on the instances | Managed identity |
| Database | RDS PostgreSQL Multi-AZ | Cloud SQL PostgreSQL with HA | Azure Database for PostgreSQL with zone-redundant HA |
| Photos | S3 bucket | Cloud Storage bucket | Blob container |

The architecture is the same. The parts and some settings change.

## 8. Commands and Code

The same question, "list my virtual machines", in each CLI:

> Untested in the reference environment: needs accounts on each provider. These are read-only commands from each CLI's reference.

```bash
aws ec2 describe-instances --query "Reservations[].Instances[].[InstanceId,State.Name]" --output table
gcloud compute instances list
az vm list --output table
```

"Who am I?":

```bash
aws sts get-caller-identity
gcloud auth list
az account show
```

Build your own comparison sheet with a script (tested on Ubuntu 22.04, Python 3.10):

```bash
python3 - <<'EOF'
services = {
    "Virtual machine":    ("EC2", "Compute Engine", "Virtual Machines"),
    "Object storage":     ("S3", "Cloud Storage", "Blob Storage"),
    "Functions":          ("Lambda", "Cloud Run functions", "Azure Functions"),
    "Program identity":   ("IAM role", "Service account", "Managed identity"),
}
print(f"{'Need':<18}{'AWS':<10}{'Google Cloud':<22}{'Azure'}")
for need, (aws, gcp, azure) in services.items():
    print(f"{need:<18}{aws:<10}{gcp:<22}{azure}")
EOF
```

## 9. Expected Output

```text
Need              AWS       Google Cloud          Azure
Virtual machine   EC2       Compute Engine        Virtual Machines
Object storage    S3        Cloud Storage         Blob Storage
Functions         Lambda    Cloud Run functions   Azure Functions
Program identity  IAM role  Service account       Managed identity
```

## 10. Real-World Application

Criteria teams use to choose a provider:

1. **Existing skills** in the team.
2. **Existing contracts** and relationships (for example Microsoft licensing for Windows and SQL Server workloads).
3. **Specific services** the product needs.
4. **Regions** near users and allowed by law.
5. **Price** for the expected workload, using each pricing calculator.
6. **Support and compliance** certifications needed by customers.

## 11. Common Mistakes

- **Choosing by brand or hype** instead of the criteria above.
- **Assuming identical behaviour** because names match.
- **Copying one provider's network design** to another without adjusting for regional versus global scope.
- **Learning three providers shallowly** instead of one deeply first.

## 12. Security and Best Practices

- Each provider has its own defaults. Review them, especially default networks and firewall rules.
- Use one identity provider for people across clouds where possible (single sign-on), so access is removed in one place.
- Keep a separate, consistent tagging or labelling scheme on every provider for cost and ownership.

## 13. Hands-on Exercise

1. Extend the Python table with: managed SQL, block disk, private network and CLI.
2. Pick one provider to focus on for Days 31 to 60. Write three reasons for your choice.
3. Translate this design into the other two providers: "a function triggered by an object upload, writing a row to a managed PostgreSQL database".

## 14. Knowledge Check

1. What is the main billing and isolation boundary on AWS, Google Cloud and Azure?
2. Name one way a Google Cloud VPC differs from an AWS VPC.
3. What are the program-identity services on each provider?
4. How do you delete everything for a lab in one step on Azure? On Google Cloud?
5. Give three criteria for choosing a provider.

<details>
<summary>Answers</summary>

1. AWS account, Google Cloud project, Azure subscription (with resource groups inside).
2. A Google Cloud VPC is global and its subnets are regional. An AWS VPC is regional and its subnets are in one zone.
3. IAM roles (AWS), service accounts (Google Cloud), managed identities (Azure).
4. Delete the resource group on Azure. Delete the project on Google Cloud.
5. Any three: team skills, existing contracts, needed services, regions, price, support and compliance.

</details>

## 15. Summary

- The three providers sell the same building blocks under different names.
- Hierarchies differ: accounts, projects, subscriptions and resource groups.
- Some differences change designs, such as VPC scope.
- Choose with clear criteria, and learn one provider deeply first.

You have finished Days 16 to 30. Next: Project 2, Build Your First Cloud Server, then Infrastructure as Code from Day 31.

## 16. Further Learning

- [AWS: Overview of Amazon Web Services](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/introduction.html)
- [Google Cloud: Compare AWS and Azure services to Google Cloud](https://cloud.google.com/docs/get-started/aws-azure-gcp-service-comparison)
- [Azure: Azure for AWS professionals](https://learn.microsoft.com/azure/architecture/aws-professional/)

# What Is the Shared Responsibility Model?

> **Day:** 21 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 20](day-20-cloud-pricing-and-budgets.md) · **Next:** [Day 22: Creating Cloud Accounts Safely](../week-04/day-22-creating-cloud-accounts-safely.md)

## Learning Objectives

After this lesson you will be able to:

- Explain the shared responsibility model in one sentence.
- Say what the provider secures and what you secure.
- Explain how the split changes between IaaS, PaaS and SaaS.
- Recognize common cloud breaches as customer-side mistakes.

## 1. Simple Explanation

In the cloud, security is shared between the provider and you.

- The **provider** secures the cloud itself: buildings, hardware, the hypervisor, its global network.
- **You** secure what you put in the cloud: your data, your accounts and passwords, your settings, your applications, and (on VMs) your operating system.

AWS sums it up as: the provider is responsible for security **of** the cloud, and the customer for security **in** the cloud.

## 2. Real-Life Example

Renting a flat in a secure building:

- The **landlord** maintains the building's walls, the main door, the lifts and the security guard at the entrance.
- **You** lock your own flat's door, decide who gets a copy of your key, and do not leave the windows open.

If you hand your key to a stranger, the guard at the main entrance cannot help you. Most cloud data leaks are the "key given to a stranger" or "window left open" kind.

## 3. Why Do We Need It?

Many people assume "it is in the cloud, so the provider keeps it safe". It does not work that way. Common breaches come from:

- Storage buckets left open to the public.
- Passwords or access keys leaked in code on GitHub.
- Accounts without multi-factor authentication.
- Unpatched software on VMs.
- Firewall rules open to the whole internet.

None of these is the provider's job to prevent. Knowing the split tells you what you must do.

## 4. How Does It Work?

The line moves depending on the service model (Day 17):

| Responsibility | IaaS (VMs) | PaaS / serverless | SaaS |
| --- | --- | --- | --- |
| Data classification and protection | **You** | **You** | **You** |
| Accounts, identities, access rights | **You** | **You** | **You** |
| Application code and its settings | **You** | **You** | Provider |
| Network and firewall settings | **You** | Shared | Provider |
| Operating system patches | **You** | Provider | Provider |
| Hypervisor, hardware | Provider | Provider | Provider |
| Physical data centre | Provider | Provider | Provider |

The first two rows are **always yours**.

```mermaid
flowchart TB
    subgraph You["Always you"]
        D[Your data]
        I[Who can access it]
    end
    subgraph Depends["Depends on the service"]
        A[Application]
        O[Operating system]
        N[Network settings]
    end
    subgraph Provider["Always the provider"]
        H[Hardware and hypervisor]
        P[Physical buildings]
    end
```

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Security of the cloud | The provider's job: hardware, buildings, core services. |
| Security in the cloud | Your job: data, identities, configuration. |
| Misconfiguration | A wrong setting, such as a public bucket. The most common cause of cloud breaches. |
| Compliance report | Documents showing the provider's audits (SOC 2, ISO 27001). Available in AWS Artifact, Google Cloud Compliance Reports Manager and Microsoft Service Trust Portal. |
| Inherited control | A security control you get from the provider, such as physical security. |

## 6. Technical Explanation

- **Configuration is your code.** A storage bucket is private by default on major providers today, but you can make it public with one setting. The provider will warn you, but it will not stop you.
- **Encryption:** providers encrypt data at rest by default for many services. You decide who can use the keys and whether to manage your own keys (Day 62).
- **Patching in PaaS:** the provider patches the OS and runtime, but you still update your application's own libraries.
- **Logs:** providers record API activity (AWS CloudTrail, Google Cloud Audit Logs, Azure Activity Log), but you must keep, read and alert on them.
- **Compliance:** using a certified provider does not make your system certified. Your part must be audited too.

## 7. Practical Example

A startup stores customer ID documents in object storage. A developer makes the bucket public "for testing" and forgets. Months later, a security researcher finds it with an automated scanner.

- Was the provider breached? No. The provider's systems worked exactly as configured.
- Whose responsibility? The startup's: data protection and access settings are always the customer's.
- Prevention: block public access at account level, review settings automatically, alert on changes.

## 8. Commands and Code

> Untested in the reference environment: needs a cloud account. These are read-only checks you will use from Day 24 on.

```bash
# AWS: is "Block Public Access" switched on for the whole account?
aws s3control get-public-access-block --account-id <your-account-id>

# Google Cloud: is public access prevention enforced on a bucket?
gcloud storage buckets describe gs://<your-bucket> --format="value(public_access_prevention)"

# Azure: may blobs in this storage account be made public?
az storage account show --name <account> --resource-group <rg> --query allowBlobPublicAccess
```

## 9. Expected Output

Safe results look like:

```text
# AWS
"BlockPublicAcls": true, "IgnorePublicAcls": true, "BlockPublicPolicy": true, "RestrictPublicBuckets": true

# Google Cloud
enforced

# Azure
false
```

Any other value means public access may be possible. Find out why before moving on.

## 10. Real-World Application

- Security teams build checklists from the customer side of the model.
- Tools called CSPM (Cloud Security Posture Management) scan accounts for misconfigurations such as public buckets and open ports. Providers offer their own: AWS Security Hub, Google Security Command Center, Microsoft Defender for Cloud.
- Auditors ask which controls you inherit from the provider and which you run yourself.

## 11. Common Mistakes

- **"The provider handles security."** Only its part.
- **"SaaS has no responsibility for us."** You still own users, MFA, sharing and data.
- **"Encrypted by default means safe."** If an attacker has valid credentials, the service decrypts the data for them.
- **Ignoring audit logs** until after an incident.

## 12. Security and Best Practices

Your first checklist on any cloud account:

1. Turn on MFA for every human user. Protect the root or owner account most of all.
2. Block public access to storage at account level.
3. Never put access keys in code. Use roles and short-lived credentials (Day 27).
4. Allow only needed ports, from needed addresses.
5. Patch your VMs, or use managed services that patch for you.
6. Keep and watch audit logs.

## 13. Hands-on Exercise

1. Read the shared responsibility page from AWS, Google Cloud and Azure (links below). Write down one difference in wording between them.
2. For each item, say provider or customer: a failed hard disk, a weak password, a public bucket, a hypervisor bug, an unpatched Ubuntu VM, a flood in a data centre, a missing MFA setting.
3. Look up one public cloud data breach. Which side of the model failed?

## 14. Knowledge Check

1. Summarize the shared responsibility model in one sentence.
2. Which two responsibilities are always the customer's?
3. Who patches the OS on a VM? On a PaaS service?
4. A bucket is made public by mistake. Whose responsibility is it?
5. Name one provider tool that finds misconfigurations.

<details>
<summary>Answers</summary>

1. The provider secures the cloud itself, and the customer secures what they put in it.
2. Data, and identities and access.
3. The customer on a VM. The provider on PaaS.
4. The customer's.
5. AWS Security Hub, Google Security Command Center or Microsoft Defender for Cloud.

</details>

Exercise 2: provider: failed disk, hypervisor bug, flood. Customer: weak password, public bucket, unpatched VM, missing MFA.

## 15. Summary

- Security is shared: the provider secures the cloud, you secure what is in it.
- Data and access are always yours.
- The more managed the service, the more the provider covers.
- Most cloud breaches are customer misconfigurations.

## 16. Further Learning

- [AWS Shared Responsibility Model](https://aws.amazon.com/compliance/shared-responsibility-model/)
- [Google Cloud: Shared responsibilities and shared fate](https://cloud.google.com/architecture/framework/security/shared-responsibility-shared-fate)
- [Microsoft: Shared responsibility in the cloud](https://learn.microsoft.com/azure/security/fundamentals/shared-responsibility)
- Next: [Day 22: Creating Cloud Accounts Safely](../week-04/day-22-creating-cloud-accounts-safely.md)

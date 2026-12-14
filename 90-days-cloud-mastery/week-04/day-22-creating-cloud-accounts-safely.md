# How Do You Create a Cloud Account Safely?

> **Day:** 22 of 90 · **Time:** 90 minutes · **Level:** Beginner
> **Previous:** [Day 21](../week-03/day-21-shared-responsibility-model.md) · **Next:** [Day 23: Virtual Machines in the Cloud](day-23-virtual-machines-in-the-cloud.md)
>
> **Cost warning:** creating an account is free, but every provider asks for a payment card. Follow every step in this lesson, especially the budget alert, before you create any resource.

## Learning Objectives

After this lesson you will be able to:

- Create an account on one provider and protect the most powerful login.
- Turn on multi-factor authentication (MFA).
- Create a separate everyday admin identity.
- Set a budget alert.
- Install and log in to the provider's CLI.

## 1. Simple Explanation

A new cloud account has one super-powerful login. On AWS it is the **root user**. On Google Cloud and Azure it is the account owner. It can do everything, including deleting everything and running up a large bill.

Safe setup means: lock that login away with MFA, create a separate identity for daily work, and set a spending alarm. Then install the CLI so you can work from the terminal.

## 2. Real-Life Example

When you buy a house, you get a master key. You do not carry the master key every day. You make an everyday key, lock the master in a safe, and install a burglar alarm.

- Master key in a safe = root user protected with MFA and rarely used.
- Everyday key = a separate admin identity.
- Burglar alarm = budget and billing alerts.

## 3. Why Do We Need It?

- Stolen cloud credentials are used within minutes, often to mine cryptocurrency on expensive servers.
- A root login without MFA is protected only by a password, which can be phished or reused from a leaked site.
- Beginners often leave labs running. A budget alert catches it within a day.

## 4. How Does It Work?

Pick **one** provider to start. You can add the others later. AWS is used in the steps below, with Google Cloud and Azure notes after each step.

```mermaid
flowchart LR
    A[Sign up] --> B[MFA on root/owner]
    B --> C[Budget alert]
    C --> D[Everyday admin identity with MFA]
    D --> E[Install CLI]
    E --> F[Log in with short-lived credentials]
```

### Step 1: Sign up

- **AWS:** go to the AWS sign-up page, use an email address only you control, choose the Basic (free) support plan.
- **Google Cloud:** sign in with a Google account and create a project. A free trial with credits is usually offered to new customers.
- **Azure:** sign up for a free account with a Microsoft account.

Use a strong, unique password stored in a password manager.

### Step 2: Turn on MFA for the root or owner login

- **AWS:** account menu → Security credentials → Assign MFA device. Use an authenticator app or a hardware security key.
- **Google Cloud:** turn on 2-Step Verification on the Google account.
- **Azure:** Microsoft Entra ID enforces MFA for Azure portal sign-in. Set up the Microsoft Authenticator app when asked.

### Step 3: Set a budget alert

- **AWS:** Billing and Cost Management → Budgets → Create budget → "Monthly cost budget", for example 5 USD, alerts to your email.
- **Google Cloud:** Billing → Budgets & alerts → Create budget.
- **Azure:** Cost Management → Budgets → Add.

Also enable AWS's free tier usage alerts in Billing preferences.

### Step 4: Create an everyday admin identity

- **AWS:** enable **IAM Identity Center** and create a user for yourself with the `AdministratorAccess` permission set, and MFA. Use its sign-in URL from now on. (An IAM user with a password also works, but Identity Center gives short-lived credentials.)
- **Google Cloud:** your own Google account already works as the project owner. For a team, add other people as principals with narrower roles (Day 27).
- **Azure:** your account is the subscription owner. For a team, create users in Microsoft Entra ID and assign roles (Day 27).

### Step 5: Stop using the root login

On AWS, sign out of root and sign in with your Identity Center user. Use root only for the few tasks that require it, such as closing the account.

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Root user (AWS) | The account's original login. Can do everything. Cannot be limited by IAM policies. |
| MFA | Multi-factor authentication: a second proof, such as a code from your phone or a hardware key. |
| IAM Identity Center | AWS's service for human logins with short-lived credentials. |
| Project (Google Cloud) | The container that holds resources and is linked to a billing account. |
| Subscription (Azure) | The billing container for Azure resources. |
| CLI profile | A saved login configuration for the command-line tool. |

## 6. Technical Explanation

- **Long-lived access keys** (an AWS access key ID and secret) never expire unless you rotate them. If leaked, they work until deleted. Prefer short-lived credentials from `aws sso login`, `gcloud auth login` and `az login`.
- **Organizations:** larger setups put workloads in separate accounts, projects or subscriptions under an organization, with policies on top. A learner can start with one.
- **Free tiers change.** AWS changed its free tier for new accounts in 2025 to a credit-based model. Always read the current terms on the official page before relying on them.

## 7. Practical Example

Two learners create AWS accounts on the same day.

- Learner A uses the root login with no MFA, creates an access key, and pastes it into a public GitHub repository by accident. Within hours, bots find the key and launch dozens of large servers. The bill reaches thousands of dollars before AWS's fraud team notices.
- Learner B uses MFA, Identity Center, no long-lived keys and a 5 USD budget. The same mistake is impossible: there is no long-lived key to leak.

## 8. Commands and Code

Install the CLI for the provider you chose. On Ubuntu:

> Untested in the reference environment: the install needs a sudo password. These are the commands from the official AWS CLI install guide.

```bash
# AWS CLI v2 (official installer)
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

For Google Cloud, follow the [gcloud install guide](https://cloud.google.com/sdk/docs/install). For Azure, follow the [Azure CLI install guide](https://learn.microsoft.com/cli/azure/install-azure-cli-linux). Google Cloud Shell already has `gcloud` installed.

Log in with short-lived credentials:

> Untested in the reference environment: needs a cloud account. Steps follow each provider's official documentation.

```bash
# AWS with IAM Identity Center
aws configure sso          # answer the prompts: start URL, region, account, role
aws sso login --profile <profile-name>
aws sts get-caller-identity --profile <profile-name>

# Google Cloud
gcloud auth login
gcloud config set project <project-id>
gcloud auth list

# Azure
az login
az account show --output table
```

## 9. Expected Output

`aws sts get-caller-identity` answers "who am I?":

```text
{
    "UserId": "AROAEXAMPLEID:alex",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/AWSReservedSSO_AdministratorAccess_example/alex"
}
```

- `assumed-role/...SSO...`: you are using short-lived Identity Center credentials, not root. Good.
- If the `Arn` ends in `:root`, you are signed in as root. Stop and switch.

The account ID above is AWS's documentation example. Never post your real one publicly.

## 10. Real-World Application

- Companies use the same pattern at scale: root locked away, single sign-on for people, roles for programs, budgets and alerts everywhere.
- Security audits check for root MFA and for long-lived access keys first.

## 11. Common Mistakes

- **Using root for daily work.**
- **Creating access keys "to get the CLI working".** Use `aws configure sso`.
- **Skipping the budget** because "I will be careful".
- **Using a shared or work email** for a personal learning account.

## 12. Security and Best Practices

- MFA on every human login. Hardware security keys are strongest.
- No access keys for root, ever.
- One learning account, separate from anything important.
- Keep the CLI config files (`~/.aws/`, `~/.config/gcloud/`, `~/.azure/`) private, and never commit them to Git.

## 13. Hands-on Exercise

1. Create an account on one provider and complete Steps 1 to 5.
2. Install its CLI and run the "who am I" command.
3. Write down in your log: account ID (keep the log private), budget amount, MFA method.
4. Check the billing page tomorrow. It should show zero cost.

## 14. Knowledge Check

1. Why should you not use the AWS root user for daily work?
2. What does MFA add?
3. Does a budget stop spending when it is reached?
4. Why are short-lived credentials safer than access keys?
5. Which command shows who you are logged in as on AWS?

<details>
<summary>Answers</summary>

1. It has unlimited power and cannot be restricted, so a mistake or theft affects everything.
2. A second proof of identity, so a stolen password alone is not enough.
3. No. It alerts you.
4. They expire quickly, so a leaked copy soon stops working.
5. `aws sts get-caller-identity`.

</details>

## 15. Summary

- Protect the root or owner login with MFA and stop using it.
- Set a budget alert first.
- Use an everyday identity with short-lived credentials.
- Install the CLI and confirm who you are logged in as.

## 16. Further Learning

- [AWS: Root user best practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/root-user-best-practices.html)
- [AWS: Configure the CLI with IAM Identity Center](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sso.html)
- [Google Cloud: Create and manage budgets](https://cloud.google.com/billing/docs/how-to/budgets)
- [Azure: Create a budget](https://learn.microsoft.com/azure/cost-management-billing/costs/tutorial-acm-create-budgets)
- Next: [Day 23: Virtual Machines in the Cloud](day-23-virtual-machines-in-the-cloud.md)

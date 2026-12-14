# What Is Cloud IAM?

> **Day:** 27 of 90 · **Time:** 90 minutes · **Level:** Beginner to Intermediate
> **Previous:** [Day 26](day-26-cloud-firewalls.md) · **Next:** [Day 28: Managed Databases](day-28-managed-databases.md)
>
> **Cost warning:** IAM is free on AWS, Google Cloud and Azure.

## Learning Objectives

After this lesson you will be able to:

- Explain identities, permissions and policies.
- Tell users, groups, roles and service accounts apart.
- Read and write a simple AWS IAM policy in JSON.
- Explain why programs should use roles, not access keys.

## 1. Simple Explanation

**IAM** (Identity and Access Management) decides **who** can do **what** to **which** cloud resources.

- **Authentication** answers "who are you?" (a login with MFA).
- **Authorization** answers "what are you allowed to do?" (permissions).

Every request to a cloud API, from the console, the CLI or a program, is checked by IAM.

## 2. Real-Life Example

A hotel gives keycards:

- A guest's card opens one room and the gym, for the length of the stay.
- A cleaner's card opens every room on floor 3, during working hours.
- The manager's card opens everything.

Nobody gets the manager's card "just in case". Each card is set for the job. IAM is the cloud's keycard system, and it works the same way as Linux permissions on Day 11, but for cloud resources.

## 3. Why Do We Need It?

- A cloud account controls everything: servers, data, billing. Without fine-grained access, every engineer could delete production.
- Programs also need access (an app reading from a bucket). They must get it without hard-coded passwords.
- Least privilege limits the damage when a person or program is compromised.

## 4. How Does It Work?

```mermaid
flowchart LR
    P[Principal: user, role, service account] -->|"Request: s3:GetObject on bucket/photo.jpg"| IAM{IAM evaluates policies}
    IAM -->|explicit allow, no deny| OK[Allowed]
    IAM -->|no allow, or any explicit deny| NO[Denied]
```

On AWS:

1. A **principal** (user or role) makes a request: an **action** on a **resource**.
2. IAM collects all policies that apply.
3. Everything is **denied by default**.
4. An **explicit allow** in a policy permits it.
5. An **explicit deny** anywhere always wins.

## 5. Important Components

| Concept | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| Human identity | IAM Identity Center user (or IAM user) | Google account / Cloud Identity user | Microsoft Entra ID user |
| Group | Group | Google group | Entra ID group |
| Identity for programs | IAM role | Service account | Managed identity |
| Permission set | Policy (JSON) | Role (set of permissions) | Role definition |
| Granting it | Attach policy to user/group/role | IAM binding on a resource | Role assignment at a scope |

| Term | Meaning in plain English |
| --- | --- |
| Principal | Who is asking: a user, role or service account. |
| Action | What they want to do, like `s3:GetObject`. |
| Resource | What they want to do it to, identified on AWS by an **ARN** (Amazon Resource Name). |
| Policy | A document listing allowed or denied actions on resources. |
| Role | An identity without a password, assumed temporarily by a person, a service or a program. |
| Temporary credentials | Short-lived keys issued when a role is assumed. |

## 6. Technical Explanation

An AWS IAM policy allowing read-only access to one bucket:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListTheBucket",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::cm-photos-example"
    },
    {
      "Sid": "ReadObjects",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::cm-photos-example/*"
    }
  ]
}
```

- `"Version": "2012-10-17"` is the policy language version, not a date you change.
- Listing applies to the **bucket** ARN. Reading applies to **objects**, `bucket/*`. Mixing these up is a classic mistake.
- **Roles for workloads:** an EC2 instance gets a role through an **instance profile**. The AWS SDKs fetch temporary credentials from instance metadata automatically. No keys in code.
- **Google Cloud** grants roles (for example `roles/storage.objectViewer`) to principals on a resource, and permissions inherit down from organization to folder to project.
- **Azure RBAC** assigns roles (for example **Storage Blob Data Reader**) at a scope: management group, subscription, resource group or resource.

## 7. Practical Example

A photo app runs on EC2 and must read photos from one bucket.

- Bad: create an IAM user, generate an access key, paste it into the app's config file. If the file leaks, anyone can read the photos until someone notices.
- Good: create a role with the read-only policy above, attach it to the instance. The app's SDK gets short-lived credentials automatically. Nothing secret sits on disk.

## 8. Commands and Code

Validate the policy file locally (tested on Ubuntu 22.04, Python 3.10):

```bash
cat > read-photos-policy.json <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {"Sid": "ListTheBucket", "Effect": "Allow", "Action": "s3:ListBucket",
     "Resource": "arn:aws:s3:::cm-photos-example"},
    {"Sid": "ReadObjects", "Effect": "Allow", "Action": "s3:GetObject",
     "Resource": "arn:aws:s3:::cm-photos-example/*"}
  ]
}
EOF
python3 -m json.tool read-photos-policy.json > /dev/null && echo "valid JSON"
```

Create a role an EC2 instance can use:

> Untested in the reference environment: needs an AWS account. IAM is free. Commands follow the AWS CLI reference.

```bash
cat > ec2-trust.json <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{"Effect": "Allow", "Principal": {"Service": "ec2.amazonaws.com"}, "Action": "sts:AssumeRole"}]
}
EOF

aws iam create-role --role-name cm-photo-reader --assume-role-policy-document file://ec2-trust.json
aws iam put-role-policy --role-name cm-photo-reader --policy-name read-photos \
  --policy-document file://read-photos-policy.json
aws iam create-instance-profile --instance-profile-name cm-photo-reader
aws iam add-role-to-instance-profile --instance-profile-name cm-photo-reader --role-name cm-photo-reader

# Ask IAM what the policy would allow, without touching any bucket
ROLE_ARN=$(aws iam get-role --role-name cm-photo-reader --query Role.Arn --output text)
aws iam simulate-principal-policy --policy-source-arn $ROLE_ARN \
  --action-names s3:GetObject s3:DeleteObject \
  --resource-arns arn:aws:s3:::cm-photos-example/cat.jpg \
  --query "EvaluationResults[].[EvalActionName,EvalDecision]" --output table
```

Google Cloud and Azure equivalents for "read-only on one bucket":

```bash
gcloud storage buckets add-iam-policy-binding gs://<bucket> \
  --member=serviceAccount:<sa-name>@<project-id>.iam.gserviceaccount.com --role=roles/storage.objectViewer

az role assignment create --assignee <principal-id> --role "Storage Blob Data Reader" \
  --scope /subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Storage/storageAccounts/<account>
```

## 9. Expected Output

```text
valid JSON
```

From the policy simulator:

```text
-------------------------------------
|      SimulatePrincipalPolicy      |
+------------------+----------------+
|  s3:GetObject    |  allowed       |
|  s3:DeleteObject |  implicitDeny  |
+------------------+----------------+
```

`implicitDeny` means no policy allows it, so it is denied by default.

## 10. Real-World Application

- People sign in through single sign-on and get roles per account.
- Every application, CI pipeline and function runs with its own role or service account.
- Security teams review policies with wildcards (`"Action": "*"`) first.
- CI/CD systems use **workload identity federation** (for example GitHub Actions OIDC) to get cloud credentials without stored keys (Day 59).

## 11. Common Mistakes

- **`"Action": "*"` and `"Resource": "*"`** "to make it work".
- **Long-lived access keys** in code, CI variables or laptops.
- **Wrong resource ARN** for list versus get on S3.
- **Granting roles at the project or subscription level** when the bucket level would do.
- **Never removing access** when people change teams.

## 12. Security and Best Practices

- Least privilege: start narrow, add permissions when a real error shows they are needed.
- Roles and service accounts for programs. No access keys if you can avoid them.
- MFA for all humans. Groups for permissions, not individual users.
- Review unused permissions. AWS IAM Access Analyzer, Google's IAM Recommender and Microsoft Entra access reviews help.

## 13. Hands-on Exercise

1. Write a policy that allows uploading (`s3:PutObject`) only under `uploads/` in one bucket. Validate the JSON.
2. Create the `cm-photo-reader` role and run the simulator for `s3:GetObject`, `s3:PutObject` and `s3:ListBucket`.
3. Explain in one sentence why `s3:ListBucket` needs the bucket ARN without `/*`.
4. Clean up.

## Cleanup

```bash
aws iam remove-role-from-instance-profile --instance-profile-name cm-photo-reader --role-name cm-photo-reader
aws iam delete-instance-profile --instance-profile-name cm-photo-reader
aws iam delete-role-policy --role-name cm-photo-reader --policy-name read-photos
aws iam delete-role --role-name cm-photo-reader
```

## 14. Knowledge Check

1. What is the difference between authentication and authorization?
2. On AWS, what happens when no policy mentions an action?
3. Which wins, an allow or an explicit deny?
4. Why should an app on EC2 use a role instead of an access key?
5. What are the Google Cloud and Azure names for "an identity for a program"?

<details>
<summary>Answers</summary>

1. Authentication proves who you are. Authorization decides what you may do.
2. It is denied (implicit deny).
3. The explicit deny.
4. Role credentials are short-lived and delivered automatically, so no long-lived secret can leak from code or disk.
5. Service account (Google Cloud) and managed identity (Azure).

</details>

Exercise 1 resource: `arn:aws:s3:::<bucket>/uploads/*`.

## 15. Summary

- IAM controls who can do what to which resource.
- Default deny. Explicit allow grants. Explicit deny always wins.
- Roles, service accounts and managed identities give programs short-lived credentials.
- Least privilege and no long-lived keys.

## 16. Further Learning

- [AWS IAM user guide](https://docs.aws.amazon.com/IAM/latest/UserGuide/introduction.html)
- [Google Cloud IAM overview](https://cloud.google.com/iam/docs/overview)
- [Azure RBAC overview](https://learn.microsoft.com/azure/role-based-access-control/overview)
- Next: [Day 28: Managed Databases](day-28-managed-databases.md)

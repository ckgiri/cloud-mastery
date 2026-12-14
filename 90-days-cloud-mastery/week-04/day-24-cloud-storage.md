# What Are Object, Block and File Storage?

> **Day:** 24 of 90 · **Time:** 90 minutes · **Level:** Beginner
> **Previous:** [Day 23](day-23-virtual-machines-in-the-cloud.md) · **Next:** [Day 25: Cloud Networking](day-25-cloud-networking-vpcs.md)
>
> **Cost warning:** this lab stores a few small files in object storage. The cost is tiny (fractions of a cent) and often inside free tier limits, but it is not zero. Delete the bucket at the end.

## Learning Objectives

After this lesson you will be able to:

- Explain object, block and file storage, and when to use each.
- Name each type's service on AWS, Google Cloud and Azure.
- Create a private bucket, upload a file and share it safely with a time-limited link.
- Explain storage classes and lifecycle rules.

## 1. Simple Explanation

Cloud providers offer three main kinds of storage:

- **Block storage** is a virtual hard disk attached to one VM. The VM formats it and uses it like a normal disk. Example: AWS EBS.
- **File storage** is a shared folder that many servers can open at the same time over the network. Example: AWS EFS.
- **Object storage** keeps files ("objects") in a flat container called a **bucket**, reached over HTTPS. Example: Amazon S3.

## 2. Real-Life Example

- **Block storage** is the hard drive inside your own laptop. Fast, only your laptop uses it.
- **File storage** is a shared drive at the office. Everyone opens the same folders.
- **Object storage** is a huge warehouse with a numbered shelf for every box. You do not walk around inside it. You hand over a box at the counter and get a ticket (the key); later you give the ticket and get the box back.

## 3. Why Do We Need It?

Different jobs need different storage:

| Job | Best fit | Why |
| --- | --- | --- |
| VM boot disk, a database's data files | Block | Low latency, behaves like a local disk |
| Many web servers sharing uploaded files | File | Same folder visible to all servers |
| Images, videos, backups, logs, static websites | Object | Practically unlimited, cheap, reachable over HTTPS |

Object storage is the most used cloud storage. It is designed for very high durability. Amazon S3, for example, is designed for 99.999999999% (eleven nines) durability.

## 4. How Does It Work?

```mermaid
flowchart LR
    subgraph Block
        VM1[VM] --- EBS[(Disk)]
    end
    subgraph File
        VMa[VM A] --- NFS[(Shared file system)]
        VMb[VM B] --- NFS
    end
    subgraph Object
        App[Any app or browser] -->|"HTTPS: PUT / GET"| B[(Bucket: photos/cat.jpg)]
    end
```

Object storage works through an API:

1. Create a **bucket** in a region. Bucket names are globally unique on AWS and Google Cloud.
2. **PUT** an object with a key such as `photos/2026/cat.jpg`. The `/` only looks like folders; the key is one long name.
3. **GET** it back by key.
4. Access is controlled by IAM policies and bucket settings, **private by default** on current AWS, Google Cloud and Azure defaults.

## 5. Important Components

| Type | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| Block | EBS (Elastic Block Store) | Persistent Disk / Hyperdisk | Managed Disks |
| File | EFS (Linux), FSx | Filestore | Azure Files |
| Object | S3 | Cloud Storage | Blob Storage |

| Term | Meaning in plain English |
| --- | --- |
| Bucket / container | The top-level holder for objects. Azure calls it a container, inside a storage account. |
| Object | A file plus metadata, stored under a key. |
| Storage class / tier | Price level: frequent access costs more to store, cheap archive tiers cost more to read. |
| Lifecycle rule | Automatic action, such as "move to archive after 90 days, delete after 1 year". |
| Versioning | Keeps old versions when an object is overwritten or deleted. |
| Presigned / signed URL | A link that gives temporary access to one private object. |
| Snapshot | A point-in-time copy of a block disk. |

## 6. Technical Explanation

- **Durability vs availability:** durability is "will my data still exist?". Availability is "can I read it right now?". They are different numbers.
- **Storage classes (examples):** S3 Standard, S3 Standard-IA, S3 Glacier tiers; Cloud Storage Standard, Nearline, Coldline, Archive; Azure Hot, Cool, Cold, Archive. Archive tiers can have minimum storage periods and retrieval fees.
- **Block disks live in one zone** (on most types). To move one to another zone, snapshot it and restore.
- **Object storage is not a file system.** Changing one byte means rewriting the whole object. Do not run a database on it.
- **Consistency:** S3 gives strong read-after-write consistency for all operations since December 2020.

## 7. Practical Example

A photo-sharing app:

- User uploads go straight to object storage, using a presigned URL so the app server never handles the large file.
- A lifecycle rule moves photos older than a year to a cheaper class.
- The database (on block storage, or a managed database) stores only the object key, such as `users/42/photo-881.jpg`.
- A CDN in front of the bucket serves popular photos quickly (Day 80).

## 8. Commands and Code

> Untested in the reference environment: needs a cloud account. Commands follow the official CLI references. Bucket names must be globally unique, so add something random.

### AWS

```bash
BUCKET=cm-day24-<your-initials>-$RANDOM
REGION=ap-south-1

aws s3 mb s3://$BUCKET --region $REGION                 # make bucket
echo "Hello from object storage" > hello.txt
aws s3 cp hello.txt s3://$BUCKET/notes/hello.txt         # upload
aws s3 ls s3://$BUCKET --recursive                       # list

# Try to read it anonymously: should be refused (private by default)
curl -s -o /dev/null -w "%{http_code}\n" https://$BUCKET.s3.$REGION.amazonaws.com/notes/hello.txt

# Share it safely for 5 minutes
URL=$(aws s3 presign s3://$BUCKET/notes/hello.txt --expires-in 300)
curl -s "$URL"
```

### Google Cloud and Azure

```bash
# Google Cloud
gcloud storage buckets create gs://$BUCKET --location=asia-south1 --uniform-bucket-level-access
gcloud storage cp hello.txt gs://$BUCKET/notes/hello.txt
gcloud storage ls --recursive gs://$BUCKET

# Azure
az group create --name cm-rg --location centralindia
az storage account create --name <uniquename> --resource-group cm-rg --sku Standard_LRS --allow-blob-public-access false
az storage container create --account-name <uniquename> --name notes --auth-mode login
az storage blob upload --account-name <uniquename> --container-name notes --name hello.txt --file hello.txt --auth-mode login
```

Using `--auth-mode login` on Azure requires your user to hold a data role such as **Storage Blob Data Contributor** on the account.

## 9. Expected Output

```text
make_bucket: cm-day24-ab-12345
upload: ./hello.txt to s3://cm-day24-ab-12345/notes/hello.txt
2026-12-14 10:20:11         26 notes/hello.txt
403
Hello from object storage
```

- `403`: anonymous access is denied. This is what you want.
- The presigned URL works for 5 minutes, then returns `403` too.

## 10. Real-World Application

- Static websites and their assets (Project 1 and Day 80).
- Backups and log archives, with lifecycle rules to cut cost.
- Data lakes: analytics tools read huge datasets directly from object storage.
- Terraform remote state lives in a bucket (Day 39).

## 11. Common Mistakes

- **Making a bucket public to share one file.** Use a presigned URL.
- **Running a database on object storage or file storage.** Use block storage or a managed database.
- **Forgetting snapshots and old object versions** in cleanup. They keep costing money.
- **Archiving data you read often.** Retrieval fees can exceed the storage savings.

## 12. Security and Best Practices

- Keep account-level public access blocking on.
- Turn on versioning for important buckets, so deleted or overwritten data can be recovered.
- Grant access with IAM roles, never by sharing access keys.
- Encryption at rest is on by default for S3, Cloud Storage and Azure Storage. Decide who may use the keys (Day 62).

## 13. Hands-on Exercise

1. Create a bucket, upload three files into two "folders", and list them.
2. Confirm anonymous access returns `403`.
3. Create a presigned URL valid for 60 seconds. Open it, wait, and open it again.
4. Read about one lifecycle rule example in your provider's documentation and write one for "delete objects under `logs/` after 30 days".

## Cleanup

```bash
# AWS: delete all objects, then the bucket
aws s3 rb s3://$BUCKET --force

# Google Cloud
gcloud storage rm --recursive gs://$BUCKET

# Azure
az group delete --name cm-rg --yes
```

## 14. Knowledge Check

1. Which storage type would you use for a VM's boot disk?
2. Which type lets many servers share the same folder?
3. Why is object storage good for images and backups?
4. How do you share one private object for 10 minutes?
5. What is the difference between durability and availability?

<details>
<summary>Answers</summary>

1. Block storage.
2. File storage.
3. It is cheap, practically unlimited, highly durable and reachable over HTTPS from anywhere you allow.
4. Create a presigned (signed) URL with a 10-minute expiry.
5. Durability is whether the data survives. Availability is whether you can read it right now.

</details>

## 15. Summary

- Block = a disk for one VM. File = a shared folder. Object = files in buckets over HTTPS.
- Buckets are private by default. Keep them that way and share with signed URLs.
- Storage classes and lifecycle rules control cost.
- Clean up objects, versions and snapshots.

## 16. Further Learning

- [Amazon S3 user guide](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html)
- [Google Cloud Storage documentation](https://cloud.google.com/storage/docs)
- [Azure Blob Storage introduction](https://learn.microsoft.com/azure/storage/blobs/storage-blobs-introduction)
- Next: [Day 25: Cloud Networking](day-25-cloud-networking-vpcs.md)

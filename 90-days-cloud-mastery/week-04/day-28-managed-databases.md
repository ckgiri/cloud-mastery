# What Is a Managed Database?

> **Day:** 28 of 90 · **Time:** 90 minutes · **Level:** Beginner to Intermediate
> **Previous:** [Day 27](day-27-cloud-iam.md) · **Next:** [Day 29: Serverless Functions](../week-05/day-29-serverless-functions.md)
>
> **Cost warning:** managed databases bill per hour while they exist, even when idle. The smallest sizes may fall inside free tier or credits for new accounts. Delete the database the same day.

## Learning Objectives

After this lesson you will be able to:

- Explain what a managed database service does for you.
- Name the managed SQL services on AWS, Google Cloud and Azure.
- Explain backups, Multi-AZ standby and read replicas.
- Create a small private database and connect to it safely.

## 1. Simple Explanation

A **database** stores data in an organized way so applications can find and change it quickly. Most business apps use a **relational (SQL) database** such as PostgreSQL or MySQL, which stores data in tables with rows and columns.

A **managed database** is one where the cloud provider runs the database server for you. You pick the engine, size and settings. The provider installs it, patches it, backs it up and can replace failed hardware automatically.

## 2. Real-Life Example

Running your own database is like owning a car: you handle servicing, tyres, insurance and breakdowns.

A managed database is like a car lease with full service: you still drive (design tables, write queries, control who has keys), but the company handles maintenance and gives you a replacement if it breaks down.

## 3. Why Do We Need It?

Running a database well is hard work:

- Installing and tuning the server.
- Applying security patches without losing data.
- Taking backups, and proving they restore.
- Keeping a standby copy ready for hardware failure.

Managed services do most of this. Your team focuses on data design and queries.

## 4. How Does It Work?

```mermaid
flowchart LR
    APP[App servers in private subnets] -->|"TCP 5432, from sg-app only"| P[(Primary DB<br/>zone a)]
    P -->|synchronous copy| S[(Standby<br/>zone b)]
    P -->|asynchronous copy| R[(Read replica)]
    P -->|automated daily| B[Backups and logs]
```

1. You choose the engine (PostgreSQL, MySQL, SQL Server and others), version, size and storage.
2. The provider creates the database in **your VPC's private subnets** (Day 25).
3. Your app connects with a hostname (an **endpoint**), a port and credentials.
4. Automated **backups** run daily, plus transaction logs, so you can restore to a point in time.
5. With **Multi-AZ / high availability**, a standby in another zone takes over if the primary fails. The endpoint name stays the same.
6. **Read replicas** copy data asynchronously for read-heavy work.

## 5. Important Components

| Service | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| Managed PostgreSQL / MySQL | Amazon RDS, Amazon Aurora | Cloud SQL, AlloyDB (PostgreSQL) | Azure Database for PostgreSQL / for MySQL (flexible server) |
| Managed SQL Server | RDS for SQL Server | Cloud SQL for SQL Server | Azure SQL Database |
| Managed NoSQL key-value / document | DynamoDB, DocumentDB | Firestore, Bigtable | Cosmos DB |
| Managed cache | ElastiCache | Memorystore | Azure Cache for Redis |

| Term | Meaning in plain English |
| --- | --- |
| Engine | The database software: PostgreSQL, MySQL, SQL Server. |
| Endpoint | The hostname your app connects to. |
| Instance class | The size (CPU and RAM) of the database server. |
| Multi-AZ / HA | A standby copy in another zone with automatic failover. |
| Read replica | A read-only copy for spreading read traffic. |
| Point-in-time recovery (PITR) | Restore the database to any second within the backup window. |
| RPO / RTO | How much data you may lose / how long recovery may take (Day 73). |

## 6. Technical Explanation

- **Standby is not a replica you can read** on all services. On standard RDS Multi-AZ, the standby only takes over on failure. Read replicas are a separate feature.
- **Failover takes time**, typically tens of seconds to a few minutes. Apps must reconnect. Connection retry logic matters.
- **Replication lag:** read replicas can be slightly behind. Do not read from a replica right after a write if the user must see it.
- **Storage grows, but rarely shrinks.** Choose sizes carefully and use autoscaling storage where offered.
- **What you still own:** schema, queries, indexes, users and passwords, network access, encryption choices, and testing restores.

## 7. Practical Example

An online shop uses PostgreSQL on RDS:

- `db.t4g.micro` for development, a larger class for production.
- Multi-AZ on in production, off in development (half the cost).
- 7-day automated backups in development, 35 days in production.
- Placed in the private `db-a` and `db-b` subnets from Day 25, reachable only from `sg-app` (Day 26).
- The password is stored in a secrets manager (Day 64), not in code.

## 8. Commands and Code

> Untested in the reference environment: needs an AWS account and creates a billable database. Commands follow the AWS CLI reference.

```bash
REGION=ap-south-1

# A subnet group tells RDS which private subnets to use (at least two zones)
aws rds create-db-subnet-group --region $REGION --db-subnet-group-name cm-db-subnets \
  --db-subnet-group-description "Cloud Mastery" --subnet-ids <db-subnet-a> <db-subnet-b>

# Create a small PostgreSQL database. RDS generates and stores the password in Secrets Manager.
aws rds create-db-instance --region $REGION \
  --db-instance-identifier cm-postgres \
  --engine postgres --db-instance-class db.t4g.micro \
  --allocated-storage 20 --storage-encrypted \
  --master-username cmadmin --manage-master-user-password \
  --db-subnet-group-name cm-db-subnets --vpc-security-group-ids <sg-db> \
  --no-publicly-accessible --backup-retention-period 1 \
  --tags Key=project,Value=cloud-mastery

aws rds wait db-instance-available --region $REGION --db-instance-identifier cm-postgres
aws rds describe-db-instances --region $REGION --db-instance-identifier cm-postgres \
  --query "DBInstances[0].[Endpoint.Address,Endpoint.Port,PubliclyAccessible,MultiAZ]" --output text
```

Connect from a VM inside the VPC (for example the Day 23 VM with `sg-app`):

```bash
sudo apt install -y postgresql-client
psql "host=<endpoint> port=5432 dbname=postgres user=cmadmin sslmode=require"
```

Inside `psql`, practise SQL:

```sql
CREATE TABLE orders (id serial PRIMARY KEY, item text NOT NULL, price numeric(8,2));
INSERT INTO orders (item, price) VALUES ('Sourdough', 4.50), ('Croissant', 2.20);
SELECT * FROM orders;
```

## 9. Expected Output

```text
cm-postgres.abc123example.ap-south-1.rds.amazonaws.com  5432    False   False
```

- The columns are endpoint, port, publicly accessible and Multi-AZ. Your endpoint will differ.
- `PubliclyAccessible False`: not reachable from the internet. Good.
- `MultiAZ False`: fine for a lab, not for production.

```text
 id |   item    | price
----+-----------+-------
  1 | Sourdough |  4.50
  2 | Croissant |  2.20
(2 rows)
```

## 10. Real-World Application

- Most cloud web applications use a managed relational database.
- Teams test restores regularly, because a backup that has never been restored is only a hope.
- Read replicas serve reports and dashboards without slowing the main database.

## 11. Common Mistakes

- **Publicly accessible databases.** Keep `--no-publicly-accessible` and private subnets.
- **Passwords in code.** Use a secrets manager.
- **No Multi-AZ in production.** One zone failure becomes an outage.
- **Never testing restores.**
- **Forgetting that stopped RDS instances restart automatically** after 7 days on AWS. Delete lab databases.

## 12. Security and Best Practices

- Private subnets, security group access from the app tier only.
- Encryption at rest on, and TLS for connections (`sslmode=require`).
- One database user per application, with only the rights it needs. Do not use the admin user in apps.
- Turn on deletion protection for production.
- This lab is educational. Production also needs monitoring, parameter tuning and a restore plan.

## 13. Hands-on Exercise

1. Create the database, connect from a VM in the VPC, create the `orders` table.
2. Try connecting from your laptop. Explain why it fails.
3. Find the automated backup in the console. Read how point-in-time restore works.
4. Delete everything.

## Cleanup

```bash
aws rds delete-db-instance --region $REGION --db-instance-identifier cm-postgres \
  --skip-final-snapshot --delete-automated-backups
aws rds wait db-instance-deleted --region $REGION --db-instance-identifier cm-postgres
aws rds delete-db-subnet-group --region $REGION --db-subnet-group-name cm-db-subnets
```

`--skip-final-snapshot` is fine for a lab. In production, always keep a final snapshot.

## 14. Knowledge Check

1. Name three jobs a managed database does for you.
2. What does Multi-AZ give you?
3. What is a read replica for?
4. Why must the database not be publicly accessible?
5. Name the managed PostgreSQL service on each of the three providers.

<details>
<summary>Answers</summary>

1. Any three: installation, patching, backups, failover, hardware replacement, monitoring basics.
2. A standby in another zone with automatic failover.
3. Spreading read-only traffic, such as reports, away from the primary.
4. So it cannot be attacked directly from the internet. Only the app tier needs to reach it.
5. Amazon RDS for PostgreSQL (or Aurora), Google Cloud SQL for PostgreSQL (or AlloyDB), Azure Database for PostgreSQL.

</details>

## 15. Summary

- Managed databases hand patching, backups and failover to the provider.
- You still own schema, access, encryption choices and restore testing.
- Multi-AZ protects against zone failure. Read replicas spread reads.
- Keep databases private and passwords out of code.

## 16. Further Learning

- [Amazon RDS user guide](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Welcome.html)
- [Cloud SQL documentation](https://cloud.google.com/sql/docs)
- [Azure Database for PostgreSQL](https://learn.microsoft.com/azure/postgresql/)
- [PostgreSQL tutorial (official)](https://www.postgresql.org/docs/current/tutorial.html)
- Next: [Day 29: Serverless Functions](../week-05/day-29-serverless-functions.md)

# 90-Day Roadmap

This is the full day-by-day plan. Linked days are written. Unlinked days are planned and listed in [PROJECT-PROGRESS.md](../PROJECT-PROGRESS.md).

Each block of 15 days ends with a project that uses what you learned.

## Days 1 to 15: Foundations

Goal: understand the computer, the operating system and the network that every cloud service is built on. Everything runs on your own computer at no cost.

| Day | Lesson | You will be able to |
| --- | --- | --- |
| 1 | [How computers work](week-01/day-01-how-computers-work.md) | Name CPU, RAM and storage and check them on your machine |
| 2 | [Operating systems](week-01/day-02-operating-systems.md) | Explain what an OS does and install Ubuntu (WSL, VM or cloud shell) |
| 3 | [The command line](week-01/day-03-command-line.md) | Run commands, read help pages and use options |
| 4 | [Files and directories](week-01/day-04-files-and-directories.md) | Move around the Linux file system and manage files |
| 5 | [Servers and client-server](week-01/day-05-servers-and-client-server.md) | Run a small web server and connect to it as a client |
| 6 | [How the internet works](week-01/day-06-how-the-internet-works.md) | Trace the path a request takes across networks |
| 7 | [IP addresses](week-01/day-07-ip-addresses.md) | Tell public from private and IPv4 from IPv6, read CIDR |
| 8 | [DNS](week-02/day-08-dns.md) | Look up records and explain DNS resolution |
| 9 | [HTTP and HTTPS](week-02/day-09-http-and-https.md) | Read requests, responses and status codes |
| 10 | [TCP, UDP and ports](week-02/day-10-tcp-udp-and-ports.md) | See which ports are open and explain why |
| 11 | [Users, groups and permissions](week-02/day-11-users-groups-and-permissions.md) | Read and change Linux file permissions safely |
| 12 | [Processes and services](week-02/day-12-processes-and-services.md) | Find, stop and manage running programs |
| 13 | [SSH](week-02/day-13-ssh.md) | Create a key pair and log in to a server securely |
| 14 | [Virtualization](week-02/day-14-virtualization.md) | Explain virtual machines and hypervisors |
| 15 | [Bash scripting basics](week-03/day-15-bash-scripting-basics.md) | Write a script that checks a server's health |

Project 1: Deploy Your First Website (coming soon).

## Days 16 to 30: Cloud Fundamentals

Goal: understand what the cloud sells and use the three big providers safely.

| Day | Lesson |
| --- | --- |
| 16 | [What is cloud computing, and why companies use it](week-03/day-16-what-is-cloud-computing.md) |
| 17 | [IaaS, PaaS and SaaS](week-03/day-17-iaas-paas-saas.md) |
| 18 | [Public, private and hybrid cloud](week-03/day-18-public-private-hybrid-cloud.md) |
| 19 | [Regions and availability zones](week-03/day-19-regions-and-availability-zones.md) |
| 20 | [Cloud pricing, free tiers and budget alerts](week-03/day-20-cloud-pricing-and-budgets.md) |
| 21 | [The shared responsibility model](week-03/day-21-shared-responsibility-model.md) |
| 22 | [Creating cloud accounts safely: MFA, root user, billing alarms](week-04/day-22-creating-cloud-accounts-safely.md) |
| 23 | [Compute: virtual machines in the cloud (EC2, Compute Engine, Azure VMs)](week-04/day-23-virtual-machines-in-the-cloud.md) |
| 24 | [Storage: object, block and file storage (S3, Cloud Storage, Blob Storage)](week-04/day-24-cloud-storage.md) |
| 25 | [Cloud networking: VPCs, subnets and route tables](week-04/day-25-cloud-networking-vpcs.md) |
| 26 | [Firewalls in the cloud: security groups and firewall rules](week-04/day-26-cloud-firewalls.md) |
| 27 | [Identity in the cloud: IAM users, roles and policies](week-04/day-27-cloud-iam.md) |
| 28 | [Managed databases (RDS, Cloud SQL, Azure SQL)](week-04/day-28-managed-databases.md) |
| 29 | [Serverless functions (Lambda, Cloud Run functions, Azure Functions)](week-05/day-29-serverless-functions.md) |
| 30 | [Comparing AWS, Google Cloud and Azure](week-05/day-30-comparing-cloud-providers.md) |

Project 2: Build Your First Cloud Server.

## Days 31 to 45: Infrastructure and Automation

Goal: create and change infrastructure with code in place of clicks.

| Day | Lesson |
| --- | --- |
| 31 | Infrastructure as Code: why clicking does not scale |
| 32 | YAML and JSON for engineers |
| 33 | Git for infrastructure work |
| 34 | Terraform basics: providers and resources |
| 35 | Terraform variables and outputs |
| 36 | Terraform state |
| 37 | Terraform plan, apply and destroy safely |
| 38 | Terraform modules |
| 39 | Remote backends and state locking |
| 40 | Workspaces and multiple environments |
| 41 | Python for cloud engineers |
| 42 | Calling cloud APIs with the CLI and Python SDKs |
| 43 | Configuration management with Ansible |
| 44 | Ansible playbooks and roles |
| 45 | Review: Terraform plus Ansible together |

Project 3: Automate Infrastructure with Terraform.

## Days 46 to 60: Containers and DevOps

Goal: package applications in containers and ship them with pipelines.

| Day | Lesson |
| --- | --- |
| 46 | Containers versus virtual machines |
| 47 | Docker images and containers |
| 48 | Writing a Dockerfile |
| 49 | Volumes and networks |
| 50 | Docker Compose |
| 51 | Container registries |
| 52 | Kubernetes architecture |
| 53 | Pods and Deployments |
| 54 | Services and Ingress |
| 55 | ConfigMaps and Secrets |
| 56 | Scaling in Kubernetes |
| 57 | Helm |
| 58 | DevOps and continuous integration |
| 59 | GitHub Actions pipelines |
| 60 | Deployment strategies and rollbacks |

Project 4: Containerize and Deploy an Application.

## Days 61 to 75: Security and Production Engineering

Goal: keep systems secure, visible and affordable.

| Day | Lesson |
| --- | --- |
| 61 | Least privilege in practice |
| 62 | Encryption at rest and in transit |
| 63 | TLS certificates |
| 64 | Secrets management |
| 65 | Network security and Zero Trust |
| 66 | Vulnerability management and image scanning |
| 67 | Logging |
| 68 | Metrics and Prometheus |
| 69 | Dashboards with Grafana |
| 70 | Distributed tracing and observability |
| 71 | SRE basics: SLIs, SLOs and error budgets |
| 72 | Incident management |
| 73 | Backups and disaster recovery |
| 74 | High availability |
| 75 | FinOps and cost optimization |

Project 5: Build a Cloud Monitoring Platform.

## Days 76 to 90: Cloud Architecture and Final Project

Goal: design systems and explain the trade-offs.

| Day | Lesson |
| --- | --- |
| 76 | Architecture fundamentals and trade-offs |
| 77 | Three-tier architecture |
| 78 | Monoliths and microservices |
| 79 | Load balancing and auto scaling |
| 80 | Caching architecture |
| 81 | Message queues and event-driven design |
| 82 | API gateways |
| 83 | Database architecture: replicas, sharding, read scaling |
| 84 | Fault tolerance and failure scenarios |
| 85 | Multi-region and multi-cloud |
| 86 | System design method |
| 87 | Final project: requirements and design |
| 88 | Final project: build the infrastructure |
| 89 | Final project: deploy, monitor and test failure |
| 90 | Final project: review, cleanup and next steps |

Project 6: Design and Deploy a Production-Style E-commerce Architecture.

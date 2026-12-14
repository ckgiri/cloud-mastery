<div align="center">

# Cloud Mastery

**Understand. Build. Master.**

Learn cloud engineering from zero, in simple English, with commands you can run and projects you can show.

[![Docs checks](https://github.com/ckgiri/cloud-mastery/actions/workflows/docs.yml/badge.svg)](https://github.com/ckgiri/cloud-mastery/actions/workflows/docs.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

[Start Day 1](90-days-cloud-mastery/week-01/day-01-how-computers-work.md) · [90-Day Roadmap](90-days-cloud-mastery/ROADMAP.md) · [Learning Paths](LEARNING-PATHS.md) · [Glossary](glossary/README.md)

</div>

---

## Why this course exists

Most cloud material assumes you already know what a port, a subnet or a kernel is. Beginners copy commands, the commands work, and nothing is learned.

Cloud Mastery starts one step earlier. Every lesson explains **what** a thing is, **why** it exists, and **how** it works, before you type a single command. Then you run real commands and compare your output with ours.

Here is the style, taken from [Day 8: DNS](90-days-cloud-mastery/week-02/day-08-dns.md):

> DNS helps your computer find the IP address of a website.
>
> DNS is like the contacts list on your phone. You tap "Mum" instead of remembering her phone number. Similarly, you type `google.com` instead of remembering its IP address.

Then the lesson goes deeper: resolvers, record types, TTLs, a `dig +trace` walkthrough, and the subdomain takeover risk.

## Who it is for

| You are... | Start with |
| --- | --- |
| New to IT, never used a terminal | [Day 1: How Computers Work](90-days-cloud-mastery/week-01/day-01-how-computers-work.md) |
| A student learning cloud computing | [The 90-day program](90-days-cloud-mastery/README.md) |
| A developer moving into cloud or DevOps | [Developer path](LEARNING-PATHS.md#path-2-developer-to-cloud-engineer) |
| A sysadmin moving to the cloud | [Sysadmin path](LEARNING-PATHS.md#path-3-sysadmin-to-cloud-engineer) |
| An engineer aiming for architect | [Architect path](LEARNING-PATHS.md#path-5-aspiring-cloud-architect) |

You need no prior knowledge. Every technical word is explained the first time it appears.

## Quick start

1. Get a Linux terminal. On Windows, run `wsl --install -d Ubuntu` in an administrator PowerShell. Other systems: see the [Study Guide](90-days-cloud-mastery/STUDY-GUIDE.md#getting-a-linux-terminal).
2. Copy the [Progress Tracker](90-days-cloud-mastery/PROGRESS-TRACKER.md) into your notes.
3. Open [Day 1](90-days-cloud-mastery/week-01/day-01-how-computers-work.md) and type every command yourself.

Days 1 to 15 run on your own computer. You need no cloud account and no credit card.

## The 90-day program

```mermaid
flowchart LR
    A["Days 1-15<br/>Foundations"] --> B["Days 16-30<br/>Cloud fundamentals"]
    B --> C["Days 31-45<br/>Infrastructure as code"]
    C --> D["Days 46-60<br/>Containers and DevOps"]
    D --> E["Days 61-75<br/>Security and production"]
    E --> F["Days 76-90<br/>Architecture"]
```

| Days | Block | You will learn | Project | Status |
| --- | --- | --- | --- | --- |
| 1 to 15 | Foundations | CPU and RAM, Linux, IP, DNS, HTTP, ports, permissions, SSH, Bash | Deploy your first website | ✅ Lessons ready |
| 16 to 30 | Cloud fundamentals | IaaS/PaaS/SaaS, regions, pricing, VMs, storage, VPCs, IAM on AWS, Google Cloud and Azure | Build your first cloud server | ✅ Lessons ready |
| 31 to 45 | Infrastructure and automation | Terraform, state, modules, Ansible, Python | Automate infrastructure with Terraform | 🛠️ Next |
| 46 to 60 | Containers and DevOps | Docker, Kubernetes, Helm, GitHub Actions, deployments | Containerize and deploy an app | Planned |
| 61 to 75 | Security and production | Encryption, secrets, Zero Trust, Prometheus, Grafana, SRE, FinOps | Build a monitoring platform | Planned |
| 76 to 90 | Architecture | Three-tier, microservices, caching, queues, high availability, system design | Production-style e-commerce architecture | Planned |

Each day takes 1 to 2 hours. Ninety days gives you a solid, practical start. Professional skill grows from building real things after that.

### What a lesson looks like

Every lesson follows the same 16-part [template](templates/LESSON-TEMPLATE.md):

| Understand | Practise | Check |
| --- | --- | --- |
| Simple explanation | Practical example | Common mistakes |
| Real-life example | Commands and code | Security and best practices |
| Why we need it | Expected output, line by line | Hands-on exercise |
| How it works, with a diagram | Real-world use | Five questions with hidden answers |

## Topic library

Use these folders as a reference, alongside or after the program. Each one links to the lessons that cover its topics.

| | Domain | | Domain |
| --- | --- | --- | --- |
| 01 | [Foundations](01-foundations/README.md) | 09 | [Infrastructure and Automation](09-infrastructure-and-automation/README.md) |
| 02 | [Networking](02-networking/README.md) | 10 | [Containers and Kubernetes](10-containers-and-kubernetes/README.md) |
| 03 | [Linux and Systems](03-linux-and-systems/README.md) | 11 | [DevOps and CI/CD](11-devops-and-cicd/README.md) |
| 04 | [Programming and Scripting](04-programming-and-scripting/README.md) | 12 | [Production Engineering](12-production-engineering/README.md) |
| 05 | [Cloud Fundamentals](05-cloud-fundamentals/README.md) | 13 | [Cloud Architecture](13-cloud-architecture/README.md) |
| 06 | [Cloud Platforms](06-cloud-platforms/README.md) | 14 | [Real-World Engineering](14-real-world-engineering/README.md) |
| 07 | [Databases and Storage](07-databases-and-storage/README.md) | 15 | [Career and Certifications](15-career-and-certifications/README.md) |
| 08 | [Cloud Security](08-cloud-security/README.md) | | |

More: [Projects](projects/README.md) · [Labs](labs/README.md) · [Cheatsheets](cheatsheets/README.md) · [Diagrams](diagrams/README.md) · [Resources](resources/README.md)

## How we keep it accurate

- **Commands are tested.** Lessons were run on Ubuntu 22.04. Anything we could not run is marked `Untested` with the reason.
- **Output is real.** Expected output comes from real runs, with usernames and secrets replaced.
- **Official docs come first.** Lessons link to AWS, Google Cloud, Azure, Ubuntu and MDN documentation.
- **Costs are visible.** Paid labs show a cost warning before the first command and end with cleanup steps.
- **CI checks every change.** GitHub Actions runs Markdown lint, spell check and link check on each pull request.

## FAQ

**Do I need to pay for anything?**
Days 1 to 21 are free. From Day 22 you use cloud free tiers. Every lab says what could cost money and how to delete it afterwards.

**AWS, Google Cloud or Azure?**
All three. Concepts are taught once, then each provider's version is shown. The [service comparison](06-cloud-platforms/README.md) maps equivalent services.

**Will this prepare me for certifications?**
It covers the concepts behind the entry-level exams (AWS Cloud Practitioner, Google Cloud Digital Leader, Azure AZ-900). See [Career and Certifications](15-career-and-certifications/README.md).

**Is it finished?**
Not yet. Lessons are written in tested batches. Progress is tracked in [PROJECT-PROGRESS.md](PROJECT-PROGRESS.md) and the plan is in [ROADMAP.md](ROADMAP.md).

## Contributing

Found a wrong command, a broken link or a confusing sentence? [Open an issue](https://github.com/ckgiri/cloud-mastery/issues/new/choose). Engineers, students and teachers are all welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

Report security problems privately through [SECURITY.md](SECURITY.md). Everyone follows the [Code of Conduct](CODE_OF_CONDUCT.md).

If this course helps you, star the repository so other learners can find it.

## License

[MIT](LICENSE). Third-party material keeps its own license and is credited where used.

Maintained by [C.K. Giri](https://github.com/ckgiri).

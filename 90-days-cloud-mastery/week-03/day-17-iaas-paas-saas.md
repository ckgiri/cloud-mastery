# What Are IaaS, PaaS and SaaS?

> **Day:** 17 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 16](day-16-what-is-cloud-computing.md) · **Next:** [Day 18: Public, Private and Hybrid Cloud](day-18-public-private-hybrid-cloud.md)

## Learning Objectives

After this lesson you will be able to:

- Explain IaaS, PaaS and SaaS with examples.
- Say who manages what in each model.
- Place serverless and containers-as-a-service in the picture.
- Choose a model for a simple business need.

## 1. Simple Explanation

Cloud services come in layers. The more the provider manages, the less you manage.

- **IaaS** (Infrastructure as a Service): you rent virtual machines, disks and networks. You install and run everything on top. Example: Amazon EC2.
- **PaaS** (Platform as a Service): you give the provider your code. The provider runs the servers, operating system and runtime. Example: Google App Engine, Azure App Service.
- **SaaS** (Software as a Service): you use finished software in a browser. Example: Gmail, Microsoft 365, Salesforce.

## 2. Real-Life Example

Think of getting dinner.

| Model | Dinner version | What you do |
| --- | --- | --- |
| On-premises | Grow vegetables, cook at home | Everything |
| IaaS | Rent a kitchen with an oven | Buy ingredients, cook, clean |
| PaaS | Order a meal kit | Follow the recipe, cook the last step |
| SaaS | Eat at a restaurant | Just eat |

## 3. Why Do We Need It?

Every layer you manage costs time: patching operating systems, upgrading runtimes, fixing disks. The models let a team choose how much control to keep and how much work to hand over.

- A team that needs full control (special software, custom OS settings) picks IaaS.
- A team that only wants to ship code picks PaaS.
- A team that only needs email or a CRM picks SaaS.

## 4. How Does It Work?

The stack of any application has the same layers. The model decides where the line between "provider" and "you" falls.

| Layer | On-prem | IaaS | PaaS | SaaS |
| --- | --- | --- | --- | --- |
| Data and user access | You | You | You | You (mostly) |
| Application | You | You | You | Provider |
| Runtime (Python, Java, Node.js) | You | You | Provider | Provider |
| Operating system | You | You | Provider | Provider |
| Virtualization | You | Provider | Provider | Provider |
| Servers, storage, network | You | Provider | Provider | Provider |
| Data centre building, power | You | Provider | Provider | Provider |

Notice the top row. Even in SaaS, **your data and who can access it are your responsibility**. Day 21 covers this in detail.

## 5. Important Components

| Model | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| IaaS: virtual machines | EC2 | Compute Engine | Virtual Machines |
| PaaS: run web apps | Elastic Beanstalk | App Engine | App Service |
| Serverless containers | App Runner, Fargate | Cloud Run | Container Apps |
| Functions (FaaS) | Lambda | Cloud Run functions | Azure Functions |
| SaaS (by the same companies) | Amazon WorkMail, Amazon Chime | Google Workspace | Microsoft 365 |

| Term | Meaning in plain English |
| --- | --- |
| Serverless | You run code without managing servers, and usually pay per request or per second of use. Servers still exist; the provider manages them. |
| FaaS | Functions as a Service: run small pieces of code when an event happens (Day 29). |
| CaaS | Containers as a Service: run containers without managing VMs (Day 46 onward). |
| Managed service | Any service where the provider runs the hard parts, such as a managed database. |

## 6. Technical Explanation

- The models are a spectrum, not three boxes. Serverless containers and functions sit between PaaS and SaaS.
- More managed usually means less flexibility. A PaaS might not support the exact language version you need, or might limit how long a request may run.
- More managed often costs more **per unit of compute**, but less in **engineering time**. Engineer time is usually the bigger cost.
- **Lock-in** increases as you move up. A plain VM moves between providers easily. A system built on one provider's PaaS and functions takes more work to move.

## 7. Practical Example

A small online shop needs: a website, a database, email for staff, and a payment page.

| Need | Sensible choice | Model |
| --- | --- | --- |
| Staff email | Google Workspace or Microsoft 365 | SaaS |
| Payments | Stripe or a similar payment provider | SaaS (API) |
| Website code | Cloud Run or App Service | PaaS / serverless |
| Database | Cloud SQL or Azure SQL | Managed service |

No VM is needed at all. A team of two can run this. If later they need a special image-processing tool that only installs on a full Linux server, they add one VM (IaaS) for that job.

## 8. Commands and Code

Today has no cloud commands. Instead, compare the work needed to run a tiny web app at two levels.

**IaaS style** (what you would run on a VM you manage, as in Days 11 to 15):

```bash
# Untested here: these run on a fresh Ubuntu VM, which you will create on Day 23.
sudo apt update && sudo apt upgrade -y     # you patch the OS
sudo apt install -y nginx                  # you install the web server
sudo systemctl enable --now nginx          # you manage the service
sudo cp -r ./site/* /var/www/html/         # you deploy the files
```

**PaaS / serverless style** (Cloud Run, shown as an example):

```bash
# Untested here: needs a Google Cloud project with billing. Covered properly on Day 29.
gcloud run deploy my-site --source . --region europe-west1 --allow-unauthenticated
```

One command. The provider builds the container, runs it, patches the OS and gives you an HTTPS address.

## 9. Expected Output

There is no output to check today. Compare the two blocks instead:

- IaaS: four steps, and you must repeat patching forever.
- PaaS: one step, and the provider patches. You accept the provider's limits in return.

## 10. Real-World Application

- Most companies use all three models at once.
- Architects choose the highest-level model that meets the requirements, because it reduces operational work. They drop to IaaS when they need control.
- Security teams review SaaS tools too, because company data lives in them.

## 11. Common Mistakes

- **Choosing VMs by habit.** Many web apps run better and cheaper on a PaaS or serverless service.
- **Thinking SaaS means "no responsibility".** You still manage users, passwords, MFA and data sharing settings.
- **Ignoring limits.** Read the PaaS limits (request timeout, memory, supported languages) before choosing it.

## 12. Security and Best Practices

- The more you manage, the more you must patch. An unpatched VM is a common way in for attackers.
- In SaaS, check sharing settings. Public links to documents and storage are a common source of data leaks.
- Turn on audit logs in SaaS tools where available.

## 13. Hands-on Exercise

1. Put these in IaaS, PaaS or SaaS: Dropbox, Azure Virtual Machines, Heroku, Google Compute Engine, Zoom, AWS Elastic Beanstalk, Slack.
2. For a food delivery app, list five components and pick a model for each. Explain one choice.
3. Name one reason a team might move from PaaS back to IaaS.

## 14. Knowledge Check

1. In IaaS, who patches the operating system?
2. Give one example of PaaS and one of SaaS.
3. What does "serverless" really mean?
4. Which responsibility stays with you in every model?
5. Why might a team choose PaaS even if it costs more per CPU hour?

<details>
<summary>Answers</summary>

1. You do.
2. PaaS: Google App Engine, Azure App Service, AWS Elastic Beanstalk. SaaS: Gmail, Microsoft 365, Salesforce, Zoom.
3. Servers still exist, but the provider manages them. You deploy code and usually pay per use.
4. Your data and who can access it.
5. It saves engineering time on patching and operations, which usually costs more than the extra compute.

</details>

Exercise 1 answers: SaaS: Dropbox, Zoom, Slack. IaaS: Azure Virtual Machines, Google Compute Engine. PaaS: Heroku, AWS Elastic Beanstalk.

## 15. Summary

- IaaS: you rent infrastructure and manage the OS up.
- PaaS: you bring code, the provider runs the platform.
- SaaS: you use finished software.
- Serverless and functions sit between PaaS and SaaS.
- Your data and access control are always your job.

## 16. Further Learning

- [Microsoft: What is IaaS?](https://azure.microsoft.com/resources/cloud-computing-dictionary/what-is-iaas)
- [Google Cloud: PaaS vs IaaS vs SaaS](https://cloud.google.com/learn/paas-vs-iaas-vs-saas)
- [AWS: Types of cloud computing](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/types-of-cloud-computing.html)
- Next: [Day 18: Public, Private and Hybrid Cloud](day-18-public-private-hybrid-cloud.md)

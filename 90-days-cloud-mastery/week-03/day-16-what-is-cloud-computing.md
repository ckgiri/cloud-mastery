# What Is Cloud Computing?

> **Day:** 16 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 15](day-15-bash-scripting-basics.md) · **Next:** [Day 17: IaaS, PaaS and SaaS](day-17-iaas-paas-saas.md)

## Learning Objectives

After this lesson you will be able to:

- Explain cloud computing in one sentence.
- Name the five essential characteristics of cloud computing.
- Compare running your own servers with renting cloud resources.
- Explain when the cloud is a good choice and when it is not.

## 1. Simple Explanation

**Cloud computing** means renting computers, storage and software over the internet, and paying only for what you use.

You do not buy servers. You do not visit a data centre. You click a button or run a command, and a few seconds later you have a server, a database or a storage bucket. When you no longer need it, you delete it and stop paying.

The "cloud" is not in the sky. It is millions of real servers in large buildings called **data centres**, owned by companies such as Amazon (AWS), Google (Google Cloud) and Microsoft (Azure).

## 2. Real-Life Example

Think about electricity.

A hundred years ago, some factories built their own power plants. Today almost nobody does. You plug into the grid, use as much as you need, and pay a monthly bill for what you used.

Cloud computing does the same for computers. Instead of building your own "power plant" (a server room), you plug into a provider and pay for what you use.

The analogy breaks in one place: electricity is the same everywhere, but cloud services differ a lot between providers.

## 3. Why Do We Need It?

Before the cloud, launching a website meant:

1. Guessing how many servers you would need a year from now.
2. Buying them, often weeks or months before use.
3. Renting space in a data centre, with power and cooling.
4. Installing and maintaining everything yourself.

If you guessed too low, the site crashed on its busiest day. If you guessed too high, expensive servers sat idle.

The cloud changes this:

- **Speed.** Servers in minutes, not months.
- **No upfront cost.** No big hardware purchase. You pay as you go.
- **Scale.** Add 100 servers for a sale, remove them the next day.
- **Global reach.** Run near your users in many countries.
- **Managed services.** The provider runs databases, backups and patching for you.

## 4. How Does It Work?

```mermaid
flowchart LR
    U[You: console, CLI or API] -->|"Create a server"| API[Provider's control system]
    API --> DC[Data centre]
    DC --> HV[Hypervisor on a physical host]
    HV --> VM[Your new virtual machine]
    VM -->|Billing meter starts| B[Your bill]
```

1. You send a request through the web **console**, a **command-line tool** or the **API**.
2. The provider's control system finds a physical host with free capacity.
3. A hypervisor (Day 14) creates your virtual machine.
4. The VM boots from an image (Day 2) and gets an IP address (Day 7).
5. A meter starts. You pay per second, minute or hour, depending on the service.

## 5. Important Components

The US National Institute of Standards and Technology (NIST) defines five essential characteristics:

| Characteristic | Plain meaning | Example |
| --- | --- | --- |
| On-demand self-service | You create resources yourself, no phone call | Click "Launch instance" |
| Broad network access | Reach it over the network from any device | Manage servers from a laptop or phone |
| Resource pooling | Many customers share the same hardware safely | Your VM and others share one host |
| Rapid elasticity | Grow and shrink quickly | 10 servers at noon, 2 at midnight |
| Measured service | Usage is metered and billed | Pay for 730 hours of a VM this month |

| Term | Meaning in plain English |
| --- | --- |
| Cloud provider | A company that rents computing resources: AWS, Google Cloud, Azure, and others such as Oracle Cloud and DigitalOcean. |
| On-premises ("on-prem") | Servers you own, in your own building or rented rack space. |
| Console | The provider's website for managing resources. |
| API | A way for programs to send requests, used by CLIs and automation. |
| CapEx | Capital expenditure: big upfront spending on things you own. |
| OpEx | Operational expenditure: ongoing spending, like a monthly bill. |

## 6. Technical Explanation

- The cloud moves spending from **CapEx** to **OpEx**. Finance teams care about this difference.
- **Elasticity** works best when the application is designed for it: stateless servers behind a load balancer, data kept in managed databases (Day 79).
- The cloud is **not automatically cheaper**. A steady workload that runs all day for years can cost more in the cloud than on owned hardware. Cloud value comes from speed, flexibility and the services you do not have to run yourself.
- Everything in the cloud is created through an **API**. Consoles and CLIs are just clients of that API. This is why Infrastructure as Code (Day 31) is possible.

## 7. Practical Example

A ticket-selling website gets 50 visitors per minute on normal days. When a famous band announces a tour, it gets 50,000 per minute for two hours.

- **On-premises:** buy enough servers for 50,000 per minute. They sit nearly idle 360 days a year.
- **Cloud:** run 2 servers normally. Before the sale, scale to 200. After two hours, scale back to 2. Pay for 200 servers for only those hours.

## 8. Commands and Code

There is nothing to install today. Instead, look at a real cloud from the outside.

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# Who hosts these websites? Find their IP, then look up the owner of the address.
dig +short example.com
dig +short aws.amazon.com
```

Then search each IP address on an IP lookup service (for example, the free lookup on [ipinfo.io](https://ipinfo.io)). Many large sites run on AWS, Google Cloud, Azure or a CDN.

Cloud providers publish their IP ranges as JSON files. This is public information:

```bash
# AWS publishes its IP ranges. Count how many IPv4 prefixes AWS lists.
curl -s https://ip-ranges.amazonaws.com/ip-ranges.json | grep -c '"ip_prefix"'
```

## 9. Expected Output

```text
104.20.23.154
172.66.147.243
...
```

The AWS command printed `10857` on 2026-12-13. The number changes often. Each line in that file is one block of addresses AWS uses somewhere in the world. It shows how large a provider's network is.

## 10. Real-World Application

- Startups launch on the cloud because they cannot afford data centres.
- Large companies move ("migrate") systems to the cloud to move faster.
- Many companies use the cloud for bursty work (sales, batch jobs, testing) and keep steady work on their own servers.

## 11. Common Mistakes

- **"The cloud is someone else's problem."** The provider runs the hardware. You still secure and configure what you build (Day 21).
- **"The cloud is always cheaper."** Forgotten resources keep billing. Set budgets on Day 20.
- **"Moving to the cloud means copying servers as they are."** This "lift and shift" works, but it rarely saves money until the system is changed to use cloud features.

## 12. Security and Best Practices

- Cloud accounts are reachable from anywhere on the internet. A stolen password can open everything. Multi-factor authentication is not optional (Day 22).
- The provider secures the data centre. You secure your accounts, data and configuration.

## 13. Hands-on Exercise

1. List five apps you use daily. Search which cloud provider each one is reported to use.
2. Write one paragraph: would a small local bakery's website be better on the cloud or on a server in the shop? Why?
3. Match each NIST characteristic to something you did in Days 1 to 15 or will do on Day 23.

## 14. Knowledge Check

1. What is cloud computing, in one sentence?
2. Name three of the five NIST characteristics.
3. What is the difference between CapEx and OpEx?
4. Is the cloud always cheaper than owning servers? Explain.
5. What is the "cloud" physically?

<details>
<summary>Answers</summary>

1. Renting computing resources over the internet and paying for what you use.
2. Any three of: on-demand self-service, broad network access, resource pooling, rapid elasticity, measured service.
3. CapEx is upfront spending on things you own. OpEx is ongoing spending, like a monthly bill.
4. No. Steady workloads can cost more in the cloud. The cloud's value is speed, flexibility and managed services.
5. Real servers in large data centres owned by the provider.

</details>

## 15. Summary

- Cloud computing is renting computing over the internet, paying for what you use.
- The five NIST characteristics define what counts as cloud.
- The cloud gives speed, scale and managed services, but it is not automatically cheaper.
- You still own the security of what you build.

## 16. Further Learning

- [NIST SP 800-145: The NIST Definition of Cloud Computing](https://csrc.nist.gov/pubs/sp/800/145/final)
- [AWS: What is cloud computing?](https://aws.amazon.com/what-is-cloud-computing/)
- [Microsoft: What is cloud computing?](https://azure.microsoft.com/resources/cloud-computing-dictionary/what-is-cloud-computing)
- Next: [Day 17: IaaS, PaaS and SaaS](day-17-iaas-paas-saas.md)

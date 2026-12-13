# What Are Public, Private and Hybrid Clouds?

> **Day:** 18 of 90 · **Time:** 45 to 60 minutes · **Level:** Beginner
> **Previous:** [Day 17](day-17-iaas-paas-saas.md) · **Next:** [Day 19: Regions and Availability Zones](day-19-regions-and-availability-zones.md)

## Learning Objectives

After this lesson you will be able to:

- Explain public, private, hybrid and multi-cloud.
- Give a business reason for each.
- Explain how hybrid environments are connected.
- Avoid common myths about multi-cloud.

## 1. Simple Explanation

These words describe **where** the cloud runs and **who** uses it.

- **Public cloud:** a provider's shared cloud, open to any customer. AWS, Google Cloud and Azure are public clouds.
- **Private cloud:** cloud-style self-service on hardware used by one organization only, often in its own data centre.
- **Hybrid cloud:** public and private (or on-premises) systems used together and connected.
- **Multi-cloud:** using two or more public cloud providers.

## 2. Real-Life Example

Think of transport.

- **Public cloud** is like taking a taxi. Anyone can book one. You pay per ride. The taxi company maintains the cars.
- **Private cloud** is like owning a company car pool. Only your staff use it. You pay for the cars even when they sit in the garage.
- **Hybrid** is using the car pool for daily trips and taxis when the pool is full.
- **Multi-cloud** is using two taxi companies, maybe because one is cheaper at the airport.

## 3. Why Do We Need It?

Not every organization can or should put everything in the public cloud:

- **Laws and rules.** Some data must stay in a certain country or on certain hardware.
- **Old systems.** A 20-year-old mainframe cannot simply move.
- **Steady, huge workloads** can be cheaper on owned hardware.
- **Latency.** A factory machine may need a computer on-site, a few metres away.

At the same time, the public cloud offers speed and services that are hard to build yourself. Hybrid lets a company use both.

## 4. How Does It Work?

A hybrid setup connects the company's network with its cloud network privately:

```mermaid
flowchart LR
    subgraph On-premises data centre
        M[Mainframe and old apps]
        F[File servers]
    end
    subgraph Public cloud
        W[New web apps]
        A[Analytics]
    end
    M <-->|"Site-to-site VPN or private link"| W
    F <-->|"Private link"| A
```

The two common ways to connect:

1. **Site-to-site VPN:** an encrypted tunnel over the public internet. Quick to set up, cheaper, less predictable speed.
2. **Dedicated private connection:** a physical link from your data centre to the provider. AWS Direct Connect, Google Cloud Interconnect and Azure ExpressRoute. Faster and more predictable, more expensive, takes weeks to set up.

## 5. Important Components

| Model | Who uses the hardware | Who runs it | Typical reason |
| --- | --- | --- | --- |
| Public | Many customers, isolated from each other | The provider | Speed, scale, no upfront cost |
| Private | One organization | The organization or a vendor | Control, compliance, existing hardware |
| Hybrid | Both | Both | Gradual migration, rules about data, old systems |
| Multi-cloud | Many customers, across providers | Several providers | Best service per job, company acquisitions, negotiating power |

| Term | Meaning in plain English |
| --- | --- |
| Data residency | A rule that data must be stored in a given country or region. |
| Migration | Moving systems from one environment to another. |
| Tenant | One customer in a shared system. |
| Edge | Computing close to where data is created, such as in a shop or factory. |

## 6. Technical Explanation

- Providers also sell **hardware for your own data centre** that runs their services: AWS Outposts, Google Distributed Cloud and Azure Local. These blur the line between private and public.
- Private cloud software includes OpenStack and VMware-based platforms. Running them needs a skilled team.
- **Multi-cloud is expensive in skills.** Each provider has different IAM, networking and tools. Many companies are multi-cloud by accident (different teams chose different providers) rather than by design.
- **IP planning matters in hybrid.** On-premises and cloud ranges must not overlap (Day 7).

## 7. Practical Example

A bank keeps its core account system on-premises because of regulation and its age. It builds its new mobile app backend in the public cloud for speed. A private connection links the two, so the app can read balances from the core system. This is hybrid cloud, and it is common in banking, healthcare and government.

## 8. Commands and Code

No commands today. Do this research exercise instead:

1. Open the AWS, Google Cloud and Azure pages for their private connection products (links in Further Learning).
2. Write down: the product name, the speeds offered, and whether a partner is needed.

## 9. Expected Output

A small table in your learning log, for example:

| Provider | Product | Example speeds |
| --- | --- | --- |
| AWS | Direct Connect | From 50 Mbps (through partners) up to 100 Gbps |
| Google Cloud | Cloud Interconnect | Partner and dedicated options |
| Azure | ExpressRoute | From 50 Mbps up to 100 Gbps |

Check the official pages for current values. Providers change them.

## 10. Real-World Application

- Most large companies are hybrid during migrations, which can take years.
- Retail chains run small servers in shops (edge) and central systems in the cloud.
- Companies that acquire other companies often inherit a second cloud provider.

## 11. Common Mistakes

- **Choosing multi-cloud "to avoid lock-in" without counting the cost.** You may end up using only the lowest common features of each provider and paying for double the skills.
- **Calling any virtualized data centre a "private cloud".** Private cloud means self-service and automation, not just VMs.
- **Overlapping IP ranges** between the data centre and the cloud.

## 12. Security and Best Practices

- A hybrid connection is a door between two networks. Control what may cross it with firewall rules on both sides.
- Use one identity system for both environments where possible, so leavers lose access everywhere at once.
- Encrypt traffic across the connection. Dedicated private links are not encrypted by default on every provider; check and add encryption where needed.

## 13. Hands-on Exercise

For each organization, choose public, private, hybrid or multi-cloud, and give one reason:

1. A two-person startup building a mobile game.
2. A hospital with a 15-year-old patient records system and a new appointment app.
3. A government defence agency handling secret data.
4. A large company that bought another company running on a different cloud.

## 14. Knowledge Check

1. What is the difference between hybrid cloud and multi-cloud?
2. Give two reasons a company might keep systems on-premises.
3. Name two ways to connect a data centre to a cloud provider.
4. Why is multi-cloud harder than it sounds?
5. What must you check about IP ranges before connecting networks?

<details>
<summary>Answers</summary>

1. Hybrid mixes public cloud with private or on-premises systems. Multi-cloud uses two or more public cloud providers.
2. Any two: regulation or data residency, old systems that cannot move, cost of steady workloads, low-latency needs.
3. A site-to-site VPN, or a dedicated private connection (Direct Connect, Cloud Interconnect, ExpressRoute).
4. Each provider has different services, identity, networking and tools, so teams need more skills and more work.
5. That they do not overlap.

</details>

## 15. Summary

- Public cloud is shared and rented. Private cloud is for one organization.
- Hybrid connects the two. Multi-cloud uses several public providers.
- Hybrid links use VPNs or dedicated private connections.
- Choose the model for a business reason, and count the skill cost of multi-cloud.

## 16. Further Learning

- [AWS Direct Connect](https://aws.amazon.com/directconnect/)
- [Google Cloud Interconnect](https://cloud.google.com/network-connectivity/docs/interconnect)
- [Azure ExpressRoute](https://learn.microsoft.com/azure/expressroute/expressroute-introduction)
- Next: [Day 19: Regions and Availability Zones](day-19-regions-and-availability-zones.md)

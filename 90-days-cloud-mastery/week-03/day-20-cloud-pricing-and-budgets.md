# How Does Cloud Pricing Work?

> **Day:** 20 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 19](day-19-regions-and-availability-zones.md) · **Next:** [Day 21: The Shared Responsibility Model](day-21-shared-responsibility-model.md)

## Learning Objectives

After this lesson you will be able to:

- Name the main things cloud providers charge for.
- Compare on-demand, committed and spot pricing.
- Estimate a monthly bill with simple arithmetic.
- Understand free tiers and set up a budget alert before you create anything.

## 1. Simple Explanation

In the cloud you pay for what you use, measured by a meter. Different meters run for different things:

- **Compute:** how long servers run, and how big they are.
- **Storage:** how many gigabytes you keep, per month.
- **Data transfer:** how much data leaves the provider's network (going to the internet).
- **Requests and operations:** for some services, each API call or function run.

Stopping a server stops the compute meter. Deleting storage stops the storage meter. Forgetting to do either is the most common way beginners get a surprise bill.

## 2. Real-Life Example

Cloud pricing works like a mobile phone plan:

- **On-demand** is pay-as-you-go: no contract, highest price per minute.
- **Committed use** is a 1-year or 3-year contract: much cheaper per minute, but you pay even if you do not use it.
- **Spot** is standby airline tickets: very cheap, but the airline can bump you off the flight. Spot servers can be taken back at short notice.

## 3. Why Do We Need It?

- A cloud bill can grow faster than anyone expects. A forgotten GPU server can cost hundreds of dollars in a week.
- Engineers make cost decisions every day: server size, region, storage class, architecture.
- Companies expect engineers to understand cost. This is the start of **FinOps** (Day 75).

## 4. How Does It Work?

1. Every resource has a price per unit: per hour, per GB-month, per million requests.
2. The provider records your usage continuously.
3. At the end of the month, usage × price = your bill.
4. Discounts (commitments, free tier, credits) are applied.
5. You can watch costs daily in the billing console and set alerts.

```mermaid
flowchart LR
    R[Your resources] --> M[Usage meters]
    M --> C[Cost per hour, GB, request]
    C --> D[Discounts and free tier]
    D --> B[Monthly bill]
    C --> A[Budget alert if over limit]
```

## 5. Important Components

| Pricing model | How it works | Saves | Best for |
| --- | --- | --- | --- |
| On-demand | Pay per second or hour, no commitment | Nothing | Short tests, unpredictable work |
| Savings Plans / Reserved Instances (AWS), Committed use discounts (Google Cloud), Reservations and Savings Plans (Azure) | Commit to 1 or 3 years of usage | Often large discounts; see each provider's pricing page | Steady, always-on workloads |
| Spot (AWS, Azure), Spot VMs (Google Cloud) | Use spare capacity, can be stopped with short notice | Often the largest discounts | Batch jobs, CI runners, fault-tolerant work |
| Free tier | Limited free usage | Small amounts | Learning |

| Term | Meaning in plain English |
| --- | --- |
| Egress | Data leaving the provider to the internet. Usually charged. |
| Ingress | Data coming in. Usually free. |
| GB-month | Storing 1 GB for one month. |
| Budget | A spending limit you set. Usually it alerts you; it does not stop spending by itself. |
| Tag / label | A name-value pair on a resource, such as `project=cloud-mastery`, used to group costs. |

## 6. Technical Explanation

- **Free tiers differ** by provider and change over time. Some are "always free" with monthly limits. Some are credits for new accounts that expire. Some services are never free. Always read the current free tier page.
- **A stopped VM still costs for its disk.** Only deleting the disk stops that charge. Public IPv4 addresses are also charged on AWS, even when attached to a running instance.
- **Data transfer is the hidden cost.** Sending data out to the internet, between regions, and sometimes between zones costs money.
- **Budgets alert, they do not stop.** A budget email will not delete resources. You must act, or build automation that does.
- **Pricing calculators** estimate costs before you build: the AWS Pricing Calculator, the Google Cloud Pricing Calculator and the Azure Pricing Calculator.

## 7. Practical Example

Estimate a small website for one month (730 hours). The prices below are **made-up round numbers for practice**. Real prices are on each provider's pricing page.

| Item | Usage | Example price | Monthly cost |
| --- | --- | --- | --- |
| 2 small VMs | 2 × 730 hours | $0.02 per hour | $29.20 |
| Disks | 2 × 20 GB | $0.10 per GB-month | $4.00 |
| Load balancer | 730 hours | $0.025 per hour | $18.25 |
| Data out to internet | 50 GB | $0.09 per GB | $4.50 |
| **Total** | | | **$55.95** |

Notice: the load balancer costs almost as much as both servers. Small fixed-price items add up.

## 8. Commands and Code

Do the arithmetic with a script, so you can change numbers quickly:

```bash
# Tested on: Ubuntu 22.04 (WSL 2), Python 3.10
python3 - <<'EOF'
hours = 730
items = {
    "2 small VMs":   2 * hours * 0.02,
    "Disks 2x20GB":  2 * 20 * 0.10,
    "Load balancer": hours * 0.025,
    "Egress 50GB":   50 * 0.09,
}
for name, cost in items.items():
    print(f"{name:<15} ${cost:7.2f}")
print(f"{'Total':<15} ${sum(items.values()):7.2f}")
EOF
```

Setting a budget is safest in the console on your first day (Day 22 walks through it). For reference, this is the AWS CLI form:

> Untested in the reference environment: needs an AWS account. Replace the placeholders.

```bash
aws budgets create-budget \
  --account-id <your-account-id> \
  --budget '{"BudgetName":"monthly-10-usd","BudgetLimit":{"Amount":"10","Unit":"USD"},"TimeUnit":"MONTHLY","BudgetType":"COST"}' \
  --notifications-with-subscribers '[{"Notification":{"NotificationType":"ACTUAL","ComparisonOperator":"GREATER_THAN","Threshold":80},"Subscribers":[{"SubscriptionType":"EMAIL","Address":"<your-email>"}]}]'
```

## 9. Expected Output

```text
2 small VMs     $  29.20
Disks 2x20GB    $   4.00
Load balancer   $  18.25
Egress 50GB     $   4.50
Total           $  55.95
```

## 10. Real-World Application

- Engineers attach a cost estimate to every new design.
- Teams tag every resource with an owner and project, so the bill can be split and orphaned resources found.
- Steady production workloads are covered by commitments. Batch jobs run on spot.
- Finance and engineering review the bill together every month.

## 11. Common Mistakes

- **No budget alert.** Set one before you create your first resource.
- **Stopping instead of deleting** a lab server and forgetting the disk and IP address.
- **Leaving resources in a region you forgot about.** Check every region you used during cleanup.
- **Believing "free tier" means everything is free.** Only listed services, within listed limits, for listed periods.
- **Committing for 3 years** to a workload that may change next quarter.

## 12. Security and Best Practices

- A sudden cost spike can be the first sign of stolen credentials (attackers mine cryptocurrency). Treat unexplained cost as a security alert.
- Use separate accounts or projects for learning, so a mistake cannot touch anything important.
- Never share screenshots of billing pages that show account IDs.

## 13. Hands-on Exercise

1. Change the script to 4 VMs and 200 GB of egress. What is the new total?
2. Open the pricing calculator of one provider and price one small Linux VM in the region nearest you, for a month.
3. Read the free tier page of AWS, Google Cloud and Azure. Write down three services that are free within limits, and one thing that is never free.

## 14. Knowledge Check

1. Name four things cloud providers charge for.
2. What is the difference between on-demand and committed pricing?
3. What is the risk of spot instances?
4. Does a budget alert stop your spending?
5. Why does a stopped VM still cost money?

<details>
<summary>Answers</summary>

1. Compute time, storage, data transfer (egress), requests or operations. (Public IP addresses and load balancers are also common.)
2. On-demand has no commitment and the highest unit price. Committed pricing is cheaper but you pay for the committed amount for 1 or 3 years.
3. The provider can stop them with short notice when it needs the capacity back.
4. No. It sends alerts. You or your automation must act.
5. Its disk (and on some providers its public IP) is still stored and billed.

</details>

Exercise 1: 4 VMs = $58.40, egress 200 GB = $18.00, total $98.65.

## 15. Summary

- You pay for compute, storage, data transfer and requests.
- On-demand is flexible. Commitments are cheaper for steady work. Spot is cheapest but can be interrupted.
- Free tiers have limits. Read them.
- Set a budget alert before creating anything, and delete what you do not need.

## 16. Further Learning

- [AWS Free Tier](https://aws.amazon.com/free/) and [AWS Pricing Calculator](https://calculator.aws/)
- [Google Cloud free program](https://cloud.google.com/free) and [Google Cloud Pricing Calculator](https://cloud.google.com/products/calculator)
- [Azure free account](https://azure.microsoft.com/free/) and [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/)
- Next: [Day 21: The Shared Responsibility Model](day-21-shared-responsibility-model.md)

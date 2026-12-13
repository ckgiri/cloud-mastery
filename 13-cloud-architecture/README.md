# 13. Cloud Architecture

Architecture is the set of decisions about how parts of a system fit together, and why. Every decision is a trade-off between cost, speed, reliability, security and simplicity.

## Planned lessons (Days 76 to 86)

| Topic | Day |
| --- | --- |
| Architecture fundamentals and trade-offs | 76 |
| Three-tier architecture | 77 |
| Monoliths and microservices | 78 |
| Load balancing and auto scaling | 79 |
| Caching | 80 |
| Message queues and event-driven design | 81 |
| API gateways | 82 |
| Database architecture | 83 |
| Fault tolerance | 84 |
| Multi-region and multi-cloud | 85 |
| System design method | 86 |

## A preview: three-tier architecture

```mermaid
flowchart LR
    U[Users] --> LB[Load balancer]
    LB --> A1[App server 1]
    LB --> A2[App server 2]
    A1 --> DB[(Database)]
    A2 --> DB
```

# 06. Cloud Platforms

Service-by-service guides for the three largest providers, plus comparisons. Services that look similar often behave differently, so each guide points to the provider's official documentation.

## Equivalent services

| Need | AWS | Google Cloud | Azure |
| --- | --- | --- | --- |
| Virtual machines | EC2 | Compute Engine | Virtual Machines |
| Object storage | S3 | Cloud Storage | Blob Storage |
| Private network | VPC | VPC | Virtual Network |
| Identity and access | IAM | Cloud IAM | Microsoft Entra ID and Azure RBAC |
| Managed SQL database | RDS | Cloud SQL | Azure SQL Database |
| Functions | Lambda | Cloud Run functions | Azure Functions |
| Containers without servers | Fargate, App Runner | Cloud Run | Container Apps |
| Managed Kubernetes | EKS | GKE | AKS |
| Load balancing | Elastic Load Balancing | Cloud Load Balancing | Azure Load Balancer, Application Gateway |
| CDN | CloudFront | Cloud CDN | Azure Front Door |
| Monitoring | CloudWatch | Cloud Monitoring | Azure Monitor |

"Equivalent" means they solve the same problem. Limits, pricing and features differ.

## Planned

- One folder per provider: `aws/`, `google-cloud/`, `azure/`.
- A multi-cloud comparison guide (Day 30).

## Official documentation

- [AWS documentation](https://docs.aws.amazon.com/)
- [Google Cloud documentation](https://cloud.google.com/docs)
- [Azure documentation](https://learn.microsoft.com/azure/)

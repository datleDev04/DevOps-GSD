# Ai-Infra

## What This Is

A cloud infrastructure project for deploying full-stack applications to AWS. Backend services (Django/NodeJS) are deployed to AWS ECS Fargate, while Frontend (React/NextJS) is deployed as static site using S3 + CloudFront. Proper networking, load balancing, database, and container registry are configured.

## Core Value

Deploy containerized backend to AWS ECS Fargate with high availability, scalability, and serve static Frontend via CloudFront CDN.

## Requirements

### Active

- [ ] Build infrastructure for Backend (Django/NodeJS)
- [ ] Build infrastructure for Frontend (React/NextJS) - Static site on S3 + CloudFront
- [ ] Deploy Backend to AWS ECS using Fargate
- [ ] Configure Load Balancer for API traffic distribution
- [ ] Set up RDS for database management
- [ ] Configure ECR for Docker image storage
- [ ] Host Frontend static assets on S3 + CloudFront

### Out of Scope

- Multi-region deployment — single region for v1
- Kubernetes (EKS) — using ECS Fargate instead
- Serverless architectures — container-based approach for backend

## Context

- Existing project skeleton created with basic requirements
- Need comprehensive infrastructure design with VPC, subnets, and data flow
- Following AWS Well-Architected Framework principles
- Infrastructure-as-Code using Terraform or CDK
- Frontend deployed as static site (S3 + CloudFront) instead of ECS

## Constraints

- **Networking**: VPC with at least 2 AZs, separate Public/Private/Database subnets
- **Naming**: All resources follow `{env}-{project}-{resource_name}` pattern
- **Tagging**: Mandatory tags - `Environment`, `ManagedBy: "DatLe-Agent"`
- **Architecture**: ECS Fargate for containerized workloads
- **Frontend**: S3 + CloudFront for static site hosting

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| ECS Fargate over EC2 | Serverless containers, no instance management | ✓ Good |
| S3 + CloudFront for FE | Cost-effective, global CDN, no ECS overhead | ✓ Good |
| RDS for database | Managed database, automated backups | ✓ Good |
| ALB for load balancing | Application Load Balancer for API traffic | ✓ Good |
| ECR for images | Native AWS container registry, IAM integration | ✓ Good |

---
*Last updated: 2026-03-19 after updating FE to S3+CloudFront*

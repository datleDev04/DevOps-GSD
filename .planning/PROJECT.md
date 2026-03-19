# Ai-Infra

## What This Is

A cloud infrastructure project for deploying full-stack applications to AWS. Backend services (Django/NodeJS) and Frontend (React/NextJS) containers are deployed to AWS ECS Fargate with proper networking, load balancing, database, and container registry.

## Core Value

Deploy containerized applications to AWS ECS Fargate with high availability, scalability, and infrastructure-as-code practices.

## Requirements

### Active

- [ ] Build infrastructure for Backend (Django/NodeJS)
- [ ] Build infrastructure for Frontend (React/NextJS)
- [ ] Deploy to AWS ECS using Fargate
- [ ] Configure Load Balancer for traffic distribution
- [ ] Set up RDS for database management
- [ ] Configure ECR for Docker image storage

### Out of Scope

- Multi-region deployment — single region for v1
- Kubernetes (EKS) — using ECS Fargate instead
- Serverless architectures — container-based approach

## Context

- Existing project skeleton created with basic requirements
- Need comprehensive infrastructure design with VPC, subnets, and data flow
- Following AWS Well-Architected Framework principles
- Infrastructure-as-Code using Terraform or CDK

## Constraints

- **Networking**: VPC with at least 2 AZs, separate Public/Private/Database subnets
- **Naming**: All resources follow `{env}-{project}-{resource_name}` pattern
- **Tagging**: Mandatory tags - `Environment`, `ManagedBy: "DatLe-Agent"`
- **Architecture**: ECS Fargate for containerized workloads

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| ECS Fargate over EC2 | Serverless containers, no instance management | ✓ Good |
| RDS for database | Managed database, automated backups | ✓ Good |
| ALB for load balancing | Application Load Balancer for traffic distribution | ✓ Good |
| ECR for images | Native AWS container registry, IAM integration | ✓ Good |

---
*Last updated: 2026-03-19 after project initialization*

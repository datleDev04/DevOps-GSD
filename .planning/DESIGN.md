# Design: Ai-Infra

**Created:** 2026-03-19
**Status:** Infrastructure Design for AWS ECS Fargate Deployment

## Overview

This document details the AWS infrastructure architecture for deploying containerized Backend (Django/NodeJS) and Frontend (React/NextJS) applications using ECS Fargate with proper networking, load balancing, and database setup.

## Architecture Diagram

```mermaid
graph TB
    subgraph VPC["VPC (10.0.0.0/16)"]
        subgraph PublicSubnet["Public Subnets (AZs)"]
            ALB["Application Load Balancer"]
            IGW["Internet Gateway"]
        end
        
        subgraph PrivateSubnet["Private Subnets (AZs)"]
            ECSBackend["ECS Tasks - Backend"]
            ECSFrontend["ECS Tasks - Frontend"]
            NAT["NAT Gateway"]
        end
        
        subgraph DatabaseSubnet["Database Subnets (Isolated)"]
            RDS["RDS PostgreSQL\nMulti-AZ"]
        end
        
        subgraph ECR["ECR Registry"]
            ECRBackend["Backend Repo"]
            ECRFrontend["Frontend Repo"]
        end
        
        subgraph IAM["IAM Roles"]
            TaskExecRole["Task Execution Role"]
            TaskRole["Task Role"]
        end
        
        subgraph Secrets["Secrets Manager"]
            DBCredentials["Database Credentials"]
        end
    end
    
    Internet["Internet Users"] --> ALB
    ALB --> ECSFrontend
    ALB --> ECSBackend
    ECSFrontend --> NAT
    ECSBackend --> NAT
    ECSBackend --> RDS
    NAT --> IGW
    IGW --> Internet
    
    ECSBackend --> Secrets
    ECSFrontend --> Secrets
    
    ECSBackend --> ECRBackend
    ECSFrontend --> ECRFrontend
```

## Network Architecture

### VPC Design

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           VPC: ai-infra-vpc                            │
│                           CIDR: 10.0.0.0/16                             │
└─────────────────────────────────────────────────────────────────────────┘
    │                           │                           │
    ▼                           ▼                           ▼
┌─────────────┐         ┌─────────────┐           ┌─────────────┐
│  Public 1a  │         │  Public 1b  │           │  Public 2a  │
│ 10.0.1.0/24 │         │ 10.0.2.0/24 │           │ 10.0.3.0/24 │
│             │         │             │           │             │
│  - ALB      │         │  - ALB      │           │             │
│  - Nat GW   │         │             │           │             │
└─────────────┘         └─────────────┘           └─────────────┘
         │                      │                         │
    ┌────┴──────────────────────┴───────────────────────────┘
    │                    Internet Gateway
    └────────────────────────────────────────────────────────┘
    │                           │                           │
    ▼                           ▼                           ▼
┌─────────────┐         ┌─────────────┐           ┌─────────────┐
│  Private 1a │         │  Private 1b │           │  Private 2a │
│ 10.0.11.0/24│         │ 10.0.12.0/24│           │ 10.0.13.0/24│
│             │         │             │           │             │
│  - ECS      │         │  - ECS      │           │  - ECS      │
│    Backend  │         │    Backend  │           │    Frontend │
└─────────────┘         └─────────────┘           └─────────────┘
         │                      │                         │
         └──────────────────────┼─────────────────────────┘
                                │
                           NAT Gateway
                                │
    ┌───────────────────────────┴───────────────────────────┐
    │                      Routes                         │
    └─────────────────────────────────────────────────────┘
                                │
    ┌───────────────────────────┴───────────────────────────┐
    │                   Isolated 1a   Isolated 1b          │
    │                   10.0.21.0/24   10.0.22.0/24        │
    │                                                         │
    │                   - RDS PostgreSQL (Multi-AZ)        │
    └─────────────────────────────────────────────────────┘
```

### Subnet Summary

| Subnet Type | AZ(s) | CIDR | Purpose |
|-------------|-------|------|---------|
| Public | us-east-1a, us-east-1b | 10.0.1.0/24, 10.0.2.0/24 | ALB, NAT Gateway |
| Private | us-east-1a, us-east-1b, us-east-1c | 10.0.11.0/24, 10.0.12.0/24, 10.0.13.0/24 | ECS Tasks |
| Database | us-east-1a, us-east-1b | 10.0.21.0/24, 10.0.22.0/24 | RDS Primary/Standby |

## Data Flow

```mermaid
sequenceDiagram
    participant User
    participant ALB
    participant ECS_Frontend
    participant ECS_Backend
    participant RDS
    participant Secrets
    
    User->>ALB: HTTPS Request
    ALB->>ECS_Frontend: Route to frontend target group
    ECS_Frontend-->>User: React/NextJS Static Assets
    User->>ALB: API Request /api/*
    ALB->>ECS_Backend: Route to backend target group
    ECS_Backend->>Secrets: Get DB credentials
    Secrets-->>ECS_Backend: Credentials
    ECS_Backend->>RDS: Database Query
    RDS-->>ECS_Backend: Query Result
    ECS_Backend-->>User: API Response
```

## AWS Services Configuration

### VPC

| Component | Configuration |
|-----------|---------------|
| VPC CIDR | 10.0.0.0/16 |
| Enable DNS Hostnames | true |
| Enable DNS Resolution | true |

### Internet Gateway

| Component | Configuration |
|-----------|---------------|
| Name | ai-infra-igw |
| Attach to VPC | ai-infra-vpc |

### NAT Gateway

| Component | Configuration |
|-----------|---------------|
| Name | ai-infra-natgw |
| Subnet | Public 1a |
| Connectivity Type | Public |

### Application Load Balancer

| Component | Configuration |
|-----------|---------------|
| Name | ai-infra-alb |
| Type | Application |
| Scheme | Internet-facing |
| IP Address Type | IPv4 |
| Security Group | Allow 80, 443 |
| Target Groups | ai-infra-frontend-tg, ai-infra-backend-tg |

#### ALB Routing Rules

| Path Pattern | Target Group | Priority |
|--------------|--------------|----------|
| /api/* | ai-infra-backend-tg | 1 |
| /* | ai-infra-frontend-tg | 2 |

### ECS Cluster

| Component | Configuration |
|-----------|---------------|
| Cluster Name | ai-infra-cluster |
| Capacity Provider | FARGATE, FARGATE_SPOT |
| VPC | ai-infra-vpc |

### ECS Task Definitions

#### Backend Task (Django/NodeJS)

| Component | Configuration |
|-----------|---------------|
| Task Name | ai-infra-backend |
| CPU | 512 vCPU (0.5 GB) |
| Memory | 1024 MB |
| Container Port | 8000 (Django) or 3000 (NodeJS) |
| Health Check | /health endpoint |
| Environment | FARGATE |
| Network Mode | awsvpc |

#### Frontend Task (React/NextJS)

| Component | Configuration |
|-----------|---------------|
| Task Name | ai-infra-frontend |
| CPU | 256 vCPU (0.25 GB) |
| Memory | 512 MB |
| Container Port | 3000 |
| Health Check | / |
| Environment | FARGATE |
| Network Mode | awsvpc |

### ECS Service Auto-Scaling

| Component | Configuration |
|-----------|---------------|
| Minimum | 2 tasks |
| Maximum | 10 tasks |
| Scalable Dimension | ECS:service:DesiredCount |
| Target CPU | 70% |
| Target Memory | 80% |

### RDS PostgreSQL

| Component | Configuration |
|-----------|---------------|
| Instance Class | db.t3.medium |
| Engine | PostgreSQL 15.x |
| Storage | 20 GB (gp3) |
| Multi-AZ | Yes (Primary + Standby) |
| Public Access | No |
| Subnet Group | ai-infra-db-subnet-group |
| Security Group | Allow 5432 from ECS SG |
| Backup Retention | 7 days |
| Encryption | AES-256 (RDS managed) |

### ECR Repositories

| Repository | Configuration |
|------------|---------------|
| ai-infra-backend | Lifecycle policy: keep last 10 images |
| ai-infra-frontend | Lifecycle policy: keep last 10 images |
| Scan on Push | Enabled |

### IAM Roles

#### Task Execution Role

```json
{
  "RoleName": "ai-infra-task-execution-role",
  "Policies": [
    "AmazonECSTaskExecutionRolePolicy",
    "AmazonECSTaskExecutionRolePolicy"
  ],
  "InlinePolicies": [
    {
      "Name": "ECRPullPolicy",
      "Permissions": [
        "ecr:GetAuthorizationToken",
        "ecr:BatchCheckLayerAvailability",
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage"
      ]
    }
  ]
}
```

#### Task Role

```json
{
  "RoleName": "ai-infra-task-role",
  "Policies": [],
  "InlinePolicies": [
    {
      "Name": "SecretsManagerAccess",
      "Permissions": [
        "secretsmanager:GetSecretValue"
      ],
      "Resources": [
        "arn:aws:secretsmanager:region:account:secret:ai-infra/db-credentials-*"
      ]
    }
  ]
}
```

### Secrets Manager

| Secret | Configuration |
|--------|---------------|
| Name | ai-infra/db-credentials |
| Secret Type | Other type (JSON) |
| Keys | username, password, engine, host, port, dbname |

### Security Groups

#### ALB Security Group

| Rule | Source | Port |
|------|--------|------|
| Allow HTTP | 0.0.0.0/0 | 80 |
| Allow HTTPS | 0.0.0.0/0 | 443 |

#### ECS Security Group

| Rule | Source | Port |
|------|--------|------|
| Allow from ALB | ai-infra-alb-sg | 3000-8000 |

#### RDS Security Group

| Rule | Source | Port |
|------|--------|------|
| Allow from ECS | ai-infra-ecs-sg | 5432 |

## Resource Naming Convention

All resources follow: `{env}-{project}-{resource_name}`

| Resource Type | Naming Pattern | Example |
|---------------|----------------|---------|
| VPC | {env}-{project}-vpc | ai-infra-vpc |
| Subnet | {env}-{project}-{type}{az} | ai-infra-public-1a |
| ALB | {env}-{project}-alb | ai-infra-alb |
| ECS Cluster | {env}-{project}-cluster | ai-infra-cluster |
| Task Definition | {env}-{project}-{service} | ai-infra-backend |
| RDS Instance | {env}-{project}-db | ai-infra-db |
| ECR Repository | {project}-{service} | ai-infra-backend |
| Security Group | {env}-{project}-{resource}-sg | ai-infra-alb-sg |

## Tagging Strategy

All resources include mandatory tags:

| Tag Key | Tag Value | Example |
|---------|-----------|---------|
| Environment | dev/stg/prod | prod |
| ManagedBy | DatLe-Agent | DatLe-Agent |
| Project | ai-infra | ai-infra |
| Name | Resource name | ai-infra-alb |

## Environments

| Environment | VPC | Region | Multi-AZ |
|-------------|-----|--------|----------|
| dev | ai-infra-dev-vpc | us-east-1 | No |
| stg | ai-infra-stg-vpc | us-east-1 | Yes |
| prod | ai-infra-prod-vpc | us-east-1 | Yes |

## Implementation Order

1. **Phase 1: Network Foundation**
   - VPC, Subnets, Internet Gateway
   - NAT Gateway, Route Tables
   - Security Groups
   - ECR Repositories
   - IAM Roles

2. **Phase 2: Database Layer**
   - RDS PostgreSQL setup
   - Secrets Manager configuration
   - Database security groups

3. **Phase 3: Compute Layer**
   - ECS Cluster
   - Task Definitions
   - ECS Services
   - Load Balancer integration

---
*Design created: 2026-03-19*

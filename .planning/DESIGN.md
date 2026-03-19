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
            ECSBackend["ECS Tasks - Backend\n(Django/NodeJS)"]
            NAT["NAT Gateway"]
        end
        
        subgraph DatabaseSubnet["Database Subnets (Isolated)"]
            RDS["RDS MySQL 8.0\nMulti-AZ"]
        end
    end
    
    subgraph AWS["AWS Services"]
        subgraph ECR["ECR Registry"]
            ECRBackend["Backend Repo"]
        end
        
        subgraph CDN["CDN & Static Hosting"]
            S3["S3 Bucket\n(Frontend Static)"]
            CloudFront["CloudFront Distribution"]
        end
        
        subgraph IAM["IAM Roles"]
            TaskExecRole["Task Execution Role"]
            TaskRole["Task Role"]
        end
        
        subgraph Secrets["Secrets Manager"]
            DBCredentials["Database Credentials"]
        end
    end
    
    InternetUsers["Internet Users"] --> CloudFront
    CloudFront --> S3
    
    APIUsers["API Users"] --> ALB
    ALB --> ECSBackend
    ECSBackend --> NAT
    NAT --> IGW
    IGW --> InternetUsers
    
    ECSBackend --> RDS
    ECSBackend --> Secrets
    ECSBackend --> ECRBackend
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
│    Backend  │         │    Backend  │           │    Backend  │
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
    │                   - RDS MySQL 8.0 (Multi-AZ)         │
    └─────────────────────────────────────────────────────┘
```

### S3 + CloudFront (Outside VPC)

```
┌─────────────────────────────────────────────────────────────┐
│                    Internet                                  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
              ┌───────────────────────────┐
              │    CloudFront             │
              │    ai-infra-cf           │
              │    (Global CDN)          │
              └───────────────────────────┘
                              │
                              ▼
              ┌───────────────────────────┐
              │    S3 Bucket              │
              │    ai-infra-frontend     │
              │    (Static Website)       │
              └───────────────────────────┘
```

### Subnet Summary

| Subnet Type | AZ(s) | CIDR | Purpose |
|-------------|-------|------|---------|
| Public | us-east-1a, us-east-1b | 10.0.1.0/24, 10.0.2.0/24 | ALB, NAT Gateway |
| Private | us-east-1a, us-east-1b, us-east-1c | 10.0.11.0/24, 10.0.12.0/24, 10.0.13.0/24 | ECS Tasks |
| Database | us-east-1a, us-east-1b | 10.0.21.0/24, 10.0.22.0/24 | RDS MySQL Primary/Standby |

## Data Flow

```mermaid
sequenceDiagram
    participant User
    participant CloudFront
    participant S3
    participant ALB
    participant ECS_Backend
    participant RDS
    
    User->>CloudFront: HTTPS Request (/)
    CloudFront->>S3: Fetch index.html (if not cached)
    S3-->>CloudFront: Static files (HTML, JS, CSS)
    CloudFront-->>User: React/NextJS App loads
    
    Note over User,ALB: Frontend calls Backend API
    User->>ALB: GET /api/* (HTTPS)
    ALB->>ECS_Backend: Route /api/* to backend-tg
    ECS_Backend->>RDS: MySQL Query
    RDS-->>ECS_Backend: Query Result
    ECS_Backend-->>User: JSON Response
```

## Frontend to Backend Communication

The React/NextJS frontend (hosted on S3 + CloudFront) communicates with the Backend API (ECS Fargate + ALB) via HTTPS requests.

### Communication Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                     User's Browser                                  │
│                                                                     │
│  ┌─────────────────┐     ┌─────────────────┐                       │
│  │  React App      │     │  API Calls      │                       │
│  │  (from S3/CF)   │────▶│  POST /api/*    │                       │
│  │                 │     │  GET /api/*     │                       │
│  └─────────────────┘     └────────┬────────┘                       │
└──────────────────────────────────┼──────────────────────────────────┘
                                   │ HTTPS
                                   ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         CloudFront                                   │
│                     ai-infra-cf.cloudfront.net                       │
│                                                                     │
│  ┌─────────────────┐     ┌─────────────────┐                       │
│  │  Static Origin  │     │  API Proxy      │                       │
│  │  (S3: /*)       │     │  (ALB: /api/*)  │◀──────────────────────┘
│  │                 │     │                 │     Routes to ALB
│  └─────────────────┘     └────────┬────────┘
└──────────────────────────────────┼──────────────────────────────────┘
                                   │ HTTPS
                                   ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   Application Load Balancer                          │
│                        ai-infra-alb                                 │
│                                                                     │
│  Security Group: Allow 443 from 0.0.0.0/0                          │
│  Listener: HTTPS (443) with ACM certificate                         │
│                                                                     │
│  ┌─────────────────────────────────────────────────────────────┐    │
│  │  Target Group: ai-infra-backend-tg                          │    │
│  │  - Protocol: HTTP                                           │    │
│  │  - Port: 8000 (Django) or 3000 (NodeJS)                    │    │
│  │  - Health Check: /health                                   │    │
│  └─────────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────────┘
                                   │
                                   ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    ECS Fargate (Private Subnet)                     │
│                                                                     │
│  ┌─────────────────┐                                               │
│  │  Backend Task   │                                               │
│  │  Django/NodeJS  │◀── Secrets Manager (DB credentials)           │
│  │                 │                                               │
│  │  Health: /health│──▶ RDS PostgreSQL                            │
│  └─────────────────┘                                               │
└─────────────────────────────────────────────────────────────────────┘
```

### Frontend Configuration

The frontend application needs to know the backend API URL. This is configured via environment variable at build time:

| Variable | Value | Example |
|----------|-------|---------|
| `NEXT_PUBLIC_API_URL` | Backend API base URL | `https://api.example.com` |
| `REACT_APP_API_URL` | Backend API base URL (CRA) | `https://api.example.com` |

### CORS Configuration

Backend must allow requests from CloudFront domain:

```python
# Django CORS settings (django-cors-headers)
CORS_ALLOWED_ORIGINS = [
    "https://ai-infra-cf.cloudfront.net",
    "https://api.example.com",  # Custom domain (v2)
]

# NodeJS Express CORS
app.use(cors({
    origin: ['https://ai-infra-cf.cloudfront.net', 'https://api.example.com']
}));
```

### CloudFront Behavior for API

| Setting | Value |
|---------|-------|
| Path Pattern | `/api/*` |
| Origin | ALB (ai-infra-alb-xxx.elb.amazonaws.com) |
| Viewer Protocol | HTTPS only |
| Allowed Methods | GET, POST, PUT, DELETE, OPTIONS |
| Cache Policy | CachingDisabled (no caching for API) |
| Origin Protocol | HTTPS only |
| Origin SSL | TLS 1.2+ |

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
| Security Group | Allow 443 (HTTPS only) |
| Target Group | ai-infra-backend-tg |
| Health Check | /health endpoint (HTTP) |

#### ALB Routing Rules

| Path Pattern | Target Group | Priority |
|--------------|--------------|----------|
| /* | ai-infra-backend-tg | 1 |

#### CORS Headers

Configure ALB to add CORS headers (or handle in backend):

| Header | Value |
|--------|-------|
| Access-Control-Allow-Origin | `https://ai-infra-cf.cloudfront.net` |
| Access-Control-Allow-Methods | GET, POST, PUT, DELETE, OPTIONS |
| Access-Control-Allow-Headers | Content-Type, Authorization |

### ECS Cluster

| Component | Configuration |
|-----------|---------------|
| Cluster Name | ai-infra-cluster |
| Capacity Provider | FARGATE, FARGATE_SPOT |
| VPC | ai-infra-vpc |
| Instance Type | Fargate (serverless) |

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

#### Frontend Static Deployment (S3 + CloudFront)

| Component | Configuration |
|-----------|---------------|
| S3 Bucket | ai-infra-frontend |
| Bucket Policy | Deny non-CloudFront access |
| CloudFront | ai-infra-cf-distribution |
| Origin Access | Origin Access Identity (OAI) |
| Price Class | Use all edge locations |
| Viewer Protocol | Redirect HTTP to HTTPS |
| Compressions | Enabled (gzip, brotli) |

### ECS Service Auto-Scaling

| Component | Configuration |
|-----------|---------------|
| Minimum | 2 tasks |
| Maximum | 10 tasks |
| Scalable Dimension | ECS:service:DesiredCount |
| Target CPU | 70% |
| Target Memory | 80% |

### S3 Bucket (Frontend Static)

| Component | Configuration |
|-----------|---------------|
| Bucket Name | ai-infra-frontend |
| Versioning | Enabled |
| Encryption | AES-256 (SSE-S3) |
| Public Access | Blocked |
| Origin Access Identity | CloudFront OAI |
| Website Hosting | Enabled (index.html, error.html) |
| Lifecycle Rule | Move to IA after 30 days |

### CloudFront Distribution

| Component | Configuration |
|-----------|---------------|
| Distribution Name | ai-infra-cf |
| Price Class | All edge locations |
| SSL Certificate | ACM (us-east-1) |
| Viewer Protocol | HTTPS only |
| Allowed Methods | GET, HEAD, OPTIONS, POST, PUT, DELETE |
| Compress | Yes (gzip, brotli) |

#### Behavior 1: Static Content (Default)

| Setting | Value |
|---------|-------|
| Path Pattern | `/*` (default) |
| Origin | ai-infra-frontend.s3.amazonaws.com |
| Cache Policy | CachingOptimized |
| Default TTL | 86400 (1 day) |
| Max TTL | 31536000 (1 year) |

#### Behavior 2: API Proxy

| Setting | Value |
|---------|-------|
| Path Pattern | `/api/*` |
| Origin | ai-infra-alb-xxx.elb.amazonaws.com |
| Cache Policy | CachingDisabled |
| Origin Protocol | HTTPS only |
| Allowed Methods | GET, HEAD, OPTIONS, POST, PUT, DELETE |
| Forward Headers | None (all) |
| Query Forwarding | Forward all |

### RDS MySQL 8.0

| Component | Configuration |
|-----------|---------------|
| Instance Class | db.t3.micro |
| Engine | MySQL 8.0 |
| Storage | 20 GB (gp3) |
| Multi-AZ | stg/prod: Yes | dev: No |
| Public Access | No |
| Subnet Group | ai-infra-db-subnet-group |
| Security Group | Allow 3306 from ECS SG |
| Backup Retention | 7 days |
| Encryption | AES-256 (RDS managed) |
| CloudWatch Logs | Slow query log, Error log |

### ECR Repositories

| Repository | Configuration |
|------------|---------------|
| ai-infra-backend | Lifecycle policy: keep last 10 images |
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

### RDS Instance Configuration

| Setting | dev | stg | prod |
|---------|-----|-----|------|
| Instance Class | db.t3.micro | db.t3.micro | db.t3.micro |
| Multi-AZ | No | Yes | Yes |
| Storage | 20 GB gp3 | 20 GB gp3 | 20 GB gp3 |
| Storage Auto-Scaling | Yes | Yes | Yes |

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
| Allow from ECS | ai-infra-ecs-sg | 3306 |

## Resource Naming Convention

All resources follow: `{env}-{project}-{resource_name}`

| Resource Type | Naming Pattern | Example |
|---------------|----------------|---------|
| VPC | {env}-{project}-vpc | ai-infra-vpc |
| Subnet | {env}-{project}-{type}{az} | ai-infra-public-1a |
| ALB | {env}-{project}-alb | ai-infra-alb |
| CloudFront | {env}-{project}-cf | ai-infra-cf |
| S3 Bucket | {env}-{project}-frontend | ai-infra-frontend |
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

2. **Phase 2: Database & CDN Layer**
   - S3 Bucket for Frontend static assets
   - CloudFront Distribution (all edge locations)
   - RDS MySQL 8.0 setup
   - Secrets Manager configuration

3. **Phase 3: Compute Layer**
   - ECS Cluster
   - Task Definitions
   - ECS Services
   - Load Balancer integration

---
*Design created: 2026-03-19*
*Last updated: 2026-03-19 after updating to MySQL 8.0*

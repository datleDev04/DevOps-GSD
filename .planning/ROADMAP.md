# Roadmap: Ai-Infra

**Created:** 2026-03-19
**Phases:** 4 | **Requirements:** 26 + CI/CD

## Phase Overview

| # | Phase | Goal | Requirements | Success Criteria |
|---|-------|------|--------------|------------------|
| 1 | Network Foundation | VPC, subnets, networking infrastructure | NET-01 to NET-07, ECR-01 to ECR-02, IAC-01 to IAC-03, SEC-01 to SEC-04 | 10 |
| 2 | Database & CDN | RDS MySQL, S3 + CloudFront for static hosting, ALB | RDS-01 to RDS-07, ALB-01 to ALB-06, CDN-01 to CDN-07 | 13 |
| 3 | Compute Layer | ECS Fargate cluster, services | ECS-01 to ECS-07 | 13 |
| 4 | CI/CD Pipeline | Deployment automation, zero-downtime, rollback | CICD-01 to CICD-07 | 10 |

**Total Coverage:** 26/26 requirements mapped (36 completed) ✓

---

## Phase 1: Network Foundation

**Goal:** Establish VPC infrastructure with proper subnet isolation, networking components, and container registry.

### Requirements Covered
- NET-01 to NET-07 (Networking)
- ECR-01 to ECR-03 (Container Registry)
- IAC-01 to IAC-03 (IaC Structure)
- SEC-01 to SEC-04 (Security & Tagging)

### Success Criteria

1. VPC created with 2+ Availability Zones
2. Public subnets contain ALB and NAT Gateway
3. Private subnets configured for ECS tasks with NAT access
4. Database subnets (isolated) ready for RDS placement
5. Internet Gateway attached and routing configured
6. NAT Gateway allows private subnet outbound traffic
7. ECR repositories created for backend and frontend images
8. Terraform/CDK project structure established with modules
9. Remote state backend configured (S3 + DynamoDB)
10. All resources tagged with Environment and ManagedBy

---

## Phase 2: Database & CDN Layer

**Goal:** Deploy managed PostgreSQL database with high availability and configure S3 + CloudFront for Frontend static hosting.

### Requirements Covered
- RDS-01 to RDS-06 (Database)
- CDN-01 to CDN-06 (CDN & Static Hosting)

### Success Criteria

1. RDS PostgreSQL instance deployed in isolated subnets
2. Multi-AZ enabled with automatic failover
3. Parameter group configured for UTF-8 encoding
4. Automated backups configured with 7-day retention
5. Security group allows ECS access on port 5432
6. Database credentials stored in Secrets Manager
7. S3 bucket created for Frontend static assets
8. S3 bucket policy restricts access to CloudFront only
9. CloudFront distribution created
10. CloudFront configured with S3 origin access identity
11. HTTPS enabled with CloudFront
12. CloudFront API proxy configured for /api/* → ALB
13. CORS headers configured for frontend-backend communication

---

## Phase 3: Compute Layer

**Goal:** Deploy containerized applications to ECS Fargate with load balancing and auto-scaling.

### Requirements Covered
- ALB-01 to ALB-06 (Load Balancer)
- ECS-01 to ECS-07 (Container Platform)

### Success Criteria

1. ECS cluster created with Fargate capacity provider
2. Backend task definition created (Django/NodeJS)
3. Task execution role with ECR pull permissions
4. Task role with Secrets Manager access
5. Backend ECS service running with desired count
6. ALB configured with HTTPS listener
7. Backend target group with health checks
8. ECS security group allowing ALB traffic
9. Auto-scaling configured for 2-10 tasks
10. Services respond to health checks
11. End-to-end connectivity verified
12. Frontend accessible via CloudFront URL
13. Frontend can call Backend API via CloudFront /api/* proxy

---

## Phase 4: CI/CD Pipeline

**Goal:** Set up CI/CD pipeline for automated deployments with zero-downtime releases and rollback capabilities.

### Requirements Covered
- CICD-01 to CICD-07 (CI/CD Pipeline)

### Success Criteria

1. CI/CD pipeline configured (GitHub Actions or CodePipeline)
2. Automated testing on pull requests
3. Automated deployment to dev environment
4. Manual promotion to stg/prod environments
5. Zero-downtime deployment (rolling update)
6. Health check verification before completing deployment
7. Automatic rollback on deployment failure
8. Deployment history and logging
9. Secrets management in CI/CD pipeline
10. Docker image tagging strategy

### Gray Areas (TBD)
- CI/CD platform: GitHub Actions vs AWS CodePipeline
- Deployment strategy: Rolling update vs Blue/Green
- Approval gates for production deployments

---

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| NET-01 | Phase 1 | Completed |
| NET-02 | Phase 1 | Completed |
| NET-03 | Phase 1 | Completed |
| NET-04 | Phase 1 | Completed |
| NET-05 | Phase 1 | Completed |
| NET-06 | Phase 1 | Completed |
| NET-07 | Phase 1 | Completed |
| ECR-01 | Phase 1 | Completed |
| ECR-02 | Phase 1 | Completed |
| IAC-01 | Phase 1 | Completed |
| IAC-02 | Phase 1 | Completed |
| IAC-03 | Phase 1 | Completed |
| SEC-01 | Phase 1 | Completed |
| SEC-02 | Phase 1 | Completed |
| SEC-03 | Phase 1 | Completed |
| SEC-04 | Phase 1 | Completed |
| RDS-01 | Phase 2 | Completed |
| RDS-02 | Phase 2 | Completed |
| RDS-03 | Phase 2 | Completed |
| RDS-04 | Phase 2 | Completed |
| RDS-05 | Phase 2 | Completed |
| RDS-06 | Phase 2 | Completed |
| ALB-01 | Phase 2 | Completed |
| ALB-02 | Phase 2 | Completed |
| ALB-03 | Phase 2 | Completed |
| ALB-04 | Phase 2 | Completed |
| ALB-05 | Phase 2 | Completed |
| ALB-06 | Phase 2 | Completed |
| CDN-01 | Phase 2 | Completed |
| CDN-02 | Phase 2 | Completed |
| CDN-03 | Phase 2 | Completed |
| CDN-04 | Phase 2 | Completed |
| CDN-05 | Phase 2 | Completed |
| CDN-06 | Phase 2 | Completed |
| CDN-07 | Phase 2 | Completed |
| ECS-01 | Phase 3 | Completed |
| ECS-02 | Phase 3 | Completed |
| ECS-03 | Phase 3 | Completed |
| ECS-04 | Phase 3 | Completed |
| ECS-05 | Phase 3 | Completed |
| ECS-06 | Phase 3 | Completed |
| ECS-07 | Phase 3 | Completed |
| RST-01 | Phase 3 | Completed |
| RST-02 | Phase 3 | Completed |
| RST-03 | Phase 3 | Completed |
| RST-04 | Phase 3 | Completed |
| RST-05 | Phase 3 | Completed |
| RST-06 | Phase 3 | Completed |

---
*Roadmap created: 2026-03-19*
*Last updated: 2026-03-19 after updating FE-BE communication*

# Requirements: Ai-Infra

**Defined:** 2026-03-19
**Core Value:** Deploy containerized applications to AWS ECS Fargate with high availability, scalability, and infrastructure-as-code practices.

## v1 Requirements

### Network Infrastructure

- [ ] **NET-01**: Create VPC with at least 2 Availability Zones
- [ ] **NET-02**: Create Public subnets for Application Load Balancer
- [ ] **NET-03**: Create Private subnets for ECS tasks (with NAT Gateway)
- [ ] **NET-04**: Create Isolated/Database subnets for RDS
- [ ] **NET-05**: Configure Internet Gateway for public access
- [ ] **NET-06**: Configure NAT Gateway for private subnet outbound access
- [ ] **NET-07**: Configure VPC routing tables

### Container Registry (ECR)

- [ ] **ECR-01**: Create ECR repository for Backend Docker images
- [ ] **ECR-02**: Configure lifecycle policies for image retention

### Database (RDS MySQL)

- [ ] **RDS-01**: Create RDS MySQL 8.0 instance in isolated subnets
- [ ] **RDS-02**: Configure Multi-AZ deployment for stg/prod (dev: single-AZ)
- [ ] **RDS-03**: Set up parameter groups with utf8mb4 encoding
- [ ] **RDS-04**: Configure automated backups with retention policy
- [ ] **RDS-05**: Create security group allowing ECS connection on port 3306
- [ ] **RDS-06**: Configure database credentials via Secrets Manager
- [ ] **RDS-07**: Enable CloudWatch exports for slow query and error logs

### Load Balancer (ALB)

- [ ] **ALB-01**: Create Application Load Balancer in public subnets
- [ ] **ALB-02**: Configure security group allowing HTTP (80) and HTTPS (443)
- [ ] **ALB-03**: Create target groups for Backend service
- [ ] **ALB-04**: Configure health checks for target groups
- [ ] **ALB-05**: Set up HTTPS listener with ACM certificate
- [ ] **ALB-06**: Configure CORS headers for frontend API calls

### CDN & Static Hosting

- [ ] **CDN-01**: Create S3 bucket for Frontend static assets
- [ ] **CDN-02**: Configure S3 bucket policy for CloudFront OAI access
- [ ] **CDN-03**: Create CloudFront distribution for Frontend (all edge locations)
- [ ] **CDN-04**: Configure CloudFront with S3 origin access identity
- [ ] **CDN-05**: Enable CloudFront caching and compression (pay-as-you-go)
- [ ] **CDN-06**: Configure CloudFront security (HTTPS only)
- [ ] **CDN-07**: Configure CloudFront origin for Backend API (/api/* path)

### Container Platform (ECS)

- [ ] **ECS-01**: Create ECS cluster using Fargate capacity provider
- [ ] **ECS-02**: Create Task Definition for Backend (Django/NodeJS)
- [ ] **ECS-03**: Configure task execution IAM role
- [ ] **ECS-04**: Configure task role for Secrets Manager access
- [ ] **ECS-05**: Create Backend ECS Service with desired count
- [ ] **ECS-06**: Configure service auto-scaling policies
- [ ] **ECS-07**: Set up security groups for ECS tasks

### Infrastructure as Code

- [ ] **IAC-01**: Structure Terraform/CDK project with modules
- [ ] **IAC-02**: Configure remote state backend (S3 + DynamoDB)
- [ ] **IAC-03**: Create environment-specific variable files (dev/stg/prod)

### Security & Compliance

- [ ] **SEC-01**: Apply mandatory tags to all resources
- [ ] **SEC-02**: Configure VPC Flow Logs for network monitoring
- [ ] **SEC-03**: Enable encryption at rest for RDS and S3
- [ ] **SEC-04**: Use Secrets Manager for sensitive data

## v2 Requirements

- **CI/CD Pipeline**: GitHub Actions or CodePipeline for deployments
- **Custom Domain**: Route 53 for DNS and ACM certificate for HTTPS
- **Monitoring**: CloudWatch dashboards and alarms
- **WAF/Web ACL**: Additional security layer for CloudFront

## Out of Scope

| Feature | Reason |
|---------|--------|
| Multi-region deployment | Complexity, cost - single region sufficient for v1 |
| EKS (Kubernetes) | ECS Fargate simpler, less operational overhead |
| Serverless (Lambda) | Container-based architecture requested |
| Database read replicas | Can add if performance requires |
| Frontend ECS deployment | Static site on S3+CloudFront is more cost-effective |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| NET-01 - NET-07 | Phase 1 | Pending |
| ECR-01 - ECR-02 | Phase 1 | Pending |
| IAC-01 - IAC-03 | Phase 1 | Pending |
| SEC-01 - SEC-04 | Phase 1 | Pending |
| ALB-01 - ALB-06 | Phase 2 | Pending |
| CDN-01 - CDN-07 | Phase 2 | Pending |
| RDS-01 - RDS-07 | Phase 2 | Pending |
| ECS-01 - ECS-07 | Phase 3 | Pending |

**Coverage:**
- v1 requirements: 27 total
- Mapped to phases: 27
- Unmapped: 0 ✓

---
*Requirements defined: 2026-03-19*
*Last updated: 2026-03-19 after updating to MySQL 8.0*

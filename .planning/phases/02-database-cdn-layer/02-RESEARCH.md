# Research: Phase 2 - Database & CDN Layer

## Overview
This phase builds the data and delivery layers of the `Ai-Infra` project. It includes a managed MySQL database, a static asset bucket, a content delivery network, and an application load balancer.

## RDS MySQL 8.0
- **Engine**: MySQL 8.0.35 (current stable).
- **Instance**: `db.t3.micro` is suitable for dev/stg. For prod, we might consider `db.m6g.large` later, but for v1, `db.t3.micro` fits the cost constraints.
- **Storage**: `gp3` is 20% cheaper than `gp2` and allows independent IOPS configuration.
- **Multi-AZ**: Synchronous replication to a standby instance in a different AZ. Essential for stg/prod.
- **Backups**: Enabled with 7-day retention.
- **Parameter Groups**: `character_set_server = utf8mb4` and `collation_server = utf8mb4_unicode_ci` to support all characters.
- **Encryption**: KMS (AWS managed) encryption at rest.

## S3 & CloudFront (Static Hosting)
- **S3 Bucket**: Private, encryption enabled.
- **Origin Access**: Use **Origin Access Control (OAC)** instead of the deprecated Origin Access Identity (OAI) for better security and support for newer AWS regions/encryption.
- **CloudFront**:
  - **Origin 1 (Static)**: S3 Bucket.
  - **Origin 2 (API)**: ALB (Application Load Balancer).
  - **Behaviors**:
    - `Default (*)` -> S3 Primary origin (Frontend JS/HTML).
    - `/api/*` -> ALB origin (Backend).
- **Security**: Redirect HTTP to HTTPS.

## Application Load Balancer (ALB)
- **Purpose**: API gateway for ECS Fargate tasks (Phase 3).
- **Config**: Public subnets, listeners for 80 (redirect to 443) and 443 (HTTPS).
- **Target Groups**: One for the backend ECS service.
- **Health Checks**: `/health` endpoint on port 8000/3000.
- **ACM**: Requires a certificate for the domain. If no domain is provided yet, we'll use the ALB DNS (HTTP only) or a self-signed/placeholder if needed, but standard practice is fetching an ACM cert if a domain is available. Since `CUSTOM DOMAIN` is Phase 4, we'll focus on the ALB structure.

## Secrets Manager
- **Storage**: Store DB host, port, username, and password as a JSON secret.
- **Access**: ECS Tasks (Phase 3) will need a policy to read this.
- **Encryption**: KMS encrypted.

## Cost Optimization (FinOps)
- **RDS**: Single-AZ for dev saves ~50% of RDS cost.
- **CloudFront**: Disable logging if not needed (costs for storage).
- **ALB**: Fixed cost ~$18-20/month.

## Success Criteria Mapping
1. RDS PostgreSQL instance deployed (Update: MySQL).
2. Multi-AZ enabled (Stg/Prod).
3. Parameter group utf8mb4.
4. Automated backups.
5. Security group for port 3306.
6. Secrets Manager credentials.
7. S3 bucket for FE.
8. S3 bucket policy (OAC).
9. CloudFront distribution.
10. OAC configured.
11. HTTPS enabled.
12. CloudFront API proxy (/api/*).
13. CORS headers configured.

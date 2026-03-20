# Phase 2: Database & CDN Layer - Plan

## Objective
Establish the managed RDS MySQL database, S3 static assets bucket, CloudFront distribution, and Application Load Balancer (ALB) for dev, stg, and prod environments.

## Roadmap Success Criteria
1. RDS MySQL 8.0 instance deployed in isolated subnets.
2. Multi-AZ enabled for stg/prod (dev: single-AZ).
3. Parameter group configured with `utf8mb4` encoding.
4. Automated backups configured with 7-day retention.
5. Security group allows ECS access on port 3306 (Phase 3 integration).
6. Database credentials stored in AWS Secrets Manager.
7. CloudWatch exports for slow query and error logs enabled.
8. S3 bucket created for Frontend static assets with encryption.
9. CloudFront distribution created with Origin Access Control (OAC).
10. ALB created in public subnets with health check and target group.
11. CloudFront `/api/*` path configured to proxy requests to the ALB.
12. All resources tagged with Environment and `ManagedBy: "DatLe-Agent"`.

## Constraints
- **Naming**: `{env}-{project}-{resource_name}` pattern.
- **Security**: RDS and S3 must be encrypted at rest. No public access to S3.
- **Cost**: `gp3` storage for RDS. Single-AZ for `dev`.
- **Database**: MySQL 8.0.35+ instead of PostgreSQL.

## Execution Steps

### Step 1: Establish Database Layer (RDS)
Create the RDS module and instantiate it for all environments.

**Action**:
1. Create `terraform/modules/rds/`.
   - `main.tf`: RDS instance, subnet group, parameter group, security group.
   - `variables.tf`: Engine, version, instance class, storage, Multi-AZ flag, VPC ID, isolation subnet IDs.
   - `outputs.tf`: Instance endpoint, security group ID.
2. Create `terraform/modules/secrets/`.
   - `main.tf`: Secrets Manager secret and version (initial placeholder credentials).
   - `variables.tf`: Secret name, initial payload.
   - `outputs.tf`: Secret ARN.

### Step 2: Establish Load Balancing Layer (ALB)
Create the ALB module and target groups for the backend service.

**Action**:
1. Create `terraform/modules/alb/`.
   - `main.tf`: ALB, public security group, target group (backend), listener (port 80 for now).
   - `variables.tf`: VPC ID, public subnet IDs, security groups.
   - `outputs.tf`: ALB DNS name, Target Group ARN.

### Step 3: Establish CDN Layer (CloudFront + S3)
Create the CDN module for static hosting and API proxying.

**Action**:
1. Create `terraform/modules/cdn/`.
   - `main.tf`: S3 bucket (frontend), bucket policy, Origin Access Control (OAC), CloudFront distribution.
   - `variables.tf`: Bucket name, ALB origin DNS, tags.
   - `outputs.tf`: CloudFront domain URL, S3 bucket name.

### Step 4: Environment-Specific Configuration Updates
Update `terraform/environments/` to include the new modules.

**Action**:
1. Update `dev/main.tf`, `stg/main.tf`, `prod/main.tf` to invoke `rds`, `alb`, `secrets`, and `cdn` modules.
2. Update `terraform.tfvars` for each environment with new specific values (Multi-AZ flag, instance types).

### Step 5: Verification & Security
Finalize with check-in.

**Action**:
1. Run `terraform validate` and `tflint`.
2. Verify that RDS is only accessible from the ECS security group (to be created in Phase 3, using a placeholder for now).
3. Verify CloudFront correctly routes `/api/*` to the ALB origin.

## Success Criteria Verification (Wave 1)

**Wave 1: Data & Secrets**
- [ ] RDS MySQL 8.0 instances are successfully provisioned in isolated subnets.
- [ ] Database credentials are secure in Secrets Manager.
- [ ] Multi-AZ is disabled for `dev` and enabled for `stg` and `prod`.

**Wave 2: Traffic & CDN**
- [ ] S3 bucket is private and only accessible via CloudFront OAC.
- [ ] ALB is reachable on the public internet (port 80 for v1).
- [ ] CloudFront distribution is active and has two origins (S3 and ALB).

## Rollback Plan
- If `terraform apply` fails, use `terraform destroy` for the partial environment or specific resource if it's orphaned.
- If RDS failed to create due to subnet issues, check Route Tables from Phase 1.

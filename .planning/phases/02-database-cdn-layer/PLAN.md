# Phase 2: Database & CDN Layer - Plan

## Objective
Establish the managed RDS MySQL database, S3 static assets bucket, CloudFront distribution, and Application Load Balancer (ALB) for dev, stg, and prod environments.

## Roadmap Success Criteria
1. RDS MySQL 8.0 instance deployed in isolated subnets.
2. Multi-AZ enabled for stg/prod (dev: single-AZ).
3. Database configuration uses environment-level variables for sizing (instance_class, allocated_storage).
4. Database Identity is dynamic (`db_username` and `db_name` are passed as variables).
5. Database credentials stored in AWS Secrets Manager as a combined JSON object (username + password).
6. CloudFront distribution created with Origin Access Control (OAC).
7. ALB created in public subnets with health check and target group.
8. All resources tagged via `default_tags` (Env, Project).

## Constraints
- **Naming**: `{stage}-{project}-{resource_name}` pattern.
- **Tagging**: Mandatory `default_tags` (Env, Project).
- **Security**: RDS and S3 encrypted. No public S3 access.
- **Cost**: `gp3` storage for RDS. Single-AZ for `dev`.
- **Provider**: Support `aws_profile` and explicit `required_providers`.

## Execution Steps

### Step 1: Establish Database Layer (RDS)
Create the RDS module and instantiate it for all environments.

**Action**:
1. Create `terraform/modules/rds/`.
   - `main.tf`: RDS instance, subnet group, parameter group, security group.
   - `variables.tf`: `db_username`, `db_name`, `instance_class`, `allocated_storage`, `multi_az`, etc.
   - `outputs.tf`: Instance endpoint, security group ID.
2. Create `terraform/modules/secrets/`.
   - `main.tf`: Secrets Manager secret and version (JSON with username/password).
   - `variables.tf`: Initial credentials map.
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
1. Update `dev/main.tf`, `stg/main.tf`, `prod/main.tf` to invoke new modules.
   - **MUST**: Pass `stage = var.stage` and `project = var.project`.
2. Update `variables.tf` and `terraform.tfvars` for each environment.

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

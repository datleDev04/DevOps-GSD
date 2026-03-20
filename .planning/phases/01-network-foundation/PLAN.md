# Phase 1: Network Foundation - Plan

## Objective
Establish the VPC, subnets, networking infrastructure, ECR repositories, and Terraform remote state management for dev, stg, and prod environments.

## Roadmap Success Criteria
1. VPC created with 2+ Availability Zones.
2. Public subnets contain ALB (placeholder) and NAT Gateway.
3. Private subnets configured for ECS tasks with NAT access.
4. Database subnets (isolated) ready for RDS placement.
5. Internet Gateway attached and routing configured.
6. NAT Gateway allows private subnet outbound traffic.
7. ECR repositories created for backend and frontend images.
8. Terraform project structure established with modules.
9. Remote state backend configured (S3 + DynamoDB).
10. All resources tagged with Environment and ManagedBy: "DatLe-Agent".

## Constraints
- **Networking**: VPC with at least 2 AZs, separate Public/Private/Database subnets.
- **Naming**: All resources follow `{env}-{project}-{resource_name}` pattern.
- **Tagging**: Mandatory tags - `Environment`, `ManagedBy: "DatLe-Agent"`.
- **Encryption**: All resources (ECR, DynamoDB) must be encrypted at rest.
- **Cost**: Suggest using single NAT Gateway for non-critical environments (dev/stg).

## Execution Steps

### Step 1: Bootstrap Terraform Remote State
Create the S3 bucket and DynamoDB table for Terraform state management. This must be done manually or via a bootstrap script FIRST.

**Action**:
1. Create `terraform/bootstrap/main.tf` to define the S3 bucket and DynamoDB table.
2. Manually (or via `terraform init && terraform apply`) create these resources in AWS.
3. Once created, subsequent terraform steps will use this backend.

### Step 2: Establish Modular Terraform Structure
Create the base module structure for Networking, IAM, and ECR.

**Action**:
1. Create `terraform/modules/vpc/`.
   - `main.tf`: VPC, IGW, Subnets, NAT Gateway, Route Tables.
   - `variables.tf`: CIDR block, subnets, AZs, tags.
   - `outputs.tf`: VPC ID, Subnet IDs.
2. Create `terraform/modules/ecr/`.
   - `main.tf`: ECR repositories (backend, frontend) with lifecycle policies and encryption.
   - `variables.tf`: Repository names, tags.
   - `outputs.tf`: Repository URLs.
3. Create `terraform/modules/iam/`.
   - `main.tf`: ECS Task Execution Role and Task Role (with least privilege policies).
   - `variables.tf`: Role names, tags.
   - `outputs.tf`: Role ARNs.

### Step 3: Implement Environment-Specific Configuration
Set up the `dev`, `stg`, and `prod` environments using the modules.

**Action**:
1. Create `terraform/environments/dev/main.tf` invoking the modules.
2. Create `terraform/environments/stg/main.tf`.
3. Create `terraform/environments/prod/main.tf`.
4. Define `variables.tf` and `outputs.tf` for each environment.
5. Define `terraform.tfvars` for environment-specific values (CIDRs, AZs).

### Step 4: Verification & Compliance
Ensure code follows all provided rules.

**Action**:
1. Run `terraform validate` on each environment.
2. Run `tflint` to check for best practices.
3. Verify that all resources follow the naming pattern and have mandatory tags.
4. Verify S3 bucket (if any) has `public_access_block`.

## Success Criteria Verification (Wave 1)

**Wave 1: Networking & State**
- [ ] Terraform remote state is active.
- [ ] `terraform plan` for `dev` environment shows correct VPC and subnet configuration (2+ AZs, Public/Private/Isolated).
- [ ] Internet Gateway and NAT Gateway are correctly routed.

**Wave 2: ECR & Security**
- [ ] ECR repositories created with scanning enabled.
- [ ] IAM roles (ECS Task Execution, ECS Task) created with no `Action: "*"`.
- [ ] S3 bucket for state is encrypted and non-public.

## Rollback Plan
- If `terraform apply` fails, analyze logs and rectify.
- Use `terraform destroy` for the specific environment if it's in a broken state.
- Rollback `bootstrap` manually if necessary.

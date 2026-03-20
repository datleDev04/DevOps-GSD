# Phase 3: Compute Layer - Plan

## Objective
Establish the ECS Fargate cluster, task definitions, and services for the backend application across dev, stg, and prod environments. Integrate with the ALB from Phase 2 and add an RDS Proxy for database connection pooling.

## Roadmap Success Criteria
1. ECS cluster created with Fargate capacity provider.
2. Backend task definition created (Django/NodeJS image from ECR).
3. ARM64 (Graviton) set as the default CPU architecture for task efficiency.
4. Task execution IAM role created with ECR pull and Secrets Manager read permissions.
5. Task IAM role created for the application identity.
6. Backend ECS service running in private subnets with health check integration.
7. ALB target group populated with running ECS task IPs.
8. ECS security group configured to only allow traffic from the ALB security group.
9. Auto-scaling configured for 1-5 tasks based on 80% CPU/Memory utilization.
10. RDS Proxy deployed for efficient database connection management.
11. End-to-end connectivity verified (Internet -> CF -> ALB -> ECS -> RDS Proxy -> RDS).

## Constraints
- **Naming**: `{stage}-{project}-{resource_name}` pattern.
- **Tagging**: Mandatory `default_tags` (Env, Project).
- **Cost**: Use **Graviton (ARM64)** for Fargate.
- **Security**: Private subnet tasks. No direct ingress to ECS.
- **Sizing**: Default task size 0.5 vCPU / 1 GB RAM.
- **Provider**: Support `aws_profile` and explicit `required_providers`.

## Execution Steps

### Step 1: Establish Database Proxy (RDS Proxy)
Create the RDS Proxy module to handle connection pooling between ECS and RDS.

**Action**:
1. Create `terraform/modules/rds-proxy/`.
   - `main.tf`: RDS Proxy, target groups, IAM role for proxy-secret access.
   - `variables.tf`: RDS endpoint, target database name, secret ARN, VPC ID, subnet IDs.
   - `outputs.tf`: Proxy endpoint.

### Step 2: Establish Compute Orchestration (ECS Cluster)
Create the ECS cluster and capacity provider module.

**Action**:
1. Create `terraform/modules/ecs-cluster/`.
   - `main.tf`: ECS cluster, Fargate capacity provider associations.
   - `variables.tf`: Cluster name, tags.
   - `outputs.tf`: Cluster ID, Cluster Name.

### Step 3: Define Workload (ECS Task & Service)
Create the module for running the backend container.

**Action**:
1. Create `terraform/modules/ecs-service/`.
   - `main.tf`: Task definition (with ARM64 support), ECS service (with ALB target group), Security Group (ingress from ALB), Auto-scaling target and policies.
   - `variables.tf`: Cluster ID, Task name, Image URL, CPU/RAM, Container port, Target Group ARN, Secret ARN for .env.
   - `outputs.tf`: Service Name.

### Step 4: Environment-Specific Configuration Updates
Update `terraform/environments/` to include the compute layer.

**Action**:
1. Update `dev/main.tf`, `stg/main.tf`, `prod/main.tf` to invoke compute modules.
   - **MUST**: Pass `stage = var.stage` and `project = var.project`.
2. Update `variables.tf` and `terraform.tfvars` for each environment.

### Step 5: Verification & Governance
Finalize and check-in.

**Action**:
1. Run `terraform validate` and `tflint`.
2. Verify that ECS tasks can reach RDS Proxy and RDS via the security groups.
3. Use the AWS CLI or Console to confirm task health and ALB target association.

## Success Criteria Verification (Wave 1)

**Wave 1: Orchestration & Proxy**
- [ ] ECS Cluster is active and accepts Fargate tasks.
- [ ] RDS Proxy is provisioned and connects to the MySQL database.
- [ ] IAM roles for tasks are strictly scoped (no `*` actions).

**Wave 2: Scaling & Networking**
- [ ] ECS tasks successfully start in private subnets with ARM64 architecture.
- [ ] ALB target groups show "Healthy" for backend containers.
- [ ] Scaling policies are attached to the ECS service.

## Rollback Plan
- If `terraform apply` fails, use `terraform destroy` for the compute layer or rollback the specific environment.
- If tasks fail to start (Pending/CrashLoop), check CloudWatch logs and ensure ECR pull permissions are correct.
- If target group stays unhealthy, verify the `/health` endpoint and port mapping.

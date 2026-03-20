# Phase 4: CI/CD Pipeline - Plan

## Objective
Establish the automated delivery and recovery ecosystem for the `Ai-Infra` project using GitLab CI/CD, integrated with AWS ECR, ECS, and Terraform.

## Roadmap Success Criteria
1. GitLab CI/CD pipeline correctly configured with OIDC authentication.
2. Automated builds and ECR pushes on commit/merge events.
3. Terraform state plans generated and displayed in GitLab merge requests.
4. Auto-deployment to `dev` environment upon branch merge.
5. Manual approval gates for promoting code to `stg` and `prod`.
6. Zero-downtime rolling updates verified via ECS Deployment Circuit Breaker.
7. Auto-rollback to the previous task definition if a new deployment fails health checks.
8. SNS notifications configured to alert on pipeline or deployment failures.
9. GitLab environments and protected variables configured for each lifecycle stage.
10. Docker image tagging strategy (SHA + Env) implemented for traceability.

## Constraints
- **Platform**: GitLab CI/CD (not GitHub Actions).
- **Authentication**: Use OIDC for AWS access (No static keys in GitLab).
- **Naming**: `{env}-{project}-{resource_name}` pattern.
- **Rollback**: Must be automated via ECS native features.

## Execution Steps

### Step 1: Establish Secure OIDC Identity
Create the OIDC trust relationship between GitLab and AWS to allow the pipeline to assume IAM roles without static credentials.

**Action**:
1. Update `terraform/modules/iam/`.
   - `main.tf`: AWS IAM Identity Provider for GitLab OIDC.
   - `variables.tf`: GitLab project ID, repository URL.
   - `outputs.tf`: OIDC Role ARN.
2. Create `iam_gitlab_role` that the pipeline will assume.

### Step 2: Establish CI/CD Pipeline (GitLab CI)
Define the `.gitlab-ci.yml` with separate stages for build, plan, and deploy.

**Action**:
1. Create `.gitlab-ci.yml` in the project root.
   - **Stage: Build**: Build the Docker image and push it to ECR with the commit SHA and `latest-dev` tags.
   - **Stage: Plan**: Run `terraform plan` for the target environment and export the plan as a text artifact for review.
   - **Stage: Deploy**: Run `terraform apply` and `aws ecs update-service` to trigger the rolling update.
2. Configure GitLab environment variable `ROLE_ARN` with the OIDC role from Step 1.

### Step 3: Configure Deployment & Rollback Mechanisms
Update ECS service definitions to handle state-aware rollbacks.

**Action**:
1. Update `terraform/modules/ecs-service/`.
   - `main.tf`: Enable `deployment_circuit_breaker` with `rollback = true`.
   - Configure `deployment_maximum_percent = 200` and `deployment_minimum_healthy_percent = 100`.

### Step 4: Notifications & Governance (SNS)
Create an alert topic for pipeline/infrastructure failures.

**Action**:
1. Create `terraform/modules/notifications/`.
   - `main.tf`: SNS Topic, IAM policies for GitLab publish access.
   - `variables.tf`: Topic name.
2. Add a `post-deploy` failure hook in GitLab CI to publish to this SNS topic.

### Step 5: Final Verification & DR Mock
Test the recovery logic.

**Action**:
1. Run a full pipeline to `dev`.
2. Mock a deployment failure (e.g., bad health check URL) to verify the **Auto-Rollback** functionality.
3. Confirm that the **Manual Promotion** gate correctly holds for `stg` and `prod`.

## Success Criteria Verification (Wave 1)

**Wave 1: Automation & Security**
- [ ] GitLab CI successfully assumes the AWS IAM OIDC role.
- [ ] Docker images are built and pushed to ECR with unique SHA tags.
- [ ] Terraform plans are visible in the GitLab artifact/console.

**Wave 2: Deployment & Recovery**
- [ ] `dev` automatically updates when the pipeline finishes.
- [ ] `stg` and `prod` deployments remain "Paused" until manually approved.
- [ ] Failed deployments trigger a circuit breaker and roll back automatically.

## Rollback Plan
- If the OIDC link fails, temporarily use AWS Access Keys (highly discouraged but available for override).
- If the pipeline gets stuck in a loop, manually stop the task via the AWS Console to trigger the circuit breaker.
- If Terraform state is corrupted, use S3 versioning (Phase 1) to restore the previous state file.

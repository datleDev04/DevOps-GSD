# Research: Phase 4 - CI/CD Pipeline

## Overview
This phase implements the automation and recovery strategies for the `Ai-Infra` project using GitLab CI/CD and AWS native capabilities.

## GitLab CI/CD with AWS
- **Authentication**: **OIDC (OpenID Connect)** is the modern best practice. It eliminates the need for long-lived `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` in GitLab variables. AWS IAM Identity Providers can trust GitLab's OIDC tokens.
- **Runners**: Shared GitLab runners can be used, but for infrastructure tasks, a private runner in our VPC (Phase 1) could be more secure. However, for v1, shared runners with OIDC are sufficient.
- **Docker-in-Docker (DinD)**: Required for building images. Alternatively, uses tools like `kaniko` for rootless building.

## Image Tagging Strategy
- **SHA Tag**: `v-${CI_COMMIT_SHORT_SHA}`. Unique and traceable.
- **Env Tag**: `latest-dev`, `latest-stg`, `latest-prod`. Allows easy rollback/identification.

## ECS Deployment & Rollback
- **Rolling Update**: Controlled by `deployment_maximum_percent` (e.g., 200%) and `deployment_minimum_healthy_percent` (e.g., 100%).
- **Deployment Trigger**: `aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --task-definition $TASK_DEFINITION_ARN`.
- **Auto-Rollback**: ECS has a built-in feature called `deployment_circuit_breaker`. If a deployment fails health checks repeatedly, it automatically rolls back to the previous stable version. We will enable this.

## Terraform Automation
- **Plan Review**: `terraform plan -out=tfplan` and then `terraform show -no-color tfplan > tfplan.txt`. This txt can be uploaded as an artifact to GitLab.
- **State Locking**: DynamoDB (configured in Phase 1) handles this automatically during the pipeline.

## Disaster Recovery & Backups
- **RDS**: Automated snapshots are standard. We can also schedule manual snapshots before major deployments using a pre-deploy script.
- **S3 (FE)**: Versioning is enabled (Phase 2).
- **Terraform State**: Versioning is enabled on the S3 bucket (Phase 1).

## Cost Optimization (FinOps)
- **GitLab Runners**: Using OIDC and shared runners is cost-effective.
- **Image Retention**: ECR lifecycle policies (Phase 1) keep storage costs low.

## Success Criteria Mapping
1. GitLab CI/CD pipeline configured.
2. Automated testing on PRs/Merges.
3. Automated deploy to `dev`.
4. Manual promotion to `stg`/`prod`.
5. Zero-downtime rolling updates.
6. Health check verification.
7. Auto-rollback on failure.
8. Deployment history/logging.
9. Secrets management (GitLab secrets handled via OIDC/Secrets Manager).
10. Docker image tagging (SHA+Env).

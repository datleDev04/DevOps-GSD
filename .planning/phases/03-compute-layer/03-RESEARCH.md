# Research: Phase 3 - Compute Layer

## Overview
This phase implements the orchestration layer for the backend services using AWS ECS Fargate. It focuses on scalability, availability, and secure integration with the database and secrets layers.

## ECS Fargate
- **Capacity Provider**: Fargate. No Fargate Spot for v1 as per user preference (simpler operations), but worth noting as a 70% cost saver for dev later.
- **CPU Architecture**: **ARM64 (Graviton2/3)**. Following `Rule 05`, we will use ARM64 for better price/performance if the backend image supports it (standard for NodeJS/Python).
- **Task Networking**: `awsvpc` mode is mandatory for Fargate. Tasks will be placed in private subnets.
- **Service Type**: Replica.

## RDS Proxy
- **Constraint**: RDS Proxy must be in the same VPC and subnets as the RDS instance.
- **Benefits**: Reduces connection overhead for serverless/containerized workloads. Handles failover 66% faster than DNS-based failover.
- **Auth**: Integrates with Secrets Manager. IAM role is required for the Proxy to read the secret.

## Auto-Scaling (Target Tracking)
- **CPU Tracking**: Set at 80% as per context.
- **Memory Tracking**: 80% as a secondary metric.
- **Capacity**: 1-5 tasks. For `prod`, we might want min 2 for high availability across AZs.

## Secrets Integration (Backend .env)
- **Pattern**: Instead of manual `.env` files, we inject secrets directly into the container environment variables using the `secrets` section in the task definition.
- **Execution Role**: Needs `secretsmanager:GetSecretValue` permission.
- **Task Role**: Needs permissions to interact with other AWS services (S3, etc. if needed).

## IAM Roles
- **Execution Role**: Pulls images from ECR, sends logs to CloudWatch, and fetches secrets.
- **Task Role**: The actual identity of the running container.

## Cost Optimization (FinOps)
- **Graviton**: ~20% cheaper than x86.
- **Scheduling**: Possible to scale down to 0 for `dev` during off-hours using AWS Instance Scheduler or Lambda + EventBridge.
- **GP3**: Noted from previous phases, but Task definitions don't directly use EBS storage (ephemeral by default).

## Success Criteria Mapping
1. ECS cluster created with Fargate.
2. Backend task definition (Django/NodeJS).
3. ARM64 (Graviton) enabled for tasks.
4. Task execution role (ECR + Secrets).
5. Task role (Secrets Manager).
6. Backend ECS service with desired count.
7. ALB target group integration (configured in Phase 2, updated here).
8. ECS security group (ingress from ALB SG).
9. Auto-scaling (1-5 tasks).
10. Health check verification.
11. RDS Proxy setup.

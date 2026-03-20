# Phase 3: Compute Layer - Context

**Gathered:** 2026-03-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Deploy ECS Fargate cluster with Backend services (Django/NodeJS), configure auto-scaling, integrate with ALB, and set up RDS Proxy for database connection pooling. This phase completes the compute infrastructure for running containerized applications.

</domain>

<decisions>
## Implementation Decisions

### Fargate Compute
- **CPU Architecture**: **ARM64 (AWS Graviton)** for price/performance (Rule 05)
- **Task Size**: 0.5 vCPU, 1 GB RAM
- **Container Port**: 8000 (Django)
- **Capacity Provider**: Fargate only (no Fargate Spot)

### Auto-Scaling
- **Metric**: CPU + Memory based
- **CPU Threshold**: 80%
- **Min/Max Tasks**: 1-5 (per-environment)
- **Scaling Cooldown**: Standard AWS ECS defaults

### Provider & Naming Standards
- **Variable**: Use `stage` instead of `environment`.
- **Tagging**: Use `Env` and `Project` in the `default_tags` block.
- **Profile**: Support `aws_profile` for credentials.
- **Explicit Versioning**: Mandatory `required_providers` blocks.

### RDS Proxy
- **Enabled**: Yes, for ECS connection pooling
- **Purpose**: Efficient database connection reuse, reduce connection overhead

### Secrets Management
- **Storage**: AWS Secrets Manager
- **Secrets stored**:
  - RDS database credentials
  - Backend .env file (as single JSON secret)
- **Access**: Via ECS Task Role IAM permissions
- **Secret structure**: Single JSON secret for backend .env

### Health Checks
- **Backend Health Check**:
  - Type: HTTP /health endpoint
  - Interval: 60 seconds
  - Timeout: 5 seconds
  - Healthy threshold: 2 consecutive successes
  - Unhealthy threshold: 5 consecutive failures
- **Database Monitoring**:
  - CloudWatch metrics + alarms
  - Alerts for CPU, connections, storage

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Project Requirements
- `.planning/PROJECT.md` — Project constraints, naming pattern, mandatory tags
- `.planning/REQUIREMENTS.md` — Phase 3 requirements: ECS-01 to ECS-07
- `.planning/ROADMAP.md` — Phase 3 scope and success criteria
- `.planning/DESIGN.md` — Architecture diagrams, ECS task definitions

### Prior Phase Context
- `.planning/phases/01-network-foundation/01-CONTEXT.md` — Terraform, S3 backend, module structure
- `.planning/phases/02-database-cdn-layer/02-CONTEXT.md` — MySQL 8.0, Multi-AZ, CloudFront

### Architecture Rules
- `.agents/rules/01-architect-standards.md` — VPC with 2+ AZs, naming pattern, mandatory tags

</canonical_refs>

<code_context>
## Existing Code Insights

### Project Status
- **Phase 1 & 2 Completed** — Network foundation (VPC, Subnets, ECR, IAM, RDS, ALB, CDN) established with `stage`, `Env`, and `Project` standards.
- **Module structure**: vpc/, iam/, ecr/, rds/, alb/, cdn/, secrets/
- **New modules for Phase 3**: ecs-cluster/, ecs-service/, rds-proxy/

### Integration Points
- ECS tasks connect to RDS via RDS Proxy (new module)
- ALB routes traffic to ECS tasks (configured in Phase 2)
- Secrets Manager stores credentials (IAM roles from Phase 1)
- CloudFront /api/* routes to ALB (configured in Phase 2)
- Task definitions reference ECR images (created in Phase 1)

### Backend Application Requirements
- Must implement /health endpoint for health checks
- Must read database credentials from Secrets Manager
- Must support environment variables via Secrets Manager

</code_context>

<specifics>
## Specific Ideas

- Fargate only (no Spot) for simpler operations
- Single JSON secret for backend .env
- 80% CPU threshold for auto-scaling
- 60s health check interval with 5 retries

</specifics>

<deferred>
## Deferred Ideas

None — discussion covered Phase 3 scope

</deferred>

---

*Phase: 03-compute-layer*
*Context gathered: 2026-03-19*

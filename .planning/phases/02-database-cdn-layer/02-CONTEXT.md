# Phase 2: Database & CDN Layer - Context

**Gathered:** 2026-03-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Deploy managed MySQL 8.0 database with high availability, configure S3 + CloudFront for Frontend static hosting with API proxy. This phase covers database infrastructure, static asset hosting, and CDN configuration.

**Note:** ECS Fargate compute configuration is Phase 3 scope.

</domain>

<decisions>
## Implementation Decisions

### Database Engine
- **MySQL 8.0** — User specified MySQL instead of PostgreSQL
- **Instance Class**: Variable per environment (default: `db.t3.micro`)
- **Allocated Storage**: Variable per environment (default: `20` GB)
- **Database Identity**:
  - `db_username`: Dynamic (default: `${stage}_admin`)
  - `db_name`: Project-based (default: `${project}`)
  - **Secrets**: Both username and password are stored in AWS Secrets Manager as a JSON object.

### RDS Logging
- **CloudWatch export**: Slow query log + Error logs
- **General log**: Disabled (too verbose, impacts performance)

### Multi-AZ Strategy
- **Per-environment**:
  - dev: Single-AZ
  - stg/prod: Multi-AZ with automatic failover

### CloudFront Configuration
- **Price Class**: All edge locations (global coverage)
- **Cost optimization**: Aggressive caching to minimize requests
- **Billing**: Pay-as-you-go (standard CloudFront model)

### Provider & Naming Standards
- **Variable**: Use `stage` instead of `environment`.
- **Tagging**: Use `Env` and `Project` in the `default_tags` block.
- **Profile**: Support `aws_profile` for credentials.
- **Explicit Versioning**: Mandatory `required_providers` blocks.

### RDS Proxy
- **Deferred to Phase 3** — Connection pooling for ECS tasks handled in compute layer

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Project Requirements
- `.planning/PROJECT.md` — Project constraints, naming pattern, mandatory tags
- `.planning/REQUIREMENTS.md` — Phase 2 requirements: RDS-01 to RDS-06, ALB-01 to ALB-06, CDN-01 to CDN-07
- `.planning/ROADMAP.md` — Phase 2 scope and success criteria
- `.planning/DESIGN.md` — Architecture diagrams, to be updated with MySQL

### Prior Phase Context
- `.planning/phases/01-network-foundation/01-CONTEXT.md` — Terraform, S3 backend, module structure

### Architecture Rules
- `.agents/rules/01-architect-standards.md` — VPC with 2+ AZs, naming pattern, mandatory tags

</canonical_refs>

<code_context>
## Existing Code Insights

### Project Status
- **Phase 1 Completed** — Network foundation (VPC, Subnets, ECR, IAM) established with `stage`, `Env`, and `Project` standards.
- **Module structure from Phase 1**: vpc/, iam/, ecr/, modules/
- **New modules to be created**: rds/, alb/, cdn/, secrets/

### Integration Points
- RDS security group created in Phase 1 (referenced by RDS module)
- ECS will connect to RDS in Phase 3 (consider RDS Proxy)
- CloudFront /api/* behavior routes to ALB (already planned)
- Secrets Manager stores DB credentials (Phase 1 already configured IAM for this)

### Changes Required
- **RDS Module**: Add `db_username` and `db_name` variables.
- **Environment Config**: Lift-up `instance_class` and `allocated_storage` to environment variables.
- **Secrets Module**: Store JSON payload with `username` and `password`.

</code_context>

<specifics>
## Specific Ideas

- MySQL 8.0 instead of PostgreSQL (user preference)
- RDS logs: Slow query + Error logs to CloudWatch
- CloudFront pay-as-you-go with aggressive caching

</specifics>

<deferred>
## Deferred Ideas

- **ECS Fargate compute** — Phase 3 (CPU, Memory, Task sizing, Auto-scaling)
- **RDS Proxy** — Phase 3 (ECS connection pooling to RDS)

</deferred>

---

*Phase: 02-database-cdn-layer*
*Context gathered: 2026-03-19*

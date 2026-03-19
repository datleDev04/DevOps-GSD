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
- Instance Class: **db.t3.micro** (2 vCPU, 4 GiB RAM)
- Storage: **gp3** with **20 GB** initial, **auto-scaling enabled**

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
- **Billing**: Pay-as-you-go (standard CloudFront model, no upfront costs)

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
- **Greenfield IaC project** — Terraform modules to be created
- **Module structure from Phase 1**: vpc/, iam/, ecr/, security/, modules/
- **New modules needed**: rds/, alb/, cdn/, secrets/

### Integration Points
- RDS security group created in Phase 1 (referenced by RDS module)
- ECS will connect to RDS in Phase 3 (consider RDS Proxy)
- CloudFront /api/* behavior routes to ALB (already planned)
- Secrets Manager stores DB credentials (Phase 1 already configured IAM for this)

### Changes Required
- Update DESIGN.md: Change PostgreSQL to MySQL 8.0
- Update REQUIREMENTS.md: Change engine from PostgreSQL to MySQL
- Update module structure: Add rds/, alb/, cdn/ directories

</code_context>

<specifics>
## Specific Ideas

- MySQL 8.0 instead of PostgreSQL (user preference)
- RDS logs: Slow query + Error logs to CloudWatch
- CloudFront pay-as-you-go with aggressive caching

</specifics>

<deferred>
## Deferred Ideas

- **ECS Fargate compute configuration** — Phase 3 (CPU, Memory, Task sizing)
- **RDS Proxy** — Phase 3 (ECS connection pooling to RDS)

</deferred>

---

*Phase: 02-database-cdn-layer*
*Context gathered: 2026-03-19*

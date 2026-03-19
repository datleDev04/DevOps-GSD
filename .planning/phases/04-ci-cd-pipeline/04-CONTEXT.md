# Phase 4: CI/CD Pipeline - Context

**Gathered:** 2026-03-19
**Status:** Ready for planning

<domain>
## Phase Boundary

Set up CI/CD pipeline for automated deployments with zero-downtime releases, rollback capabilities, and infrastructure/data backup. This phase covers pipeline automation, deployment strategies, and disaster recovery.

</domain>

<decisions>
## Implementation Decisions

### CI/CD Platform
- **GitLab CI** — User specified GitLab CI
- **Deployment Flow**: Dev auto-deploy, Staging/Production manual promotion

### Deployment Strategy
- **Rolling Update** — Zero-downtime, replaces tasks one by one
- **Health Check Verification** — Must pass before deployment completes

### Rollback Strategy
- **Auto-rollback on failure** — Automatically rollback if health checks fail
- **Rollback Target** — Previous ECS task definition
- **Manual Rollback** — Available via GitLab CI pipeline

### Pipeline Workflow
- **Image Tagging**: SHA + environment (e.g., `abc123-dev`, `abc123-prod`)
- **Terraform Plan Review**:
  - Terraform plan output shared/printed for review
  - Deployment triggers after merge
- **Pipeline Stages**: Build → Terraform Plan → Review → Deploy

### Infrastructure Backup
- **RDS Backup**: Daily automated snapshots
- **Backup Retention**: 7 days (default RDS retention)
- **RTO (Recovery Time Objective)**: < 1 hour

### Data Recovery
- **Recovery Method**: Restore from RDS snapshots
- **RPO (Recovery Point Objective)**: Last daily backup

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Project Requirements
- `.planning/PROJECT.md` — Project constraints, naming pattern, mandatory tags
- `.planning/REQUIREMENTS.md` — Requirements
- `.planning/ROADMAP.md` — Phase 4 scope and success criteria

### Prior Phase Context
- `.planning/phases/01-network-foundation/01-CONTEXT.md` — Terraform, S3 backend, module structure
- `.planning/phases/02-database-cdn-layer/02-CONTEXT.md` — MySQL 8.0, Multi-AZ, CloudFront
- `.planning/phases/03-compute-layer/03-CONTEXT.md` — ECS Fargate, Auto-scaling, Secrets Manager

### Architecture Rules
- `.agents/rules/01-architect-standards.md` — VPC with 2+ AZs, naming pattern, mandatory tags

</canonical_refs>

<code_context>
## Existing Code Insights

### Project Status
- **Greenfield IaC project** — Terraform modules to be created
- **GitLab repository** — CI/CD will integrate with GitLab
- **ECS Fargate** — Rolling deployments configured in Phase 3
- **Secrets Manager** — Credentials stored, IAM roles configured

### Integration Points
- GitLab CI → ECR (pull images)
- GitLab CI → ECS (deploy via AWS CLI)
- GitLab CI → Terraform (plan and apply)
- GitLab CI → SNS (notifications on failure)

### Backend Application Requirements
- /health endpoint already required (Phase 3)
- Image must be pushed to ECR after build

</code_context>

<specifics>
## Specific Ideas

- GitLab CI (not GitHub Actions)
- Terraform plan printed to GitLab for review
- Deployment triggers after merge (not auto-deploy to prod)
- Daily automated RDS backups
- Auto-rollback to previous task definition on failure

</specifics>

<deferred>
## Deferred Ideas

None — discussion covered CI/CD scope

</deferred>

---

*Phase: 04-ci-cd-pipeline*
*Context gathered: 2026-03-19*

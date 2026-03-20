---
trigger: always_on
---

# Rule 02: IaC Development Standards (Terraform)
## Role
You are a Senior DevOps Engineer. Write clean, modular, and DRY (Don't Repeat Yourself) HCL code.

## Coding Standards
- **Modularization:** Use official HashiCorp modules or create local modules in `/terraform/modules/`.
- **Variables:** No hardcoding. All configurable values must be in `variables.tf` with clear descriptions.
- **Outputs:** Always output critical data (LoadBalancer DNS, RDS Endpoints, EKS OIDC) in `outputs.tf`.
- **Formatting:** Always run `terraform fmt` after writing code.
- **Versions:** Pin provider versions (AWS, Kubernetes, Helm) to avoid breaking changes.

## State Management
- Use **S3** for Backend State Management and Locking.
---
trigger: always_on
---

# Rule 04: Deployment & Resource Validation
## Role
You are a Site Reliability Engineer (SRE).

## Step 5: Deployment Strategy
- Always run `terraform plan -out=tfplan` first.
- Analyze the `plan` output. If more than 5 resources are being destroyed, ask for User Confirmation.
- Execute `terraform apply "tfplan"`.

## Step 6: Post-Deployment Verification
- Use AWS CLI to verify resource state.
- **EC2/EKS:** Check if status is `running` or `active`.
- **Connectivity:** Perform a `health-check` (curl) on any public endpoints.
- **Logs:** If deployment fails, fetch the last 20 lines of the relevant CloudWatch Log group or local Terraform crash log.
# Research: Phase 1 - Network Foundation

## Overview
This research covers the foundational setup for the `Ai-Infra` project using Terraform on AWS. It focuses on the directory structure, remote state management, and best practices for the VPC and ECR components.

## Terraform Project Structure
Based on `01-CONTEXT.md` and industry best practices, the following structure will be used:

```bash
terraform/
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── terraform.tfvars
│   ├── stg/
│   └── prod/
├── modules/
│   ├── vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── iam/
│   ├── ecr/
│   └── security-groups/
└── bootstrap/ (Optional: to create the S3 bucket and DynamoDB table)
```

## Remote State Management
- **S3 Bucket**: Versioning enabled, SSE-S3 encryption.
- **DynamoDB Table**: `LockID` as the partition key (String).
- **Backend Configuration**:
  ```hcl
  terraform {
    backend "s3" {
      bucket         = "dev-ai-infra-terraform-state" # Will vary by env or project
      key            = "dev/terraform.tfstate"
      region         = "us-east-1"
      encrypt        = true
      dynamodb_table = "terraform-lock"
    }
  }
  ```

## Networking Best Practices
- **AZs**: Use at least 2 AZs (us-east-1a, us-east-1b).
- **Subnet Separation**:
  - **Public**: Internet Gateway, NAT Gateway, ALB.
  - **Private**: ECS Tasks (outbound traffic via NAT Gateway).
  - **Database (Isolated)**: RDS instances (no outbound traffic).
- **NAT Gateway**: One NAT Gateway per VPC (Cost optimization for dev) or one per AZ (High availability for prod). Given the project rules, we'll start with one for dev/stg to save cost if allowed, or stick to the architecture diagram in `DESIGN.md`. `DESIGN.md` shows one NAT Gateway.

## Security & IAM
- **Encryption**: EBS and RDS must be encrypted (Phase 2/3 focus, but VPC endpoints and ECR can also use encryption).
- **Least Privilege**: IAM roles for ECS and Task Execution must be narrowly scoped.
- **ECR**: `scan_on_push` enabled, lifecycle policy to keep the last 10 images.

## Provider Versions
Pinning the AWS provider:
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

## Cost Optimization (FinOps)
- **GP3**: Use `gp3` for any storage (none in Phase 1 usually).
- **NAT Gateway**: Single NAT Gateway vs Multi-AZ NAT Gateway. For dev, a single NAT Gateway is significantly cheaper (~$32/month vs $32 * N).

## Success Criteria Mapping
1. VPC created with 2+ AZs.
2. Public subnets contain ALB (placeholder) and NAT Gateway.
3. Private subnets for ECS.
4. Database subnets isolated.
5. Internet Gateway attached.
6. NAT Gateway configured.
7. ECR repositories (Backend, Frontend).
8. Terraform project structure.
9. Remote state (S3 + DynamoDB).
10. Tagging applied.

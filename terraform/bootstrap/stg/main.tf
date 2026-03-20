# Bootstrap Terraform for dev environment
# Creates S3 bucket and DynamoDB table for remote state

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  default_tags {
    tags = {
      Env     = var.stage
      Project = var.project
    }
  }
  }
}

resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.stage}-${var.project}-terraform-state"

  # Prevent accidental deletion
  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Environment = var.stage
    ManagedBy   = "DatLe-Agent"
    Project     = var.project
  }
}

resource "aws_s3_bucket_versioning" "enabled" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "terraform_locks" {
  name         = "${var.stage}-${var.project}-terraform-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Environment = var.stage
    ManagedBy   = "DatLe-Agent"
    Project     = var.project
  }
}

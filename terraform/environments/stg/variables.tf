variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS Profile Name"
  type        = string
  default     = "default" # User can override this via terraform.tfvars or env var
}

variable "project" {
  description = "Project Name"
  type        = string
  default     = "ai-infra"
}

variable "stage" {
  description = "Environment Name"
  type        = string
  default     = "stg"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "Public subnet CIDRs"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnets" {
  description = "Private subnet CIDRs"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "isolated_subnets" {
  description = "Isolated/Database subnet CIDRs"
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "azs" {
  description = "Availability Zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}


variable "db_password" {
  description = "RDS Master Password"
  type        = string
  sensitive   = true
  default     = "change-me-later"
}

variable "db_username" {
  description = "RDS Master Username"
  type        = string
  default     = "stg_admin"
}

variable "db_name" {
  description = "RDS Database Name"
  type        = string
  default     = "ai_infra"
}

variable "rds_instance_class" {
  description = "RDS Instance Class"
  type        = string
  default     = "db.t3.small"
}

variable "rds_allocated_storage" {
  description = "RDS Allocated Storage"
  type        = number
  default     = 20
}

variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project Name"
  type        = string
  default     = "ai-infra"
}

variable "environment" {
  description = "Environment Name"
  type        = string
  default     = "prod"
}

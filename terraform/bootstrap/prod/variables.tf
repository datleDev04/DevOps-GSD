variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
  variable "aws_profile" {
    description = "AWS Profile Name"
    type        = string
    default     = "default"
  }

}

variable "project" {
  description = "Project Name"
  type        = string
  default     = "ai-infra"
}

variable "stage" {
  description = "Environment Name"
  type        = string
  default     = "prod"
}

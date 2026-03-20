variable "environment" {
  description = "Environment Name"
  type        = string
}

variable "project" {
  description = "Project Name"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}

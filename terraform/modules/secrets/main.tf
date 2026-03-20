# Secrets module
# Stores database credentials

resource "aws_secretsmanager_secret" "rds_credentials" {
  name                    = "${var.stage}-${var.project}-rds-credentials"
  description             = "RDS master credentials for ${var.stage}"
  recovery_window_in_days = 0 # For development, set higher for production
}

resource "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id     = aws_secretsmanager_secret.rds_credentials.id
  secret_string = jsonencode(var.initial_credentials)
}

output "secret_arn" {
  value = aws_secretsmanager_secret.rds_credentials.arn
}

variable "stage" {
  type = string
}

variable "project" {
  type = string
}

variable "initial_credentials" {
  type      = map(string)
  sensitive = true
}

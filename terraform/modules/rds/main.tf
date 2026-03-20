# RDS Module
# Creates MySQL 8.0 instance in isolated subnets

resource "aws_db_subnet_group" "rds" {
  name        = "${var.stage}-${var.project}-rds-subnet-group"
  subnet_ids  = var.subnet_ids
  description = "RDS subnet group for ${var.stage}"
}

resource "aws_db_parameter_group" "mysql8" {
  name   = "${var.stage}-${var.project}-mysql8-params"
  family = "mysql8.0"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "character_set_client"
    value = "utf8mb4"
  }
}

resource "aws_security_group" "rds" {
  name        = "${var.stage}-${var.project}-rds-sg"
  description = "Security group for RDS"
  vpc_id      = var.vpc_id

  # Ingress to be added in Phase 3 for ECS access
  # For now, placeholder or allow VPC CIDR
  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "main" {
  identifier              = "${var.stage}-${var.project}-db"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = var.instance_class
  allocated_storage       = var.allocated_storage
  max_allocated_storage   = 100
  storage_type            = "gp3"
  db_name                 = var.db_name
  username                = var.db_username
  password                = var.db_password # Provided via Secrets Manager in production, but here for bootstrap
  db_subnet_group_name    = aws_db_subnet_group.rds.name
  parameter_group_name    = aws_db_parameter_group.mysql8.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  multi_az                = var.multi_az
  skip_final_snapshot     = true
  backup_retention_period = 7
  storage_encrypted       = true

  enabled_cloudwatch_logs_exports = ["error", "slowquery"]
}

output "db_instance_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "db_security_group_id" {
  value = aws_security_group.rds.id
}

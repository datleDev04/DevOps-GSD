# ECS Service Module
# Backend Fargate workload with auto-scaling

resource "aws_security_group" "ecs" {
  name        = "${var.stage}-${var.project}-ecs-sg"
  description = "ECS Task security group"
  vpc_id      = var.vpc_id

  # Allow ALB to connect
  ingress {
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_ecs_task_definition" "backend" {
  family                   = "${var.stage}-${var.project}-backend"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64" # AWS Graviton (Rule 05)
  }

  container_definitions = jsonencode([
    {
      name      = "backend"
      image     = var.image_url
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]

      environment = var.environment_variables

      secrets = var.secrets # Pass SecretManager ARNs for .env

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${var.stage}/${var.project}-backend"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
          "awslogs-create-group"  = "true"
        }
      }
    }
  ])
}

resource "aws_ecs_service" "main" {
  name            = "${var.stage}-${var.project}-backend"
  cluster         = var.cluster_id
  task_definition = aws_ecs_task_definition.backend.arn
  launch_type     = "FARGATE"
  desired_count   = var.min_tasks

  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [aws_security_group.ecs.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "backend"
    container_port   = var.container_port
  }

  # Allow external changes (auto-scaling) without terraform drift
  lifecycle {
    ignore_changes = [desired_count]
  }
}

# --- Auto Scaling ---

resource "aws_appautoscaling_target" "ecs" {
  max_capacity       = var.max_tasks
  min_capacity       = var.min_tasks
  resource_id        = "service/${var.cluster_name}/${aws_ecs_service.main.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "cpu" {
  name               = "${var.stage}-${var.project}-backend-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 80.0
  }
}

output "ecs_security_group_id" {
  value = aws_security_group.ecs.id
}

variable "stage" { type = string }
variable "project" { type = string }
variable "region" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "alb_security_group_id" { type = string }
variable "cluster_id" { type = string }
variable "cluster_name" { type = string }
variable "target_group_arn" { type = string }
variable "image_url" { type = string }
variable "cpu" { type = string; default = "512" }
variable "memory" { type = string; default = "1024" }
variable "container_port" { type = number; default = 8000 }
variable "execution_role_arn" { type = string }
variable "task_role_arn" { type = string }
variable "min_tasks" { type = number; default = 1 }
variable "max_tasks" { type = number; default = 5 }
variable "environment_variables" { type = list(map(string)); default = [] }
variable "secrets" { type = list(map(string)); default = [] }

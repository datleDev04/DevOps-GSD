# Dev Environment
# Uses modules/vpc, modules/ecr, modules/iam, modules/rds, modules/alb, modules/cdn, modules/ecs-cluster, modules/ecs-service, modules/rds-proxy

terraform {
  backend "s3" {
    bucket         = "prod-ai-infra-terraform-state"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "prod-ai-infra-terraform-lock"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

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

module "vpc" {
  source             = "../../modules/vpc"
  stage              = var.stage
  project            = var.project
  vpc_cidr           = var.vpc_cidr
  public_subnets     = var.public_subnets
  private_subnets    = var.private_subnets
  isolated_subnets   = var.isolated_subnets
  azs                = var.azs
  single_nat_gateway = false
}

module "ecr" {
  source  = "../../modules/ecr"
  stage   = var.stage
  project = var.project
}

module "iam" {
  source  = "../../modules/iam"
  stage   = var.stage
  project = var.project
}

module "secrets" {
  source  = "../../modules/secrets"
  stage   = var.stage
  project = var.project
  initial_credentials = {
    username = var.db_username
    password = var.db_password
  }
}

module "rds" {
  source            = "../../modules/rds"
  stage             = var.stage
  project           = var.project
  vpc_id            = module.vpc.vpc_id
  vpc_cidr          = var.vpc_cidr
  subnet_ids        = module.vpc.isolated_subnet_ids
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  multi_az          = true
  instance_class    = var.rds_instance_class
  allocated_storage = var.rds_allocated_storage
}

module "alb" {
  source            = "../../modules/alb"
  stage             = var.stage
  project           = var.project
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
}

module "cdn" {
  source       = "../../modules/cdn"
  stage        = var.stage
  project      = var.project
  alb_dns_name = module.alb.alb_dns_name
}

# --- Phase 3 Compute ---

module "ecs_cluster" {
  source  = "../../modules/ecs-cluster"
  stage   = var.stage
  project = var.project
}

module "rds_proxy" {
  source         = "../../modules/rds-proxy"
  stage          = var.stage
  project        = var.project
  vpc_id         = module.vpc.vpc_id
  vpc_cidr       = var.vpc_cidr
  subnet_ids     = module.vpc.private_subnet_ids
  db_instance_id = module.rds.db_instance_id
  secret_arn     = module.secrets.secret_arn
}

module "ecs_service" {
  source                = "../../modules/ecs-service"
  stage                 = var.stage
  project               = var.project
  region                = var.region
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  cluster_id            = module.ecs_cluster.cluster_id
  cluster_name          = module.ecs_cluster.cluster_name
  target_group_arn      = module.alb.target_group_arn
  image_url             = "${module.ecr.backend_repository_url}:latest"
  execution_role_arn    = module.iam.ecs_execution_role_arn
  task_role_arn         = module.iam.ecs_task_role_arn
  min_tasks             = 1
  max_tasks             = 5
}

# --- Network Connectivity (Decoupled to avoid cycles) ---

# Allow ECS to connect to RDS Proxy
resource "aws_security_group_rule" "ecs_to_rds_proxy" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = module.rds_proxy.proxy_security_group_id
  source_security_group_id = module.ecs_service.ecs_security_group_id
}

# Allow RDS Proxy to connect to RDS
resource "aws_security_group_rule" "rds_proxy_to_rds" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = module.rds.db_security_group_id
  source_security_group_id = module.rds_proxy.proxy_security_group_id
}

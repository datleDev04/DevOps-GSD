# Dev Environment
# Uses modules/vpc, modules/ecr, modules/iam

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

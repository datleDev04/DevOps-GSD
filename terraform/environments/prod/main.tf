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
  region = var.region
}

module "vpc" {
  source           = "../../modules/vpc"
  environment      = var.environment
  project          = var.project
  vpc_cidr         = var.vpc_cidr
  public_subnets   = var.public_subnets
  private_subnets  = var.private_subnets
  isolated_subnets = var.isolated_subnets
  azs              = var.azs
  single_nat_gateway = false
  tags             = var.tags
}

module "ecr" {
  source      = "../../modules/ecr"
  environment = var.environment
  project     = var.project
  tags        = var.tags
}

module "iam" {
  source      = "../../modules/iam"
  environment = var.environment
  project     = var.project
  tags        = var.tags
}

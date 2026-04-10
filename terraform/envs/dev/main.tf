terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket         = "devops-platform-tfstate-298493766489"
    key            = "dev/vpc/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "devops-platform-tflock"
    encrypt        = true
  }
}

provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source               = "../../modules/vpc"
  project              = "devops-platform"
  vpc_cidr             = "10.0.0.0/16"
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]
  azs                  = ["ap-south-1a", "ap-south-1b"]
  tags = {
    Project     = "devops-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "Ganesh"
  }
}

output "vpc_id"             { value = module.vpc.vpc_id }
output "public_subnet_ids"  { value = module.vpc.public_subnet_ids }
output "private_subnet_ids" { value = module.vpc.private_subnet_ids }

module "eks" {
  source             = "../../modules/eks"
  project            = "devops-platform"
  kubernetes_version = "1.31"
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  tags = {
    Project     = "devops-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "Ganesh"
  }
}

output "cluster_name"     { value = module.eks.cluster_name }
output "cluster_endpoint" { value = module.eks.cluster_endpoint }
output "oidc_provider_arn" { value = module.eks.oidc_provider_arn }

module "alb" {
  source            = "../../modules/alb"
  project           = "devops-platform"
  oidc_provider_arn = module.eks.oidc_provider_arn
  oidc_provider_url = module.eks.oidc_provider_url
  tags = {
    Project     = "devops-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
    Owner       = "Ganesh"
  }
}

output "alb_controller_role_arn" { value = module.alb.alb_controller_role_arn }
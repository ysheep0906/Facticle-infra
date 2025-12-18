############################################
# Providers
############################################
provider "aws" {
  region = var.region
}

############################################
# Core Infrastructure
############################################
module "vpc" {
  source  = "../modules/vpc"
  project = var.project
}

module "iam" {
  source  = "../modules/iam"
  project = var.project
}

############################################
# EKS (생성 단계)
############################################
module "eks" {
  source  = "../modules/eks"
  project = var.project
  region  = var.region

  eks_iam_role_arn  = module.iam.eks_iam_role_arn
  node_iam_role_arn = module.iam.node_iam_role_arn

  public_subnets  = module.vpc.public_subnets
  private_subnets = module.vpc.private_subnets
}

############################################
# Secrets
############################################
module "secrets" {
  source  = "../modules/secrets"
  project = var.project

  db_username = var.db_username
}

############################################
# Data Stores
############################################
module "rds" {
  source  = "../modules/rds"
  project = var.project

  db_username = var.db_username
  db_password = module.secrets.db_password

  vpc_id                      = module.vpc.vpc_id
  rds_subnet_group_name        = module.vpc.rds_subnet_group_name
  node_group_security_group_id = module.eks.node_group_security_group_id
}

module "opensearch" {
  source  = "../modules/opensearch"
  project = var.project

  vpc_id                       = module.vpc.vpc_id
  private_subnets              = module.vpc.private_subnets
  node_group_security_group_id = module.eks.node_group_security_group_id

  backend_irsa_role_arn = module.iam_irsa.backend_irsa_role_arn
  crawler_irsa_role_arn = module.iam_irsa.crawler_irsa_role_arn
}

############################################
# Supporting Services
############################################
module "s3" {
  source  = "../modules/s3"
  project = var.project
}

module "ecr" {
  source  = "../modules/ecr"
  project = var.project
}

############################################
# IRSA (OIDC 필요하므로 EKS 이후)
############################################
module "iam_irsa" {
  source  = "../modules/iam_irsa"
  project = var.project

  aws_iam_openid_connect_provider_arn = module.eks.aws_iam_openid_connect_provider_arn
  aws_iam_openid_connect_provider_url = module.eks.aws_iam_openid_connect_provider_url

  s3_bucket_arn         = module.s3.s3_bucket_arn
  opensearch_domain_arn = module.opensearch.os_domain_arn
  rds_secret_arn        = module.secrets.rds_secret_arn
}

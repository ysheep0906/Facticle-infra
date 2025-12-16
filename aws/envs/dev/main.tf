############################################
# Providers
############################################
provider "aws" {
  region = var.region
}

############################################
# Remote State (infra 참조)
############################################
data "terraform_remote_state" "infra" {
  backend = "s3"

  config = {
    bucket = "facticle-terraform-state"
    key    = "infra/terraform.tfstate"
    region = var.region
  }
}

############################################
# EKS Cluster (Read-only)
############################################
data "aws_eks_cluster" "eks" {
  name = data.terraform_remote_state.infra.outputs.eks_cluster_name
}

data "aws_eks_cluster_auth" "eks" {
  name = data.terraform_remote_state.infra.outputs.eks_cluster_name
}

############################################
# Kubernetes / Helm / Kubectl Providers
############################################
provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks.endpoint
  cluster_ca_certificate = base64decode(
    data.aws_eks_cluster.eks.certificate_authority[0].data
  )
  token = data.aws_eks_cluster_auth.eks.token
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.eks.endpoint
    cluster_ca_certificate = base64decode(
      data.aws_eks_cluster.eks.certificate_authority[0].data
    )
    token = data.aws_eks_cluster_auth.eks.token
  }
}

provider "kubectl" {
  load_config_file = false

  host                   = data.aws_eks_cluster.eks.endpoint
  cluster_ca_certificate = base64decode(
    data.aws_eks_cluster.eks.certificate_authority[0].data
  )
  token = data.aws_eks_cluster_auth.eks.token
}

############################################
# Kubernetes Controllers / GitOps
############################################
module "alb_controller" {
  source  = "../../modules/alb-controller"
  project = var.project

  alb_controller_iam_role_arn = data.terraform_remote_state.infra.outputs.alb_controller_iam_role_arn

  eks_cluster_name = data.terraform_remote_state.infra.outputs.eks_cluster_name

  vpc_id = data.terraform_remote_state.infra.outputs.vpc_id

  providers = {
    kubernetes = kubernetes
    helm       = helm
  }
}


module "argocd" {
  source = "../../modules/argocd"

  providers = {
    kubectl = kubectl
  }
}

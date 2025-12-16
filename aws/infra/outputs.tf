output "eks_cluster_name" {
  value = module.eks.eks_cluster_name
}

output "alb_controller_iam_role_arn" {
  value = module.iam_irsa.alb_controller_iam_role_arn
}

output "vpc_id" {
  value = module.vpc.vpc_id
}
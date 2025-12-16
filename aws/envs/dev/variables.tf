############################################
# Environment
############################################
variable "project" {
  description = "Project name"
  type        = string
  default     = "facticle"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-2"
}

############################################
# EKS (Read-only)
############################################
# ❌ eks_cluster_name 변수 없음
# → infra remote_state에서 가져옴

############################################
# GitOps / Controllers
############################################
variable "argocd_admin_password" {
  description = "ArgoCD admin initial password (bcrypt)"
  type        = string
  sensitive   = true
  default     = null
}

############################################
# Feature Flags (선택)
############################################
variable "enable_alb_controller" {
  description = "Enable AWS Load Balancer Controller"
  type        = bool
  default     = true
}

variable "enable_argocd" {
  description = "Enable ArgoCD"
  type        = bool
  default     = true
}

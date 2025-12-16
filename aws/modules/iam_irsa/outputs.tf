output "alb_controller_iam_role_arn" {
  description = "The ARN of the ALB Controller IAM Role"
  value       = aws_iam_role.alb_role.arn
}

output "backend_irsa_role_arn" {
  description = "Backend IRSA role ARN"
  value       = aws_iam_role.backend_irsa_role.arn
}
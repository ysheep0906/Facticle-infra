output "rds_secret_arn" {
  description = "ARN of RDS secret"
  value       = aws_secretsmanager_secret.rds.arn
}

output "rds_secret_name" {
  description = "Name of RDS secret"
  value       = aws_secretsmanager_secret.rds.name
}

output "db_password" {
  description = "RDS master password"
  value       = random_password.rds.result
  sensitive   = true # 민감한 정보로 표시
}
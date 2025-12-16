output "rds_security_group_id" {
  description = "The ID of the RDS Security Group"
  value       = aws_security_group.rds_sg.id
}

output "endpoint" {
  description = "The RDS endpoint"
  value       = aws_db_instance.mysql.endpoint
}

output "port" {
  description = "The RDS port"
  value       = aws_db_instance.mysql.port
}


output "os_domain_arn" {
  description = "The ARN of the OpenSearch Domain"
  value       = aws_opensearch_domain.search.arn
}

output "os_security_group_id" {
  description = "The ID of the OpenSearch Security Group"
  value       = aws_security_group.os_sg.id
}
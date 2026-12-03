output "app_url" {
  description = "Open this in your browser (wait ~3-5 min after apply for the app to boot)"
  value       = "http://${aws_lb.app.dns_name}"
}

output "ec2_instance_id" {
  description = "EC2 instance ID (connect with: aws ssm start-session --target <id>)"
  value       = aws_instance.app.id
}

output "rds_endpoint" {
  description = "RDS endpoint (empty when enable_rds = false)"
  value       = var.enable_rds ? aws_db_instance.db[0].endpoint : ""
}

output "db_password" {
  description = "DB password. Show it with: terraform output -raw db_password"
  value       = local.db_password
  sensitive   = true
}

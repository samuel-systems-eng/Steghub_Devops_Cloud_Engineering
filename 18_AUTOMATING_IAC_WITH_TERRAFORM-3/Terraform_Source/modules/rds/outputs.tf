output "db_address" {
  description = "Endpoint address of the Project 17 RDS instance"
  value       = aws_db_instance.project17_rds.address
}

output "db_name" {
  description = "Name of the Project 17 database"
  value       = aws_db_instance.project17_rds.db_name
}

output "master_user_secret_arn" {
  description = "ARN of the RDS managed master-user secret"
  value       = aws_db_instance.project17_rds.master_user_secret[0].secret_arn
}

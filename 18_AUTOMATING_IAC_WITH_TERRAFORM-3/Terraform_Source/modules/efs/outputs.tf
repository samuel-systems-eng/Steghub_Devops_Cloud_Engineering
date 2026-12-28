output "file_system_id" {
  description = "ID of the Project 17 EFS file system"
  value       = aws_efs_file_system.project17_efs.id
}

output "wordpress_access_point_id" {
  description = "ID of the WordPress EFS access point"
  value       = aws_efs_access_point.project17_wordpress.id
}

output "tooling_access_point_id" {
  description = "ID of the Tooling EFS access point"
  value       = aws_efs_access_point.project17_tooling.id
}

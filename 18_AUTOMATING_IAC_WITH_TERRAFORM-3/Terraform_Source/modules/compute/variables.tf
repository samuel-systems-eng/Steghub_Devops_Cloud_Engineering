variable "ami_id" {
  description = "Regional Ubuntu AMI ID"
  type        = string
}

variable "keypair" {
  description = "EC2 key pair name"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "bastion_sg_id" {
  description = "Bastion security group ID"
  type        = string
}

variable "nginx_sg_id" {
  description = "Nginx security group ID"
  type        = string
}

variable "webserver_sg_id" {
  description = "Webserver security group ID"
  type        = string
}

variable "internal_alb_dns_name" {
  description = "Internal Application Load Balancer DNS name"
  type        = string
}

variable "nginx_target_group_arn" {
  description = "Nginx target group ARN"
  type        = string
}

variable "wordpress_target_group_arn" {
  description = "WordPress target group ARN"
  type        = string
}

variable "tooling_target_group_arn" {
  description = "Tooling target group ARN"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for Bastion and Nginx"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for WordPress and Tooling"
  type        = list(string)
}

variable "db_address" {
  description = "RDS database address"
  type        = string
}

variable "db_name" {
  description = "RDS database name"
  type        = string
}

variable "master_user_secret_arn" {
  description = "RDS master user secret ARN"
  type        = string
}

variable "efs_file_system_id" {
  description = "EFS file system ID"
  type        = string
}

variable "wordpress_access_point_id" {
  description = "WordPress EFS access point ID"
  type        = string
}

variable "tooling_access_point_id" {
  description = "Tooling EFS access point ID"
  type        = string
}

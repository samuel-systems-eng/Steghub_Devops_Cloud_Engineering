variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "trusted_admin_cidr" {
  description = "Trusted administrator CIDR allowed to access the bastion host"
  type        = string
}

variable "tags" {
  description = "Common tags applied to security group resources"
  type        = map(string)
  default     = {}
}

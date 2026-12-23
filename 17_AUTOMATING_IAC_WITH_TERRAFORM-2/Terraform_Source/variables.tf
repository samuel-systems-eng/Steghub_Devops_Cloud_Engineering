variable "region" {
  default = "eu-north-1"
}

variable "vpc_cidr" {
  default = "172.16.0.0/16"
}

variable "enable_dns_support" {
  default = true
}

variable "enable_dns_hostnames" {
  default = true
}

variable "preferred_number_of_public_subnets" {
  default = 2
}

variable "preferred_number_of_private_subnets" {
  type        = number
  description = "Number of private subnets"
}

variable "tags" {
  description = "A mapping of tags to assign to all resources."
  type        = map(string)
  default     = {}
}

variable "name" {
  type    = string
  default = "ACS"
}

variable "master_username" {
  type        = string
  description = "Project 17 RDS master username"
}

variable "ami" {
  type        = string
  description = "AMI ID for the launch template"
}

variable "keypair" {
  type        = string
  description = "Key pair for the instances"
}

variable "trusted_admin_cidr" {
  type        = string
  description = "Trusted administrator public IPv4 CIDR allowed to SSH to the bastion host"

  validation {
    condition     = can(cidrnetmask(var.trusted_admin_cidr))
    error_message = "Provide a valid IPv4 CIDR, preferably your trusted public IP followed by /32."
  }
}

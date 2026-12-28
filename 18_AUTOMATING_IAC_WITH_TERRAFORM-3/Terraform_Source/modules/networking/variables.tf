variable "availability_zones" {
  description = "Available AWS Availability Zones supplied by the root module"
  type        = list(string)
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
}

variable "preferred_number_of_public_subnets" {
  description = "Number of public subnets to create"
  type        = number
  default     = 2
}

variable "preferred_number_of_private_subnets" {
  description = "Number of private subnets to create"
  type        = number
}

variable "tags" {
  description = "Tags to assign to networking resources"
  type        = map(string)
  default     = {}
}

variable "name" {
  description = "Name prefix for networking resources"
  type        = string
}

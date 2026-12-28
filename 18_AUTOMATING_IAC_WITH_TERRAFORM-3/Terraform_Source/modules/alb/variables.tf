variable "ext_alb_sg_id" {
  description = "Security group ID for the external ALB"
  type        = string
}

variable "int_alb_sg_id" {
  description = "Security group ID for the internal ALB"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of the public subnets used by the external ALB"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "IDs of the private subnets used by the internal ALB"
  type        = list(string)
}

variable "vpc_id" {
  description = "ID of the VPC containing the ALBs and target groups"
  type        = string
}

variable "certificate_arn" {
  description = "ARN of the validated ACM certificate"
  type        = string
}

variable "tags" {
  description = "Common tags applied to ALB resources"
  type        = map(string)
  default     = {}
}

variable "private_subnet_ids" {
  description = "Private subnet IDs used by the RDS subnet group"
  type        = list(string)
}

variable "datalayer_sg_id" {
  description = "Security group ID assigned to the RDS instance"
  type        = string
}

variable "tags" {
  description = "Tags applied to RDS resources"
  type        = map(string)
  default     = {}
}

variable "master_username" {
  description = "Master username for the RDS database"
  type        = string
}

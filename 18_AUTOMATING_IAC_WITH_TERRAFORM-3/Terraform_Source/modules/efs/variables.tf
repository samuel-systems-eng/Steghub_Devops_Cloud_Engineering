variable "private_subnet_ids" {
  description = "Private subnet IDs used for EFS mount targets"
  type        = list(string)
}

variable "datalayer_sg_id" {
  description = "Security group ID assigned to EFS mount targets"
  type        = string
}

variable "tags" {
  description = "Tags applied to EFS resources"
  type        = map(string)
  default     = {}
}

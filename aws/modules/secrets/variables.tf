variable "project" {
  description = "Project name"
  type        = string
  default     = "facticle"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "facticle_user"
}

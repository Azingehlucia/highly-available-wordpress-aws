variable "aws_region" {
  description = "AWS region for deploying WordPress infrastructure"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Name of the WordPress infrastructure project"
  type        = string
  default     = "highly-available-wordpress"
}

variable "vpc_cidr" {
  description = "CIDR block for the project VPC"
  type        = string
  default     = "10.20.0.0/16"
}

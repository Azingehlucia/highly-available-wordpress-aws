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
# --------------------------------------------------
# EC2 CONFIGURATION
# --------------------------------------------------

variable "wordpress_ami_id" {
  description = "Pre-built AMI containing the WordPress application and dependencies"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for WordPress application servers"
  type        = string
  default     = "t3.micro"
}

variable "asg_min_size" {
  description = "Minimum number of WordPress instances"
  type        = number
  default     = 2
}

variable "asg_desired_capacity" {
  description = "Desired number of WordPress instances"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of WordPress instances"
  type        = number
  default     = 4
}

# --------------------------------------------------
# RDS DATABASE CONFIGURATION
# --------------------------------------------------

variable "db_name" {
  description = "Name of the WordPress database"
  type        = string
  default     = "wordpress"
}

variable "db_username" {
  description = "Master username for the WordPress database"
  type        = string
  default     = "wpadmin"
}

variable "db_password" {
  description = "Master password for the WordPress database"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS database instance type"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Allocated RDS storage in GB"
  type        = number
  default     = 20
}


variable "db_engine_version" {
  description = "MySQL engine version for RDS"
  type        = string
  default     = "8.0"
}

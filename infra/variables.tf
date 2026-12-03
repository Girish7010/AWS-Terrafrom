# ------------------------------------------------------------------
# General
# ------------------------------------------------------------------
variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short name used as a prefix for every resource"
  type        = string
  default     = "flaskapp"

  validation {
    condition     = can(regex("^[a-z0-9-]{1,14}$", var.project_name))
    error_message = "Use 1-14 lowercase letters, numbers or dashes (AWS limits ALB/target group names to 32 chars)."
  }
}

variable "environment" {
  description = "Environment name, e.g. dev, stage, prod"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9]{1,6}$", var.environment))
    error_message = "Use 1-6 lowercase letters or numbers."
  }
}

# ------------------------------------------------------------------
# Network
# ------------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "enable_nat_gateway" {
  description = "true = EC2 in a private subnet behind NAT (best practice, ~$32/month extra). false = EC2 in a public subnet, reachable only from the ALB (cheap, fine for dev)."
  type        = bool
  default     = false
}

# ------------------------------------------------------------------
# EC2
# ------------------------------------------------------------------
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Custom AMI ID. Leave empty to use the latest Ubuntu 24.04 in the chosen region."
  type        = string
  default     = ""
}

variable "key_pair" {
  description = "Existing EC2 key pair name for SSH. Leave null to skip (use SSM Session Manager instead)."
  type        = string
  default     = null
}

# ------------------------------------------------------------------
# RDS
# ------------------------------------------------------------------
variable "enable_rds" {
  description = "Create a MySQL RDS database (takes ~10 min to create)"
  type        = bool
  default     = true
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "Database master username"
  type        = string
  default     = "appadmin"
}

variable "db_password" {
  description = "Database password. Leave null and Terraform generates a strong one for you."
  type        = string
  default     = null
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

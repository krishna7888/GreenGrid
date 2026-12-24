variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

variable "aws_profile" {
  description = "AWS CLI profile"
  type        = string
  default     = "participant33"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "GreenGrid"
}

variable "team_name" {
  description = "Team identifier"
  type        = string
  default     = "participant33"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "training"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.50.0.0/16"
}

variable "subnet_cidr" {
  description = "Subnet CIDR block"
  type        = string
  default     = "10.50.1.0/24"
}

variable "instance_type" {
  description = "Approved EC2 instance type"
  type        = string
}

variable "admin_cidr" {
  description = "Approved SSH administrator CIDR"
  type        = string

  validation {
    condition = (
      can(cidrhost(var.admin_cidr, 0)) &&
      var.admin_cidr != "0.0.0.0/0"
    )

    error_message = "Provide a restricted administrator CIDR."
  }
}

variable "public_key_path" {
  description = "Path to GreenGrid SSH public key"
  type        = string
}

variable "artifact_bucket_name" {
  description = "Unique S3 bucket name"
  type        = string
}

variable "instance_profile_name" {
  description = "Optional approved existing IAM instance profile"
  type        = string
  default     = null
}
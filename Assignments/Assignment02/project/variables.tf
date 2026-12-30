variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "availability_zone" {
  description = "AWS availability zone"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr_block))
    error_message = "Enter a valid VPC CIDR block."
  }
}

variable "subnet_cidr_block" {
  description = "CIDR block for public subnet"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr_block))
    error_message = "Enter a valid subnet CIDR block."
  }
}

variable "env_prefix" {
  description = "Environment resource naming prefix"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "public_key" {
  description = "Path to SSH public key"
  type        = string
}

variable "backend_servers" {
  description = "List of Apache backend servers"

  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))

  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      toset([for server in var.backend_servers : server.name]) ==
      toset(["web-1", "web-2", "web-3"])
    )

    error_message = "Define exactly web-1, web-2 and web-3."
  }
}
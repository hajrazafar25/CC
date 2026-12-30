variable "vpc_id" {
  description = "ID of the main VPC"
  type        = string
}

variable "default_route_table_id" {
  description = "Default route table ID"
  type        = string
}

variable "subnet_cidr_block" {
  description = "Public subnet CIDR block"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone"
  type        = string
}

variable "env_prefix" {
  description = "Resource naming prefix"
  type        = string
}
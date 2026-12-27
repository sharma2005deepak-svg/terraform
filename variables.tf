variable "aws_region" {
  description = "AWS region for the VPC"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix used for resource names and tags"
  type        = string
  default     = "terraform-vpc"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for two public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDRs are required."
  }
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for two private subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Exactly two private subnet CIDRs are required."
  }
}

variable "create_nat_gateway" {
  description = "Create one NAT Gateway (incurs AWS hourly and data charges)"
  type        = bool
  default     = true
}

variable "enable_http_https_ingress" {
  description = "Allow inbound HTTP and HTTPS to the security group"
  type        = bool
  default     = true
}

variable "allowed_ssh_cidr" {
  description = "Optional trusted IPv4 CIDR for SSH, e.g. 203.0.113.10/32. Null disables SSH."
  type        = string
  default     = null

  validation {
    condition     = var.allowed_ssh_cidr == null ? true : can(cidrnetmask(var.allowed_ssh_cidr))
    error_message = "allowed_ssh_cidr must be a valid IPv4 CIDR or null."
  }
}

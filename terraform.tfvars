aws_region   = "ap-south-1"
project_name = "terraform-vpc"
environment  = "dev"

vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

private_subnet_cidrs = [
  "10.0.3.0/24",
  "10.0.4.0/24"
]

# NAT Gateway has ongoing hourly and data-processing charges.
create_nat_gateway = true

# Keep null unless SSH is genuinely required. If enabled, use YOUR_PUBLIC_IP/32.
allowed_ssh_cidr = null

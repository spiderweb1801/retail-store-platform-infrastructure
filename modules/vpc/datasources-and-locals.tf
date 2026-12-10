# Datasources
data "aws_availability_zones" "available" {
  state = "available"
}


# Locals Block
locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)

  # App (private) subnets: 2x /18 from 10.0.0.0/16 (newbits = 2 -> /18)
  private_subnets = [for k, az in local.azs : cidrsubnet(var.vpc_cidr, 2, k)]

  # Public subnets: 2x /24 starting at 10.0.128.0/24 (index 128 for newbits = 8)
  public_subnets = [for k, az in local.azs : cidrsubnet(var.vpc_cidr, 8, 128 + k)]

  # DB subnets: 2x /26 inside 10.0.130.0/24 (index 130 for newbits = 8, then +2 bits -> /26)
  db_base_cidr = cidrsubnet(var.vpc_cidr, 8, 130)
  db_subnets   = [for k, az in local.azs : cidrsubnet(local.db_base_cidr, 2, k)]
}

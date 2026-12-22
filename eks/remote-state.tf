# --------------------------------------------------------------------
# Reference the Remote State from VPC Project
# --------------------------------------------------------------------
data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = "tfstate-dev-ap-south-1-lby107" # Name of the remote S3 bucket where the VPC state is stored
    key    = "dev/vpc/terraform.tfstate"     // need to update
    region = "ap-south-1"                    // need to update
  }
}

data "terraform_remote_state" "iam" {
  backend = "s3"

  config = {
    bucket = "tfstate-dev-ap-south-1-lby107" # Name of the remote S3 bucket where the VPC state is stored
    key    = "dev/iam/terraform.tfstate"     // need to update
    region = "ap-south-1"                    // need to update
  }
}

data "terraform_remote_state" "secrets" {
  backend = "s3"

  config = {
    bucket = "tfstate-dev-ap-south-1-lby107" # Name of the remote S3 bucket where the VPC state is stored
    key    = "dev/secrets/terraform.tfstate"     // need to update
    region = "ap-south-1"                    // need to update
  }
}

# --------------------------------------------------------------------
# Output the VPC ID from the remote VPC state
# --------------------------------------------------------------------
output "vpc_id" {
  value = data.terraform_remote_state.vpc.outputs.vpc_id
}

# --------------------------------------------------------------------
# Output the list of private subnets from the VPC
# --------------------------------------------------------------------
output "private_subnet_ids" {
  value = data.terraform_remote_state.vpc.outputs.private_subnet_ids
}


# --------------------------------------------------------------------
# Output the list of public subnets from the VPC
# --------------------------------------------------------------------
output "public_subnet_ids" {
  value = data.terraform_remote_state.vpc.outputs.public_subnet_ids
}



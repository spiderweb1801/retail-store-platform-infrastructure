terraform {
  # Minimum Terraform CLI version required
  required_version = ">= 1.12.0"

  # Required providers and version constraints
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.25"
    }
  }

  # Remote backend configuration using S3 
  backend "s3" {
    bucket       = "tfstate-dev-ap-south-1-lby107"
    key          = "dev/secrets/terraform.tfstate" // need to update
    region       = "ap-south-1"                    // need to update                            
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  # AWS region to use for all resources (from variables)
  region = "ap-south-1"
}
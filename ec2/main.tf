terraform {
  # Minimum Terraform CLI version required
  required_version = ">= 1.12.0"

  # Required providers and version constraints
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }

  # Remote backend configuration using S3 
  backend "s3" {
    bucket       = "tfstate-dev-ap-south-1-lby107"
    key          = "dev/ec2/terraform.tfstate" // need to update
    region       = "ap-south-1"                // need to update                            
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region
}

############################
# Variables
############################
variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair"
  type        = string
  default     = "ec2-keypair"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "name" {
  type    = string
  default = "bastion"
}

############################
# AMI: latest Amazon Linux 2023
############################
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

############################
# Security group
############################
resource "aws_security_group" "bastion" {
  name_prefix = "${var.name}-sg-"
  description = "Bastion SSH access"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id

  ingress {
    description = "SSH from trusted CIDRs"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

############################
# IAM role (SSM Session Manager as a backup access path)
############################
# data "aws_iam_policy_document" "assume" {
#   statement {
#     actions = ["sts:AssumeRole"]
#     principals {
#       type        = "Service"
#       identifiers = ["ec2.amazonaws.com"]
#     }
#   }
# }

# resource "aws_iam_role" "bastion" {
#   name_prefix        = "${var.name}-role-"
#   assume_role_policy = data.aws_iam_policy_document.assume.json
# }

# resource "aws_iam_policy" "ec2_eks" {
#   name        = "bastion-eks-describe-cluster"
#   description = "Allow the bastion to describe the EKS cluster for update-kubeconfig"

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect   = "Allow"
#         Action   = ["eks:*"]
#         Resource = "*"
#       }
#     ]
#   })
# }

# resource "aws_iam_role_policy_attachment" "ec2_eks" {
#   role       = aws_iam_role.bastion.name
#   policy_arn = aws_iam_policy.ec2_eks.arn
# }

# resource "aws_iam_instance_profile" "bastion" {
#   name_prefix = "${var.name}-profile-"
#   role        = aws_iam_role.bastion.name
# }


# resource "aws_iam_role_policy_attachment" "ssm" {
#   role       = aws_iam_role.bastion.name
#   policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
# }

############################
# EC2 instance
############################
resource "aws_instance" "bastion" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  subnet_id                   = data.terraform_remote_state.vpc.outputs.public_subnet_ids[0]
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = var.key_name
  iam_instance_profile        = data.terraform_remote_state.iam.outputs.roles.bastion //aws_iam_instance_profile.bastion.name
  associate_public_ip_address = true

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = true
  }

  user_data = <<-EOF
      #!/bin/bash
      set -euxo pipefail

      dnf update -y

      # Harden SSH
      sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
      sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
      systemctl restart sshd

      # Install kubectl (pick binary by CPU architecture)
      curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/v1.34.1/bin/linux/amd64/kubectl"
      chmod 0755 /usr/local/bin/kubectl

      # Convenience alias and completion for all users
      echo 'alias k=kubectl' > /etc/profile.d/kubectl.sh
      echo 'source <(kubectl completion bash)' >> /etc/profile.d/kubectl.sh

      aws eks update-kubeconfig --region ap-south-1 --name retail-dev-eksdemo1
      kubectl get nodes

      curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
      chmod 700 get_helm.sh
      ./get_helm.sh
      helm version

      helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
      helm repo add aws-secrets-manager https://aws.github.io/secrets-store-csi-driver-provider-aws
      helm repo update


    EOF


  tags = { Name = var.name }

  lifecycle {
    ignore_changes = [ami] # avoid replacement when a newer AMI is published
  }
}


############################
# Outputs
############################
output "bastion_security_group_id" {
  description = "Reference this SG in private instances' ingress rules (port 22)"
  value       = aws_security_group.bastion.id
}
############################
# IAM role (SSM Session Manager as a backup access path)
############################
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "bastion" {
  name_prefix        = "${var.bastion_name}-role-"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

resource "aws_iam_policy" "ec2_eks" {
  name        = "bastion-eks-describe-cluster"
  description = "Allow the bastion to describe the EKS cluster for update-kubeconfig"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["eks:*"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_eks" {
  role       = aws_iam_role.bastion.name
  policy_arn = aws_iam_policy.ec2_eks.arn
}

resource "aws_iam_instance_profile" "bastion" {
  name_prefix = "${var.bastion_name}-profile-"
  role        = aws_iam_role.bastion.name
}


resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.bastion.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
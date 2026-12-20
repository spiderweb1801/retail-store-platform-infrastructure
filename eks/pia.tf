############################################
# Variables
############################################
variable "namespace" {
  description = "Kubernetes namespace of the workload"
  type        = string
  default     = "default"
}

variable "service_account" {
  description = "Kubernetes service account used by the pods"
  type        = string
  default     = "my-app-sa"
}

############################################
# 1. Pod Identity Agent add-on
#    (runs as a DaemonSet, so worker nodes must exist)
############################################
resource "aws_eks_addon" "pod_identity_agent" {
  cluster_name = aws_eks_cluster.main.name
  addon_name   = "eks-pod-identity-agent"

  # Optional: pin a version, otherwise the default for your cluster is used
  # addon_version = "v1.3.4-eksbuild.1"

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"

  # If you manage node groups in the same configuration, add:
  # depends_on = [aws_eks_node_group.this]
}

############################################
# 2. IAM role that pods will assume
############################################
data "aws_iam_policy_document" "pod_identity_trust" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
    ]
  }
}

resource "aws_iam_role" "app" {
  name               = "${aws_eks_cluster.main.name}-${var.namespace}-${var.service_account}"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

# Example permission: replace with whatever your app needs
resource "aws_iam_role_policy_attachment" "app_s3_readonly" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

############################################
# 3. Pod Identity association
#    (links namespace + service account -> IAM role)
############################################
resource "aws_eks_pod_identity_association" "app" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.namespace
  service_account = var.service_account
  role_arn        = aws_iam_role.app.arn

  depends_on = [aws_eks_addon.pod_identity_agent]
}
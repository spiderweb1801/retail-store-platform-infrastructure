resource "aws_iam_role" "secret_manager_iam_role" {
  name               = "${local.name}-secretmanager-iam-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = {
    Name        = "${local.name}-secretmanager-iam-role"
    Environment = var.environment_name
    Component   = "Amazon SecretManager access"
  }
}

############################################
# 1. Policy document + managed IAM policy
############################################
data "aws_iam_policy_document" "catalog_db_secret" {
  statement {
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]

    resources = [
      "arn:aws:secretsmanager:ap-south-1:922085930418:secret:*",
    ]
  }
}

resource "aws_iam_policy" "catalog_db_secret" {
  name        = "catalog-db-secret-read"
  description = "Read access to the catalog DB secret in Secrets Manager"
  policy      = data.aws_iam_policy_document.catalog_db_secret.json
}

############################################
# 2. Attach the policy to a role
#    Replace aws_iam_role.app.name with your role,
#    e.g. the pod identity role from pod_identity.tf
############################################
resource "aws_iam_role_policy_attachment" "catalog_db_secret" {
  role       = aws_iam_role.secret_manager_iam_role.name
  policy_arn = aws_iam_policy.catalog_db_secret.arn
}

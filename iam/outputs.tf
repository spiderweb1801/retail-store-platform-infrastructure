output "roles" {
  value = {
    catalog_pia = aws_iam_role.ebs_csi_iam_role.arn
  }
}
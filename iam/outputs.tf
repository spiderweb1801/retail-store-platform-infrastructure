output "roles" {
  value = {
    ebs_pia           = aws_iam_role.ebs_csi_iam_role.arn
    bastion           = aws_iam_instance_profile.bastion.name
    eks_role_arn      = aws_iam_role.eks_cluster.arn
    eks_nodegroup_arn = aws_iam_role.eks_nodegroup_role.arn
    bastion_arn       = aws_iam_role.bastion.arn
    secretmanager_pia  = aws_iam_role.secret_manager_iam_role.arn
  }
}
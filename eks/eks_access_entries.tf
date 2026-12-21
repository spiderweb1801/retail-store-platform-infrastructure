locals {
  cluster_name = "retail-dev-eksdemo1"

  admin_principals = {
    superuser = "arn:aws:iam::922085930418:user/superuser"                # only if it is NOT OIDC_Admin_Role
    bastion   = data.terraform_remote_state.iam.outputs.roles.bastion_arn //"arn:aws:iam::922085930418:role/bastion-role-077898225c38a87cfdc5eae10a"
  }
}

resource "aws_eks_access_entry" "admin" {
  for_each      = local.admin_principals
  cluster_name  = local.cluster_name
  principal_arn = each.value
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "admin" {
  for_each      = local.admin_principals
  cluster_name  = local.cluster_name
  principal_arn = each.value
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.admin]
}
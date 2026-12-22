############################################
# 2. Pod Identity association
#    Links namespace + service account -> IAM role
# 
############################################
resource "aws_eks_pod_identity_association" "app" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "default"
  service_account = "catalog-mysql-sa"
  role_arn        = data.terraform_remote_state.iam.outputs.roles.secretmanager_pia

}
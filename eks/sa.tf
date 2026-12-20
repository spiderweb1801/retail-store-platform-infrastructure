resource "kubernetes_service_account" "app" {
  metadata {
    name      = var.service_account
    namespace = var.namespace
  }
}
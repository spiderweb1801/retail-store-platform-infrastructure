############################################
# Generate the password (no need to type it anywhere)
# To supply your own instead, declare a sensitive variable
# and use var.db_password in the secret string below.
############################################
resource "random_password" "db" {
  length  = 24
  special = false
}

############################################
# 1. The secret (the container)
#    The name must match the prefix in the IAM policy:
#    catalog-db-secret*
############################################
resource "aws_secretsmanager_secret" "catalog_db" {
  name        = "catalog-db-secret"
  description = "Catalog database credentials"

  # 0 = delete immediately on destroy, so the name can be reused the
  # next day. The default (30 days) blocks recreating the same name.
  recovery_window_in_days = 0
}

############################################
# 2. The secret value (the content)
############################################
resource "aws_secretsmanager_secret_version" "catalog_db" {
  secret_id = aws_secretsmanager_secret.catalog_db.id

  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db.result
    host     = var.db_host
    port     = var.db_port
    dbname   = var.db_name
  })
}

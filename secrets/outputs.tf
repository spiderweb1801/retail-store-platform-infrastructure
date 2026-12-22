output "catalog_db_secret_arn" {
  description = "ARN of the catalog DB secret"
  value       = aws_secretsmanager_secret.catalog_db.arn
}

output "catalog_db_secret_name" {
  description = "Name of the catalog DB secret"
  value       = aws_secretsmanager_secret.catalog_db.name
}
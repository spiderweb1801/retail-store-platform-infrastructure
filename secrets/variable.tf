############################################
# Variables
############################################
variable "db_username" {
  type    = string
  default = "catalog_user"
}

variable "db_host" {
  type    = string
  default = "catalog-db.example.internal"
}

variable "db_port" {
  type    = number
  default = 3306
}

variable "db_name" {
  type    = string
  default = "catalog"
}
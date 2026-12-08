output "service_name" {
  value = "${random_pet.name.id}-${random_id.suffix.hex}"
}

output "db_password" {
  value     = random_password.db.result
  sensitive = true
}

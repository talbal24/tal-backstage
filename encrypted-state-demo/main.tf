resource "random_pet" "name" {
  length = 3
}

resource "random_password" "db" {
  length  = 24
  special = true
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "null_resource" "marker" {
  triggers = {
    name   = random_pet.name.id
    suffix = random_id.suffix.hex
  }
}

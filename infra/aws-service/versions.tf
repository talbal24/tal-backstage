terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# No credentials here: env zero injects them from the project's AWS
# assume-role credential at deploy time. State is managed by env zero.
provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

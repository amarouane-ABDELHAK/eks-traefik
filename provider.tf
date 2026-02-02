provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "GeoStudio-${var.prefix}"
      ManagedBy = "opentofu"
    }
  }
}


provider "helm" {
  kubernetes = {
    config_path    = "~/.kube/config"
  }
}

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.30.0"
    }
  }
}

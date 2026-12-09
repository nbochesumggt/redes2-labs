terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      # Permite que "terraform destroy" borre el grupo aunque Azure haya creado
      # recursos extra dentro (por ejemplo, discos o NIC de diagnostico).
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.subscription_id
}

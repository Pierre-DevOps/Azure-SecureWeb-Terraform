# Resource Group principal
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# Génération d'un suffixe aléatoire pour les noms uniques
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Afficher l'IP publique de la VM
output "web_public_ip" {
  description = "Adresse IP publique de la VM Web"
  value       = azurerm_public_ip.web.ip_address
}

# URL pour accéder au site web
output "web_url" {
  description = "URL du site web"
  value       = "http://${azurerm_public_ip.web.ip_address}"
}

# Nom du Resource Group
output "resource_group_name" {
  description = "Nom du Resource Group"
  value       = azurerm_resource_group.main.name
}

# Nom du Key Vault
output "key_vault_name" {
  description = "Nom du Key Vault"
  value       = azurerm_key_vault.main.name
}

# Informations de connexion SSH
output "ssh_connection" {
  description = "Commande SSH pour se connecter"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.web.ip_address}"
}

# ID du Virtual Network
output "vnet_id" {
  description = "ID du Virtual Network"
  value       = azurerm_virtual_network.main.id
}

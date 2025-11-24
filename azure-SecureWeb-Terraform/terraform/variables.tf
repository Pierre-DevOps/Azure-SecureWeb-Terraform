# Variables principales du projet
variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "secureweb"
}

variable "environment" {
  description = "Environnement (dev, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "switzerlandnorth"
}

variable "admin_username" {
  description = "Nom d'utilisateur admin des VMs"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Mot de passe admin (à stocker dans Key Vault en prod)"
  type        = string
  sensitive   = true
}

variable "allowed_ip" {
  description = "Ton IP publique pour accès SSH/RDP"
  type        = string
}

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
  default     = ""
}
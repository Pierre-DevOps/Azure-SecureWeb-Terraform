# Azure SecureWeb Terraform

Déploiement automatisé d'une infrastructure web sécurisée sur Azure avec Terraform.

Auteur : Pierre  
Formation : Bachelor DevOps - Administrateur système DevOps (RNCP36061)  
Date : Novembre 2024

## Description

Ce projet démontre les compétences suivantes :
- Automatisation de la création de serveurs avec Terraform
- Déploiement automatisé d'infrastructure cloud
- Sécurisation de l'infrastructure (NSG, Key Vault, RBAC)
- Mise en production sur Azure

## Architecture

L'infrastructure déployée comprend :
- 1 Virtual Network avec 2 subnets (web et private)
- 1 VM Linux Ubuntu 22.04 avec Nginx
- 1 Network Security Group avec règles de filtrage
- 1 Azure Key Vault pour le stockage des secrets
- 1 IP publique pour l'accès Internet

Les ressources sont déployées dans la région Switzerland North.

## Prérequis

**Logiciels nécessaires :**
- Terraform >= 1.0
- Azure CLI
- PowerShell >= 7.0
- Git

**Azure :**
- Compte Azure actif
- Droits de création de ressources

## Installation et déploiement

### Cloner le projet
``````bash
git clone https://github.com/Pierre-DevOps/Azure-SecureWeb-Terraform.git
cd Azure-SecureWeb-Terraform
``````

### Déploiement automatique
``````powershell
.\scripts\deploy.ps1
``````

Le script effectue automatiquement :
- Vérification des prérequis
- Connexion Azure
- Récupération de l'IP publique
- Initialisation Terraform
- Déploiement de l'infrastructure

### Déploiement manuel
``````powershell
# Connexion à Azure
az login

# Initialisation
cd terraform
terraform init

# Variables requises
# - allowed_ip : votre IP publique
# - admin_password : mot de passe de la VM (min 12 caractères)

# Déploiement
terraform plan
terraform apply
``````

## Tests

### Test de connectivité
``````powershell
.\scripts\test-connectivity.ps1
``````

### Accès au site web

Après le déploiement, récupérer l'IP publique :
``````powershell
cd terraform
terraform output web_public_ip
``````

Accéder au site : ``http://<IP_PUBLIQUE>``

### Connexion SSH
``````bash
ssh azureadmin@<IP_PUBLIQUE>
``````

## Sécurité

### Network Security Group

Règles configurées :
- Port 80 (HTTP) : accès depuis Internet
- Port 443 (HTTPS) : accès depuis Internet
- Port 22 (SSH) : accès uniquement depuis l'IP autorisée
- Règle par défaut : deny all

### Azure Key Vault

- Stockage du mot de passe administrateur
- Accès réseau restreint par IP
- Soft delete activé (7 jours)

### Variables sensibles

Les variables ``admin_password`` sont marquées comme ``sensitive`` dans Terraform pour éviter leur affichage dans les logs.

## Structure du projet
``````
Azure-SecureWeb-Terraform/
├── terraform/
│   ├── provider.tf      # Configuration du provider Azure
│   ├── variables.tf     # Déclaration des variables
│   ├── main.tf          # Resource Group et ressources de base
│   ├── network.tf       # Configuration réseau (VNet, subnets)
│   ├── security.tf      # NSG et règles de sécurité
│   ├── keyvault.tf      # Azure Key Vault
│   ├── compute.tf       # Machine virtuelle
│   ├── cloud-init.sh    # Script d'initialisation de la VM
│   └── outputs.tf       # Valeurs de sortie
├── scripts/
│   ├── deploy.ps1       # Script de déploiement automatisé
│   ├── destroy.ps1      # Script de destruction de l'infrastructure
│   └── test-connectivity.ps1  # Script de test
├── docs/
└── README.md
``````

## Ressources créées

| Type | Nom | Description |
|------|-----|-------------|
| Resource Group | rg-secureweb-dev | Groupe de ressources principal |
| Virtual Network | vnet-secureweb-dev | Réseau virtuel (10.0.0.0/16) |
| Subnet | snet-web | Subnet pour les VMs web (10.0.1.0/24) |
| Subnet | snet-private | Subnet pour les ressources privées (10.0.2.0/24) |
| NSG | nsg-web-dev | Groupe de sécurité réseau |
| Public IP | pip-web-dev | Adresse IP publique |
| Network Interface | nic-web-dev | Interface réseau de la VM |
| Linux VM | vm-web-dev | Machine virtuelle Ubuntu 22.04 |
| Key Vault | kv-secureweb-XXXXXX | Coffre de clés Azure |

## Suppression de l'infrastructure

Pour supprimer toutes les ressources :
``````powershell
.\scripts\destroy.ps1
``````

Ou manuellement :
``````powershell
cd terraform
terraform destroy
``````

## Points d'amélioration identifiés

- Implémenter des Private Endpoints pour le Key Vault
- Ajouter une configuration RBAC plus granulaire
- Configurer Azure Monitor pour la surveillance
- Mettre en place un système de backup automatique
- Ajouter un certificat SSL/TLS pour HTTPS
- Implémenter un WAF (Web Application Firewall)

## Licence

Projet éducatif - 2025

## Contact

GitHub : https://github.com/Pierre-DevOps

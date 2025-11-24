<#
.SYNOPSIS
    Script de déploiement automatisé de l'infrastructure Azure
.DESCRIPTION
    Déploie une infrastructure web sécurisée sur Azure avec Terraform
.AUTHOR
    Pierre - Bachelor DevOps
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$Environment = "dev",
    
    [Parameter(Mandatory=$false)]
    [switch]$AutoApprove
)

# Couleurs pour les messages
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

# Bannière
Write-Host @"
╔════════════════════════════════════════════════╗
║   Déploiement Infrastructure Azure Terraform   ║
║        Projet Bachelor DevOps - Pierre         ║
╚════════════════════════════════════════════════╝
"@ -ForegroundColor Magenta

# Vérification des prérequis
Write-Info "`n[1/8] Vérification des prérequis..."

# Vérifier Terraform
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Error "❌ Terraform n'est pas installé !"
    exit 1
}
Write-Success "✓ Terraform installé : $(terraform version -json | ConvertFrom-Json | Select-Object -ExpandProperty terraform_version)"

# Vérifier Azure CLI
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "❌ Azure CLI n'est pas installé !"
    exit 1
}
Write-Success "✓ Azure CLI installé"

# Connexion Azure
Write-Info "`n[2/8] Vérification de la connexion Azure..."
$azAccount = az account show 2>$null | ConvertFrom-Json
if (-not $azAccount) {
    Write-Warning "⚠ Pas connecté à Azure. Connexion en cours..."
    az login
    $azAccount = az account show | ConvertFrom-Json
}
Write-Success "✓ Connecté à Azure : $($azAccount.name)"

# Récupérer la subscription ID
$subscriptionId = $azAccount.id
Write-Info "Subscription ID : $subscriptionId"

# Récupérer l'IP publique
Write-Info "`n[3/8] Récupération de votre IP publique..."
$myIP = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()
Write-Success "✓ Votre IP : $myIP"

# Demander le mot de passe admin
Write-Info "`n[4/8] Configuration..."
$adminPassword = Read-Host "Mot de passe admin pour la VM (min 12 caractères)" -AsSecureString
$adminPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($adminPassword)
)

# Initialisation Terraform
Write-Info "`n[5/8] Initialisation de Terraform..."
Set-Location "$PSScriptRoot\..\terraform"
terraform init
if ($LASTEXITCODE -ne 0) {
    Write-Error "❌ Erreur lors de l'initialisation Terraform"
    exit 1
}
Write-Success "✓ Terraform initialisé"

# Variables Terraform
$tfVars = @(
    "-var", "environment=$Environment",
    "-var", "allowed_ip=$myIP/32",
    "-var", "admin_password=$adminPasswordPlain",
    "-var", "subscription_id=$subscriptionId"
)

# Validation Terraform
Write-Info "`n[6/8] Validation de la configuration Terraform..."
terraform validate
if ($LASTEXITCODE -ne 0) {
    Write-Error "❌ Erreur de validation Terraform"
    exit 1
}
Write-Success "✓ Configuration Terraform valide"

# Plan Terraform
Write-Info "`n[7/8] Planification du déploiement..."
terraform plan @tfVars -out=tfplan
if ($LASTEXITCODE -ne 0) {
    Write-Error "❌ Erreur lors de la planification Terraform"
    exit 1
}
Write-Success "✓ Plan Terraform créé"

# Déploiement
Write-Info "`n[8/8] Déploiement de l'infrastructure..."

if ($AutoApprove) {
    terraform apply tfplan
} else {
    Write-Warning "`nLe plan a été généré. Voulez-vous appliquer ces changements ?"
    $confirmation = Read-Host "Taper 'yes' pour continuer"
    if ($confirmation -eq "yes") {
        terraform apply tfplan
    } else {
        Write-Warning "Déploiement annulé."
        Remove-Item tfplan -ErrorAction SilentlyContinue
        exit 0
    }
}

# Nettoyage du fichier de plan
Remove-Item tfplan -ErrorAction SilentlyContinue

if ($LASTEXITCODE -eq 0) {
    Write-Success "`n✅ Déploiement réussi !"
    Write-Info "`nInformations de connexion :"
    terraform output
} else {
    Write-Error "`n❌ Erreur lors du déploiement"
    exit 1
}
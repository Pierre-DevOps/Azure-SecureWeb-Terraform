<#
.SYNOPSIS
    Script de destruction de l'infrastructure Azure
.DESCRIPTION
    Détruit proprement toutes les ressources Azure créées par Terraform
.AUTHOR
    Pierre - Bachelor DevOps
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$Environment = "dev",
    
    [Parameter(Mandatory=$false)]
    [switch]$AutoApprove
)

function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info    { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error   { Write-Host $args -ForegroundColor Red }

Write-Host @"
╔════════════════════════════════════════════════╗
║   Destruction Infrastructure Azure Terraform   ║
║        Projet Bachelor DevOps - Pierre         ║
╚════════════════════════════════════════════════╝
"@ -ForegroundColor Red

Write-Warning "`n⚠️  ATTENTION : Cette action va SUPPRIMER toutes les ressources !"

if (-not $AutoApprove) {
    $confirmation = Read-Host "Êtes-vous sûr de vouloir continuer ? (oui/non)"
    if ($confirmation -ne "oui") {
        Write-Info "Destruction annulée."
        exit 0
    }
}

Write-Info "`n[1/3] Vérification de Terraform..."
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Error "❌ Terraform n'est pas installé !"
    exit 1
}
Write-Success "✓ Terraform trouvé"

Write-Info "`n[2/3] Vérification de la connexion Azure..."
$azAccount = az account show 2>$null | ConvertFrom-Json
if (-not $azAccount) {
    Write-Error "❌ Pas connecté à Azure"
    exit 1
}
Write-Success "✓ Connecté : $($azAccount.name)"

# Récupération IP pour la validation des variables Terraform
$myIP = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()

# Saisie du mot de passe admin pour validation
$adminPassword = Read-Host "Mot de passe admin (pour validation)" -AsSecureString
$adminPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($adminPassword)
)

Write-Info "`n[3/3] Destruction de l'infrastructure..."
Set-Location "$PSScriptRoot\..\terraform"

$tfVars = @(
    "-var", "environment=$Environment",
    "-var", "allowed_ip=$myIP/32",
    "-var", "admin_password=$adminPasswordPlain"
)

if ($AutoApprove) {
    terraform destroy @tfVars -auto-approve
} else {
    terraform destroy @tfVars
}

if ($LASTEXITCODE -eq 0) {
    Write-Success "`n✅ Infrastructure détruite avec succès !"
} else {
    Write-Error "`n❌ Erreur lors de la destruction"
    exit 1
}

<#
.SYNOPSIS
    Script de test de connectivité de l'infrastructure
.DESCRIPTION
    Teste la connectivité et le bon fonctionnement de l'infrastructure déployée
.AUTHOR
    Pierre - Bachelor DevOps
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$PublicIP
)

function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info    { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error   { Write-Host $args -ForegroundColor Red }

Write-Host @"
╔════════════════════════════════════════════════╗
║      Test de Connectivité Infrastructure       ║
║        Projet Bachelor DevOps - Pierre         ║
╚════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

if (-not $PublicIP) {
    Write-Info "`n[1/5] Récupération de l'IP publique depuis Terraform..."
    Set-Location "$PSScriptRoot\..\terraform"
    $tfOutput = terraform output -json | ConvertFrom-Json
    $PublicIP = $tfOutput.web_public_ip.value
    
    if (-not $PublicIP) {
        Write-Error "❌ Impossible de récupérer l'IP"
        exit 1
    }
    Write-Success "✓ IP récupérée : $PublicIP"
}

Write-Info "`n[2/5] Test de ping..."
$pingResult = Test-Connection -ComputerName $PublicIP -Count 4 -Quiet
if ($pingResult) {
    Write-Success "✓ Ping réussi"
} else {
    Write-Warning "⚠ Ping échoué (normal si ICMP bloqué)"
}

Write-Info "`n[3/5] Test du port HTTP (80)..."
$httpTest = Test-NetConnection -ComputerName $PublicIP -Port 80 -WarningAction SilentlyContinue
if ($httpTest.TcpTestSucceeded) {
    Write-Success "✓ Port 80 ouvert"
} else {
    Write-Error "❌ Port 80 fermé"
}

Write-Info "`n[4/5] Test du port HTTPS (443)..."
$httpsTest = Test-NetConnection -ComputerName $PublicIP -Port 443 -WarningAction SilentlyContinue
if ($httpsTest.TcpTestSucceeded) {
    Write-Success "✓ Port 443 ouvert"
} else {
    Write-Warning "⚠ Port 443 fermé"
}

Write-Info "`n[5/5] Test du port SSH (22)..."
$sshTest = Test-NetConnection -ComputerName $PublicIP -Port 22 -WarningAction SilentlyContinue
if ($sshTest.TcpTestSucceeded) {
    Write-Success "✓ Port 22 ouvert"
} else {
    Write-Warning "⚠ Port 22 fermé"
}

Write-Info "`nTest d'accès HTTP..."
try {
    $webResponse = Invoke-WebRequest -Uri "http://$PublicIP" -TimeoutSec 10 -UseBasicParsing
    if ($webResponse.StatusCode -eq 200) {
        Write-Success "✓ Site web accessible !"
        Write-Info "   Code HTTP : $($webResponse.StatusCode)"
    }
} catch {
    Write-Error "❌ Site web inaccessible"
}

Write-Host "`n" + "="*50 -ForegroundColor Cyan
Write-Host "RÉSUMÉ" -ForegroundColor Cyan
Write-Host "="*50 -ForegroundColor Cyan
Write-Info "URL : http://$PublicIP"
Write-Info "SSH : ssh azureadmin@$PublicIP"

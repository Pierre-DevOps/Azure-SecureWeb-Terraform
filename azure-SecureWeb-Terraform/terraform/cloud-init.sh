#!/bin/bash
set -e

# Mise à jour du système
apt-get update

# Installation de Nginx
apt-get install -y nginx

# Démarrage et activation de Nginx
systemctl start nginx
systemctl enable nginx

# Création de la page HTML personnalisée
cat > /var/www/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Projet DevOps - Pierre</title>
    <style>
        body { 
            font-family: Arial, sans-serif; 
            text-align: center; 
            padding: 50px; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); 
            color: white; 
        }
        h1 { font-size: 48px; margin-bottom: 20px; }
        p { font-size: 24px; margin: 10px; }
    </style>
</head>
<body>
    <h1>Infrastructure Deployee avec Terraform</h1>
    <p>Projet Bachelor DevOps - Pierre</p>
    <p>VM securisee sur Azure Suisse Nord</p>
    <p>Nginx installe et configure automatiquement</p>
</body>
</html>
HTML

# Log de fin
echo "Cloud-init termine avec succes" > /var/log/custom-init.log
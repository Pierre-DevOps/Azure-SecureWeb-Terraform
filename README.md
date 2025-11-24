116
117
118
119
120
121
122
123
124
125
126
127
128
129
130
131
132
133
134
135
136
137
138
139
140
141
142
143
144
145
146
147
148
149
150
151
152
153
154
155
156
157
158
159
160
161
162
163
164
165
166
167
168
169
170
171
172
173
174
175
176
177
178
179
180
181
182
183
184
# Azure SecureWeb Terraform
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


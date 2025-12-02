#!/bin/bash
# TP SÉCURITÉ - OWASP JUICE SHOP - SETUP COMPLET
# Ce script installe tous les outils nécessaires

set -e

echo "════════════════════════════════════════════════════════"
echo "TP SÉCURITÉ - SDLC - SETUP COMPLET"
echo "════════════════════════════════════════════════════════"
echo ""

# Vérifier Docker
echo "[1/6] Vérification de Docker..."
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker n'est pas installé"
    echo "Installer depuis: https://docs.docker.com/get-docker/"
    exit 1
fi
echo "✓ Docker trouvé: $(docker --version)"

# Vérifier Git
echo "[2/6] Vérification de Git..."
if ! command -v git &> /dev/null; then
    echo "ERROR: Git n'est pas installé"
    exit 1
fi
echo "✓ Git trouvé: $(git --version)"

# Créer structure des dossiers
echo "[3/6] Création de la structure des dossiers..."
mkdir -p reports/{sast,dast}
mkdir -p logs
mkdir -p config
mkdir -p docker-compose
echo "✓ Dossiers créés"

# Télécharger OWASP Juice Shop
echo "[4/6] Téléchargement OWASP Juice Shop..."
if [ ! -d "juice-shop" ]; then
    git clone https://github.com/juice-shop/juice-shop.git
    echo "✓ Juice Shop téléchargé"
else
    echo "✓ Juice Shop déjà présent"
fi

# Créer .env
echo "[5/6] Création du fichier .env..."
cat > .env << 'EOF'
# Juice Shop
JUICE_SHOP_PORT=3000
JUICE_SHOP_IMAGE=bkimminich/juice-shop:latest

# SonarQube
SONARQUBE_PORT=9000
SONARQUBE_LOGIN=admin
SONARQUBE_PASSWORD=SonarQube_2024
SONARQUBE_TOKEN=

# OWASP ZAP
ZAP_PORT=8080
ZAP_API_KEY=change_this

# Jenkins
JENKINS_PORT=8080
JENKINS_AGENT_PORT=50000

# PostgreSQL (SonarQube)
POSTGRES_USER=sonar
POSTGRES_PASSWORD=sonar_pass
POSTGRES_DB=sonarqube

# Rapports
REPORT_DIR=reports
LOG_DIR=logs
EOF
echo "✓ Fichier .env créé"

# Fichier d'information
echo "[6/6] Création du fichier INFO.txt..."
cat > INFO.txt << 'EOF'
════════════════════════════════════════════════════════
TP SÉCURITÉ - OWASP JUICE SHOP
════════════════════════════════════════════════════════

ÉTAPES SUIVANTES:

1. Démarrer les services:
   bash scripts/01-start-services.sh

2. Exécuter les tests SAST (SonarQube):
   bash scripts/02-run-sast.sh

3. Exécuter les tests DAST (OWASP ZAP):
   bash scripts/03-run-dast.sh

4. Générer le rapport complet:
   bash scripts/04-generate-report.sh

5. Arrêter les services:
   bash scripts/05-stop-services.sh

ACCÈS AUX OUTILS:
- Juice Shop:  http://localhost:3000
- SonarQube:   http://localhost:9000 (admin/SonarQube_2024)
- Jenkins:     http://localhost:8080 (si activé)
- OWASP ZAP:   http://localhost:8080/zapui/ (mode GUI)

FICHIERS IMPORTANTS:
- .env                 : Configuration
- docker-compose.yml   : Services Docker
- .gitlab-ci.yml       : Pipeline GitLab
- Jenkinsfile          : Pipeline Jenkins
- reports/             : Rapports générés
- logs/                : Fichiers logs

Pour les questions: Consultez le guide complet dans README.md
EOF
echo "✓ INFO.txt créé"

echo ""
echo "════════════════════════════════════════════════════════"
echo "✓ SETUP TERMINÉ!"
echo "════════════════════════════════════════════════════════"
echo ""
echo "Prochaine étape: bash scripts/01-start-services.sh"

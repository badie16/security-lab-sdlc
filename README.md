# TP Sécurité - OWASP Juice Shop

Guide complet pour exécuter un audit de sécurité SAST/DAST sur OWASP Juice Shop.

## Prérequis

- Docker et Docker Compose
- Git
- Bash (Linux/macOS) ou Powershell (Windows)
- Au minimum 4GB de RAM disponible

## Installation Rapide

\`\`\`bash
# 1. Setup initial
bash scripts/00-setup.sh

# 2. Démarrer les services
bash scripts/01-start-services.sh

# 3. Attendre 30 secondes que tout soit prêt

# 4. Exécuter les analyses
bash scripts/02-run-sast.sh
bash scripts/03-run-dast.sh

# 5. Générer le rapport
bash scripts/04-generate-report.sh
\`\`\`

## Services Disponibles

- **Juice Shop**: http://localhost:3000
- **SonarQube**: http://localhost:9000 (admin/SonarQube_2024)
- **ZAP API**: http://localhost:8080

## Fichiers Importants

- `.env` - Configuration des variables
- `docker-compose.yml` - Services Docker
- `.gitlab-ci.yml` - Pipeline GitLab
- `Jenkinsfile` - Pipeline Jenkins
- `scripts/` - Scripts d'exécution
- `reports/` - Rapports générés

## Nettoyage

\`\`\`bash
bash scripts/05-stop-services.sh

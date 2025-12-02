#!/bin/bash
# Analyse SAST avec SonarQube

set -e

source .env

echo "═════════════════════════════════════════════"
echo "ANALYSE SAST - SONARQUBE"
echo "═════════════════════════════════════════════"
echo ""

cd juice-shop

# Vérifier SonarQube actif
echo "[1/4] Vérification de SonarQube..."
max_attempts=30
attempt=0
while ! curl -s http://localhost:$SONARQUBE_PORT/api/system/health > /dev/null 2>&1; do
    attempt=$((attempt+1))
    if [ $attempt -gt $max_attempts ]; then
        echo "ERROR: SonarQube n'a pas démarré (timeout)"
        exit 1
    fi
    echo "  Attente de SonarQube... ($attempt/$max_attempts)"
    sleep 2
done
echo "✓ SonarQube actif"

# Vérifier/Créer Token
echo "[2/4] Vérification du token SonarQube..."
if [ -z "$SONARQUBE_TOKEN" ] || [ "$SONARQUBE_TOKEN" = "" ]; then
    echo "  Génération du token..."
    # Note: Dans un vrai projet, générer le token via l'API
    SONARQUBE_TOKEN=$(curl -s -X POST \
      -u admin:$SONARQUBE_PASSWORD \
      http://localhost:$SONARQUBE_PORT/api/user_tokens/generate \
      -d "name=juice-shop-token" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    echo "  Token: $SONARQUBE_TOKEN"
fi

# Télécharger SonarScanner
echo "[3/4] Vérification de SonarScanner..."
if [ ! -f "sonar-scanner" ]; then
    echo "  Téléchargement de SonarScanner..."
    curl -s -o sonar-scanner.zip https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-6.0.0.4432-linux.zip
    unzip -q sonar-scanner.zip
    rm sonar-scanner.zip
    mv sonar-scanner-* sonar-scanner
fi
echo "✓ SonarScanner prêt"

# Exécuter l'analyse
echo "[4/4] Exécution de l'analyse SAST..."
./sonar-scanner/bin/sonar-scanner \
  -Dsonar.projectKey=juice-shop \
  -Dsonar.projectName="OWASP Juice Shop" \
  -Dsonar.sources=. \
  -Dsonar.exclusions=node_modules/**/*,dist/**/*,test/**/*,coverage/**/* \
  -Dsonar.host.url=http://localhost:$SONARQUBE_PORT \
  -Dsonar.login=$SONARQUBE_TOKEN \
  -Dsonar.sourceEncoding=UTF-8

cd ..

echo ""
echo "═════════════════════════════════════════════"
echo "✓ ANALYSE SAST TERMINÉE"
echo "═════════════════════════════════════════════"
echo "Résultats: http://localhost:$SONARQUBE_PORT/dashboard?id=juice-shop"

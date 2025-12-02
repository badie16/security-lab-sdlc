#!/bin/bash
# Démarrer tous les services Docker

set -e

echo "═════════════════════════════════════════════"
echo "DÉMARRAGE DES SERVICES"
echo "═════════════════════════════════════════════"

# Charger variables
source .env

echo "[1/4] Vérification des images Docker..."
docker pull $JUICE_SHOP_IMAGE
docker pull sonarqube:lts-community
docker pull postgres:15-alpine
echo "✓ Images téléchargées"

echo "[2/4] Démarrage de PostgreSQL (pour SonarQube)..."
docker run -d \
  --name postgres_sonar \
  -e POSTGRES_USER=$POSTGRES_USER \
  -e POSTGRES_PASSWORD=$POSTGRES_PASSWORD \
  -e POSTGRES_DB=$POSTGRES_DB \
  -p 5432:5432 \
  postgres:15-alpine
echo "✓ PostgreSQL démarré"
sleep 5

echo "[3/4] Démarrage de SonarQube..."
docker run -d \
  --name sonarqube_server \
  -e SONAR_JDBC_URL=jdbc:postgresql://postgres_sonar:5432/$POSTGRES_DB \
  -e SONAR_JDBC_USERNAME=$POSTGRES_USER \
  -e SONAR_JDBC_PASSWORD=$POSTGRES_PASSWORD \
  -p $SONARQUBE_PORT:9000 \
  sonarqube:lts-community
echo "✓ SonarQube démarré (accès: http://localhost:$SONARQUBE_PORT)"
sleep 10

echo "[4/4] Démarrage de Juice Shop..."
docker run -d \
  --name juice_shop \
  -p $JUICE_SHOP_PORT:3000 \
  $JUICE_SHOP_IMAGE
echo "✓ Juice Shop démarré (accès: http://localhost:$JUICE_SHOP_PORT)"

echo ""
echo "═════════════════════════════════════════════"
echo "✓ TOUS LES SERVICES SONT ACTIFS"
echo "═════════════════════════════════════════════"
echo ""
echo "ACCÈS:"
echo "  - Juice Shop:  http://localhost:$JUICE_SHOP_PORT"
echo "  - SonarQube:   http://localhost:$SONARQUBE_PORT"
echo "  - PostgreSQL:  localhost:5432"
echo ""
echo "Utilisateur SonarQube: admin"
echo "Mot de passe SonarQube: $SONARQUBE_PASSWORD"

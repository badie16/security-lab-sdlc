#!/bin/bash
# Arrêter tous les services

echo "═════════════════════════════════════════════"
echo "ARRÊT DES SERVICES"
echo "═════════════════════════════════════════════"

echo "Arrêt de Juice Shop..."
docker stop juice_shop 2>/dev/null || echo "  (pas actif)"
docker rm juice_shop 2>/dev/null || true

echo "Arrêt de SonarQube..."
docker stop sonarqube_server 2>/dev/null || echo "  (pas actif)"
docker rm sonarqube_server 2>/dev/null || true

echo "Arrêt de PostgreSQL..."
docker stop postgres_sonar 2>/dev/null || echo "  (pas actif)"
docker rm postgres_sonar 2>/dev/null || true

echo ""
echo "✓ TOUS LES SERVICES ARRÊTÉS"

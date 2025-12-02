#!/bin/bash
# Analyse DAST avec OWASP ZAP

set -e

source .env

echo "═════════════════════════════════════════════"
echo "ANALYSE DAST - OWASP ZAP"
echo "═════════════════════════════════════════════"
echo ""

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="reports/dast/zap-report-${TIMESTAMP}.html"
JSON_FILE="reports/dast/zap-report-${TIMESTAMP}.json"

# Vérifier Juice Shop
echo "[1/3] Vérification de Juice Shop..."
max_attempts=30
attempt=0
while ! curl -s http://localhost:$JUICE_SHOP_PORT > /dev/null 2>&1; do
    attempt=$((attempt+1))
    if [ $attempt -gt $max_attempts ]; then
        echo "ERROR: Juice Shop n'est pas accessible"
        exit 1
    fi
    echo "  Attente de Juice Shop... ($attempt/$max_attempts)"
    sleep 2
done
echo "✓ Juice Shop actif"

# Télécharger ZAP si nécessaire
echo "[2/3] Vérification d'OWASP ZAP..."
if ! command -v zaproxy &> /dev/null; then
    echo "  Installation d'OWASP ZAP..."
    docker pull owasp/zap2docker-stable:latest
fi
echo "✓ OWASP ZAP prêt"

# Exécuter le scan
echo "[3/3] Exécution du scan DAST (peut prendre plusieurs minutes)..."
docker run --rm \
  -v $(pwd)/reports/dast:/zap/wrk:rw \
  owasp/zap2docker-stable:latest \
  zap-baseline.py \
  -t http://host.docker.internal:$JUICE_SHOP_PORT \
  -r zap-report-${TIMESTAMP}.html \
  -J zap-report-${TIMESTAMP}.json \
  -d

echo ""
echo "═════════════════════════════════════════════"
echo "✓ ANALYSE DAST TERMINÉE"
echo "═════════════════════════════════════════════"
echo "Rapports générés:"
echo "  - HTML: $REPORT_FILE"
echo "  - JSON: $JSON_FILE"

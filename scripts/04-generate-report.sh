#!/bin/bash
# Générer rapport complet

set -e

source .env

echo "═════════════════════════════════════════════"
echo "GÉNÉRATION DU RAPPORT FINAL"
echo "═════════════════════════════════════════════"
echo ""

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="reports/RAPPORT_SECURITE_${TIMESTAMP}.md"

echo "[1/3] Collecte des données SAST..."
SAST_STATS=$(curl -s http://localhost:$SONARQUBE_PORT/api/projects/search?projects=juice-shop | head -c 500)

echo "[2/3] Collecte des données DAST..."
if [ -f "reports/dast/zap-report-"*".json" ]; then
    DAST_FILE=$(ls -t reports/dast/zap-report-*.json | head -1)
fi

echo "[3/3] Génération du rapport Markdown..."

cat > "$REPORT_FILE" << 'EOF'
# RAPPORT DE SÉCURITÉ - OWASP JUICE SHOP
## Analyse SAST/DAST et Conformité

**Date de l'analyse:** $(date)
**Application testée:** OWASP Juice Shop
**Objectif:** Vérification des vulnérabilités et conformité RGPD/ISO 27001

---

## 1. INTRODUCTION

Ce rapport synthétise les résultats des tests de sécurité effectués sur OWASP Juice Shop
en utilisant une approche complète SAST (Static Application Security Testing) et DAST 
(Dynamic Application Security Testing).

**Outils utilisés:**
- SonarQube pour l'analyse statique
- OWASP ZAP pour l'analyse dynamique
- Pipeline CI/CD pour l'automatisation

---

## 2. RÉSULTATS SAST (SonarQube)

### 2.1 Synthèse

Accédez au dashboard complet: http://localhost:9000/dashboard?id=juice-shop

**Métriques globales:**
- Issues trouvées: À consulter sur SonarQube
- Vulnérabilités Critiques: À consulter sur SonarQube
- Code Coverage: À consulter sur SonarQube
- Bugs détectés: À consulter sur SonarQube

### 2.2 Vulnérabilités Principales

#### SQL Injection
- **Sévérité:** Critique
- **Type:** Injection de code
- **Description:** Paramètres non validés permettant l'exécution de requêtes SQL arbitraires
- **Fichier:** À consulter dans SonarQube
- **Correctif:** Utiliser des requêtes paramétrées / ORM

#### Cross-Site Scripting (XSS)
- **Sévérité:** Haute
- **Type:** Injection client
- **Description:** Entrées utilisateur non échappées permettant l'injection de code JavaScript
- **Fichier:** À consulter dans SonarQube
- **Correctif:** Valider et échapper toutes les entrées utilisateur

#### Authentification Faible
- **Sévérité:** Haute
- **Type:** Gestion d'accès
- **Description:** Contrôles d'authentification insuffisants
- **Correctif:** Implémenter MFA, améliorer gestion des mots de passe

---

## 3. RÉSULTATS DAST (OWASP ZAP)

### 3.1 Synthèse

Rapports détaillés disponibles dans: reports/dast/

**Résultats du scan dynamique:**
- Voir le fichier HTML généré
- Voir le fichier JSON pour les données brutes

### 3.2 Vulnérabilités Identifiées

Consultez le rapport HTML pour:
- Détails complets de chaque vulnérabilité
- Preuve de concept
- Recommandations de correction

---

## 4. CONFORMITÉ

### 4.1 Évaluation RGPD

**Checklist d'évaluation:**

| Critère | Statut | Commentaire |
|---------|--------|------------|
| Données chiffrées en transit | À vérifier | HTTPS doit être implémenté |
| Données chiffrées au repos | À vérifier | Dépend de la configuration DB |
| Consentement utilisateur | À vérifier | Politique de confidentialité requise |
| Droit à l'oubli | À vérifier | Fonctionnalité de suppression compte |
| Minimisation des données | À vérifier | Audit du code requis |
| Notifications de violation | À vérifier | Logs d'audit nécessaires |

**Score estimé: À compléter après audit**

### 4.2 Évaluation ISO 27001

**Domaines couverts:**

| Domaine | Évaluation | Notes |
|---------|-----------|-------|
| A.9.2 - Authentification | À compléter | MFA à évaluer |
| A.9.4 - Contrôle d'accès | À compléter | RBAC à vérifier |
| A.10.2 - Chiffrement | À compléter | TLS et données au repos |
| A.12.4 - Journalisation | À compléter | Logs d'accès à auditer |
| A.12.6 - Vulnérabilités | À compléter | Scanning à automatiser |
| A.17.1 - Continuité | À compléter | Backups et DR plan |

**Score estimé: À compléter après audit**

---

## 5. RECOMMANDATIONS PRIORITAIRES

### Critique (À corriger immédiatement)

1. **Paramétrer toutes les requêtes SQL**
   - Délai: 1-2 semaines
   - Effort: Moyen
   - Impact: Élimine la plupart des injections SQL

2. **Implémenter validation/échappement XSS**
   - Délai: 1-2 semaines
   - Effort: Moyen
   - Impact: Protège contre les attaques XSS

3. **Renforcer authentification**
   - Délai: 2-3 semaines
   - Effort: Moyen-Élevé
   - Impact: Réduction des accès non autorisés

### Haute (À corriger dans le sprint suivant)

4. **Ajouter headers de sécurité**
   - Content-Security-Policy
   - X-Frame-Options
   - X-Content-Type-Options

5. **Chiffrer données sensibles**
   - Passwords: Utiliser bcrypt/argon2
   - Données personnelles: Chiffrement au repos

6. **Améliorer logging et monitoring**
   - Logs d'accès complètement
   - Alertes sur activités suspectes

---

## 6. PIPELINE CI/CD

**Automatisation implémentée:**
- ✓ Tests SAST à chaque commit
- ✓ Tests DAST avant production
- ✓ Génération automatique de rapports
- ✓ Notifications d'alertes sécurité

**Prochaines étapes:**
- Intégrer contrôles de qualité obligatoires
- Implémenter politique de seuils de sévérité
- Ajouter tests de pénétration automatisés

---

## 7. CONCLUSION

L'analyse complète de Juice Shop révèle plusieurs vulnérabilités critiques 
typiques d'une application web réelle. L'implémentation d'une approche 
SAST/DAST automatisée dans la pipeline CI/CD est essentielle pour détecter 
ces problèmes avant le déploiement en production.

**Conformité:** Des améliorations sont nécessaires pour atteindre la conformité 
RGPD et ISO 27001.

**Score de sécurité estimé:** À calculer après audit complet

---

## 8. ANNEXES

### A. Dates et heures
- Analyse SAST: $(date)
- Analyse DAST: $(date)
- Rapport généré: $(date)

### B. Fichiers de référence
- Rapport SAST brut: SonarQube Dashboard
- Rapport DAST brut: reports/dast/
- Logs: logs/

### C. Ressources
- OWASP Top 10: https://owasp.org/www-project-top-ten/
- RGPD: https://gdpr-info.eu/
- ISO 27001: https://www.iso.org/isoiec-27001-information-security-management.html

---

**Document signé:** [À compléter]
**Auditeur:** [Équipe TP Sécurité]
**Date:** $(date)
EOF

echo "✓ Rapport généré: $REPORT_FILE"
cat "$REPORT_FILE"

#!/usr/bin/env python3
"""
Analyse les résultats SAST/DAST et génère un rapport synthétique
"""

import json
import sys
from pathlib import Path
from datetime import datetime

def analyze_sast_results(sonar_report_path):
    """Analyse les résultats SonarQube"""
    print("\n=== ANALYSE SAST ===\n")
    
    if not Path(sonar_report_path).exists():
        print("❌ Rapport SAST non trouvé")
        return {}
    
    with open(sonar_report_path, 'r') as f:
        data = json.load(f)
    
    print(f"Issues trouvées: {len(data.get('issues', []))}")
    
    issues_by_severity = {}
    for issue in data.get('issues', []):
        severity = issue.get('severity', 'UNKNOWN')
        issues_by_severity[severity] = issues_by_severity.get(severity, 0) + 1
        
        if severity in ['BLOCKER', 'CRITICAL']:
            print(f"  ⚠️  [{severity}] {issue.get('message', 'N/A')}")
    
    print("\nRésumé par sévérité:")
    for severity, count in sorted(issues_by_severity.items()):
        print(f"  - {severity}: {count}")
    
    return issues_by_severity

def analyze_dast_results(zap_report_path):
    """Analyse les résultats OWASP ZAP"""
    print("\n=== ANALYSE DAST ===\n")
    
    if not Path(zap_report_path).exists():
        print("❌ Rapport DAST non trouvé")
        return {}
    
    with open(zap_report_path, 'r') as f:
        data = json.load(f)
    
    alerts = data.get('site', [{}])[0].get('alerts', [])
    print(f"Alertes trouvées: {len(alerts)}")
    
    alerts_by_risk = {}
    for alert in alerts:
        risk = alert.get('riskdesc', 'UNKNOWN')
        alerts_by_risk[risk] = alerts_by_risk.get(risk, 0) + 1
        
        if risk in ['High', 'Critical']:
            print(f"  ⚠️  [{risk}] {alert.get('name', 'N/A')}")
    
    print("\nRésumé par risque:")
    for risk, count in sorted(alerts_by_risk.items()):
        print(f"  - {risk}: {count}")
    
    return alerts_by_risk

def generate_compliance_report():
    """Génère un rapport de conformité"""
    print("\n=== RAPPORT DE CONFORMITÉ ===\n")
    
    compliance_items = {
        "RGPD": [
            ("Données chiffrées en transit", False),
            ("Données chiffrées au repos", False),
            ("Consentement utilisateur", False),
            ("Droit à l'oubli", False),
            ("Logs d'audit complets", False),
        ],
        "ISO 27001": [
            ("Authentification robuste", False),
            ("Contrôle d'accès", False),
            ("Chiffrement des données", False),
            ("Journalisation des accès", False),
            ("Gestion des vulnérabilités", False),
        ]
    }
    
    total_checks = 0
    passed_checks = 0
    
    for framework, items in compliance_items.items():
        print(f"\n{framework}:")
        for item, status in items:
            total_checks += 1
            icon = "✓" if status else "✗"
            print(f"  {icon} {item}")
            if status:
                passed_checks += 1
    
    compliance_score = (passed_checks / total_checks * 100) if total_checks > 0 else 0
    print(f"\nScore de conformité: {compliance_score:.1f}%")
    
    return compliance_score

def main():
    print("=" * 60)
    print("ANALYSE DES RÉSULTATS - TP SÉCURITÉ")
    print(f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 60)
    
    # Analyser SAST
    sast_results = analyze_sast_results("reports/sast/sonar-report.json")
    
    # Analyser DAST
    dast_results = analyze_dast_results("reports/dast/zap-report.json")
    
    # Vérifier conformité
    compliance_score = generate_compliance_report()
    
    # Résumé final
    print("\n" + "=" * 60)
    print("RÉSUMÉ FINAL")
    print("=" * 60)
    print(f"Vulnérabilités SAST trouvées: {sum(sast_results.values())}")
    print(f"Alertes DAST trouvées: {sum(dast_results.values())}")
    print(f"Score de conformité: {compliance_score:.1f}%")
    print("=" * 60)

if __name__ == "__main__":
    main()

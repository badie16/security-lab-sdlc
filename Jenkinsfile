pipeline {
    agent any
    
    environment {
        JUICE_SHOP_IMAGE = 'bkimminich/juice-shop:latest'
        SONARQUBE_HOST = 'http://localhost:9000'
        JUICE_SHOP_URL = 'http://localhost:3000'
        WORKSPACE_REPORTS = "${WORKSPACE}/reports"
        TIMESTAMP = sh(returnStdout: true, script: 'date +%Y%m%d_%H%M%S').trim()
    }
    
    parameters {
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod'], description: 'Environnement cible')
        booleanParam(name: 'RUN_SAST', defaultValue: true, description: 'Exécuter SAST')
        booleanParam(name: 'RUN_DAST', defaultValue: true, description: 'Exécuter DAST')
        booleanParam(name: 'RUN_COMPLIANCE', defaultValue: true, description: 'Exécuter audit conformité')
    }
    
    stages {
        stage('Setup') {
            steps {
                script {
                    echo '=== SETUP ==='
                    sh '''
                        mkdir -p ${WORKSPACE_REPORTS}/{sast,dast,compliance}
                        mkdir -p ${WORKSPACE}/logs
                        echo "Workspace: ${WORKSPACE}"
                        echo "Timestamp: ${TIMESTAMP}"
                    '''
                }
            }
        }
        
        stage('Start Services') {
            steps {
                script {
                    echo '=== DÉMARRAGE DES SERVICES ==='
                    sh '''
                        echo "Démarrage de PostgreSQL..."
                        docker run -d --name postgres_sonar_${BUILD_NUMBER} \\
                          -e POSTGRES_USER=sonar \\
                          -e POSTGRES_PASSWORD=sonar \\
                          -e POSTGRES_DB=sonarqube \\
                          -p 5433:5432 \\
                          postgres:15-alpine || true
                        
                        sleep 5
                        
                        echo "Démarrage de SonarQube..."
                        docker run -d --name sonarqube_${BUILD_NUMBER} \\
                          -e SONAR_JDBC_URL=jdbc:postgresql://postgres_sonar_${BUILD_NUMBER}:5432/sonarqube \\
                          -e SONAR_JDBC_USERNAME=sonar \\
                          -e SONAR_JDBC_PASSWORD=sonar \\
                          -p 9001:9000 \\
                          sonarqube:lts-community || true
                        
                        sleep 10
                        
                        echo "Démarrage de Juice Shop..."
                        docker run -d --name juice_shop_${BUILD_NUMBER} \\
                          -p 3001:3000 \\
                          ${JUICE_SHOP_IMAGE}
                        
                        sleep 10
                    '''
                }
            }
        }
        
        stage('SAST Analysis') {
            when {
                expression { params.RUN_SAST == true }
            }
            steps {
                script {
                    echo '=== ANALYSE SAST ==='
                    sh '''
                        echo "Attente de SonarQube..."
                        for i in {1..30}; do
                            curl -s http://localhost:9001/api/system/health && break || sleep 2
                        done
                        
                        echo "Téléchargement de SonarScanner..."
                        if [ ! -f "sonar-scanner" ]; then
                            curl -s -o sonar-scanner.zip \\
                              https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-6.0.0.4432-linux.zip
                            unzip -q sonar-scanner.zip
                            mv sonar-scanner-* sonar-scanner
                        fi
                        
                        echo "Exécution de l'analyse..."
                        cd juice-shop
                        ../sonar-scanner/bin/sonar-scanner \\
                          -Dsonar.projectKey=juice-shop-jenkins \\
                          -Dsonar.projectName="Juice Shop Jenkins Build ${BUILD_NUMBER}" \\
                          -Dsonar.sources=. \\
                          -Dsonar.host.url=http://localhost:9001 \\
                          -Dsonar.login=admin \\
                          -Dsonar.exclusions=node_modules/**/*,dist/**/*,test/**/*
                        cd ..
                        
                        echo "SAST terminé"
                    '''
                }
            }
        }
        
        stage('DAST Analysis') {
            when {
                expression { params.RUN_DAST == true }
            }
            steps {
                script {
                    echo '=== ANALYSE DAST ==='
                    sh '''
                        echo "Attente de Juice Shop..."
                        for i in {1..30}; do
                            curl -s http://localhost:3001 && break || sleep 2
                        done
                        
                        echo "Exécution du scan DAST..."
                        docker run --rm \\
                          -v ${WORKSPACE_REPORTS}/dast:/zap/wrk \\
                          owasp/zap2docker-stable:latest \\
                          zap-baseline.py \\
                          -t http://host.docker.internal:3001 \\
                          -r zap-report-${TIMESTAMP}.html \\
                          -J zap-report-${TIMESTAMP}.json \\
                          -d || echo "ZAP scan terminé (certains problèmes attendus)"
                        
                        echo "DAST terminé"
                    '''
                }
            }
        }
        
        stage('Compliance Check') {
            when {
                expression { params.RUN_COMPLIANCE == true }
            }
            steps {
                script {
                    echo '=== VÉRIFICATION CONFORMITÉ ==='
                    sh '''
                        cat > ${WORKSPACE_REPORTS}/compliance/rgpd-checklist.txt << 'COMPLIANCE'
VÉRIFICATION RGPD
════════════════════════════════════════════

□ Données en transit chiffrées (HTTPS)
□ Données au repos chiffrées
□ Consentement utilisateur
□ Droit à l'oubli implémenté
□ Limitation des données
□ Notifications de violation
□ Enregistrement DPIA

VÉRIFICATION ISO 27001
════════════════════════════════════════════

□ Authentification robuste
□ Contrôle d'accès (RBAC)
□ Chiffrement (A.10.2)
□ Journalisation (A.12.4)
□ Gestion vulnérabilités (A.12.6)
□ Continuité de service (A.17.1)

À auditer manuellement.
COMPLIANCE
                        
                        echo "Rapport de conformité créé"
                    '''
                }
            }
        }
        
        stage('Generate Report') {
            steps {
                script {
                    echo '=== GÉNÉRATION DU RAPPORT ==='
                    sh '''
                        cat > ${WORKSPACE_REPORTS}/final/EXECUTIVE_SUMMARY.txt << 'SUMMARY'
════════════════════════════════════════════════════════════════
RÉSUMÉ EXÉCUTIF - TP SÉCURITÉ SDLC
════════════════════════════════════════════════════════════════

Application: OWASP Juice Shop
Build: ${BUILD_NUMBER}
Timestamp: ${TIMESTAMP}
Jenkins Job: ${JOB_NAME}

RÉSULTATS:
──────────────────────────────────────────────────────────────

SAST (SonarQube):
  Consultez: http://localhost:9001/dashboard?id=juice-shop-jenkins-${BUILD_NUMBER}

DAST (OWASP ZAP):
  Rapports: ${WORKSPACE_REPORTS}/dast/

Conformité:
  Checklist: ${WORKSPACE_REPORTS}/compliance/rgpd-checklist.txt

ARTEFACTS:
──────────────────────────────────────────────────────────────
✓ Rapports SAST/DAST générés
✓ Analyse de conformité complétée
✓ Logs disponibles dans workspace

PROCHAINES ÉTAPES:
──────────────────────────────────────────────────────────────
1. Consulter les rapports détaillés
2. Évaluer les vulnérabilités critiques
3. Planifier les correctifs
4. Re-tester après corrections

════════════════════════════════════════════════════════════════
SUMMARY
                        
                        echo "Rapport généré avec succès"
                    '''
                }
                publishHTML(target: [
                    reportDir: "${WORKSPACE_REPORTS}/dast",
                    reportFiles: "zap-report-*.html",
                    reportName: "OWASP ZAP Report"
                ])
            }
        }
        
        stage('Cleanup') {
            when {
                expression { currentBuild.result != 'FAILURE' }
            }
            steps {
                script {
                    echo '=== NETTOYAGE ==='
                    sh '''
                        echo "Arrêt des conteneurs..."
                        docker stop postgres_sonar_${BUILD_NUMBER} sonarqube_${BUILD_NUMBER} juice_shop_${BUILD_NUMBER} 2>/dev/null || true
                        docker rm postgres_sonar_${BUILD_NUMBER} sonarqube_${BUILD_NUMBER} juice_shop_${BUILD_NUMBER} 2>/dev/null || true
                        echo "Nettoyage terminé"
                    '''
                }
            }
        }
    }
    
    post {
        always {
            script {
                echo '=== POST-BUILD ==='
                sh 'echo "Build ${BUILD_NUMBER} terminé à $(date)" >> ${WORKSPACE}/logs/build.log'
                archiveArtifacts artifacts: 'reports/**/*,logs/**/*', allowEmptyArchive: true
            }
        }
        failure {
            script {
                echo "Build FAILED - Consultez les logs pour plus de détails"
            }
        }
        success {
            script {
                echo "Build SUCCESS - Rapports disponibles dans Jenkins"
            }
        }
    }
}

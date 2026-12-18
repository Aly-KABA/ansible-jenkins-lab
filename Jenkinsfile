pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {
        stage('Lint') {
            steps {
                dir('ansible') {
                    sh 'ansible-lint site.yml'
                }
            }
        }

        stage('Syntax check') {
            steps {
                dir('ansible') {
                    sh 'ansible-playbook site.yml --syntax-check'
                }
            }
        }

        stage('Dry run (--check)') {
            steps {
                dir('ansible') {
                    sh 'ansible-playbook site.yml --check --diff'
                }
            }
        }

        stage('Deploy') {
            steps {
                dir('ansible') {
                    sh 'ansible-playbook site.yml'
                }
            }
        }

        stage('Idempotence') {
            steps {
                dir('ansible') {
                    // Deuxième exécution : rien ne doit changer sur les serveurs
                    sh '''
                        ansible-playbook site.yml | tee /tmp/second-run.log
                        grep -E "changed=0" /tmp/second-run.log
                    '''
                }
            }
        }

        stage('Verify') {
            steps {
                sh '''
                    curl -fsS http://target1 | grep "target1"
                    curl -fsS http://target2 | grep "target2"
                '''
            }
        }
    }

    post {
        success { echo 'Pipeline terminé : les serveurs sont configurés.' }
        failure { echo 'Pipeline en échec : voir les logs de l\'étape concernée.' }
    }
}

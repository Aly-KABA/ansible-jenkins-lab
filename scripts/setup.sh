#!/bin/bash
# Génère la paire de clés SSH du lab (une seule fois) puis lance les conteneurs.
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p keys
if [ ! -f keys/id_ed25519 ]; then
  ssh-keygen -t ed25519 -N "" -f keys/id_ed25519 -C "ansible-jenkins-lab"
  echo "Clé SSH du lab générée dans keys/ (ignorée par Git)."
fi

docker compose up -d --build
echo
echo "Jenkins : http://localhost:8080"
echo "Mot de passe initial : docker compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword"

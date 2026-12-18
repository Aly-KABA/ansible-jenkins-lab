# ansible-jenkins-lab : pipeline Jenkins qui configure des serveurs avec Ansible

Petit lab local (sans cloud) pour pratiquer deux outils DevOps que je n'avais pas encore utilisés : **Jenkins** pour automatiser, **Ansible** pour configurer des serveurs. Tout tourne dans Docker sur une seule machine Linux.

> **État du projet** : le code est écrit, mais je n'ai pas encore noté ce qui a été testé. Les sections « Fait et testé » et « Captures » ci-dessous se remplissent au fur et à mesure que je lance chaque étape.

## Ce que fait le projet

```
GitHub ──► Jenkins (conteneur) ──► Ansible ──► target1 (conteneur Ubuntu + SSH)
                                          └──► target2 (conteneur Ubuntu + SSH)
```

À chaque lancement, le pipeline Jenkins exécute dans l'ordre :

1. `ansible-lint` sur le playbook ;
2. une vérification de syntaxe ;
3. un essai à blanc (`--check --diff`) ;
4. le déploiement réel ;
5. une seconde exécution, qui doit ne rien changer (idempotence) ;
6. un test HTTP sur les deux serveurs.

Les serveurs sont configurés par trois rôles Ansible :

| Rôle | Ce qu'il fait |
|---|---|
| `common` | paquets de base, utilisateur applicatif |
| `nginx` | installation de nginx, page d'accueil générée par un template |
| `ssh_hardening` | connexion root et mot de passe SSH désactivés, 3 essais maximum |

## Fait et testé

| Élément | Preuve |
|---|---|
| *(à remplir après chaque test)* | |

## Limites connues

- Les « serveurs » sont des conteneurs Docker, pas de vraies machines : pas de systemd, nginx est lancé directement.
- Jenkins tourne en `root` dans le conteneur pour simplifier l'accès à la clé SSH. Acceptable pour un lab, à éviter ailleurs.
- La clé SSH est générée localement et n'est pas versionnée. Pas de gestion de secrets avancée (pas d'Ansible Vault).
- Un seul nœud Jenkins, pas de déploiement vers un cloud.

## Utilisation

Prérequis : Docker avec le plugin Compose, et Git.

```bash
git clone https://github.com/Aly-KABA/ansible-jenkins-lab.git
cd ansible-jenkins-lab
./scripts/setup.sh
```

Le script génère la clé SSH du lab puis lance Jenkins et les deux serveurs de test.

Récupérer le mot de passe initial de Jenkins :

```bash
docker compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

Puis ouvrir http://localhost:8081, installer les plugins suggérés, et créer un job :

1. **Nouvel item** → nom `ansible-lab` → type **Pipeline** ;
2. **Pipeline script from SCM** → Git → URL du dépôt → branche `main` ;
3. Enregistrer, puis **Lancer un build**.

Vérifier le résultat :

```bash
docker compose exec jenkins curl -s http://target1
docker compose exec jenkins curl -s http://target2
```

## Arrêter le lab

```bash
docker compose down        # arrête les conteneurs
docker compose down -v     # supprime aussi les données de Jenkins
```

## Structure

```
├── docker-compose.yml   # Jenkins + 2 serveurs de test
├── Jenkinsfile          # le pipeline
├── jenkins/             # image Jenkins avec Ansible et ansible-lint
├── targets/             # image des serveurs de test (SSH + Python)
├── ansible/             # playbook, inventaire et rôles
└── scripts/setup.sh     # génération de la clé SSH et démarrage
```

## Auteur

Aly Kaba, Ingénieur DevOps / Cloud & Réseaux
[LinkedIn](https://www.linkedin.com/in/aly-kaba-/) · [GitHub](https://github.com/Aly-KABA)

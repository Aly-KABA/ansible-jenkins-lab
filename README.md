# ansible-jenkins-lab : pipeline Jenkins qui configure des serveurs avec Ansible

Petit lab local (sans cloud) pour pratiquer deux outils DevOps que je n'avais pas encore utilisés : **Jenkins** pour automatiser, **Ansible** pour configurer des serveurs. Tout tourne dans Docker sur une seule machine Linux.

> **État du projet** : le pipeline complet est passé au vert (build #2, 18 décembre 2026) sur ma machine : lint, syntax check, dry run, déploiement, idempotence et vérification HTTP. Les preuves sont dans la section « Fait et testé ». Le premier build avait échoué : j'explique pourquoi plus bas.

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
| `ansible-lint` sur le playbook | étape Lint verte (build #2) |
| Vérification de syntaxe | étape Syntax check verte (build #2) |
| Essai à blanc `--check --diff` | étape Dry run verte (build #2) |
| Déploiement des 3 rôles sur target1 et target2 | étape Deploy verte (build #2) |
| Idempotence : second passage avec `changed=0` et `failed=0` sur les deux serveurs | [capture](screenshots/idempotence.png) |
| Pages `target1` et `target2` servies par nginx (`curl` + `grep`) | étape Verify verte (build #2) |
| Les six étapes vertes, avec le build #1 en échec juste avant | [capture](screenshots/pipeline-stages.png) |

## Captures

![Étapes du pipeline](screenshots/pipeline-stages.png)

![Idempotence : changed=0](screenshots/idempotence.png)

## Ce qui a échoué au premier essai

Le build #1 s'est arrêté à l'étape **Dry run**. Deux causes, toutes les deux dans l'image Docker des serveurs cibles :

- le module `apt` d'Ansible exige `python3-apt` pour fonctionner en mode `--check` ;
- j'avais supprimé la liste des paquets apt pour alléger l'image, donc le mode `--check` ne trouvait plus `curl`.

Correction : ajout de `python3-apt` et conservation de la liste des paquets dans `targets/Dockerfile`. Le build #2 est ensuite passé.

## Limites connues

- Le build #2 a duré environ 36 minutes sur ma VM de 4 Go de RAM, qui saturait son swap. Prévoir environ 6 Go pour des builds fluides.
- Jenkins est exposé sur le port 8081, car le 8080 était déjà utilisé sur ma machine.
- Le rechargement de `sshd` est ignoré pendant le dry run, ce qui est normal en mode `--check`.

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

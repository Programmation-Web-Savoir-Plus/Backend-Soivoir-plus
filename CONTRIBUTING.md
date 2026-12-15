# Guide de contribution — Savoir+

## 0. Démarrage en une commande
Une fois Docker Desktop lancé et le dépôt cloné :

```bash
docker compose up --build        # Linux / macOS / Windows (PowerShell)
```

Cela démarre PostgreSQL, compile le backend, applique les migrations Flyway et lance l'application sur http://localhost:8080.
Pour tout arrêter : `docker compose down`. Pour repartir d'une base vide : `docker compose down -v`.

Les scripts `scripts/dev.sh up` et `scripts/dev.ps1 up` font la même chose.

## 1. Mise en place (première fois)
1. Installer Java 17, Docker Desktop et Git.
2. Cloner le dépôt : `git clone https://github.com/<organisation>/savoir-plus.git`
3. Lancer la vérification puis l'installation :
   - Linux / macOS : `./scripts/dev.sh check` puis `./scripts/dev.sh setup`
   - Windows : `.\scripts\dev.ps1 check` puis `.\scripts\dev.ps1 setup`
4. Lancer l'application : `./scripts/dev.sh run` (ou `.\scripts\dev.ps1 run`), puis ouvrir http://localhost:8080.

## 2. Commandes du quotidien

| Action | Linux / macOS | Windows |
|---|---|---|
| Démarrer la base | `./scripts/dev.sh db-up` | `.\scripts\dev.ps1 db-up` |
| Lancer l'application | `./scripts/dev.sh run` | `.\scripts\dev.ps1 run` |
| Tester | `./scripts/dev.sh test` | `.\scripts\dev.ps1 test` |
| Console SQL | `./scripts/dev.sh db-shell` | `.\scripts\dev.ps1 db-shell` |
| Réinitialiser la base | `./scripts/dev.sh db-reset` | `.\scripts\dev.ps1 db-reset` |

## 3. Workflow Git
- `main` reste stable. On ne pousse jamais directement sur `main`.
- Chaque fonctionnalité a sa branche : `feature/<nom-court>` (ex. `feature/recherche-filtres`).
- Chaque travail correspond à une issue GitHub, rattachée au projet.
- Ouvrir une Pull Request vers `main` avec le modèle fourni, puis demander une relecture à un autre membre.
- Le build CI doit passer avant la fusion.

## 4. Messages de commit
Format : `type(portée) : description à l'impératif` (le modèle s'affiche automatiquement dans l'éditeur).
- Types : `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`
- Exemple : `feat(auth) : ajout de la page de connexion`

Commits réguliers, sous votre propre compte GitHub, avec l'adresse e-mail de votre compte.

## 5. Règles de sécurité
- Ne jamais committer `.env`, de mots de passe ou de clés.
- Les données de démonstration ne contiennent que des comptes de test.
- Chaque route protégée vérifie le rôle côté serveur, pas seulement dans l'interface.

## 6. En cas de problème
- Docker ne répond pas : lancer Docker Desktop, puis `db-up`.
- Port 5432 ou 8080 occupé : modifier `DB_URL` ou `SERVER_PORT` dans `.env`.
- Base corrompue ou migration en échec : `db-reset` efface les données locales et rejoue les migrations.
- Le wrapper `mvnw` manque : depuis un terminal à la racine, `mvn wrapper:wrapper`, puis commit du dossier `.mvn` et des fichiers `mvnw`.

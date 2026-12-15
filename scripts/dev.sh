#!/usr/bin/env bash
# Outils de développement Savoir+ (Linux et macOS)
# Usage : ./scripts/dev.sh <commande>
set -euo pipefail

cd "$(dirname "$0")/.."

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()  { echo -e "${GREEN}==>${NC} $*"; }
warn()  { echo -e "${YELLOW}!!${NC} $*"; }
error() { echo -e "${RED}ERREUR${NC} $*" >&2; exit 1; }

load_env() {
  if [[ ! -f .env ]]; then
    warn ".env absent : copie de .env.example"
    cp .env.example .env
  fi
  set -a; source .env; set +a
}

check_tool() {
  command -v "$1" >/dev/null 2>&1 || error "$2 est introuvable. Voir la section Prérequis du README."
}

cmd_check() {
  info "Vérification des outils"
  check_tool java "Java 17"
  java -version 2>&1 | head -1
  check_tool docker "Docker Desktop"
  docker info >/dev/null 2>&1 || error "Docker ne tourne pas. Lancer Docker Desktop."
  echo "Docker : OK"
  check_tool git "Git"
  echo "Git : $(git --version)"
  [[ -x ./mvnw ]] || error "./mvnw absent ou non exécutable (voir le README)."
  info "Tout est prêt."
}

cmd_setup() {
  cmd_check
  load_env
  info "Démarrage de PostgreSQL"
  docker compose up -d
  info "Attente de la base"
  until docker compose exec -T postgres pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; do sleep 1; done
  info "Configuration Git du dépôt (convention des commits)"
  git config commit.template .gitmessage.txt
  info "Installation terminée. Lancer l'application avec : ./scripts/dev.sh run"
}

cmd_up()       { load_env; docker compose up -d --build; info "Application : http://localhost:8080"; }
cmd_db_up()    { load_env; docker compose up -d postgres; }
cmd_db_down()  { docker compose down; }
cmd_db_logs()  { docker compose logs -f postgres; }
cmd_db_shell() { load_env; docker compose exec postgres psql -U "$DB_USER" -d "$DB_NAME"; }
cmd_db_reset() {
  warn "Toutes les données locales seront effacées."
  read -r -p "Confirmer (oui/non) : " ok
  [[ "$ok" == "oui" ]] || { echo "Annulé."; exit 0; }
  docker compose down -v
  docker compose up -d
  info "Base réinitialisée. Les migrations Flyway seront rejouées au prochain démarrage."
}
cmd_run()      { load_env; ./mvnw spring-boot:run; }
cmd_test()     { load_env; ./mvnw -B verify; }
cmd_clean()    { ./mvnw -B clean; }

usage() {
  cat << 'USAGE'
Commandes disponibles :
  up          Démarre tout (base + backend) en une commande, avec reconstruction
  check       Vérifie Java, Docker, Git et le wrapper Maven
  setup       Première installation : base, configuration Git
  db-up       Démarre PostgreSQL
  db-down     Arrête PostgreSQL (données conservées)
  db-logs     Affiche les journaux de la base
  db-shell    Ouvre une console psql
  db-reset    Efface et recrée la base locale (demande confirmation)
  run         Lance l'application sur http://localhost:8080
  test        Compile et exécute les tests
  clean       Supprime les fichiers générés
USAGE
}

case "${1:-}" in
  up)       cmd_up ;;
  check)    cmd_check ;;
  setup)    cmd_setup ;;
  db-up)    cmd_db_up ;;
  db-down)  cmd_db_down ;;
  db-logs)  cmd_db_logs ;;
  db-shell) cmd_db_shell ;;
  db-reset) cmd_db_reset ;;
  run)      cmd_run ;;
  test)     cmd_test ;;
  clean)    cmd_clean ;;
  *)        usage ;;
esac

# Outils de développement Savoir+ (Windows, PowerShell)
# Usage : .\scripts\dev.ps1 <commande>
# Si le script est bloqué : Set-ExecutionPolicy -Scope CurrentUser RemoteSigned

param(
  [Parameter(Position = 0)]
  [ValidateSet('up', 'check', 'setup', 'db-up', 'db-down', 'db-logs', 'db-shell', 'db-reset', 'run', 'test', 'clean', 'help')]
  [string]$Command = 'help'
)

$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

function Info($msg)  { Write-Host "==> $msg" -ForegroundColor Green }
function Warn($msg)  { Write-Host "!! $msg" -ForegroundColor Yellow }
function Fail($msg)  { Write-Host "ERREUR $msg" -ForegroundColor Red; exit 1 }

function Load-Env {
  if (-not (Test-Path '.env')) {
    Warn '.env absent : copie de .env.example'
    Copy-Item '.env.example' '.env'
  }
  Get-Content '.env' | Where-Object { $_ -match '^\s*[A-Za-z_]+=' } | ForEach-Object {
    $name, $value = $_ -split '=', 2
    [Environment]::SetEnvironmentVariable($name.Trim(), $value.Trim(), 'Process')
  }
}

function Check-Tool($name, $label) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) { Fail "$label est introuvable. Voir la section Prérequis du README." }
}

function Cmd-Check {
  Info 'Vérification des outils'
  Check-Tool 'java' 'Java 17'
  (java -version 2>&1 | Select-Object -First 1) | Write-Host
  Check-Tool 'docker' 'Docker Desktop'
  docker info *> $null
  if ($LASTEXITCODE -ne 0) { Fail 'Docker ne tourne pas. Lancer Docker Desktop.' }
  Write-Host 'Docker : OK'
  Check-Tool 'git' 'Git'
  Write-Host (git --version)
  if (-not (Test-Path '.\mvnw.cmd')) { Fail 'mvnw.cmd absent (voir le README).' }
  Info 'Tout est prêt.'
}

function Cmd-Setup {
  Cmd-Check
  Load-Env
  Info 'Démarrage de PostgreSQL'
  docker compose up -d
  Info 'Attente de la base'
  do {
    Start-Sleep -Seconds 1
    docker compose exec -T postgres pg_isready -U $env:DB_USER -d $env:DB_NAME *> $null
  } until ($LASTEXITCODE -eq 0)
  Info 'Configuration Git du dépôt (convention des commits)'
  git config commit.template .gitmessage.txt
  Info 'Installation terminée. Lancer avec : .\scripts\dev.ps1 run'
}

switch ($Command) {
  'up'       { Load-Env; docker compose up -d --build; Info 'Application : http://localhost:8080' }
  'check'    { Cmd-Check }
  'setup'    { Cmd-Setup }
  'db-up'    { Load-Env; docker compose up -d postgres }
  'db-down'  { docker compose down }
  'db-logs'  { docker compose logs -f postgres }
  'db-shell' { Load-Env; docker compose exec postgres psql -U $env:DB_USER -d $env:DB_NAME }
  'db-reset' {
    Warn 'Toutes les données locales seront effacées.'
    $ok = Read-Host 'Confirmer (oui/non)'
    if ($ok -ne 'oui') { Write-Host 'Annulé.'; exit 0 }
    docker compose down -v
    docker compose up -d
    Info 'Base réinitialisée. Les migrations Flyway seront rejouées au prochain démarrage.'
  }
  'run'      { Load-Env; .\mvnw.cmd spring-boot:run }
  'test'     { Load-Env; .\mvnw.cmd -B verify }
  'clean'    { .\mvnw.cmd -B clean }
  default {
    @'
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
'@ | Write-Host
  }
}

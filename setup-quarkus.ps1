# ------------------------------------------------------------
# Setup Quarkus su Windows: Chocolatey + JBang + Quarkus CLI
# Esegui questo script in PowerShell come Amministratore
# dopo aver eseguito Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

# Dopo che lo script termina, apri una nuova PowerShell (per sicurezza) e verifica:

# quarkus --version
# jbang --version
# java -version
# mvn -v
# Se vedi le versioni, il PATH è ok e sei pronto.
# Se mvn segnala un PATH errato, where.exe java ci indica come impostare la variabile JAVA_HOME (lasciamo escluso /bin, che va messo in PATH ma non in JAVA_HOME)
# Tutti i pacchetti installati con chocolatey sono di default in C:\ProgramData\chocolatey
# ------------------------------------------------------------

# Ferma lo script su qualsiasi errore per evitare stati inconsistenti
$ErrorActionPreference = 'Stop'

# ------------------------------------------------------------
# 1) Prerequisiti minimi PowerShell
# ------------------------------------------------------------

# Garantisce TLS 1.2 per i download HTTPS (alcuni endpoint rifiutano TLS vecchi)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ------------------------------------------------------------
# 2) Installa Chocolatey (se assente)
# ------------------------------------------------------------

# Verifica se 'choco' è già presente
$choco = Get-Command choco -ErrorAction SilentlyContinue

if (-not $choco) {
  Write-Host "Chocolatey non trovato. Installazione in corso..." -ForegroundColor Yellow

  # Comando ufficiale di installazione Chocolatey (silent)
  iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

  Write-Host "Chocolatey installato." -ForegroundColor Green

  # Prova a ricaricare le variabili d'ambiente senza riavviare la shell
  $refreshEnv = "$env:ChocolateyInstall\helpers\refreshenv.ps1"
  if (Test-Path $refreshEnv) {
    & $refreshEnv
  } else {
    Write-Host "Nota: potrebbe essere necessario riaprire PowerShell per aggiornare il PATH." -ForegroundColor DarkYellow
  }
} else {
  Write-Host "Chocolatey è già installato. Procedo..." -ForegroundColor Green
}

# ------------------------------------------------------------
# 3) Installa JDK e Maven
# ------------------------------------------------------------

Write-Host "Installazione Temurin 21 (JDK) e Maven..." -ForegroundColor Yellow

# Installa JDK Temurin 21 (LTS). Usa -y per accettare i prompt.
choco install -y temurin21

# Installa Maven 3.x
choco install -y maven

# Ricarica variabili d'ambiente per rendere java/mvn disponibili subito
$refreshEnv = "$env:ChocolateyInstall\helpers\refreshenv.ps1"
if (Test-Path $refreshEnv) { & $refreshEnv }

# Verifiche rapide
Write-Host "Versione Java:" -ForegroundColor Cyan
java -version
Write-Host "Versione Maven:" -ForegroundColor Cyan
mvn -v

# ------------------------------------------------------------
# 4) Installa JBang con Chocolatey
# ------------------------------------------------------------

# Se JBang non è presente, installalo con choco (semplifica gli update futuri)
$jbangCmd = Get-Command jbang -ErrorAction SilentlyContinue

if (-not $jbangCmd) {
  Write-Host "Installazione JBang..." -ForegroundColor Yellow
  choco install -y jbang

  # Ricarica variabili d'ambiente per rendere jbang disponibile subito
  $refreshEnv = "$env:ChocolateyInstall\helpers\refreshenv.ps1"
  if (Test-Path $refreshEnv) { & $refreshEnv }
} else {
  Write-Host "JBang è già installato. Procedo..." -ForegroundColor Green
}

# Verifica JBang
Write-Host "Versione JBang:" -ForegroundColor Cyan
jbang --version

# ------------------------------------------------------------
# 5) Installa/aggiorna Quarkus CLI tramite JBang
# ------------------------------------------------------------

# 'app install --fresh --force' assicura l'ultimo binario e sovrascrive eventuali alias precedenti
Write-Host "Installazione/aggiornamento Quarkus CLI via JBang..." -ForegroundColor Yellow
jbang app install --fresh --force quarkus@quarkusio

# Verifica Quarkus CLI
Write-Host "Versione Quarkus CLI:" -ForegroundColor Cyan
quarkus --version
# ------------------------------------------------------------
# Fine
# ------------------------------------------------------------
Write-Host "Tutto fatto. Chocolatey + JBang + Quarkus CLI pronti." -ForegroundColor Green

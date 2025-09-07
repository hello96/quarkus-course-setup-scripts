
# Setup Quarkus su macOS per ZSH

# 1) Homebrew
if ! command -v brew >/dev/null 2>&1; then
  echo "[INFO] Homebrew non trovato. Installazione..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Carica shellenv (Apple Silicon: /opt/homebrew, Intel: /usr/local)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
else
  echo "[ERR] Impossibile trovare 'brew' dopo l'installazione."; exit 1
fi

# Assicura che lo shellenv di brew sia persistente in ~/.zprofile
ZPROFILE="${ZDOTDIR:-$HOME}/.zprofile"
mkdir -p "$(dirname "$ZPROFILE")"
touch "$ZPROFILE"
if ! grep -q "quarkus-setup brew" "$ZPROFILE" 2>/dev/null; then
  {
    echo ""
    echo "### quarkus-setup brew ###"
    echo "eval \"\$($(command -v brew) shellenv)\""
    echo "### /quarkus-setup brew ###"
  } >> "$ZPROFILE"
fi

brew update

# 2) Temurin JDK 21 + Maven
echo "[INFO] Installazione Temurin 21 (JDK) e Maven..."
brew install --cask temurin21
brew install maven

# Imposta JAVA_HOME (run-time) e persistilo in ~/.zprofile
if /usr/libexec/java_home -v 21 >/dev/null 2>&1; then
  export JAVA_HOME="$((/usr/libexec/java_home) -v 21 2>/dev/null || /usr/libexec/java_home -v 21)"
  # In alcuni zsh è più robusto così:
  export JAVA_HOME="$("/usr/libexec/java_home" -v 21)"
  if ! grep -q "quarkus-setup java" "$ZPROFILE" 2>/dev/null; then
    {
      echo ""
      echo "### quarkus-setup java ###"
      echo 'export JAVA_HOME=$(/usr/libexec/java_home -v 21)'
      echo "### /quarkus-setup java ###"
    } >> "$ZPROFILE"
  fi
else
  echo "[ERR] Non riesco a risolvere JAVA_HOME per JDK 21."; exit 1
fi

echo "[CHK] java -version"
java -version || true
echo "[CHK] mvn -v"
mvn -v || true

# 3) JBang
echo "[INFO] Installazione JBang..."
brew install jbang || true

# Aggiungi ~/.jbang/bin al PATH sia in ~/.zprofile (login) che in ~/.zshrc (interactive)
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
touch "$ZSHRC"
if ! grep -q "quarkus-setup jbang" "$ZPROFILE" 2>/dev/null; then
  {
    echo ""
    echo "### quarkus-setup jbang ###"
    echo 'export PATH="$HOME/.jbang/bin:$PATH"'
    echo "### /quarkus-setup jbang ###"
  } >> "$ZPROFILE"
fi
if ! grep -q "quarkus-setup jbang" "$ZSHRC" 2>/dev/null; then
  {
    echo ""
    echo "### quarkus-setup jbang ###"
    echo 'export PATH="$HOME/.jbang/bin:$PATH"'
    echo "### /quarkus-setup jbang ###"
  } >> "$ZSHRC"
fi

echo "[CHK] jbang --version"
jbang --version || true

# 4) Quarkus CLI via JBang
echo "[INFO] Installazione/aggiornamento Quarkus CLI (via JBang)..."
jbang app install --fresh --force quarkus@quarkusio
if command -v quarkus >/dev/null 2>&1; then
  echo "[CHK] quarkus --version"
  quarkus --version || true
else
  echo "[WARN] 'quarkus' sarà nel PATH dopo aver riaperto il Terminale."
fi

# 5) Docker Desktop
echo "[INFO] Installazione Docker Desktop (se assente)..."
if ! command -v docker >/dev/null 2>&1; then
  brew install --cask docker
  echo "[NOTE] Apri manualmente Docker.app la prima volta (Applications) per concedere i permessi."
fi
echo "[CHK] docker --version"
docker --version || true

echo ""
echo "[DONE] Setup completato (ZSH)."
echo "Chiudi e riapri il Terminale, poi verifica:"
echo "  quarkus --version"
echo "  jbang --version"
echo "  java -version"
echo "  mvn -v"
echo "  docker --version"

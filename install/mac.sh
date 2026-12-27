#!/usr/bin/env bash
# knowLinked: Einrichtung auf dem Mac.
#
# Start mit einer Zeile im Terminal:
#   curl -fsSL https://raw.githubusercontent.com/paulybtnr/knowlinked/main/install/mac.sh | bash
# oder aus einer Kopie des Projekts:
#   bash install/mac.sh
#
# Was das Skript tut, steht in install/README.md. Es überschreibt nichts,
# fragt kein Passwort ab und installiert kein Homebrew.

# Deutsche Anführungszeichen in den Meldungen sind Absicht.
# shellcheck disable=SC1111

set -euo pipefail

REPO="paulybtnr/knowlinked"
# KNOWLINKED_ARCHIV_URL ist für Tests und für Kopien des Projekts (Forks) da:
# ein tar.gz, das einen Ordner „vault-vorlage“ enthält.
ARCHIV_URL="${KNOWLINKED_ARCHIV_URL:-https://github.com/${REPO}/archive/refs/heads/main.tar.gz}"
# Die Adresse aus der Zeile fürs Terminal, für Hinweise auf einen neuen Start.
SKRIPT_URL="https://raw.githubusercontent.com/${REPO}/main/install/mac.sh"
PLUGIN="uni@knowlinked"
SEITE_OBSIDIAN="https://obsidian.md/download"
SEITE_CLAUDE="https://claude.com/download"

ZIEL="${KNOWLINKED_ZIEL:-}"
QUELLE="${KNOWLINKED_QUELLE:-}"
OHNE_APPS=""
OHNE_PLUGIN=""
JA=""
if [ "${KNOWLINKED_OHNE_APPS:-}" = "1" ]; then OHNE_APPS=1; fi
if [ "${KNOWLINKED_OHNE_PLUGIN:-}" = "1" ]; then OHNE_PLUGIN=1; fi
if [ "${KNOWLINKED_JA:-}" = "1" ]; then JA=1; fi

TMP=""
OFFEN=""

sag() { printf '%s\n' "$*"; }
schritt() { printf '\n== %s ==\n' "$*"; }
ok() { printf '  ✓ %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }
merke() { OFFEN="${OFFEN}  - $*"$'\n'; }

hilfe() {
  cat <<'EOF'
knowLinked einrichten (Mac)

  bash install/mac.sh [Optionen]

  --ziel <Ordner>   Wohin der Studien-Vault kommt (Vorgabe: ~/Studium)
  --quelle <Ordner> Kopie des Projekts statt Download von GitHub
  --ohne-apps       Obsidian und Claude nicht installieren und nicht öffnen
  --ohne-plugin     Das Plugin uni@knowlinked nicht installieren
  --ja              Keine Rückfragen, Vorgaben übernehmen
  --hilfe           Diese Hilfe

Dieselben Schalter gibt es als Umgebungsvariablen: KNOWLINKED_ZIEL,
KNOWLINKED_QUELLE, KNOWLINKED_OHNE_APPS=1, KNOWLINKED_OHNE_PLUGIN=1,
KNOWLINKED_JA=1.
EOF
}

aufraeumen() {
  if [ -n "$TMP" ] && [ -d "$TMP" ]; then rm -rf "$TMP"; fi
}

# Bei "curl ... | bash" ist die Eingabe das Skript selbst. Antworten kommen
# deshalb vom Terminal (/dev/tty). Gibt es keins, gelten die Vorgaben.
kann_fragen() {
  [ -z "$JA" ] && { : </dev/tty; } 2>/dev/null
}

frage() { # $1 = Text, $2 = Vorgabe; Antwort auf stdout
  local antwort=""
  if kann_fragen; then
    printf '%s ' "$1" >/dev/tty
    IFS= read -r antwort </dev/tty || antwort=""
  fi
  printf '%s' "${antwort:-${2:-}}"
}

# Bei "curl ... | bash" liegt das Skript nicht als Datei auf dem Mac,
# BASH_SOURCE ist dann leer oder keine Datei. Ein Hinweis auf
# "bash install/mac.sh" führt dort ins Leere, darum nennt er die Zeile fürs
# Terminal. Ein Pfad mit Leerzeichen oder Sonderzeichen steht in
# Anführungszeichen, damit die genannte Zeile so ausführbar ist.
neustart_hinweis() { # $1 = Ordner für den neuen Versuch
  local skript="${BASH_SOURCE[0]:-}"
  if [ -n "$skript" ] && [ -f "$skript" ]; then
    case "$skript" in
      *[!A-Za-z0-9_./-]*) skript="\"${skript}\"" ;;
    esac
    warn "  bash ${skript} --ziel \"$1\""
  else
    warn "  curl -fsSL ${SKRIPT_URL} | KNOWLINKED_ZIEL=\"$1\" bash"
  fi
}

app_da() { # $1 = Name der App
  # KNOWLINKED_APP_ORDNER ist nur für Tests da.
  if [ -n "${KNOWLINKED_APP_ORDNER:-}" ]; then
    [ -d "${KNOWLINKED_APP_ORDNER}/$1.app" ]
    return
  fi
  [ -d "/Applications/$1.app" ] || [ -d "${HOME}/Applications/$1.app" ]
}

app_einrichten() { # $1 = Name, $2 = Homebrew-Cask, $3 = Download-Seite
  local antwort=""
  if app_da "$1"; then
    ok "$1 ist schon installiert."
    return 0
  fi
  if command -v brew >/dev/null 2>&1; then
    sag "  $1 wird mit Homebrew installiert (brew install --cask $2) ..."
    if brew install --cask "$2"; then
      ok "$1 ist installiert."
      return 0
    fi
    warn "Homebrew konnte $1 nicht installieren. Weiter über die Download-Seite."
  fi
  sag "  $1 fehlt noch. Ich öffne die Download-Seite: $3"
  open "$3" 2>/dev/null || true
  if kann_fragen; then
    while ! app_da "$1"; do
      antwort="$(frage "  Lade $1, öffne die Datei und zieh die App in „Programme“. Dann Enter drücken (oder „weiter“ tippen, um das später zu tun):" "")"
      if [ "$antwort" = "weiter" ]; then break; fi
    done
  fi
  if app_da "$1"; then
    ok "$1 ist installiert."
  else
    warn "$1 ist noch nicht installiert."
    merke "$1 installieren: $3"
  fi
}

plugin_hinweis() {
  merke "Plugin in Claude installieren. Im Code-Tab der Claude-App oder in Claude Code, gestartet im Vault-Ordner, nacheinander eingeben:
      /plugin marketplace add ${REPO}
      /plugin install ${PLUGIN}
    Ohne Plugin geht alles genauso, mit ganzen Sätzen statt Befehlen."
}

plugin_einrichten() {
  local liste=""
  if ! command -v claude >/dev/null 2>&1; then
    sag "  Der Befehl „claude“ (Claude Code) ist auf diesem Mac nicht vorhanden."
    sag "  Das Plugin installierst du mit zwei Zeilen in Claude, sie stehen unten."
    plugin_hinweis
    return 0
  fi
  liste="$(claude plugin marketplace list 2>/dev/null || true)"
  if ! printf '%s\n' "$liste" | grep -Eq '(^|[^[:alnum:]_/.-])knowlinked($|[^[:alnum:]_/.-])'; then
    sag "  claude plugin marketplace add ${REPO}"
    if ! claude plugin marketplace add "$REPO"; then
      warn "Der Marketplace „knowlinked“ ließ sich nicht hinzufügen."
      plugin_hinweis
      return 0
    fi
  fi
  sag "  claude plugin install ${PLUGIN}"
  if claude plugin install "$PLUGIN"; then
    ok "Plugin ${PLUGIN} ist installiert. Die Befehle heißen /uni:start, /uni:einlesen, /uni:frage, /uni:lernen, /uni:klausur, /uni:paket, /uni:chats und /uni:stundenplan."
  else
    warn "Das Plugin ${PLUGIN} ließ sich nicht installieren."
    plugin_hinweis
  fi
}

vorlage_finden() { # setzt VORLAGE
  local skript="" skript_ordner=""
  if [ -n "$QUELLE" ]; then
    VORLAGE="${QUELLE%/}/vault-vorlage"
    if [ ! -f "${VORLAGE}/CLAUDE.md" ]; then
      warn "In „${QUELLE}“ liegt keine Vorlage (vault-vorlage/CLAUDE.md fehlt)."
      return 1
    fi
    ok "Vorlage aus der Kopie: ${QUELLE}"
    return 0
  fi
  skript="${BASH_SOURCE[0]:-}"
  if [ -n "$skript" ] && [ -f "$skript" ]; then
    skript_ordner="$(cd "$(dirname "$skript")" && pwd)"
    if [ -f "${skript_ordner}/../vault-vorlage/CLAUDE.md" ]; then
      VORLAGE="$(cd "${skript_ordner}/../vault-vorlage" && pwd)"
      ok "Vorlage aus der Kopie neben dem Skript."
      return 0
    fi
  fi
  TMP="$(mktemp -d "${TMPDIR:-/tmp}/knowlinked.XXXXXX")"
  sag "  Vorlage wird von GitHub geladen ..."
  if ! curl -fsSL "$ARCHIV_URL" -o "${TMP}/knowlinked.tar.gz"; then
    warn "Der Download von ${ARCHIV_URL} hat nicht geklappt."
    warn "Prüfe die Internetverbindung. Solange das Projekt noch nicht öffentlich ist,"
    warn "geht nur der Start aus einer Kopie: bash install/mac.sh"
    return 1
  fi
  tar -xzf "${TMP}/knowlinked.tar.gz" -C "$TMP"
  # Der oberste Ordner im Archiv heißt nach Projekt und Zweig, darum suchen.
  VORLAGE="$(find "$TMP" -maxdepth 2 -type d -name "vault-vorlage" | head -n 1)"
  if [ -z "$VORLAGE" ] || [ ! -f "${VORLAGE}/CLAUDE.md" ]; then
    warn "Im geladenen Archiv fehlt die Vorlage."
    return 1
  fi
  ok "Vorlage geladen."
}

main() {
  local VORLAGE="" eingabe=""

  while [ $# -gt 0 ]; do
    case "$1" in
      --ziel) ZIEL="${2:?--ziel braucht einen Ordner}"; shift 2 ;;
      --quelle) QUELLE="${2:?--quelle braucht einen Ordner}"; shift 2 ;;
      --ohne-apps) OHNE_APPS=1; shift ;;
      --ohne-plugin) OHNE_PLUGIN=1; shift ;;
      --ja) JA=1; shift ;;
      --hilfe|-h|--help) hilfe; return 0 ;;
      *) warn "Unbekannte Option: $1"; hilfe; return 2 ;;
    esac
  done

  if [ "$(uname -s)" != "Darwin" ]; then
    warn "Dieses Skript ist für den Mac. Für Windows gibt es install/windows.ps1."
    return 1
  fi

  trap aufraeumen EXIT

  sag "knowLinked einrichten"
  sag "Obsidian, Claude und dein Studien-Vault. Es wird nichts überschrieben."

  schritt "1. Wohin soll dein Studien-Vault?"
  if [ -z "$ZIEL" ]; then
    eingabe="$(frage "  Ordner (Enter für ${HOME}/Studium):" "")"
    # Aus dem Finder ins Terminal gezogene Ordner kommen mit "\ " und einem
    # Leerzeichen am Ende an, kopierte Pfade manchmal in Anführungszeichen.
    eingabe="${eingabe%"${eingabe##*[![:space:]]}"}"
    eingabe="${eingabe//\\ / }"
    eingabe="${eingabe#[\"\']}"
    eingabe="${eingabe%[\"\']}"
    ZIEL="${eingabe:-${HOME}/Studium}"
  fi
  case "$ZIEL" in
    \~) ZIEL="$HOME" ;;
    \~/*) ZIEL="${HOME}/${ZIEL#\~/}" ;;
    /*) ;;
    *) ZIEL="${PWD}/${ZIEL}" ;;
  esac
  if [ -e "$ZIEL" ] && { [ ! -d "$ZIEL" ] || [ -n "$(ls -A "$ZIEL" 2>/dev/null)" ]; }; then
    warn "„${ZIEL}“ gibt es schon und ist nicht leer. Ich überschreibe nichts."
    warn "Starte noch einmal und nenne einen anderen Ordner, zum Beispiel:"
    neustart_hinweis "${ZIEL} 2"
    return 1
  fi
  ok "Ziel: ${ZIEL}"

  schritt "2. Vorlage holen und kopieren"
  vorlage_finden || return 1
  mkdir -p "$ZIEL"
  cp -R "${VORLAGE}/." "${ZIEL}/"
  ok "Studien-Vault angelegt: ${ZIEL}"

  schritt "3. Obsidian und Claude"
  if [ -n "$OHNE_APPS" ]; then
    sag "  Übersprungen (--ohne-apps)."
  else
    app_einrichten "Obsidian" "obsidian" "$SEITE_OBSIDIAN"
    app_einrichten "Claude" "claude" "$SEITE_CLAUDE"
  fi

  schritt "4. Plugin ${PLUGIN}"
  if [ -n "$OHNE_PLUGIN" ]; then
    sag "  Übersprungen (--ohne-plugin)."
  else
    plugin_einrichten
  fi

  schritt "5. Vault in Obsidian öffnen"
  if [ -z "$OHNE_APPS" ] && app_da "Obsidian"; then
    open "obsidian://choose-vault" 2>/dev/null || open -a "Obsidian" 2>/dev/null || true
    sag "  Obsidian zeigt die Vault-Verwaltung."
  fi
  sag "  Wähle dort „Ordner als Vault öffnen“ und dann diesen Ordner:"
  sag "    ${ZIEL}"
  sag "  Diesen einen Klick kann das Skript dir nicht abnehmen."

  schritt "Fertig. So geht es weiter"
  sag "  1. In Obsidian die Notiz „Start hier“ lesen."
  sag "  2. Claude öffnen, anmelden, im Code-Tab den Ordner ${ZIEL} wählen."
  sag "  3. Dort /uni:start eingeben oder schreiben: „richte meinen Vault ein“."
  sag "     Mit ChatGPT/Codex heißt der Befehl \$start, dafür ist nichts zu installieren."
  sag "  4. Ob Claude deine Gespräche zum Training nutzen darf, stellst du in Claude"
  sag "     unter Einstellungen, Datenschutz ein („Hilf mit, Claude zu verbessern“)."
  if [ -n "$OFFEN" ]; then
    printf '\nNoch offen:\n%s' "$OFFEN"
  fi
}

main "$@"

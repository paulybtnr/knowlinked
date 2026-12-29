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
SEITE_OBSIDIAN="https://obsidian.md/download"
SEITE_CLAUDE="https://claude.com/download"
# Der Satz, mit dem die Einrichtung in Claude beginnt. Er steht auch in
# windows.ps1 und in windows-fenster.ps1.
SATZ="richte meinen Studien-Ordner ein"

ZIEL="${KNOWLINKED_ZIEL:-}"
QUELLE="${KNOWLINKED_QUELLE:-}"
OHNE_APPS=""
JA=""
if [ "${KNOWLINKED_OHNE_APPS:-}" = "1" ]; then OHNE_APPS=1; fi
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

  --ziel <Ordner>   Wohin der Studien-Ordner kommt (Vorgabe: ~/Studium)
  --quelle <Ordner> Kopie des Projekts statt Download von GitHub
  --ohne-apps       Obsidian und Claude nicht installieren und nicht öffnen
  --ja              Keine Rückfragen, Vorgaben übernehmen
  --hilfe           Diese Hilfe

Dieselben Schalter gibt es als Umgebungsvariablen: KNOWLINKED_ZIEL,
KNOWLINKED_QUELLE, KNOWLINKED_OHNE_APPS=1, KNOWLINKED_JA=1.

Die Befehle (/start, /einlesen ...) liegen im Studien-Ordner, es ist kein Plugin nötig.
Der alte Schalter --ohne-plugin wird noch angenommen und tut nichts.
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

# Text für eine Adresse: Byte für Byte, alles außer Buchstaben, Ziffern und
# . _ ~ - wird zu %XX. So bleiben Leerzeichen, Umlaute und Klammern im Pfad heil.
url_kodieren() { # $1 = Text; Ergebnis auf stdout
  local LC_ALL=C text="$1" i zeichen wert aus=""
  for ((i = 0; i < ${#text}; i++)); do
    zeichen="${text:i:1}"
    case "$zeichen" in
      [A-Za-z0-9._~-]) aus="${aus}${zeichen}" ;;
      *)
        # Die bash 3.2 von macOS liefert für Bytes über 127 eine negative
        # Zahl, darum "& 255".
        wert="$(printf '%d' "'${zeichen}")"
        aus="${aus}$(printf '%%%02X' "$((wert & 255))")"
        ;;
    esac
  done
  printf '%s' "$aus"
}

# Der Link, der Claude im Code-Tab mit diesem Ordner öffnet und den Satz ins
# Eingabefeld legt. Claude fragt vorher, ob es dem Ordner vertrauen darf, und
# sendet nichts von selbst.
claude_link() { # $1 = Studien-Ordner; Ergebnis auf stdout
  printf 'claude://code/new?folder=%s&q=%s' "$(url_kodieren "$1")" "$(url_kodieren "$SATZ")"
}

# Macht in „Start hier.md“ des frisch angelegten Ordners aus den zwei fett
# gedruckten Aktionen Links: „Claude öffnen“ startet nur die App (Schritt 1),
# „Einrichten starten“ öffnet diesen Ordner mit dem Satz (Schritt 2). Die
# Vorlage im Projekt bleibt ohne Link und ohne Pfad. Die Prüfung im Repo
# (startlink-pruefen.py) kennt die zwei Aktionen; windows.ps1 macht dasselbe.
start_link_eintragen() { # $1 = Studien-Ordner
  local datei="$1/Start hier.md" text="" paar="" aktion="" link=""
  [ -f "$datei" ] || return 0
  # Das x hält die Zeilenenden am Schluss fest, $(...) schneidet sie sonst ab.
  text="$(cat "$datei" && printf x)" || return 0
  text="${text%x}"
  case "$text" in *'claude://'*) return 0 ;; esac
  for paar in "Claude öffnen|claude://" "Einrichten starten|$(claude_link "$1")"; do
    aktion="**${paar%%|*}**"
    link="${paar#*|}"
    case "$text" in *"$aktion"*) ;; *) return 0 ;; esac
    # Teilen statt ${text/alt/neu}: Dort hätte das & im Link in neueren
    # Fassungen der bash eine eigene Bedeutung.
    text="${text%%"$aktion"*}**[${paar%%|*}](${link})**${text#*"$aktion"}"
  done
  printf '%s' "$text" > "$datei"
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
    warn "Prüfe die Internetverbindung und versuch es noch einmal."
    warn "Aus einer Kopie des Projekts geht es auch: bash install/mac.sh"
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
      --ohne-plugin) shift ;; # ohne Wirkung, für alte Aufrufe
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
  sag "Obsidian, Claude und dein Studien-Ordner. Es wird nichts überschrieben."

  schritt "1. Wohin soll dein Studien-Ordner?"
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
    *) ZIEL="${PWD}/${ZIEL#./}" ;;
  esac
  # Ein Schrägstrich am Ende käme sonst in den Link zu Claude.
  while [ "${#ZIEL}" -gt 1 ] && [ "${ZIEL%/}" != "$ZIEL" ]; do ZIEL="${ZIEL%/}"; done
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
  # Der Link zu Claude kommt in die eigene, eben kopierte Notiz. Klappt das
  # nicht, bleibt die Notiz wie in der Vorlage, und es geht weiter.
  start_link_eintragen "$ZIEL" || true
  ok "Studien-Ordner angelegt: ${ZIEL}"
  if [ -f "${ZIEL}/.claude/skills/start/SKILL.md" ]; then
    ok "Die Befehle liegen im Studien-Ordner: /start, /einlesen, /frage, /lernen, /klausur, /paket, /chats, /stundenplan und /praesentation."
  else
    warn "Im Studien-Ordner fehlen die Befehle (.claude/skills). Mit ganzen Sätzen geht alles genauso."
  fi

  schritt "3. Obsidian und Claude"
  if [ -n "$OHNE_APPS" ]; then
    sag "  Übersprungen (--ohne-apps)."
  else
    app_einrichten "Obsidian" "obsidian" "$SEITE_OBSIDIAN"
    app_einrichten "Claude" "claude" "$SEITE_CLAUDE"
  fi

  schritt "4. Studien-Ordner in Obsidian öffnen"
  if [ -z "$OHNE_APPS" ] && app_da "Obsidian"; then
    open "obsidian://choose-vault" 2>/dev/null || open -a "Obsidian" 2>/dev/null || true
    sag "  Obsidian zeigt die Auswahl der Ordner."
  fi
  sag "  Wähle dort „Ordner als Vault öffnen“ und dann diesen Ordner:"
  sag "    ${ZIEL}"
  sag "  „Vault“ ist das Wort von Obsidian für deinen Studien-Ordner."
  sag "  Diesen einen Klick kann das Skript dir nicht abnehmen."

  schritt "Fertig. So geht es weiter"
  sag "  1. In Obsidian die Notiz „Start hier“ öffnen. Sie führt dich durch die ersten Schritte."
  sag "  2. Claude öffnen und anmelden."
  sag "  3. Diesen Link öffnen. Er zeigt Claude im Code-Tab mit deinem Ordner, der Satz"
  sag "     „${SATZ}“ steht schon im Feld:"
  sag "       $(claude_link "$ZIEL")"
  if grep -q 'claude://' "${ZIEL}/Start hier.md" 2>/dev/null; then
    sag "     Er steht auch in der Notiz „Start hier“ bei Schritt 2, dort klickst du ihn nur an."
  fi
  sag "     Claude fragt, ob es dem Ordner vertrauen darf. Bestätige das und drück Enter."
  sag "  4. Ohne den Link: im Code-Tab den Ordner ${ZIEL} wählen und /start eingeben"
  sag "     oder schreiben: „${SATZ}“."
  sag "     Mit ChatGPT/Codex heißt der Befehl \$start. Die Befehle bringt der Studien-Ordner mit."
  sag "  5. Ob Claude deine Gespräche zum Training nutzen darf, stellst du in Claude"
  sag "     unter Einstellungen, Datenschutz ein („Hilf mit, Claude zu verbessern“)."
  sag "  6. Soll Claude dein Uni-Portal lesen, brauchst du Google Chrome. Die Anleitung:"
  sag "     https://knowlinked.de/portal.html"
  if [ -n "$OFFEN" ]; then
    printf '\nNoch offen:\n%s' "$OFFEN"
  fi
}

main "$@"

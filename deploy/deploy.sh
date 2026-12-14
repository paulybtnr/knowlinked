#!/usr/bin/env bash
# Die Befehle für den Server werden bewusst hier zusammengesetzt (SC2029).
# shellcheck disable=SC2029
#
# deploy/deploy.sh – veröffentlicht die Landingpage aus website/ auf dem Server.
#
# Aufruf:
#   deploy/deploy.sh [--ref=<git-ref>] [--platzhalter] [--stack] [--dry-run]
#   deploy/deploy.sh --einrichten
#
#   --ref          Git-Ref, der veröffentlicht wird (Standard: origin/main nach
#                  "git fetch"). Zurück auf einen alten Stand: --ref=<sha>.
#   --platzhalter  veröffentlicht deploy/platzhalter/ statt website/ (solange es
#                  die Landingpage noch nicht gibt).
#   --stack        kopiert zusätzlich die drei Compose-Dateien und nginx.conf und
#                  erstellt den Container neu. Für die erste Einrichtung, nach
#                  Änderungen an diesen Dateien und nach Änderungen an der .env.
#   --einrichten   kopiert nur deploy/einrichten.sh als ~/knowlinked-einrichten.sh
#                  auf den Server und beendet sich. Das Skript legt dort Ordner
#                  und .env an; wer den Server betreibt, startet es selbst.
#   --dry-run      zeigt nur, was passieren würde.
#
# Ziel (steht nie im Repo), als Umgebungsvariablen oder in deploy/ziel.env:
#   KNOWLINKED_DEPLOY_HOST   SSH-Ziel, zum Beispiel ein Alias aus ~/.ssh/config
#   KNOWLINKED_DEPLOY_PATH   absoluter Ordner auf dem Server
# Gesetzte Umgebungsvariablen gehen vor, deploy/ziel.env füllt nur Lücken.
#
# Ablauf:
#   1. "git archive <ref>" exportiert website/ (oder deploy/platzhalter/).
#   2. tar über ssh nach <ordner>/www/releases/<zeit>-<sha>/.
#   3. Der Link <ordner>/www/current zeigt danach auf den neuen Stand; nginx
#      liefert ihn sofort aus, ohne Neustart.
#   4. Die fünf neuesten Stände bleiben liegen, ältere werden entfernt.
#
# Es zählt immer der Git-Stand, nie der Arbeitsordner.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

UMGEBUNG_HOST="${KNOWLINKED_DEPLOY_HOST:-}"
UMGEBUNG_PATH="${KNOWLINKED_DEPLOY_PATH:-}"
if [[ -f "$REPO_ROOT/deploy/ziel.env" ]]; then
	# shellcheck source=/dev/null
	source "$REPO_ROOT/deploy/ziel.env"
fi

REF="origin/main"
QUELLE="website"
STACK=0
EINRICHTEN=0
DRY=0
BEHALTEN=5

for ARG in "$@"; do
	case "$ARG" in
		--ref=*)       REF="${ARG#*=}" ;;
		--platzhalter) QUELLE="deploy/platzhalter" ;;
		--stack)       STACK=1 ;;
		--einrichten)  EINRICHTEN=1 ;;
		--dry-run)     DRY=1 ;;
		-h|--help)     sed -n '5,35p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
		*)             echo "Unbekannter Parameter: $ARG" >&2; exit 2 ;;
	esac
done

HOST="${UMGEBUNG_HOST:-${KNOWLINKED_DEPLOY_HOST:-}}"
BASE="${UMGEBUNG_PATH:-${KNOWLINKED_DEPLOY_PATH:-}}"

if [[ -z "$HOST" || -z "$BASE" ]]; then
	echo "KNOWLINKED_DEPLOY_HOST und KNOWLINKED_DEPLOY_PATH müssen gesetzt sein (Umgebung oder deploy/ziel.env)." >&2
	exit 2
fi
if [[ ! "$HOST" =~ ^[A-Za-z0-9][A-Za-z0-9._@-]*$ ]]; then
	echo "KNOWLINKED_DEPLOY_HOST enthält unerwartete Zeichen." >&2
	exit 2
fi
BASE="${BASE%/}"
if [[ ! "$BASE" =~ ^/[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*$ || "$BASE" == *..* ]]; then
	echo "KNOWLINKED_DEPLOY_PATH muss ein absoluter Ordner aus Buchstaben, Ziffern, Punkt, Strich und / sein (nicht die Wurzel)." >&2
	exit 2
fi

say() { echo "» $*"; }
remote() {
	if [[ "$DRY" -eq 1 ]]; then
		echo "   [dry-run] ssh: $1"
		return 0
	fi
	ssh "$HOST" "$1"
}

# 1. Ref auflösen und exportieren
if [[ "$REF" == origin/* ]]; then
	say "git fetch origin"
	git -C "$REPO_ROOT" fetch -q origin
fi
SHA="$(git -C "$REPO_ROOT" rev-parse --verify "${REF}^{commit}")"
SHORT="$(git -C "$REPO_ROOT" rev-parse --short "$SHA")"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [[ "$EINRICHTEN" -eq 1 ]]; then
	git -C "$REPO_ROOT" archive --format=tar "$SHA" deploy/einrichten.sh | tar -x -C "$TMP"
	say "einrichten.sh ($SHORT) als ~/knowlinked-einrichten.sh auf den Server"
	if [[ "$DRY" -eq 1 ]]; then
		echo "   [dry-run] scp deploy/einrichten.sh <server>:knowlinked-einrichten.sh"
	else
		scp -q "$TMP/deploy/einrichten.sh" "$HOST:knowlinked-einrichten.sh"
		ssh "$HOST" "chmod 700 knowlinked-einrichten.sh"
	fi
	say "Start auf dem Server: ~/knowlinked-einrichten.sh <ordner>"
	exit 0
fi

if ! git -C "$REPO_ROOT" cat-file -e "$SHA:$QUELLE/index.html" 2>/dev/null; then
	echo "$QUELLE/index.html gibt es in $REF ($SHORT) nicht." >&2
	if [[ "$QUELLE" == "website" ]]; then
		echo "Solange die Landingpage fehlt: --platzhalter." >&2
	fi
	exit 1
fi

git -C "$REPO_ROOT" archive --format=tar "$SHA" "$QUELLE" deploy | tar -x -C "$TMP"
find "$TMP" -name .DS_Store -delete

STAND="$(date -u +%Y%m%dT%H%M%SZ)-$SHORT"
if [[ "$QUELLE" != "website" ]]; then
	STAND="$STAND-platzhalter"
fi
REL="$BASE/www/releases/$STAND"
say "Veröffentliche $QUELLE/ aus $REF ($SHORT) als Stand $STAND"

# 2. Voraussetzungen auf dem Server
remote "test -d '$BASE' && test -w '$BASE' || { echo 'Der Ordner fehlt oder ist nicht beschreibbar (deploy/einrichten.sh).' >&2; exit 1; }"

# 3. Stack-Dateien (optional)
if [[ "$STACK" -eq 1 ]]; then
	remote "test -f '$BASE/.env' || { echo 'Die .env fehlt (deploy/einrichten.sh).' >&2; exit 1; }"
	say "Stack-Dateien kopieren (docker-compose.yml, docker-compose.nebenadressen.yml, docker-compose.vorschau.yml, nginx.conf)"
	# Ältere Stände (--ref) kennen docker-compose.nebenadressen.yml noch nicht.
	STACK_DATEIEN=(docker-compose.yml docker-compose.vorschau.yml nginx.conf)
	if [[ -f "$TMP/deploy/docker-compose.nebenadressen.yml" ]]; then
		STACK_DATEIEN+=(docker-compose.nebenadressen.yml)
	fi
	if [[ "$DRY" -eq 0 ]]; then
		COPYFILE_DISABLE=1 tar --no-xattrs -C "$TMP/deploy" -cf - "${STACK_DATEIEN[@]}" \
			| ssh "$HOST" "tar -xf - -C '$BASE'"
	fi
fi

# 4. Neuen Stand ablegen und den Link umstellen
say "Dateien übertragen"
if [[ "$DRY" -eq 0 ]]; then
	COPYFILE_DISABLE=1 tar --no-xattrs -C "$TMP/$QUELLE" -cf - . \
		| ssh "$HOST" "mkdir -p '$REL' && tar -xf - -C '$REL' && chmod -R a+rX '$REL'"
else
	echo "   [dry-run] tar $QUELLE/ → ssh: $REL"
fi

say "Link current → releases/$STAND"
remote "test -f '$REL/index.html' && ln -sfn 'releases/$STAND' '$BASE/www/current' && printf '%s %s\n' '$STAND' '$SHA' > '$BASE/DEPLOYED'"

say "Alte Stände aufräumen (die $BEHALTEN neuesten bleiben)"
# Nur eigene Stände (Name beginnt mit dem Zeitstempel), nie den gerade verlinkten.
remote "cd '$BASE/www/releases' && ls -1 | grep -E '^[0-9]{8}T[0-9]{6}Z-' | grep -vxF '$STAND' | sort -r | tail -n +$BEHALTEN | xargs -r rm -rf --"

# 5. Container (optional)
if [[ "$STACK" -eq 1 ]]; then
	# --force-recreate: Eine geänderte nginx.conf allein baut den Container sonst nicht neu.
	say "docker compose up -d --force-recreate"
	remote "cd '$BASE' && docker compose up -d --force-recreate"
fi

# 6. Kontrolle
if [[ "$DRY" -eq 0 ]]; then
	ZUSTAND="$(ssh "$HOST" "docker inspect -f '{{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{end}}' knowlinked 2>/dev/null || echo 'läuft nicht'")"
	say "Container knowlinked: $ZUSTAND"
	if [[ "$ZUSTAND" == "läuft nicht" && "$STACK" -eq 0 ]]; then
		say "Der Container läuft noch nicht. Erste Einrichtung: --stack."
	fi
fi
say "Fertig: $STAND"

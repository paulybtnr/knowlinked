#!/usr/bin/env bash
#
# deploy/einrichten.sh – erste Einrichtung auf dem Server. Läuft AUF dem Server:
#
#   deploy/deploy.sh --einrichten                 # kopiert das Skript nach ~
#   ~/knowlinked-einrichten.sh <ordner>           # startet, wer den Server betreibt
#
#   1. Ordner anlegen (sudo, falls nötig) und dem angemeldeten Benutzer geben
#   2. .env anlegen (chmod 600) mit den Angaben zum Traefik des Servers
#
# Die Angaben lassen sich als Umgebungsvariablen mitgeben (SITE_HOST,
# TRAEFIK_NETZ, TRAEFIK_CERTRESOLVER, TRAEFIK_MIDDLEWARES_SERVER, NEBENADRESSEN),
# sonst fragt das Skript danach. NEBENADRESSEN sind Adressen, die dauerhaft auf
# die Seite umleiten, durch Komma getrennt; leer heißt: keine. Im Vorschau-Modus
# tippst du Benutzer und Kennwort selbst ein; das Kennwort wird nirgends
# angezeigt oder gespeichert, in der .env landet nur der bcrypt-Hash. Eine
# vorhandene .env überschreibt das Skript nie.
set -euo pipefail

BASE="${1:-}"
BASE="${BASE%/}"
if [[ ! "$BASE" =~ ^/[A-Za-z0-9._-]+(/[A-Za-z0-9._-]+)*$ || "$BASE" == *..* ]]; then
	echo "Aufruf: $0 <absoluter ordner> (nicht die Wurzel)" >&2
	exit 2
fi
if [[ ! -t 0 ]]; then
	echo "Das Skript stellt Fragen und braucht ein Terminal (ssh -t)." >&2
	exit 2
fi
ICH="$(id -un)"

echo "» 1/2 Ordner $BASE"
if [[ -d "$BASE" && -w "$BASE" ]]; then
	echo "   steht schon und ist beschreibbar"
else
	sudo mkdir -p "$BASE"
	sudo chown "$ICH:" "$BASE"
	sudo chmod 755 "$BASE"
	echo "   angelegt, Eigentümer $ICH"
fi
mkdir -p "$BASE/www/releases"
chmod 755 "$BASE/www" "$BASE/www/releases"

echo "» 2/2 .env"
if [[ -e "$BASE/.env" ]]; then
	echo "   $BASE/.env gibt es schon, ich lasse sie unverändert."
	exit 0
fi

frage() {
	# frage <variable> <text> [vorgabe]: nimmt den Wert aus der Umgebung oder fragt.
	local name="$1" text="$2" vorgabe="${3:-}" wert="${!1:-}"
	while [[ -z "$wert" ]]; do
		if [[ -n "$vorgabe" ]]; then
			read -r -p "   $text [$vorgabe]: " wert
			wert="${wert:-$vorgabe}"
		else
			read -r -p "   $text: " wert
		fi
	done
	if [[ ! "$wert" =~ ^[A-Za-z0-9.,_@-]+$ ]]; then
		echo "   $name enthält unerwartete Zeichen." >&2
		exit 2
	fi
	printf -v "$name" '%s' "$wert"
}

frage SITE_HOST "Adresse der Seite" "knowlinked.de"
frage TRAEFIK_NETZ "Docker-Netz von Traefik"
frage TRAEFIK_CERTRESOLVER "Zertifikats-Resolver von Traefik"
frage TRAEFIK_MIDDLEWARES_SERVER "Middleware-Kette des Servers"

# Nebenadressen: nur fragen, wenn die Variable nicht mitgegeben wurde (auch leer zählt).
if [[ -z "${NEBENADRESSEN+gesetzt}" ]]; then
	read -r -p "   Nebenadressen, die auf die Seite umleiten (durch Komma getrennt, leer = keine): " NEBENADRESSEN
fi
# Ohne Leerzeichen und klein geschrieben, damit der Vergleich mit der Adresse der Seite greift.
NEBENADRESSEN="$(printf '%s' "${NEBENADRESSEN// /}" | tr '[:upper:]' '[:lower:]')"
if [[ -n "$NEBENADRESSEN" && ! "$NEBENADRESSEN" =~ ^[A-Za-z0-9.-]+(,[A-Za-z0-9.-]+)*$ ]]; then
	echo "   NEBENADRESSEN enthält unerwartete Zeichen." >&2
	exit 2
fi
NEBEN_REGEL=""
if [[ -n "$NEBENADRESSEN" ]]; then
	IFS=',' read -r -a NEBEN_LISTE <<< "$NEBENADRESSEN"
	for NAME in "${NEBEN_LISTE[@]}"; do
		if [[ "$NAME" == "$(printf '%s' "$SITE_HOST" | tr '[:upper:]' '[:lower:]')" ]]; then
			echo "   $NAME ist die Adresse der Seite und kann keine Nebenadresse sein." >&2
			exit 2
		fi
		NEBEN_REGEL+="${NEBEN_REGEL:+ || }Host(\`$NAME\`)"
	done
fi

VORSCHAU="${VORSCHAU:-}"
while [[ "$VORSCHAU" != "j" && "$VORSCHAU" != "n" ]]; do
	read -r -p "   Vorschau-Modus mit Kennwort und noindex? [j/n]: " VORSCHAU
done

VORSCHAU_ZEILEN=""
if [[ "$VORSCHAU" == "j" ]]; then
	if ! command -v htpasswd >/dev/null 2>&1; then
		echo "   htpasswd fehlt (Paket apache2-utils)." >&2
		exit 1
	fi
	read -r -p "   Benutzername für die Vorschau [knowlinked]: " AUTH_USER
	AUTH_USER="${AUTH_USER:-knowlinked}"
	if [[ ! "$AUTH_USER" =~ ^[A-Za-z0-9._-]+$ ]]; then
		echo "   Der Benutzername enthält unerwartete Zeichen." >&2
		exit 2
	fi
	while true; do
		IFS= read -r -s -p "   Kennwort für die Vorschau (mind. 12 Zeichen): " PW1; echo
		IFS= read -r -s -p "   Kennwort wiederholen: " PW2; echo
		if [[ "$PW1" != "$PW2" ]]; then echo "   Stimmt nicht überein, nochmal."; continue; fi
		if [[ ${#PW1} -lt 12 ]]; then echo "   Zu kurz, nochmal."; continue; fi
		break
	done
	# printf ist ein Shell-Builtin: Das Kennwort taucht nicht in der Prozessliste auf.
	HASH="$(printf '%s\n' "$PW1" | htpasswd -niB "$AUTH_USER")"
	unset PW1 PW2
	# Docker Compose ersetzt "$", deshalb jedes Dollarzeichen verdoppeln.
	HASH_ESC="${HASH//\$/\$\$}"
	VORSCHAU_ZEILEN="BASICAUTH_USERS=$HASH_ESC"
	unset HASH HASH_ESC
fi

# Welche Compose-Dateien gelten: Grunddatei, dann Nebenadressen, dann Vorschau.
DATEIEN="docker-compose.yml"
NEBEN_ZEILE=""
if [[ -n "$NEBEN_REGEL" ]]; then
	DATEIEN+=":docker-compose.nebenadressen.yml"
	NEBEN_ZEILE="NEBENADRESSEN_REGEL=$NEBEN_REGEL"
fi
if [[ "$VORSCHAU" == "j" ]]; then
	DATEIEN+=":docker-compose.vorschau.yml"
fi
DATEIEN_ZEILE=""
if [[ "$DATEIEN" != "docker-compose.yml" ]]; then
	DATEIEN_ZEILE="COMPOSE_FILE=$DATEIEN"
fi

umask 077
{
	echo "# .env für knowLinked, angelegt $(date +%F) mit deploy/einrichten.sh"
	echo "SITE_HOST=$SITE_HOST"
	echo "TRAEFIK_NETZ=$TRAEFIK_NETZ"
	echo "TRAEFIK_CERTRESOLVER=$TRAEFIK_CERTRESOLVER"
	echo "TRAEFIK_MIDDLEWARES_SERVER=$TRAEFIK_MIDDLEWARES_SERVER"
	for ZEILE in "$NEBEN_ZEILE" "$DATEIEN_ZEILE" "$VORSCHAU_ZEILEN"; do
		if [[ -n "$ZEILE" ]]; then printf '%s\n' "$ZEILE"; fi
	done
} > "$BASE/.env"
chmod 600 "$BASE/.env"
unset VORSCHAU_ZEILEN
echo "   angelegt (chmod 600)"
if [[ -n "$NEBEN_REGEL" ]]; then
	echo "   Nebenadressen leiten um: $NEBENADRESSEN (ihr DNS-Eintrag muss stehen, bevor der Container startet)"
fi
if [[ "$VORSCHAU" == "j" ]]; then
	echo "» Fertig. Vorschau-Modus ist an, Benutzer: $AUTH_USER. Kennwort bitte im Passwort-Manager ablegen."
else
	echo "» Fertig. Die Seite ist öffentlich, sobald der Container läuft."
fi

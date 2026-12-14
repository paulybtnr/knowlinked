#!/usr/bin/env bash
#
# deploy/pruefen.sh – prüft die Seite von außen: DNS, HTTPS-Antwort, Zertifikat.
#
# Aufruf:
#   deploy/pruefen.sh [adresse] [nebenadresse ...]     Standard: knowlinked.de
#
# Jede Nebenadresse muss ein eigenes gültiges Zertifikat haben und dauerhaft
# (301 oder 308) auf https://<adresse>/<derselbe pfad> umleiten. Beispiel:
#   deploy/pruefen.sh knowlinked.de www.knowlinked.de
#
# Ändert nichts. Im Vorschau-Modus ist HTTP 401 die richtige Antwort ohne
# Kennwort; mit Kennwort prüft man im Browser.
set -euo pipefail

SITE="${1:-knowlinked.de}"
if [[ $# -gt 0 ]]; then shift; fi
for NAME in "$SITE" "$@"; do
	if [[ ! "$NAME" =~ ^[A-Za-z0-9.-]+$ ]]; then
		echo "Aufruf: $0 [adresse] [nebenadresse ...]" >&2
		exit 2
	fi
done

ip_von() {
	# A-Record über einen öffentlichen Resolver. Bei einem CNAME steht die
	# Adresse in der letzten Zeile.
	dig +short A "$1" @1.1.1.1 | tail -n 1 || true
}

zertifikat() {
	# zertifikat <name> <ip>: zeigt das Zertifikat und prüft Kette und Name.
	local name="$1" ip="$2"
	openssl s_client -connect "$ip:443" -servername "$name" </dev/null 2>/dev/null \
		| openssl x509 -noout -issuer -subject -dates -ext subjectAltName 2>/dev/null | sed 's/^/   /' || true
	if echo | openssl s_client -connect "$ip:443" -servername "$name" -verify_return_error -verify_hostname "$name" >/dev/null 2>&1; then
		echo "   Kette und Name gültig"
	else
		echo "   Zertifikat NICHT gültig für $name"
		return 1
	fi
}

echo "» DNS (A-Record über einen öffentlichen Resolver)"
IP="$(ip_von "$SITE")"
if [[ -z "$IP" ]]; then
	echo "   kein A-Record. Entweder fehlt der Eintrag oder er ist noch nicht verteilt."
	exit 1
fi
echo "   $SITE → $IP"

echo "» HTTP leitet auf HTTPS um"
curl -sS -o /dev/null -m 15 --resolve "$SITE:80:$IP" -w '   http  → %{http_code} %{redirect_url}\n' "http://$SITE/" || true

echo "» HTTPS-Antwort"
# --resolve umgeht den DNS-Zwischenspeicher des eigenen Rechners. -k: Das
# Zertifikat beurteilt der Abschnitt darunter, nicht curl.
KOPF="$(curl -sS -k -I -m 15 --resolve "$SITE:443:$IP" "https://$SITE/")"
echo "$KOPF" | grep -i -E '^(HTTP/|strict-transport-security|x-robots-tag|www-authenticate|cache-control|content-type)' | sed 's/^/   /'
CODE="$(echo "$KOPF" | head -n 1 | awk '{print $2}')"
case "$CODE" in
	200) echo "   öffentlich erreichbar" ;;
	401) echo "   Vorschau-Modus: Kennwort nötig" ;;
	*)   echo "   unerwartet: $CODE"; exit 1 ;;
esac

echo "» Zertifikat"
zertifikat "$SITE" "$IP"

# Nebenadressen: alle prüfen, erst am Ende über das Ergebnis entscheiden.
FEHLER=0
PFAD="/umleitung-pruefen?probe=1"
for NAME in "$@"; do
	echo "» Nebenadresse $NAME"
	NIP="$(ip_von "$NAME")"
	if [[ -z "$NIP" ]]; then
		echo "   kein A-Record"
		FEHLER=$((FEHLER + 1))
		continue
	fi
	echo "   $NAME → $NIP"
	if [[ "$NIP" != "$IP" ]]; then
		echo "   Hinweis: zeigt auf einen anderen Server als $SITE"
	fi
	curl -sS -o /dev/null -m 15 --resolve "$NAME:80:$NIP" -w '   http  → %{http_code} %{redirect_url}\n' "http://$NAME/" || true
	if ! zertifikat "$NAME" "$NIP"; then
		FEHLER=$((FEHLER + 1))
	fi
	NKOPF="$(curl -s -k -I -m 15 --resolve "$NAME:443:$NIP" "https://$NAME$PFAD" | tr -d '\r' || true)"
	NCODE="$(echo "$NKOPF" | head -n 1 | awk '{print $2}')"
	ORT="$(echo "$NKOPF" | awk 'tolower($1) == "location:" {print $2}' | head -n 1)"
	echo "   https → ${NCODE:-keine Antwort} ${ORT}"
	if [[ "$NCODE" != "301" && "$NCODE" != "308" ]]; then
		echo "   erwartet war eine dauerhafte Umleitung (301 oder 308)"
		FEHLER=$((FEHLER + 1))
	elif [[ "$ORT" != "https://$SITE$PFAD" ]]; then
		echo "   erwartet war das Ziel https://$SITE$PFAD"
		FEHLER=$((FEHLER + 1))
	else
		echo "   leitet dauerhaft auf die Hauptadresse um, Pfad bleibt erhalten"
	fi
done

if [[ "$FEHLER" -gt 0 ]]; then
	echo "» $FEHLER Befund(e) bei den Nebenadressen"
	exit 1
fi

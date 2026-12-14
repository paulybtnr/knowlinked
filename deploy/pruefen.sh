#!/usr/bin/env bash
#
# deploy/pruefen.sh – prüft die Seite von außen: DNS, HTTPS-Antwort, Zertifikat.
#
# Aufruf:
#   deploy/pruefen.sh [adresse]        Standard: knowlinked.btwob.solutions
#
# Ändert nichts. Im Vorschau-Modus ist HTTP 401 die richtige Antwort ohne
# Kennwort; mit Kennwort prüft man im Browser.
set -euo pipefail

SITE="${1:-knowlinked.btwob.solutions}"
if [[ ! "$SITE" =~ ^[A-Za-z0-9.-]+$ ]]; then
	echo "Aufruf: $0 [adresse]" >&2
	exit 2
fi

echo "» DNS (A-Record über einen öffentlichen Resolver)"
IP="$(dig +short A "$SITE" @1.1.1.1 | tail -n 1 || true)"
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
openssl s_client -connect "$IP:443" -servername "$SITE" </dev/null 2>/dev/null \
	| openssl x509 -noout -issuer -subject -dates -ext subjectAltName 2>/dev/null | sed 's/^/   /'
if echo | openssl s_client -connect "$IP:443" -servername "$SITE" -verify_return_error -verify_hostname "$SITE" >/dev/null 2>&1; then
	echo "   Kette und Name gültig"
else
	echo "   Zertifikat NICHT gültig für $SITE"
	exit 1
fi

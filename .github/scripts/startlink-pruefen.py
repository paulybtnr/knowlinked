#!/usr/bin/env python3
"""Prüft den Link zu Claude in „Start hier.md“ eines frisch angelegten Studien-Ordners.

Die Vorlage nennt zwei Aktionen fett gedruckt und ohne Link. Die Installer
(install/mac.sh, install/windows.ps1) machen daraus nach dem Kopieren Links:
„Claude öffnen“ führt zu claude:// (nur die App, Schritt 1), „Einrichten
starten“ zu claude://code/new?folder=<Ordner>&q=<Satz> (Schritt 2). Diese
Prüfung stellt sicher:

1. Bis auf die zwei Links gleicht die Notiz der Vorlage (es wurde sonst
   nichts verändert, die Datei ist UTF-8 ohne BOM).
2. Beide Links stehen an ihrer Stelle, auf dem Mac wie unter Windows.
3. Der Link ist sauber kodiert und führt nach dem Dekodieren genau zum
   Ordner und zum Satz.
4. Mit --fenster: Das Einrichtungs-Fenster bildet denselben Link (Zeile
   „claude-link=“ in seiner Ergebnis-Datei).
5. Mit --ausgabe: Die Schlussmeldung des Installers nennt denselben Link.

Aufruf:
  startlink-pruefen.py --vorlage vault-vorlage --vault <Ordner> --ziel <Pfad>
                       [--fenster <Ergebnis-Datei>] [--ausgabe <Datei>]
  startlink-pruefen.py --vorlage vault-vorlage --nur-vorlage

--ziel ist der Pfad, wie der Installer ihn bekommen hat (unter Windows mit
umgekehrten Schrägstrichen). --nur-vorlage prüft nur die Vorlage im Projekt:
kein Link, beide Aktionen je einmal, und das Bild zu Schritt 2 zeigt den Satz,
der im Link steht.
"""

import argparse
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote

SATZ = "richte meinen Studien-Ordner ein"
ANFANG = "claude://code/new?folder="
DATEI = "Start hier.md"

BILD = Path("Hilfe/Bilder/schritt-2-einrichten.svg")

# Die Aktionen, wie sie in der Vorlage stehen. Wer sie ändert, ändert sie hier,
# in vault-vorlage/Start hier.md, in install/mac.sh und in install/windows.ps1.
OEFFNEN = "Claude öffnen"
STARTEN = "Einrichten starten"


def stopp(text: str) -> None:
    sys.exit(f"FEHLER: {text}")


def lies(datei: Path) -> list[str]:
    roh = datei.read_bytes()
    if roh.startswith(b"\xef\xbb\xbf"):
        stopp(f"{datei}: beginnt mit einem BOM.")
    try:
        text = roh.decode("utf-8")
    except UnicodeDecodeError as fehler:
        stopp(f"{datei}: kein gültiges UTF-8 ({fehler}).")
    # Welche Zeilenenden die Datei hat, zählt nicht: Ein geladenes Archiv kann
    # andere haben als die Kopie. Gemischt dürfen sie aber nicht sein, sonst
    # hätte der Installer beim Eintragen der Links die Enden der Datei nicht behalten.
    mit_cr = text.count("\r\n")
    if mit_cr and mit_cr != text.count("\n"):
        stopp(f"{datei}: gemischte Zeilenenden ({mit_cr} mit CR, {text.count(chr(10)) - mit_cr} ohne).")
    if "\r" in text.replace("\r\n", ""):
        stopp(f"{datei}: einzelnes CR ohne LF.")
    return text.replace("\r\n", "\n").split("\n")


def pruefe_link(link: str, ziel: str, woher: str) -> None:
    if not link.startswith(ANFANG):
        stopp(f"{woher}: Der Link beginnt nicht mit {ANFANG}: {link}")
    if not re.fullmatch(r"[A-Za-z0-9._~%:/?&=-]+", link):
        stopp(f"{woher}: Im Link stehen Zeichen, die kodiert sein müssten: {link}")
    if re.search(r"%(?![0-9A-F]{2})", link):
        stopp(f"{woher}: Im Link steht ein unvollständiges %XX: {link}")
    rest = link[len(ANFANG):]
    if rest.count("&q=") != 1 or "&" in rest.replace("&q=", "", 1) or "=" in rest.replace("&q=", "", 1):
        stopp(f"{woher}: Der Link hat nicht genau die Teile folder und q: {link}")
    ordner, satz = rest.split("&q=")
    for teil in (ordner, satz):
        if re.search(r"[:/?]", teil):
            stopp(f"{woher}: Im Wert stehen unkodierte Zeichen: {teil}")
    if unquote(ordner, errors="strict") != ziel:
        stopp(f"{woher}: Der Ordner im Link ist '{unquote(ordner)}', erwartet war '{ziel}'.")
    if unquote(satz, errors="strict") != SATZ:
        stopp(f"{woher}: Der Satz im Link ist '{unquote(satz)}', erwartet war '{SATZ}'.")


def main() -> None:
    # Unter Windows schreibt Python sonst in der Codepage der Konsole.
    for strom in (sys.stdout, sys.stderr):
        strom.reconfigure(encoding="utf-8", errors="replace")
    eingabe = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    eingabe.add_argument("--vorlage", required=True, type=Path)
    eingabe.add_argument("--vault", type=Path)
    eingabe.add_argument("--ziel")
    eingabe.add_argument("--fenster", type=Path)
    eingabe.add_argument("--ausgabe", type=Path)
    eingabe.add_argument("--nur-vorlage", action="store_true")
    wahl = eingabe.parse_args()

    vorlage = lies(wahl.vorlage / DATEI)
    if any("claude://" in zeile for zeile in vorlage):
        stopp(f"Die Vorlage {wahl.vorlage / DATEI} enthält schon einen Link zu Claude. Sie bleibt ohne Pfad.")
    text = "\n".join(vorlage)
    for aktion in (OEFFNEN, STARTEN):
        if text.count(f"**{aktion}**") != 1:
            stopp(f"Die Vorlage {wahl.vorlage / DATEI} nennt „**{aktion}**“ nicht genau einmal; daraus machen die Installer den Link.")
    # Der Satz darf im Bild auf mehrere Zeilen (tspan) verteilt sein.
    bild = ET.parse(wahl.vorlage / BILD).getroot()
    if SATZ not in [" ".join("".join(t.itertext()).split()) for t in bild.iter("{http://www.w3.org/2000/svg}text")]:
        stopp(f"{wahl.vorlage / BILD}: Im Bild steht nicht der Satz aus dem Link („{SATZ}“).")
    if wahl.nur_vorlage:
        print("In Ordnung: Die Vorlage enthält keinen Link, nennt beide Aktionen, und das Bild zeigt den Satz.")
        return
    if not wahl.vault or wahl.ziel is None:
        stopp("--vault und --ziel fehlen.")

    notiz = lies(wahl.vault / DATEI)
    treffer = re.findall(r"\*\*\[" + re.escape(STARTEN) + r"\]\((\S+)\)\*\*", "\n".join(notiz))
    if len(treffer) != 1:
        stopp(f"{wahl.vault / DATEI}: „{STARTEN}“ ist nicht genau einmal ein Link.")
    link = treffer[0]
    erwartet = text.replace(f"**{OEFFNEN}**", f"**[{OEFFNEN}](claude://)**")
    erwartet = erwartet.replace(f"**{STARTEN}**", f"**[{STARTEN}]({link})**").split("\n")
    if len(notiz) != len(erwartet):
        stopp(f"{wahl.vault / DATEI}: {len(notiz)} Zeilen, erwartet waren {len(erwartet)}.")
    for nr, (ist, soll) in enumerate(zip(notiz, erwartet), start=1):
        if ist != soll:
            stopp(f"{wahl.vault / DATEI}, Zeile {nr}: weicht ab.\n  ist:  {ist}\n  soll: {soll}")
    pruefe_link(link, wahl.ziel, str(wahl.vault / DATEI))
    print(f"In Ordnung: {wahl.vault / DATEI} gleicht der Vorlage bis auf die zwei Links.")
    print(f"  Link: {link}")

    if wahl.fenster:
        werte = {}
        for zeile in wahl.fenster.read_text(encoding="utf-8").splitlines():
            name, trenner, wert = zeile.partition("=")
            if trenner:
                werte[name] = wert
        if werte.get("claude-link") != link:
            stopp(f"Das Fenster bildet einen anderen Link als der Installer.\n  Fenster:   {werte.get('claude-link')}\n  Installer: {link}")
        print("In Ordnung: Das Fenster bildet denselben Link.")

    if wahl.ausgabe:
        roh = wahl.ausgabe.read_bytes()
        # Windows PowerShell 5.1 schreibt umgeleitete Ausgabe als UTF-16.
        text = roh.decode("utf-16") if roh.startswith((b"\xff\xfe", b"\xfe\xff")) else roh.decode("utf-8", errors="replace")
        if link not in text:
            stopp(f"Die Schlussmeldung in {wahl.ausgabe} nennt den Link nicht.")
        print("In Ordnung: Die Schlussmeldung nennt denselben Link.")


if __name__ == "__main__":
    main()

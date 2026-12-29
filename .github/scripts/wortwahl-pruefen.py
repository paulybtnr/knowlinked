#!/usr/bin/env python3
"""Prüft die Wortwahl: Studierende lesen „Studien-Ordner“, nicht „Vault“.

Durchsucht werden alle Texte, die Studierende oder ihre KI lesen: Website,
Installer, Vorlage, Befehle und die Anleitungen. „Vault“ ist nur erlaubt, wo
Obsidian selbst so heißt oder wo es ein interner Name ist (ERLAUBT). Wer den
Knopf „Ordner als Vault öffnen“ nennt, erklärt das Wort in derselben Datei.

Nicht durchsucht werden die Prüfdaten mit eingeschleusten Anweisungen: Sie
stellen fremden Text dar.

Aufruf aus dem Wurzelordner des Projekts: python3 .github/scripts/wortwahl-pruefen.py
"""
import re
import sys
from pathlib import Path

ORTE = ["README.md", ".claude-plugin", "website", "install", "plugin", "vault-vorlage",
        "wissenspakete/README.md", "wissenspakete/beispiel-guetekriterien", "testdaten/chats/README.md",
        "testdaten/mail/README.md", "testdaten/portal/README.md", "testdaten/praesentation/README.md",
        "testdaten/sammlung/README.md", "testdaten/stundenplan/README.md"]
ENDUNGEN = {".md", ".html", ".js", ".css", ".svg", ".json", ".sh", ".ps1", ".cmd", ".txt", ".webmanifest"}

# Muster und die Dateien, in denen sie gelten (None: überall)
KNOPF = r"Ordner als Vault (?:ö|\$\{oe\})ffnen"
ERKLAERUNG = (r"Obsidian nennt (?:ihn|(?:den|deinen) Studien-Ordner) (?:„|\$\{an\})Vault(?:“|\$\{ab\})"
              r"|[„']Vault[“'] ist das Wort von Obsidian")
ERLAUBT = [
    (KNOPF, None),
    (ERKLAERUNG, None),
    # Der alte Satz: Er steht noch in der Startseite älterer Studien-Ordner.
    (r"„richte meinen Vault ein“", "skills/start/SKILL.md"),
    # Interne Namen und Adressen, die niemand liest
    (r"vault-vorlage", None),
    (r"obsidian://choose-vault", None),
    (r"testdaten/chats/vault|`vault/Import/Chats/`", None),
    (r"Test-VaultBekannt|Open-Vault|\$daten\.vaults\.|\{\"vaults\":", "install/windows-fenster.ps1"),
]


def dateien():
    for ort in map(Path, ORTE):
        if not ort.exists():
            sys.exit(f"{ort} gibt es nicht, bitte ORTE in dieser Prüfung anpassen.")
        for datei in [ort] if ort.is_file() else sorted(ort.rglob("*")):
            if datei.is_file() and datei.suffix.lower() in ENDUNGEN:
                yield datei


def main():
    fehler = []
    for datei in dateien():
        text = datei.read_text(encoding="utf-8")
        if re.search(KNOPF, text) and not re.search(ERKLAERUNG, text):
            fehler.append(f"{datei}: nennt „Ordner als Vault öffnen“, erklärt das Wort aber nicht.")
        for nr, zeile in enumerate(text.splitlines(), start=1):
            rest = zeile
            for muster, nur in ERLAUBT:
                if nur is None or datei.as_posix().endswith(nur):
                    rest = re.sub(muster, "", rest)
            for treffer in re.finditer(r"vault|tresor", rest, re.I):
                stelle = rest[max(0, treffer.start() - 30):treffer.end() + 30].strip()
                fehler.append(f"{datei}:{nr}: … {stelle} …")
    if fehler:
        print("\n".join(fehler))
        sys.exit("Studierende lesen „Studien-Ordner“ statt „Vault“. Ausnahmen stehen in ERLAUBT.")
    print("In Ordnung: „Vault“ steht nur, wo Obsidian selbst so heißt.")


if __name__ == "__main__":
    # Unter Windows schreibt Python sonst in der Codepage der Konsole.
    for strom in (sys.stdout, sys.stderr):
        strom.reconfigure(encoding="utf-8", errors="replace")
    main()

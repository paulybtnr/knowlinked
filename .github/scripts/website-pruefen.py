#!/usr/bin/env python3
"""Prüft die Landingpage in website/.

Die Seite darf nichts von fremden Servern laden, keine Cookies und keinen
Speicher im Browser nutzen und nur auf bekannte Adressen verlinken. Die Zeilen
fürs Terminal müssen denen in install/README.md gleichen.

Aufruf aus dem Wurzelordner des Projekts: python3 .github/scripts/website-pruefen.py
"""
import re
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlparse

ORDNER = Path("website")
ERLAUBTE_ZIELE = {"github.com", "btwob.solutions"}
# Adresse der Seite, steht im Kopf als <link rel="canonical">
HAUPTADRESSE = "https://knowlinked.de/"
# Attribute, über die der Browser von selbst etwas lädt oder abschickt
LADEN = {
    ("script", "src"), ("link", "href"), ("img", "src"), ("img", "srcset"),
    ("source", "src"), ("source", "srcset"), ("iframe", "src"), ("video", "src"),
    ("video", "poster"), ("audio", "src"), ("object", "data"), ("embed", "src"),
    ("form", "action"), ("track", "src"), ("use", "href"),
}
OHNE_ENDE = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link",
             "meta", "source", "track", "wbr"}

fehler = []


def melde(text):
    fehler.append(text)


class Seite(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.offen = []          # Stapel der offenen Elemente: (Name, Klassen)
        self.stand = None
        self.sprache = None
        self.csp = None
        self.kanonisch = []
        self.text = []
        self.im_script = False
        self.zeilen_ids = set()
        self.text_aussen = []    # Text außerhalb von .nur-offen

    def handle_starttag(self, name, attribute):
        a = dict(attribute)
        klassen = (a.get("class") or "").split()
        zeile = self.getpos()[0]
        if name == "html":
            self.stand = a.get("data-stand")
            self.sprache = a.get("lang")
        if name == "meta" and (a.get("http-equiv") or "").lower() == "content-security-policy":
            self.csp = a.get("content") or ""
        if name == "style":
            melde(f"Zeile {zeile}: <style> im Dokument, CSS gehört in stil.css")
        if "style" in a:
            melde(f"Zeile {zeile}: style-Attribut an <{name}>, die Content-Security-Policy sperrt es")
        for attr in a:
            if attr.startswith("on"):
                melde(f"Zeile {zeile}: Ereignis-Attribut {attr} an <{name}>")
        if name == "script":
            self.im_script = True
            if not a.get("src"):
                melde(f"Zeile {zeile}: <script> ohne src, Skripte gehören in eigene Dateien")
        # rel="canonical" nennt nur die Adresse der Seite, der Browser lädt dort nichts.
        kanonisch = name == "link" and (a.get("rel") or "").lower() == "canonical"
        if kanonisch:
            self.kanonisch.append(a.get("href"))
        for attr, wert in a.items():
            if (name, attr) in LADEN and wert is not None and not kanonisch:
                if re.match(r"^\s*([a-zA-Z][a-zA-Z0-9+.-]*:|//)", wert):
                    melde(f"Zeile {zeile}: <{name} {attr}> lädt von außerhalb: {wert}")
                elif attr in ("src", "href") and not (ORDNER / wert.split("?")[0].split("#")[0]).is_file():
                    melde(f"Zeile {zeile}: <{name} {attr}> zeigt auf eine Datei, die fehlt: {wert}")
        if name == "a":
            ziel = a.get("href") or ""
            if not ziel.startswith("#"):
                teile = urlparse(ziel)
                if teile.scheme != "https":
                    melde(f"Zeile {zeile}: Link ohne https: {ziel}")
                elif teile.hostname not in ERLAUBTE_ZIELE:
                    melde(f"Zeile {zeile}: Link auf eine Adresse, die nicht auf der Liste steht: {ziel}")
                elif teile.hostname == "github.com":
                    umgebung = [k for _, ks in self.offen for k in ks] + klassen
                    if "nur-offen" not in umgebung:
                        melde(f"Zeile {zeile}: Link auf GitHub außerhalb von .nur-offen: {ziel}")
        if a.get("id") in ("zeile-mac", "zeile-windows"):
            self.zeilen_ids.add(a["id"])
            umgebung = [k for _, ks in self.offen for k in ks] + klassen
            if "nur-offen" not in umgebung:
                melde(f"Zeile {zeile}: #{a['id']} steht außerhalb von .nur-offen")
        if name not in OHNE_ENDE:
            self.offen.append((name, klassen))

    def handle_endtag(self, name):
        if name == "script":
            self.im_script = False
        for i in range(len(self.offen) - 1, -1, -1):
            if self.offen[i][0] == name:
                del self.offen[i:]
                return
        melde(f"Zeile {self.getpos()[0]}: </{name}> ohne öffnendes Element")

    def handle_data(self, daten):
        if self.im_script and daten.strip():
            melde(f"Zeile {self.getpos()[0]}: Skript im Dokument")
        self.text.append(daten)
        if not any("nur-offen" in ks for _, ks in self.offen):
            self.text_aussen.append(daten)


def main():
    index = ORDNER / "index.html"
    if not index.is_file():
        print("website/index.html fehlt")
        return 1
    html = index.read_text(encoding="utf-8")
    seite = Seite()
    seite.feed(html)
    seite.close()
    if seite.offen:
        melde("Nicht geschlossene Elemente: " + ", ".join(n for n, _ in seite.offen))

    if seite.sprache != "de":
        melde('<html> braucht lang="de"')
    if seite.stand not in ("bald", "offen"):
        melde('<html> braucht data-stand="bald" oder data-stand="offen"')
    if seite.kanonisch != [HAUPTADRESSE]:
        melde(f'Im Kopf fehlt genau ein <link rel="canonical" href="{HAUPTADRESSE}">')
    if seite.csp is None:
        melde("Content-Security-Policy fehlt im Kopf")
    else:
        for teil in ("default-src 'none'", "script-src 'self'", "style-src 'self'"):
            if teil not in seite.csp:
                melde(f"Content-Security-Policy ohne {teil}")
        if "unsafe" in seite.csp or "http" in seite.csp or "*" in seite.csp:
            melde("Content-Security-Policy ist aufgeweicht")

    # Die Zeilen fürs Terminal stehen genau so in der Anleitung
    text = "".join(seite.text)
    anleitung = Path("install/README.md").read_text(encoding="utf-8")
    zeilen = [z.strip() for z in anleitung.splitlines()
              if z.startswith("curl -fsSL ") or z.startswith("irm ")]
    if len(zeilen) != 2:
        melde(f"install/README.md: zwei Zeilen fürs Terminal erwartet, gefunden: {len(zeilen)}")
    if seite.zeilen_ids != {"zeile-mac", "zeile-windows"}:
        melde("index.html braucht die Elemente #zeile-mac und #zeile-windows")
    if "raw.githubusercontent.com" in "".join(seite.text_aussen):
        melde("Eine Zeile fürs Terminal steht außerhalb von .nur-offen")
    stil = (ORDNER / "stil.css").read_text(encoding="utf-8")
    if not re.search(r'\[data-stand="bald"\]\s+\.nur-offen\s*,\s*\[data-stand="offen"\]\s+\.nur-bald\s*\{\s*display:\s*none\s*!important;?\s*\}', stil):
        melde("stil.css: die Regel für den Schalter data-stand fehlt oder ist verändert")
    for zeile in zeilen:
        if zeile not in text:
            melde(f"index.html nennt die Zeile aus install/README.md nicht wörtlich: {zeile}")

    for datei in sorted(ORDNER.rglob("*")):
        if not datei.is_file():
            continue
        if datei.suffix not in (".html", ".css", ".js", ".svg", ".md", ".txt", ".json", ".webmanifest"):
            melde(f"{datei}: Dateiart nicht vorgesehen")
            continue
        inhalt = datei.read_text(encoding="utf-8")
        if re.search("think" + "ahead", inhalt, re.IGNORECASE):
            melde(f"{datei}: alter Name im Text")
        if " · " in inhalt:
            melde(f"{datei}: Trenner mit Mittelpunkt, bitte anders gliedern")
        if datei.suffix in (".css", ".js"):
            if re.search(r"https?:|(?<![:/])//[a-z0-9-]+\.[a-z]", inhalt, re.IGNORECASE):
                melde(f"{datei}: Adresse im Code")
            if re.search(r"@import|url\(", inhalt) and datei.suffix == ".css":
                melde(f"{datei}: @import oder url(), nichts nachladen")
        if datei.suffix == ".js":
            for wort in ("document.cookie", "localStorage", "sessionStorage", "indexedDB",
                         "fetch(", "XMLHttpRequest", "sendBeacon", "WebSocket",
                         "EventSource", "eval(", "import("):
                if wort in inhalt:
                    melde(f"{datei}: {wort} ist auf dieser Seite nicht vorgesehen")
        if datei.suffix == ".svg" and re.search(r"<script|href=|https?:(?!//www\.w3\.org/2000/svg)", inhalt):
            melde(f"{datei}: Skript oder Verweis im Bild")

    if fehler:
        print("Die Prüfung der Website hat etwas gefunden:")
        for eintrag in fehler:
            print(" -", eintrag)
        return 1
    print(f"Website in Ordnung (Stand: {seite.stand}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())

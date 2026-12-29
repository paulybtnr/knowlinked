#!/usr/bin/env python3
"""Prüft die Landingpage, die Fehlerseite und die Rechtsseiten in website/.

Die Seiten dürfen nichts von fremden Servern laden, keine Cookies und keinen
Speicher im Browser nutzen und nur auf bekannte Adressen verlinken. Bilder
im PNG- oder ICO-Format und Schriften im WOFF2-Format werden nicht als Text
gelesen, nur ihr Dateikopf, ihre Maße oder ihre Größe geprüft. url() im CSS
darf nur auf Dateien in website/ zeigen. Die Zeilen fürs Terminal müssen
denen in install/README.md gleichen, ebenso die Adresse der Datei zum
Doppelklicken hinter dem Knopf im Reiter Windows. Der Knopf und sein Hinweis
(#geladen) stehen zusammen im Block #laden-windows. Schriftgröße, Abstand und Radius kommen
in stil.css nur aus den Variablen der Skalen (DESIGN.md), und die Zone des
Graphen passt zu Textspalte und Rahmen.

Die Fehlerseite (404.html) liefert der Webserver unter jeder Adresse aus, die
es nicht gibt. Deshalb gelten für sie zusätzliche Regeln: noindex, kein
rel="canonical", alle Pfade ab der Wurzel, ein Link zur Startseite.

Impressum und Datenschutz (impressum.html, datenschutz.html) sind eigene
Seiten mit denselben Regeln. Jede Seite verlinkt beide im Fuß, Links auf
Seiten in website/ müssen auf eine Datei zeigen, die es gibt.

Die Anleitungen fürs Portal (portal.html) und fürs Tablet (tablet.html) brauchen
zu jedem Schritt eine Zeichnung und die Marke, in welchem Programm oder an
welchem Gerät man ist. Jeder Link aus der Vorlage und den
Befehlen auf eine Seite von knowlinked.de trifft eine Datei und eine Sprungmarke,
die es gibt, und die Adresse der Erweiterung ist überall dieselbe (pruefe_anleitung).

„So geht’s mit Claude“ (so-gehts.html) zeigt acht Situationen, je mit einem Satz
zum Kopieren. Befehle und ihre Sätze gibt es in der Vorlage, die Liste am Ende
nennt jeden Befehl genau einmal, und die Beispiel-Chats sagen, dass sie
ausgedacht sind (pruefe_lagen).

Die Startseite ist ein Pfad aus Stationen: Reihenfolge, Punkte und „Weiter“
gehören zusammen (pruefe_pfad). Die Übung (#ueben, ueben.js) zeigt dieselbe
Datei und denselben Knopf wie die Einrichtung und lädt nichts (pruefe_uebung).

Die Station „Was geht“ nennt nur Befehle, die es in vault-vorlage/ gibt
(pruefe_was_geht). Die Szenen der Stationen „Fragen“ und „Lernen“
(vorfuehrung.js) zeigen nur, was die Vorlage wirklich tut: Die Befehle gibt
es, Namen von Seiten folgen ihren Regeln, und der Beleg von /frage und das
Ergebnis von /lernen haben die Form, die die Befehle vorschreiben
(pruefe_vorfuehrung). Ob die Sätze inhaltlich stimmen, liest ein Mensch gegen
die Befehle; das prüft hier nichts.

Die Vorführung neben dem Knopf für Windows (#ablauf, ablauf.js) zeigt den
echten Dateinamen und die echte Beschriftung des Knopfs, ohne Namen von
Anbietern im Bild. Die Untertitel sind kurz, der Sprechtext passt in seine
Zeit, Tondateien gibt es für alle Schritte oder für keinen, und jeder Klick trifft, was gemeint ist (pruefe_ablauf).

Aufruf aus dem Wurzelordner des Projekts: python3 .github/scripts/website-pruefen.py
"""
import json
import re
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlparse

ORDNER = Path("website")
# Adressen, auf die Links zeigen dürfen. docs.github.com und das Landesamt
# nennt die Datenschutzerklärung, Google die Anleitung fürs Portal (Chrome und
# die Erweiterung), Dropbox die Anleitung fürs Tablet.
ERLAUBTE_ZIELE = {"github.com", "docs.github.com", "www.lda.bayern.de",
                  "www.google.com", "chromewebstore.google.com", "www.dropbox.com"}
# Adresse der Seite, steht im Kopf von index.html als <link rel="canonical">
HAUPTADRESSE = "https://knowlinked.de/"
STARTSEITE = "index.html"
FEHLERSEITE = "404.html"
RECHTSSEITEN = ("impressum.html", "datenschutz.html")
ANLEITUNG = "portal.html"
TABLETSEITE = "tablet.html"
# Anleitungen mit Bildern: Reihen von Schritten mit ihrer Anzahl, weitere
# Sprungmarken, das Wort für die Meldung und die Orte über einem Schritt.
# Studien-Ordner verlinken die Marken, sie bleiben deshalb gleich.
ANLEITUNGEN = {
    ANLEITUNG: ({"schritt": 7}, (), "in welchem Programm",
                {"Google Chrome": "in Google Chrome", "Claude-App": "in der Claude-App"}),
    TABLETSEITE: ({"mitschriften": 3, "schritt": 7}, ("mitschriften", "verbinden", "alltag"),
                  "an welchem Gerät", {"Laptop": "am Laptop", "Tablet": "am Tablet"}),
}
LAGENSEITE = "so-gehts.html"
# Alle Seiten neben Startseite und Fehlerseite
WEITERE_SEITEN = (*RECHTSSEITEN, *ANLEITUNGEN, LAGENSEITE)
# Attribute, über die der Browser von selbst etwas lädt oder abschickt
LADEN = {
    ("script", "src"), ("link", "href"), ("img", "src"), ("img", "srcset"),
    ("source", "src"), ("source", "srcset"), ("iframe", "src"), ("video", "src"),
    ("video", "poster"), ("audio", "src"), ("object", "data"), ("embed", "src"),
    ("form", "action"), ("track", "src"), ("use", "href"),
}
# Dateien, die keine Textdateien sind: Endung und die ersten Bytes der Datei
BINAER = {".png": b"\x89PNG\r\n\x1a\n", ".ico": b"\x00\x00\x01\x00", ".woff2": b"wOF2",
          # mit Angaben am Anfang (ID3) oder gleich mit dem ersten Tonblock
          ".mp3": (b"ID3", b"\xff\xfb", b"\xff\xf3", b"\xff\xf2")}
# Höchstgröße in Bytes. Eine Schrift ist ein Schnitt mit Latin-Zeichen, rund
# 12 KB; was deutlich größer ist, hat zu viele Zeichen oder Schnitte.
# Eine Aufnahme von zehn Sekunden hat bei 96 kbit/s rund 120 KB.
GROESSE = {".woff2": 20 * 1024, ".mp3": 150 * 1024}
# Feste Maße einzelner Bilder (Breite, Höhe)
MASSE = {"apple-touch-icon.png": (180, 180), "link-vorschau.png": (1200, 630)}
OHNE_ENDE = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link",
             "meta", "source", "track", "wbr"}

fehler = []


def melde(text):
    fehler.append(text)


class Seite(HTMLParser):
    def __init__(self, name):
        super().__init__(convert_charrefs=True)
        self.name = name
        self.fehlerseite = name == FEHLERSEITE
        self.robots = []
        self.zur_startseite = False
        self.offen = []          # Stapel der offenen Elemente: (Name, Klassen)
        self.stand = None
        self.sprache = None
        self.csp = None
        self.kanonisch = []
        self.vorschaubild = []
        self.text = []
        self.im_script = False
        self.zeilen_ids = set()
        self.text_aussen = []    # Text außerhalb von .nur-offen
        self.seitenlinks = set() # Links auf Seiten in website/, ohne / am Anfang
        self.fusslinks = set()   # davon die im <footer>, außerhalb von .nur-offen
        self.feld_windows = None # Tiefe des Stapels, solange #feld-windows offen ist
        self.knopf_windows = []  # Ziele der Knöpfe (a.knopf) in #feld-windows
        self.laden_windows = None # Tiefe des Stapels, solange #laden-windows offen ist
        self.knopf_im_block = [] # davon die im Block #laden-windows
        self.geladen_im_block = False # der Hinweis #geladen steht im selben Block

    def handle_starttag(self, name, attribute):
        a = dict(attribute)
        klassen = (a.get("class") or "").split()
        zeile = f"{self.name}, Zeile {self.getpos()[0]}"
        if name == "html":
            self.stand = a.get("data-stand")
            self.sprache = a.get("lang")
        if name == "meta" and (a.get("http-equiv") or "").lower() == "content-security-policy":
            self.csp = a.get("content") or ""
        if name == "meta" and (a.get("property") or "").lower() == "og:image":
            self.vorschaubild.append(a.get("content") or "")
        if name == "meta" and (a.get("name") or "").lower() == "robots":
            self.robots.append((a.get("content") or "").lower())
        if name == "style":
            melde(f"{zeile}: <style> im Dokument, CSS gehört in stil.css")
        if "style" in a:
            melde(f"{zeile}: style-Attribut an <{name}>, die Content-Security-Policy sperrt es")
        for attr in a:
            if attr.startswith("on"):
                melde(f"{zeile}: Ereignis-Attribut {attr} an <{name}>")
        if name == "script":
            self.im_script = True
            if not a.get("src"):
                melde(f"{zeile}: <script> ohne src, Skripte gehören in eigene Dateien")
        # rel="canonical" nennt nur die Adresse der Seite, der Browser lädt dort nichts.
        kanonisch = name == "link" and (a.get("rel") or "").lower() == "canonical"
        if kanonisch:
            self.kanonisch.append(a.get("href"))
        for attr, wert in a.items():
            if (name, attr) in LADEN and wert is not None and not kanonisch:
                if re.match(r"^\s*([a-zA-Z][a-zA-Z0-9+.-]*:|//)", wert):
                    melde(f"{zeile}: <{name} {attr}> lädt von außerhalb: {wert}")
                elif self.fehlerseite and not wert.startswith("/"):
                    melde(f"{zeile}: <{name} {attr}> braucht auf der Fehlerseite einen Pfad ab der Wurzel (/{wert}), "
                          "sonst lädt die Datei unter tiefen Adressen nicht")
                elif attr in ("src", "href") and not (ORDNER / wert.split("?")[0].split("#")[0].lstrip("/" if self.fehlerseite else "")).is_file():
                    melde(f"{zeile}: <{name} {attr}> zeigt auf eine Datei, die fehlt: {wert}")
                elif attr == "srcset":
                    # Jeder Eintrag einzeln: Adresse, Pfad ab der Wurzel, Datei vorhanden
                    for teil in wert.split(","):
                        pfad = teil.strip().split(" ")[0]
                        if not pfad:
                            continue
                        if re.match(r"^\s*([a-zA-Z][a-zA-Z0-9+.-]*:|//)", pfad):
                            melde(f"{zeile}: <{name} srcset> lädt von außerhalb: {pfad}")
                        elif self.fehlerseite and not pfad.startswith("/"):
                            melde(f"{zeile}: <{name} srcset> braucht auf der Fehlerseite einen Pfad ab der Wurzel (/{pfad})")
                        elif not (ORDNER / pfad.lstrip("/" if self.fehlerseite else "")).is_file():
                            melde(f"{zeile}: <{name} srcset> zeigt auf eine Datei, die fehlt: {pfad}")
        if a.get("id") == "feld-windows":
            self.feld_windows = len(self.offen)
        if a.get("id") == "laden-windows" and self.feld_windows is not None:
            self.laden_windows = len(self.offen)
        if a.get("id") == "geladen" and self.laden_windows is not None:
            self.geladen_im_block = True
        if name == "a":
            ziel = a.get("href") or ""
            if self.feld_windows is not None and "knopf" in klassen:
                self.knopf_windows.append(ziel)
                if self.laden_windows is not None:
                    self.knopf_im_block.append(ziel)
            if ziel == "/":
                self.zur_startseite = True
            teile = urlparse(ziel)
            if ziel.startswith("#"):
                pass
            elif not teile.scheme and not teile.netloc:
                # Link auf eine Seite in website/. "/" ist die Startseite. Die
                # Fehlerseite erscheint unter beliebigen Adressen und braucht
                # deshalb Pfade ab der Wurzel.
                pfad = teile.path
                datei = (ORDNER / pfad.lstrip("/")).resolve()
                if self.fehlerseite and not pfad.startswith("/"):
                    melde(f"{zeile}: Link auf der Fehlerseite braucht einen Pfad ab der Wurzel (/{pfad})")
                elif pfad != "/" and not (datei.is_relative_to(ORDNER.resolve()) and datei.is_file()):
                    melde(f"{zeile}: Link auf eine Seite, die es in website/ nicht gibt: {ziel}")
                self.seitenlinks.add(pfad.lstrip("/") or STARTSEITE)
                umgebung = [k for _, ks in self.offen for k in ks] + klassen
                if any(n == "footer" for n, _ in self.offen) and "nur-offen" not in umgebung:
                    self.fusslinks.add(pfad.lstrip("/") or STARTSEITE)
            else:
                if teile.scheme != "https":
                    melde(f"{zeile}: Link ohne https: {ziel}")
                elif teile.hostname not in ERLAUBTE_ZIELE:
                    melde(f"{zeile}: Link auf eine Adresse, die nicht auf der Liste steht: {ziel}")
                elif teile.hostname == "github.com" and self.fehlerseite:
                    melde(f"{zeile}: Link auf GitHub auf der Fehlerseite, sie hat keinen Schalter data-stand: {ziel}")
                elif teile.hostname == "github.com":
                    umgebung = [k for _, ks in self.offen for k in ks] + klassen
                    if "nur-offen" not in umgebung:
                        melde(f"{zeile}: Link auf GitHub außerhalb von .nur-offen: {ziel}")
        if a.get("id") in ("zeile-mac", "zeile-windows"):
            self.zeilen_ids.add(a["id"])
            umgebung = [k for _, ks in self.offen for k in ks] + klassen
            if "nur-offen" not in umgebung:
                melde(f"{zeile}: #{a['id']} steht außerhalb von .nur-offen")
        if name not in OHNE_ENDE:
            self.offen.append((name, klassen))

    def handle_endtag(self, name):
        if name == "script":
            self.im_script = False
        for i in range(len(self.offen) - 1, -1, -1):
            if self.offen[i][0] == name:
                del self.offen[i:]
                if self.feld_windows is not None and len(self.offen) <= self.feld_windows:
                    self.feld_windows = None
                if self.laden_windows is not None and len(self.offen) <= self.laden_windows:
                    self.laden_windows = None
                return
        melde(f"{self.name}, Zeile {self.getpos()[0]}: </{name}> ohne öffnendes Element")

    def handle_data(self, daten):
        if self.im_script and daten.strip():
            melde(f"{self.name}, Zeile {self.getpos()[0]}: Skript im Dokument")
        self.text.append(daten)
        if not any("nur-offen" in ks for _, ks in self.offen):
            self.text_aussen.append(daten)


def lies_seite(name):
    """Liest eine HTML-Datei aus website/ und prüft, was für jede Seite gilt."""
    seite = Seite(name)
    seite.feed((ORDNER / name).read_text(encoding="utf-8"))
    seite.close()
    if seite.offen:
        melde(f"{name}: nicht geschlossene Elemente: " + ", ".join(n for n, _ in seite.offen))
    if seite.sprache != "de":
        melde(f'{name}: <html> braucht lang="de"')
    if seite.csp is None:
        melde(f"{name}: Content-Security-Policy fehlt im Kopf")
    else:
        # Jede Direktive einzeln: genau diese, jede einmal, mit genau einer Quelle.
        # Doppelte zählen nicht, denn der Browser wertet nur die erste.
        soll = {"default-src": "'none'", "script-src": "'self'", "style-src": "'self'",
                "img-src": "'self'", "font-src": "'self'", "base-uri": "'none'", "form-action": "'none'"}
        if name == STARTSEITE:   # die Tonspur der Vorführung, nur aus website/
            soll["media-src"] = "'self'"
        direktiven = {}
        for teil in seite.csp.split(";"):
            woerter = teil.split()
            if not woerter:
                continue
            direktive = woerter[0].lower()
            if direktive in direktiven:
                melde(f"{name}: Content-Security-Policy nennt {direktive} doppelt")
            elif direktive not in soll:
                melde(f"{name}: Content-Security-Policy mit {direktive}, die Prüfung kennt nur {', '.join(soll)}")
            direktiven.setdefault(direktive, woerter[1:])
        for direktive, quelle in soll.items():
            if direktiven.get(direktive) != [quelle]:
                melde(f"{name}: Content-Security-Policy braucht genau {direktive} {quelle}")
        if "unsafe" in seite.csp or "http" in seite.csp or "*" in seite.csp:
            melde(f"{name}: Content-Security-Policy ist aufgeweicht")
    return seite


URL_IM_CSS = re.compile(r"""url\(\s*(['"]?)([^'"()]*)\1\s*\)""", re.IGNORECASE)


def pruefe_css(datei, inhalt):
    """@import ist verboten, url() nur mit relativem Pfad auf eine Datei in website/."""
    if re.search(r"@import", inhalt, re.IGNORECASE):
        melde(f"{datei}: @import, nichts nachladen")
    # Mit einem Escape ließe sich url( tarnen, etwa als \75 rl(
    if "\\" in inhalt:
        melde(f"{datei}: Backslash im CSS, Escapes sind nicht vorgesehen")
    # Auch ohne url() lädt CSS Dateien, etwa über image-set("…") oder src("…")
    if re.search(r"image-set\(|\bsrc\(", inhalt, re.IGNORECASE):
        melde(f"{datei}: image-set() oder src(), Dateien nur über url()")
    # Protokoll-relative Adressen (//host, //1.2.3.4) außerhalb von Kommentaren
    if "//" in re.sub(r"/\*.*?\*/", "", inhalt, flags=re.DOTALL):
        melde(f"{datei}: // im CSS außerhalb eines Kommentars")
    treffer = URL_IM_CSS.findall(inhalt)
    # Jedes url( muss in der erwarteten Form stehen, sonst prüft hier nichts mit
    if len(treffer) != len(re.findall(r"url\(", inhalt, re.IGNORECASE)):
        melde(f"{datei}: url() in einer Form, die die Prüfung nicht kennt")
    ordner = ORDNER.resolve()
    for _, pfad in treffer:
        pfad = pfad.strip()
        if not pfad or re.match(r"^([a-zA-Z][a-zA-Z0-9+.-]*:|/)", pfad) or ".." in pfad:
            melde(f"{datei}: url() nur mit Pfad im eigenen Ordner, ohne Adresse, / oder ..: {pfad}")
            continue
        ziel = (datei.parent / pfad).resolve()
        if not ziel.is_relative_to(ordner) or not ziel.is_file():
            melde(f"{datei}: url() zeigt auf eine Datei, die es in website/ nicht gibt: {pfad}")


# Eigenschaften, deren Werte aus den Skalen in stil.css kommen (DESIGN.md)
SKALEN_EIGENSCHAFTEN = re.compile(
    r"^(font|font-size|border(-[a-z]+)*-radius|gap|row-gap|column-gap|scroll-padding(-[a-z]+)*"
    r"|margin(-[a-z]+)*|padding(-[a-z]+)*)$")
FESTER_WERT = re.compile(r"(?<![\w-])\d*\.?\d+(rem|em|px)\b")


def rem_wert(stil, name):
    """Alle Werte einer Variablen in rem, etwa --spalte: 46rem."""
    return [float(w) for w in re.findall(rf"{re.escape(name)}:\s*(-?\d*\.?\d+)rem\s*;", stil)]


def pruefe_skalen(stil):
    """Schriftgröße, Abstand und Radius nur über die Variablen der Skalen."""
    ohne_kommentare = re.sub(r"/\*.*?\*/", "", stil, flags=re.DOTALL)
    for eigenschaft, wert in re.findall(r"(?<![\w-])([a-z-]+)\s*:\s*([^;{}]+)(?=[;}])", ohne_kommentare):
        if not SKALEN_EIGENSCHAFTEN.match(eigenschaft):
            continue
        rest = re.sub(r"var\(--[a-z0-9-]+\)", "", wert)
        if FESTER_WERT.search(rest):
            melde(f"stil.css: {eigenschaft}: {wert.strip()}, bitte eine Variable der Skala nehmen (DESIGN.md)")
    # graph.js liest --graph-frei und --graph-versatz als Zahl, nicht als calc().
    # Sie hängen an Textspalte und Rahmen und werden hier nachgerechnet.
    spalte, rahmen = rem_wert(stil, "--spalte"), rem_wert(stil, "--rahmen")
    frei, versatz = rem_wert(stil, "--graph-frei"), rem_wert(stil, "--graph-versatz")
    if len(spalte) != 1 or len(rahmen) != 1:
        melde("stil.css: --spalte und --rahmen brauchen je genau einen Wert in rem")
        return
    if frei != [spalte[0] / 2 + 3.5]:
        melde(f"stil.css: --graph-frei muss --spalte / 2 + 3.5rem sein, also {spalte[0] / 2 + 3.5}rem")
    if sorted(versatz) != sorted([0.0, (spalte[0] - rahmen[0]) / 2]):
        melde(f"stil.css: --graph-versatz muss 0rem und breit (--spalte - --rahmen) / 2 sein, also {(spalte[0] - rahmen[0]) / 2}rem")


def pruefe_fehlerseite():
    if not (ORDNER / FEHLERSEITE).is_file():
        melde(f"website/{FEHLERSEITE} fehlt, der Webserver zeigt dann seine eigene Fehlerseite")
        return
    seite = lies_seite(FEHLERSEITE)
    # Die Seite erscheint unter beliebigen Adressen. Sie gehört in keinen
    # Suchindex und darf sich nicht als die Startseite ausgeben.
    if not any("noindex" in wert for wert in seite.robots):
        melde(f'{FEHLERSEITE}: <meta name="robots" content="noindex"> fehlt im Kopf')
    if seite.kanonisch:
        melde(f'{FEHLERSEITE}: <link rel="canonical"> gehört nicht auf die Fehlerseite')
    if not seite.zur_startseite:
        melde(f'{FEHLERSEITE}: ein Link zur Startseite fehlt (<a href="/">)')
    if seite.stand is not None:
        melde(f"{FEHLERSEITE}: data-stand gehört nur an die Startseite")
    if seite.zeilen_ids or "raw.githubusercontent.com" in "".join(seite.text):
        melde(f"{FEHLERSEITE}: Zeilen fürs Terminal gehören nur auf die Startseite")
    return seite


def pruefe_rechtsseiten():
    """Impressum, Datenschutz, Anleitung und „So geht’s“: eigene Seiten, kein Schalter, Weg zurück."""
    seiten = []
    for name in WEITERE_SEITEN:
        if not (ORDNER / name).is_file():
            melde(f"website/{name} fehlt")
            continue
        seite = lies_seite(name)
        seiten.append(seite)
        if seite.stand is not None:
            melde(f"{name}: data-stand gehört nur an die Startseite")
        if seite.zeilen_ids or "raw.githubusercontent.com" in "".join(seite.text):
            melde(f"{name}: Zeilen fürs Terminal gehören nur auf die Startseite")
        if STARTSEITE not in seite.seitenlinks:
            melde(f'{name}: ein Link zur Startseite fehlt (<a href="/">)')
    return seiten


def pruefe_fusslinks(seiten):
    """Jede Seite verlinkt Impressum und Datenschutz sichtbar im Fuß."""
    for seite in seiten:
        for ziel in RECHTSSEITEN:
            if ziel not in seite.fusslinks:
                melde(f"{seite.name}: Link auf {ziel} fehlt im Fuß (<footer>, nicht in .nur-offen)")


# Ein Untertitel hat höchstens so viele Wörter, der ganze Ablauf dauert
# höchstens so lange (Millisekunden)
WOERTER_JE_SATZ = 8
ABLAUF_HOECHSTENS = 30000


def pruefe_ablauf():
    """Die Vorführung neben dem Knopf zeigt die echte Datei und den echten Knopf, kurz und stimmig."""
    seite = (ORDNER / STARTSEITE).read_text(encoding="utf-8")
    # Code-Optik haben nur die zwei Zeilen zum Kopieren
    if len(re.findall(r"<pre\b", seite)) != 2:
        melde("index.html: <pre> gehört nur um die zwei Zeilen zum Kopieren, keine nachgestellte Ausgabe eines Terminals")
    skript = ORDNER / "ablauf.js"
    code = skript.read_text(encoding="utf-8") if skript.is_file() else ""
    block = re.search(r"/\* DATEN-ANFANG \*/\s*const DATEN = (\{.*\});\s*/\* DATEN-ENDE \*/", code, re.DOTALL)
    liste = re.search(r'<ol class="ablauf-film" id="ablauf">(.*?)</ol>', seite, re.DOTALL)
    if not block or not liste or '<script src="ablauf.js" defer></script>' not in seite:
        melde("Vorführung neben dem Knopf: ablauf.js mit dem Block DATEN, sein <script> und die Liste #ablauf in index.html gehören zusammen")
        return
    try:
        daten = json.loads(block.group(1))
    except ValueError as grund:
        melde(f"ablauf.js: der Block DATEN ist kein reines JSON ({grund})")
        return
    for kennung in re.findall(r"getElementById\('([^']+)'\)", code):
        if f'id="{kennung}"' not in seite:
            melde(f"ablauf.js sucht #{kennung}, das Element fehlt in index.html")
    if "prefers-reduced-motion: reduce" not in code:
        melde("ablauf.js: „Bewegung reduzieren“ wird nicht gelesen")
    for kennung in ("ablauf-zurueck", "ablauf-halt", "ablauf-vor"):
        if not re.search(rf'<button type="button"[^>]* id="{kennung}"[^>]* aria-label="[^"]+"', seite):
            melde(f"index.html: der Knopf #{kennung} fehlt oder hat keinen Namen (aria-label)")

    bilder = re.findall(r'<li>\s*<svg class="bild"([^>]*)>(.*?)</svg>\s*<p>([^<]*)</p>\s*</li>', liste.group(1), re.DOTALL)
    leiste = re.search(r'id="ablauf-leiste"[^>]*>(.*?)</div>', seite, re.DOTALL)
    schritte = daten["schritte"]
    striche = leiste.group(1).count("<span>") if leiste else 0
    if not len(schritte) == len(bilder) == liste.group(1).count("<li>") == striche:
        melde(f"Vorführung neben dem Knopf: {len(schritte)} Schritte in ablauf.js, {len(bilder)} Bilder mit Satz "
              f"und {striche} Striche in index.html, die Zahlen müssen gleich sein")
        return
    if sum(s["dauer"] for s in schritte) > ABLAUF_HOECHSTENS:
        melde(f"ablauf.js: der Ablauf dauert länger als {ABLAUF_HOECHSTENS // 1000} Sekunden")
    # Ton: je Schritt eine Datei mit festem Namen, alle oder keine. Der Knopf
    # ist in index.html versteckt, ablauf.js zeigt ihn erst mit allen Dateien.
    if not re.search(r'<button type="button"[^>]* id="ablauf-ton"[^>]* hidden>Mit Ton</button>', seite):
        melde("index.html: der Knopf „Mit Ton“ (#ablauf-ton) fehlt oder ist ohne ablauf.js zu sehen")
    toene = [s["ton"] for s in schritte]
    namen = [f"ton/ablauf-{i}.mp3" for i in range(1, len(schritte) + 1)]
    if any(toene) and toene != namen:
        melde(f"ablauf.js: \"ton\" steht bei allen Schritten auf null oder der Reihe nach auf {', '.join(namen)}")
    da = sorted(d.relative_to(ORDNER).as_posix() for d in ORDNER.rglob("*.mp3"))
    if da != sorted(t for t in toene if t):
        melde(f"website/: Tondateien und \"ton\" in ablauf.js passen nicht zusammen, gefunden: {', '.join(da) or 'keine'}")

    for nummer, (s, (attribute, inhalt, satz)) in enumerate(zip(schritte, bilder), 1):
        wo = f"Vorführung neben dem Knopf, Schritt {nummer}"
        if 'aria-hidden="true"' not in attribute:
            melde(f"{wo}: das Bild braucht aria-hidden, der Satz darunter sagt alles Nötige")
        if satz != s["text"]:
            melde(f"{wo}: Untertitel „{satz}“ und \"text\" in ablauf.js „{s['text']}“ sind verschieden")
        # Ruhig gesprochen sind es rund zweieinhalb Wörter in der Sekunde
        if len(s["sprechtext"].split()) / 2.5 > s["sprechzeit"] / 1000:
            melde(f"{wo}: der Sprechtext ist zu lang für {s['sprechzeit'] / 1000:g} Sekunden")
        if len(satz.split()) > WOERTER_JE_SATZ:
            melde(f"{wo}: der Untertitel hat mehr als {WOERTER_JE_SATZ} Wörter")
        worte = " ".join(re.findall(r"<text[^>]*>([^<]*)</text>", inhalt)).lower()
        for marke in (*MARKEN, "chrome", "firefox", "edge", "microsoft"):
            if marke in worte:
                melde(f"{wo}: das Bild nennt „{marke}“, Namen gehören in den Text")
        teile = {**s["teile"], **s["fuellt"]}
        if set(teile) != set(re.findall(r'data-teil="([^"]+)"', inhalt)):
            melde(f"{wo}: die Teile in ablauf.js und data-teil in index.html passen nicht zusammen")
        zeiten = [t for t, _, _ in s["maus"]]
        alle = [*zeiten, *s["klicks"], s["stand"], *(t for paar in teile.values() for t in paar if t is not None)]
        if zeiten != sorted(set(zeiten)) or zeiten[0] != 0 or min(alle) < 0 or max(alle) > s["dauer"]:
            melde(f"{wo}: eine Zeit liegt außerhalb des Schritts oder der Weg der Maus ist nicht der Reihe nach")
        # Der Zeiger steht beim Klick still, auf einem Knopf oder dem, was gemeint ist
        ziele = [tuple(map(float, z)) for z in re.findall(
            r'<(?:rect class="gemeint"|g class="taste"[^>]*><rect)[^>]*? x="([\d.]+)" y="([\d.]+)" width="([\d.]+)" height="([\d.]+)"', inhalt)]
        if not s["klicks"]:
            melde(f"{wo}: kein Klick")
        for k in s["klicks"]:
            davor = [m for m in s["maus"] if m[0] <= k][-1]
            danach = [m for m in s["maus"] if m[0] > k][:1]
            if danach and danach[0][1:] != davor[1:]:
                melde(f"{wo}: beim Klick nach {k} ms bewegt sich der Zeiger noch")
            if not any(x <= davor[1] <= x + b and y <= davor[2] <= y + h for x, y, b, h in ziele):
                melde(f"{wo}: der Klick nach {k} ms trifft keinen Knopf und keine Datei")

    knopf = re.search(r'<a class="knopf" href="[^"]*/([^"/]+\.cmd)">([^<]+)</a>', seite)
    if not knopf:
        melde("index.html: der Knopf mit der Datei zum Doppelklicken fehlt, die Vorführung lässt sich nicht vergleichen")
        return
    datei, beschriftung = knopf.groups()
    if f">{beschriftung}</text>" not in bilder[0][1] or f"„{beschriftung}“" not in bilder[0][2]:
        melde(f"Vorführung neben dem Knopf, Schritt 1: Bild und Satz nennen nicht den Knopf „{beschriftung}“")
    for nummer in (1, 2, 3):
        if f">{datei}</text>" not in bilder[nummer - 1][1]:
            melde(f"Vorführung neben dem Knopf, Schritt {nummer}: das Bild zeigt nicht die Datei {datei}")


VORLAGE = Path("vault-vorlage")
# Namen von Anbietern und ihren Produkten: die Vorführung bleibt neutral
MARKEN = ("claude", "anthropic", "chatgpt", "openai", "codex", "gemini", "copilot", "mistral")
# Eine Runde von /lernen hat fünf Fragen; schwach ist ein Thema unter dieser Quote
FRAGEN_JE_RUNDE = 5
SCHWACH_UNTER = 0.7


# Stationen mit einer Szene aus vorfuehrung.js und das Element, in dem sie steht
SZENEN = {"fragen": "vf-frage", "lernen": "vf-lernen"}
# So lange darf es dauern, bis ein getippter Befehl sein Ergebnis zeigt
ERGEBNIS_NACH = 3000


class Vorfuehrung(HTMLParser):
    """Liest aus index.html, was die zwei Szenen zeigen: Abschnitte, ids, Text, Fußnoten."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.abschnitte = []     # ids der <section> in ihrer Reihenfolge
        self.ids = {}            # id -> Attribute des Elements
        self.offen = []          # Stapel: (Name, id, Klassen)
        self.text = []           # Text in den Stationen der Szenen
        self.fussnoten = {}      # id der Station -> Text ihrer Fußnote

    def im_abschnitt(self):
        """Die id der Station mit einer Szene, in der wir gerade sind."""
        return next((i for n, i, _ in self.offen if n == "section" and i in SZENEN), None)

    def handle_starttag(self, name, attribute):
        a = dict(attribute)
        klassen = (a.get("class") or "").split()
        if a.get("id"):
            self.ids[a["id"]] = a
        if name == "section":
            self.abschnitte.append(a.get("id"))
        if name not in OHNE_ENDE:
            self.offen.append((name, a.get("id"), klassen))

    def handle_endtag(self, name):
        for i in range(len(self.offen) - 1, -1, -1):
            if self.offen[i][0] == name:
                del self.offen[i:]
                return

    def handle_data(self, daten):
        if not self.im_abschnitt():
            return
        self.text.append(daten)
        if any("fussnote" in ks for _, _, ks in self.offen):
            station = self.im_abschnitt()
            self.fussnoten[station] = self.fussnoten.get(station, "") + daten


# Die Stationen des Pfads in ihrer Reihenfolge. Auf #einrichten zeigt der Link,
# den man sich vom Handy an den Laptop schickt; der Name bleibt.
STATIONEN = ["start", "warum", "ablegen", "was-geht", "fragen", "lernen",
             "brauchst", "ueben", "einrichten", "loslegen"]
NACH_DEM_PFAD = "nachlesen"


def pruefe_pfad(stil):
    """Stationen, Punkte und „Weiter“ nennen dasselbe in derselben Reihenfolge."""
    seite = (ORDNER / STARTSEITE).read_text(encoding="utf-8")
    stationen = re.findall(r'<section id="([^"]+)" class="station\b', seite)
    if stationen != STATIONEN:
        melde(f"index.html: die Stationen sind {', '.join(stationen)}, vorgesehen sind {', '.join(STATIONEN)}")
        return
    if f'<section id="{NACH_DEM_PFAD}"' not in seite:
        melde(f"index.html: der Abschnitt #{NACH_DEM_PFAD} nach dem Pfad fehlt")
    pfad = re.search(r'<nav class="pfad" id="pfad" aria-label="[^"]+">(.*?)</nav>', seite, re.DOTALL)
    punkte = re.findall(r'<a href="#([^"]+)"><span>([^<]+)</span></a>', pfad.group(1)) if pfad else []
    if [p for p, _ in punkte] != STATIONEN:
        melde("index.html: der Pfad (#pfad) hat nicht genau einen Punkt mit Namen je Station")
        return
    namen = dict(punkte) | {NACH_DEM_PFAD: "Nachlesen"}
    folge = STATIONEN + [NACH_DEM_PFAD]
    abschnitte = re.split(r'(?=<section id=")', seite)[1:]
    for k, station in enumerate(STATIONEN):
        weiter = re.findall(r'<p class="weiter"><a class="knopf leer" href="#([^"]+)">Weiter: ([^<]+)</a></p>', abschnitte[k])
        if weiter != [(folge[k + 1], namen[folge[k + 1]])]:
            melde(f"index.html: die Station #{station} braucht genau einen Knopf „Weiter: {namen[folge[k + 1]]}“ auf #{folge[k + 1]}")
        if not re.search(rf'aria-labelledby="{station}-titel"', abschnitte[k]) or f'id="{station}-titel"' not in abschnitte[k]:
            melde(f"index.html: die Station #{station} braucht eine Überschrift #{station}-titel und aria-labelledby")
    code = (ORDNER / "pfad.js").read_text(encoding="utf-8")
    # „Zurück“ verlässt die Seite, das Rad der Maus bleibt beim Browser
    for wort in ("pushState", "passive: false", "'touchmove'"):
        if wort in code:
            melde(f"pfad.js: {wort} ist nicht vorgesehen, das Scrollen und der Verlauf gehören dem Browser")
    if "prefers-reduced-motion: reduce" not in code:
        melde("pfad.js: „Bewegung reduzieren“ wird nicht gelesen")
    if not re.search(r"@media \(pointer: coarse\) \{\s*\.startseite\.rastet:not\(\.faehrt\) \{ scroll-snap-type: y mandatory; \}\s*\}", stil) \
            or stil.count("scroll-snap-type") != 1:
        melde("stil.css: eingerastet wird nur mit dem Finger, nur mit .rastet am Dokument und nicht, solange „Weiter“ fährt (.faehrt)")
    # Sonst springt Safari auf dem iPhone nach „Weiter“ zurück (BUG-003)
    if "classList.add('faehrt')" not in code or "classList.remove('faehrt')" not in code:
        melde("pfad.js: „Weiter“ schaltet das Einrasten nicht mit .faehrt aus und wieder an")
    # Am Handy steht die Übergabe an den Laptop, mit einem Weg zum Knopf
    for kennung in ("link-schicken", "link-meldung", "doch-laptop"):
        if f'id="{kennung}"' not in abschnitte[STATIONEN.index("einrichten")]:
            melde(f"index.html: bei #einrichten fehlt #{kennung}")


def pruefe_uebung():
    """Die Übung zeigt dieselben Klicks wie die Einrichtung und lädt nichts."""
    seite = (ORDNER / STARTSEITE).read_text(encoding="utf-8")
    abschnitt = re.search(r'<section id="ueben".*?</section>', seite, re.DOTALL)
    knopf = re.search(r'<a class="knopf" href="[^"]*/([^"/]+\.cmd)">([^<]+)</a>', seite)
    if not abschnitt or not knopf:
        melde("index.html: die Übung (#ueben) oder der echte Knopf für Windows fehlt")
        return
    text = abschnitt.group(0)
    if "Nur eine Übung, hier wird nichts geladen." not in text:
        melde("index.html: die Übung sagt nicht, dass sie eine ist und nichts lädt")
    if [z for z in re.findall(r'href="([^"]*)"', text) if not z.startswith("#")]:
        melde("index.html: in der Übung steht ein Link nach draußen")
    staende = re.findall(r'<div class="ueb-stand" data-uebung="([^"]+)" data-satz="([^"]+)"[^>]*>(.*?)(?=<div class="ueb-stand"|\Z)', text, re.DOTALL)
    for geraet in ("windows", "mac"):
        reihe = [(satz, inhalt) for g, satz, inhalt in staende if g == geraet]
        if len(reihe) != 5:
            melde(f"index.html: die Übung für {geraet} hat {len(reihe)} Stände, es sind vier Schritte und der Schluss")
            continue
        for n, (satz, inhalt) in enumerate(reihe, 1):
            richtig = inhalt.count("data-weiter")
            if n < 5 and (richtig != 1 or not satz.startswith(f"Schritt {n} von 4: ")):
                melde(f"index.html: Übung für {geraet}, Stand {n}: genau ein richtiger Knopf und ein Satz mit „Schritt {n} von 4“")
            if n == 5 and richtig:
                melde(f"index.html: Übung für {geraet}: am Schluss gibt es nichts mehr zu klicken")
    windows = [inhalt for g, _, inhalt in staende if g == "windows"]
    datei, beschriftung = knopf.groups()
    for n, wort in enumerate((f">{beschriftung}</button>", f"{datei}</button>", ">Ausführen</button>", ">Jetzt einrichten</button>")):
        if len(windows) == 5 and wort not in windows[n]:
            melde(f"index.html: Übung für Windows, Schritt {n + 1}: der Knopf „{wort[1:-9] if wort[0] == '>' else datei}“ fehlt")
    if any("<" + t in text for t in ("form", "input", "a class=\"knopf\" href=\"http")):
        melde("index.html: die Übung hat ein Formular oder lädt etwas")


def pruefe_was_geht():
    """Jeder Befehl bei „Was geht“ gehört zur Vorlage und steht nur einmal da."""
    seite = (ORDNER / STARTSEITE).read_text(encoding="utf-8")
    liste = re.search(r'<section id="was-geht".*?<ul class="geht">(.*?)</ul>', seite, re.DOTALL)
    if not liste:
        melde("index.html: die Liste (.geht) der Station #was-geht fehlt")
        return
    genannt = re.findall(r'<span class="geht-befehl">([^<]*)</span>', liste.group(1))
    if not genannt or len(set(genannt)) != len(genannt):
        melde("index.html: bei „Was geht“ steht kein Befehl oder einer doppelt")
    for befehl in genannt:
        if not re.fullmatch(r"/[a-z]+", befehl) or not (VORLAGE / ".claude/skills" / befehl[1:] / "SKILL.md").is_file():
            melde(f"index.html: „Was geht“ nennt „{befehl}“, den Befehl gibt es in vault-vorlage/.claude/skills/ nicht")


def pruefe_seitenname(name):
    """Dateinamen im Wiki haben keine Umlaute und keine Sonderzeichen."""
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9 -]*", name):
        melde(f"vorfuehrung.js: der Seitenname „{name}“ hat Umlaute oder Sonderzeichen, die Vorlage schreibt ohne")


def pruefe_vorfuehrung():
    """Die Vorführung zeigt nur, was die Vorlage wirklich tut."""
    skript = ORDNER / "vorfuehrung.js"
    if not skript.is_file():
        melde("website/vorfuehrung.js fehlt")
        return
    code = skript.read_text(encoding="utf-8")
    block = re.search(r"/\* DATEN-ANFANG \*/\s*const DATEN = (\{.*\});\s*/\* DATEN-ENDE \*/", code, re.DOTALL)
    if not block:
        melde("vorfuehrung.js: der Block zwischen DATEN-ANFANG und DATEN-ENDE fehlt")
        return
    try:
        daten = json.loads(block.group(1))
    except ValueError as grund:
        melde(f"vorfuehrung.js: der Block DATEN ist kein reines JSON ({grund})")
        return
    seite = Vorfuehrung()
    seite.feed((ORDNER / STARTSEITE).read_text(encoding="utf-8"))
    seite.close()

    for kennung in re.findall(r"getElementById\('([^']+)'\)", code):
        if kennung not in seite.ids:
            melde(f"vorfuehrung.js sucht #{kennung}, das Element fehlt in index.html")
    # Es ist ein Beispiel ohne KI, und das steht an jeder Szene
    for station, kennung in SZENEN.items():
        if station not in seite.abschnitte or kennung not in seite.ids:
            melde(f"index.html: die Station #{station} mit der Szene #{kennung} fehlt")
        fussnote = " ".join(seite.fussnoten.get(station, "").split())
        for satzteil in ("Ausgedachtes Beispiel", "ohne KI"):
            if satzteil not in fussnote:
                melde(f"index.html: die Fußnote der Station #{station} muss „{satzteil}“ nennen")
    # Die Vorführung bleibt neutral
    sichtbar = ("".join(seite.text) + block.group(1)).lower()
    for marke in MARKEN:
        if marke in sichtbar:
            melde(f"Vorführung: der Name „{marke}“ steht im Text, die Vorführung nennt keine Anbieter")
    # Kein Schalter über die Adresse, kein fremder Zustand
    if "location" in code or "URLSearchParams" in code:
        melde("vorfuehrung.js: die Adresse der Seite wird gelesen, die Vorführung hat keinen Schalter")
    if "prefers-reduced-motion: reduce" not in code:
        melde("vorfuehrung.js: „Bewegung reduzieren“ wird nicht gelesen")
    # Das Eingabefeld sieht aus wie die Eingabe eines Chats, tippen kann man
    # darin nicht. Der Pfeil ist gezeichnet und für Screenreader nicht da.
    # Der einzige Knopf ist das ganze Feld bei „Fragen“.
    if re.search(r"el\('(input|textarea|button)'", code) or code.count("'button'") != 2:
        melde("vorfuehrung.js: das Skript baut mehr als den einen Knopf bei „Fragen“ oder ein Feld zum Tippen")
    if not re.search(r"el\('span', 'vf-zier'\);\s*zier\.setAttribute\('aria-hidden', 'true'\)", code):
        melde("vorfuehrung.js: der Pfeil im Eingabefeld (.vf-zier) ist Zierde und braucht aria-hidden=\"true\"")

    # Der Befehl tippt sich so langsam, dass man es als Tippen sieht, und das
    # Ergebnis kommt bald. Nichts läuft länger als fünf Sekunden, deshalb
    # braucht es keinen Knopf zum Anhalten.
    schritte = daten["schritte"]
    zeiten = {k: daten.get(k) for k in ("vorlauf", "tippen", "nachlauf")}
    if not all(isinstance(z, int) and not isinstance(z, bool) and z > 0 for z in zeiten.values()):
        melde("vorfuehrung.js: \"vorlauf\", \"tippen\" und \"nachlauf\" sind ganze Zahlen über null (Millisekunden)")
    else:
        if zeiten["tippen"] < 30:
            melde(f"vorfuehrung.js: \"tippen\": {zeiten['tippen']} ist zu schnell, unter 30 Millisekunden je Zeichen "
                  "sieht man das Tippen nicht mehr")
        laengster = max(len(s.get("befehl", "")) for s in schritte)
        fertig = zeiten["vorlauf"] + laengster * zeiten["tippen"] + zeiten["nachlauf"]
        if fertig > ERGEBNIS_NACH:
            melde(f"vorfuehrung.js: der längste Befehl ist erst nach {fertig} ms getippt, höchstens {ERGEBNIS_NACH} ms vorgesehen")

    # Befehle: jeden gibt es in der Vorlage, jeder Schritt zeigt einen anderen
    befehle = sorted(d.name for d in (VORLAGE / ".claude" / "skills").iterdir() if (d / "SKILL.md").is_file())
    aufrufe = {}
    for s in schritte:
        treffer = re.match(r"^/([a-z]+) (.+)$", s["befehl"])
        if not treffer or treffer.group(1) not in befehle:
            melde(f"vorfuehrung.js: den Befehl „{s['befehl']}“ gibt es in vault-vorlage/.claude/skills/ nicht")
        elif treffer.group(1) != s["art"] or s["art"] in aufrufe:
            melde(f"vorfuehrung.js: „{s['befehl']}“ passt nicht zu \"art\": \"{s['art']}\", oder die Art steht doppelt")
        else:
            aufrufe[s["art"]] = (s, treffer.group(2))
    if set(aufrufe) != {"frage", "lernen"}:
        melde("vorfuehrung.js: die Vorführung zeigt genau die Befehle frage und lernen")
        return

    # /frage: Der Beleg nennt eine Seite und ihre Quelle mit Stelle, in der
    # Form des Befehls
    frage = aufrufe["frage"][0]
    beleg = re.fullmatch(r"(.+); Quelle: (.+\.pdf), (S\.|Folie) \d+", frage["beleg"])
    if not beleg:
        melde(f"vorfuehrung.js: der Beleg „{frage['beleg']}“ hat nicht die Form „Seite; Quelle: Datei.pdf, S. 14“")
    else:
        pruefe_seitenname(beleg.group(1))

    # /lernen: dasselbe Fach wie die Quelle bei „Fragen“, die erste Frage aus
    # ihrer Seite, und ein Ergebnis, wie der Befehl es nach der Runde meldet
    lernen, fach = aufrufe["lernen"]
    if beleg and fach not in beleg.group(2):
        melde(f"vorfuehrung.js: /lernen nennt das Fach „{fach}“, die Quelle bei /frage ist „{beleg.group(2)}“")
    pruefe_seitenname(lernen["seite"])
    if lernen["seite"] not in lernen["frage"]:
        melde(f"vorfuehrung.js: die Frage von /lernen kommt aus „{lernen['seite']}“; die Seite steht nicht in der Frage")
    if lernen["fragen"] != FRAGEN_JE_RUNDE or not 0 <= lernen["richtig"] <= lernen["fragen"]:
        melde(f"vorfuehrung.js: eine Runde von /lernen hat {FRAGEN_JE_RUNDE} Fragen, richtig sind höchstens so viele")
    falsch = 0
    for thema in lernen["schwach"]:
        pruefe_seitenname(thema["seite"])
        if not 0 <= thema["richtig"] < thema["gefragt"] or thema["richtig"] / thema["gefragt"] >= SCHWACH_UNTER:
            melde(f"vorfuehrung.js: „{thema['seite']}“ ist mit {thema['richtig']} von {thema['gefragt']} nicht schwach "
                  f"(unter {int(SCHWACH_UNTER * 100)} Prozent)")
        falsch += thema["gefragt"] - thema["richtig"]
    # Jede falsche Antwort der Runde steckt in einem schwachen Thema, sonst
    # hätte der echte Befehl ein weiteres genannt
    if falsch != lernen["fragen"] - lernen["richtig"] or sum(t["gefragt"] for t in lernen["schwach"]) > lernen["fragen"]:
        melde(f"vorfuehrung.js: {lernen['richtig']} von {lernen['fragen']} richtig passt nicht zu den schwachen Themen "
              f"({falsch} falsche Antworten dort)")


def pruefe_stand():
    """„Schon da“ nennt jeden Befehl der Vorlage genau einmal, mit einer Zeile darunter."""
    seite = (ORDNER / STARTSEITE).read_text(encoding="utf-8")
    listen = {}
    for kennung in ("schon-da", "kommt-noch"):
        liste = re.search(rf'<ul class="koennen[^"]*" id="{kennung}">(.*?)</ul>', seite, re.DOTALL)
        # Ist gerade nichts geplant, entfällt „Kommt noch“ samt Überschrift
        if not liste and kennung == "schon-da":
            melde(f"index.html: die Liste #{kennung} fehlt")
            return
        listen[kennung] = liste.group(1) if liste else ""
    da = sorted(re.findall(r'<li data-befehl="([^"]*)">', listen["schon-da"]))
    gibt_es = sorted(p.parent.name for p in (VORLAGE / ".claude/skills").glob("*/SKILL.md"))
    if da != gibt_es or listen["schon-da"].count("<li") != len(da):
        melde(f"index.html: „Schon da“ nennt {', '.join(da)}, in der Vorlage gibt es {', '.join(gibt_es)}")
    if "data-befehl" in listen["kommt-noch"]:
        melde("index.html: „Kommt noch“ nennt einen Befehl (data-befehl), fertige Befehle stehen in „Schon da“")
    for name in re.findall(r"<h4>([^<]*)</h4>", listen["schon-da"] + listen["kommt-noch"]):
        if not re.search(rf"<strong>{re.escape(name)}(, kommt noch)?:</strong>", seite):
            melde(f"index.html: zu „{name}“ fehlt die Zeile unter „Was die einzelnen Punkte tun“")


def pruefe_anleitung():
    """Schritte der Anleitungen mit Bildern und die Links, die von außen darauf zeigen."""
    for name, (reihen, marken, wort, orte) in ANLEITUNGEN.items():
        if not (ORDNER / name).is_file():
            continue      # meldet pruefe_rechtsseiten
        seite = (ORDNER / name).read_text(encoding="utf-8")
        for marke in marken:
            if seite.count(f'id="{marke}"') != 1:
                melde(f"{name}: die Sprungmarke #{marke} muss genau einmal da sein")
        alle = re.findall(r'<li id="([\w-]+)-(\d+)" class="anl-teil">(.*?)(?=<li id="|<section |\Z)', seite, re.DOTALL)
        if len(alle) != seite.count('<li id="'):
            melde(f"{name}: ein Schritt passt nicht zum Muster <li id=\"…-1\" class=\"anl-teil\">")
        for reihe, anzahl in reihen.items():
            schritte = [(n, inhalt) for r, n, inhalt in alle if r == reihe]
            if [int(n) for n, _ in schritte] != list(range(1, anzahl + 1)):
                melde(f"{name}: die Schritte müssen als #{reihe}-1 bis #{reihe}-{anzahl} der Reihe nach stehen, je mit Zeichnung")
            for n, inhalt in schritte:
                if f"<h3>Schritt {n}: " not in inhalt or inhalt.count("<svg ") != 1:
                    melde(f"{name}: Schritt {n} (#{reihe}-{n}) braucht seine Nummer in der Überschrift und genau eine Zeichnung")
                if not re.search(r'<svg [^>]*role="img" aria-label="[^"]+"', inhalt):
                    melde(f"{name}: der Zeichnung in Schritt {n} (#{reihe}-{n}) fehlt aria-label")
                da = re.findall(r'<span class="da">([^<]+)</span>', inhalt)
                if len(da) != 1 or da[0] not in orte or f'aria-label="Du bist jetzt {orte[da[0]]}"' not in inhalt:
                    melde(f"{name}: bei Schritt {n} (#{reihe}-{n}) fehlt, {wort} man ist (.ort)")
    if not (ORDNER / ANLEITUNG).is_file():
        return
    seite = (ORDNER / ANLEITUNG).read_text(encoding="utf-8")
    erweiterung = re.compile(r"https://chromewebstore\.google\.com/[\w/-]+")
    adressen = set(erweiterung.findall(seite))
    texte = [p for ort in (Path("plugin"), VORLAGE) for p in ort.rglob("*.md")]
    for datei in sorted(texte):
        inhalt = datei.read_text(encoding="utf-8")
        adressen |= set(erweiterung.findall(inhalt))
        for pfad, marke in re.findall(rf"{re.escape(HAUPTADRESSE)}([\w./-]*\w)?(?:#([\w-]+))?", inhalt):
            ziel = ORDNER / (pfad or STARTSEITE)
            if not ziel.is_file():
                melde(f"{datei}: Link auf {HAUPTADRESSE}{pfad}, die Seite gibt es in website/ nicht")
            elif marke and f'id="{marke}"' not in ziel.read_text(encoding="utf-8"):
                melde(f"{datei}: {pfad} hat keine Sprungmarke #{marke}")
    if len(adressen) != 1:
        melde(f"Die Adresse der Erweiterung muss überall dieselbe sein, gefunden: {', '.join(sorted(adressen))}")


# Die Situationen auf so-gehts.html in ihrer Reihenfolge. Studien-Ordner
# verlinken die Seite, die Sprungmarken bleiben deshalb gleich.
LAGEN = ["skript", "frage", "klausur", "referat", "semester", "sammlung", "chats", "hausarbeit"]
LAGEN_MIT_CHAT = {"skript", "klausur", "referat"}
LAGEN_OHNE_BEFEHL = {"hausarbeit"}


def pruefe_lagen():
    """„So geht’s mit Claude“: Situationen, Sätze, Befehle und Beispiel-Chats."""
    skript = ORDNER / "so-gehts.js"
    if not (ORDNER / LAGENSEITE).is_file():
        return      # meldet pruefe_rechtsseiten
    seite = re.sub(r"<!--.*?-->", "", (ORDNER / LAGENSEITE).read_text(encoding="utf-8"), flags=re.DOTALL)
    if not skript.is_file() or '<script src="so-gehts.js" defer></script>' not in seite:
        melde(f"{LAGENSEITE}: so-gehts.js oder sein <script> fehlt")
        return
    gibt_es = sorted(p.parent.name for p in (VORLAGE / ".claude/skills").glob("*/SKILL.md"))
    hilfe = (VORLAGE / "Hilfe/Die Befehle.md").read_text(encoding="utf-8").casefold()

    lagen = re.findall(r'<section id="([^"]+)" class="anl-teil lage"[^>]*>(.*?)</section>', seite, re.DOTALL)
    liste = re.search(r'<ul class="lagen">(.*?)</ul>', seite, re.DOTALL)
    if [k for k, _ in lagen] != LAGEN or not liste or re.findall(r'href="#([^"]+)"', liste.group(1)) != LAGEN:
        melde(f"{LAGENSEITE}: Abschnitte und Liste „Was steht an?“ nennen der Reihe nach {', '.join(LAGEN)}")
        return
    for kennung, inhalt in lagen:
        wo = f"{LAGENSEITE}, #{kennung}"
        # Jeder Satz mit seinem Knopf, der Meldung und, falls es ihn gibt, dem Befehl
        saetze = re.findall(r'<p id="(satz-\d+)">([^<]+)</p>\s*<button type="button"[^>]* data-kopiert="(satz-\d+)"[^>]* hidden>Kopieren</button>'
                            r'\s*</div>\s*<p class="meldung" role="status"></p>(?:\s*<p class="lage-befehl" data-befehl="([^"]*)">([^<]*)</p>)?', inhalt)
        if not saetze or len(saetze) != inhalt.count('<div class="satz">') or any(a != b for a, _, b, _, _ in saetze):
            melde(f"{wo}: jeder Satz braucht seinen Knopf „Kopieren“ (ohne Skript versteckt) und darunter die Meldung")
        for _, satz, _, befehl, text in saetze:
            if not befehl:
                if kennung not in LAGEN_OHNE_BEFEHL:
                    melde(f"{wo}: zu „{satz}“ fehlt der Befehl")
                continue
            if befehl not in gibt_es:
                melde(f"{wo}: den Befehl „{befehl}“ gibt es in vault-vorlage/.claude/skills/ nicht")
                continue
            if set(re.findall(r"([/$][a-z]+)\b(?: in | sortieren in )", text)) != {f"/{befehl}", f"${befehl}"}:
                melde(f"{wo}: bei „{befehl}“ stehen nicht beide Schreibweisen, /{befehl} und ${befehl}")
            beschreibung = (VORLAGE / ".claude/skills" / befehl / "SKILL.md").read_text(encoding="utf-8").casefold()
            if f"„{satz.casefold()}“" not in beschreibung and f"„{satz.casefold()}“" not in hilfe:
                melde(f"{wo}: der Satz „{satz}“ steht weder beim Befehl {befehl} noch in „Die Befehle“")
        # Die Beispiel-Chats: ausgedacht, ohne KI, Belege in der Form der Befehle
        chat = re.search(r'<ol class="gespraech bsp" id="[^"]+">(.*)</ol>(.*)', inhalt, re.DOTALL)
        if bool(chat) != (kennung in LAGEN_MIT_CHAT):
            melde(f"{wo}: Beispiel-Chats stehen genau bei {', '.join(sorted(LAGEN_MIT_CHAT))}")
        if not chat:
            continue
        if "Ausgedachtes Beispiel, hier läuft keine KI." not in chat.group(2):
            melde(f"{wo}: unter dem Beispiel-Chat fehlt, dass es ausgedacht ist und keine KI läuft")
        if not chat.group(1).count('class="bsp-satz"') == chat.group(1).count('<div class="ki">') >= 2:
            melde(f"{wo}: im Beispiel-Chat gehört zu jedem Satz genau eine Antwort")
        for beleg in re.findall(r'<p class="quelle">([^<]*)</p>', chat.group(1)):
            if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9 -]*; Quelle: .+\.pdf, S\. \d+|Quelle: .+, S\. \d+( bis \d+)?", beleg):
                melde(f"{wo}: der Beleg „{beleg}“ hat nicht die Form „Seite; Quelle: Datei.pdf, S. 14“, Seitennamen ohne Umlaute")

    # Die Liste zum Nachschlagen nennt jeden Befehl genau einmal
    alle = re.search(r'<ul class="geht" id="alle-befehle">(.*?)</ul>', seite, re.DOTALL)
    eintraege = re.findall(r'<li data-befehl="([^"]*)">(.*?)</li>', alle.group(1), re.DOTALL) if alle else []
    if sorted(b for b, _ in eintraege) != gibt_es or alle.group(1).count("<li") != len(eintraege):
        melde(f"{LAGENSEITE}: die Liste der Befehle nennt {', '.join(sorted(b for b, _ in eintraege))}, in der Vorlage gibt es {', '.join(gibt_es)}")
    for befehl, inhalt in eintraege:
        if f'<span class="geht-befehl">/{befehl} oder ${befehl}</span>' not in inhalt:
            melde(f"{LAGENSEITE}: in der Liste stehen bei „{befehl}“ nicht beide Schreibweisen")
    if re.search(r"\bKontext", seite):
        melde(f"{LAGENSEITE}: das Wort „Kontext“ kommt hier nicht vor")
    # Kein Feld zum Tippen: Es verspräche einen Chat, den es nicht gibt
    if re.search(r"<(input|textarea|form)\b|contenteditable", seite + skript.read_text(encoding="utf-8")) \
            or re.search(r"el\('(input|textarea|form)'", skript.read_text(encoding="utf-8")):
        melde(f"{LAGENSEITE}: ein Feld zum Tippen oder ein Formular ist nicht vorgesehen")


def main():
    if not (ORDNER / STARTSEITE).is_file():
        print(f"website/{STARTSEITE} fehlt")
        return 1
    seite = lies_seite(STARTSEITE)

    if seite.stand not in ("bald", "offen"):
        melde('index.html: <html> braucht data-stand="bald" oder data-stand="offen"')
    if seite.kanonisch != [HAUPTADRESSE]:
        melde(f'index.html: im Kopf fehlt genau ein <link rel="canonical" href="{HAUPTADRESSE}">')
    # Messenger laden das Vorschaubild nur über die volle Adresse
    if len(seite.vorschaubild) != 1:
        melde('index.html: im Kopf fehlt genau ein <meta property="og:image">')
    for bild in seite.vorschaubild:
        if not bild.startswith(HAUPTADRESSE) or not (ORDNER / bild[len(HAUPTADRESSE):]).is_file():
            melde(f"index.html: og:image braucht die volle Adresse einer Datei in website/: {bild}")

    fehlerseite = pruefe_fehlerseite()
    pruefe_fusslinks([seite] + ([fehlerseite] if fehlerseite else []) + pruefe_rechtsseiten())
    for datei in sorted(ORDNER.rglob("*.html")):
        if datei.relative_to(ORDNER).as_posix() not in (STARTSEITE, FEHLERSEITE, *WEITERE_SEITEN):
            melde(f"{datei}: diese HTML-Datei kennt die Prüfung nicht, bitte website-pruefen.py erweitern")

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
    pruefe_skalen(stil)
    pruefe_stand()
    pruefe_was_geht()
    pruefe_vorfuehrung()
    pruefe_pfad(stil)
    pruefe_uebung()
    pruefe_ablauf()
    pruefe_anleitung()
    pruefe_lagen()
    for zeile in zeilen:
        if zeile not in text:
            melde(f"index.html nennt die Zeile aus install/README.md nicht wörtlich: {zeile}")

    # Der Knopf im Reiter Windows lädt die Datei zum Doppelklicken, und zwar
    # von der Adresse, die in der Anleitung steht
    adressen = set(re.findall(r"https://github\.com/[^\s)]+/releases/latest/download/knowLinked-einrichten\.cmd", anleitung))
    if len(adressen) != 1:
        melde(f"install/README.md: genau eine Adresse der Datei knowLinked-einrichten.cmd erwartet, gefunden: {len(adressen)}")
    elif seite.knopf_windows != sorted(adressen):
        melde(f"index.html: in #feld-windows gehört genau ein Knopf (a.knopf) mit der Adresse aus install/README.md: {sorted(adressen)[0]}")
    # Knopf, Ziel und Hinweis lassen sich nur als Ganzes tauschen, wenn sie
    # zusammen in einem Block stehen
    if seite.knopf_im_block != seite.knopf_windows or not seite.geladen_im_block:
        melde("index.html: der Knopf für Windows und sein Hinweis (#geladen) gehören zusammen in den Block #laden-windows innerhalb von #feld-windows")

    for datei in sorted(ORDNER.rglob("*")):
        if not datei.is_file():
            continue
        if datei.suffix in BINAER:
            # Nicht als Text lesen, nur Kopf, Maße und Größe prüfen
            kopf = datei.read_bytes()[:24]
            if datei.suffix == ".woff2" and not (datei.parent / "OFL.txt").is_file():
                melde(f"{datei}: die Lizenz der Schrift (OFL.txt) fehlt daneben")
            if not kopf.startswith(BINAER[datei.suffix]):
                melde(f"{datei}: Inhalt passt nicht zur Endung {datei.suffix}")
            elif datei.suffix in GROESSE and datei.stat().st_size > GROESSE[datei.suffix]:
                melde(f"{datei}: {datei.stat().st_size} Bytes, höchstens {GROESSE[datei.suffix]} vorgesehen")
            elif datei.name in MASSE and datei.suffix == ".png":
                masse = (int.from_bytes(kopf[16:20], "big"), int.from_bytes(kopf[20:24], "big"))
                if masse != MASSE[datei.name]:
                    melde(f"{datei}: {masse[0]} x {masse[1]} px, erwartet {MASSE[datei.name][0]} x {MASSE[datei.name][1]} px")
            continue
        if datei.suffix == ".cmd" and datei.parent == ORDNER / "test":
            # Hilfsdatei für den Test unter Windows, auf keiner Seite verlinkt:
            # nur ASCII, jede Zeile mit CRLF, sonst liest Windows sie nicht sicher.
            roh = datei.read_bytes()
            if any(b > 127 for b in roh):
                melde(f"{datei}: nur ASCII erlaubt")
            if roh.count(b"\n") != roh.count(b"\r\n") or not roh.endswith(b"\r\n"):
                melde(f"{datei}: jede Zeile muss mit CRLF enden")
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
        if datei.suffix == ".css":
            pruefe_css(datei, inhalt)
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

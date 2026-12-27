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

Die Vorführung „Probier es aus“ (vorfuehrung.js) zeigt nur, was die Vorlage
wirklich tut: Befehle, Ordner und Namen von Seiten werden mit vault-vorlage/
abgeglichen, die Zahl der Seiten je Befehl mit dem Ordner, und im Netz darf
keine Linie den Namen eines Knotens kreuzen (pruefe_vorfuehrung). Was die
Antworten im Chat sagen, liest ein Mensch gegen die Befehle; das prüft hier
nichts.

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
# nennt die Datenschutzerklärung.
ERLAUBTE_ZIELE = {"github.com", "docs.github.com", "www.lda.bayern.de"}
# Adresse der Seite, steht im Kopf von index.html als <link rel="canonical">
HAUPTADRESSE = "https://knowlinked.de/"
STARTSEITE = "index.html"
FEHLERSEITE = "404.html"
RECHTSSEITEN = ("impressum.html", "datenschutz.html")
# Attribute, über die der Browser von selbst etwas lädt oder abschickt
LADEN = {
    ("script", "src"), ("link", "href"), ("img", "src"), ("img", "srcset"),
    ("source", "src"), ("source", "srcset"), ("iframe", "src"), ("video", "src"),
    ("video", "poster"), ("audio", "src"), ("object", "data"), ("embed", "src"),
    ("form", "action"), ("track", "src"), ("use", "href"),
}
# Dateien, die keine Textdateien sind: Endung und die ersten Bytes der Datei
BINAER = {".png": b"\x89PNG\r\n\x1a\n", ".ico": b"\x00\x00\x01\x00", ".woff2": b"wOF2"}
# Höchstgröße in Bytes. Eine Schrift ist ein Schnitt mit Latin-Zeichen, rund
# 12 KB; was deutlich größer ist, hat zu viele Zeichen oder Schnitte.
GROESSE = {".woff2": 20 * 1024}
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
    """Impressum und Datenschutz: eigene Seiten, kein Schalter, Weg zurück."""
    seiten = []
    for name in RECHTSSEITEN:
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


VORLAGE = Path("vault-vorlage")
# Namen von Anbietern und ihren Produkten: der Chat der Vorführung bleibt neutral
MARKEN = ("claude", "anthropic", "chatgpt", "openai", "codex", "gemini", "copilot", "mistral")
# Breite eines Zeichens im Netz als Anteil der Schriftgröße. Gemessen sind
# höchstens 0,59 (Systemschrift, „Zusammenfassung“); 0,6 rechnet auf der sicheren Seite.
ZEICHENBREITE = 0.6


class Vorfuehrung(HTMLParser):
    """Liest aus index.html, was die Vorführung zeigt: Abschnitte, Baum, Text."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.abschnitte = []     # ids der <section> in ihrer Reihenfolge
        self.ids = set()
        self.baum = []           # Zeilen des Ordners: Klassen, ab, nutzt, Text
        self.offen = []          # Stapel: (Name, id, Klassen)
        self.text = []           # Text im Abschnitt #vorfuehrung
        self.fussnote = []

    def handle_starttag(self, name, attribute):
        a = dict(attribute)
        if a.get("id"):
            self.ids.add(a["id"])
        if name == "section":
            self.abschnitte.append(a.get("id"))
        if name == "li" and any(i == "vf-baum" for _, i, _ in self.offen):
            self.baum.append({"klassen": (a.get("class") or "").split(), "ab": int(a.get("data-ab") or 0),
                              "nutzt": int(a.get("data-nutzt") or 0), "text": ""})
        if name not in OHNE_ENDE:
            self.offen.append((name, a.get("id"), (a.get("class") or "").split()))

    def handle_endtag(self, name):
        for i in range(len(self.offen) - 1, -1, -1):
            if self.offen[i][0] == name:
                del self.offen[i:]
                return

    def handle_data(self, daten):
        if not any(i == "vorfuehrung" for _, i, _ in self.offen):
            return
        self.text.append(daten)
        if self.offen[-1][0] == "li" and any(i == "vf-baum" for _, i, _ in self.offen):
            self.baum[-1]["text"] += daten
        if any("fussnote" in ks for _, _, ks in self.offen):
            self.fussnote.append(daten)


def strecke_trifft_kasten(a, b, kasten, rand):
    """Schneidet die Strecke a–b das Rechteck (x0, y0, x1, y1) samt Rand?"""
    x0, y0, x1, y1 = kasten[0] - rand, kasten[1] - rand, kasten[2] + rand, kasten[3] + rand
    dx, dy = b[0] - a[0], b[1] - a[1]
    t0, t1 = 0.0, 1.0
    for p, q in ((-dx, a[0] - x0), (dx, x1 - a[0]), (-dy, a[1] - y0), (dy, y1 - a[1])):
        if p == 0:
            if q < 0:
                return False
            continue
        t = q / p
        if p < 0:
            t0 = max(t0, t)
        else:
            t1 = min(t1, t)
        if t0 > t1:
            return False
    return True


def abstand_punkt_strecke(p, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    laenge = dx * dx + dy * dy
    t = 0 if laenge == 0 else max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / laenge))
    return ((p[0] - a[0] - t * dx) ** 2 + (p[1] - a[1] - t * dy) ** 2) ** 0.5


def strecken_kreuzen(a, b, c, d):
    def seite(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    return seite(a, b, c) * seite(a, b, d) < 0 and seite(c, d, a) * seite(c, d, b) < 0


def pruefe_netz(daten, lage):
    """Rechnet das Netz einer Lage nach: kein Name unter einer Linie, unter
    einem anderen Namen oder einem Punkt, keine Linie durch einen fremden
    Punkt, keine Kreuzung, alles im Bild. Die Maße (Radius der Punkte, Abstand
    und Zeilenhöhe der Namen) stehen hier ein zweites Mal; wer sie in
    netzBauen in vorfuehrung.js ändert, ändert sie auch hier."""
    netz, knoten = daten["netz"], daten["knoten"]
    breite, hoehe = netz[lage]["breite"], netz[lage]["hoehe"]
    schrift, zeile = netz["schrift"], netz["zeile"]
    wo = f"vorfuehrung.js, Netz „{lage}“"
    punkte, kaesten = {}, {}
    for kennung, k in knoten.items():
        x, y, seite = k[lage]
        r = k.get("r", 6)
        b = max(len(z) for z in k["name"]) * schrift * ZEICHENBREITE
        h = zeile * len(k["name"])
        if seite == "u":
            kasten = (x - b / 2, y + r + 4, x + b / 2, y + r + 4 + h)
        elif seite == "o":
            kasten = (x - b / 2, y - r - 4 - h, x + b / 2, y - r - 4)
        elif seite == "r":
            kasten = (x + r + 5, y - h / 2, x + r + 5 + b, y + h / 2)
        elif seite == "l":
            kasten = (x - r - 5 - b, y - h / 2, x - r - 5, y + h / 2)
        else:
            melde(f"{wo}: {kennung} nennt die Seite {seite!r}, erlaubt sind o, u, l, r")
            continue
        punkte[kennung], kaesten[kennung] = (x, y, r), kasten
        if kasten[0] < 0 or kasten[1] < 0 or kasten[2] > breite or kasten[3] > hoehe \
                or x - r < 0 or y - r < 0 or x + r > breite or y + r > hoehe:
            melde(f"{wo}: {kennung} ragt aus dem Bild ({breite} x {hoehe})")
    name = lambda kennung: " ".join(knoten[kennung]["name"])
    strecken = [(v, n, punkte[v][:2], punkte[n][:2]) for v, n, _ in daten["kanten"] if v in punkte and n in punkte]
    for kennung, kasten in kaesten.items():
        for v, n, a, b in strecken:
            if strecke_trifft_kasten(a, b, kasten, 1):
                melde(f"{wo}: die Linie {v}–{n} kreuzt den Namen „{name(kennung)}“")
        for andere, (x, y, r) in punkte.items():
            if andere != kennung and x + r > kasten[0] and x - r < kasten[2] and y + r > kasten[1] and y - r < kasten[3]:
                melde(f"{wo}: der Punkt {andere} liegt auf dem Namen „{name(kennung)}“")
            k2 = kaesten[andere]
            if andere > kennung and kasten[0] < k2[2] and k2[0] < kasten[2] and kasten[1] < k2[3] and k2[1] < kasten[3]:
                melde(f"{wo}: die Namen „{name(kennung)}“ und „{name(andere)}“ liegen übereinander")
    for i, (v, n, a, b) in enumerate(strecken):
        for kennung, (x, y, r) in punkte.items():
            if kennung not in (v, n) and abstand_punkt_strecke((x, y), a, b) < r + 3:
                melde(f"{wo}: die Linie {v}–{n} läuft durch den Punkt {kennung}")
        for v2, n2, c, d in strecken[i + 1:]:
            if not {v, n} & {v2, n2} and strecken_kreuzen(a, b, c, d):
                melde(f"{wo}: die Linien {v}–{n} und {v2}–{n2} kreuzen sich")


def pruefe_vorfuehrung(stil):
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

    # Der Abschnitt steht nach den drei Schritten und vor der Einrichtung,
    # der erste Blick der Seite bleibt, wie er ist.
    lage = [seite.abschnitte.index(i) if i in seite.abschnitte else -1 for i in ("so-gehts", "vorfuehrung", "einrichten")]
    if -1 in lage or lage != sorted(lage):
        melde("index.html: die Abschnitte #so-gehts, #vorfuehrung und #einrichten gehören in dieser Reihenfolge auf die Seite")
    for kennung in re.findall(r"getElementById\('([^']+)'\)", code):
        if kennung not in seite.ids:
            melde(f"vorfuehrung.js sucht #{kennung}, das Element fehlt in index.html")
    # Es ist ein Beispiel ohne KI, und das steht da
    fussnote = " ".join("".join(seite.fussnote).split())
    for satzteil in ("ausgedachtem Inhalt", "keine KI"):
        if satzteil not in fussnote:
            melde(f"index.html: die Fußnote der Vorführung muss „{satzteil}“ nennen")
    # Der Chat bleibt neutral
    sichtbar = ("".join(seite.text) + block.group(1)).lower()
    for marke in MARKEN:
        if marke in sichtbar:
            melde(f"Vorführung: der Name „{marke}“ steht im Text, der Chat nennt keine Anbieter")
    # Kein Schalter über die Adresse, kein fremder Zustand
    if "location" in code or "URLSearchParams" in code:
        melde("vorfuehrung.js: die Adresse der Seite wird gelesen, die Vorführung hat keinen Schalter")
    # Die Grenze zwischen schmal und breit steht im Skript und im CSS
    grenzen = re.findall(r"matchMedia\('\(min-width: ([0-9.]+rem)\)'\)", code)
    if len(grenzen) != 1 or f"@media (min-width: {grenzen[0]})" not in stil:
        melde("vorfuehrung.js: die Grenze in matchMedia('(min-width: …)') muss als @media in stil.css stehen")

    # Befehle: jeden gibt es in der Vorlage, und die Zahl aller stimmt
    befehle = sorted(d.name for d in (VORLAGE / ".claude" / "skills").iterdir() if (d / "SKILL.md").is_file())
    if daten["befehle"] != len(befehle):
        melde(f"vorfuehrung.js: \"befehle\" nennt {daten['befehle']}, die Vorlage hat {len(befehle)}")
    schritte = daten["schritte"]
    aufrufe = []
    for s in schritte:
        treffer = re.match(r"^/([a-z]+) (.+)$", s["befehl"])
        if not treffer or treffer.group(1) not in befehle:
            melde(f"vorfuehrung.js: den Befehl „{s['befehl']}“ gibt es in vault-vorlage/.claude/skills/ nicht")
            aufrufe.append(("", ""))
        else:
            aufrufe.append(treffer.groups())

    # Ordner: die obersten Ordner und die im Wiki sind die der Vorlage, in der
    # Reihenfolge, in der Obsidian sie zeigt (nach dem Alphabet)
    def ordner_in(pfad):
        return sorted((d.name for d in pfad.iterdir() if d.is_dir() and not d.name.startswith(".")), key=str.lower)

    baum = seite.baum
    stufe = lambda z: next((k for k in z["klassen"] if k in ("t0", "t1", "t2")), "")
    art = lambda z: next((k for k in z["klassen"] if k in ("ordner", "datei", "seite")), "")
    wurzel = [z["text"] for z in baum if stufe(z) == "t0"]
    if any(art(z) != "ordner" for z in baum if stufe(z) == "t0") or wurzel != ordner_in(VORLAGE):
        melde(f"index.html: die obersten Ordner im Baum sind {wurzel}, die Vorlage hat {ordner_in(VORLAGE)}")
    # Jede Zeile bekommt ihren Pfad aus den Ordnern über ihr
    pfad, zeilen = [], []
    for z in baum:
        tiefe = ("t0", "t1", "t2").index(stufe(z)) if stufe(z) else 0
        del pfad[tiefe:]
        zeilen.append(("/".join(pfad), z))
        if art(z) == "ordner":
            pfad.append(z["text"])
        elif z["text"] != z["text"].strip() or not z["text"]:
            melde("index.html: eine Zeile im Baum ist leer oder hat Leerzeichen am Rand")
    im_wiki = [z["text"] for ort, z in zeilen if ort == "Wiki" and art(z) == "ordner"]
    if im_wiki != ordner_in(VORLAGE / "Wiki") or any(art(z) != "ordner" for ort, z in zeilen if ort == "Wiki"):
        melde(f"index.html: die Ordner unter Wiki sind {im_wiki}, die Vorlage hat {ordner_in(VORLAGE / 'Wiki')}")
    for ort, z in zeilen:
        if art(z) == "datei" and ort != "Quellen":
            melde(f"index.html: die Datei „{z['text']}“ gehört in den Ordner Quellen")
        if art(z) == "seite" and ort.split("/")[0] != "Wiki":
            melde(f"index.html: die Seite „{z['text']}“ gehört in einen Ordner unter Wiki")
        if art(z) == "seite" and not z["ab"]:
            melde(f"index.html: der Seite „{z['text']}“ fehlt data-ab, sie stünde schon vor dem ersten Befehl im Wiki")
        # Dateinamen im Wiki haben keine Umlaute und keine Sonderzeichen
        if art(z) == "seite" and not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9 -]*", z["text"]):
            melde(f"index.html: der Seitenname „{z['text']}“ hat Umlaute oder Sonderzeichen, /einlesen schreibt ohne")
    quellen = {z["text"] for ort, z in zeilen if art(z) == "datei"}
    seiten = {z["text"]: (ort, z) for ort, z in zeilen if art(z) == "seite"}
    if len(seiten) != sum(1 for _, z in zeilen if art(z) == "seite"):
        melde("index.html: ein Seitenname steht im Baum doppelt")

    # Was die Befehle nennen, liegt im Ordner, und was sie schreiben, heißt so,
    # wie die Vorlage es schreibt
    for nummer, (befehl, rest) in enumerate(aufrufe, 1):
        if befehl == "einlesen":
            if rest not in quellen:
                melde(f"vorfuehrung.js: /einlesen nennt „{rest}“, die Datei fehlt im Baum unter Quellen")
            name = "Zusammenfassung " + rest.rsplit(".", 1)[0]
            ort, z = seiten.get(name, ("", None))
            if z is None or ort != "Wiki/Zusammenfassungen" or z["ab"] != nummer:
                melde(f"index.html: zu Befehl {nummer} gehört die Seite „{name}“ in Wiki/Zusammenfassungen mit data-ab=\"{nummer}\"")
        if befehl == "lernen":
            name = "Lernstand " + rest
            ort, z = seiten.get(name, ("", None))
            if z is None or ort != "Wiki/Lernen" or z["ab"] != nummer:
                melde(f"index.html: zu Befehl {nummer} gehört die Seite „{name}“ in Wiki/Lernen mit data-ab=\"{nummer}\"")
    for name, (ort, z) in seiten.items():
        if name.startswith("Zusammenfassung ") and not any(b == "einlesen" and name == "Zusammenfassung " + r.rsplit(".", 1)[0] for b, r in aufrufe):
            melde(f"index.html: die Seite „{name}“ gehört zu keiner eingelesenen Datei")
        # Seiten schreiben nur /einlesen und /lernen, /frage liest
        if not 0 < z["ab"] <= len(aufrufe) or aufrufe[z["ab"] - 1][0] not in ("einlesen", "lernen"):
            melde(f"index.html: die Seite „{name}“ entsteht mit Befehl {z['ab']}, der keine Seiten schreibt")

    # Die Zahl der Seiten je Befehl (Feldkopf) ist die Zahl der Seiten im Ordner
    for nummer, s in enumerate(schritte, 1):
        soll = sum(1 for _, z in seiten.values() if z["ab"] <= nummer)
        if s["seiten"] != soll:
            melde(f"vorfuehrung.js: Befehl {nummer} nennt {s['seiten']} Seiten, im Baum sind es dann {soll}")
        # Jeder Beleg nennt eine Seite und eine Quelle, die es dann gibt und die leuchten
        for teil in s["antwort"]:
            if "beleg" not in teil:
                continue
            beleg = re.fullmatch(r"(.+); Quelle: (.+\.pdf), (S\.|Folie) \d+", teil["beleg"])
            if not beleg:
                melde(f"vorfuehrung.js: der Beleg „{teil['beleg']}“ hat nicht die Form „Seite; Quelle: Datei.pdf, S. 14“")
                continue
            ort, z = seiten.get(beleg.group(1), ("", None))
            if z is None or z["ab"] > nummer or z["nutzt"] != nummer:
                melde(f"vorfuehrung.js: der Beleg nennt die Seite „{beleg.group(1)}“, sie fehlt bei Befehl {nummer} oder leuchtet nicht (data-nutzt)")
            if beleg.group(2) not in quellen or not any(z2["text"] == beleg.group(2) and z2["nutzt"] == nummer for _, z2 in zeilen):
                melde(f"vorfuehrung.js: der Beleg nennt die Quelle „{beleg.group(2)}“, sie fehlt im Baum oder leuchtet nicht (data-nutzt)")

    # Baum und Netz zeigen dasselbe: jede Seite und jede Quelle ist ein Knoten
    knoten = daten["knoten"]
    im_netz = {}
    for kennung, k in knoten.items():
        if k["datei"] in im_netz:
            melde(f"vorfuehrung.js: „{k['datei']}“ steht im Netz doppelt")
        im_netz[k["datei"]] = k
    for ort, z in zeilen:
        if art(z) == "ordner":
            continue
        k = im_netz.get(z["text"])
        if k is None:
            melde(f"vorfuehrung.js: „{z['text']}“ steht im Baum, fehlt aber im Netz")
        elif (k.get("art") == "quelle") != (art(z) == "datei") or k.get("nutzt", 0) != z["nutzt"] \
                or (art(z) == "seite" and k["ab"] != z["ab"]):
            melde(f"„{z['text']}“: Baum (index.html) und Netz (vorfuehrung.js) nennen verschiedene Art, ab oder nutzt")
    for datei in im_netz:
        if datei not in quellen and datei not in seiten:
            melde(f"vorfuehrung.js: „{datei}“ steht im Netz, fehlt aber im Baum")
    for kennung, k in knoten.items():
        # Eine Quelle steht im Netz, sobald der Befehl läuft, der sie einliest
        if k.get("art") == "quelle" and (not 0 < k["ab"] <= len(aufrufe) or aufrufe[k["ab"] - 1] != ("einlesen", k["datei"])):
            melde(f"vorfuehrung.js: die Quelle {kennung} erscheint mit Befehl {k['ab']}, der sie nicht einliest")
    for von, nach, ab in daten["kanten"]:
        if von not in knoten or nach not in knoten:
            melde(f"vorfuehrung.js: die Linie {von}–{nach} nennt einen Knoten, den es nicht gibt")
        elif ab < max(knoten[von]["ab"], knoten[nach]["ab"]):
            melde(f"vorfuehrung.js: die Linie {von}–{nach} erscheint mit Befehl {ab}, bevor beide Knoten da sind")
    if all(v in knoten and n in knoten for v, n, _ in daten["kanten"]):
        for lage_name in ("hoch", "quer"):
            pruefe_netz(daten, lage_name)

    # Breit ist der Baum von Anfang an so hoch wie am Ende
    zahl = re.findall(r"--vf-zeilen:\s*(\d+)\s*;", stil)
    if zahl != [str(len(baum))]:
        melde(f"stil.css: --vf-zeilen muss die Zahl der Zeilen im Baum sein, also {len(baum)}")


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
        if datei.relative_to(ORDNER).as_posix() not in (STARTSEITE, FEHLERSEITE, *RECHTSSEITEN):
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
    pruefe_vorfuehrung(stil)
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

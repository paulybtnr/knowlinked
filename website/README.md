# Website

Die Landingpage von knowLinked unter `https://knowlinked.de`: eine einzelne, statische Seite auf Deutsch, dazu eine Fehlerseite für Adressen, die es nicht gibt, sowie Impressum und Datenschutzerklärung. Kein Build-Schritt, keine Abhängigkeiten.

| Datei | Inhalt |
|---|---|
| `index.html` | Text und Aufbau der Seite |
| `404.html` | Fehlerseite für Adressen, die es nicht gibt |
| `impressum.html` | Impressum, siehe „Impressum und Datenschutz“ |
| `datenschutz.html` | Datenschutzerklärung, siehe „Impressum und Datenschutz“ |
| `stil.css` | Gestaltung, hell und dunkel nach Einstellung des Geräts |
| `graph.js` | der Wissensgraph im Hintergrund (Canvas), mit den Begriffen aus der Sozialen Arbeit |
| `seite.js` | Wahl zwischen Mac und Windows (Zeile und Ausschnitt aus dem Terminal), Kopier-Knopf |
| `schrift/familjen-grotesk-700.woff2` | Schrift der Überschriften, siehe „Schrift“ |
| `schrift/OFL.txt` | Lizenz der Schrift (SIL Open Font License 1.1) |
| `favicon.svg` | Symbol für den Browser-Tab, eigene Fassung für 16 px |
| `favicon.ico`, `apple-touch-icon.png` | 16 und 32 px für ältere Browser, 180 px für den Home-Bildschirm |
| `zeichen.svg` | Zeichen auf dunkler Fläche, Vorlage für die Rastergrößen |
| `marke-hell.svg`, `marke-dunkel.svg` | Zeichen und Wortmarke zusammen, so steht es im Kopf der Seite |
| `wortmarke-hell.svg`, `wortmarke-dunkel.svg` | Wortmarke allein, für hellen und dunklen Grund |
| `link-vorschau.png` | Vorschaubild für geteilte Links, 1200 × 630 px |

## Ansehen

Im Ordner `website/`:

```bash
python3 -m http.server 8808
```

Dann im Browser `http://localhost:8808` öffnen. Ein Doppelklick auf `index.html` reicht nicht in jedem Browser, weil die Seite Skripte und Stil nur von der eigenen Adresse zulässt.

Die Fehlerseite steht unter `http://localhost:8808/404.html`. Dieser kleine Server zeigt sie nicht von selbst bei einer falschen Adresse; das macht erst der Webserver aus `deploy/`.

## Wissensgraph

Der Hintergrund ist ein Wiki im Zeitraffer, wie es eine Studentin der Sozialen Arbeit führen könnte. Jeder Punkt ist ein Begriff aus dem Studium. Die Begriffe stehen in Gruppen (Theorien, Methoden, Recht, Sozialwirtschaft, Psychologie und Pädagogik, Gesprächsführung, Gesellschaft, Arbeitsfelder, Studium) am Anfang von `graph.js`. Punkte einer Gruppe liegen beieinander und verbinden sich bevorzugt untereinander. Es sind nur Fachwörter, keine Namen, nichts, das nach einem echten Fall klingt.

- **Erstes Bild:** schon halb verbunden. Der Rest wächst in rund neun Sekunden dazu, danach steht das Bild.
- **Mit Maus:** Die Maus schiebt Punkte in ihrer Nähe ein Stück mit, die Kanten folgen. Die nächsten Punkte am Zeiger zeigen ihren Begriff, als Wort oder als `[[Link]]`.
- **Ohne Maus** (Handy, Tablet) und bei „Bewegung reduzieren“: Bis zu fünf Begriffe stehen von selbst, fest und ohne Bewegung.
- **Zone ohne Schleier:** Ab 60 rem Breite liegt der Schleier nur über der Textspalte, links und rechts davon steht der Graph frei. Die halbe Breite des Schleiers steht als `--graph-frei` in `stil.css`, `graph.js` liest sie von dort. Ab 68.75 rem steht die Textspalte links in einem 66 rem breiten Rahmen, rechts hat der Graph den meisten Platz; wie weit die Mitte der Spalte links der Fenstermitte liegt, steht als `--graph-versatz`. Spalte und Rahmen stehen als `--spalte` und `--rahmen`. `graph.js` rechnet kein `calc()`, deshalb stehen `--graph-frei` und `--graph-versatz` als Zahlen da; wer Spalte oder Rahmen ändert, rechnet beide neu. Die Prüfung im Repo rechnet nach.
- **Band auf Handy und Tablet:** Unter 60 rem liegt der Schleier über allem, nur zwischen Marke und Überschrift bleibt ein Band frei (`--graph-band-oben` bis `--graph-band-unten`). Dort stehen die festen Begriffe. Der Schleier läuft hier mit der Seite und schiebt sich beim Scrollen über das Band.
- **Was den Graphen verdeckt:** Elemente mit `data-graph-deckt` (die Navigation und die Beispiel-Antwort) liegen am Seitenanfang über der freien Zone. Dorthin setzt `graph.js` keine festen Begriffe.

## Schrift

Die Überschriften (`h1` bis `h3`) stehen in [Familjen Grotesk](https://github.com/Familjen-Sthlm/Familjen-Grotesk), der Fließtext in der Systemschrift des Geräts. Die Wortmarke im Kopf ist ein Bild aus derselben Schrift und braucht die Datei nicht.

- **Eine Datei, ein Schnitt:** fett (700), nur Latin-Zeichen samt Umlauten, ß, Anführungszeichen und Gedankenstrich, rund 12 KB als WOFF2. Alle Überschriften sind fett, mehr braucht die Seite nicht.
- **Kein Umspringen:** `font-display: optional` in `stil.css`. Kommt die Datei nicht im ersten Moment, bleibt die Seite bei der Systemschrift und wechselt beim Lesen nicht. Beide Seiten laden die Datei deshalb gleich im Kopf vor (`<link rel="preload">`).
- **Nur von der eigenen Adresse:** `font-src 'self'` in der Content-Security-Policy, `url()` in `stil.css` nur mit Pfad im eigenen Ordner.
- **Lizenz:** SIL Open Font License 1.1, Text in `schrift/OFL.txt`. Sie erlaubt, die Schrift mitzuliefern und zu verkleinern, solange die Lizenz dabeiliegt.

So ist die Datei entstanden (mit [fontTools](https://github.com/fonttools/fonttools) und `brotli`), aus `FamiljenGrotesk[wght].ttf` in `google/fonts`, Ordner `ofl/familjengrotesk`:

```bash
fonttools varLib.instancer "FamiljenGrotesk[wght].ttf" wght=700 --update-name-table -o fg700.ttf
pyftsubset fg700.ttf --flavor=woff2 --layout-features='*' --output-file=familjen-grotesk-700.woff2 --unicodes="U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD"
```

## Fehlerseite

`404.html` erscheint, wenn jemand eine Adresse aufruft, die es nicht gibt. Der Webserver liefert sie mit dem Status 404 unter genau dieser Adresse aus, ohne Umleitung. Daraus folgen drei Regeln:

- **Alle Pfade beginnen mit einem Schrägstrich** (`/stil.css`, `/favicon.svg`, `/graph.js`, `/schrift/…`, Link `/`). Unter einer Adresse wie `/a/b/c` würde `stil.css` sonst in `/a/b/` gesucht.
- **`noindex` und kein `rel="canonical"`.** Die Seite gehört in keinen Suchindex und gibt sich nicht als die Startseite aus.
- **Kein Schalter `data-stand`,** deshalb auch kein Link auf GitHub.

Die Seite nutzt `stil.css` und den Graphen der Landingpage mit. Die Prüfung im Repo kennt diese Regeln.

## Impressum und Datenschutz

`impressum.html` und `datenschutz.html` sind eigene Seiten im selben Rahmen wie die Startseite, ohne Graph und ohne Skript. Anbieter ist BtwoB Solutions, die Angaben gleichen dem Impressum von btwob.solutions. Name, Anschrift, Telefon und E-Mail stehen hier bewusst im Repo: Es sind die Pflichtangaben, die ein Impressum ohnehin öffentlich zeigt. Sie sind die einzigen persönlichen Daten, die in diesem Repo stehen dürfen, und werden nicht „bereinigt“. Alle Seiten verlinken beide im Fuß; die Fehlerseite mit Pfad ab der Wurzel.

Die Datenschutzerklärung beschreibt, was die Seite und der Server wirklich tun. Sie muss nachgezogen werden, wenn

- die Seite etwas von einer anderen Adresse lädt, ein Formular, ein Analyse-Werkzeug oder Speicher im Browser bekommt,
- sich am Server etwas ändert, das Daten betrifft: welche Felder das Zugriffsprotokoll schreibt, wie lange es aufbewahrt wird (heute sieben Tage), der Angriffsschutz oder der Anbieter des Servers,
- sich Anschrift oder Kontakt ändern (dann auch im Impressum).

Die Texte sind keine Rechtsberatung; der Anbieter prüft sie bei jeder Änderung selbst.

## Stand umschalten

Ganz oben in `index.html` steht am Element `<html>` der Schalter `data-stand`:

- `bald`: Das Projekt ist noch nicht öffentlich. Der große Knopf heißt „Bald verfügbar“. Die Zeilen fürs Terminal und alle Links auf GitHub bleiben verborgen, denn sie funktionieren erst mit dem öffentlichen Projekt.
- `offen`: Der Knopf heißt „Jetzt einrichten“ und führt zum Abschnitt „Einrichten“: drei Stufen, im Reiter Windows der Knopf, der die Datei zum Doppelklicken lädt, die Zeilen für Mac und Windows im Terminal-Feld und je Reiter ein gekürzter Ausschnitt dessen, was das Skript danach im Terminal zeigt. Der Ausschnitt für den Mac folgt `install/mac.sh`, der für Windows `install/windows.ps1` (Plus statt Haken, Pfad im Benutzerordner). Ändert sich die Ausgabe eines der beiden Skripte deutlich, wird sein Ausschnitt nachgezogen.

Umstellen auf `offen` erst, wenn das Projekt auf GitHub öffentlich ist.

## Was bei Änderungen am Projekt mitzieht

- **Neue Befehle:** Im Abschnitt „Was schon geht und was kommt“ wandert der Listenpunkt von „In Arbeit oder geplant“ nach „Schon da“.
- **Zeilen fürs Terminal:** Sie müssen wörtlich denen in `install/README.md` gleichen. Die Prüfung im Repo vergleicht das.
- **Datei für Windows:** Der Knopf im Reiter Windows zeigt auf die Adresse der Datei am neuesten Release. Sie muss wörtlich der in `install/README.md` gleichen, auch das vergleicht die Prüfung. Die Adresse gibt es erst, wenn eine Version veröffentlicht ist und `release-anhang.yml` die Datei angehängt hat.
- **Schritte nach der Einrichtung:** Der Abschnitt „Danach“ folgt `install/README.md`.
- **Adresse der Seite:** Sie steht im Kopf von `index.html` als `<link rel="canonical">`. Ändert sich die Adresse, ändern sich diese Zeile, `HAUPTADRESSE` in `.github/scripts/website-pruefen.py` und die Vorgaben in `deploy/`.
- **Neue Dateien:** Lädt `404.html` eine weitere Datei, liegt sie in diesem Ordner und wird mit Pfad ab der Wurzel eingebunden. Eine weitere HTML-Seite braucht eigene Regeln in `.github/scripts/website-pruefen.py`.
- **Impressum und Datenschutz:** siehe den gleichnamigen Abschnitt. Jede Änderung, die etwas Neues lädt, speichert oder abschickt, zieht `datenschutz.html` im selben Pull Request nach.

## Regeln für diese Seite

Sie gelten für alle Seiten in diesem Ordner.

- Nichts von fremden Servern: keine Schriften, Skripte, Bilder oder Zähler. Die eine Schrift liegt in `schrift/`. Die Content-Security-Policy im Kopf jeder Seite erzwingt das im Browser.
- Keine Cookies, kein Speicher im Browser, keine Formulare.
- Kein `style`-Attribut und kein Skript im Dokument, sonst sperrt die Content-Security-Policy es.
- Die Animation beachtet die Einstellung „Bewegung reduzieren“ und zeigt dann ein stehendes Bild ohne Mausreaktion.
- Farben, Schriftgrößen, Abstände und Radien stehen als Variablen am Anfang von `stil.css`, beschrieben in [DESIGN.md](../DESIGN.md) im Wurzelordner. Andere Werte gibt es daneben nicht, die Prüfung meldet sie.
- Der Akzent (Bernstein) steht nur für Quelle und Verknüpfung.
- Kein reines Weiß. Wer Farben ändert, prüft den Kontrast (mindestens 4,5 zu 1 für Text).

## Prüfung

```bash
python3 .github/scripts/website-pruefen.py
```

Aus dem Wurzelordner des Projekts. Dieselbe Prüfung läuft im Repo bei jedem Pull Request, zusammen mit einer Prüfung, ob das HTML gültig ist.

## Veröffentlichen

Der Inhalt dieses Ordners ist die fertige Seite. Er kann so, wie er ist, auf einen Webserver. `README.md` gehört nicht dazu. Wie die Seite unter `knowlinked.de` veröffentlicht wird, steht in [deploy/README.md](../deploy/README.md).

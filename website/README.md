# Website

Die Landingpage von knowLinked unter `https://knowlinked.de`: eine einzelne, statische Seite auf Deutsch, dazu eine Fehlerseite für Adressen, die es nicht gibt. Kein Build-Schritt, keine Abhängigkeiten.

| Datei | Inhalt |
|---|---|
| `index.html` | Text und Aufbau der Seite |
| `404.html` | Fehlerseite für Adressen, die es nicht gibt |
| `stil.css` | Gestaltung, hell und dunkel nach Einstellung des Geräts |
| `graph.js` | der Wissensgraph im Hintergrund (Canvas), mit den Begriffen aus der Sozialen Arbeit |
| `seite.js` | Wahl zwischen Mac und Windows, Kopier-Knopf |
| `favicon.svg` | Symbol für den Browser-Tab |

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
- **Zone ohne Schleier:** Ab 60 rem Breite liegt der Schleier nur über der Textspalte, links und rechts davon steht der Graph frei. Die halbe Breite des Schleiers steht als `--graph-frei` in `stil.css`, `graph.js` liest sie von dort. Darunter gibt es keine freie Zone und keine festen Begriffe.

## Fehlerseite

`404.html` erscheint, wenn jemand eine Adresse aufruft, die es nicht gibt. Der Webserver liefert sie mit dem Status 404 unter genau dieser Adresse aus, ohne Umleitung. Daraus folgen drei Regeln:

- **Alle Pfade beginnen mit einem Schrägstrich** (`/stil.css`, `/favicon.svg`, `/graph.js`, Link `/`). Unter einer Adresse wie `/a/b/c` würde `stil.css` sonst in `/a/b/` gesucht.
- **`noindex` und kein `rel="canonical"`.** Die Seite gehört in keinen Suchindex und gibt sich nicht als die Startseite aus.
- **Kein Schalter `data-stand`,** deshalb auch kein Link auf GitHub.

Die Seite nutzt `stil.css` und den Graphen der Landingpage mit. Die Prüfung im Repo kennt diese Regeln.

## Stand umschalten

Ganz oben in `index.html` steht am Element `<html>` der Schalter `data-stand`:

- `bald`: Das Projekt ist noch nicht öffentlich. Der große Knopf heißt „Bald verfügbar“. Die Zeilen fürs Terminal und alle Links auf GitHub bleiben verborgen, denn sie funktionieren erst mit dem öffentlichen Projekt.
- `offen`: Der Knopf heißt „Herunterladen und einrichten“ und führt zum Abschnitt „Einrichten“ mit den Zeilen für Mac und Windows.

Umstellen auf `offen` erst, wenn das Projekt auf GitHub öffentlich ist.

## Was bei Änderungen am Projekt mitzieht

- **Neue Befehle:** Im Abschnitt „Was schon geht und was kommt“ wandert der Listenpunkt von „In Arbeit oder geplant“ nach „Schon da“.
- **Zeilen fürs Terminal:** Sie müssen wörtlich denen in `install/README.md` gleichen. Die Prüfung im Repo vergleicht das.
- **Schritte nach der Einrichtung:** Der Abschnitt „Danach“ folgt `install/README.md`.
- **Adresse der Seite:** Sie steht im Kopf von `index.html` als `<link rel="canonical">`. Ändert sich die Adresse, ändern sich diese Zeile, `HAUPTADRESSE` in `.github/scripts/website-pruefen.py` und die Vorgaben in `deploy/`.
- **Neue Dateien:** Lädt `404.html` eine weitere Datei, liegt sie in diesem Ordner und wird mit Pfad ab der Wurzel eingebunden. Eine weitere HTML-Seite braucht eigene Regeln in `.github/scripts/website-pruefen.py`.
- **Impressum und Datenschutz:** Die Links im Fuß beider Seiten zeigen auf die Seiten von btwob.solutions. Die Seite läuft inzwischen unter eigener Adresse; vor dem öffentlichen Start prüfen, ob die Texte dort `knowlinked.de` nennen.

## Regeln für diese Seite

Sie gelten für `index.html` und `404.html`.

- Nichts von fremden Servern: keine Schriften, Skripte, Bilder oder Zähler. Die Content-Security-Policy im Kopf jeder Seite erzwingt das im Browser.
- Keine Cookies, kein Speicher im Browser, keine Formulare.
- Kein `style`-Attribut und kein Skript im Dokument, sonst sperrt die Content-Security-Policy es.
- Die Animation beachtet die Einstellung „Bewegung reduzieren“ und zeigt dann ein stehendes Bild ohne Mausreaktion.
- Farben stehen als Variablen am Anfang von `stil.css`. Kein reines Weiß. Wer Farben ändert, prüft den Kontrast (mindestens 4,5 zu 1 für Text).

## Prüfung

```bash
python3 .github/scripts/website-pruefen.py
```

Aus dem Wurzelordner des Projekts. Dieselbe Prüfung läuft im Repo bei jedem Pull Request, zusammen mit einer Prüfung, ob das HTML gültig ist.

## Veröffentlichen

Der Inhalt dieses Ordners ist die fertige Seite. Er kann so, wie er ist, auf einen Webserver. `README.md` gehört nicht dazu. Wie die Seite unter `knowlinked.de` veröffentlicht wird, steht in [deploy/README.md](../deploy/README.md).

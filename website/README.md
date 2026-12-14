# Website

Die Landingpage von knowLinked unter `https://knowlinked.de`: eine einzelne, statische Seite auf Deutsch. Kein Build-Schritt, keine Abhängigkeiten.

| Datei | Inhalt |
|---|---|
| `index.html` | Text und Aufbau der Seite |
| `stil.css` | Gestaltung, hell und dunkel nach Einstellung des Geräts |
| `graph.js` | der Wissensgraph im Hintergrund (Canvas) |
| `seite.js` | Wahl zwischen Mac und Windows, Kopier-Knopf |
| `favicon.svg` | Symbol für den Browser-Tab |

## Ansehen

Im Ordner `website/`:

```bash
python3 -m http.server 8808
```

Dann im Browser `http://localhost:8808` öffnen. Ein Doppelklick auf `index.html` reicht nicht in jedem Browser, weil die Seite Skripte und Stil nur von der eigenen Adresse zulässt.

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
- **Impressum und Datenschutz:** Die Links im Fuß zeigen auf die Seiten von btwob.solutions. Die Seite läuft inzwischen unter eigener Adresse; vor dem öffentlichen Start prüfen, ob die Texte dort `knowlinked.de` nennen.

## Regeln für diese Seite

- Nichts von fremden Servern: keine Schriften, Skripte, Bilder oder Zähler. Die Content-Security-Policy im Kopf von `index.html` erzwingt das im Browser.
- Keine Cookies, kein Speicher im Browser, keine Formulare.
- Kein `style`-Attribut und kein Skript im Dokument, sonst sperrt die Content-Security-Policy es.
- Die Animation beachtet die Einstellung „Bewegung reduzieren“ und zeigt dann ein stehendes Bild.
- Farben stehen als Variablen am Anfang von `stil.css`. Kein reines Weiß. Wer Farben ändert, prüft den Kontrast (mindestens 4,5 zu 1 für Text).

## Prüfung

```bash
python3 .github/scripts/website-pruefen.py
```

Aus dem Wurzelordner des Projekts. Dieselbe Prüfung läuft im Repo bei jedem Pull Request, zusammen mit einer Prüfung, ob das HTML gültig ist.

## Veröffentlichen

Der Inhalt dieses Ordners ist die fertige Seite. Er kann so, wie er ist, auf einen Webserver. `README.md` gehört nicht dazu. Wie die Seite unter `knowlinked.de` veröffentlicht wird, steht in [deploy/README.md](../deploy/README.md).

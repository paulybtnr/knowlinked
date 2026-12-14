---
name: knowlinked
version: 1
---

# DESIGN.md – knowLinked

Das Gestaltungssystem der Landingpage in `website/`. Alle Werte stehen als CSS-Variablen am Anfang von `website/stil.css`; diese Datei erklärt, wofür sie da sind. Wer an der Seite etwas ändert, liest zuerst hier und nimmt nur Variablen, die es schon gibt. Was die Seite technisch darf (keine fremden Server, Content-Security-Policy, Stand umschalten), steht in [website/README.md](website/README.md).

## Worum es geht

- **Was:** ein kostenloses, quelloffenes Setup aus Obsidian und KI fürs Studium. Aus Skripten, Folien und Altklausuren wird ein verlinktes Wiki, aus dem die KI mit Quelle antwortet.
- **Für wen:** Studierende, zuerst der Sozialen Arbeit. Kein Technik-Publikum, das Terminal ist für viele neu.
- **Die eine Aufgabe der Seite:** einrichten. Bis zum Start: verstehen, was kommt.
- **Welt des Themas:** Notizen, Quellen mit Seitenzahl, Begriffe, die miteinander verlinkt sind. Ein Wiki, das wächst.

**These:** Die Seite sieht aus wie das Wiki, das sie verspricht: Begriffe als Knoten, Verknüpfungen als Kanten, und jede Aussage hat eine Quelle.

**Signatur:** der Wissensgraph im Hintergrund mit Begriffen aus dem Studium (`website/graph.js`). Alles andere ordnet sich ihm unter und greift ihn auf: Schritte und Stufen sind Knoten an einer Kante, die verknüpften Seiten unter der Beispiel-Antwort auch.

## Farben

Zwei Farbmodi nach Einstellung des Geräts, beide warm und ohne reines Weiß. Variablen in `:root`, der helle Modus überschreibt sie in `@media (prefers-color-scheme: light)`.

| Variable | Dunkel | Hell | Rolle |
|---|---|---|---|
| `--grund` | `#15161c` | `#ece5d8` | Grund der Seite |
| `--flaeche` | `#1f2129` | `#f3ede2` | Fläche der Beispiel-Antwort, der einzigen Karte |
| `--buehne` | `#1c1d24` | `#e3dbcc` | Grund des Abschnitts Einrichten |
| `--linie` | `#3a3d49` | `#b9ae9a` | Linien, Kanten, Ränder der Knoten |
| `--text` | `#e7e2d7` | `#24232b` | Text, Marke, Vorzeile, Nummern, Knopf, Fokusring |
| `--leise` | `#b9b4a8` | `#4f4b55` | Nebentext, Fußnoten, Navigation, Listenpunkte |
| `--akzent` | `#f0b860` | `#7a4208` | Quelle und Verknüpfung, siehe unten |
| `--knopf`, `--knopf-text` | `--text` auf `--grund` | `--text` auf `--grund` | Hauptknopf, gewählter Reiter, Hauptstufe |
| `--knopf-glut` | Text, 20 % | Text, 18 % | Hof um Knopf und Hauptstufe |
| `--terminal-*` | dunkel | dunkel | Terminal-Feld, in beiden Modi dunkel wie ein echtes Terminal |
| `--graph-*` | | | Farben und Zone des Graphen, `graph.js` liest sie |

**Kontrast:** Text mindestens 4,5 zu 1 auf jedem Grund, auf dem er steht. Heute liegt der niedrigste Wert bei 5,85 zu 1 (Akzent auf der Bühne, hell). Wer eine Farbe ändert, rechnet alle Paare aus Text, Leise und Akzent gegen Grund, Fläche und Bühne nach.

**Keine zweite Farbe.** Die Gruppen des Graphen (Theorien, Methoden, Recht …) zeigen sich durch Nähe und Verbindungen, nicht durch Farbe. Eine zweite, leise Farbe gibt es bewusst nicht; käme eine dazu, gehört sie als Variable hierher und in die Tabelle.

### Die Rolle des Akzents

Bernstein heißt **Quelle und Verknüpfung**, wie der leuchtende Knoten im Graphen und der verknüpfte Knoten in Zeichen und Wortmarke. Er steht nur an:

- der Quellenangabe in der Beispiel-Antwort (`.quelle`),
- den verknüpften Seiten darunter (Knoten von `.verknuepft`),
- Links (`a`), denn ein Link ist eine Verknüpfung,
- im Graphen: dem Knoten, der aufleuchtet, und Begriffen als `[[Link]]`.

Alles andere nimmt Text oder Leise: Marke, Vorzeile, Nummern der Schritte und Stufen, Knopf, Fokusring, Listenpunkte. Wer den Akzent an eine neue Stelle setzen will, fragt sich, ob dort eine Quelle oder eine Verknüpfung steht. Wenn nicht, gehört er nicht hin.

## Schrift

- **Überschriften** (`h1` bis `h3`): Familjen Grotesk, ein Schnitt (700), aus `website/schrift/`, Variable `--titel`.
- **Fließtext:** Systemschrift des Geräts, Variable `--schrift`.
- **Terminal und Code:** `--mono`, Monospace des Systems.
- **Wortmarke:** ein Bild aus derselben Schrift, braucht die Datei nicht.

## Skalen

Schriftgröße, Abstand und Radius kommen nur aus diesen Variablen. Die Prüfung im Repo (`.github/scripts/website-pruefen.py`) meldet jeden festen Wert in `rem`, `em` oder `px` bei `font-size`, `margin`, `padding`, `gap`, `scroll-padding` und `border-radius`.

### Schriftgröße, fünf Stufen

| Variable | Wert | Wofür |
|---|---|---|
| `--groesse-klein` | 0.9375rem (15 px) | Fußnoten, Quelle, Navigation, Fuß, Terminal-Ausschnitt, die Zeile im Terminal auf schmalen Bildschirmen |
| `--groesse-normal` | 1.0625rem (17 px) | Fließtext, die Zeile im Terminal ab 44 rem |
| `--groesse-mittel` | 1.15 bis 1.35rem, fließend | Einstieg, Knopf, `h3` |
| `--groesse-titel` | 1.7 bis 2.4rem, fließend | `h2` |
| `--groesse-gross` | 2.35 bis 4.2rem, fließend | `h1` |

### Abstand, eine Stufenfolge

| Variable | Wert |
|---|---|
| `--abstand-1` | 0.25rem |
| `--abstand-2` | 0.5rem |
| `--abstand-3` | 0.75rem |
| `--abstand-4` | 1rem |
| `--abstand-5` | 1.5rem |
| `--abstand-6` | 2rem |
| `--abstand-7` | 3rem |
| `--abstand-8` | 4rem |
| `--abstand-9` | 6rem |

Fließende Abstände entstehen aus zwei Stufen, etwa `clamp(var(--abstand-6), 6vw, var(--abstand-8))` für Abschnitte. Linien und Fokusring bleiben in Pixeln (1, 2, 3 px).

### Radius, zwei Werte

| Variable | Wert | Wofür |
|---|---|---|
| `--radius-klein` | 0.5rem | Kleines: Fokusring, Reiter-Knöpfe, Kopieren, Grund hinter Navigation und Fußnote |
| `--radius-gross` | 0.9rem | Großes: Beispiel-Antwort, Knopf, Terminal-Feld, Reiter |

Knoten sind Kreise (`50 %`), das ist eine Form, kein Radius.

### Maße

| Variable | Wert | Wofür |
|---|---|---|
| `--spalte` | 46rem | Textspalte |
| `--rahmen` | 66rem | Rahmen für Kopf und Inhalt ab 68.75 rem |
| `--knoten` | 2.25rem | Knoten an Schritten und Stufen |
| `--punkt` | 0.55rem | kleine Knoten der verknüpften Seiten |

Weitere Breiten (Beispiel-Antwort 25 rem, Lesebreite des Einstiegs 38 rem, Spalten im Abschnitt Einrichten) stehen beim Bauteil, weil sie nur dort gelten.

## Layout

- Linksbündig. Ab 68.75 rem steht die Textspalte links im Rahmen, rechts davon die Beispiel-Antwort im freien Graphen.
- **Eine Karte:** Nur die Beispiel-Antwort ist eine Fläche mit Rand. „Schon da“ und „In Arbeit oder geplant“ stehen ohne Kasten in zwei Spalten mit einer Linie dazwischen (schmal untereinander, die Linie quer). „Gut zu wissen“ hat ab 44 rem drei Spalten. Das Terminal-Feld ist kein Kasten, sondern ein Terminal.
- **Einrichten** liegt als Bühne auf eigenem Grund bis an die Fensterränder.
- Trefferflächen mindestens 44 px hoch.

## Rechtsseiten

Impressum und Datenschutz (`impressum.html`, `datenschutz.html`) sind reiner Lesetext: Kopf mit Marke, eine Textspalte, Fuß. Kein Graph, kein Skript, keine Karte. Klasse `rechtsseite` am `body`, der Text steht in `.rechtstext`. `h1` nimmt dort `--groesse-titel`, die Abschnitte (`h2`) `--groesse-mittel`, damit lange Texte ruhig bleiben. Der Link der gerade offenen Seite im Fuß steht in Leise (`aria-current="page"`).

## Der Graph

- Jeder Punkt ist ein Begriff aus dem Studium, keine Namen, nichts, das nach einem echten Fall klingt. Die Liste steht am Anfang von `graph.js`.
- **Zone ohne Schleier:** Der Schleier liegt nur über der Textspalte. `--graph-frei` ist seine halbe Breite, `--graph-versatz` der Abstand seiner Mitte zur Fenstermitte. `graph.js` liest beide als Zahl und rechnet kein `calc()`, deshalb stehen sie als feste Werte da: `--graph-frei` = `--spalte` / 2 + 3.5 rem, `--graph-versatz` ab 68.75 rem = (`--spalte` − `--rahmen`) / 2. Die Prüfung im Repo rechnet beides nach.
- Unter 60 rem liegt der Schleier über allem, frei bleibt nur ein Band oben (`--graph-band-oben` bis `--graph-band-unten`).
- Elemente mit `data-graph-deckt` liegen über der freien Zone; dorthin setzt `graph.js` keine festen Begriffe.
- **Bewegung:** Aufbau in rund neun Sekunden, dann steht das Bild. Die Maus schiebt Punkte ein Stück mit und zeigt ihre Begriffe. Ohne Maus stehen bis zu fünf Begriffe fest. Bei „Bewegung reduzieren“ steht alles still, ohne Mausreaktion.
- Farben aus `--graph-punkt`, `--graph-kante`, `--graph-akzent`, `--graph-schrift`; Begriffe als `[[Link]]` in `--akzent`.

## Bewegung

Ruhig. Der Graph wächst und kommt zur Ruhe. Der Knopf bekommt beim Überfahren einen Hof wie ein Knoten (`--knopf-glut`) und hebt sich nicht an. Weiches Scrollen zu Ankern. Bei „Bewegung reduzieren“ steht alles.

## Sprache

Deutsch, Du-Form, ganze Sätze, kein Werbedeutsch. Ehrlich darüber, was schon geht und was nicht. Knöpfe sagen, was passiert („Jetzt einrichten“).

## Was die Seite nie tut

- nichts von fremden Servern laden: keine Schriften, Skripte, Bilder, Zähler,
- Cookies setzen oder im Browser speichern,
- reines Weiß zeigen,
- Inhalte mit „ · “ trennen,
- feste Werte für Schriftgröße, Abstand oder Radius neben die Skalen stellen,
- den Akzent für etwas anderes nutzen als Quelle und Verknüpfung,
- Kästen um Inhalte ziehen, die keine Karte brauchen,
- Großbuchstaben-Etiketten, Abzeichen in Pillenform, Pfeile an Knöpfen, Verläufe in Lila,
- Effekte aus Bibliotheken, Anheben beim Überfahren,
- Text unter 4,5 zu 1 Kontrast.

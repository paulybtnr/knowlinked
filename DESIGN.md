---
name: knowlinked
version: 1
---

# DESIGN.md – knowLinked

Das Gestaltungssystem der Landingpage in `website/` und, soweit es Zeichen, Wortmarke und Formen betrifft, des Einrichtungs-Fensters (`install/windows-fenster.ps1`). Alle Werte stehen als CSS-Variablen am Anfang von `website/stil.css`; diese Datei erklärt, wofür sie da sind. Wer an der Seite etwas ändert, liest zuerst hier und nimmt nur Variablen, die es schon gibt. Was die Seite technisch darf (keine fremden Server, Content-Security-Policy, Stand umschalten), steht in [website/README.md](website/README.md).

## Worum es geht

- **Was:** ein kostenloses, quelloffenes Setup aus Obsidian und KI fürs Studium. Aus Skripten, Folien und Altklausuren wird ein verlinktes Wiki, aus dem die KI mit Quelle antwortet.
- **Für wen:** Studierende, zuerst der Sozialen Arbeit. Kein Technik-Publikum, das Terminal ist für viele neu.
- **Die eine Aufgabe der Seite:** einrichten. Bis zum Start: verstehen, was kommt.
- **Welt des Themas:** Notizen, Quellen mit Seitenzahl, Begriffe, die miteinander verlinkt sind. Ein Wiki, das wächst.

**These:** Die Seite sieht aus wie das Wiki, das sie verspricht: Begriffe als Knoten, Verknüpfungen als Kanten, und jede Aussage hat eine Quelle.

**Signatur:** der Wissensgraph im Hintergrund mit Begriffen aus dem Studium (`website/graph.js`). Alles andere ordnet sich ihm unter und greift ihn auf: Die Schritte sind Knoten an einer Kante, die verknüpften Seiten unter der Beispiel-Antwort auch, und das Zeichen zeigt zwei verbundene Knoten.

## Farben

Zwei Farbmodi nach Einstellung des Geräts, beide warm und ohne reines Weiß. Variablen in `:root`, der helle Modus überschreibt sie in `@media (prefers-color-scheme: light)`.

| Variable | Dunkel | Hell | Rolle |
|---|---|---|---|
| `--grund` | `#15161c` | `#ece5d8` | Grund der Seite |
| `--flaeche` | `#1f2129` | `#f3ede2` | Fläche der Beispiel-Antwort, der einzigen Karte |
| `--buehne` | `#1c1d24` | `#e3dbcc` | Grund des Abschnitts Einrichten |
| `--linie` | `#3a3d49` | `#b9ae9a` | Linien, Kanten, Ränder der Knoten |
| `--text` | `#e7e2d7` | `#24232b` | Text, Wortmarke, Nummern, Knopf, Fokusring |
| `--leise` | `#b9b4a8` | `#4f4b55` | Nebentext, Fußnoten, nicht gewählter Reiter, Listenpunkte |
| `--akzent` | `#f0b860` | `#7a4208` | Quelle und Verknüpfung, siehe unten |
| `--knopf`, `--knopf-text` | `--text` auf `--grund` | `--text` auf `--grund` | Knopf: Fläche in Textfarbe, Schrift in der Farbe des Grunds |
| `--knopf-ueber` | `#d5cfc2` | `#3d3c47` | Fläche des Knopfs beim Überfahren, eine Stufe näher am Grund |
| `--terminal-*` | dunkel | dunkel | Terminal-Feld, in beiden Modi dunkel wie ein echtes Terminal |
| `--graph-*` | | | Farben und Zone des Graphen, `graph.js` liest sie |

**Kontrast:** Text mindestens 4,5 zu 1 auf jedem Grund, auf dem er steht. Heute liegt der niedrigste Wert bei 5,85 zu 1 (Akzent auf der Bühne, hell). Wer eine Farbe ändert, rechnet alle Paare aus Text, Leise und Akzent gegen Grund, Fläche und Bühne nach. Die Knopfschrift steht auf `--knopf` bei 13,97 zu 1 (dunkel) und 12,42 zu 1 (hell), beim Überfahren auf `--knopf-ueber` bei 11,63 zu 1 (dunkel, `#15161c` auf `#d5cfc2`) und 8,66 zu 1 (hell, `#ece5d8` auf `#3d3c47`). Die überfahrene Fläche hebt sich vom Grund mit 11,63 und 8,66 zu 1 ab, von der Bühne mit 10,82 und 7,89 zu 1.

**Keine zweite Farbe.** Die Gruppen des Graphen (Theorien, Methoden, Recht …) zeigen sich durch Nähe und Verbindungen, nicht durch Farbe. Eine zweite, leise Farbe gibt es bewusst nicht; käme eine dazu, gehört sie als Variable hierher und in die Tabelle.

### Die Rolle des Akzents

Bernstein heißt **Quelle und Verknüpfung**, wie der leuchtende Knoten im Graphen und der große Knoten in Zeichen und Wortmarke. Er steht nur an:

- der Quellenangabe in der Beispiel-Antwort (`.quelle`),
- den verknüpften Seiten darunter (Knoten von `.verknuepft`),
- Links (`a`), denn ein Link ist eine Verknüpfung,
- im Graphen: dem Knoten, der aufleuchtet, und Begriffen als `[[Link]]`.

Alles andere nimmt Text oder Leise: Wortmarke, Nummern der Schritte, Knopf, Reiter, Fokusring, Listenpunkte. Wer den Akzent an eine neue Stelle setzen will, fragt sich, ob dort eine Quelle oder eine Verknüpfung steht. Wenn nicht, gehört er nicht hin.

## Schrift

- **Eine Schrift für alles:** die Systemschrift des Geräts, Variable `--schrift`. Die Seite lädt keine Schriftdatei.
- **Überschriften** (`h1` bis `h4`): dieselbe Schrift, halbfett (600), eng gesetzt (`letter-spacing` −0,015 bis −0,035 em). Fette Überschriften (700) gibt es nicht mehr.
- **Knopf, Reiter, „Kopieren“, Titel der nachgezeichneten Dialoge:** halbfett (600).
- **Hervorhebung im Fließtext** (`strong`) und die Sprecher-Marke der Beispiel-Antwort (`.wer`): fett (700), die Vorgabe des Browsers.
- **Terminal und Code:** `--mono`, Monospace des Systems.
- **Wortmarke:** ein Bild aus Pfaden (`wortmarke-hell.svg`, `wortmarke-dunkel.svg`), gezeichnet aus Familjen Grotesk. Sie braucht keine Schriftdatei.
- **Link-Vorschau** (`link-vorschau.png`): Überschrift und Zeile stehen in Familjen Grotesk 700 wie die Wortmarke, damit im Bild keine Systemschrift des Rechners steckt, der es erzeugt hat.

## Skalen

Schriftgröße, Abstand und Radius kommen nur aus diesen Variablen. Die Prüfung im Repo (`.github/scripts/website-pruefen.py`) meldet jeden festen Wert in `rem`, `em` oder `px` bei `font-size`, `margin`, `padding`, `gap`, `scroll-padding` und `border-radius`.

### Schriftgröße, fünf Stufen

| Variable | Wert | Wofür |
|---|---|---|
| `--groesse-klein` | 0.9375rem (15 px) | Fußnoten, Quelle, Fuß, nachgezeichnete Dialoge, Terminal-Ausschnitt, die Zeile im Terminal auf schmalen Bildschirmen |
| `--groesse-normal` | 1.0625rem (17 px) | Fließtext, Knopf, `h4`, die Zeile im Terminal ab 44 rem |
| `--groesse-mittel` | 1.2 bis 1.4rem, fließend | Einstieg, `h3` |
| `--groesse-titel` | 1.9 bis 2.75rem, fließend | `h2` |
| `--groesse-gross` | 2.5 bis 4.25rem, fließend | `h1` |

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

### Radius, drei Werte

| Variable | Wert | Wofür |
|---|---|---|
| `--radius-klein` | 0.5rem | Kleines: Fokusring, Sprunglink, nachgezeichnete Dialoge |
| `--radius-gross` | 1.25rem | Flächen: Beispiel-Antwort, Terminal-Feld |
| `--radius-rund` | 62rem | Knöpfe: der Knopf und „Kopieren“. Der Wert ist größer als jede Knopfhöhe, der Browser rundet deshalb auf die halbe Höhe |

Knoten sind Kreise (`50 %`), das ist eine Form, kein Radius.

### Maße

| Variable | Wert | Wofür |
|---|---|---|
| `--kopf-hoehe` | 4.25rem, unter 60 rem 3.25rem | Höhe des Kopfs: Wortmarke 1.25 rem, darüber und darunter je 1.5 rem (schmal je 1 rem). Der erste Blick zieht sie von der Fensterhöhe ab |
| `--spalte` | 46rem | Textspalte |
| `--rahmen` | 66rem | Rahmen für Kopf und Inhalt ab 68.75 rem |
| `--knoten` | 2.25rem | Knoten an den Schritten |
| `--punkt` | 0.55rem | kleine Knoten der verknüpften Seiten |

Weitere Breiten (Beispiel-Antwort 30 rem, Überschrift des ersten Blicks 38 rem, Einstieg 30 rem, Spalten im Abschnitt Einrichten) stehen beim Bauteil, weil sie nur dort gelten. Der Knopf ist mindestens 3 rem (48 px) hoch, Reiter und „Kopieren“ mindestens 2.75 rem (44 px), die Reiter auch so breit.

## Layout

- Linksbündig. Ab 68.75 rem steht die Textspalte links im Rahmen, rechts davon der freie Graph.
- **Der erste Blick** (`.oben`) füllt das Fenster: Fensterhöhe minus `--kopf-hoehe`. Darin stehen nur die Überschrift, ein Satz und der Knopf „Jetzt einrichten“, ab 60 rem senkrecht mittig. Der Kopf darüber trägt die Wortmarke allein: keine Navigation, keine Zeile über der Überschrift, kein zweiter Link, kein Hinweis unter dem Knopf. Unter 60 rem beginnt die Überschrift 1.75 rem unter dem Band des Graphen (`--graph-band-unten` − `--abstand-5` Abstand zum Kopf, zusammen 13.25 rem von oben), dort ist der Schleier wieder dicht.
- **Drei Schritte** stehen ab 44 rem nebeneinander als Knoten an einer Kante, darunter untereinander.
- **Eine Karte:** Nur die Beispiel-Antwort ist eine Fläche mit Rand. Sie steht nach den drei Schritten im eigenen Abschnitt „So sieht eine Antwort aus“. „Schon da“ und „In Arbeit oder geplant“ stehen ohne Kasten in zwei Spalten mit einer Linie dazwischen (schmal untereinander, die Linie quer). „Gut zu wissen“ hat ab 44 rem drei Spalten. Das Terminal-Feld ist kein Kasten, sondern ein Terminal.
- **Einrichten** liegt als Bühne auf eigenem Grund bis an die Fensterränder. Oben steht der Knopf „Für Windows laden“; wer im ersten Blick „Jetzt einrichten“ klickt, sieht ihn ohne Scrollen. Die Wahl des Geräts ist ein leiser Umschalter mit Unterstrich, kein Knopf. Gefüllt sind in diesem Abschnitt nur der Knopf und „Kopieren“.
- **Ein Knopf, eine Form:** rund, Fläche in Textfarbe, Schrift halbfett in normaler Größe. Beim Überfahren wechselt nur die Fläche auf `--knopf-ueber`.
- Trefferflächen mindestens 44 px hoch, auch der Link um die Wortmarke (Bild 20 px, Innenabstand je 12 px).

## Zeichen und Wortmarke

- **Zeichen „Verknüpfung“:** zwei Knoten an einer Kante im Raster 32 mal 32. Kante `M10 21.5L21.5 11`, 3.2 breit, runde Enden, in Textfarbe. Kleiner Knoten bei 9.6/21.8 mit Radius 4.4 in Textfarbe, großer Knoten bei 21.8/10.6 mit Radius 6 in Bernstein. Kachel in der Farbe des Grunds mit Eckenradius 7.
- **Farben des Zeichens:** dunkel `#15161c`, `#e7e2d7`, `#f0b860`; hell `#ece5d8`, `#24232b`, `#a05a0c`. Die Dateien der Website nehmen die dunkle Fassung.
- **Wo das Zeichen steht:** Browser-Tab (`favicon.svg`, `favicon.ico`), App-Symbol (`apple-touch-icon.png`, aus `zeichen.svg` ohne runde Ecken, weil das Gerät sie selbst rundet), Link-Vorschau (`link-vorschau.png`) und Titelleiste des Einrichtungs-Fensters (`New-Icon` in `install/windows-fenster.ps1`).
- **Wo die Wortmarke allein steht:** im Kopf jeder Seite und in der Schiene des Einrichtungs-Fensters. Das Zeichen steht dort nicht daneben, die Wortmarke trägt die zwei Knoten schon in sich.
- Die Prüfung im Repo (Schritt „Das Zeichen im Fenster gleicht der Marke der Website“) vergleicht Wortmarke und Icon des Fensters mit `wortmarke-*.svg` und `favicon.svg`. Wer das Zeichen ändert, ändert Website und Fenster zusammen.

## Einrichtungs-Fenster

Das Fenster (`install/windows-fenster.ps1`) folgt denselben Formen in Segoe UI: Knöpfe rund, der Hauptknopf 48 Punkte hoch in normaler Schriftgröße (17), Überschriften und Nummern halbfett statt fett, das Feld mit dem Ordner mit Radius 14. Bewusst anders als auf der Seite: Die Überschrift bleibt bei 28 Punkten, damit kein Titel neu umbricht, und der kleine Knopf „Ändern“ bleibt 44 Punkte hoch.

## Rechtsseiten

Impressum und Datenschutz (`impressum.html`, `datenschutz.html`) sind reiner Lesetext: Kopf mit Wortmarke, eine Textspalte, Fuß. Kein Graph, kein Skript, keine Karte. Klasse `rechtsseite` am `body`, der Text steht in `.rechtstext`. `h1` nimmt dort `--groesse-titel`, die Abschnitte (`h2`) `--groesse-mittel`, damit lange Texte ruhig bleiben. Der Link der gerade offenen Seite im Fuß steht in Leise (`aria-current="page"`).

## Der Graph

- Jeder Punkt ist ein Begriff aus dem Studium, keine Namen, nichts, das nach einem echten Fall klingt. Die Liste steht am Anfang von `graph.js`.
- **Zone ohne Schleier:** Der Schleier liegt nur über der Textspalte. `--graph-frei` ist seine halbe Breite, `--graph-versatz` der Abstand seiner Mitte zur Fenstermitte. `graph.js` liest beide als Zahl und rechnet kein `calc()`, deshalb stehen sie als feste Werte da: `--graph-frei` = `--spalte` / 2 + 3.5 rem, `--graph-versatz` ab 68.75 rem = (`--spalte` − `--rahmen`) / 2. Die Prüfung im Repo rechnet beides nach.
- Unter 60 rem liegt der Schleier über allem, frei bleibt nur ein Band oben (`--graph-band-oben` bis `--graph-band-unten`).
- Elemente mit `data-graph-deckt` liegen über der freien Zone; dorthin setzt `graph.js` keine festen Begriffe. Seit die Beispiel-Antwort im eigenen Abschnitt steht, trägt kein Element der Seite diese Marke.
- **Bewegung:** Aufbau in rund neun Sekunden, dann steht das Bild. Die Maus schiebt Punkte ein Stück mit und zeigt ihre Begriffe. Ohne Maus stehen bis zu fünf Begriffe fest. Bei „Bewegung reduzieren“ steht alles still, ohne Mausreaktion.
- Farben aus `--graph-punkt`, `--graph-kante`, `--graph-akzent`, `--graph-schrift`; Begriffe als `[[Link]]` in `--akzent`.

## Bewegung

Ruhig. Der Graph wächst und kommt zur Ruhe. Der Knopf wechselt beim Überfahren die Fläche auf `--knopf-ueber` und hebt sich nicht an. Weiches Scrollen zu Ankern. Bei „Bewegung reduzieren“ steht alles.

## Sprache

Deutsch, Du-Form, ganze Sätze, kein Werbedeutsch. Ehrlich darüber, was schon geht und was nicht. Knöpfe sagen, was passiert („Jetzt einrichten“).

## Was die Seite nie tut

- nichts von fremden Servern laden: keine Schriften, Skripte, Bilder, Zähler; auch keine eigene Schriftdatei,
- Cookies setzen oder im Browser speichern,
- reines Weiß zeigen,
- Inhalte mit „ · “ trennen,
- feste Werte für Schriftgröße, Abstand oder Radius neben die Skalen stellen,
- den Akzent für etwas anderes nutzen als Quelle und Verknüpfung,
- Kästen um Inhalte ziehen, die keine Karte brauchen,
- Großbuchstaben-Etiketten, Abzeichen in Pillenform (rund ist nur der Knopf), Pfeile an Knöpfen, Verläufe in Lila,
- mehr als einen gefüllten Knopf im ersten Blick, fremde Marken oder Logos zeigen,
- Effekte aus Bibliotheken, Anheben beim Überfahren,
- Text unter 4,5 zu 1 Kontrast.

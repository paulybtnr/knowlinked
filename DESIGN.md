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
| `--flaeche` | `#1f2129` | `#f3ede2` | Fläche der Karten: das Feld der Vorführung und die Beispiel-Antwort |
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

- der Quellenangabe in der Beispiel-Antwort und dem Beleg unter der Aussage in der Vorführung (`.quelle`),
- den verknüpften Seiten darunter (Knoten von `.verknuepft`),
- Links (`a`), denn ein Link ist eine Verknüpfung,
- im Graphen: dem Knoten, der aufleuchtet, und Begriffen als `[[Link]]`.

Alles andere nimmt Text oder Leise: Wortmarke, Nummern der Schritte, Knopf, Reiter, Fokusring, Listenpunkte. Wer den Akzent an eine neue Stelle setzen will, fragt sich, ob dort eine Quelle oder eine Verknüpfung steht. Wenn nicht, gehört er nicht hin.

## Schrift

- **Eine Schrift für alles:** die Systemschrift des Geräts, Variable `--schrift`. Die Seite lädt keine Schriftdatei.
- **Überschriften** (`h1` bis `h4`): dieselbe Schrift, halbfett (600), eng gesetzt (`letter-spacing` −0,015 bis −0,035 em). Fette Überschriften (700) gibt es nicht mehr.
- **Knopf, Reiter, „Kopieren“, in der Vorführung unter dem Download-Knopf der Untertitel, Dateiname und Knöpfe, in der Vorführung der Satz, die Aussage und der Name der Quelle im Netz:** halbfett (600).
- **Hervorhebung im Fließtext** (`strong`, die Vorgabe des Browsers) und die Sprecher-Marke der Beispiel-Antwort (`.wer`): fett (700).
- **Terminal und Code:** `--mono`, Monospace des Systems. Ausnahme: Der Befehl im Eingabefeld der Vorführung steht in der Schrift der Seite, weil man ihn in einen Chat tippt und nicht in ein Terminal.
- **Wortmarke:** ein Bild aus Pfaden (`wortmarke-hell.svg`, `wortmarke-dunkel.svg`), gezeichnet aus Familjen Grotesk. Sie braucht keine Schriftdatei.
- **Link-Vorschau** (`link-vorschau.png`): Überschrift und Zeile stehen in Familjen Grotesk 700 wie die Wortmarke, damit im Bild keine Systemschrift des Rechners steckt, der es erzeugt hat.

## Skalen

Schriftgröße, Abstand und Radius kommen nur aus diesen Variablen. Die Prüfung im Repo (`.github/scripts/website-pruefen.py`) meldet jeden festen Wert in `rem`, `em` oder `px` bei `font-size`, `margin`, `padding`, `gap`, `scroll-padding` und `border-radius`.

### Schriftgröße, fünf Stufen

| Variable | Wert | Wofür |
|---|---|---|
| `--groesse-klein` | 0.9375rem (15 px) | Fußnoten, Quelle, Fuß, die Zeile im Terminal auf schmalen Bildschirmen, in der Vorführung die kleinen Zeilen und schmal der Befehl im Eingabefeld |
| `--groesse-normal` | 1.0625rem (17 px) | Fließtext, Knopf, `h4`, die Zeile im Terminal ab 44 rem, schmal der Untersatz der Vorführung, ab 44 rem der Befehl im Eingabefeld |
| `--groesse-mittel` | 1.2 bis 1.4rem, fließend | Einstieg, `h3`, in der Vorführung die Aussage, schmal der Satz, ab 44 rem der Untersatz |
| `--groesse-titel` | 1.9 bis 2.75rem, fließend | `h2`, ab 44 rem der Satz der Vorführung |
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
| `--radius-klein` | 0.5rem | Kleines: Fokusring, Sprunglink |
| `--radius-gross` | 1.25rem | Flächen: Feld der Vorführung und das Eingabefeld darin, Beispiel-Antwort, Terminal-Feld |
| `--radius-rund` | 62rem | Knöpfe: der Knopf und „Kopieren“. Der Wert ist größer als jede Knopfhöhe, der Browser rundet deshalb auf die halbe Höhe |

Knoten sind Kreise (`50 %`), das ist eine Form, kein Radius. Dasselbe gilt für die Punkte der Lernrunde, den runden Knopf der Vorführung und den gezeichneten Pfeil in ihrem Eingabefeld.

### Maße

| Variable | Wert | Wofür |
|---|---|---|
| `--kopf-hoehe` | 4.25rem, unter 60 rem 3.25rem | Höhe des Kopfs: Wortmarke 1.25 rem, darüber und darunter je 1.5 rem (schmal je 1 rem). Der erste Blick zieht sie von der Fensterhöhe ab |
| `--spalte` | 46rem | Textspalte |
| `--rahmen` | 66rem | Rahmen für Kopf und Inhalt ab 68.75 rem |
| `--knoten` | 2.25rem | Knoten an den Schritten |
| `--punkt` | 0.55rem | kleine Knoten der verknüpften Seiten |

Weitere Breiten (Beispiel-Antwort 30 rem, Überschrift des ersten Blicks 38 rem, Einstieg 30 rem, Spalten im Abschnitt Einrichten) stehen beim Bauteil, weil sie nur dort gelten. Der Knopf ist mindestens 3 rem (48 px) hoch, Reiter und „Kopieren“ mindestens 2.75 rem (44 px), die Reiter auch so breit. Die Reiter der Vorführung haben dieselben Maße, ihr runder Knopf misst 2.75 rem.

## Layout

- Linksbündig. Ab 68.75 rem steht die Textspalte links im Rahmen, rechts davon der freie Graph.
- **Der erste Blick** (`.oben`) füllt das Fenster: Fensterhöhe minus `--kopf-hoehe`. Darin stehen nur die Überschrift, ein Satz und der Knopf „Jetzt einrichten“, ab 60 rem senkrecht mittig. Der Kopf darüber trägt die Wortmarke allein: keine Navigation, keine Zeile über der Überschrift, kein zweiter Link, kein Hinweis unter dem Knopf. Unter 60 rem beginnt die Überschrift 1.75 rem unter dem Band des Graphen (`--graph-band-unten` − `--abstand-5` Abstand zum Kopf, zusammen 13.25 rem von oben), dort ist der Schleier wieder dicht.
- **Drei Schritte** stehen ab 44 rem nebeneinander als Knoten an einer Kante, darunter untereinander.
- **Karten nur als Bühne:** Eine Fläche mit Rand haben allein die zwei Vorführungen: das Feld von „So sieht es aus“ nach den drei Schritten und das Bild unter dem Download-Knopf (siehe unten). Ohne JavaScript steht dort die Beispiel-Antwort als einzige Karte, der Abschnitt heißt dann „So sieht eine Antwort aus“. „Schon da“ und „Kommt noch“ stehen ohne Kasten untereinander: je Punkt ein Sinnbild, ein Name und wenige Worte, ab 44 rem vier nebeneinander, schmal eine Zeile je Punkt. Was noch kommt, steht in Leise und ist gestrichelt gezeichnet; das Wort „Kommt noch“ sagt dasselbe. Die Einzelheiten liegen in einem Aufklappfeld darunter. „Gut zu wissen“ hat ab 44 rem drei Spalten. Das Terminal-Feld ist kein Kasten, sondern ein Terminal.
- **Einrichten** liegt als Bühne auf eigenem Grund bis an die Fensterränder. Oben steht der Knopf „Für Windows laden“; wer im ersten Blick „Jetzt einrichten“ klickt, sieht ihn ohne Scrollen. Die Wahl des Geräts ist ein leiser Umschalter mit Unterstrich, kein Knopf. Gefüllt sind in diesem Abschnitt nur der Knopf und „Kopieren“; die gezeichneten Knöpfe in der Vorführung darunter sind keine Bedienteile.
- **Ein Knopf, eine Form:** rund, Fläche in Textfarbe, Schrift halbfett in normaler Größe. Beim Überfahren wechselt nur die Fläche auf `--knopf-ueber`. Bewusste Ausnahme sind die Bedienteile der zwei Vorführungen (Anhalten und Abspielen, zurück, vor, „Mit Ton“): rund, mit Rand und nicht gefüllt, weil sie die Vorführung steuern und keine Handlung der Seite sind.
- Trefferflächen mindestens 44 px hoch, auch der Link um die Wortmarke (Bild 20 px, Innenabstand je 12 px).

## Vorführung

Der Abschnitt „So sieht es aus“ (`#vorfuehrung`, `vorfuehrung.js`) ist eine Bühne: ein Feld, darin ein Satz und ein Bild, darunter drei Reiter. Jeder Schritt zeigt einen Befehl und was er bringt: „Einlesen“, „Fragen“, „Lernen“. Es ist ein Beispiel ohne KI, die Fußnote sagt das.

- **Ein Feld, ein Gedanke:** Links steht der Satz des Schritts (halbfett, ab 44 rem in `--groesse-titel`) mit einem Untersatz in `--leise`. Rechts steht das Bild: oben das Eingabefeld mit dem Befehl, darunter sein Ergebnis. Unter 44 rem steht der Satz über dem Bild, der Rand links und rechts ist dort eine Stufe schmaler (`--abstand-4`), damit das Netz so groß wie möglich bleibt. Ab 68.75 rem nimmt das Feld die ganze Breite des Rahmens (`--rahmen`); Überschrift und Fußnote bleiben in der Textspalte.
- **Eingabefeld:** Der Befehl steht in einem Feld, wie man es aus KI-Chats kennt: Fläche `--grund`, Rand `--linie`, `--radius-gross`, so breit wie das Bild. Oben der Text in der Schrift der Seite (`--groesse-klein`, ab 44 rem `--groesse-normal`), darunter links ein Plus in `--leise` und rechts ein Kreis von 2 rem in Textfarbe mit einem Pfeil nach oben. Plus und Pfeil sind nur gezeichnet: keine Knöpfe, nicht in der Reihenfolge der Tastatur, für Screenreader nicht da (`aria-hidden`). Über dem Feld bleibt der Zeiger ein Pfeil (`cursor: default`), kein Textcursor. Wer sie bedienbar macht, verspricht einen Chat, den es hier nicht gibt. Das Feld erinnert an einen KI-Chat und baut keinen bestimmten nach: kein Zeichen, kein Name und keine Farbe eines Anbieters, der Pfeil steht in Textfarbe und nicht in Bernstein.
- **Eintippen:** Wird ein Schritt abgespielt, steht das Feld eine halbe Sekunde leer, die Schreibmarke (ein Strich in Textfarbe) blinkt, der Pfeil ist blass. Dann tippt sich der Befehl Zeichen für Zeichen (im Mittel 36 ms je Zeichen, leicht ungleichmäßig), die Marke steht dabei. Nach dem letzten Zeichen folgt eine kurze Pause, der Pfeil wird einmal gedrückt, die Marke verschwindet, und das Ergebnis erscheint. Getippt wird über einem unsichtbaren Platzhalter in voller Länge, das Feld hat deshalb von Anfang an seine Größe. Der Befehl bricht zwischen Wörtern um, nicht mitten im Wort. Gemessen ist das am Mac ab 320 px bei normaler Schriftgröße; dort bleiben dem längsten Wort bei 320 px nur wenige Pixel, ab 360 px ist reichlich Platz. Passt ein Wort allein nicht in die Zeile (breitere Systemschrift bei 320 px, stark vergrößerte Schrift), bricht es, statt aus dem Feld zu ragen. Die Prüfung im Repo rechnet nach, dass der längste Befehl in der ersten Hälfte des Schritts fertig ist und dass das Tippen nicht schneller als 30 ms je Zeichen wird.
- **Einmal:** Jeder Schritt tippt sich, wenn er zum ersten Mal gezeigt wird, und im Selbstlauf. Wer zu einem Schritt zurückkommt, findet den Befehl und das Ergebnis fertig vor. Neu getippt wird nur auf Wunsch: über „Nochmal abspielen“ oder mit einem zweiten Druck auf den gewählten Reiter. Wer mitten im Tippen anhält, hält die Zeit an; der Befehl tippt zu Ende und sein Ergebnis erscheint.
- **Einlesen** zeigt das Wiki als Netz, das von der Quelle aus wächst. **Fragen** zeigt eine Aussage (halbfett, `--groesse-mittel`) und darunter den Beleg in Bernstein, in der Form, die der Befehl vorschreibt. **Lernen** zeigt die erste Frage der Runde und unter einer Linie das Ergebnis „Nach der Runde“: ein Punkt je Frage (gefüllt heißt richtig, die Zahl steht daneben als Text), das schwache Thema mit Quote und der Satz, dass der Lernstand geschrieben ist. So meldet es der echte Befehl.
- **Netz:** Die Quelle ist ein Ring, Seiten sind Punkte (Themen größer als Begriffe), Linien in `--leise` mit 65 Prozent Deckkraft (mindestens 3 zu 1 zur Fläche, weil sie den Inhalt tragen). Es zeigt eine Quelle, eine Zusammenfassung, zwei Themen und drei Begriffe. Namen stehen in `--leise` mit 12.5 Einheiten des Bilds, der Name der Quelle halbfett; die Größe gehört zum Bild und nicht zur Schrift-Skala, `vorfuehrung.js` setzt sie als Attribut. Bei 375 px Fensterbreite sind das rund 11 px, bei 320 px rund 9 px, breit höchstens 19 px. Lange Namen stehen gekürzt („Zusammenfassung“, „Skript“), der ganze Name steht in den Daten und im Namen des Bilds für Screenreader. Keine Linie kreuzt einen Namen, kein Name liegt auf einem anderen, und jeder Name steht deutlich näher an seinem Punkt als an jedem anderen.
- **Nichts springt:** Die drei Sätze liegen in einer Rasterzelle übereinander, die drei Bilder ebenso. Das Feld ist immer so hoch wie der höchste Satz und das höchste Bild.
- **Reiter und runder Knopf:** Unter dem Feld stehen links die Schritte in der Form der Reiter (`role="tablist"`, Pfeiltasten, Pos1 und Ende), rechts der runde Knopf. Der Strich unter dem gewählten Reiter füllt sich, solange die Vorführung läuft. Der Knopf ist ein Kreis von 2.75 rem mit Rand in `--linie` auf `--grund` und zeigt ein Zeichen: Anhalten, Abspielen oder Nochmal. Sein Name für Screenreader wechselt mit.
- **Selbstlauf:** Ab 44 rem läuft die Vorführung einmal von selbst durch, sobald das Feld zur Hälfte im Fenster steht: 6,2 Sekunden je Schritt, nach dem dritten ist Schluss, ohne Schleife. Sie hält an, solange sich die Maus über dem Feld bewegt hat und dort liegt (ein Zeiger, der beim Scrollen nur zufällig dort ruht, zählt nicht), und sie stoppt, wenn jemand einen Reiter wählt oder mit der Tastatur ins Feld oder auf die Reiter kommt; weiter geht es dann nur über den runden Knopf. Unter 44 rem gibt es keinen Selbstlauf und keinen runden Knopf, dort wählt man die Schritte selbst.
- **Reihenfolge mit der Tastatur:** Feld, Reiter, runder Knopf, wie im Bild von oben nach unten. Der Knopf steht nicht vor dem Feld, weil der Lauf schon beim ersten Halt der Tastatur im Feld stoppt; niemand muss an ihm vorbei, um ihn anzuhalten. Das Feld ist ein `tabpanel` und selbst erreichbar. Der runde Knopf trägt ausdrücklich `tabindex="0"`, weil Safari mit der Tabulatortaste sonst nur Felder und Elemente mit `tabindex` erreicht. Solange es von selbst läuft, liest ein Screenreader die Wechsel nicht vor (`aria-live="off"`), danach schon (`polite`).
- **Bewegung:** Altes geht schnell (0,25 s), Neues kommt etwas langsamer von unten (0,5 s), das Ergebnis gestaffelt, alles mit `--weich`. Bei „Bewegung reduzieren“ gibt es keinen Selbstlauf, kein Tippen und keine Schreibmarke, jeder Stand steht sofort da.
- **Nur was es gibt:** Befehle, Namen von Seiten, die Form des Belegs und die Zahlen der Lernrunde folgen `vault-vorlage/`. Die Prüfung im Repo gleicht sie ab und rechnet das Netz nach.

## Vorführung unter dem Download-Knopf

Unter „Für Windows laden“ zeigt eine Bühne (`#ablauf`, `ablauf.js`) wie ein kurzes Video, was zu tun ist: laden, doppelt anklicken, „Ausführen“, „Jetzt einrichten“. Zu sehen ist immer nur ein Schritt.

- **Ein Bild, ein Satz:** oben das Bild in der Breite der Textspalte, darunter ein Untertitel (halbfett, `--groesse-mittel`) mit höchstens acht Wörtern. Er sagt, was man tut. Der etwas längere Text zum Vorlesen steht in `ablauf.js`. Mehr Text gibt es auf der Bühne nicht; im Bild steht nur, was man auf dem Bildschirm wiedererkennt (Knopf, Datei, Titel des Fensters). Ausnahmen und Gründe stehen im Aufklappfeld „Sieht es bei dir anders aus?“.
- **Erst der Klick, dann die Folge:** Ein gezeichneter Zeiger fährt zum Ziel und klickt (ein Ring, der Knopf gibt kurz nach), danach sieht man, was passiert. Der Zeiger setzt im nächsten Schritt dort an, wo er war, oder kommt von unten rechts.
- **Gezeichnet, nicht fotografiert:** inline SVG im Raster 320 mal 200 auf `--flaeche`, Rand `--linie`, `--radius-gross`. Fenster haben Fläche `--grund`; Unwichtiges ist ein Balken in `--linie`. Kein Zeichen, keine Farbe und kein Name eines Browsers oder von Windows, außer in der Beschriftung unseres eigenen Knopfs. Der Akzent kommt nicht vor.
- **Was gemeint ist,** trägt einen kräftigen Rand (2 Einheiten in Textfarbe) oder die gefüllte Fläche eines Knopfs. Die Datei sieht überall gleich aus und heißt wie die echte.
- **Schrift im Bild:** 13 oder 14.5 Einheiten, als Attribut am Text. Sie gehört zum Bild und nicht zur Schrift-Skala.
- **Bedienung wie bei einem Video:** unter dem Satz drei runde Knöpfe in der Form des Knopfs der Vorführung (zurück, Abspielen oder Anhalten, vor), daneben ein Strich je Schritt, der sich füllt. Am Anfang und Ende ist der Knopf ohne Wirkung gestrichelt und in `--leise`.
- **Ablauf:** startet einmal, wenn die Bühne zur Hälfte zu sehen ist, auf allen Breiten, rund 21 Sekunden, ohne Schleife. Außerhalb des Fensters steht die Zeit. Wer selbst auf Abspielen drückt, dem reicht ein Stück der Bühne. Wer den echten Knopf drückt, sieht ab dem zweiten Schritt weiter. Blättern in der Pause zeigt ein stehendes Bild kurz nach dem Klick, beim ersten Schritt mit der geladenen Datei.
- **Bewegung reduzieren:** nichts läuft, der Knopf zum Abspielen fehlt, man blättert durch die stehenden Bilder. Ohne JavaScript stehen alle vier mit ihrem Satz untereinander.
- **Ton:** vorbereitet, noch ohne Aufnahmen. Der Umschalter „Mit Ton“ steht dann in der Reihe der Knöpfe: runde Form, Fläche `--grund`, Rand `--linie`, eingeschaltet Rand in Textfarbe. Ton startet nie von allein.
- **Für Screenreader** tragen die Bilder `aria-hidden`, der Satz sagt alles Nötige.
- **Keine Code-Optik:** Wie Code sehen nur die zwei Zeilen zum Kopieren aus.
- **Ehrlich bleiben:** Der Wortlaut im Bild folgt den echten Dialogen, gekürzt. Was ein Browser zeigt, steht nur so genau da, wie es geprüft ist.

## Zeichen und Wortmarke

- **Zeichen „Verknüpfung“:** zwei Knoten an einer Kante im Raster 32 mal 32. Kante `M10 21.5L21.5 11`, 3.2 breit, runde Enden, in Textfarbe. Kleiner Knoten bei 9.6/21.8 mit Radius 4.4 in Textfarbe, großer Knoten bei 21.8/10.6 mit Radius 6 in Bernstein. Kachel in der Farbe des Grunds mit Eckenradius 7.
- **Farben des Zeichens:** dunkel `#15161c`, `#e7e2d7`, `#f0b860`; hell `#ece5d8`, `#24232b`, `#a05a0c`. Die Dateien der Website nehmen die dunkle Fassung.
- **Wo das Zeichen steht:** Browser-Tab (`favicon.svg`, `favicon.ico`), App-Symbol (`apple-touch-icon.png`, aus `zeichen.svg` ohne runde Ecken, weil das Gerät sie selbst rundet), Link-Vorschau (`link-vorschau.png`) und Titelleiste des Einrichtungs-Fensters (`New-Icon` in `install/windows-fenster.ps1`).
- **Wo die Wortmarke allein steht:** im Kopf jeder Seite und in der Schiene des Einrichtungs-Fensters. Das Zeichen steht dort nicht daneben, die Wortmarke trägt die zwei Knoten schon in sich.
- Die Prüfung im Repo (Schritt „Das Zeichen im Fenster gleicht der Marke der Website“) vergleicht Wortmarke und Icon des Fensters mit `wortmarke-*.svg` und `favicon.svg`. Wer das Zeichen ändert, ändert Website und Fenster zusammen.

## Sinnbilder

Wo ein Punkt schneller zu sehen als zu lesen ist, steht ein Sinnbild vor seinem Namen (`.sinnbild` in `stil.css`).

- **Zeichnung:** eigene inline SVG im Raster 32 mal 32, nur Linien, 1.5 Einheiten breit, runde Enden und Ecken. Gefüllt sind nur Knoten (`.voll`); wo es um das Wiki geht, stehen zwei verbundene Knoten wie im Zeichen. Kein fremder Icon-Satz, keine Emojis, keine Marken.
- **Farbe:** Textfarbe. Der Akzent bleibt Quelle und Verknüpfung.
- **Größe:** 3 rem (`--abstand-7`), überall gleich. Kein Kreis und kein Kasten darum.
- **Immer mit Text:** Der Name steht daneben oder darunter, das Bild trägt `aria-hidden`. Ein Sinnbild ist nie ein Knopf und nie die einzige Auskunft.
- **Wenig Worte:** unter dem Namen höchstens ein kurzer Satz. Was mehr braucht, steht in einem Aufklappfeld (`.mehr`) unter den Punkten.

## Einrichtungs-Fenster

Das Fenster (`install/windows-fenster.ps1`) folgt denselben Formen in Segoe UI: Knöpfe rund, der Hauptknopf 48 Punkte hoch in normaler Schriftgröße (17), Überschriften und Nummern halbfett statt fett, das Feld mit dem Ordner mit Radius 14. Bewusst anders als auf der Seite: Die Überschrift bleibt bei 28 Punkten, damit kein Titel neu umbricht, und der kleine Knopf „Ändern“ bleibt 44 Punkte hoch.

## Bilder im Studien-Ordner

Die Startseite `vault-vorlage/Start hier.md` zeigt je Schritt ein gezeichnetes Bild aus `vault-vorlage/Hilfe/Bilder/`: SVG, 640 mal 144, links ein Ding, rechts ein Ding, dazwischen eine Kante. Keine Bildschirmfotos, keine fremden Logos. Die Farben sind die der Website als feste Werte, weil ein Bild `stil.css` nicht sieht. Jedes Bild bringt seinen Grund mit (dunkel `--flaeche`, hell `--grund`) und bleibt so auf jedem Hintergrund lesbar; die helle Fassung kommt über `prefers-color-scheme`, in Obsidian folgt sie dem dort gewählten Design. Bernstein steht auch hier nur am Knoten, an dem Quelle oder Ordner verknüpft sind. Schrift im Bild ist so groß, dass sie im schmalen Fenster lesbar bleibt (mindestens 22 Einheiten).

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

Übergänge der Vorführung nutzen eine Kurve, die Variable `--weich` (`cubic-bezier(0.33, 0, 0.67, 1)`): sanft an, sanft aus, ohne Nachfedern. Wer an anderer Stelle einen Übergang braucht, nimmt dieselbe. Animationen mit `@keyframes` gibt es nur im Eingabefeld der Vorführung: die blinkende Schreibmarke (`vf-blinken`) und den einmal gedrückten Pfeil (`vf-druck`), beide nur beim Eintippen. Die Vorführung unter dem Download-Knopf zeichnet `ablauf.js` Bild für Bild nach der Zeit, damit man sie anhalten kann. Nichts davon läuft bei „Bewegung reduzieren“.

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
- Großbuchstaben-Etiketten, Abzeichen in Pillenform (rund sind nur der Knopf, der kleine Knopf zum Anhalten in der Vorführung und der gezeichnete Pfeil in ihrem Eingabefeld), Pfeile an Knöpfen (der Pfeil im Eingabefeld ist kein Knopf), Verläufe in Lila,
- mehr als einen gefüllten Knopf im ersten Blick, fremde Marken oder Logos zeigen,
- Effekte aus Bibliotheken, Anheben beim Überfahren,
- Text unter 4,5 zu 1 Kontrast.

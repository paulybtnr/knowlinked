---
name: knowlinked
version: 1
---

# DESIGN.md – knowLinked

Das Gestaltungssystem der Landingpage in `website/` und, soweit es Zeichen, Wortmarke und Formen betrifft, des Einrichtungs-Fensters (`install/windows-fenster.ps1`). Alle Werte stehen als CSS-Variablen am Anfang von `website/stil.css`; diese Datei erklärt, wofür sie da sind. Wer an der Seite etwas ändert, liest zuerst hier und nimmt nur Variablen, die es schon gibt. Was die Seite technisch darf (keine fremden Server, Content-Security-Policy, Stand umschalten), steht in [website/README.md](website/README.md).

## Worum es geht

- **Was:** ein kostenloses, quelloffenes Setup aus Obsidian und KI fürs Studium. Aus Skripten, Folien und Altklausuren wird ein verlinktes Wiki, aus dem die KI mit Quelle antwortet.
- **Für wen:** Studierende, zuerst der Sozialen Arbeit. Kein Technik-Publikum, das Terminal ist für viele neu.
- **Die eine Aufgabe der Seite:** einrichten. Der Weg dahin ist ein Pfad: Wer ihn geht, versteht Schritt für Schritt, was er tut und warum, übt die Klicks einmal und führt am Ende die Einrichtung aus.
- **Welt des Themas:** Notizen, Quellen mit Seitenzahl, Begriffe, die miteinander verlinkt sind. Ein Wiki, das wächst.

**These:** Die Seite sieht aus wie das Wiki, das sie verspricht: Begriffe als Knoten, Verknüpfungen als Kanten, und jede Aussage hat eine Quelle.

**Signatur:** der Wissensgraph der ersten Station mit Begriffen aus dem Studium (`website/graph.js`). Alles andere greift ihn auf: Der Pfad durch die Seite ist eine Kante mit einem Knoten je Station, die Schritte sind Knoten an einer Kante, die verknüpften Seiten unter der Beispiel-Antwort auch, und das Zeichen zeigt zwei verbundene Knoten.

## Farben

Zwei Farbmodi nach Einstellung des Geräts, beide warm und ohne reines Weiß. Variablen in `:root`, der helle Modus überschreibt sie in `@media (prefers-color-scheme: light)`.

| Variable | Dunkel | Hell | Rolle |
|---|---|---|---|
| `--grund` | `#15161c` | `#ece5d8` | Grund der Seite |
| `--flaeche` | `#1f2129` | `#f3ede2` | Flächen: das Eingabefeld der Szenen, das Feld der Übung, die Bilder der Einrichtung, die Beispiel-Antwort |
| `--linie` | `#3a3d49` | `#b9ae9a` | Linien, Kanten, Ränder der Knoten |
| `--text` | `#e7e2d7` | `#24232b` | Text, Wortmarke, Nummern, Knopf, Pfad, Fokusring |
| `--leise` | `#b9b4a8` | `#4f4b55` | Nebentext, Fußnoten, nicht gewählter Reiter, Listenpunkte |
| `--akzent` | `#f0b860` | `#7a4208` | Quelle und Verknüpfung, siehe unten |
| `--knopf`, `--knopf-text` | `--text` auf `--grund` | `--text` auf `--grund` | Knopf: Fläche in Textfarbe, Schrift in der Farbe des Grunds |
| `--knopf-ueber` | `#d5cfc2` | `#3d3c47` | Fläche des Knopfs beim Überfahren, eine Stufe näher am Grund |
| `--terminal-*` | dunkel | dunkel | Terminal-Feld, in beiden Modi dunkel wie ein echtes Terminal |
| `--graph-*` | | | Farben und Zone des Graphen, `graph.js` liest sie |

**Kontrast:** Text mindestens 4,5 zu 1 auf jedem Grund, auf dem er steht. Heute liegt der niedrigste Wert bei 6,42 zu 1 (Akzent auf dem Grund, hell). Wer eine Farbe ändert, rechnet alle Paare aus Text, Leise und Akzent gegen Grund und Fläche nach. Die Knopfschrift steht auf `--knopf` bei 13,97 zu 1 (dunkel) und 12,42 zu 1 (hell), beim Überfahren auf `--knopf-ueber` bei 11,63 zu 1 (dunkel, `#15161c` auf `#d5cfc2`) und 8,66 zu 1 (hell, `#ece5d8` auf `#3d3c47`). Die überfahrene Fläche hebt sich vom Grund mit 11,63 und 8,66 zu 1 ab.

**Keine zweite Farbe.** Die Gruppen des Graphen (Theorien, Methoden, Recht …) zeigen sich durch Nähe und Verbindungen, nicht durch Farbe. Eine zweite, leise Farbe gibt es bewusst nicht; käme eine dazu, gehört sie als Variable hierher und in die Tabelle.

### Die Rolle des Akzents

Bernstein heißt **Quelle und Verknüpfung**, wie der leuchtende Knoten im Graphen und der große Knoten in Zeichen und Wortmarke. Er steht nur an:

- der Quellenangabe in der Beispiel-Antwort und dem Beleg unter der Aussage bei „Fragen“ (`.quelle`),
- den verknüpften Seiten darunter (Knoten von `.verknuepft`),
- Links (`a`), denn ein Link ist eine Verknüpfung,
- dem Knoten „Dein Studium“ im Bild bei „Warum“ und seinen Linien zu den vier Beispielen,
- in der Anleitung fürs Portal der Linie vom Portal zum Studien-Ordner und der Linie zwischen Claude-App und Chrome, denn beides sind Verknüpfungen,
- in der Anleitung fürs Tablet der Linie zwischen Laptop und Tablet, auch über Dropbox, denn sie verbindet beide,
- der Linie vom Handy zum Laptop im Bild der Übergabe, denn sie ist der Link, den man sich schickt,
- im Graphen: dem Knoten, der aufleuchtet, und Begriffen als `[[Link]]`.

Alles andere nimmt Text oder Leise: Wortmarke, der Pfad mit seinen Punkten, Nummern der Schritte, Knopf, Reiter, Fokusring, Listenpunkte. Wer den Akzent an eine neue Stelle setzen will, fragt sich, ob dort eine Quelle oder eine Verknüpfung steht. Wenn nicht, gehört er nicht hin.

## Schrift

- **Eine Schrift für alles:** die Systemschrift des Geräts, Variable `--schrift`. Die Seite lädt keine Schriftdatei.
- **Überschriften** (`h1` bis `h4`): dieselbe Schrift, halbfett (600), eng gesetzt (`letter-spacing` −0,015 bis −0,035 em). Fette Überschriften (700) gibt es nicht mehr.
- **Knopf, Reiter, „Kopieren“, die Namen am Pfad, der Satz der Übung, der Untertitel unter den Bildern der Einrichtung und die Aussage bei „Fragen“:** halbfett (600).
- **Hervorhebung im Fließtext** (`strong`, die Vorgabe des Browsers) und die Sprecher-Marke der Beispiel-Antwort (`.wer`): fett (700).
- **Terminal und Code:** `--mono`, Monospace des Systems. Ausnahme: Der Befehl im Eingabefeld der Szenen steht in der Schrift der Seite, weil man ihn in einen Chat tippt und nicht in ein Terminal.
- **Wortmarke:** ein Bild aus Pfaden (`wortmarke-hell.svg`, `wortmarke-dunkel.svg`), gezeichnet aus Familjen Grotesk. Sie braucht keine Schriftdatei.
- **Link-Vorschau** (`link-vorschau.png`): Überschrift und Zeile stehen in Familjen Grotesk 700 wie die Wortmarke, damit im Bild keine Systemschrift des Rechners steckt, der es erzeugt hat.

## Skalen

Schriftgröße, Abstand und Radius kommen nur aus diesen Variablen. Die Prüfung im Repo (`.github/scripts/website-pruefen.py`) meldet jeden festen Wert in `rem`, `em` oder `px` bei `font-size`, `margin`, `padding`, `gap`, `scroll-padding` und `border-radius`.

### Schriftgröße, fünf Stufen

| Variable | Wert | Wofür |
|---|---|---|
| `--groesse-klein` | 0.9375rem (15 px) | Fußnoten, Quelle, Fuß, Namen am Pfad, Text im Fenster der Übung, die Zeile im Terminal und der Befehl im Eingabefeld auf schmalen Bildschirmen |
| `--groesse-normal` | 1.0625rem (17 px) | Fließtext, Knopf, `h4`, die Zeile im Terminal und der Befehl im Eingabefeld ab 44 rem |
| `--groesse-mittel` | 1.2 bis 1.4rem, fließend | Einstieg, `h3`, die Aussage bei „Fragen“, der Untertitel unter den Bildern der Einrichtung |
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

Fließende Abstände entstehen aus zwei Stufen, etwa `clamp(var(--abstand-6), 6vw, var(--abstand-8))`. Linien und Fokusring bleiben in Pixeln (1, 2, 3 px).

### Radius, drei Werte

| Variable | Wert | Wofür |
|---|---|---|
| `--radius-klein` | 0.5rem | Kleines: Fokusring, Sprunglink, in der Übung das Fenster und die Datei |
| `--radius-gross` | 1.25rem | Flächen: Eingabefeld der Szenen, Feld der Übung, Bilder der Einrichtung, Beispiel-Antwort, Terminal-Feld |
| `--radius-rund` | 62rem | Knöpfe: der Knopf und „Kopieren“. Der Wert ist größer als jede Knopfhöhe, der Browser rundet deshalb auf die halbe Höhe |

Knoten sind Kreise (`50 %`), das ist eine Form, kein Radius. Dasselbe gilt für die Punkte am Pfad und in der Lernrunde, die runden Knöpfe unter den Bildern der Einrichtung und den gezeichneten Pfeil im Eingabefeld.

### Maße

| Variable | Wert | Wofür |
|---|---|---|
| `--kopf-hoehe` | 4.25rem, unter 60 rem 3.25rem | Höhe des Kopfs: Wortmarke 1.25 rem, darüber und darunter je 1.5 rem (schmal je 1 rem). Der Kopf steht fest, jede Station hält diese Höhe oben frei |
| `--spalte` | 46rem | Textspalte |
| `--rahmen` | 66rem | Rahmen für Kopf und Inhalt ab 68.75 rem |
| `--knoten` | 2.25rem | Knoten an den Schritten |
| `--pfad` | 3.5rem, ab 60 rem 12rem | Platz des Pfads: schmal der Rand rechts mit den Punkten, breit die Spalte links mit den Namen |
| `--punkt` | 0.55rem | kleine Knoten der verknüpften Seiten |

Weitere Breiten (Worte einer Station 36 rem, Beispiel-Antwort und Szenen 30 rem) stehen beim Bauteil, weil sie nur dort gelten. Der Knopf ist mindestens 3 rem (48 px) hoch, Reiter, „Kopieren“, Links als Handlung und die Punkte am Pfad mindestens 2.75 rem (44 px), Reiter und Punkte auch so breit.

## Layout

Die Startseite ist ein Pfad aus zehn Stationen, durch den man scrollt oder wischt: Start, Warum, Ablegen, Was geht, Fragen, Lernen, Was du brauchst, Üben, Einrichten, Loslegen. Danach kommt „Zum Nachlesen“.

### Eine Station

- **Ein Gedanke, ein Fenster:** Jede Station füllt das Fenster und sagt eine Sache: eine Überschrift, ein bis zwei Sätze, ein Bild oder eine Handlung. Passt etwas nicht hinein, wird es kürzer oder steht unter „Zum Nachlesen“. Eine elfte Station gibt es nur, wenn dafür eine andere wegfällt.
- **Aufbau:** unter 60 rem steht das Bild über den Worten; wo das Bild eine Liste oder die Übung ist, kommen erst die Worte (`.zuerst-wort`). Ab 60 rem stehen Worte links und Bild rechts. Linksbündig, senkrecht mittig, unten immer „Weiter“.
- **„Weiter“ nennt das Ziel** („Weiter: Fragen“) und steht auf jeder Station an derselben Stelle. Der Name ist derselbe wie am Pfad.
- **Erste Station:** nur Überschrift, ein Satz und der Link „Direkt zum Einrichten“ für alle, die schon überzeugt sind. Der Graph ist ihr Bild und rollt mit ihr weg; auf den anderen Stationen steht der Grund ruhig.
- **Zum Nachlesen** (`#nachlesen`): was mehr Text braucht, in Aufklappfeldern: was schon geht, wem das Wiki gehört, Laptop und Tablet mit zwei Zeichnungen (siehe „Zeichnungen der Geräte“), Daten bei der KI, Regeln der Hochschule, Wege von Hand. Niemand muss dort hin, um einzurichten.

### Der Pfad

- **Eine Kante mit einem Knoten je Station** (`.pfad`), fest im Fenster, in Textfarbe: gegangen heißt gefüllt, die Station, auf der man ist, ist größer. Kein Bernstein, denn der Pfad ist keine Quelle und kein Link im Wiki.
- **Unter 60 rem** steht er rechts und zeigt nur Punkte, die Namen liest ein Screenreader. **Ab 60 rem** steht er links mit den Namen. In Fenstern unter 30 rem Höhe (Handy quer) fehlt er, dort reicht „Weiter“.
- **Er ist die Navigation.** Der Kopf bleibt oben stehen und trägt nur die Wortmarke, keine Links und keinen Knopf.

### Scrollen

- **Einrasten** hilft beim Ankommen und hält niemanden fest. Es gibt es nur, wenn jede Station ins Fenster passt und niemand „Bewegung reduzieren“ eingestellt hat (`pfad.js` misst das). Sonst scrollt die Seite wie jede andere.
- **Mit dem Finger** rastet der Browser ein, ein Wischen ist eine Station. **Mit Maus, Touchpad und Tastatur** scrollt man frei; wer zwischen zwei Stationen stehen bleibt, wird in seine Richtung weitergebracht. Rad und Wischen fängt kein Skript ab.
- **„Zurück“ verlässt die Seite.** „Weiter“ und die Punkte legen keinen Eintrag im Verlauf an.
- **Nichts ist versteckt:** Ohne JavaScript stehen alle Stationen untereinander, die Szenen als Beispiel-Antwort, die Einrichtung für Windows und Mac beide.

### Handy und Laptop

Einrichten geht nur am Laptop. Wo nur ein Finger und keine Maus da ist (`(hover: none) and (pointer: coarse)`), zeigt „Einrichten“ deshalb statt des Knopfs die Übergabe: „Link an mich schicken“ öffnet das Teilen-Menü des Geräts oder kopiert den Link, er führt genau zu dieser Station. Darunter steht „Du sitzt am Laptop? Zum Knopf“, falls das Gerät falsch erkannt ist. Alles davor, auch die Übung, ist auf beiden gleich.

### Flächen und Knöpfe

- **Eine Fläche mit Rand** haben nur Dinge, die in echt eine sind: das Eingabefeld, das Feld der Übung mit dem Fenster darin, die Bilder der Einrichtung, Papier und Ordner in den Zeichnungen, ohne JavaScript die Beispiel-Antwort. Text steht nie in einem Kasten. Das Terminal-Feld ist kein Kasten, sondern ein Terminal.
- **Ein Knopf, eine Form:** rund, Schrift halbfett in normaler Größe. **Gefüllt** (Fläche in Textfarbe) ist nur die Handlung der Station: der nächste Klick der Übung, „Für Windows laden“, „Link an mich schicken“. **Mit Rand** (`.knopf.leer`) ist, was nur begleitet: „Weiter“, „Nochmal“, „Abbrechen“ in der Übung. Je Station gibt es höchstens einen gefüllten Knopf, „Kopieren“ im Terminal-Feld zählt als der von Mac. Die gezeichneten Knöpfe in den Bildern der Einrichtung sind keine Bedienteile.
- Beim Überfahren wechselt nur die Fläche, gefüllt auf `--knopf-ueber`, mit Rand auf `--flaeche`.
- **Ausnahme:** Die Bedienteile unter den Bildern der Einrichtung (zurück, Abspielen, vor, „Mit Ton“) sind rund, mit Rand und nicht gefüllt.
- Die Wahl zwischen Windows und Mac ist ein leiser Umschalter mit Unterstrich, kein Knopf. Übung und Einrichtung merken sich die Wahl gemeinsam.
- Trefferflächen mindestens 44 px hoch, auch der Link um die Wortmarke (Bild 20 px, Innenabstand je 12 px).

## Warum und Was geht

Wer hier ankommt, kennt Obsidian, Wikis und Befehle für eine KI oft noch nicht. Beide Stationen zeigen deshalb Beispiele aus dem Studium und keine Technik: keine Graphen-Ansicht, kein „Wiki“, kein „Kontext“.

- **Warum** (`#warum`): In der Mitte steht der Knoten „Dein Studium“, vier Linien führen zu Notizzetteln für Fragen, Lernen, Abgaben und Fristen. Jeder Zettel nennt ein ausgedachtes Beispiel in zwei kurzen Zeilen, im Bild 13 Einheiten, der Name 14.
- **Was geht** (`#was-geht`, `.geht`): sechs Zeilen, getrennt durch `--linie`, ohne Kästen. Halbfett steht, was man davon hat (ab 60 rem `--groesse-mittel`, darunter `--groesse-normal`, bis 23 rem `--groesse-klein`), rechts klein in `--leise` der Befehl, darunter ein Satz. Name und Befehl passen auch bei 360 px in eine Zeile. „Fragen“ und „Lernen“ zeigen danach zwei davon im Einzelnen.
- **Nur was es gibt:** Jeder Befehl steht in `vault-vorlage/`, die Prüfung im Repo gleicht das ab. Fristen sind eine Liste zum Abhaken, eine Erinnerung verspricht die Seite nicht. Bei der Hausarbeit hilft die KI beim Gliedern und Gegenlesen, den Text schreibt man selbst; einen eigenen Befehl gibt es dafür nicht.

## Szenen: Fragen und Lernen

Zwei Stationen zeigen je einen Befehl und was er bringt (`#vf-frage`, `#vf-lernen`, `vorfuehrung.js`): oben das Eingabefeld, darunter das Ergebnis. Es sind ausgedachte Beispiele ohne KI, die Fußnote jeder Station sagt das.

- **Eingabefeld:** Der Befehl steht in einem Feld, wie man es aus KI-Chats kennt: Fläche `--flaeche`, Rand `--linie`, `--radius-gross`, rechts ein Kreis von 2 rem in Textfarbe mit einem Pfeil nach oben. Der Pfeil ist nur gezeichnet und für Screenreader nicht da (`aria-hidden`). Der Zeiger bleibt ein Pfeil, kein Textcursor; ein Feld zum Tippen verspräche einen Chat, den es hier nicht gibt. Das Feld baut keinen bestimmten Chat nach: kein Zeichen, kein Name und keine Farbe eines Anbieters.
- **Lernen spielt sich einmal ab,** sobald die Szene zur Hälfte zu sehen ist: Der Befehl tippt sich, der Pfeil wird gedrückt, das Ergebnis erscheint gestaffelt. Es ist nach höchstens drei Sekunden da und bleibt stehen; eine Schleife gibt es nicht und deshalb auch keinen Knopf zum Anhalten.
- **Bei „Fragen“ drückt man selbst:** Das ganze Eingabefeld ist ein Knopf, Rand `--leise`, darunter „Drück auf die Frage.“. Danach stehen Aussage (halbfett, `--groesse-mittel`) und Beleg in Bernstein da, in der Form, die der Befehl vorschreibt. Der Platz ist vorher schon frei, nichts springt.
- **Lernen** zeigt die erste Frage der Runde und unter einer Linie das Ergebnis „Nach der Runde“: ein Punkt je Frage (gefüllt heißt richtig, die Zahl steht daneben als Text), das schwache Thema mit Quote und der Satz, dass der Lernstand geschrieben ist. In kurzen schmalen Fenstern (unter 47 rem Höhe) entfällt der Befehl, das Ergebnis ist wichtiger.
- **Bewegung reduzieren:** kein Tippen, keine Schreibmarke, jeder Stand steht sofort da.
- **Nur was es gibt:** Befehle, Namen von Seiten, die Form des Belegs und die Zahlen der Lernrunde folgen `vault-vorlage/`. Die Prüfung im Repo gleicht sie ab.

## Übung

Vor dem Einrichten klickt man die vier Schritte einmal trocken durch (`#ueben`, `ueben.js`), für Windows oder Mac. Wer danach das echte Fenster sieht, kennt es schon.

- **Ein Feld, ein Stand:** Zu sehen ist immer nur der nächste Klick. Darüber steht der Satz mit „Schritt 2 von 4“, er wird auch vorgelesen. Das Feld ist immer gleich hoch.
- **Es darf aussehen wie ein Fenster,** weil man hier Klicks übt: Fläche `--grund`, Rand `--leise`, `--radius-klein`. Kein Zeichen und keine Farbe von Windows oder einem Browser. Knopf, Datei und Titel heißen wie in echt.
- **Ehrlich:** „Nur eine Übung, hier wird nichts geladen.“ steht immer dabei. Die Knöpfe laden und schicken nichts.
- **Falsch gibt es nur einmal:** „Abbrechen“ in der Rückfrage von Windows. Dann steht da, was passiert und was richtig ist, sonst ändert sich nichts. Keine Punkte, kein Lob, keine Zeit.
- **Der Schluss** zeigt, wie es in echt aussieht, wenn alles geklappt hat, und bietet „Nochmal“ an.

## Vorführung neben dem Download-Knopf

Neben „Für Windows laden“, schmal darunter, zeigt eine Bühne (`#ablauf`, `ablauf.js`) wie ein kurzes Video, was zu tun ist: laden, doppelt anklicken, „Ausführen“, „Jetzt einrichten“. Zu sehen ist immer nur ein Schritt.

- **Ein Bild, ein Satz:** oben das Bild, darunter ein Untertitel (halbfett, `--groesse-mittel`) mit höchstens acht Wörtern. Er sagt, was man tut. Der etwas längere Text zum Vorlesen steht in `ablauf.js`. Mehr Text gibt es auf der Bühne nicht; im Bild steht nur, was man auf dem Bildschirm wiedererkennt (Knopf, Datei, Titel des Fensters). Ausnahmen und Gründe stehen im Aufklappfeld „Sieht es bei dir anders aus?“.
- **Erst der Klick, dann die Folge:** Ein gezeichneter Zeiger fährt zum Ziel und klickt (ein Ring, der Knopf gibt kurz nach), danach sieht man, was passiert. Der Zeiger setzt im nächsten Schritt dort an, wo er war, oder kommt von unten rechts.
- **Gezeichnet, nicht fotografiert:** inline SVG im Raster 320 mal 200 auf `--flaeche`, Rand `--linie`, `--radius-gross`. Fenster haben Fläche `--grund`; Unwichtiges ist ein Balken in `--linie`. Kein Zeichen, keine Farbe und kein Name eines Browsers oder von Windows, außer in der Beschriftung unseres eigenen Knopfs. Der Akzent kommt nicht vor.
- **Was gemeint ist,** trägt einen kräftigen Rand (2 Einheiten in Textfarbe) oder die gefüllte Fläche eines Knopfs. Die Datei sieht überall gleich aus und heißt wie die echte.
- **Schrift im Bild:** 13 oder 14.5 Einheiten, als Attribut am Text. Sie gehört zum Bild und nicht zur Schrift-Skala.
- **Bedienung wie bei einem Video:** unter dem Satz drei runde Knöpfe von 2.75 rem mit Rand in `--linie` (zurück, Abspielen oder Anhalten, vor), daneben ein Strich je Schritt, der sich füllt. Am Anfang und Ende ist der Knopf ohne Wirkung gestrichelt und in `--leise`.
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

## Zeichnungen der Geräte

Zwei größere Zeichnungen zeigen, wie Tablet und Laptop zusammengehören: „Tablet in der Vorlesung“ und „Laptop daheim“ (`.paar` in `stil.css`). Sie stehen nur unter „Zum Nachlesen“, im Aufklappfeld „Laptop und Tablet“.

- **Zeichnung:** eigene inline SVG im Raster 240 mal 150, nur Linien in Textfarbe, 1.5 Einheiten breit, runde Enden und Ecken. Nur die Titelzeile der gezeichneten Seite ist doppelt so breit. Gefüllt sind nur Knoten (`.voll`). Kein Akzent, keine Fläche, kein Kasten, keine Bewegung.
- **Ein Paar:** Beide Geräte stehen auf derselben Tischlinie und zeigen dieselbe Seite. Leinwand, Lampe und Tasse sagen, wo man ist.
- **Breite:** wie die Spalte, höchstens 22 rem, linksbündig. Ab 44 rem stehen beide nebeneinander, darunter untereinander, das Tablet zuerst. Name (`h3` in `--groesse-normal`) und Satz (`--leise`) stehen unter der Zeichnung.
- **Keine Schrift im Bild,** keine Menschen, keine Marken, kein Merkmal eines bestimmten Geräts oder KI-Anbieters. Das Bild trägt `aria-hidden`, der Text darunter sagt das Nötige.
- **Auch ein Bild verspricht etwas:** Es zeigt nur, was ausprobiert ist. Am Tablet gibt es deshalb keinen Stift und keine Handschrift.

## Einrichtungs-Fenster

Das Fenster (`install/windows-fenster.ps1`) folgt denselben Formen in Segoe UI: Knöpfe rund, der Hauptknopf 48 Punkte hoch in normaler Schriftgröße (17), Überschriften und Nummern halbfett statt fett, das Feld mit dem Ordner mit Radius 14. Bewusst anders als auf der Seite: Die Überschrift bleibt bei 28 Punkten, damit kein Titel neu umbricht, und der kleine Knopf „Ändern“ bleibt 44 Punkte hoch.

## Bilder im Studien-Ordner

Die Startseite `vault-vorlage/Start hier.md` zeigt je Schritt ein gezeichnetes Bild aus `vault-vorlage/Hilfe/Bilder/`: SVG, 640 mal 144, links ein Ding, rechts ein Ding, dazwischen eine Kante. Keine Bildschirmfotos, keine fremden Logos. Die Farben sind die der Website als feste Werte, weil ein Bild `stil.css` nicht sieht. Jedes Bild bringt seinen Grund mit (dunkel `--flaeche`, hell `--grund`) und bleibt so auf jedem Hintergrund lesbar; die helle Fassung kommt über `prefers-color-scheme`, in Obsidian folgt sie dem dort gewählten Design. Bernstein steht auch hier nur am Knoten, an dem Quelle oder Ordner verknüpft sind. Schrift im Bild ist so groß, dass sie im schmalen Fenster lesbar bleibt (mindestens 22 Einheiten).

## Rechtsseiten

Impressum und Datenschutz (`impressum.html`, `datenschutz.html`) sind reiner Lesetext: Kopf mit Wortmarke, eine Textspalte, Fuß. Kein Graph, kein Skript, keine Karte. Klasse `rechtsseite` am `body`, der Text steht in `.rechtstext`. `h1` nimmt dort `--groesse-titel`, die Abschnitte (`h2`) `--groesse-mittel`, damit lange Texte ruhig bleiben. Der Link der gerade offenen Seite im Fuß steht in Leise (`aria-current="page"`).

## Anleitung fürs Portal

`portal.html` führt Menschen ohne IT-Erfahrung durch sieben Schritte. Klasse `anleitung` am `body`, kein Graph, kein Skript, kein Einrasten.

- **Ein Schritt, ein Bild:** eine Überschrift mit Nummer, höchstens drei kurze Absätze, eine Zeichnung. Ausnahmen stehen in einem Aufklappfeld. Unter 60 rem steht das Bild unter den Worten, darüber rechts.
- **Wo man ist** (`.ort`): Über jedem Schritt stehen „Google Chrome“ und „Claude-App“ als zwei Knoten an einer Kante, in Textfarbe. Gefüllt und halbfett ist das Programm, in dem man gerade ist. Wechselt man, sagt der erste, halbfette Satz, wohin man klickt.
- **Zeichnungen** (`.skizze`): inline SVG im Raster 360 mal 250, Schrift 13, 14 oder 18 Einheiten als Attribut. Fenster haben Fläche `--flaeche`, Unwichtiges ist ein Balken in `--linie`, der gemeinte Knopf ist gefüllt. Die Namen Google Chrome, Edge und Claude stehen hier im Bild, weil es um genau diese Programme geht; Logos nicht.
- **Beschriftung:** Jede Zeichnung sagt in `aria-label`, was zu sehen ist.

## Anleitung fürs Tablet

`tablet.html` sieht aus wie die Anleitung fürs Portal und nutzt dieselben Klassen. Anders ist:

- **Zwei Wege:** „Was möchtest du?“ führt zu „Mitschriften holen“ (drei Schritte) und „Tablet verbinden“ (sieben Schritte). Jeder Weg zählt für sich ab Schritt 1.
- **Wo man ist** (`.ort`): Die zwei Knoten heißen „Laptop“ und „Tablet“, denn hier wechselt man das Gerät. Beginnt ein Schritt am einen und endet am anderen, ist das erste gefüllt, und ein halbfetter Satz nennt den Wechsel.
- **Ein gezeigter Weg:** In den Bildern steht nur Dropbox. Andere Speicher stehen in einem Aufklappfeld.
- **Zeichnungen:** Der Laptop hat eine Tastatur-Kante, das Tablet einen Rahmen. Namen von Programmen stehen im Bild, Logos nicht.

## „So geht’s mit Claude“

`so-gehts.html` hilft nach der Einrichtung: Wer ein neues Skript, eine Klausur oder ein Referat vor sich hat, findet einen Satz für Claude. Klassen `anleitung so-gehts` am `body`, derselbe Rahmen wie die Anleitung fürs Portal, kein Graph, kein Einrasten.

- **Die Lage zuerst, der Befehl klein:** Oben steht „Was steht an?“ mit acht Links, darunter je Situation ein Abschnitt. Links stehen Überschrift, Satz, Befehl in beiden Schreibweisen (`--leise`, `--groesse-klein`) und was danach da ist, rechts ein Beispiel-Chat oder „Gut zu wissen“. Unter 60 rem steht das Rechte darunter. Die Liste aller Befehle kommt zum Schluss.
- **Der Satz** (`.satz`) steht in einem Feld wie die Eingabe eines Chats: `--flaeche`, Rand `--linie`, `--radius-gross`, halbfett in `--groesse-mittel`. „Kopieren“ hat hier nur einen Rand (`.knopf.leer`), weil es den Knopf je Situation gibt. Die Meldung erscheint darunter, ihr Platz ist frei gehalten.
- **Beispiel-Chat** (`.gespraech.bsp`): Der nächste Satz steht im Eingabefeld der Szenen (`button.vf-eingabe`), ein Druck darauf zeigt Satz und Antwort darüber. Man tippt nichts. Darunter stehen „Schritt 1 von 3“ und immer „Ausgedachtes Beispiel, hier läuft keine KI.“ Am Ende gibt es „Nochmal“. Bernstein tragen nur Belege und Wiki-Seiten.
- **Bewegung:** Eine Antwort kommt einmal von unten (`--weich`), bei „Bewegung reduzieren“ steht sie sofort da.
- **Worte:** „Wiki“ wird oben in einem Satz erklärt, „Kontext“ kommt nicht vor, Netz-Zeichnungen auch nicht. Die Seite verspricht nur, was die Befehle tun.

## Der Graph

- Jeder Punkt ist ein Begriff aus dem Studium, keine Namen, nichts, das nach einem echten Fall klingt. Die Liste steht am Anfang von `graph.js`.
- **Zone ohne Schleier:** Der Schleier liegt nur über der Textspalte. `--graph-frei` ist seine halbe Breite, `--graph-versatz` der Abstand seiner Mitte zur Fenstermitte. `graph.js` liest beide als Zahl und rechnet kein `calc()`, deshalb stehen sie als feste Werte da: `--graph-frei` = `--spalte` / 2 + 3.5 rem, `--graph-versatz` ab 68.75 rem = (`--spalte` − `--rahmen`) / 2. Die Prüfung im Repo rechnet beides nach.
- Unter 60 rem liegt der Schleier über allem, frei bleibt nur ein Band oben (`--graph-band-oben` bis `--graph-band-unten`). Auf der Startseite reicht es in Fenstern ab 47 rem Höhe bis 19 rem.
- Er gehört zur ersten Station der Startseite und rollt mit ihr weg; auf der Fehlerseite steht er fest.
- Elemente mit `data-graph-deckt` liegen über der freien Zone; dorthin setzt `graph.js` keine festen Begriffe. Seit die Beispiel-Antwort im eigenen Abschnitt steht, trägt kein Element der Seite diese Marke.
- **Bewegung:** Aufbau in rund neun Sekunden, dann steht das Bild. Die Maus schiebt Punkte ein Stück mit und zeigt ihre Begriffe. Ohne Maus stehen bis zu fünf Begriffe fest. Bei „Bewegung reduzieren“ steht alles still, ohne Mausreaktion.
- Farben aus `--graph-punkt`, `--graph-kante`, `--graph-akzent`, `--graph-schrift`; Begriffe als `[[Link]]` in `--akzent`.

## Bewegung

Ruhig. Der Graph wächst und kommt zur Ruhe. Der Knopf wechselt beim Überfahren die Fläche auf `--knopf-ueber` und hebt sich nicht an. Weiches Scrollen zu Ankern und zur nächsten Station. Bei „Bewegung reduzieren“ steht alles.

Übergänge der Szenen, der Übung und des Pfads nutzen eine Kurve, die Variable `--weich` (`cubic-bezier(0.33, 0, 0.67, 1)`): sanft an, sanft aus, ohne Nachfedern. Wer an anderer Stelle einen Übergang braucht, nimmt dieselbe. Animationen mit `@keyframes` gibt es nur im Eingabefeld der Szenen, die blinkende Schreibmarke (`vf-blinken`) und den einmal gedrückten Pfeil (`vf-druck`), beide nur beim Eintippen, und in der Übung, wo das nächste Fenster kurz von unten kommt (`ueb-auf`). Die Vorführung neben dem Download-Knopf zeichnet `ablauf.js` Bild für Bild nach der Zeit, damit man sie anhalten kann. Nichts davon läuft bei „Bewegung reduzieren“.

## Sprache

Deutsch, Du-Form, ganze Sätze, kein Werbedeutsch. Ehrlich darüber, was schon geht und was nicht. Knöpfe sagen, was passiert („Für Windows laden“).

## Was die Seite nie tut

- nichts von fremden Servern laden: keine Schriften, Skripte, Bilder, Zähler; auch keine eigene Schriftdatei,
- Cookies setzen oder im Browser speichern,
- reines Weiß zeigen,
- Inhalte mit „ · “ trennen,
- feste Werte für Schriftgröße, Abstand oder Radius neben die Skalen stellen,
- den Akzent für etwas anderes nutzen als Quelle und Verknüpfung,
- Kästen um Inhalte ziehen, die keine Karte brauchen,
- Großbuchstaben-Etiketten, Abzeichen in Pillenform (rund sind nur der Knopf, die Bedienteile unter den Bildern der Einrichtung und der gezeichnete Pfeil im Eingabefeld), Pfeile an Knöpfen (der Pfeil im Eingabefeld ist kein Knopf), Verläufe in Lila,
- mehr als einen gefüllten Knopf je Station, fremde Marken oder Logos zeigen,
- das Rad, das Wischen oder „Zurück“ abfangen,
- Effekte aus Bibliotheken, Anheben beim Überfahren,
- Text unter 4,5 zu 1 Kontrast.

# Website

Die Landingpage von knowLinked unter `https://knowlinked.de`: eine einzelne, statische Seite auf Deutsch, aufgebaut als Pfad aus zehn Stationen, dazu je eine Anleitung mit Bildern fürs Portal und fürs Tablet, die Seite „So geht’s mit Claude“ für die Zeit nach der Einrichtung, eine Fehlerseite für Adressen, die es nicht gibt, sowie Impressum und Datenschutzerklärung. Kein Build-Schritt, keine Abhängigkeiten.

| Datei | Inhalt |
|---|---|
| `index.html` | Text und Aufbau der Seite |
| `portal.html` | Anleitung mit Bildern: Google Chrome mit Claude verbinden, siehe „Anleitung fürs Portal“ |
| `tablet.html` | Anleitung mit Bildern: Mitschriften vom Tablet holen, Tablet und Laptop verbinden, siehe „Anleitung fürs Tablet“ |
| `so-gehts.html` | was man Claude nach der Einrichtung schreibt, nach Situationen, siehe „So geht’s mit Claude“ |
| `so-gehts.js` | die Knöpfe zum Kopieren und die Beispiel-Chats auf dieser Seite |
| `404.html` | Fehlerseite für Adressen, die es nicht gibt |
| `impressum.html` | Impressum, siehe „Impressum und Datenschutz“ |
| `datenschutz.html` | Datenschutzerklärung, siehe „Impressum und Datenschutz“ |
| `stil.css` | Gestaltung, hell und dunkel nach Einstellung des Geräts |
| `graph.js` | der Wissensgraph im Hintergrund (Canvas), mit den Begriffen aus der Sozialen Arbeit |
| `pfad.js` | der Pfad: aktuelle Station, Einrasten, „Weiter“ und die Punkte, siehe „Der Pfad“ |
| `vorfuehrung.js` | die Szenen der Stationen „Fragen“ und „Lernen“, siehe „Szenen“ |
| `ueben.js` | die Übung vor dem Einrichten, siehe „Übung“ |
| `seite.js` | Umschalter zwischen Windows und Mac, Link an sich selbst schicken, Hinweis nach dem Laden der Datei, Kopier-Knopf |
| `ablauf.js` | die Vorführung neben dem Knopf „Für Windows laden“ |
| `favicon.svg` | Zeichen für den Browser-Tab: zwei Knoten an einer Kante auf dunkler Kachel mit runden Ecken |
| `favicon.ico`, `apple-touch-icon.png` | 16 und 32 px für ältere Browser, 180 px für den Home-Bildschirm |
| `zeichen.svg` | dasselbe Zeichen ohne runde Ecken, Vorlage für `apple-touch-icon.png` |
| `wortmarke-hell.svg`, `wortmarke-dunkel.svg` | Wortmarke für hellen und dunklen Grund, so steht sie allein im Kopf jeder Seite |
| `link-vorschau.png` | Vorschaubild für geteilte Links, 1200 × 630 px: Wortmarke, Überschrift und das Zeichen |

Zeichen und Wortmarke sind in [DESIGN.md](../DESIGN.md) beschrieben. Das Einrichtungs-Fenster (`install/windows-fenster.ps1`) zeichnet beide nach; die Prüfung im Repo vergleicht sie mit `wortmarke-*.svg` und `favicon.svg`.

## Ansehen

Im Ordner `website/`:

```bash
python3 -m http.server 8808
```

Dann im Browser `http://localhost:8808` öffnen. Ein Doppelklick auf `index.html` reicht nicht in jedem Browser, weil die Seite Skripte und Stil nur von der eigenen Adresse zulässt.

Die Fehlerseite steht unter `http://localhost:8808/404.html`. Dieser kleine Server zeigt sie nicht von selbst bei einer falschen Adresse; das macht erst der Webserver aus `deploy/`.

## Der Pfad

Zehn Abschnitte mit der Klasse `station`, jeder so hoch wie das Fenster, danach `#nachlesen`. Wie eine Station aussieht, steht in [DESIGN.md](../DESIGN.md).

- **Reihenfolge und Namen stehen dreimal da:** als Abschnitte, als Punkte in `#pfad` und in „Weiter: …“. Die Prüfung vergleicht sie; ihre Liste heißt `STATIONEN`.
- **`#einrichten` bleibt so heißen.** Auf diese Adresse zeigt der Link, den man sich vom Handy schickt.
- **Einrasten:** `pfad.js` setzt `.rastet` ans Dokument, wenn jede Station ins Fenster passt und „Bewegung reduzieren“ aus ist. Mit dem Finger rastet dann der Browser ein (`scroll-snap-type` in `stil.css`), mit Maus, Touchpad und Tastatur bringt `pfad.js` zur nächsten Station, sobald das Scrollen zu Ende ist. `scroll-snap` gilt dort bewusst nicht: Der Browser zöge die Seite nach einer kleinen Drehung am Rad wieder zurück.
- **Während „Weiter“ fährt, ist das Einrasten aus:** `pfad.js` setzt `.faehrt` ans Dokument, bis die Seite steht. Safari auf dem iPhone sprang sonst nach jedem Knopfdruck auf die Station zurück, auf der zuletzt ein Finger eingerastet war. In Chromium sieht man den Fehler nicht. Wer am Scrollen etwas ändert, prüft deshalb im iPhone-Simulator oder am iPhone: erst wischen, dann „Weiter“ tippen.
- **Wer eine Station ändert,** sieht sie bei 375 × 632 (Handy mit Adressleiste), 768 × 1024, 1280 × 632 und 1440 × 900 an. Passt sie nicht hinein, schaltet sich das Einrasten auf der ganzen Seite ab. Bei sehr kleinen Fenstern (unter 360 × 640) ist das so gewollt.
- **Handy oder Laptop** entscheidet `stil.css` nach dem Eingabegerät, nicht nach der Breite. „Link an mich schicken“ öffnet das Teilen-Menü des Geräts oder kopiert den Link; die Seite selbst verschickt nichts.
- **Klassen:** `nur-js` und `nur-ohne-js` für Teile, die nur mit oder nur ohne JavaScript da sind, `data-nur="windows"` und `"mac"` für Teile eines Geräts.

## Anleitung fürs Portal

`portal.html` zeigt in sieben Schritten, wie man Google Chrome mit Claude verbindet, damit Claude das Portal der Uni oder Hochschule lesen kann. Der Befehl `start` schickt die Adresse in den Chat (`plugin/skills/start/portal.md`, Abschnitt 1), „Start hier“ verlinkt sie auch.

- **Erst ausrollen, dann verlassen:** Ein Merge wirkt im Chat sofort, die Seite erst nach dem Ausrollen. Wer Adresse oder Sprungmarken (`#schritt-1` bis `#schritt-7`) ändert, rollt gleich nach dem Merge aus. Alte Studien-Ordner behalten ihre Links, deshalb bleiben Adresse und Marken möglichst so.
- **Reihenfolge und Programme** stehen auch in der Tabelle in `portal.md`. Wer einen Schritt ändert, zieht sie nach.
- **Kein Skript:** Die Seite geht ohne JavaScript, man scrollt. Wer zwischen Chrome und Claude-App wechselt, findet seine Stelle wieder.
- **Knöpfe und Menüs** gehören Google und Anthropic und können sich ändern. Die Zeichnungen zeigen nur, was man wiedererkennen muss.

## Anleitung fürs Tablet

`tablet.html` folgt demselben Muster wie `portal.html`, ohne Skript. Sie zeigt zwei Wege: vorhandene Mitschriften als PDF holen (drei Schritte) und das Tablet über Remotely Save mit dem Laptop verbinden (sieben Schritte). Der Befehl `start` schickt sie am Ende der Einrichtung in den Chat (`plugin/skills/start/SKILL.md`, Abschnitte 5 und 7). Auch „Zum Nachlesen“, „Start hier“ und „Gut zu wissen“ verlinken sie.

- **Erst ausrollen, dann verlassen:** wie bei der Anleitung fürs Portal. Diese Sprungmarken bleiben gleich, alte Studien-Ordner behalten ihre Links: `#mitschriften`, `#mitschriften-1` bis `-3`, `#verbinden`, `#schritt-1` bis `#schritt-7`, `#alltag`. Sie stehen in `ANLEITUNGEN` in der Prüfung.
- **Reihenfolge und Geräte** stehen auch in der Tabelle in `start`, Abschnitt 5. Wer einen Schritt ändert, zieht sie nach.
- **Preise und Speichergrößen** (Dropbox, OneDrive, Obsidian Sync) stehen nur auf dieser Seite, Stand 29.12.2026 nach den Seiten der Anbieter. Ab und zu nachsehen.
- **Sätze an Claude,** die die Seite vorschlägt, muss `start` oder `einlesen` beantworten können.
- **Was geprüft ist:** der Weg mit Dropbox zwischen einem Windows-Laptop und einem Android-Tablet (29.12.2026). Privates OneDrive blieb bei der Anmeldung hängen. Was noch nicht geprüft ist, steht am Ende der Seite; ist es geprüft, zieht der Satz nach.
- **Remotely Save** ist ein fremdes Plugin mit englischer Oberfläche und hatte am 29.12.2026 seit etwa zwei Jahren kein Update. Ändert es sich, ändern sich die Zeichnungen.

## So geht’s mit Claude

`so-gehts.html` zeigt acht Situationen aus dem Studium, je mit einem Satz zum Kopieren. Drei davon haben einen Beispiel-Chat zum Durchklicken. Es verlinken sie die Station „Loslegen“ und „Zum Nachlesen“, im Studien-Ordner „Start hier“ und „Die Befehle“.

- **Erst ausrollen, dann verlassen:** wie bei der Anleitung fürs Portal. Adresse und Sprungmarken (`LAGEN` in der Prüfung) bleiben gleich, alte Studien-Ordner behalten ihre Links.
- **Alles steht in `so-gehts.html`,** auch die Chats. `so-gehts.js` blendet sie nur schrittweise ein. Ohne JavaScript stehen sie ganz da, und die Knöpfe fehlen. `seite.js` gehört nicht auf diese Seite, `so-gehts.js` setzt `mit-js` selbst.
- **Befehle und Sätze** vergleicht die Prüfung mit `vault-vorlage/`: Der Befehl muss da sein, und sein Satz muss wörtlich in seiner `SKILL.md` oder in „Die Befehle“ stehen. Die Liste am Ende nennt jeden Befehl genau einmal.
- **Was ein Mensch nachzieht:** ob die Beispiel-Chats und „Gut zu wissen“ noch zu den Befehlen passen, wenn sich einer ändert.

## Wissensgraph

Der Graph ist das Bild der ersten Station und rollt mit ihr weg; auf der Fehlerseite steht er fest im Hintergrund. Er ist ein Wiki im Zeitraffer, wie es eine Studentin der Sozialen Arbeit führen könnte. Jeder Punkt ist ein Begriff aus dem Studium. Die Begriffe stehen in Gruppen (Theorien, Methoden, Recht, Sozialwirtschaft, Psychologie und Pädagogik, Gesprächsführung, Gesellschaft, Arbeitsfelder, Studium) am Anfang von `graph.js`. Punkte einer Gruppe liegen beieinander und verbinden sich bevorzugt untereinander. Es sind nur Fachwörter, keine Namen, nichts, das nach einem echten Fall klingt.

- **Erstes Bild:** schon halb verbunden. Der Rest wächst in rund neun Sekunden dazu, danach steht das Bild.
- **Mit Maus:** Die Maus schiebt Punkte in ihrer Nähe ein Stück mit, die Kanten folgen. Die nächsten Punkte am Zeiger zeigen ihren Begriff, als Wort oder als `[[Link]]`.
- **Ohne Maus** (Handy, Tablet) und bei „Bewegung reduzieren“: Bis zu fünf Begriffe stehen von selbst, fest und ohne Bewegung.
- **Zone ohne Schleier:** Ab 60 rem Breite liegt der Schleier nur über der Textspalte, links und rechts davon steht der Graph frei. Die halbe Breite des Schleiers steht als `--graph-frei` in `stil.css`, `graph.js` liest sie von dort. Ab 68.75 rem steht die Textspalte links in einem 66 rem breiten Rahmen, rechts hat der Graph den meisten Platz; wie weit die Mitte der Spalte links der Fenstermitte liegt, steht als `--graph-versatz`. Spalte und Rahmen stehen als `--spalte` und `--rahmen`. `graph.js` rechnet kein `calc()`, deshalb stehen `--graph-frei` und `--graph-versatz` als Zahlen da; wer Spalte oder Rahmen ändert, rechnet beide neu. Die Prüfung im Repo rechnet nach.
- **Band auf Handy und Tablet:** Unter 60 rem liegt der Schleier über allem, nur zwischen Wortmarke und Überschrift bleibt ein Band frei (`--graph-band-oben` bis `--graph-band-unten`, auf der Startseite in hohen Fenstern größer). Dort stehen die festen Begriffe. Die Überschrift beginnt unter dem Band, kein Knoten berührt sie. Der Schleier läuft hier mit der Seite und schiebt sich beim Scrollen über das Band.
- **Was den Graphen verdeckt:** Elemente mit `data-graph-deckt` liegen am Seitenanfang über der freien Zone, dorthin setzt `graph.js` keine festen Begriffe. Heute trägt kein Element diese Marke: Die erste Station zeigt nur Worte.

## Schrift

Die ganze Seite steht in der Systemschrift des Geräts, auch die Überschriften (halbfett, eng gesetzt). Es gibt keine Schriftdatei mehr: kein `@font-face`, kein `<link rel="preload">`, kein Ordner `schrift/`. Damit springt beim Laden nichts um, und die Seite braucht eine Anfrage weniger.

- Die Wortmarke im Kopf ist ein Bild aus Pfaden, gezeichnet aus [Familjen Grotesk](https://github.com/Familjen-Sthlm/Familjen-Grotesk) (SIL Open Font License 1.1). Sie braucht keine Schriftdatei.
- `font-src 'self'` bleibt in der Content-Security-Policy stehen. Käme je wieder eine Schrift dazu, liegt sie im eigenen Ordner mit ihrer Lizenz daneben (`OFL.txt`); die Prüfung im Repo verlangt das für jede `.woff2`-Datei.

## Fehlerseite

`404.html` erscheint, wenn jemand eine Adresse aufruft, die es nicht gibt. Der Webserver liefert sie mit dem Status 404 unter genau dieser Adresse aus, ohne Umleitung. Daraus folgen drei Regeln:

- **Alle Pfade beginnen mit einem Schrägstrich** (`/stil.css`, `/favicon.svg`, `/graph.js`, `/wortmarke-dunkel.svg`, Link `/`). Unter einer Adresse wie `/a/b/c` würde `stil.css` sonst in `/a/b/` gesucht.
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

- `bald`: Das Projekt ist noch nicht öffentlich. Auf der ersten Station steht „Bald verfügbar.“, bei „Einrichten“, dass es noch nicht so weit ist. Der Knopf, die Zeilen fürs Terminal und alle Links auf GitHub bleiben verborgen, denn sie funktionieren erst mit dem öffentlichen Projekt.
- `offen`: Auf der ersten Station führt „Direkt zum Einrichten“ zur Station „Einrichten“. Dort steht am Laptop, im Reiter Windows, der Knopf „Für Windows laden“ mit der Datei zum Doppelklicken, daneben die Vorführung in vier Schritten (siehe „Vorführung neben dem Download-Knopf“), nach dem Klick der Hinweis „Die Datei ist geladen. Einmal reicht. …“, das Aufklappfeld „Sieht es bei dir anders aus?“ und das Aufklappfeld „Windows lässt die Datei nicht zu?“ mit der Zeile für PowerShell. Der Reiter Mac zeigt die Zeile fürs Terminal und in einem Aufklappfeld, was das Skript der Reihe nach tut, als Text nach `install/mac.sh`. Ändert sich dort der Ablauf, zieht der Text nach; dasselbe gilt für den Satz unter der PowerShell-Zeile und `install/windows.ps1`.

Umstellen auf `offen` erst, wenn das Projekt auf GitHub öffentlich ist.

## Was bei Änderungen am Projekt mitzieht

- **Neue Befehle:** Unter „Zum Nachlesen“, „Was schon geht“, wandert der Punkt von „Kommt noch“ (`#kommt-noch`, entfällt samt Überschrift, wenn nichts geplant ist) nach „Schon da“ und bekommt `data-befehl` mit dem Namen des Skills; darunter steht zu jedem Punkt eine Zeile. Die Prüfung im Repo vergleicht „Schon da“ mit den Befehlen in `vault-vorlage/.claude/skills/`.
- **Geänderte oder entfernte Befehle:** Auch die Station „Was geht“ (`.geht`) nennt Befehle. Die Prüfung meldet jeden, den es in der Vorlage nicht gibt; ob der Satz darunter noch stimmt, liest ein Mensch nach.
- **Befehle auf „So geht’s mit Claude“:** Ein neuer Befehl kommt dort in die Liste am Ende, ein geänderter Satz auch zu seiner Situation.
- **Zeilen fürs Terminal:** Sie müssen wörtlich denen in `install/README.md` gleichen. Die Prüfung im Repo vergleicht das.
- **Datei für Windows:** Knopf, Ziel-Adresse und Hinweis stehen zusammen im Block `#laden-windows` und lassen sich als Ganzes tauschen, falls später eine andere Datei geladen wird. Der Knopf zeigt auf die Adresse der Datei am neuesten Release. Sie muss wörtlich der in `install/README.md` gleichen, auch das vergleicht die Prüfung. Die Adresse gibt es erst, wenn eine Version veröffentlicht ist und `release-anhang.yml` die Datei angehängt hat.
- **Schritte der Einrichtung:** Übung (`#ueb-feld`), Bilder der Einrichtung und die Station „Loslegen“ folgen `install/windows-fenster.ps1`, `install/mac.sh` und `install/README.md`. Knopf und Dateiname in der Übung vergleicht die Prüfung mit dem echten Knopf, alles andere zieht ein Mensch nach.
- **Adresse der Seite:** Sie steht im Kopf von `index.html` als `<link rel="canonical">`. Ändert sich die Adresse, ändern sich diese Zeile, `HAUPTADRESSE` in `.github/scripts/website-pruefen.py` und die Vorgaben in `deploy/`.
- **Neue Dateien:** Lädt `404.html` eine weitere Datei, liegt sie in diesem Ordner und wird mit Pfad ab der Wurzel eingebunden. Eine weitere HTML-Seite braucht eigene Regeln in `.github/scripts/website-pruefen.py`.
- **Impressum und Datenschutz:** siehe den gleichnamigen Abschnitt. Jede Änderung, die etwas Neues lädt, speichert oder abschickt, zieht `datenschutz.html` im selben Pull Request nach.

## Regeln für diese Seite

Sie gelten für alle Seiten in diesem Ordner.

- Nichts von fremden Servern: keine Schriften, Skripte, Bilder oder Zähler, und keine eigene Schriftdatei. Die Content-Security-Policy im Kopf jeder Seite erzwingt das im Browser.
- Keine Cookies, kein Speicher im Browser, keine Formulare.
- Kein `style`-Attribut und kein Skript im Dokument, sonst sperrt die Content-Security-Policy es. Setzt ein Skript einen Wert am Element, dann über `style.setProperty` (so macht es `vorfuehrung.js` mit der Wartezeit `--vf-warten`); das lässt die Content-Security-Policy zu.
- Die Animation beachtet die Einstellung „Bewegung reduzieren“ und zeigt dann ein stehendes Bild ohne Mausreaktion.
- Farben, Schriftgrößen, Abstände und Radien stehen als Variablen am Anfang von `stil.css`, beschrieben in [DESIGN.md](../DESIGN.md) im Wurzelordner. Andere Werte gibt es daneben nicht, die Prüfung meldet sie.
- Der Akzent (Bernstein) steht nur für Quelle und Verknüpfung.
- Kein reines Weiß. Wer Farben ändert, prüft den Kontrast (mindestens 4,5 zu 1 für Text).

## Szenen

Zwei Stationen zeigen je einen Befehl: „Fragen“ (`/frage`) und „Lernen“ (`/lernen`). Oben steht der Befehl in einem Eingabefeld, darunter erscheint sein Ergebnis. „Lernen“ spielt sich einmal ab, bei „Fragen“ drückt man auf die Frage. Hier läuft keine KI, der Inhalt ist ausgedacht, und die Fußnote jeder Station sagt das. `vorfuehrung.js` lädt und speichert nichts.

- **Ohne JavaScript** steht bei „Fragen“ die Beispiel-Antwort, die Szene bei „Lernen“ fehlt. Was nur mit Skript gilt, trägt die Klasse `vf-mit`, was nur ohne gilt, `vf-ohne`.
- **Der Inhalt** (Befehle, Aussage und Beleg, die Lernrunde) steht im Block `DATEN` am Anfang von `vorfuehrung.js`. Der Block ist reines JSON zwischen den Marken `DATEN-ANFANG` und `DATEN-ENDE`, weil die Prüfung ihn liest. Überschriften und Sätze stehen in `index.html`.
- **Nur was die Vorlage wirklich tut:** Befehle gibt es in `vault-vorlage/.claude/skills/`. Seitennamen haben keine Umlaute, `/frage` belegt die Aussage in der Form „Seite; Quelle: Datei, Stelle“, `/lernen` fragt fünf Fragen je Runde und meldet danach, wie viele richtig waren und welches Thema schwach ist (unter 70 Prozent). Wer die Befehle ändert, zieht die Szenen nach.
- **Das Eingabefeld:** Der Pfeil ist gezeichnet und trägt `aria-hidden`. Nur bei „Fragen“ ist das ganze Feld ein Knopf. Die Prüfung meldet, wenn das Skript einen weiteren Knopf oder ein Feld zum Tippen baut. Kein Zeichen, kein Name und keine Farbe eines Anbieters.
- **Eintippen:** `vorlauf` (Feld leer, Schreibmarke blinkt), `tippen` (Zeit je Zeichen, im Mittel) und `nachlauf` (Pause vor dem Abschicken) stehen in den Daten, in Millisekunden. Die Prüfung rechnet nach, dass der längste Befehl nach höchstens drei Sekunden abgeschickt ist; unter 30 ms je Zeichen sieht man das Tippen nicht mehr. Bei „Bewegung reduzieren“ tippt nichts.

## Übung

Alle Stände stehen in `index.html` als `.ueb-stand` mit `data-uebung` (`windows` oder `mac`) und dem Satz darüber (`data-satz`), `ueben.js` zeigt immer genau einen. `data-weiter` trägt der richtige Knopf, `data-falsch` der falsche. Die Übung lädt nichts und hat keine Links. Die Prüfung verlangt je Gerät vier Schritte und einen Schluss und vergleicht Knopf und Dateiname mit der echten Einrichtung. Ohne JavaScript fehlt das Feld, ein Satz verweist auf die Bilder bei „Einrichten“.

## Vorführung neben dem Download-Knopf

Vier Schritte, je ein Bild und ein Satz (`#ablauf` in `index.html`), abgespielt von `ablauf.js`. Wie sie aussieht, steht in [DESIGN.md](../DESIGN.md).

- **Der Inhalt steht an zwei Stellen:** die Zeichnungen und Untertitel in `index.html`, Zeiten, Weg des Zeigers, Klicks, Untertitel und Sprechtext im Block `DATEN` in `ablauf.js` (reines JSON). Die Prüfung vergleicht die Untertitel an beiden Stellen.
- **Alles hängt an der Zeit:** `malen(n, t)` zeichnet Schritt n so, wie er nach t Millisekunden aussieht. Es gibt keine Animation im CSS, die weiterlaufen könnte. Das Bild in `index.html` zeigt denselben Augenblick wie `stand` in den Daten; wer das eine ändert, zieht das andere nach.
- **Ton:** eine Aufnahme je Schritt, `website/ton/ablauf-1.mp3` bis `ablauf-4.mp3`: MP3, Mono, 44,1 kHz, 96 kbit/s, je höchstens 150 KB und nicht länger als `sprechzeit`. Der Text zum Vorlesen steht als `sprechtext` in den Daten. Noch fehlen die Dateien. Zum Einschalten die vier Dateien ablegen und in `ablauf.js` bei jedem Schritt `"ton": null` durch `"ton": "ton/ablauf-1.mp3"` (und so weiter) ersetzen; dann erscheint der Knopf „Mit Ton“. Ton startet nie von allein und lädt erst beim Druck auf den Knopf. Mit Ton gibt die Aufnahme die Zeit vor, ein Schritt wartet, bis sie zu Ende ist. Wer spricht, ist noch offen; bis dahin bleibt die Vorführung stumm. Vor dem Ausrollen prüfen, dass der Webserver `.mp3` als `audio/mpeg` ausliefert und seine eigenen Kopfzeilen `media-src 'self'` erlauben.
- **Was die Prüfung meldet:** falscher Dateiname oder Knopf, Namen von Anbietern im Bild, mehr als acht Wörter je Satz, mehr als 30 Sekunden, Zeiten außerhalb des Schritts, einen Klick, der nichts trifft, und jede nachgestellte Ausgabe eines Terminals (`<pre>`).
- **Was ein Mensch nachzieht:** das Fenster im vierten Bild, wenn sich `install/windows-fenster.ps1` sichtbar ändert, und den Text zu den Browsern, wenn ein weiterer am echten Gerät geprüft ist.

## Hilfsdatei für den Test

`test/knowLinked-zuruecksetzen.cmd` setzt einen Windows-Rechner für einen frischen Test der Einrichtung zurück. Sie ist auf keiner Seite verlinkt. Die Datei fragt vor jedem Schritt: Studien-Ordner in den Papierkorb, Obsidian deinstallieren, Einstellungen von Obsidian in den Papierkorb, auf Wunsch die Claude-App entfernen. Chats, Konto und Daten von Claude fasst sie nicht an. Nur ASCII und CRLF; die Prüfung meldet beides.

## Prüfung

```bash
python3 .github/scripts/website-pruefen.py
```

Aus dem Wurzelordner des Projekts. Dieselbe Prüfung läuft im Repo bei jedem Pull Request, zusammen mit einer Prüfung, ob das HTML gültig ist.

## Veröffentlichen

Der Inhalt dieses Ordners ist die fertige Seite. Er kann so, wie er ist, auf einen Webserver. `README.md` gehört nicht dazu. Wie die Seite unter `knowlinked.de` veröffentlicht wird, steht in [deploy/README.md](../deploy/README.md).

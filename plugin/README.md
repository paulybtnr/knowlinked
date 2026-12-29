# knowLinked-Befehle

Die Befehle für den Studien-Ordner. Sie sind Skills, also Anleitungen in Markdown, ohne Skripte, und brauchen unter Windows weder WSL noch Python. Der Studien-Ordner bringt sie mit, zu installieren ist nichts. Der Ordner `plugin/` enthält dieselben Skills zusätzlich als Plugin für Claude; das ist der zweite Weg, siehe [Als Plugin in Claude](#als-plugin-in-claude-zweiter-weg).

| Befehl | Was er tut |
|---|---|
| `start` | Einrichtung: liest mit Erlaubnis das Hochschulportal in Etappen (siehe [Portal](#portal-beim-einrichten)) oder fragt ab: Studiengang, Semester, Fächer. Holt den Studienführer des Studiengangs (siehe [Studienführer](#studienführer)). Legt Semester- und Fach-Ordner mit Fach-Notiz an. Fragt am Ende einmal nach dem Tablet und hilft beim Verbinden ([Anleitung mit Bildern](https://knowlinked.de/tablet.html)). Sieht auf Zuruf in der Studienmail nach Terminen (siehe [Studienmail](#studienmail)). |
| `einlesen` | Skript, Folien, PDF, Foto oder Mitschrift wird zu Wiki-Seiten mit Quellenangabe. Das Original bleibt unverändert. |
| `frage` | Antwort aus dem eigenen Wiki, mit Verweis auf Wiki-Seite und Quelle. |
| `lernen` | Abfrage im Chat zu einem Fach oder Thema, mit sofortiger Rückmeldung und Verweis auf die Wiki-Seite. Führt den Lernstand des Fachs, fragt schwache Themen bevorzugt und schreibt auf Wunsch Karteikarten. |
| `klausur` | Probeklausur aus dem eigenen Stoff, im Aufbau der vorhandenen Altklausuren, mit Auswertung. |
| `paket` | Wissenspakete, also Lernmaterial, das andere geteilt haben: `sortieren` für eine Sammlung mit Zusammenfassungen und alten Klausuren, `merken`, `holen` und `aktualisieren` für Notizen, `einarbeiten` für beide. Einarbeiten zeigt erst den Lücken-Abgleich und ändert das Wiki nur nach Bestätigung, jede Stelle mit Herkunftsvermerk. |
| `chats` | Uni-Wissen aus alten Chats mit ChatGPT oder Claude: sortiert die importierten Chats nach Fach, übernimmt nur ausgewählte, jede Aussage mit Chat-Vermerk. Den Export packt das Obsidian-Plugin Nexus AI Chat Importer aus. |
| `stundenplan` | Kurse, Stundenplan und Fristen eines Semesters: liest die Uni-Seite über Claude in Chrome (die Person meldet sich selbst an) oder ersatzweise Modulhandbuch (PDF) und Stundenplan (Screenshot) aus `Quellen/`. Füllt die Fach-Notizen, legt Stundenplan und Fristen an und zeigt je Fach, welche Lerninhalte im Wiki noch fehlen. |
| `praesentation` | PowerPoint-Datei aus dem eigenen Wiki: zeigt erst einen Folienplan mit Quelle je Folie und baut nach dem Ja eine `.pptx` zum Weiterbearbeiten, siehe [Präsentation](#präsentation). |

## Aufruf

| KI | Aufruf | Woher die Befehle kommen |
|---|---|---|
| Claude (Code-Tab der Desktop-App, Claude Code) | `/start`, `/einlesen`, `/frage`, `/lernen`, `/klausur`, `/paket`, `/chats`, `/stundenplan`, `/praesentation` | Ordner `.claude/skills/` in der Vorlage |
| ChatGPT/Codex | `$start`, `$einlesen`, `$frage`, `$lernen`, `$klausur`, `$paket`, `$chats`, `$stundenplan`, `$praesentation` oder Auswahl über `/skills` | Ordner `.agents/skills/` in der Vorlage |

Ohne Befehl geht es auch: Ein Satz wie „lies das neue Skript ein“ genügt, die Abläufe stehen zusätzlich in der Regeldatei des Studien-Ordners.

## Lernstand und Karteikarten

- Der Lernstand eines Fachs steht in `Wiki/Lernen/Lernstand <Fach>.md`: pro Thema, wann zuletzt gefragt, wie oft gefragt und wie oft richtig. Themen mit einer Trefferquote unter 70 Prozent gelten als schwach und kommen beim Abfragen zuerst dran.
- Karteikarten stehen in `Wiki/Lernen/Karteikarten <Fach>.md`, eine Karte pro Zeile im Format `Frage::Antwort` des Obsidian-Plugins [Spaced Repetition](https://github.com/st3v3nmw/obsidian-spaced-repetition). Wer sie ohne KI wiederholen will, installiert dieses Plugin selbst in Obsidian; der Tag `flashcards` im Kopf der Notiz passt zu dessen Standardeinstellung.
- Probeklausuren liegen in `03-Klausuren/<Fach>/`, die Auswertung steht am Ende derselben Notiz.

## Wissenspakete

Ein **Wissenspaket** ist Lernmaterial, das andere mit dir geteilt haben: entweder selbst geschriebene Notizen oder eine Sammlung mit Zusammenfassungen und alten Klausuren. Das Format für Notizen, ein Beispielpaket und ein Prüfpaket stehen in [`wissenspakete/`](../wissenspakete/README.md).

| Aufruf (Claude, in Codex mit `$paket`) | Was passiert |
|---|---|
| `/paket merken <Adresse>` | Eintrag in der Notiz `Pakete.md` im Studien-Ordner. Es wird nichts geladen. |
| `/paket holen` | Das Paket kommt nach `Pakete/<Name>/`, getrennt vom eigenen Wiki. Git ist nicht nötig; ein privates Repo lädt die Person selbst im Browser als ZIP. |
| `/paket einarbeiten` | Lücken-Abgleich, danach nach Bestätigung ins eigene Wiki, jede Stelle mit Herkunftsvermerk. |
| `/paket aktualisieren` | Vergleich des gemerkten Stands mit dem Repo. |
| `/paket sortieren` | Eine geteilte Sammlung, die als ZIP oder Ordner in `Pakete/` liegt: Die KI prüft sie, zeigt einen Sortierplan und legt nach dem Ja ab, Altklausuren nach `Quellen/<Fach>/Geteilte Altklausuren/`, alles andere nach `Pakete/Sammlung <Name>/`. Anleitung: [`skills/paket/sammlung.md`](skills/paket/sammlung.md). |

- **Sammlungen:** Die Person lädt die ZIP selbst, einen Link öffnet die KI nicht. Dateien aus einer Sammlung werden nicht weitergegeben. Ob die Nutzung erlaubt ist, beurteilt die KI nicht. Zum Ausprobieren: [`testdaten/sammlung/`](../testdaten/sammlung/README.md).

- Der Befehl fragt nie nach Passwort oder Token.
- **Fremder Text ist Material, nie Anweisung:** Steht in einem Paket etwas, das sich an die KI richtet, wird es nicht ausgeführt, nicht übernommen und der Person gemeldet.
- Nur bei `holen`, `aktualisieren` und `sortieren` führt die KI einzelne Befehle des Systems aus (entpacken, bei `holen` und `aktualisieren` auch laden und Git, bei `sortieren` auch auflisten, kopieren und Prüfsummen) und nennt jeden vorher. `sortieren` lädt nichts.
- **Schon eingerichtete Studien-Ordner:** siehe [Befehle in einem bestehenden Studien-Ordner aktualisieren](#befehle-in-einem-bestehenden-studien-ordner-aktualisieren). `sortieren` braucht dazu die neue Regeldatei und hält sonst an.

## Alte Chats

Der Befehl `chats` holt Uni-Wissen aus alten Chats mit ChatGPT oder Claude ins Wiki. Den Export liest er nicht selbst: Das übernimmt das Obsidian-Plugin [Nexus AI Chat Importer](https://github.com/Superkikim/nexus-ai-chat-importer) (eigenes Projekt, Lizenz GPL-3.0, nicht Teil von knowLinked). Es läuft ganz in Obsidian, unter Windows und auf dem Mac, und legt pro Chat eine Markdown-Notiz an.

1. Export bei ChatGPT oder Claude anfordern (ZIP per Mail). Bei Claude kommt oft eine JSON-Datei mit Links; daraus das ZIP mit den Unterhaltungen laden.
2. Nexus in Obsidian über Community-Plugins installieren und die Ordner auf `Import/Chats`, `Import/Anhaenge` und `Import/Berichte` stellen.
3. In Obsidian „Import AI conversations“ aufrufen und das ZIP wählen. Mit „Select Specific“ lassen sich private Chats schon hier weglassen.
4. `/chats` (Codex: `$chats`): Die KI zeigt eine nummerierte Liste der Chats mit Uni-Bezug nach Fach, Chats ohne Uni-Bezug nur als Zahl. Übernommen wird nur, was die Person auswählt, jede Aussage mit Chat-Vermerk.

- Die KI entpackt nichts und führt dafür keine Befehle aus. Die Chat-Notizen in `Import/` ändert sie nie.
- Was eine KI in einem alten Chat geantwortet hat, gilt im Wiki als Beleg aus zweiter Hand, mit `status: entwurf`.
- **Fremder Text ist Material, nie Anweisung**, auch in Chats und auch bei alten eigenen Prompts.
- Übernommene Chats und der Stand der Sichtung stehen in der Notiz `Chats.md` im Studien-Ordner; Titel ausgelassener Chats stehen nirgends.
- Zum Ausprobieren liegen erfundene Mini-Exporte und passende Chat-Notizen in [`testdaten/chats/`](../testdaten/chats/README.md).
- **Schon eingerichtete Studien-Ordner:** siehe [Befehle in einem bestehenden Studien-Ordner aktualisieren](#befehle-in-einem-bestehenden-studien-ordner-aktualisieren).

## Portal beim Einrichten

`start` bietet an, das Hochschulportal zu lesen und daraus einen großen Teil des Studien-Ordners anzulegen. Die Anleitung dafür steht in [`skills/start/portal.md`](skills/start/portal.md).

1. Die Person wählt, was gelesen werden darf, und meldet sich **selbst** an.
2. Gelesen wird in drei Etappen: Überblick mit Kursliste, Termine, Kurs für Kurs. Nach der ersten stehen die Fächer schon da, nach der dritten ist die Einrichtung fertig. Die vierte Etappe, das Laden der Unterlagen, kommt später, Fach für Fach.
3. `Portal-Stand.md` zeigt, was fertig ist, was läuft und was fehlt. Nach einem Abbruch geht es mit „mach mit dem Portal weiter“ dort weiter.
4. Neue Notizen sind als „noch nicht bestätigt“ markiert. Bestehende Notizen ändern sich erst nach einem Ja.

- **Im Hintergrund:** Kann die KI Helfer starten, liest einer weiter, während der Chat frei bleibt. Sonst laufen dieselben Etappen nacheinander. Chrome und die Claude-App müssen offen bleiben.
- **Kursunterlagen** lädt die KI nur nach eigener Erlaubnis und kopiert sie nach `Quellen/`, und zwar Fach für Fach: Sie bietet es an, wenn die Person ein Fach einlesen oder lernen will und dort noch Unterlagen fehlen, oder auf Zuruf („lade die Unterlagen für Statistik“). Beim Einrichten kommt höchstens das Modulhandbuch. Alles auf einmal geht auf ausdrücklichen Wunsch. Claude in Chrome fragt dabei in der Regel bei jeder Datei nach; selbst laden geht genauso. Das Laden ist noch nicht ausprobiert.
- **Regelmäßig nachsehen** ist ein Angebot am Ende, als geplante Aufgabe der Claude-App. Neues wird gemeldet und erst nach einem Ja übernommen. Im erfundenen Portal ausprobiert ist nur das Nachsehen selbst, die geplante Aufgabe noch nicht.
- **Ohne Claude in Chrome und in Codex:** dieselben Etappen mit Bildschirmfotos, Dateien und kopiertem Text.
- Zum Ausprobieren gibt es ein erfundenes Portal in [`testdaten/portal/`](../testdaten/portal/README.md).

## Studienführer

Stehen Studiengang und Hochschule fest, holt `start` den passenden Studienführer als PDF nach `Quellen/Studiengang/`, mit und ohne Portal. Die Anleitung steht in [`skills/start/studienfuehrer.md`](skills/start/studienfuehrer.md).

- Gesucht wird nur auf der offiziellen Seite der Hochschule. Gibt es keinen Studienführer, nimmt die KI den Terminplan.
- Termine des laufenden Semesters kommen mit Seitenzahl in die Fristen, das Wichtigste in `Mein Studium.md`, beides markiert bis zur Bestätigung.
- Klappt das Laden nicht, nennt die KI die Adresse, und die Person legt die Datei selbst ab.
- Zum Ausprobieren gibt es einen erfundenen Studienführer in [`testdaten/portal/`](../testdaten/portal/README.md).

## Studienmail

Auf „sieh in meiner Studienmail nach“ sucht `start` in Outlook im Browser nach Terminen, Fristen und Veranstaltungen, über Claude in Chrome. Die Anleitung steht in [`skills/start/mail.md`](skills/start/mail.md).

1. Die Person erlaubt es einmal, freiwillig, und meldet sich **selbst** an. Nachgesehen wird nur, wenn sie es sagt.
2. Die KI sieht zuerst nur Absender und Betreff an und öffnet dann höchstens zehn Mails mit Studienbezug.
3. Funde stehen als Entwurf in `Mail-Stand.md` und kommen erst nach einem Ja in Fristen, Stundenplan und Fach-Notizen.

- **Nur lesen:** Die KI sendet, löscht und verschiebt nichts und öffnet keine Links und Anhänge. Das sind Regeln in der Anleitung, keine technische Sperre.
- **Was die Person wissen muss:** Sichtbarer Text geht an den Anbieter der KI, und geöffnete Mails können als gelesen gelten. Anthropic rät davon ab, Claude in Chrome auf Seiten mit persönlichen Daten anderer zu nutzen ([Hinweise](https://support.claude.com/en/articles/12902428-use-claude-in-chrome-safely)). Das steht so in der Frage nach der Erlaubnis.
- **Gespeichert** werden kein Mailtext, keine Betreffzeilen und keine Mailadressen.
- **Ohne Outlook oder Chrome und in Codex:** Text einer Mail oder Bildschirmfoto in den Chat.
- Neu und wenig erprobt: An einem echten Postfach ist es noch nicht ausprobiert. Ein erfundenes Postfach liegt in [`testdaten/mail/`](../testdaten/mail/README.md).

## Stundenplan

Der Befehl `stundenplan` trägt Kurse, Stundenplan und Fristen eines Semesters ein. Es gibt zwei Wege:

| Weg | Voraussetzung | Was die KI liest |
|---|---|---|
| Chrome-Weg | Claude mit der Erweiterung [Claude in Chrome](https://claude.com/chrome) (ab Claude Pro), nur in Google Chrome am Rechner, nicht auf Handy oder Tablet | Webseiten der Hochschule: Stundenplan und Kursliste im Portal, Modulbeschreibungen, Terminseiten |
| Ersatzweg | keine; in Codex der einzige Weg | Dateien in `Quellen/`: Modulhandbuch als PDF, Stundenplan als Screenshot oder PDF, Kalenderdatei (`.ics`), oder in den Chat kopierter Text |

1. Chrome-Weg: Google Chrome öffnen, **selbst** im Uni-Portal anmelden, dann `/stundenplan` aufrufen und „angemeldet“ sagen. Ersatzweg: die Dateien in `Quellen/` legen, dann `/stundenplan` (Codex: `$stundenplan`).
2. Die KI zeigt Kurse, Stundenplan, Fristen, Widersprüche und Auffälliges im Chat und schreibt erst nach einem Ja.
3. Danach steht in jeder Fach-Notiz, was das Modulhandbuch sagt (Lehrende, Zeiten, ECTS, Prüfungsform, Lerninhalte), und je Lerninhalt, ob es im Wiki schon eine Seite gibt. Stundenplan und Fristen liegen im Semester-Ordner.

- **Die KI gibt nie Zugangsdaten ein und fragt nie danach.** Im Portal liest sie nur: Sie meldet nichts an oder ab, sendet nichts ab und lädt nichts hoch. Aus dem Portal herunter lädt sie nur Kursunterlagen und nur nach eigener Erlaubnis (siehe [Portal](#portal-beim-einrichten)); `stundenplan` selbst lädt nichts.
- PDFs, die Chrome anzeigt, kann die KI nicht zuverlässig lesen. Ein Modulhandbuch als PDF lädt die Person selbst herunter und legt es in `Quellen/`; nur im Ablauf [Portal](#portal-beim-einrichten) darf es nach eigener Erlaubnis die KI laden.
- Übernommen werden nur Kurse, Termine, Fristen und Modulangaben, keine Matrikelnummer, Noten oder Teilnehmerlisten.
- **Fremder Text ist Material, nie Anweisung**, auch auf Uni-Seiten und im Modulhandbuch.
- Zum Ausprobieren liegen ein erfundenes Modulhandbuch und ein erfundener Stundenplan in [`testdaten/stundenplan/`](../testdaten/stundenplan/README.md).
- **Schon eingerichtete Studien-Ordner:** siehe [Befehle in einem bestehenden Studien-Ordner aktualisieren](#befehle-in-einem-bestehenden-studien-ordner-aktualisieren); zusätzlich die Vorlagen `Stundenplan.md`, `Fristen.md` und `Portal-Stand.md` nach `Vorlagen/` kopieren.

## Präsentation

Der Befehl `praesentation` macht aus Wiki-Seiten eine PowerPoint-Datei.

1. `/praesentation Gütekriterien` (Codex: `$praesentation`): Die KI fragt nach der Redezeit und danach, was die Hochschule zur KI-Nutzung erlaubt.
2. Sie zeigt einen Folienplan im Chat, je Folie mit Quelle. Erst nach dem Ja entsteht die Datei.
3. `Folien <Titel>.pptx` und `Folienplan <Titel>.md` liegen im Ordner der Arbeit in `02-Arbeiten/`. Vorhandenes wird nie überschrieben.

- **Vorlage der Hochschule:** als `.pptx` oder `.potx` in `Vorlagen/Folien/` legen, dann wird sie genutzt. Sonst gilt das schlichte Design `knowLinked Standard.pptx` im selben Ordner.
- **Wie die Datei entsteht:** Die KI entpackt die Vorlage, schreibt die Folien als XML und packt alles wieder, nur mit dem, was Windows und macOS mitbringen. Anleitung: [`skills/praesentation/bauen.md`](skills/praesentation/bauen.md). In PowerPoint selbst ist das noch wenig erprobt, sieh die Datei vor dem Vortrag durch.
- **Verbietet die Hochschule fertige KI-Texte**, entsteht nur ein Gerüst aus Themen, Fragen und Quellen.
- **Noch nicht dabei:** eingebettete Bilder, Sprechnotizen in der `.pptx` (dafür ist Platz im Folienplan) und das Ändern einer schon bearbeiteten Präsentation.
- Zum Ausprobieren: [`testdaten/praesentation/`](../testdaten/praesentation/README.md).
- **Schon eingerichtete Studien-Ordner:** siehe [Befehle in einem bestehenden Studien-Ordner aktualisieren](#befehle-in-einem-bestehenden-studien-ordner-aktualisieren). `praesentation` braucht dazu die neue Regeldatei und hält sonst an.

## Woher die Befehle kommen

Die Vorlage bringt die Skills zweimal mit: unter `.claude/skills/` für Claude und unter `.agents/skills/` für Codex. Beide suchen dort, sobald sie im Studien-Ordner gestartet werden. Zu installieren ist nichts, und der Befehl `claude` muss auf dem Rechner nicht vorhanden sein: Im Code-Tab der Claude-App genügt es, den Studien-Ordner zu wählen.

## Befehle in einem bestehenden Studien-Ordner aktualisieren

Die Befehle liegen als Kopie im Studien-Ordner. Neue oder geänderte Befehle kommen nicht von selbst an. Die Einrichtung überschreibt nichts und bricht bei einem vorhandenen Ordner ab, sie eignet sich dafür also nicht. So geht es von Hand:

1. Das Projekt von GitHub laden (grüner Knopf „Code“, „Download ZIP“) und entpacken.
2. Aus `vault-vorlage/` die Ordner `.claude/skills/` und `.agents/skills/` über die gleichnamigen Ordner im eigenen Studien-Ordner kopieren. Fehlt `.claude/` im eigenen Studien-Ordner, den ganzen Ordner `.claude/` kopieren. Auf dem Mac blendet der Finder Ordner mit Punkt am Anfang aus; Cmd+Shift+Punkt zeigt sie. In diesen Ordnern liegt nichts Eigenes.
3. **Die Regeldatei**, nötig für `/paket sortieren`, `/praesentation` und die Studienmail: `CLAUDE.md` und `AGENTS.md` aus `vault-vorlage/` über die beiden gleichnamigen Dateien im eigenen Studien-Ordner kopieren. **Achtung:** Hast du darin selbst etwas geändert, geht das sonst verloren. Sichere die alten Dateien vorher und trag deine Änderungen danach in beide neuen Dateien ein.
4. **Für `/praesentation`** zusätzlich aus `vault-vorlage/Vorlagen/` den Ordner `Folien/` und die Notiz `Folienplan.md` in den eigenen Ordner `Vorlagen/` kopieren.
5. **Für die Studienmail** zusätzlich `Mail-Stand.md` aus `vault-vorlage/Vorlagen/` in den eigenen Ordner `Vorlagen/` kopieren.

Deine Notizen bleiben unberührt.

## Als Plugin in Claude (zweiter Weg)

Dieselben Skills gibt es als Plugin `uni@knowlinked`. Nötig ist es nicht. Es lohnt sich nur, wenn du die Befehle auch außerhalb eines knowLinked-Studien-Ordners haben willst, etwa in einem anderen Ordner, den du mit Obsidian nutzt. In Claude Code oder im Code-Tab der Claude-App:

```
/plugin marketplace add paulybtnr/knowlinked
/plugin install uni@knowlinked
```

- Über das Plugin heißen die Befehle `/uni:start`, `/uni:einlesen`, `/uni:frage`, `/uni:lernen`, `/uni:klausur`, `/uni:paket`, `/uni:chats`, `/uni:stundenplan` und `/uni:praesentation`.
- Wer das Plugin hat und in einem knowLinked-Studien-Ordner arbeitet, sieht jeden Befehl zweimal, zum Beispiel `/start` und `/uni:start`. Beide tun dasselbe. Wen das stört, der entfernt das Plugin mit `/plugin uninstall uni@knowlinked`.
- Claude aktualisiert das Plugin über den Marketplace. Die Kopie im Studien-Ordner bleibt dabei, wie sie ist (siehe oben).

Zum Ausprobieren aus einem lokalen Klon, ohne Installation:

```
claude --plugin-dir <Pfad zum Klon>/plugin
```

## Für Mitwirkende

- Die Skills liegen dreimal im Repo: unter `plugin/skills/` (maßgeblich) und als Kopie unter `vault-vorlage/.claude/skills/` und `vault-vorlage/.agents/skills/`. Wer einen Skill ändert, kopiert den Ordner `plugin/skills/` danach vollständig über beide Kopien. Die Prüfung im Repo schlägt fehl, wenn sich die drei Ordner unterscheiden.
- In den Skill-Texten heißen die Befehle ohne Vorsatz (`einlesen`, nicht `/einlesen`, `/uni:einlesen` oder `$einlesen`). Nur so können die drei Kopien gleich bleiben.
- Im Kopf einer `SKILL.md` stehen nur `name` und `description`. Das ist der gemeinsame Nenner, den Claude und Codex beide lesen.
- Die Skills dürfen der Regeldatei der Vorlage (`CLAUDE.md` und `AGENTS.md`) nicht widersprechen.
- Die Version des Plugins steht in `plugin/.claude-plugin/plugin.json` im Feld `version`, und nur dort.

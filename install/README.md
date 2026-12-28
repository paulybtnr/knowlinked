# Einrichten

Zwei Wege führen zum selben Ergebnis: ein Skript, das alles in einem Durchgang erledigt, oder ein Prompt, mit dem dich die KI Schritt für Schritt führt. Nimm, was dir lieber ist. Unter Windows geht es außerdem per Doppelklick, das steht gleich als Erstes.

Am Ende hast du:

- **Obsidian** und die **Claude-App** auf dem Rechner (was schon da ist, bleibt, wie es ist),
- deinen **Studien-Ordner**, er heißt `Studium` und liegt in deinem Benutzerordner (oder dort, wo du ihn haben willst),
- die **Befehle** `/start`, `/einlesen`, `/frage`, `/lernen`, `/klausur`, `/paket`, `/chats`, `/stundenplan` und `/praesentation`. Sie liegen im Studien-Ordner selbst (Ordner `.claude/skills/`), Claude findet sie, sobald du den Studien-Ordner im Code-Tab wählst. Zu installieren ist dafür nichts.

## Windows: per Doppelklick

Für Windows gibt es eine Datei, die du nur doppelt anklickst. Sie öffnet ein Fenster, das dich durch die Einrichtung führt. PowerShell musst du dafür nicht öffnen.

1. Lade die Datei [knowLinked-einrichten.cmd](https://github.com/paulybtnr/knowlinked/releases/latest/download/knowLinked-einrichten.cmd).
2. Dein Browser fragt vielleicht nach, ob du die Datei öffnen willst. In Firefox klickst du auf „OK“.
3. Klick die Datei doppelt an. Windows zeigt den Hinweis „Datei öffnen – Sicherheitswarnung“. Klicke auf „Ausführen“. Kommt die Frage ein zweites Mal, klicke noch einmal.
4. Für einen Moment blitzt ein schwarzes Fenster auf. Das ist normal. Danach erscheint das Fenster „knowLinked einrichten“.
5. Im Fenster steht, wohin dein Studien-Ordner kommt. Passt das, klickst du auf „Jetzt einrichten“. Am Ende zeigt das Fenster die drei nächsten Schritte, jeden mit einem Knopf.

> Die Adresse oben gilt ab der ersten veröffentlichten Version. Bis dahin lädst du eine Kopie des Projekts (auf GitHub „Code“, dann „Download ZIP“), entpackst sie und klickst darin `install\knowLinked-einrichten.cmd` doppelt an.

> Getestet ist das bisher mit Firefox an einem Windows-Laptop. Was andere Browser für diese Datei zeigen, wird nachgezogen. Zeigt Windows eine Meldung ohne Knopf zum Fortfahren, geht die Einrichtung auf diesem Gerät noch nicht. Das liegt an einer Schutzfunktion neuer Geräte.

### Was das Fenster tut

Das Fenster zeigt nur an und fragt nach dem Ordner. Die Arbeit macht dasselbe Skript wie in Weg 1 (`windows.ps1`), das Fenster startet es im Hintergrund. Es gilt also alles, was unten unter „Was das Skript tut“ und „Was das Skript nicht tut“ steht. Vier Dinge sind anders:

- **Belegter Ordner:** Liegen im gewählten Ordner schon Dateien, schlägt das Fenster einen neuen Ordner daneben vor. Deine Dateien bleiben, wie sie sind.
- **Abbrechen:** Der laufende Schritt läuft noch zu Ende, dann hält das Fenster an. Es löscht nichts. Mit „Weitermachen“ oder einem neuen Start geht es an derselben Stelle weiter. Ein Ordner, der schon eingerichtet ist, wird dabei erkannt und nicht noch einmal angelegt. Hängt ein Schritt und es geht gar nicht weiter, beendet ein zweiter Klick auf das X oben rechts den Lauf sofort.
- **Öffnen in Obsidian:** Lief Obsidian auf deinem Rechner noch nie, trägt das Fenster deinen Studien-Ordner für Obsidian ein. Dafür legt es die Datei `obsidian.json` in deinem Benutzerprofil an (`%APPDATA%\obsidian`), aber nur, wenn es sie noch nicht gibt. Obsidian soll den Ordner dann beim ersten Start von selbst zeigen. Das ist kein Weg, den Obsidian beschreibt; ob er auf einem frischen Rechner hält, wird am Windows-Laptop noch geprüft. Gibt es die Datei schon, fasst das Fenster sie nicht an. Dann öffnet es in Obsidian die Auswahl der Ordner, und du wählst dort „Ordner als Vault öffnen“ und deinen Ordner. „Vault“ ist das Wort von Obsidian für deinen Studien-Ordner.
- **Claude öffnen:** Der Knopf auf der letzten Seite öffnet Claude über einen Link gleich im Reiter „Code“, mit deinem Studien-Ordner und dem Satz „richte meinen Studien-Ordner ein“ im Feld. Claude fragt, ob es dem Ordner vertrauen darf; du bestätigst das und drückst Enter. Bist du noch nicht angemeldet, meldest du dich an und klickst den Knopf danach noch einmal. Kennt Windows den Link nicht, öffnet der Knopf Claude wie bisher. Dann wählst du den Ordner im Reiter „Code“ selbst und fügst den Satz mit „Satz kopieren“ ein.

Die Datei zum Doppelklicken lädt das Fenster-Skript und `windows.ps1` von GitHub in einen Ordner bei den temporären Dateien und räumt ihn am Ende wieder weg. Liegt sie in einer Kopie des Projekts, nimmt sie die Skripte von dort und lädt nichts. Eine andere Datei, die zufällig neben ihr liegt, startet sie nicht. Das Protokoll eines Laufs liegt ebenfalls bei den temporären Dateien; nach einem guten Ende räumt das Fenster es weg, nach einem Fehler bleibt es für die Suche liegen („Protokoll zeigen“).

### Wenn Windows die Datei sperrt

Auf manchen Rechnern ist „Smart App Control“ eingeschaltet (Windows-Sicherheit, „App- und Browsersteuerung“). Dann kann Windows eine geladene Datei dieser Art sperren, ohne dass du das übergehen kannst. In dem Fall bleibt die eine Zeile in PowerShell aus Weg 1. Sie führt zum selben Ergebnis, nur ohne Fenster.

Willst du das Fenster trotzdem, startet es auch aus PowerShell, ohne die Datei: „PowerShell“ über das Startmenü öffnen und `irm https://raw.githubusercontent.com/paulybtnr/knowlinked/main/install/windows-fenster.ps1 | iex` eingeben.

> Ob die beiden Zeilen auf einem Rechner mit eingeschaltetem Smart App Control laufen, ist noch nicht an einem echten Gerät geprüft. Das wird nach dem Test an einem Windows-Laptop nachgezogen.

## Weg 1: Skript

**Mac:** Programm „Terminal“ öffnen, Zeile einfügen, Enter.

```bash
curl -fsSL https://raw.githubusercontent.com/paulybtnr/knowlinked/main/install/mac.sh | bash
```

**Windows:** „PowerShell“ über das Startmenü öffnen, Zeile einfügen, Enter.

```powershell
irm https://raw.githubusercontent.com/paulybtnr/knowlinked/main/install/windows.ps1 | iex
```

> Die Zeilen laden das Skript direkt von GitHub. Das geht erst, wenn dieses Projekt öffentlich ist. Bis dahin startest du aus einer Kopie des Projekts, siehe unten.

### Was das Skript tut

1. Es fragt, wohin dein Studien-Ordner soll (Enter übernimmt `Studium` im Benutzerordner).
2. Es holt die Vorlage und kopiert sie dorthin. Gibt es den Ordner schon und ist er nicht leer, bricht es ab und ändert nichts. In der Notiz „Start hier“ des neuen Ordners macht es aus zwei Aktionen Links: Schritt 1 öffnet Claude zum Anmelden, Schritt 2 öffnet Claude gleich in diesem Ordner (siehe „Danach“).
3. Es installiert Obsidian und die Claude-App, wenn sie fehlen: unter Windows mit `winget` (dabei werden die Lizenzbedingungen der Pakete angenommen), auf dem Mac mit Homebrew, falls Homebrew schon da ist. Sonst öffnet es die Download-Seiten und wartet auf dich. Ohne `winget` kann das Skript unter Windows nicht erkennen, was schon installiert ist; es öffnet dann die Seiten in jedem Fall.
4. Es öffnet in Obsidian die Auswahl der Ordner. Dort wählst du „Ordner als Vault öffnen“ und deinen Ordner. Diesen Klick kann kein Skript übernehmen: Obsidian bietet keinen Weg an, einen neuen Ordner von außen anzumelden.

### Was das Skript nicht tut

- Es überschreibt und löscht nichts.
- Es fragt kein Passwort ab und meldet dich nirgends an.
- Es installiert weder Homebrew noch Claude Code noch Git.
- Es richtet keinen Sync ein. Den Weg dafür schlägt dir `/start` vor.
- Es ändert keine Einstellungen von Obsidian oder Claude und trägt in Claude nichts ein. Den Befehl `claude` (Claude Code) braucht es nicht.

### Aus einer Kopie des Projekts starten

Im Ordner der Kopie:

```bash
bash install/mac.sh
```

```powershell
powershell -ExecutionPolicy Bypass -File install\windows.ps1
```

Das Skript nimmt dann die Vorlage aus der Kopie und lädt nichts herunter. Unter Windows kannst du in der Kopie auch `install\knowLinked-einrichten.cmd` doppelt anklicken, dann erscheint das Fenster.

### Schalter

| Mac | Windows | Umgebungsvariable | Wirkung |
|---|---|---|---|
| `--ziel <Ordner>` | `-Ziel <Ordner>` | `KNOWLINKED_ZIEL` | Wohin der Studien-Ordner kommt |
| `--quelle <Ordner>` | `-Quelle <Ordner>` | `KNOWLINKED_QUELLE` | Kopie des Projekts statt Download |
| `--ohne-apps` | `-OhneApps` | `KNOWLINKED_OHNE_APPS=1` | Obsidian und Claude nicht installieren und nicht öffnen |
| `--ja` | `-Ja` | `KNOWLINKED_JA=1` | keine Rückfragen, Vorgaben gelten |

Beim Start über die eine Zeile gibt es keine Schalter; dort nimmst du die Umgebungsvariablen. Nur für die Prüfung im Repo und für Kopien des Projekts gibt es zwei weitere: `KNOWLINKED_ARCHIV_URL` (Adresse des Archivs mit der Vorlage) und auf dem Mac `KNOWLINKED_APP_ORDNER` (Ordner, in dem das Skript nach den Apps sucht). Der frühere Schalter `--ohne-plugin` (`-OhnePlugin`) wird noch angenommen und tut nichts mehr.

Das Fenster unter Windows kennt `KNOWLINKED_ZIEL` (`-Ziel`) und `KNOWLINKED_OHNE_APPS=1` ebenfalls. Drei Schalter von `windows.ps1` nutzt nur das Fenster: `-NurApps` (der Ordner ist schon eingerichtet, es fehlen nur die Apps), `-OhneOeffnen` (Obsidian nicht starten, das übernimmt das Fenster) und `-HaltDatei <Datei>` (liegt die Datei da, endet der Ablauf vor dem nächsten Schritt). Nur für die Prüfung im Repo und für Kopien des Projekts gibt es beim Fenster `KNOWLINKED_BASIS_URL` (Adresse, unter der die beiden Skripte liegen), `KNOWLINKED_FENSTER_PROBE`, `KNOWLINKED_FENSTER_ERGEBNIS`, `KNOWLINKED_FENSTER_BILDER`, `KNOWLINKED_FENSTER_THEMA`, `KNOWLINKED_OBSIDIAN_JSON` und `KNOWLINKED_OBSIDIAN_EXE`. Was sie tun, steht im Kopf von `windows-fenster.ps1` und in `.github/scripts/fenster-pruefen.ps1`.

## Weg 2: Mit der KI

Der Prompt steht in [EINRICHTEN-MIT-KI.md](EINRICHTEN-MIT-KI.md). Du kopierst ihn in den Code-Tab der Claude-App oder in Codex, und die KI führt dich durch dieselben Schritte. Sie fragt vor jedem Befehl.

## Danach

1. In Obsidian die Notiz „Start hier“ öffnen. Sie führt mit Bildern durch die ersten drei Schritte.
2. Schritt 1 in „Start hier“: Claude öffnen und anmelden, nur beim ersten Mal.
3. Schritt 2 in „Start hier“ (nach der Einrichtung per Skript oder Fenster): auf „Einrichten starten“ klicken. Obsidian fragt, ob es den Link öffnen darf. Danach öffnet sich Claude im Reiter „Code“ mit deinem Ordner und fragt, ob es ihm vertrauen darf. Bestätige das und drück Enter, der Satz „richte meinen Studien-Ordner ein“ steht schon im Feld. Unter Windows macht der Knopf „Claude öffnen“ im Fenster dasselbe, und das Skript zeigt den Link am Ende auch im Terminal.
4. Ohne den Link geht es wie bisher: im Code-Tab den Studien-Ordner wählen und `/start` eingeben oder schreiben: „richte meinen Studien-Ordner ein“. In ChatGPT/Codex heißt der Befehl `$start`. Die Befehle bringt der Studien-Ordner für beide mit.
5. In den Einstellungen deines KI-Anbieters festlegen, ob deine Gespräche zum Training genutzt werden dürfen.

Der Link enthält den Pfad deines Ordners und gilt deshalb nur auf diesem Rechner. Verschiebst du den Ordner, nimmst du den Weg aus Punkt 4.

> Am Mac öffnet der Link Claude wie beschrieben (geprüft am 27.12.2026 mit der Claude-App). Der Klick aus Obsidian und der Weg unter Windows sind noch nicht an einem echten Gerät geprüft. Das wird nach dem Test nachgezogen; bis dahin bleibt der Weg aus Punkt 4 überall daneben stehen.

## Die Befehle als Plugin (zweiter Weg)

Wer die Befehle auch außerhalb des Studien-Ordners haben will, kann sie zusätzlich als Plugin in Claude eintragen. Nötig ist das nicht. Wie es geht und was dann anders heißt, steht in [plugin/README.md](../plugin/README.md).

## Wieder entfernen

- Den Studien-Ordner löschst du wie jeden anderen Ordner.
- Die Befehle liegen im Studien-Ordner und verschwinden mit ihm.
- Obsidian und Claude deinstallierst du wie andere Programme.

## Für Mitwirkende

- `windows.ps1` und `windows-fenster.ps1` enthalten nur ASCII-Zeichen (Umlaute über Variablen) und kein `exit` im Ablauf (nur ganz am Ende, wenn das Skript aus einer Datei gestartet wurde); der Grund steht im Kopf der Dateien. Die Prüfung im Repo achtet darauf.
- `windows-fenster.ps1` enthält keine eigene Einrichtung. Es startet `windows.ps1` und liest dessen Ausgabe mit, erkannt werden nur Teile ohne Umlaute (`== 1.`, `  + `, `  ! `). Wer diese Zeilen in `windows.ps1` ändert, passt das Fenster mit an. Aussehen und Texte folgen [DESIGN.md](../DESIGN.md).
- `knowLinked-einrichten.cmd` braucht Windows-Zeilenenden (CRLF, in `.gitattributes` festgelegt), nur ASCII und keine Sprungmarken. Beim Veröffentlichen einer Version hängt `.github/workflows/release-anhang.yml` die Datei an, darauf zeigt die Adresse oben.
- `mac.sh` muss mit der bash 3.2 laufen, die macOS mitbringt.
- Der Link zu Claude (`claude://code/new?folder=<Ordner>&q=<Satz>`) entsteht an drei Stellen gleich: in `mac.sh`, in `windows.ps1` und in `windows-fenster.ps1`. Pfad und Satz werden Byte für Byte als UTF-8 kodiert; unkodiert bleiben nur Buchstaben, Ziffern und `-._~`. In `vault-vorlage/Start hier.md` stehen die zwei Aktionen `**Claude öffnen**` und `**Einrichten starten**` fett gedruckt, ohne Link und ohne Pfad. `mac.sh` und `windows.ps1` machen daraus nach dem Kopieren Links: `claude://` (nur die App) und den Link mit Ordner und Satz. Wer eine der Aktionen umbenennt, ändert sie in der Vorlage, in beiden Skripten und in `.github/scripts/startlink-pruefen.py`; der übrige Text der Notiz steht nur in der Vorlage. Den Satz zeigt auch das Bild `vault-vorlage/Hilfe/Bilder/schritt-2-einrichten.svg`. Diese Prüfung vergleicht Notiz, Bild und Kodierung, auch für Pfade mit Leerzeichen, Umlauten und Sonderzeichen.
- Den Knopf „Claude öffnen“ prüft `fenster-pruefen.ps1` mit dem Probe-Modus `claude` (`-Probe claude` oder `KNOWLINKED_FENSTER_PROBE=claude`): Eine Attrappe meldet sich für `claude://` an und schreibt auf, welchen Link Windows ihr übergibt. Ob die echte Claude-App den Link annimmt, zeigt nur der Test am Gerät.
- Die Prüfung im Repo lässt beide Skripte auf einem Mac- und einem Windows-Rechner von GitHub laufen (ohne Apps) und vergleicht das Ergebnis mit `vault-vorlage/`. Das Fenster läuft dort ohne Bedienung durch (`.github/scripts/fenster-pruefen.ps1`), auch über die Datei zum Doppelklicken. Jeder Zustand wird hell und dunkel als Bild gespeichert und hängt am Prüflauf (`fenster-bilder`).

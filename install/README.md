# Einrichten

Zwei Wege führen zum selben Ergebnis: ein Skript, das alles in einem Durchgang erledigt, oder ein Prompt, mit dem dich die KI Schritt für Schritt führt. Nimm, was dir lieber ist.

Am Ende hast du:

- **Obsidian** und die **Claude-App** auf dem Rechner (was schon da ist, bleibt, wie es ist),
- deinen **Studien-Vault** als Ordner `Studium` in deinem Benutzerordner (oder dort, wo du ihn haben willst),
- die **Befehle** `/start`, `/einlesen`, `/frage`, `/lernen`, `/klausur`, `/paket`, `/chats` und `/stundenplan`. Sie liegen im Vault selbst (Ordner `.claude/skills/`), Claude findet sie, sobald du den Vault-Ordner im Code-Tab wählst. Zu installieren ist dafür nichts.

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

1. Es fragt, wohin dein Studien-Vault soll (Enter übernimmt `Studium` im Benutzerordner).
2. Es holt die Vorlage und kopiert sie dorthin. Gibt es den Ordner schon und ist er nicht leer, bricht es ab und ändert nichts.
3. Es installiert Obsidian und die Claude-App, wenn sie fehlen: unter Windows mit `winget` (dabei werden die Lizenzbedingungen der Pakete angenommen), auf dem Mac mit Homebrew, falls Homebrew schon da ist. Sonst öffnet es die Download-Seiten und wartet auf dich. Ohne `winget` kann das Skript unter Windows nicht erkennen, was schon installiert ist; es öffnet dann die Seiten in jedem Fall.
4. Es öffnet in Obsidian die Vault-Verwaltung. Dort wählst du „Ordner als Vault öffnen“ und deinen Ordner. Diesen Klick kann kein Skript übernehmen: Obsidian bietet keinen Weg an, einen neuen Ordner von außen als Vault anzumelden.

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

Das Skript nimmt dann die Vorlage aus der Kopie und lädt nichts herunter.

### Schalter

| Mac | Windows | Umgebungsvariable | Wirkung |
|---|---|---|---|
| `--ziel <Ordner>` | `-Ziel <Ordner>` | `KNOWLINKED_ZIEL` | Ordner für den Studien-Vault |
| `--quelle <Ordner>` | `-Quelle <Ordner>` | `KNOWLINKED_QUELLE` | Kopie des Projekts statt Download |
| `--ohne-apps` | `-OhneApps` | `KNOWLINKED_OHNE_APPS=1` | Obsidian und Claude nicht installieren und nicht öffnen |
| `--ja` | `-Ja` | `KNOWLINKED_JA=1` | keine Rückfragen, Vorgaben gelten |

Beim Start über die eine Zeile gibt es keine Schalter; dort nimmst du die Umgebungsvariablen. Nur für die Prüfung im Repo und für Kopien des Projekts gibt es zwei weitere: `KNOWLINKED_ARCHIV_URL` (Adresse des Archivs mit der Vorlage) und auf dem Mac `KNOWLINKED_APP_ORDNER` (Ordner, in dem das Skript nach den Apps sucht). Der frühere Schalter `--ohne-plugin` (`-OhnePlugin`) wird noch angenommen und tut nichts mehr.

## Weg 2: Mit der KI

Der Prompt steht in [EINRICHTEN-MIT-KI.md](EINRICHTEN-MIT-KI.md). Du kopierst ihn in den Code-Tab der Claude-App oder in Codex, und die KI führt dich durch dieselben Schritte. Sie fragt vor jedem Befehl.

## Danach

1. In Obsidian die Notiz „Start hier“ lesen.
2. Claude öffnen, anmelden und im Code-Tab den Vault-Ordner wählen.
3. `/start` eingeben oder schreiben: „richte meinen Vault ein“. In ChatGPT/Codex heißt der Befehl `$start`. Die Befehle bringt der Vault für beide mit.
4. In den Einstellungen deines KI-Anbieters festlegen, ob deine Gespräche zum Training genutzt werden dürfen.

## Die Befehle als Plugin (zweiter Weg)

Wer die Befehle auch außerhalb des Vault-Ordners haben will, kann sie zusätzlich als Plugin in Claude eintragen. Nötig ist das nicht. Wie es geht und was dann anders heißt, steht in [plugin/README.md](../plugin/README.md).

## Wieder entfernen

- Den Vault-Ordner löschst du wie jeden anderen Ordner.
- Die Befehle liegen im Vault-Ordner und verschwinden mit ihm.
- Obsidian und Claude deinstallierst du wie andere Programme.

## Für Mitwirkende

- `windows.ps1` enthält nur ASCII-Zeichen (Umlaute über Variablen) und kein `exit` im Ablauf; der Grund steht im Kopf der Datei. Die Prüfung im Repo achtet darauf.
- `mac.sh` muss mit der bash 3.2 laufen, die macOS mitbringt.
- Die Prüfung im Repo lässt beide Skripte auf einem Mac- und einem Windows-Rechner von GitHub laufen (ohne Apps) und vergleicht das Ergebnis mit `vault-vorlage/`.

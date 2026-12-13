# Einrichten mit der KI (geführter Prompt)

Der zweite Weg neben den Skripten: Die KI führt dich Schritt für Schritt durch dieselbe Einrichtung und erklärt, was sie tut. Das Ergebnis ist dasselbe wie beim Skript.

**Voraussetzung:** eine KI, die auf deinem Rechner Befehle ausführen darf. Das ist der Code-Tab der Claude-App (oder Claude Code) oder Codex. Ein normaler Chat im Browser kann das nicht; dort bekommst du nur eine Anleitung zum Selbermachen.

**So gehst du vor:** Öffne den Code-Tab der Claude-App (oder Codex) in deinem Benutzerordner, kopiere den Text aus dem Kasten und schick ihn ab.

```text
Richte auf diesem Rechner knowLinked ein, ein Setup aus Obsidian und KI fürs Studium (https://github.com/paulybtnr/knowlinked). Führe mich Schritt für Schritt und halte dich an diese Regeln:

Regeln
- Sag vor jedem Befehl in einem Satz, was er tut, und warte auf mein Ja.
- Überschreibe und lösche nichts. Gibt es einen Ordner schon, frag nach einem anderen Namen.
- Frag nie nach Passwörtern. Anmelden und Passwörter eingeben mache ich selbst.
- Ändere keine Einstellungen von Obsidian oder Claude und fasse keine anderen Ordner an.
- Klappt ein Schritt nicht, erkläre kurz warum und nenne mir den Handgriff, den ich selbst machen kann. Rate nicht.

Schritte
1. Stell fest, ob das hier Windows oder macOS ist.
2. Frag mich, wohin der Studien-Vault soll. Vorschlag: ein Ordner „Studium“ in meinem Benutzerordner, nicht in einem Ordner, der schon mit OneDrive oder iCloud abgeglichen wird.
3. Lade das Projekt als Archiv von GitHub (Zweig main) in einen temporären Ordner und kopiere den Inhalt des Ordners „vault-vorlage“ vollständig in den Zielordner, auch die Ordner, deren Name mit einem Punkt beginnt (.obsidian, .agents). Prüfe danach, dass im Ziel die Dateien „Start hier.md“, „CLAUDE.md“ und „AGENTS.md“ liegen. Räum den temporären Ordner wieder auf.
4. Prüfe, ob Obsidian und die Claude-App installiert sind. Fehlt eine:
   - Windows: winget install --id Obsidian.Obsidian -e und winget install --id Anthropic.Claude -e
   - macOS, wenn Homebrew vorhanden ist: brew install --cask obsidian und brew install --cask claude. Installiere Homebrew nicht.
   - sonst: Öffne die Download-Seite (https://obsidian.md/download, https://claude.com/download) und warte, bis ich sage, dass ich installiert habe.
5. Plugin: Prüfe, ob der Befehl „claude“ vorhanden ist. Wenn ja, führe aus:
   claude plugin marketplace add paulybtnr/knowlinked
   claude plugin install uni@knowlinked
   Wenn nein, sag mir, dass ich diese zwei Zeilen in Claude eingebe:
   /plugin marketplace add paulybtnr/knowlinked
   /plugin install uni@knowlinked
6. Öffne Obsidian. Sag mir, dass ich dort „Ordner als Vault öffnen“ wähle, und nenne mir den vollen Pfad des Zielordners.
7. Fass zusammen, was eingerichtet ist und was noch offen ist. Sag mir als nächsten Schritt: die KI im Vault-Ordner starten und /uni:start eingeben (in Codex: $start). Weise mich darauf hin, dass ich bei meinem KI-Anbieter in den Einstellungen selbst festlege, ob meine Gespräche zum Training genutzt werden dürfen.
```

Solange das Projekt noch nicht öffentlich ist, kann die KI das Archiv in Schritt 3 nicht laden. Sag ihr dann, wo deine Kopie des Projekts liegt.

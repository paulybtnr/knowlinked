# thinkAhead-Plugin

Die Befehle für den Studien-Vault. Das Plugin besteht nur aus Skills, also aus Anleitungen in Markdown. Es enthält keine Skripte und braucht unter Windows weder WSL noch Python.

| Befehl | Was er tut |
|---|---|
| `start` | Einrichtung: Studiengang, Semester, Fächer, Geräte, Sync-Weg. Legt Semester- und Fach-Ordner mit Fach-Notiz an. |
| `einlesen` | Skript, Folien, PDF, Foto oder Mitschrift wird zu Wiki-Seiten mit Quellenangabe. Das Original bleibt unverändert. |
| `frage` | Antwort aus dem eigenen Wiki, mit Verweis auf Wiki-Seite und Quelle. |

## Aufruf

| KI | Aufruf | Woher die Befehle kommen |
|---|---|---|
| Claude (Claude Code, Code-Tab der Desktop-App) | `/thinkahead:start`, `/thinkahead:einlesen`, `/thinkahead:frage` | dieses Plugin |
| ChatGPT/Codex | `$start`, `$einlesen`, `$frage` oder Auswahl über `/skills` | Ordner `.agents/skills/` in der Vault-Vorlage |

Ohne Befehl geht es auch: Ein Satz wie „lies das neue Skript ein“ genügt, die Abläufe stehen zusätzlich in der Regeldatei des Vaults.

## Installieren in Claude

In Claude Code, gestartet im Vault-Ordner:

```
/plugin marketplace add paulybtnr/thinkahead
/plugin install thinkahead@thinkahead
```

Zum Ausprobieren aus einem lokalen Klon, ohne Installation:

```
claude --plugin-dir <Pfad zum Klon>/plugin
```

## Codex

Nichts zu installieren. Die Vault-Vorlage bringt dieselben Skills unter `.agents/skills/` mit, dort sucht Codex sie, wenn es im Vault-Ordner gestartet wird.

## Für Mitwirkende

- Die Skills liegen zweimal im Repo: unter `plugin/skills/` (maßgeblich) und als Kopie unter `vault-vorlage/.agents/skills/`. Wer einen Skill ändert, kopiert den Ordner `plugin/skills/` danach vollständig über `vault-vorlage/.agents/skills/`. Die Prüfung im Repo schlägt fehl, wenn beide Ordner sich unterscheiden.
- Im Kopf einer `SKILL.md` stehen nur `name` und `description`. Das ist der gemeinsame Nenner, den Claude und Codex beide lesen.
- Die Skills dürfen der Regeldatei der Vorlage (`CLAUDE.md` und `AGENTS.md`) nicht widersprechen.
- Die Version des Plugins steht in `plugin/.claude-plugin/plugin.json` im Feld `version`, und nur dort.

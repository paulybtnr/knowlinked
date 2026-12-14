# knowLinked

Ein kostenloses, quelloffenes Setup aus **Obsidian** und **KI** für Studierende: Skripte, Folien, Altklausuren und alte KI-Chats werden zu einem verlinkten Wiki, aus dem die KI abfragt, Probeklausuren baut, Präsentationen erstellt und den Stundenplan kennt.

> **Stand:** Die Vault-Vorlage (`vault-vorlage/`), das Plugin (`plugin/`: einrichten, einlesen, fragen, lernen, Probeklausur, Wissenspakete) und die Einrichtung für Windows und Mac (`install/`) liegen vor, dazu die Landingpage (`website/`). Ihre Adresse ist [knowlinked.de](https://knowlinked.de); bis zum Start steht sie dort hinter einem Kennwort. Weitere Befehle folgen.

## Inhalt (Vorlage, Einrichtung und sechs Befehle fertig, Rest geplant)

| Ordner | Inhalt |
|---|---|
| `vault-vorlage/` | Ordnerstruktur fürs Studium, Regeldatei für die KI, Vorlagen |
| `plugin/` | Befehle als Skills: einrichten, einlesen, fragen, lernen, Probeklausur, Präsentation, Chats importieren, Stundenplan |
| `install/` | Einrichtung für Windows und Mac: als Skript oder als geführter Prompt |
| `fachpakete/` | Zusätzliche Vorlagen und Befehle pro Studiengang |
| `wissenspakete/` | Format für geteilte Notizen zu einem Modul, mit Beispielpaket, siehe [wissenspakete/README.md](wissenspakete/README.md) |
| `website/` | Landingpage unter `knowlinked.de`: eine statische Seite ohne Build-Schritt, siehe [website/README.md](website/README.md) |
| `deploy/` | Veröffentlichen der Landingpage als Container, siehe [deploy/README.md](deploy/README.md) |

## Grundsätze

- **Kostenlos und offen** (MIT-Lizenz).
- **Reines Markdown:** Das Wiki bleibt auf dem eigenen Gerät und ist auch ohne KI lesbar.
- **Quellen bleiben unverändert**, jede Aussage im Wiki verweist auf ihre Quelle.
- **Keine persönlichen Daten in diesem Repo.** Nur Vorlagen, Skills, Skripte und Anleitung.
- Zuerst auf Deutsch, Englisch folgt später.

## Voraussetzungen (geplant)

- Obsidian (kostenlos)
- Ein KI-Abo, mit dem die KI im eigenen Ordner lesen und schreiben kann (z. B. Claude Pro)
- Windows oder macOS für die KI-Arbeit; Tablets zum Lesen, Mitschreiben und Lernen

## Einrichten

Ein Skript für Windows und eines für den Mac richten Obsidian, die Claude-App, den Studien-Vault und das Plugin in einem Durchgang ein. Wer lieber geführt wird, nimmt den Prompt für die KI. Beides steht in [install/README.md](install/README.md).

## Vault-Vorlage von Hand ausprobieren

1. Den Ordner `vault-vorlage/` an einen Ort deiner Wahl kopieren und umbenennen, zum Beispiel in `Studium`.
2. In Obsidian „Ordner als Vault öffnen“ wählen und `Start hier.md` lesen.
3. Die KI in diesem Ordner starten. Claude liest `CLAUDE.md`, ChatGPT/Codex liest `AGENTS.md`. Beide Dateien haben denselben Inhalt.

## Befehle

Sechs Befehle gibt es schon: `start` (einrichten), `einlesen` (Quelle ins Wiki), `frage` (Antwort aus dem eigenen Wiki), `lernen` (Abfrage mit Lernstand und Karteikarten), `klausur` (Probeklausur im Stil der Altklausuren, mit Auswertung) und `paket` (Wissenspakete anderer merken, holen, einarbeiten, aktualisieren). Sie sind Skills, also Anleitungen in Markdown, ohne Skripte.

- **Claude:** das Plugin aus `plugin/` installieren, Aufruf als `/uni:start`, `/uni:einlesen`, `/uni:frage`, `/uni:lernen`, `/uni:klausur`, `/uni:paket`. Anleitung in [plugin/README.md](plugin/README.md).
- **ChatGPT/Codex:** nichts zu installieren. Die Vorlage bringt dieselben Skills unter `.agents/skills/` mit, Aufruf als `$start`, `$einlesen`, `$frage`, `$lernen`, `$klausur`, `$paket`.

Die Skills liegen dafür zweimal im Repo (`plugin/skills/` und `vault-vorlage/.agents/skills/`); eine Prüfung stellt sicher, dass beide Ordner gleich sind.

## Herkunft

Der Aufbau des Wikis folgt Ideen aus [claude-obsidian](https://github.com/AgriciDaniel/claude-obsidian) von AgriciDaniel (MIT-Lizenz): unveränderte Quellen, Beleg an jeder Aussage, Index, Log und Gesundheitscheck. Nicht übernommen sind Suchindex, Transaktionen und Methodik-Modi. knowLinked enthält keinen Code aus diesem Projekt und kommt ohne Skripte aus.

## Lizenz

[MIT](LICENSE)

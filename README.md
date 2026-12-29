<picture>
  <source media="(prefers-color-scheme: dark)" srcset="website/wortmarke-dunkel.svg">
  <img src="website/wortmarke-hell.svg" alt="knowLinked" width="272">
</picture>

# knowLinked

Ein kostenloses, quelloffenes Setup aus **Obsidian** und **KI** für Studierende: Skripte, Folien, Altklausuren und alte KI-Chats werden zu einem verlinkten Wiki, aus dem die KI abfragt, Probeklausuren baut, Präsentationen erstellt und den Stundenplan kennt.

> **Stand:** Die Vorlage (`vault-vorlage/`), die neun Befehle (im Studien-Ordner, zusätzlich als Plugin unter `plugin/`: einrichten, einlesen, fragen, lernen, Probeklausur, Wissenspakete (Lernmaterial, das andere geteilt haben), alte Chats, Stundenplan, Präsentation) und die Einrichtung für Windows und Mac (`install/`) liegen vor, dazu die Landingpage (`website/`). Ihre Adresse ist [knowlinked.de](https://knowlinked.de); bis zum Start steht sie dort hinter einem Kennwort. Weitere Befehle folgen.

## Inhalt (Vorlage, Einrichtung und neun Befehle fertig, Rest geplant)

| Ordner | Inhalt |
|---|---|
| `vault-vorlage/` | Ordnerstruktur fürs Studium, Regeldatei für die KI, Vorlagen |
| `plugin/` | Befehle als Skills: einrichten, einlesen, fragen, lernen, Probeklausur, Präsentation, Chats importieren, Stundenplan |
| `install/` | Einrichtung für Windows und Mac: als Skript oder als geführter Prompt |
| `fachpakete/` | Zusätzliche Vorlagen und Befehle pro Studiengang |
| `wissenspakete/` | Wissenspakete: Format für geteilte Notizen zu einem Modul, mit Beispielpaket, siehe [wissenspakete/README.md](wissenspakete/README.md) |
| `testdaten/` | Erfundene Unterlagen zum Ausprobieren: Mini-Exporte von ChatGPT und Claude für `chats` ([testdaten/chats/README.md](testdaten/chats/README.md)), Modulhandbuch und Stundenplan für `stundenplan` ([testdaten/stundenplan/README.md](testdaten/stundenplan/README.md)), ein erfundenes Hochschulportal für `start` ([testdaten/portal/README.md](testdaten/portal/README.md)), eine erfundene Sammlung für `paket sortieren` ([testdaten/sammlung/README.md](testdaten/sammlung/README.md)), Wiki-Seiten und Hochschulvorlagen für `praesentation` ([testdaten/praesentation/README.md](testdaten/praesentation/README.md)) |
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
- Windows oder macOS für die KI-Arbeit; zum Lesen und Mittippen kannst du ein Tablet dazunehmen (ausprobiert mit Android)

## Einrichten

Ein Skript für Windows und eines für den Mac richten Obsidian, die Claude-App und den Studien-Ordner samt Befehlen in einem Durchgang ein. Wer lieber geführt wird, nimmt den Prompt für die KI. Beides steht in [install/README.md](install/README.md).

## Vorlage von Hand ausprobieren

1. Den Ordner `vault-vorlage/` an einen Ort deiner Wahl kopieren und umbenennen, zum Beispiel in `Studium`.
2. In Obsidian „Ordner als Vault öffnen“ wählen (Obsidian nennt deinen Studien-Ordner „Vault“) und `Start hier.md` lesen.
3. Die KI in diesem Ordner starten. Claude liest `CLAUDE.md`, ChatGPT/Codex liest `AGENTS.md`. Beide Dateien haben denselben Inhalt.

## Befehle

Neun Befehle gibt es schon: `start` (einrichten, auf Wunsch aus dem Hochschulportal), `einlesen` (Quelle ins Wiki), `frage` (Antwort aus dem eigenen Wiki), `lernen` (Abfrage mit Lernstand und Karteikarten), `klausur` (Probeklausur im Stil der Altklausuren, mit Auswertung), `paket` (Wissenspakete, also Lernmaterial, das andere geteilt haben: Notizen merken, holen, einarbeiten und aktualisieren, eine Sammlung mit Zusammenfassungen und alten Klausuren mit `paket sortieren` einsortieren), `chats` (Uni-Wissen aus alten Chats mit ChatGPT oder Claude übernehmen; den Export packt das Obsidian-Plugin Nexus AI Chat Importer aus), `stundenplan` (Kurse, Stundenplan und Fristen von der Uni-Seite über Claude in Chrome oder aus Modulhandbuch und Screenshot, mit Lücken je Fach) und `praesentation` (PowerPoint-Datei aus dem eigenen Wiki, erst als Folienplan, mit Quelle je Folie). Sie sind Skills, also Anleitungen in Markdown, ohne Skripte.

- **Claude:** nichts zu installieren. Die Vorlage bringt die Skills unter `.claude/skills/` mit, Aufruf als `/start`, `/einlesen`, `/frage`, `/lernen`, `/klausur`, `/paket`, `/chats`, `/stundenplan`, `/praesentation`, sobald Claude im Studien-Ordner läuft (Code-Tab der Claude-App oder Claude Code).
- **ChatGPT/Codex:** nichts zu installieren. Die Vorlage bringt dieselben Skills unter `.agents/skills/` mit, Aufruf als `$start`, `$einlesen`, `$frage`, `$lernen`, `$klausur`, `$paket`, `$chats`, `$stundenplan`, `$praesentation`.

Schon eingerichtete Studien-Ordner bekommen neue Befehle nicht von selbst, auch `paket sortieren` und `praesentation` nicht. Der Weg von Hand steht in [plugin/README.md](plugin/README.md#befehle-in-einem-bestehenden-studien-ordner-aktualisieren).

Die Skills liegen für beide KIs dreimal im Repo (`plugin/skills/`, `vault-vorlage/.claude/skills/` und `vault-vorlage/.agents/skills/`); eine Prüfung stellt sicher, dass die drei Ordner gleich sind.

Der zweite Weg für Claude ist das Plugin aus `plugin/`. Damit gibt es die Befehle auch außerhalb eines Studien-Ordners, sie heißen dann `/uni:start`, `/uni:einlesen` und so weiter. Anleitung in [plugin/README.md](plugin/README.md).

## Zeichen und Wortmarke

Das Zeichen heißt „Verknüpfung“: zwei Knoten an einer Kante, der kleine in Textfarbe, der große in Bernstein. Die Wortmarke verbindet „know“ und „Linked“ mit derselben Kante und denselben zwei Knoten. Im Kopf der Seite und im Einrichtungs-Fenster steht die Wortmarke allein; das Zeichen steht dort, wo kein Platz für das Wort ist: im Browser-Tab, als App-Symbol, in der Titelleiste des Fensters und in der Link-Vorschau. Alle Dateien liegen in `website/`:

| Datei | Inhalt |
|---|---|
| `favicon.svg` | Zeichen auf dunkler Kachel mit runden Ecken, für den Browser-Tab |
| `zeichen.svg` | dasselbe Zeichen ohne runde Ecken, Vorlage für das App-Symbol |
| `favicon.ico`, `apple-touch-icon.png` | 16 und 32 px für ältere Browser, 180 px für den Home-Bildschirm |
| `wortmarke-hell.svg`, `wortmarke-dunkel.svg` | Wortmarke für hellen und dunklen Grund |
| `link-vorschau.png` | Vorschaubild für geteilte Links, 1200 × 630 px |

Das Zeichen liegt im Raster 32 mal 32: Kante von 10/21.5 nach 21.5/11 (3.2 breit, runde Enden), kleiner Knoten bei 9.6/21.8 mit Radius 4.4, großer Knoten bei 21.8/10.6 mit Radius 6, Kachel mit Eckenradius 7. Farben: Grund `#15161c`, Text `#e7e2d7`, Bernstein `#f0b860`; auf hellem Grund `#ece5d8`, `#24232b` und `#a05a0c`. Mehr dazu in [DESIGN.md](DESIGN.md).

Die Wortmarke ist aus der Schrift [Familjen Grotesk](https://github.com/Familjen-Sthlm/Familjen-Grotesk) (SIL Open Font License 1.1) in Pfade umgewandelt und braucht die Schrift selbst nicht. Die Landingpage steht ganz in der Systemschrift des Geräts und liefert keine Schriftdatei aus.

## Herkunft

Der Aufbau des Wikis folgt Ideen aus [claude-obsidian](https://github.com/AgriciDaniel/claude-obsidian) von AgriciDaniel (MIT-Lizenz): unveränderte Quellen, Beleg an jeder Aussage, Index, Log und Gesundheitscheck. Nicht übernommen sind Suchindex, Transaktionen und Methodik-Modi. knowLinked enthält keinen Code aus diesem Projekt und kommt ohne Skripte aus.

## Lizenz

[MIT](LICENSE).

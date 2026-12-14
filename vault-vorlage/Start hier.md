# Start hier

Das ist dein Studien-Vault. Du legst deine Unterlagen ab, die KI baut daraus ein Wiki, und du fragst und lernst daraus.

## So funktioniert es

1. **Ablegen:** Skripte, Folien, PDFs, Fotos von Tafelbildern und Altklausuren kommen in den Ordner `Quellen/`. Dort bleiben sie unverändert.
2. **Einlesen lassen:** Sag der KI „lies das neue Skript ein“. Sie schreibt eine Zusammenfassung und legt Seiten zu Themen und Begriffen im Ordner `Wiki/` an. An jeder Aussage steht, aus welcher Quelle und von welcher Seite sie stammt.
3. **Fragen:** „Was steht bei mir zu …?“ Die Antwort kommt aus deinem Wiki, mit Link zur Seite.
4. **Lernen:** „Frag mich zu … ab“ oder „Bau mir eine Probeklausur“. Was nicht sitzt, merkt sich die KI im Lernstand des Fachs.

## Die Ordner

| Ordner | Wofür |
|---|---|
| `00-Eingang/` | Schnelle Notizen, die noch keinen Platz haben |
| `01-Semester/` | Pro Semester ein Ordner mit Stundenplan und Fristen, darin pro Fach ein Ordner |
| `02-Arbeiten/` | Hausarbeiten, Referate, Präsentationen |
| `03-Klausuren/` | Probeklausuren und Auswertungen |
| `Quellen/` | Deine Originale. Hier ändert niemand etwas |
| `Import/` | Alte KI-Chats: der Export und die Chats als Notizen |
| `Wiki/` | Das Wissen, das die KI aus deinen Quellen gebaut hat |
| `Pakete/` | Wissenspakete anderer Studierender, getrennt von deinem Wiki |
| `Vorlagen/` | Vorlagen für neue Notizen |

## Die Befehle

Du kannst der KI alles in ganzen Sätzen sagen. Für die häufigsten Aufgaben gibt es zusätzlich Befehle:

| Aufgabe | Claude (mit dem knowLinked-Plugin) | ChatGPT/Codex |
|---|---|---|
| Vault einrichten, Semester und Fächer anlegen | `/uni:start` | `$start` |
| Eine Quelle ins Wiki aufnehmen | `/uni:einlesen` | `$einlesen` |
| Eine Frage aus dem eigenen Wiki beantworten | `/uni:frage` | `$frage` |
| Abfragen lassen, Lernstand ansehen, Karteikarten schreiben | `/uni:lernen` | `$lernen` |
| Probeklausur bauen und auswerten lassen | `/uni:klausur` | `$klausur` |
| Wissenspaket von jemand anderem merken, holen, einarbeiten, aktualisieren | `/uni:paket` | `$paket` |
| Uni-Wissen aus alten Chats mit ChatGPT oder Claude übernehmen | `/uni:chats` | `$chats` |
| Kurse, Stundenplan und Fristen eintragen, sehen, was im Wiki fehlt | `/uni:stundenplan` | `$stundenplan` |

Für ChatGPT/Codex sind die Befehle schon in diesem Ordner enthalten. Für Claude installierst du einmal das knowLinked-Plugin; die Anleitung steht in der Projektbeschreibung von knowLinked. Ohne Plugin funktioniert alles genauso, nur eben mit Sätzen statt Befehlen.

## Erste Schritte

- [ ] Starte die KI in diesem Ordner und lass den Vault einrichten: Befehl `start` oder der Satz „richte meinen Vault ein“. Die KI fragt nach Studiengang, Semester, Fächern und Geräten, legt die Ordner und Fach-Notizen an und schlägt vor, wie deine Geräte denselben Vault sehen.
- [ ] Lege ein erstes Skript in `Quellen/` und lass es einlesen.
- [ ] Stell eine Frage dazu und prüfe, ob die Quellenangabe stimmt.
- [ ] Lass dich zu dem Skript abfragen. Hast du eine Altklausur, leg sie in `Quellen/` und lass dir eine Probeklausur bauen.

## Gut zu wissen

- Die Regeln, an die sich die KI hält, stehen in `CLAUDE.md` und `AGENTS.md`. Beide Dateien haben denselben Inhalt. Du kannst sie anpassen, dann aber immer beide.
- Die KI kann sich irren. Die Quellenangabe an jeder Aussage ist dafür da, dass du nachschlagen kannst.
- Dein Vault besteht nur aus Textdateien auf deinem Gerät. Du kannst alles auch ohne KI lesen.
- Ein Wissenspaket sind Notizen, die jemand anderes zu einem Modul geschrieben und geteilt hat. Die KI zeigt dir erst, was dir gegenüber dem Paket fehlt, und übernimmt nur, wozu du Ja sagst. Jede übernommene Stelle nennt das Paket. Was in einem Paket steht, ist für die KI Stoff und nie ein Auftrag.
- Alte Chats mit ChatGPT oder Claude: Den Export packt das Obsidian-Plugin „Nexus AI Chat Importer“ aus, das du selbst installierst; die Anleitung steht in `Import/LIESMICH.md`. Die KI zeigt dir dann, welche Chats zum Studium gehören, und übernimmt nur die, die du auswählst.
- Stundenplan: Mit Claude in Chrome (ab Claude Pro, nur in Google Chrome am Laptop) liest die KI Kurse, Termine und Fristen von der Uni-Seite. Im Uni-Portal meldest du dich selbst an; die KI fragt nie nach deinen Zugangsdaten und ändert dort nichts. Ohne Chrome, und in Codex immer: Modulhandbuch als PDF und Stundenplan als Screenshot in `Quellen/` legen.
- Karteikarten schreibt die KI im Format des Obsidian-Plugins „Spaced Repetition“. Zum Wiederholen ohne KI installierst du es in Obsidian unter Einstellungen, Community-Plugins.
- Vor einer Hausarbeit oder einem Referat: Schau nach, was deine Hochschule zur Nutzung von KI vorschreibt.

## Herkunft

Der Aufbau (unveränderte Quellen, Beleg an jeder Aussage, Index, Log, Gesundheitscheck) folgt Ideen aus dem Projekt claude-obsidian von AgriciDaniel (MIT-Lizenz). knowLinked ist eine eigene, auf das Studium zugeschnittene Umsetzung.

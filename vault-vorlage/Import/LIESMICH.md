# Import

Hier landen deine alten KI-Chats mit ChatGPT oder Claude. Die KI holt daraus, was zum Studium gehört, ins Wiki. Ins Wiki kommt nur, was du auswählst. Private Chats bleiben draußen.

## So geht es

1. **Export anfordern:** bei ChatGPT in den Einstellungen unter „Datenkontrollen“, bei Claude unter „Datenschutz“. Der Link kommt per Mail und gilt meist nur etwa einen Tag. Schickt Claude eine kleine JSON-Datei mit mehreren Links, lädst du daraus die ZIP-Datei mit den Unterhaltungen. Die ZIP-Datei nicht entpacken; du kannst sie hier ablegen.
2. **Plugin installieren, einmal:** In Obsidian unter Einstellungen, Community-Plugins, Durchsuchen das Plugin „Nexus AI Chat Importer“ suchen, installieren und aktivieren. Es ist ein eigenes, kostenloses Plugin und nicht Teil von knowLinked.
3. **Ordner einstellen, einmal:** In den Einstellungen von Nexus unter „Folder Structure“ die Ordner `Import/Chats`, `Import/Anhaenge` und `Import/Berichte` wählen.
4. **Importieren:** Befehlspalette (Strg+P, Mac: Cmd+P), „Import AI conversations“, ZIP-Datei wählen. Mit „Select Specific“ kannst du private Chats gleich weglassen. ChatGPT und Claude nacheinander.
5. **Sichten lassen:** Sag der KI „übernimm meine alten Chats“ oder nutze den Befehl `chats` (Claude: `/uni:chats`, Codex: `$chats`). Sie zeigt dir eine Liste der Chats mit Uni-Bezug nach Fach. Du sagst, welche Nummern ins Wiki sollen.

## Gut zu wissen

- Die Chats liegen danach als Notizen in `Import/Chats/`. Die KI liest sie nur und ändert sie nie.
- Was eine KI dir früher geantwortet hat, kann falsch sein. Im Wiki steht es deshalb mit einem Chat-Vermerk und bleibt ein Entwurf, bis du es geprüft hast.
- Was du übernommen hast, steht in der Notiz `Chats.md` im Wurzelordner.
- Nach dem Übernehmen kannst du die ZIP-Datei und Chats, die du nicht brauchst, löschen. Übernommene Chats lässt du liegen, weil das Wiki auf sie verweist.
- Ohne Plugin geht es für einzelne Chats auch: den Chat kopieren und als Notiz in `Import/Chats/` ablegen.

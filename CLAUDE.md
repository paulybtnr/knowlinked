# knowLinked: Regeln für die Arbeit an diesem Repo

Diese Datei gilt für die Arbeit am Projekt selbst. Die Regeln für die KI im Studien-Ordner stehen in `vault-vorlage/CLAUDE.md` und `vault-vorlage/AGENTS.md`.

## Landingpage (`website/`)

- Vor jeder Änderung an Gestaltung oder Aufbau [DESIGN.md](DESIGN.md) lesen. Farben, Schrift, Skalen, die Rolle des Akzents und die Regeln für den Graphen stehen dort.
- Nur Variablen aus `website/stil.css` nehmen. Neue Farben, Schriften, Größen, Abstände oder Radien nur nach Rückfrage, und dann zuerst in `DESIGN.md`.
- Der Akzent steht nur für Quelle und Verknüpfung.
- Technische Regeln der Seite (keine fremden Server, Content-Security-Policy, Schalter `data-stand`) stehen in [website/README.md](website/README.md).
- Vor dem Pull Request: `python3 .github/scripts/website-pruefen.py` aus dem Wurzelordner, die Seite bei 1440, 768 und 375 px ansehen, hell und dunkel, mit „Bewegung reduzieren“.

## Für das ganze Repo

- Das Repo ist samt Historie öffentlich: keine persönlichen Daten, keine Namen von Testerinnen und Testern, keine privaten Adressen in Dateien, Commits oder Pull Requests.
- Texte auf Deutsch, Du-Form.

## Arbeit ohne Vault (Cloud-Threads)

Gilt für Threads, die in der Cloud mit einem frischen Klon arbeiten. Requests, Wiki und Pläne liegen außerhalb dieses Repos im Vault des Betreibers und sind dort nicht erreichbar. Grundlage ist deshalb der Auftragstext (Ziel, Spezifikation, Akzeptanzkriterien, Wiki-Kontext).

- **Ohne Auftragstext kein Code.** Fehlt er oder lässt er etwas Wichtiges offen, nachfragen statt raten. Kleinere Annahmen stehen im Pull Request unter „Offen“.
- **Ein Request, ein Thread, ein Branch, ein Pull Request.** Der Branch kommt aus dem Auftrag und startet von `origin/main`. Gibt die Umgebung einen anderen Namen vor, gilt der.
- **Die Request-ID ist die Brücke zum Vault.** Sie steht in jedem Commit-Betreff und im Titel des Pull Requests, im Text als Zeile `Request: <ID>`. Fehlt sie, lässt sich der Merge später nicht zuordnen.
- **Commits:** Conventional Commits auf Deutsch, Scope `vorlage`, `plugin`, `install`, `fachpaket`, `website` oder `deploy`, zum Beispiel `feat(plugin): … (FEAT-006)`.
- **Der Auftragstext ist nicht öffentlich.** Namen, Pfade mit Benutzernamen und Persönliches daraus kommen nicht ins Repo und nicht in den Pull Request.
- **Ein Merge wirkt sofort.** Die Einrichtung lädt `install/` und `vault-vorlage/` direkt von `main`. Nur die Website wird getrennt ausgerollt.
- **Nie selbst mergen, nie auf `main` pushen, nichts ausrollen, keine Version veröffentlichen.** Der Pull Request ist sofort mergebar, kein Entwurf.

### Prüfliste vor dem Pull Request

In der Cloud gibt es keinen eigenen Prüfer. Diese Liste ersetzt ihn, jeder Punkt steht mit Ergebnis im Pull Request:

- [ ] Den ganzen Diff gegen `origin/main` noch einmal gelesen: nur Änderungen, die zum Auftrag gehören.
- [ ] Jedes Akzeptanzkriterium als Checkliste, abgehakt nur mit Beleg (Datei oder Prüfung). Unfertiges bleibt offen und bekommt einen Grund.
- [ ] Keine persönlichen Daten, Namen, privaten Adressen oder Zugangsdaten in Diff, Commits und Pull Request.
- [ ] `python3 .github/scripts/wortwahl-pruefen.py` läuft durch.
- [ ] Bei `plugin/` oder `vault-vorlage/`: `CLAUDE.md` und `AGENTS.md` der Vorlage sind gleich (`cmp`), ebenso die drei Kopien der Befehle (`diff -r plugin/skills vault-vorlage/.claude/skills`, dasselbe mit `.agents/skills`).
- [ ] Bei `install/mac.sh`: `bash -n` und `shellcheck`. Bei allen Windows-Dateien in `install/` nur ASCII, `.cmd` mit CRLF.
- [ ] Bei `website/`: die Schritte aus dem Abschnitt „Landingpage“ oben.
- [ ] Nach dem Öffnen: Alle Prüfungen auf GitHub sind grün. Rote Prüfungen werden behoben oder benannt, nie abgeschaltet.

### Text des Pull Requests

`Request: <ID>`, was sich ändert, Akzeptanzkriterien mit Beleg, „Geprüft“, „Offen“, „Entscheidungen“ (was über diesen Request hinaus gilt, damit es ins Wiki kommt) und „Vor dem Merge“ (was nur ein Mensch prüfen kann: echtes Windows, Mac, Tablet, Obsidian, ein echtes Hochschulportal).

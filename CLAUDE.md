# knowLinked: Regeln für die Arbeit an diesem Repo

Diese Datei gilt für die Arbeit am Projekt selbst. Die Regeln für die KI im Studien-Ordner stehen in `vault-vorlage/CLAUDE.md` und `vault-vorlage/AGENTS.md`.

## Landingpage (`website/`)

- Vor jeder Änderung an Gestaltung oder Aufbau [DESIGN.md](DESIGN.md) lesen. Farben, Schrift, Skalen, die Rolle des Akzents und die Regeln für den Graphen stehen dort.
- Nur Variablen aus `website/stil.css` nehmen. Neue Farben, Schriften, Größen, Abstände oder Radien nur nach Rückfrage, und dann zuerst in `DESIGN.md`.
- Der Akzent steht nur für Quelle und Verknüpfung.
- Technische Regeln der Seite (keine fremden Server, Content-Security-Policy, Schalter `data-stand`) stehen in [website/README.md](website/README.md).
- Vor dem Pull Request: `python3 .github/scripts/website-pruefen.py` aus dem Wurzelordner, die Seite bei 1440, 768 und 375 px ansehen, hell und dunkel, mit „Bewegung reduzieren“.

## Für das ganze Repo

- Das Repo wird samt Historie öffentlich: keine persönlichen Daten, keine Namen von Testerinnen und Testern, keine privaten Adressen in Dateien, Commits oder Pull Requests.
- Texte auf Deutsch, Du-Form.
- Studierende lesen „Studien-Ordner“, nicht „Vault“. „Vault“ steht nur, wo Obsidian selbst so heißt, und wird dort erklärt. `.github/scripts/wortwahl-pruefen.py` prüft das.

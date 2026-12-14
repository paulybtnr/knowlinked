# deploy/ – die Landingpage veröffentlichen

Die Landingpage aus `website/` ist eine statische Seite ohne Build-Schritt. Veröffentlicht wird sie als kleiner nginx-Container hinter einem Traefik, der TLS und das Zertifikat übernimmt. Dieser Ordner enthält alles dafür, aber **keine Angaben zum Server**: Adresse, Ordner und Zugang kommen aus Umgebungsvariablen und aus einer `.env`, die nur auf dem Server liegt.

| Datei | Zweck |
|---|---|
| `docker-compose.yml` | Container `knowlinked` (nginx, Dateisystem nur lesbar) mit den Traefik-Labels |
| `docker-compose.vorschau.yml` | Zusatz für den Vorschau-Modus: Kennwort (Basic Auth) und `noindex` |
| `nginx.conf` | liefert `www/current` aus |
| `.env.example` | Vorlage für die `.env` auf dem Server |
| `einrichten.sh` | läuft auf dem Server: legt Ordner und `.env` an |
| `deploy.sh` | läuft auf dem eigenen Rechner: veröffentlicht einen Git-Stand |
| `pruefen.sh` | prüft von außen: DNS, HTTPS, Zertifikat |
| `platzhalter/` | Platzhalterseite, solange es `website/` noch nicht gibt |

## Voraussetzungen

- Ein Server mit Docker und Traefik (Docker-Provider, Let's-Encrypt-Resolver), Zugang per SSH.
- Ein DNS-Eintrag für die Adresse, der auf den Server zeigt. **Erst der DNS-Eintrag, dann der Container:** Traefik bestellt das Zertifikat, sobald der Container läuft, und Let's Encrypt prüft dafür die Adresse von außen.
- Lokal: `git`, `ssh`, `tar`; für `pruefen.sh` zusätzlich `dig`, `curl`, `openssl`.

## Ziel angeben

Als Umgebungsvariablen oder in der Datei `deploy/ziel.env` (steht in `.gitignore`); gesetzte Umgebungsvariablen gehen vor:

```bash
KNOWLINKED_DEPLOY_HOST=<ssh-ziel>
KNOWLINKED_DEPLOY_PATH=<absoluter ordner auf dem server>
```

## Erste Einrichtung

1. `deploy/deploy.sh --einrichten` kopiert `einrichten.sh` auf den Server.
2. Auf dem Server `~/knowlinked-einrichten.sh <ordner>` starten. Das Skript legt den Ordner an (fragt bei Bedarf nach sudo), fragt die Angaben zum Traefik ab und schreibt die `.env`. Im Vorschau-Modus fragt es Benutzer und Kennwort ab; gespeichert wird nur der Hash.
3. `deploy/deploy.sh --stack` kopiert die Compose-Dateien, veröffentlicht `website/` aus `origin/main` und startet den Container. Solange es `website/` nicht gibt: `deploy/deploy.sh --stack --platzhalter`.
4. `deploy/pruefen.sh` prüft das Ergebnis von außen.

## Veröffentlichen

```bash
deploy/deploy.sh
```

Veröffentlicht `website/` aus `origin/main`. Es zählt der Git-Stand, nicht der Arbeitsordner. Vorher ansehen, was passieren würde: `deploy/deploy.sh --dry-run`.

Auf dem Server liegt jeder Stand in einem eigenen Ordner (`www/releases/<zeit>-<sha>/`), der Link `www/current` zeigt auf den aktuellen. nginx liefert den neuen Stand sofort aus, ohne Neustart. Die fünf neuesten Stände bleiben liegen.

## Zurück auf einen älteren Stand

Den alten Commit erneut veröffentlichen: `deploy/deploy.sh --ref=<sha>`. Welcher Stand gerade läuft, steht auf dem Server in der Datei `DEPLOYED`.

## Vorschau-Modus und öffentlicher Start

Im Vorschau-Modus steht in der `.env` auf dem Server die Zeile `COMPOSE_FILE=docker-compose.yml:docker-compose.vorschau.yml`. Dann verlangt Traefik ein Kennwort und setzt `X-Robots-Tag: noindex`. Zum Start die Zeilen `COMPOSE_FILE` und `BASICAUTH_USERS` aus der `.env` entfernen und im Ordner `docker compose up -d` ausführen.

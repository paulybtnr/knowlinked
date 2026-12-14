# deploy/ – die Landingpage veröffentlichen

Die Landingpage aus `website/` ist eine statische Seite ohne Build-Schritt, ihre Adresse ist `knowlinked.de`. Veröffentlicht wird sie als kleiner nginx-Container hinter einem Traefik, der TLS und das Zertifikat übernimmt. Dieser Ordner enthält alles dafür, aber **keine Angaben zum Server**: Adresse, Ordner und Zugang kommen aus Umgebungsvariablen und aus einer `.env`, die nur auf dem Server liegt.

| Datei | Zweck |
|---|---|
| `docker-compose.yml` | Container `knowlinked` (nginx, Dateisystem nur lesbar) mit den Traefik-Labels |
| `docker-compose.nebenadressen.yml` | Zusatz für Nebenadressen: dauerhafte Umleitung auf die Adresse der Seite |
| `docker-compose.vorschau.yml` | Zusatz für den Vorschau-Modus: Kennwort (Basic Auth) und `noindex` |
| `nginx.conf` | liefert `www/current` aus, bei fehlenden Adressen die Fehlerseite `404.html` |
| `.env.example` | Vorlage für die `.env` auf dem Server |
| `einrichten.sh` | läuft auf dem Server: legt Ordner und `.env` an |
| `deploy.sh` | läuft auf dem eigenen Rechner: veröffentlicht einen Git-Stand |
| `pruefen.sh` | prüft von außen: DNS, HTTPS, Zertifikat, Umleitung der Nebenadressen |
| `platzhalter/` | Platzhalterseite, solange es `website/` noch nicht gibt |

## Voraussetzungen

- Ein Server mit Docker und Traefik (Docker-Provider, Let's-Encrypt-Resolver), Zugang per SSH.
- Ein DNS-Eintrag für die Adresse (und für jede Nebenadresse), der auf den Server zeigt. **Erst der DNS-Eintrag, dann der Container:** Traefik bestellt das Zertifikat, sobald der Container läuft, und Let's Encrypt prüft dafür die Adresse von außen.
- Lokal: `git`, `ssh`, `tar`; für `pruefen.sh` zusätzlich `dig`, `curl`, `openssl`.

## Ziel angeben

Als Umgebungsvariablen oder in der Datei `deploy/ziel.env` (steht in `.gitignore`); gesetzte Umgebungsvariablen gehen vor:

```bash
KNOWLINKED_DEPLOY_HOST=<ssh-ziel>
KNOWLINKED_DEPLOY_PATH=<absoluter ordner auf dem server>
```

## Erste Einrichtung

1. `deploy/deploy.sh --einrichten` kopiert `einrichten.sh` auf den Server.
2. Auf dem Server `~/knowlinked-einrichten.sh <ordner>` starten. Das Skript legt den Ordner an (fragt bei Bedarf nach sudo), fragt die Adresse der Seite (Vorgabe `knowlinked.de`), Nebenadressen und die Angaben zum Traefik ab und schreibt die `.env`. Im Vorschau-Modus fragt es Benutzer und Kennwort ab; gespeichert wird nur der Hash.
3. `deploy/deploy.sh --stack` kopiert die Compose-Dateien, veröffentlicht `website/` aus `origin/main` und startet den Container. Solange es `website/` nicht gibt: `deploy/deploy.sh --stack --platzhalter`.
4. `deploy/pruefen.sh` prüft das Ergebnis von außen, mit Nebenadressen: `deploy/pruefen.sh knowlinked.de www.knowlinked.de`.

## Veröffentlichen

```bash
deploy/deploy.sh
```

Veröffentlicht `website/` aus `origin/main`. Es zählt der Git-Stand, nicht der Arbeitsordner. Vorher ansehen, was passieren würde: `deploy/deploy.sh --dry-run`.

Auf dem Server liegt jeder Stand in einem eigenen Ordner (`www/releases/<zeit>-<sha>/`), der Link `www/current` zeigt auf den aktuellen. nginx liefert den neuen Stand sofort aus, ohne Neustart. Die fünf neuesten Stände bleiben liegen.

## Fehlerseite

Ruft jemand eine Adresse auf, die es nicht gibt, liefert nginx `404.html` aus dem veröffentlichten Stand aus. Die Antwort trägt den Status 404 und bleibt unter der aufgerufenen Adresse, es gibt keine Umleitung. Dasselbe gilt für versteckte Dateien und für den direkten Aufruf von `/404.html`.

- **Die Seite kommt aus `website/`** und wird mit jedem Stand veröffentlicht. Änderungen an ihrem Text brauchen nur `deploy/deploy.sh`.
- **Die Regel dazu steht in `nginx.conf`.** Ändert sich diese Datei, braucht es `deploy/deploy.sh --stack`: Der Container wird neu erstellt, die Seite ist dabei einige Sekunden nicht erreichbar.
- **Ein Stand ohne `404.html`** (der Platzhalter oder ein älterer Stand über `--ref`) zeigt die schlichte Fehlerseite von nginx. Der Status bleibt 404.
- **Im Vorschau-Modus** fragt Traefik zuerst nach dem Kennwort. Ohne Kennwort antwortet auch eine fehlende Adresse mit 401.

## Zurück auf einen älteren Stand

Den alten Commit erneut veröffentlichen: `deploy/deploy.sh --ref=<sha>`. Welcher Stand gerade läuft, steht auf dem Server in der Datei `DEPLOYED`.

## Nebenadressen

Zeigen weitere Adressen auf den Server (etwa `www.knowlinked.de` oder eine frühere Adresse), leitet ein zweiter Router sie dauerhaft auf die Adresse der Seite um, also auf `https://<SITE_HOST>/<derselbe pfad>`. Jede Nebenadresse bekommt dafür ein eigenes gültiges Zertifikat; ohne das würde der Browser warnen, bevor er die Umleitung überhaupt sieht.

Eingeschaltet wird das in der `.env` auf dem Server. `einrichten.sh` schreibt die Zeilen bei der ersten Einrichtung selbst, später trägt man sie von Hand ein:

```
NEBENADRESSEN_REGEL=Host(`www.knowlinked.de`) || Host(`alt.example.org`)
COMPOSE_FILE=docker-compose.yml:docker-compose.nebenadressen.yml
```

**Im Vorschau-Modus** ersetzt die zweite Zeile die vorhandene `COMPOSE_FILE`-Zeile und endet weiter mit `:docker-compose.vorschau.yml`, also `COMPOSE_FILE=docker-compose.yml:docker-compose.nebenadressen.yml:docker-compose.vorschau.yml`. Fehlt dieser Teil, ist die Seite ohne Kennwort öffentlich. Steht `COMPOSE_FILE` zweimal in der `.env`, gilt die letzte Zeile.

Danach `deploy/deploy.sh --stack`. Zu beachten:

- **Erst der DNS-Eintrag jeder Nebenadresse.** Der Router bestellt ein Zertifikat für alle Adressen der Regel zusammen. Zeigt eine davon nicht auf den Server, schlägt die Bestellung für alle fehl, und Fehlversuche sind bei Let's Encrypt begrenzt.
- **Die Regel ohne Anführungszeichen** schreiben, mehrere Adressen mit ` || ` verbinden. Die Schreibweise gilt für Traefik 2 und 3.
- **Ohne Nebenadressen** fehlen beide Zeilen (oder `docker-compose.nebenadressen.yml` steht nicht in `COMPOSE_FILE`). Dann gibt es nur den Router der Seite.
- **Im Vorschau-Modus fragt die Nebenadresse kein Kennwort ab.** Die Umleitung liegt vor dem Kennwort: Sie verrät nur die Adresse der Seite, und die fragt dann selbst nach dem Kennwort. Läge das Kennwort davor, müsste man es zweimal eingeben, einmal je Adresse.

## Vorschau-Modus und öffentlicher Start

Im Vorschau-Modus endet die Zeile `COMPOSE_FILE` in der `.env` auf dem Server mit `docker-compose.vorschau.yml`, zum Beispiel `COMPOSE_FILE=docker-compose.yml:docker-compose.vorschau.yml`. Dann verlangt Traefik ein Kennwort und setzt `X-Robots-Tag: noindex`. Zum Start `docker-compose.vorschau.yml` aus der Zeile `COMPOSE_FILE` nehmen (bleibt nur `docker-compose.yml` übrig: die ganze Zeile entfernen), die Zeile `BASICAUTH_USERS` entfernen und im Ordner `docker compose up -d` ausführen.

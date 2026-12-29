# In drei Schritten startklar

## 1. Claude öffnen und anmelden (nur beim ersten Mal)

![Du meldest dich in der Claude-App an.](Hilfe/Bilder/schritt-1-anmelden.svg)

**Claude öffnen**: Melde dich dort an und komm dann hierher zurück.

## 2. Einrichten

![Claude öffnet deinen Studien-Ordner, der Satz „richte meinen Studien-Ordner ein“ steht schon im Feld.](Hilfe/Bilder/schritt-2-einrichten.svg)

**Einrichten starten**: Bestätige in Claude den Ordner und drück Enter, der Satz steht schon im Feld.

Claude fragt dann, ob es das Portal deiner Uni oder Hochschule lesen darf. So musst du Kurse und Termine nicht abtippen. Dafür brauchst du Google Chrome und verbindest es einmal mit Claude: [Anleitung mit Bildern](https://knowlinked.de/portal.html).

> [!question]- Claude hat sich nur geöffnet, oder es passiert nichts?
> - **Das Feld ist leer:** Claude war noch nicht angemeldet. Melde dich an und mach Schritt 2 danach noch einmal.
> - **Obsidian fragt nach:** Klick auf „Link öffnen“. Danach fragt Claude, ob es diesem Ordner vertrauen darf.
> - **Es öffnet sich gar nichts:** Starte Claude selbst, unter Windows über das Startmenü, auf dem Mac über „Programme“.
> - **Kein Link da, oder du hast den Ordner verschoben:** Wähl in Claude im Reiter „Code“ deinen Studien-Ordner aus und schreib „richte meinen Studien-Ordner ein“ oder `/start`.
> - **Du nutzt ChatGPT/Codex:** Öffne dort diesen Ordner und schreib `$start`.

## 3. Dein erstes Skript einlesen

![Aus einem Skript werden verknüpfte Seiten in deinem Wiki.](Hilfe/Bilder/schritt-3-einlesen.svg)

Leg ein Skript in den Ordner `Quellen` und schreib in Claude: **„lies das neue Skript ein“**.

## So hängt alles zusammen

Du legst deine Unterlagen ab, die KI baut daraus ein Wiki, und du fragst und lernst daraus.

```mermaid
flowchart LR
    Q["Quellen<br>deine Skripte"] -->|einlesen| W["Wiki<br>mit Seitenangabe"]
    W --> F["Fragen"]
    W --> L["Lernen"]
```

> [!info]- Die vier Teile genauer
> 1. **Ablegen:** Skripte, Folien, PDFs, Fotos von Tafelbildern und Altklausuren kommen in den Ordner `Quellen/`. Dort bleiben sie unverändert.
> 2. **Einlesen lassen:** Sag der KI „lies das neue Skript ein“. Sie schreibt eine Zusammenfassung und legt Seiten zu Themen und Begriffen im Ordner `Wiki/` an. An jeder Aussage steht, aus welcher Quelle und von welcher Seite sie stammt.
> 3. **Fragen:** „Was steht bei mir zu …?“ Die Antwort kommt aus deinem Wiki, mit Link zur Seite.
> 4. **Lernen:** „Frag mich zu … ab“ oder „Bau mir eine Probeklausur“. Was nicht sitzt, merkt sich die KI im Lernstand des Fachs.

> [!info]- Was beim Einrichten passiert
> 1. **Portal:** Die KI fragt, ob sie das Portal deiner Uni oder Hochschule lesen darf. Du meldest dich in Google Chrome selbst an. Sie ändert dort nichts und lädt Folien und Skripte nur, wenn du es erlaubst, und dann Fach für Fach, sobald du ein Fach brauchst.
> 2. **Erste Ergebnisse:** Zuerst entstehen deine Fächer, dann Stundenplan und Fristen, dann ein Kurs nach dem anderen. Was du noch nicht bestätigt hast, ist markiert. Wie weit sie ist, steht in der Notiz „Portal-Stand“.
> 3. **Rückfragen:** Zwischendurch fragt sie kurz, ob sie alles richtig verstanden hat.
> 4. **Tablet:** Zuerst ist nur der Laptop dran. Am Ende fragt sie, ob du ein Tablet hast. Du kannst es dann oder später dazunehmen: [Anleitung mit Bildern](https://knowlinked.de/tablet.html).
>
> Ohne Chrome, mit ChatGPT/Codex oder wenn du das nicht möchtest, gibst du ihr Bildschirmfotos und Dateien oder beantwortest ein paar Fragen.

## Danach

- [ ] Stell eine Frage zu deinem Skript und prüfe, ob die Quellenangabe stimmt.
- [ ] Lass dich zu dem Skript abfragen. Hast du eine Altklausur, leg sie in `Quellen/` und lass dir eine Probeklausur bauen.

Was du Claude sonst schreiben kannst, für Klausur, Referat und mehr: [So geht’s mit Claude](https://knowlinked.de/so-gehts.html), mit Sätzen zum Kopieren und Beispielen zum Durchklicken.

Zum Nachschlagen: [[Die Ordner]], [[Die Befehle]] und [[Gut zu wissen]].

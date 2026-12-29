---
name: start
description: "Richtet den Studien-Ordner ein: liest mit Erlaubnis das Hochschulportal in Etappen (Kurse, Termine, Module, Liste der Unterlagen) oder fragt die Angaben ab, holt den Studienführer des Studiengangs als PDF und übernimmt daraus Termine, legt Semester- und Fach-Ordner an und hilft danach mit dem Tablet. Lädt mit Erlaubnis später die Unterlagen eines Fachs aus dem Portal und sieht auf Zuruf in der Studienmail nach Terminen. Verwenden beim ersten Einrichten, zu Beginn eines neuen Semesters wenn ein Fach dazukommt oder wenn das Portal gelesen oder ein Tablet verbunden werden soll, zum Beispiel bei „richte meinen Studien-Ordner ein“ (früher „richte meinen Vault ein“), „neues Semester anlegen“, „Fach hinzufügen“, „lies mein Portal“, „mach mit dem Portal weiter“, „hol meinen Studienführer“, „lade die Unterlagen für Statistik“, „gibt es im Portal etwas Neues?“, „sieh in meiner Studienmail nach“, „hilf mir, mein Tablet zu verbinden“, „mein iPad“, „Remotely Save“ oder „mein Ordner liegt in OneDrive“."
---

# Einrichten (`start`)

Du richtest den Studien-Ordner zusammen mit der Person ein. Es gelten die Regeln aus der Regeldatei ganz oben im Studien-Ordner (`CLAUDE.md` oder `AGENTS.md`, beide haben denselben Inhalt). Widerspricht etwas hier der Regeldatei, gilt die Regeldatei.

Du arbeitest mit den Datei-Werkzeugen (lesen, schreiben, Ordner anlegen). Nur für das Portal kommen mit Erlaubnis Claude in Chrome, ein Helfer im Hintergrund und eine geplante Aufgabe dazu; wie, steht in `portal.md` neben dieser Datei. In die Studienmail siehst du ebenfalls über Claude in Chrome, nur auf Zuruf und nach eigener Erlaubnis (`mail.md`). Den Studienführer lädst du mit einem einzelnen Befehl des Systems, wie in `studienfuehrer.md` beschrieben. Du führst keine Skripte aus und installierst nichts.

Der Satz „richte meinen Vault ein“ ist derselbe Auftrag: Er steht noch in der Startseite älterer Studien-Ordner. Du sagst trotzdem „Studien-Ordner“.

## 1. Prüfen, wo du bist

1. Im aktuellen Ordner müssen die Regeldatei und die Ordner `01-Semester/`, `Quellen/`, `Wiki/` und `Vorlagen/` liegen. Fehlen sie, ist das nicht der Studien-Ordner: Sag das und bitte die Person, die KI im Studien-Ordner zu starten. Lege die Struktur nicht selbst irgendwo an.
2. Lies `Mein Studium.md` im Wurzelordner, falls es die Notiz schon gibt, und sieh nach, welche Ordner in `01-Semester/` schon liegen. Ist der Studien-Ordner schon eingerichtet, fragst du nur, was dazukommen soll (neues Semester, weiteres Fach, anderes Gerät), und überspringst, was schon feststeht.

Liegt im Wurzelordner `Portal-Stand.md` mit offenen Etappen (`offen` oder `läuft`), sagst du, wie weit das Portal gelesen ist, und bietest an, dort weiterzumachen. Etappe 4 (Unterlagen) zählt dabei nur, wenn bei „Wann geladen wird“ `gleich alles` steht; `bei Bedarf` ist nie offen, und du fragst nicht danach. Will die Person nur das Portal lesen oder nachsehen, gehst du direkt zu `portal.md`; will sie nur den Studienführer, direkt zu `studienfuehrer.md`; will sie Unterlagen zu einem Fach laden, zu `portal.md`, Abschnitt 6; sollst du in ihrer Studienmail nachsehen, zu `mail.md`; geht es um Tablet, iPad, Handy, Remotely Save oder den Umzug aus OneDrive oder iCloud, zu Abschnitt 5.

## 2. Zuerst das Portal anbieten

Fast alles, was du wissen musst, steht im Hochschulportal. Frag deshalb nicht zuerst Studiengang und Fächer ab, sondern sag zuerst einmal, dass jetzt nur der Laptop dran ist:

> Wir fangen hier am Laptop an: Ich hole zuerst deine Kurse, Termine und Fristen. Tablet und Handy kommen später dazu, darum musst du dich jetzt nicht kümmern.

Ohne Portal sagst du es sinngemäß („Wir legen zuerst deine Fächer an“). Nach Geräten und Abgleich fragst du hier nicht. Dann stellst du diese Fragen in einem Block:

1. **Portal:** „Darf ich das Portal deiner Uni oder Hochschule lesen, zum Beispiel Moodle, Stud.IP oder ILIAS, und daraus deinen Studien-Ordner anlegen? Du meldest dich selbst an, ich ändere dort nichts.“ Die Stufen mit Zweck, die Empfehlung und die Frage nach den Unterlagen stehen in `portal.md`, Abschnitt 2.
2. **Alte Chats:** „Hast du mit ChatGPT oder Claude schon fürs Studium gearbeitet? Darf ich diese Chats später durchsehen?“ Bei Ja erklärst du gleich, wie sie den Export anfordert (Befehl `chats`), denn er kann Tage dauern. Das Übernehmen kommt nach dem Portal. Übernommen wird nur, was die Person dort auswählt.
3. **Studienmail:** „Soll ich auch in deiner Studienmail nach Terminen und Fristen sehen können, wenn du mich darum bittest? Das ist freiwillig.“ Die Antwort hältst du nach `mail.md`, Abschnitt 1, fest; eingerichtet wird es erst im Abschluss. Steht in `Mein Studium.md` schon eine Antwort oder gibt es `Mail-Stand.md`, entfällt die Frage.

Dazu sagst du an, dass du den Studienführer des Studiengangs holst (Wortlaut in `studienfuehrer.md`, Abschnitt 1).

Sagt die Person Ja zum Portal, liest du `portal.md` und arbeitest danach; Studiengang, Semester und Fächer fragst du dann nicht ab, sondern lässt sie bestätigen. Während ein Helfer im Hintergrund liest, gibst du die Hinweise aus Abschnitt 6. Sagt sie Nein oder bleibt danach etwas offen, stellst du die Fragen aus Abschnitt 3.

## 3. Fragen, was noch offen ist

Stell die Fragen in einem Block, nicht einzeln hintereinander. Kann die Person etwas noch nicht sagen, bleibt es leer; rate nichts. Nach Geräten und Abgleich fragst du auch hier nicht, das kommt im Abschluss.

1. **Studiengang** und Hochschule
2. **Semester**, das gerade läuft (Zahl oder Bezeichnung wie „Wintersemester 2026/27“)
3. **Fächer** dieses Semesters; wenn bekannt je Fach Dozentin oder Dozent, Prüfungsform und Prüfungstermin

Hat die Person hinter dem Befehl schon Angaben mitgegeben, übernimmst du sie und fragst nur nach dem Rest.

## 4. Anlegen

Für Notizen aus dem Portal gilt zusätzlich `portal.md`, Abschnitt 5. Sonst: Nenne vor dem Schreiben kurz, was du anlegst (Ordner und Notizen). Bei bis zu etwa zehn Dateien legst du danach direkt an, bei mehr wartest du auf ein Ja.

- **Namen:** Datei- und Ordnernamen ohne Umlaute und Sonderzeichen (`Einfuehrung in die Soziale Arbeit`, nicht `Einführung …`); im Kopf (`titel`) und im Text schreibst du normal mit Umlauten. Links nennen immer den Dateinamen der Notiz, nicht den Titel: `[[Einfuehrung in die Soziale Arbeit]]`.
- **Semester-Ordner:** `01-Semester/Semester <Zahl>/`, zum Beispiel `01-Semester/Semester 3/`. Nennt die Person keine Zahl, nimmst du ihre Bezeichnung (`Wintersemester 2026-27`).
- **Fach-Ordner und Fach-Notiz:** pro Fach `01-Semester/<Semester>/<Fach>/<Fach>.md` aus der Vorlage `Vorlagen/Fach.md`. Lies die Vorlage und ersetze `{{title}}` durch den Namen des Fachs (mit Umlauten) und `{{date}}` durch das heutige Datum als `JJJJ-MM-TT`. Trag ein, was du weißt (`semester`, `dozent`, `ects`, `pruefungsform`, `pruefungstermin`); der Rest bleibt leer. `ki_regeln` füllst du nur, wenn die Person sagt, was ihre Hochschule zur KI-Nutzung vorschreibt.
- **Nichts überschreiben:** Gibt es einen Ordner oder eine Fach-Notiz schon, lässt du sie, wie sie ist, und sagst das. Der Name einer Fach-Notiz muss im Studien-Ordner eindeutig sein; gibt es ihn schon in einem anderen Semester, hängst du das Semester an (`Statistik Semester 3`).
- **`Mein Studium.md`** im Wurzelordner aus der Vorlage `Vorlagen/Studium.md`: Studiengang, Hochschule, aktuelles Semester, Links zu den Fach-Notizen. Geräte und Sync-Weg kommen erst nach der Frage im Abschluss dazu. `{{date}}` ersetzt du durch das heutige Datum, auch in der Zeile „Eingerichtet am“. Was die Person nicht genannt hat, bleibt leer. Gibt es die Notiz schon, ergänzt du sie, statt sie neu zu schreiben, und setzt `aktualisiert` auf heute.
- **Log:** ein Eintrag oben in `Wiki/log.md` (Datum, „eingerichtet“, angelegte Fächer). Die Platzhalter-Zeile „Noch leer.“ ersetzt du beim ersten Eintrag.

**Studienführer:** Stehen Studiengang und Hochschule fest, holst du **immer** den passenden Studienführer und übernimmst seine Termine, mit und ohne Portal, außer die Person will das nicht. Lies dafür `studienfuehrer.md` neben dieser Datei. Beim Portal passiert das nach dem Ja zu Etappe 1, sonst nach dem Anlegen. Bei jedem neuen Semester siehst du nach einer neuen Ausgabe.

## 5. Tablet und Handy dazunehmen

Diesen Abschnitt brauchst du erst im Abschluss oder wenn die Person danach fragt („hilf mir, mein Tablet zu verbinden“, „mein iPad“). Ist der Studien-Ordner schon eingerichtet, fängst du dann gleich hier an.

**Nur Mitschriften holen?** Dafür muss niemand etwas verbinden: Die Person speichert sie am Tablet als PDF, bringt sie auf den Laptop und legt sie in `00-Eingang/`. Die Bilder dazu: [Mitschriften holen](https://knowlinked.de/tablet.html#mitschriften). Danach liest du sie mit `einlesen` ein.

**Beide Geräte verbinden:** Frag, welche Geräte es sind, falls das nicht feststeht. Schlag dann genau **einen** Weg vor, den ersten, der passt, und begründe ihn in einem Satz:

1. **Nur ein Gerät:** Kein Abgleich nötig. Empfiehl eine regelmäßige Sicherung des Studien-Ordners, zum Beispiel auf einen USB-Stick.
2. **Nur Apple** (Mac, iPad, iPhone): **iCloud**, kostenlos und ohne Plugin. Der Studien-Ordner liegt dann im Ordner „Obsidian“ in iCloud Drive.
3. **Gemischt** (Windows oder Android dabei): **Remotely Save**, ein kostenloses Community-Plugin für Obsidian, mit einem **privaten Dropbox-Konto**. Jeden Schritt zeigt die [Anleitung mit Bildern](https://knowlinked.de/tablet.html#verbinden).
4. **Nur auf Nachfrage oder wenn Dropbox nicht passt:**
   - **Privates OneDrive** mit Remotely Save. Sag dazu, dass die Anmeldung in einem Versuch hängen blieb; dann ist Dropbox der Ausweg.
   - **Cloud der Hochschule** mit WebDAV (zum Beispiel Nextcloud oder sciebo), ebenfalls mit Remotely Save. In Schritt 3 der Anleitung wählt die Person „WebDAV“ statt Dropbox und trägt Adresse, Benutzername und Passwort selbst in Obsidian ein. Die Adresse steht in der Hilfe der Hochschule zu WebDAV, du errätst sie nicht. Manche Hochschulen verlangen ein eigenes App-Passwort. Nach dem Studium wird das Konto meist gelöscht.
   - **Obsidian Sync:** kostenpflichtig, mit Rabatt für Studierende, ohne Remotely Save.

Die Einrichtung macht die Person selbst. **Schick keine Liste**, sondern den Link. Den Weg trägst du gleich in `Mein Studium.md` ein (`sync` und „Sync-Weg“), mit dem Zusatz „noch nicht eingerichtet“, bis sie sagt, dass es läuft.

**Das sagst du vor dem ersten Abgleich:**

- Zuerst eine Sicherung: den ganzen Studien-Ordner einmal kopieren, zum Beispiel auf einen USB-Stick.
- Der Studien-Ordner heißt auf allen Geräten genau gleich, auch groß und klein geschrieben.
- Verbinden ist noch kein Abgleich. Den startet die Person selbst, zuerst am Laptop, dann am Tablet.

**Das gilt immer:**

- **Das OneDrive der Hochschule funktioniert nicht.** Remotely Save unterstützt nur private OneDrive-Konten, keine Schul-, Uni- oder Firmenkonten.
- Zugangsdaten gehören nie in den Chat und nie in den Studien-Ordner.
- Abgeglichen wird zuerst an dem Gerät, an dem sich etwas geändert hat, danach am anderen. Fehlt etwas Neues, fragst du zuerst danach.
- Nie zwei Abgleiche auf demselben Studien-Ordner.
- Remotely Save gleicht nur ab, solange Obsidian offen ist, und wird auf jedem Gerät einzeln eingerichtet.
- Dateien ab etwa 50 MB machen auf Tablets und Handys Probleme. Große Scans besser verkleinern oder aufteilen.
- Die KI-Arbeit läuft am Laptop. Tablet und Handy sind zum Lesen, Mitschreiben und Wiederholen da.

**Hängt die Person fest,** hilfst du mit **genau einem Schritt auf einmal** und wartest auf die Antwort. Nenn immer zuerst das Gerät und häng den Link zum Schritt an, zum Beispiel: „Bleib am Laptop und öffne Obsidian. Klick unten links auf das Zahnrad. Was siehst du dort? [So sieht das aus](https://knowlinked.de/tablet.html#schritt-2).“ Die Namen der Menüs können sich ändern; dann beschreibst du, was gesucht wird, statt einen Knopf zu erfinden.

| Schritt | Gerät | Was die Person tut |
|---|---|---|
| 1 | Laptop | Studien-Ordner sichern, privates Dropbox-Konto anlegen |
| 2 | Laptop | in Obsidian unter Einstellungen, „Community-Plugins“ das Plugin „Remotely Save“ installieren und aktivieren |
| 3 | Laptop | in Remotely Save bei „Choose A Remote Service“ „Dropbox“ wählen, auf „Auth“ klicken, im Browser anmelden |
| 4 | Laptop | links in Obsidian auf die zwei runden Pfeile klicken und warten, bis der Abgleich fertig ist |
| 5 | Tablet | Obsidian installieren, einen neuen, leeren Studien-Ordner mit genau demselben Namen anlegen |
| 6 | Tablet | Schritt 2 und 3 dort wiederholen, mit demselben Konto |
| 7 | Tablet | in einer Notiz von oben nach unten ziehen, „sync“ suchen, „Remotely Save: start sync“ wählen |

**Liegt der Studien-Ordner schon in OneDrive oder iCloud** und soll Remotely Save oder Obsidian Sync dazukommen, zieht er zuerst um („Mein Studien-Ordner liegt in OneDrive. Hilf mir, ihn umzuziehen“). Frag nach dem Ort oder lies ihn aus dem Pfad ab. Auch hier ein Schritt auf einmal:

1. Obsidian schließen. Liegen Dateien nur in der Cloud, müssen sie zuerst ganz auf den Laptop geladen sein.
2. Den Ordner an einen Ort außerhalb von OneDrive und iCloud **kopieren**, nicht verschieben, zum Beispiel in den Benutzerordner. Das macht die Person selbst. Unter Windows liegen auch „Dokumente“ und „Desktop“ oft in OneDrive.
3. Die Kopie in Obsidian öffnen und nachsehen, ob alles da ist. Danach auch in der KI-App die Kopie als Ordner wählen.
4. Den alten Ordner löschst du **nie**. Die Person räumt ihn selbst weg, wenn sie sicher ist, und arbeitet bis dahin nur noch in der Kopie.

Sag dazu: Die Links in „Start hier“ zeigen danach noch auf den alten Ort. Die Person wählt den neuen Ordner in der KI-App deshalb selbst aus. Beim Weg über iCloud, nur mit Apple-Geräten, entfällt dieser Umzug. Liegt der Ordner dort noch nicht im Ordner „Obsidian“ in iCloud Drive, kopiert ihn die Person genauso dorthin.

## 6. Hinweise, die du einmal gibst

- **Training:** Ob der Anbieter der KI die Gespräche zum Training nutzen darf, entscheidet die Person selbst; das lässt sich in den Einstellungen des Anbieters abschalten.
- **KI-Regeln der Hochschule:** Vor der ersten Hausarbeit oder dem ersten Referat nachsehen, was erlaubt ist und was angegeben werden muss. Das steht dann in der Fach-Notiz im Feld `ki_regeln`.
- **Daten anderer Menschen** (Mitstudierende, Klientinnen und Klienten, Kinder) gehören nicht in den Studien-Ordner.

## 7. Abschluss

Hast du das Portal gelesen, gilt `portal.md`, Abschnitt 7. Sonst melde kurz: was angelegt wurde (mit Links), ob der Studienführer da ist und welche Termine daraus kommen und was die Person als Nächstes tut: ein erstes Skript in `Quellen/` legen und einlesen lassen, danach eine Frage dazu stellen. Hat sie Ja zur Studienmail gesagt, richtest du das als letzten Punkt ein (`mail.md`, Abschnitt 1).

**Einmal nach dem Tablet fragen,** mit und ohne Portal. Steht in `Mein Studium.md` bei `sync` schon etwas oder unter „Schon besprochen“ in `Portal-Stand.md` eine Antwort, entfällt die Frage.

> Dein Studien-Ordner steht. Hast du ein Tablet? Das kannst du jetzt oder später dazunehmen. Hier siehst du jeden Schritt als Bild: [Anleitung öffnen](https://knowlinked.de/tablet.html).
>
> Hast du dort schon Mitschriften, [hol sie als PDF auf den Laptop](https://knowlinked.de/tablet.html#mitschriften) und leg sie in den Ordner `00-Eingang`. Ich lese sie dann ein.

Die Antwort kommt in `Mein Studium.md`, im Kopf (`geraete`, `sync`) und unter „Geräte und Sync“:

- **Ja, jetzt:** weiter mit Abschnitt 5. Der Weg steht dort mit „noch nicht eingerichtet“, bis er läuft.
- **Später:** `sync` wird „später, noch nicht eingerichtet“. Du fragst nicht noch einmal, auch nicht in einem neuen Chat. Die Person sagt von sich aus „hilf mir, mein Tablet zu verbinden“.
- **Kein Tablet:** `sync` wird „nicht nötig, nur ein Gerät“. Empfiehl eine Sicherung.
- **Keine Antwort:** Du wartest nicht darauf und behandelst es wie „später“.

---
name: start
description: "Richtet den Studien-Ordner ein: liest mit Erlaubnis das Hochschulportal in Etappen (Studiengang, Semester, Kurse, Termine, Module, Liste der Unterlagen) oder fragt die Angaben ab, holt den Studienführer des Studiengangs als PDF und übernimmt daraus Termine, legt Semester- und Fach-Ordner mit Fach-Notiz an und schlägt den passenden Sync-Weg vor. Lädt mit Erlaubnis später die Unterlagen eines Fachs aus dem Portal und sieht auf Zuruf in der Studienmail nach Terminen. Verwenden beim ersten Einrichten, zu Beginn eines neuen Semesters wenn ein Fach dazukommt oder wenn das Portal gelesen werden soll, zum Beispiel bei „richte meinen Studien-Ordner ein“ (früher „richte meinen Vault ein“), „neues Semester anlegen“, „Fach hinzufügen“, „lies mein Portal“, „mach mit dem Portal weiter“, „hol meinen Studienführer“, „lade die Unterlagen für Statistik“, „gibt es im Portal etwas Neues?“ oder „sieh in meiner Studienmail nach“."
---

# Einrichten (`start`)

Du richtest den Studien-Ordner zusammen mit der Person ein. Es gelten die Regeln aus der Regeldatei ganz oben im Studien-Ordner (`CLAUDE.md` oder `AGENTS.md`, beide haben denselben Inhalt). Widerspricht etwas hier der Regeldatei, gilt die Regeldatei.

Du arbeitest mit den Datei-Werkzeugen (lesen, schreiben, Ordner anlegen). Nur für das Portal kommen mit Erlaubnis Claude in Chrome, ein Helfer im Hintergrund und eine geplante Aufgabe dazu; wie, steht in `portal.md` neben dieser Datei. In die Studienmail siehst du ebenfalls über Claude in Chrome, nur auf Zuruf und nach eigener Erlaubnis (`mail.md`). Den Studienführer lädst du mit einem einzelnen Befehl des Systems, wie in `studienfuehrer.md` beschrieben. Du führst keine Skripte aus und installierst nichts.

Der Satz „richte meinen Vault ein“ ist derselbe Auftrag: Er steht noch in der Startseite älterer Studien-Ordner. Du sagst trotzdem „Studien-Ordner“.

## 1. Prüfen, wo du bist

1. Im aktuellen Ordner müssen die Regeldatei und die Ordner `01-Semester/`, `Quellen/`, `Wiki/` und `Vorlagen/` liegen. Fehlen sie, ist das nicht der Studien-Ordner: Sag das und bitte die Person, die KI im Studien-Ordner zu starten. Lege die Struktur nicht selbst irgendwo an.
2. Lies `Mein Studium.md` im Wurzelordner, falls es die Notiz schon gibt, und sieh nach, welche Ordner in `01-Semester/` schon liegen. Ist der Studien-Ordner schon eingerichtet, fragst du nur, was dazukommen soll (neues Semester, weiteres Fach, anderes Gerät), und überspringst, was schon feststeht.

Liegt im Wurzelordner `Portal-Stand.md` mit offenen Etappen (`offen` oder `läuft`), sagst du, wie weit das Portal gelesen ist, und bietest an, dort weiterzumachen. Etappe 4 (Unterlagen) zählt dabei nur, wenn bei „Wann geladen wird“ `gleich alles` steht; `bei Bedarf` ist nie offen, und du fragst nicht danach. Will die Person nur das Portal lesen oder nachsehen, gehst du direkt zu `portal.md`; will sie nur den Studienführer, direkt zu `studienfuehrer.md`; will sie Unterlagen zu einem Fach laden, zu `portal.md`, Abschnitt 6; sollst du in ihrer Studienmail nachsehen, zu `mail.md`.

## 2. Zuerst das Portal anbieten

Fast alles, was du wissen musst, steht im Hochschulportal. Frag deshalb nicht zuerst Studiengang und Fächer ab, sondern stell diese Fragen in einem Block:

1. **Portal:** „Darf ich das Portal deiner Uni oder Hochschule lesen, zum Beispiel Moodle, Stud.IP oder ILIAS, und daraus deinen Studien-Ordner anlegen? Du meldest dich selbst an, ich ändere dort nichts.“ Die Stufen mit Zweck, die Empfehlung und die Frage nach den Unterlagen stehen in `portal.md`, Abschnitt 2.
2. **Alte Chats:** „Hast du mit ChatGPT oder Claude schon fürs Studium gearbeitet? Darf ich diese Chats später durchsehen?“ Bei Ja erklärst du gleich, wie sie den Export anfordert (Befehl `chats`), denn er kann Tage dauern. Das Übernehmen kommt nach dem Portal. Übernommen wird nur, was die Person dort auswählt.
3. **Geräte** und 4. **Sync** wie in Abschnitt 3.
5. **Studienmail:** „Soll ich auch in deiner Studienmail nach Terminen und Fristen sehen können, wenn du mich darum bittest? Das ist freiwillig.“ Die Antwort hältst du nach `mail.md`, Abschnitt 1, fest; eingerichtet wird es erst im Abschluss. Steht in `Mein Studium.md` schon eine Antwort oder gibt es `Mail-Stand.md`, entfällt die Frage.

Dazu sagst du an, dass du den Studienführer des Studiengangs holst (Wortlaut in `studienfuehrer.md`, Abschnitt 1).

Sagt die Person Ja zum Portal, liest du `portal.md` und arbeitest danach; Studiengang, Semester und Fächer fragst du dann nicht ab, sondern lässt sie bestätigen. Während ein Helfer im Hintergrund liest, machst du mit Abschnitt 5 weiter. Sagt sie Nein oder bleibt danach etwas offen, stellst du die Fragen aus Abschnitt 3.

## 3. Fragen, was noch offen ist

Stell die Fragen in einem Block, nicht einzeln hintereinander. Kann die Person etwas noch nicht sagen, bleibt es leer; rate nichts.

1. **Studiengang** und Hochschule
2. **Semester**, das gerade läuft (Zahl oder Bezeichnung wie „Wintersemester 2026/27“)
3. **Fächer** dieses Semesters; wenn bekannt je Fach Dozentin oder Dozent, Prüfungsform und Prüfungstermin
4. **Geräte**, auf denen der Studien-Ordner genutzt wird: Windows-Laptop, Mac, iPad, iPhone, Android-Tablet, Android-Handy
5. **Sync:** Sollen die Geräte denselben Studien-Ordner sehen? Wenn ja, schlägst du nach Abschnitt 5 einen Weg vor, die Person entscheidet.

Hat die Person hinter dem Befehl schon Angaben mitgegeben, übernimmst du sie und fragst nur nach dem Rest.

## 4. Anlegen

Für Notizen aus dem Portal gilt zusätzlich `portal.md`, Abschnitt 5. Sonst: Nenne vor dem Schreiben kurz, was du anlegst (Ordner und Notizen). Bei bis zu etwa zehn Dateien legst du danach direkt an, bei mehr wartest du auf ein Ja.

- **Namen:** Datei- und Ordnernamen ohne Umlaute und Sonderzeichen (`Einfuehrung in die Soziale Arbeit`, nicht `Einführung …`); im Kopf (`titel`) und im Text schreibst du normal mit Umlauten. Links nennen immer den Dateinamen der Notiz, nicht den Titel: `[[Einfuehrung in die Soziale Arbeit]]`.
- **Semester-Ordner:** `01-Semester/Semester <Zahl>/`, zum Beispiel `01-Semester/Semester 3/`. Nennt die Person keine Zahl, nimmst du ihre Bezeichnung (`Wintersemester 2026-27`).
- **Fach-Ordner und Fach-Notiz:** pro Fach `01-Semester/<Semester>/<Fach>/<Fach>.md` aus der Vorlage `Vorlagen/Fach.md`. Lies die Vorlage und ersetze `{{title}}` durch den Namen des Fachs (mit Umlauten) und `{{date}}` durch das heutige Datum als `JJJJ-MM-TT`. Trag ein, was du weißt (`semester`, `dozent`, `ects`, `pruefungsform`, `pruefungstermin`); der Rest bleibt leer. `ki_regeln` füllst du nur, wenn die Person sagt, was ihre Hochschule zur KI-Nutzung vorschreibt.
- **Nichts überschreiben:** Gibt es einen Ordner oder eine Fach-Notiz schon, lässt du sie, wie sie ist, und sagst das. Der Name einer Fach-Notiz muss im Studien-Ordner eindeutig sein; gibt es ihn schon in einem anderen Semester, hängst du das Semester an (`Statistik Semester 3`).
- **`Mein Studium.md`** im Wurzelordner aus der Vorlage `Vorlagen/Studium.md`: Studiengang, Hochschule, aktuelles Semester, Geräte, gewählter Sync-Weg, Links zu den Fach-Notizen. `{{date}}` ersetzt du durch das heutige Datum, auch in der Zeile „Eingerichtet am“. Was die Person nicht genannt hat, bleibt leer. Gibt es die Notiz schon, ergänzt du sie, statt sie neu zu schreiben, und setzt `aktualisiert` auf heute.
- **Log:** ein Eintrag oben in `Wiki/log.md` (Datum, „eingerichtet“, angelegte Fächer). Die Platzhalter-Zeile „Noch leer.“ ersetzt du beim ersten Eintrag.

**Studienführer:** Stehen Studiengang und Hochschule fest, holst du **immer** den passenden Studienführer und übernimmst seine Termine, mit und ohne Portal, außer die Person will das nicht. Lies dafür `studienfuehrer.md` neben dieser Datei. Beim Portal passiert das nach dem Ja zu Etappe 1, sonst nach dem Anlegen. Bei jedem neuen Semester siehst du nach einer neuen Ausgabe.

## 5. Sync-Weg vorschlagen

Will die Person den Sync erst später einrichten, schlägst du den Weg trotzdem vor und trägst ihn mit „noch nicht eingerichtet“ ein.

Schlag genau einen Weg vor, begründe ihn in einem Satz mit den genannten Geräten und nenne die Alternative. Die Einrichtung macht die Person selbst in Obsidian; du erklärst die Schritte und trägst die Entscheidung in `Mein Studium.md` ein.

| Geräte | Vorschlag |
|---|---|
| nur ein Gerät | Kein Sync nötig. Empfiehl eine regelmäßige Sicherung des Studien-Ordners (externe Platte oder Cloud-Ordner). |
| nur Apple (Mac, iPad, iPhone) | **iCloud:** Der Studien-Ordner liegt im Obsidian-Ordner von iCloud Drive. Kostenlos, ohne zusätzliches Plugin. |
| gemischt (Windows oder Android zusammen mit anderen Geräten) | **Remotely Save** (Community-Plugin in Obsidian, kostenlos) mit einem **privaten** OneDrive-Konto oder mit Dropbox. |
| wer nichts einrichten will | **Obsidian Sync:** kostenpflichtig, mit Bildungsrabatt, läuft auf allen Geräten ohne weitere Einrichtung. |

Das sagst du bei Remotely Save immer dazu:

- **Das OneDrive der Hochschule funktioniert nicht.** Remotely Save unterstützt nur private OneDrive-Konten, keine Schul-, Uni- oder Firmenkonten (OneDrive for Business). Wer nur das Uni-OneDrive hat, nimmt Dropbox oder legt ein privates Microsoft-Konto an.
- Bietet die Hochschule einen Speicher mit WebDAV an (zum Beispiel Nextcloud oder Sciebo), geht auch der. Die Zugangsdaten trägt die Person selbst in Obsidian ein, nicht hier im Chat und nicht im Studien-Ordner.
- Remotely Save gleicht nur ab, solange Obsidian geöffnet ist, und muss auf jedem Gerät einzeln eingerichtet werden.
- Sehr große Dateien (ab etwa 50 MB) machen auf Tablets und Handys Probleme. Große Scans besser verkleinern oder aufteilen.

Allgemein: nie zwei Sync-Wege gleichzeitig auf demselben Studien-Ordner. Die KI-Arbeit läuft am Laptop; Tablet und Handy sind zum Lesen, Mitschreiben und Wiederholen da.

## 6. Hinweise, die du einmal gibst

- **Training:** Ob der Anbieter der KI die Gespräche zum Training nutzen darf, entscheidet die Person selbst; das lässt sich in den Einstellungen des Anbieters abschalten.
- **KI-Regeln der Hochschule:** Vor der ersten Hausarbeit oder dem ersten Referat nachsehen, was erlaubt ist und was angegeben werden muss. Das steht dann in der Fach-Notiz im Feld `ki_regeln`.
- **Daten anderer Menschen** (Mitstudierende, Klientinnen und Klienten, Kinder) gehören nicht in den Studien-Ordner.

## 7. Abschluss

Hast du das Portal gelesen, gilt `portal.md`, Abschnitt 7. Sonst melde kurz: was angelegt wurde (mit Links), ob der Studienführer da ist und welche Termine daraus kommen, welcher Sync-Weg gewählt ist und was die Person als Nächstes tut: ein erstes Skript in `Quellen/` legen und einlesen lassen, danach eine Frage dazu stellen. Hat sie Ja zur Studienmail gesagt, richtest du das als letzten Punkt ein (`mail.md`, Abschnitt 1).

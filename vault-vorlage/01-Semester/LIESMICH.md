# Semester

Pro Semester ein Ordner, darin pro Fach ein Ordner:

```
01-Semester/
└── Semester 1/
    ├── Stundenplan Semester 1.md               Stundenplan (Befehl „stundenplan“)
    ├── Fristen Semester 1.md                   Fristen zum Abhaken
    └── Statistik 1/
        ├── Statistik 1.md                      Fach-Notiz (Vorlage „Fach“)
        └── 2026-10-14 Statistik 1 Sitzung.md   Mitschrift (Vorlage „Mitschrift“)
```

In die Fach-Notiz gehören Dozentin oder Dozent, Zeiten, Prüfungsform und Termine. Skripte und Folien des Fachs liegen nicht hier, sondern in `Quellen/`.

Gib Mitschriften einen Namen mit Datum und Fach. Dann ist er im ganzen Vault eindeutig, und die KI kann beim Einlesen sauber auf die Mitschrift verweisen. Die Ordner und Fach-Notizen legt die KI beim Einrichten für dich an (Befehl `start`). Kurse, Stundenplan und Fristen trägt sie mit dem Befehl `stundenplan` ein, von der Uni-Seite oder aus Modulhandbuch und Screenshot; in der Fach-Notiz steht dann auch, welche Lerninhalte im Wiki noch fehlen.

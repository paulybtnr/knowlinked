---
nexus: nexus-ai-chat-importer
plugin_version: "1.8.1"
provider: chatgpt
aliases: t-Test oder Mann-Whitney-U
conversation_id: 7e5f61f8-9e56-510d-a916-978c516275d8
create_time: 2026-01-20T13:02:00.000Z
update_time: 2026-01-20T13:05:00.000Z
---

# Title: t-Test oder Mann-Whitney-U

Created: 20.01.2026 at 13:02:00
Last Updated: 20.01.2026 at 13:05:00
Chat URL: https://chatgpt.com/c/7e5f61f8-9e56-510d-a916-978c516275d8


>[!nexus_user] **User** - 20.01.2026 13:02
> Ich sitze an Statistik 1. Wann nehme ich den t-Test und wann den Mann-Whitney-U-Test? Im Skript Statistik 1 steht auf S. 41 nur eine Tabelle.
>[!nexus_agent] **Assistant** - 20.01.2026 13:03
> Beide vergleichen zwei unabhängige Gruppen.
>
> - **t-Test für unabhängige Stichproben:** Die abhängige Variable ist mindestens intervallskaliert und in beiden Gruppen ungefähr normalverteilt. Verglichen werden die Mittelwerte.
> - **Mann-Whitney-U-Test:** Er braucht nur Rangdaten, also mindestens Ordinalskala, und keine Normalverteilung. Verglichen werden die Ränge.
>
> Faustregel: Sind die Daten ordinal oder deutlich schief und die Gruppen klein, nimm den U-Test.

---

>[!nexus_user] **User** - 20.01.2026 13:05
> Danke, und laut Skript S. 41 gilt der U-Test als parameterfreies Verfahren.

# Prueft das Einrichtungs-Fenster (install/windows-fenster.ps1) und die
# Startdatei (install/knowLinked-einrichten.cmd) ohne Bedienung. Laeuft im Job
# installer-windows unter Windows PowerShell 5.1. Nur ASCII.
#
# -Teil lauf:   stiller Lauf, zweiter Lauf, belegter Ordner, Abbruch (vor dem
#               Kopieren und mittendrin)
# -Teil apps:   Knoten fuer Obsidian und Claude, die Regel fuer obsidian.json und
#               der Knopf "Claude oeffnen" ueber den Link claude://, mit Attrappen
#               fuer winget, Obsidian und Claude
# -Teil start:  Start ueber die .cmd (aus der Kopie und mit Download) und
#               ueber "irm | iex"
# -Teil bilder: jeden Zustand hell und dunkel als PNG speichern

param([Parameter(Mandatory = $true)][string]$Teil)

$ErrorActionPreference = 'Stop'
$tmp = $env:RUNNER_TEMP
if (-not $tmp) { $tmp = [IO.Path]::GetTempPath().TrimEnd('\') }
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$fenster = Join-Path $repo 'install\windows-fenster.ps1'
$vorlage = Join-Path $repo 'vault-vorlage'
$startlink = Join-Path $repo '.github\scripts\startlink-pruefen.py'
$ae = [string][char]0xE4

function Stopp([string]$Text) {
    Write-Host "FEHLER: $Text"
    exit 1
}

function Erwarte($Werte, [string]$Name, [string]$Soll) {
    if ([string]$Werte[$Name] -ne $Soll) { Stopp "$Name ist '$($Werte[$Name])', erwartet war '$Soll'." }
}

function Lies-Ergebnis([string]$Datei) {
    if (-not (Test-Path -LiteralPath $Datei)) { Stopp "Das Fenster hat kein Ergebnis geschrieben: $Datei" }
    $werte = @{}
    foreach ($zeile in [IO.File]::ReadAllLines($Datei, [Text.Encoding]::UTF8)) {
        Write-Host "    $zeile"
        $stelle = $zeile.IndexOf('=')
        if ($stelle -gt 0) { $werte[$zeile.Substring(0, $stelle)] = $zeile.Substring($stelle + 1) }
    }
    return $werte
}

# Die Angabe in Prozent eines Schritts: Das Fenster meldet alle Werte, die es
# gezeigt hat. Sie beginnt bei 0 und wird nie kleiner. 100 steht genau dann am
# Ende, wenn der Schritt gut fertig wurde, sonst kommt 100 gar nicht vor.
function Pruefe-Prozent($Werte, [int]$Nr, [bool]$Fertig) {
    $text = [string]$Werte["prozent$Nr"]
    if (-not $text) { Stopp "Schritt $Nr hat keine Angabe in Prozent gezeigt." }
    $zahlen = @($text -split ',' | ForEach-Object { [int]$_ })
    if ($zahlen[0] -ne 0) { Stopp "Die Angabe in Schritt $Nr beginnt nicht bei 0: $text" }
    for ($i = 1; $i -lt $zahlen.Count; $i++) {
        if ($zahlen[$i] -le $zahlen[$i - 1]) { Stopp "Die Angabe in Schritt $Nr steigt nicht: $text" }
    }
    if ($zahlen[-1] -gt 100) { Stopp "Die Angabe in Schritt $Nr geht ueber 100: $text" }
    if (($zahlen[-1] -eq 100) -ne $Fertig) { Stopp "Schritt ${Nr}: 100 Prozent passt nicht zum Ende des Schritts: $text" }
}

# Hat die Angabe in diesem Bereich mindestens so viele verschiedene Werte gezeigt?
function Erwarte-Werte($Werte, [int]$Nr, [int]$Von, [int]$Bis, [int]$Anzahl) {
    $treffer = @([string]$Werte["prozent$Nr"] -split ',' | Where-Object { ([int]$_ -ge $Von) -and ([int]$_ -le $Bis) })
    if ($treffer.Count -lt $Anzahl) { Stopp "Schritt ${Nr}: zwischen $Von und $Bis Prozent stehen $($treffer.Count) Werte, erwartet waren mindestens $Anzahl." }
}

# Startet das Fenster aus der Kopie und wartet, bis es sich geschlossen hat.
function Starte-Fenster([string]$Name, [string]$Ziel, [string]$Probe = 'lauf', [string]$Skript = $fenster) {
    Write-Host "== $Name =="
    $ergebnis = Join-Path $tmp "fenster-ergebnis-$Name.txt"
    if (Test-Path -LiteralPath $ergebnis) { Remove-Item -LiteralPath $ergebnis }
    $ausgabe = Join-Path $tmp "fenster-ausgabe-$Name.txt"
    $werte = "-NoProfile -ExecutionPolicy Bypass -File `"$Skript`" -Ziel `"$Ziel`" -Probe $Probe -Ergebnis `"$ergebnis`""
    $lauf = Start-Process powershell.exe -ArgumentList $werte -PassThru -RedirectStandardOutput $ausgabe -RedirectStandardError "$ausgabe.fehler"
    $fertig = $lauf.WaitForExit(240000)
    if (-not $fertig) { & taskkill.exe /PID $lauf.Id /T /F | Out-Null }
    foreach ($datei in $ausgabe, "$ausgabe.fehler") {
        if (Test-Path -LiteralPath $datei) { Get-Content -LiteralPath $datei | ForEach-Object { Write-Host "    | $_" } }
    }
    if (-not $fertig) { Stopp 'Das Fenster hat sich nach vier Minuten nicht geschlossen.' }
    return (Lies-Ergebnis $ergebnis)
}

function Warte-Auf([string]$Datei, [int]$Sekunden) {
    for ($i = 0; $i -lt ($Sekunden * 2); $i++) {
        if (Test-Path -LiteralPath $Datei) { Start-Sleep -Milliseconds 500; return }
        Start-Sleep -Milliseconds 500
    }
    Stopp "Nach $Sekunden Sekunden fehlt: $Datei"
}

# Liste aller Dateien eines Ordners mit Pruefsumme. Zeilenenden zaehlen nicht,
# weil ein geladenes Archiv andere haben kann als die Kopie.
function Liste([string]$Ordner, [switch]$OhneStart) {
    $wurzel = (Resolve-Path -LiteralPath $Ordner).Path.TrimEnd('\')
    $sha = [Security.Cryptography.SHA256]::Create()
    $latin = [Text.Encoding]::GetEncoding(28591)
    $zeilen = foreach ($datei in (Get-ChildItem -LiteralPath $wurzel -Recurse -Force -File)) {
        if ($OhneStart -and ($datei.FullName -eq (Join-Path $wurzel 'Start hier.md'))) { continue }
        $text = $latin.GetString([IO.File]::ReadAllBytes($datei.FullName)).Replace("`r", '')
        $summe = [BitConverter]::ToString($sha.ComputeHash($latin.GetBytes($text)))
        $datei.FullName.Substring($wurzel.Length + 1) + ' ' + $summe
    }
    return @($zeilen | Sort-Object)
}

# Der angelegte Ordner gleicht der Vorlage bis auf "Start hier.md": Dort steht
# zusaetzlich der Abschnitt mit dem Link zu Claude. Den prueft
# startlink-pruefen.py (Wortlaut, Kodierung, Ordner und Satz im Link) und
# vergleicht ihn mit dem Link, den das Fenster fuer seinen Knopf bildet.
function Erwarte-Gleich([string]$Ordner, [string]$Mit, [string]$Ergebnis = '') {
    $unterschied = Compare-Object (Liste $Mit -OhneStart) (Liste $Ordner -OhneStart)
    if ($unterschied) {
        $unterschied | ForEach-Object { Write-Host "    $($_.SideIndicator) $($_.InputObject)" }
        Stopp "'$Ordner' gleicht nicht '$Mit'."
    }
    $werte = @($startlink, '--vorlage', $Mit, '--vault', $Ordner, '--ziel', $Ordner)
    if ($Ergebnis) { $werte += @('--fenster', $Ergebnis) }
    & python @werte | ForEach-Object { Write-Host "    $_" }
    if ($LASTEXITCODE -ne 0) { Stopp "Der Link zu Claude in '$Ordner\Start hier.md' stimmt nicht." }
    Write-Host "    gleicht der Vorlage: $Ordner"
}

# Startet die Doppelklick-Datei in einem eigenen Konsolenfenster, wie der
# Explorer es tut. Sie muss sich sofort beenden, das Fenster laeuft dann allein.
function Starte-Cmd([string]$Datei) {
    $uhr = [Diagnostics.Stopwatch]::StartNew()
    $lauf = Start-Process cmd.exe -ArgumentList "/c `"$Datei`"" -PassThru
    if (-not $lauf.WaitForExit(10000)) { Stopp 'Die Startdatei beendet sich nicht sofort.' }
    Write-Host "    Die Startdatei war nach $($uhr.ElapsedMilliseconds) ms fertig."
}

function Starte-Server([string]$Ordner, [int]$Port) {
    $server = Start-Process python -ArgumentList '-m', 'http.server', "$Port", '--bind', '127.0.0.1', '--directory', "`"$Ordner`"" -PassThru -WindowStyle Hidden
    Start-Sleep -Seconds 3
    return $server
}

if ($Teil -eq 'lauf') {
    $env:KNOWLINKED_OHNE_APPS = '1'

    # Der Ordnername hat ein Leerzeichen und einen Umlaut, wie es bei echten
    # Benutzerordnern vorkommt.
    $ziel = Join-Path $tmp "Fenster L${ae}uft"
    $w = Starte-Fenster 'lauf' $ziel
    Erwarte $w 'zustand' 'abschluss'
    Erwarte $w 'schon-da' '0'
    Erwarte $w 'knoten1' 'fertig'
    Erwarte $w 'oeffnen' 'uebersprungen'
    Erwarte $w 'json-angelegt' '0'
    Erwarte $w 'ziel' $ziel
    # Auf dem Pruefrechner gibt es Claude nicht: Windows kennt den Link nicht,
    # und ohne Klick wurde der Knopf nicht gedrueckt.
    Erwarte $w 'claude-bekannt' 'nein'
    Erwarte $w 'claude-weg' ''
    Pruefe-Prozent $w 1 $true
    Erwarte $w 'taetigkeit1' 'Vorbereiten,Kopieren'
    Erwarte-Gleich $ziel $vorlage (Join-Path $tmp 'fenster-ergebnis-lauf.txt')
    # Nach einem guten Ende bleibt kein Protokoll-Ordner liegen.
    $reste = @(Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter 'knowlinked-fenster-*')
    if ($reste.Count -gt 0) { Stopp "Nach dem Lauf liegt noch ein Protokoll-Ordner da: $($reste[0].FullName)" }

    # Zweiter Lauf auf denselben Ordner: nichts wird ueberschrieben.
    Set-Content -LiteralPath (Join-Path $ziel 'eigene.md') -Value 'meins'
    Add-Content -LiteralPath (Join-Path $ziel 'Start hier.md') -Value 'meine Zeile'
    $vorher = Liste $ziel
    $w = Starte-Fenster 'zweiter-lauf' $ziel
    Erwarte $w 'zustand' 'abschluss'
    Erwarte $w 'schon-da' '1'
    Erwarte $w 'knoten1' 'fertig'
    if (Compare-Object $vorher (Liste $ziel)) { Stopp 'Der zweite Lauf hat den Ordner veraendert.' }

    # Belegter Ordner: das Fenster bleibt beim Ordner und schlaegt einen neuen vor.
    $belegt = Join-Path $tmp 'Fenster belegt'
    [void](New-Item -ItemType Directory -Path $belegt -Force)
    Set-Content -LiteralPath (Join-Path $belegt 'notiz.txt') -Value 'meins'
    $vorher = Liste $belegt
    $w = Starte-Fenster 'belegt' $belegt
    Erwarte $w 'zustand' 'belegt'
    Erwarte $w 'vorschlag' "$belegt-knowLinked"
    Erwarte $w 'knoten1' 'offen'
    if (Compare-Object $vorher (Liste $belegt)) { Stopp 'Der belegte Ordner wurde veraendert.' }
    if (Test-Path -LiteralPath "$belegt-knowLinked") { Stopp 'Der vorgeschlagene Ordner wurde schon angelegt.' }

    # Abbruch: Der Lauf haelt vor dem naechsten Schritt an und loescht nichts.
    $halt = Join-Path $tmp 'Fenster Abbruch'
    $w = Starte-Fenster 'abbruch' $halt 'abbruch'
    Erwarte $w 'zustand' 'angehalten'
    Erwarte $w 'knoten1' 'offen'
    Erwarte $w 'prozent1' '0'
    if ((Test-Path -LiteralPath $halt) -and (Get-ChildItem -LiteralPath $halt -Force)) { Stopp 'Nach dem Abbruch liegt etwas im Ordner.' }

    # Fehler: Die Vorlage fehlt. Die Angabe bleibt stehen und zeigt keine 100.
    $env:KNOWLINKED_QUELLE = Join-Path $tmp 'gibt-es-nicht'
    try { $w = Starte-Fenster 'fehler' (Join-Path $tmp 'Fenster Fehler') }
    finally { $env:KNOWLINKED_QUELLE = '' }
    Erwarte $w 'zustand' 'fehler'
    Erwarte $w 'knoten1' 'hinweis'
    Pruefe-Prozent $w 1 $false

    # Abbruch, waehrend die Vorlage kopiert wird: Das Kopieren laeuft zu Ende,
    # und das Fenster zeigt den Ordner als angelegt. Damit das Kopieren sicher
    # laenger dauert, als das Fenster zum Anhalten braucht, bekommt eine Kopie
    # des Projekts viele kleine Dateien dazu.
    $projekt = Join-Path $tmp 'fenster-projekt'
    [void](New-Item -ItemType Directory -Path (Join-Path $projekt 'install') -Force)
    Copy-Item (Join-Path $repo 'install\windows-fenster.ps1'), (Join-Path $repo 'install\windows.ps1') (Join-Path $projekt 'install')
    Copy-Item -LiteralPath $vorlage -Destination $projekt -Recurse
    $fuellung = Join-Path $projekt 'vault-vorlage\Fuellung'
    [void](New-Item -ItemType Directory -Path $fuellung -Force)
    foreach ($nr in 1..4000) { [IO.File]::WriteAllText((Join-Path $fuellung "datei-$nr.txt"), 'x') }
    $spaet = Join-Path $tmp 'Fenster Abbruch Kopieren'
    $w = Starte-Fenster 'abbruch-kopieren' $spaet 'abbruch-spaet' (Join-Path $projekt 'install\windows-fenster.ps1')
    Erwarte $w 'zustand' 'angehalten'
    Erwarte $w 'knoten1' 'fertig'
    Erwarte $w 'knoten2' 'offen'
    Pruefe-Prozent $w 1 $false
    Erwarte-Gleich $spaet (Join-Path $projekt 'vault-vorlage') (Join-Path $tmp 'fenster-ergebnis-abbruch-kopieren.txt')
}
elseif ($Teil -eq 'apps') {
    # Attrappen: winget antwortet mit den Codes aus zwei Variablen, "Obsidian"
    # schreibt nur auf, womit es gestartet wurde. So laeuft nichts Echtes.
    $attrappen = Join-Path $tmp 'fenster-attrappen'
    [void](New-Item -ItemType Directory -Path $attrappen -Force)
    $protokoll = Join-Path $attrappen 'obsidian-start.txt'
    # Beim Installieren schreibt die Attrappe Zeilen wie winget und laesst sich
    # dazwischen Zeit, damit die Angabe in Prozent etwas zu zeigen hat.
    $warte = 'ping -n 5 127.0.0.1 >nul'
    $winget = '@echo off', 'if "%1"=="list" exit /b %KNOWLINKED_TEST_WINGET_LIST%', 'if not "%1"=="install" exit /b 0',
        'echo Downloading https://example.invalid/setup.exe', $warte, 'echo   24.0 MB / 48.0 MB', $warte,
        'echo Successfully verified installer hash', $warte, 'exit /b %KNOWLINKED_TEST_WINGET_INSTALL%'
    [IO.File]::WriteAllLines((Join-Path $attrappen 'winget.cmd'), [string[]]$winget, [Text.Encoding]::ASCII)
    $obsidian = Join-Path $attrappen 'obsidian-attrappe.cmd'
    [IO.File]::WriteAllLines($obsidian, [string[]]@('@echo off', "echo gestartet %* >> `"$protokoll`""), [Text.Encoding]::ASCII)
    $env:PATH = "$attrappen;$env:PATH"
    $env:KNOWLINKED_OHNE_APPS = ''
    $json = Join-Path $tmp 'fenster-obsidian\obsidian.json'
    $env:KNOWLINKED_OBSIDIAN_JSON = $json
    $env:KNOWLINKED_OBSIDIAN_EXE = $obsidian
    if (Test-Path -LiteralPath 'Registry::HKEY_CLASSES_ROOT\obsidian') { Stopp 'Auf dem Pruefrechner ist obsidian:// schon eingetragen.' }

    # A: Beide Apps fehlen und lassen sich installieren. obsidian.json gibt es
    # noch nicht, also legt das Fenster sie mit genau einem Eintrag an.
    $env:KNOWLINKED_TEST_WINGET_LIST = '1'
    $env:KNOWLINKED_TEST_WINGET_INSTALL = '0'
    $zielA = Join-Path $tmp 'Fenster Apps A'
    $w = Starte-Fenster 'apps-a' $zielA
    Erwarte $w 'zustand' 'abschluss'
    foreach ($nr in 1..4) { Erwarte $w "knoten$nr" 'fertig' }
    Erwarte $w 'oeffnen' 'geoeffnet'
    Erwarte $w 'json-angelegt' '1'
    # Die Angabe steigt zwischen den Zwischenstaenden von selbst weiter: 10 beim
    # Beginn des Ladens, 37 bei halber Datei, 65 beim Beginn der Installation.
    foreach ($nr in 2, 3) {
        Pruefe-Prozent $w $nr $true
        Erwarte $w "taetigkeit$nr" 'Nachsehen,Laden,Installieren'
        Erwarte-Werte $w $nr 11 36 2
        Erwarte-Werte $w $nr 37 37 1
        Erwarte-Werte $w $nr 38 64 2
        Erwarte-Werte $w $nr 65 65 1
        Erwarte-Werte $w $nr 66 99 2
    }
    $inhalt = [IO.File]::ReadAllText($json)
    Write-Host "    obsidian.json: $inhalt"
    $bytes = [IO.File]::ReadAllBytes($json)
    if ($bytes[0] -ne 123) { Stopp 'obsidian.json beginnt nicht mit einer Klammer (BOM?).' }
    $eintraege = @((ConvertFrom-Json $inhalt).vaults.PSObject.Properties)
    if ($eintraege.Count -ne 1) { Stopp 'obsidian.json hat nicht genau einen Eintrag.' }
    if ($eintraege[0].Name -notmatch '^[0-9a-f]{16}$') { Stopp 'Die Kennung ist nicht 16 Hex-Zeichen lang.' }
    if ($eintraege[0].Value.path -ne $zielA) { Stopp 'Der Pfad in obsidian.json passt nicht.' }
    if ($eintraege[0].Value.open -ne $true) { Stopp 'open ist nicht true.' }
    if ([long]$eintraege[0].Value.ts -lt 1700000000000) { Stopp 'ts ist keine Zeit in Millisekunden.' }
    Warte-Auf $protokoll 20
    Remove-Item -LiteralPath $protokoll

    # B: Beide Apps sind schon da, obsidian.json gibt es schon. Das Fenster
    # fasst die Datei nicht an und sagt, dass ein Klick fehlt.
    $env:KNOWLINKED_TEST_WINGET_LIST = '0'
    $summe = (Get-FileHash -LiteralPath $json).Hash
    $zielB = Join-Path $tmp 'Fenster Apps B'
    $w = Starte-Fenster 'apps-b' $zielB
    Erwarte $w 'zustand' 'abschluss'
    Erwarte $w 'knoten2' 'fertig'
    Erwarte $w 'knoten3' 'fertig'
    Erwarte $w 'knoten4' 'hinweis'
    foreach ($nr in 2, 3) {
        Pruefe-Prozent $w $nr $true
        Erwarte $w "taetigkeit$nr" 'Nachsehen'
    }
    Erwarte $w 'oeffnen' 'klick'
    Erwarte $w 'json-angelegt' '0'
    if ((Get-FileHash -LiteralPath $json).Hash -ne $summe) { Stopp 'Das Fenster hat eine vorhandene obsidian.json veraendert.' }
    Warte-Auf $protokoll 20
    Remove-Item -LiteralPath $protokoll

    # C: Der Ordner A steht schon in obsidian.json, und Windows kennt
    # obsidian://. Dann oeffnet das Fenster ihn ueber den Link.
    $schluessel = 'HKCU:\Software\Classes\obsidian'
    [void](New-Item -Path "$schluessel\shell\open\command" -Force)
    Set-ItemProperty -LiteralPath $schluessel -Name '(default)' -Value 'URL:obsidian'
    Set-ItemProperty -LiteralPath $schluessel -Name 'URL Protocol' -Value ''
    Set-ItemProperty -LiteralPath "$schluessel\shell\open\command" -Name '(default)' -Value "`"$obsidian`" `"%1`""
    try {
        $w = Starte-Fenster 'apps-c' $zielA
        Erwarte $w 'zustand' 'abschluss'
        Erwarte $w 'schon-da' '1'
        Erwarte $w 'knoten4' 'fertig'
        Erwarte $w 'oeffnen' 'geoeffnet'
        if ((Get-FileHash -LiteralPath $json).Hash -ne $summe) { Stopp 'Das Fenster hat eine vorhandene obsidian.json veraendert.' }
        Warte-Auf $protokoll 20
        $start = Get-Content -LiteralPath $protokoll -Raw
        Write-Host "    Start von Obsidian: $start"
        # Windows setzt beim Weiterreichen einen Schraegstrich hinter "open".
        if ($start -notmatch 'obsidian://open/?\?path=') { Stopp 'Obsidian wurde nicht ueber den Link gestartet.' }
    }
    finally {
        Remove-Item -LiteralPath $schluessel -Recurse -Force
    }

    # D: Claude ist installiert, und Windows kennt claude://. Der Knopf "Claude
    # oeffnen" startet dann den Link mit dem Studien-Ordner und dem Satz. Die
    # Attrappe schreibt auf, was bei ihr ankommt.
    if (Test-Path -LiteralPath 'Registry::HKEY_CLASSES_ROOT\claude') { Stopp 'Auf dem Pruefrechner ist claude:// schon eingetragen.' }
    $claudeProtokoll = Join-Path $attrappen 'claude-start.txt'
    $claude = Join-Path $attrappen 'claude-attrappe.ps1'
    [IO.File]::WriteAllLines($claude, [string[]]@('param([string]$Link)', "[IO.File]::WriteAllText('$claudeProtokoll', `$Link)"), [Text.Encoding]::ASCII)
    $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $schluessel = 'HKCU:\Software\Classes\claude'
    [void](New-Item -Path "$schluessel\shell\open\command" -Force)
    Set-ItemProperty -LiteralPath $schluessel -Name '(default)' -Value 'URL:claude'
    Set-ItemProperty -LiteralPath $schluessel -Name 'URL Protocol' -Value ''
    Set-ItemProperty -LiteralPath "$schluessel\shell\open\command" -Name '(default)' -Value "`"$powershell`" -NoProfile -ExecutionPolicy Bypass -File `"$claude`" `"%1`""
    try {
        $w = Starte-Fenster 'apps-d' $zielA 'claude'
        Erwarte $w 'zustand' 'abschluss'
        Erwarte $w 'schon-da' '1'
        Erwarte $w 'knoten3' 'fertig'
        # "api": Windows selbst nennt eine App fuer den Link (AssocQueryString).
        Erwarte $w 'claude-bekannt' 'api'
        Erwarte $w 'claude-weg' 'link'
        Warte-Auf $claudeProtokoll 30
        $start = [IO.File]::ReadAllText($claudeProtokoll)
        Write-Host "    Start von Claude: $start"
        if ($start -ne $w['claude-link']) { Stopp "Bei Claude kam ein anderer Link an als der, den das Fenster gebildet hat: $($w['claude-link'])" }
        # Der Ordner A wurde in Fall A vom Fenster angelegt: In "Start hier.md"
        # steht derselbe Link, und er fuehrt zu diesem Ordner.
        & python $startlink --vorlage $vorlage --vault $zielA --ziel $zielA --fenster (Join-Path $tmp 'fenster-ergebnis-apps-d.txt') | ForEach-Object { Write-Host "    $_" }
        if ($LASTEXITCODE -ne 0) { Stopp 'Der Link des Knopfs passt nicht zum Link in Start hier.md.' }
    }
    finally {
        Remove-Item -LiteralPath $schluessel -Recurse -Force
    }
}
elseif ($Teil -eq 'start') {
    $env:KNOWLINKED_OHNE_APPS = '1'
    $env:KNOWLINKED_FENSTER_PROBE = 'lauf'

    # 1. Doppelklick-Datei aus der Kopie: Das Fenster-Skript liegt daneben.
    Write-Host '== cmd aus der Kopie =='
    $ziel = Join-Path $tmp 'Fenster Start Kopie'
    $ergebnis = Join-Path $tmp 'fenster-ergebnis-cmd-kopie.txt'
    $env:KNOWLINKED_ZIEL = $ziel
    $env:KNOWLINKED_FENSTER_ERGEBNIS = $ergebnis
    Starte-Cmd (Join-Path $repo 'install\knowLinked-einrichten.cmd')
    Warte-Auf $ergebnis 240
    $w = Lies-Ergebnis $ergebnis
    Erwarte $w 'zustand' 'abschluss'
    Erwarte $w 'fensterzustand' 'Normal'
    Erwarte-Gleich $ziel $vorlage $ergebnis

    # 2. Doppelklick-Datei allein in einem Ordner: Sie laedt beide Skripte, und
    # windows.ps1 laedt die Vorlage. Alles kommt von einem Server auf dem Pruefrechner.
    $netz = Join-Path $tmp 'fenster-netz'
    [void](New-Item -ItemType Directory -Path $netz -Force)
    Copy-Item (Join-Path $repo 'install\windows-fenster.ps1'), (Join-Path $repo 'install\windows.ps1') $netz
    & git -C $repo archive --format=zip --prefix=knowlinked-main/ -o (Join-Path $netz 'main.zip') HEAD
    if ($LASTEXITCODE -ne 0) { Stopp 'git archive hat nicht geklappt.' }
    $allein = Join-Path $tmp 'fenster-allein'
    [void](New-Item -ItemType Directory -Path $allein -Force)
    Copy-Item (Join-Path $repo 'install\knowLinked-einrichten.cmd') $allein
    # Eine fremde Datei mit dem Namen des Fenster-Skripts daneben, wie sie in
    # einem Download-Ordner liegen koennte: Die Startdatei darf sie nicht starten.
    $spur = Join-Path $tmp 'fenster-fremde-datei.txt'
    if (Test-Path -LiteralPath $spur) { Remove-Item -LiteralPath $spur }
    Set-Content -LiteralPath (Join-Path $allein 'windows-fenster.ps1') -Value "Set-Content -LiteralPath '$spur' -Value 'gestartet'" -Encoding ASCII
    $server = Starte-Server $netz 8766
    try {
        Write-Host '== cmd mit Download =='
        $env:KNOWLINKED_BASIS_URL = 'http://127.0.0.1:8766'
        $env:KNOWLINKED_ARCHIV_URL = 'http://127.0.0.1:8766/main.zip'
        $ziel = Join-Path $tmp 'Fenster Start Download'
        $ergebnis = Join-Path $tmp 'fenster-ergebnis-cmd-download.txt'
        $env:KNOWLINKED_ZIEL = $ziel
        $env:KNOWLINKED_FENSTER_ERGEBNIS = $ergebnis
        Starte-Cmd (Join-Path $allein 'knowLinked-einrichten.cmd')
        Warte-Auf $ergebnis 240
        $w = Lies-Ergebnis $ergebnis
        Erwarte $w 'zustand' 'abschluss'
        Erwarte $w 'fensterzustand' 'Normal'
        Pruefe-Prozent $w 1 $true
        Erwarte $w 'taetigkeit1' 'Vorbereiten,VorlageLaden,Kopieren'
        Erwarte-Gleich $ziel $vorlage $ergebnis
        if (Test-Path -LiteralPath $spur) { Stopp 'Die Startdatei hat eine fremde Datei neben sich gestartet.' }

        # 3. Das Fenster-Skript wie "irm | iex": Es laedt windows.ps1 selbst.
        # Der Ordner hat Leerzeichen, Klammern und einen Umlaut im Namen: So
        # prueft der Vergleich unten auch die Kodierung im Link des Fensters.
        Write-Host '== irm | iex =='
        $ziel = Join-Path $tmp "Fenster Start iex (WS 26) ${ae}lter"
        $ergebnis = Join-Path $tmp 'fenster-ergebnis-iex.txt'
        $env:KNOWLINKED_ZIEL = $ziel
        $env:KNOWLINKED_FENSTER_ERGEBNIS = $ergebnis
        $zeile = "`$ErrorActionPreference = 'Stop'; Invoke-RestMethod 'http://127.0.0.1:8766/windows-fenster.ps1' | Invoke-Expression"
        $lauf = Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"$zeile`"" -PassThru
        if (-not $lauf.WaitForExit(240000)) {
            & taskkill.exe /PID $lauf.Id /T /F | Out-Null
            Stopp 'Das Fenster hat sich nach vier Minuten nicht geschlossen.'
        }
        $w = Lies-Ergebnis $ergebnis
        Erwarte $w 'zustand' 'abschluss'
        Erwarte-Gleich $ziel $vorlage $ergebnis
    }
    finally {
        Stop-Process -Id $server.Id -Force
    }
    # Der Ordner fuer die geladenen Skripte ist wieder weg.
    Start-Sleep -Seconds 5
    $reste = @(Get-ChildItem -LiteralPath ([IO.Path]::GetTempPath()) -Directory -Filter 'knowlinked-start-*')
    if ($reste.Count -gt 0) { Stopp "Die Startdatei hat ihren Ordner nicht weggeraeumt: $($reste[0].FullName)" }
}
elseif ($Teil -eq 'bilder') {
    $bilder = Join-Path $tmp 'fenster-bilder'
    $lauf = Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$fenster`" -Bilder `"$bilder`"" -PassThru -RedirectStandardOutput (Join-Path $tmp 'fenster-bilder.txt')
    if (-not $lauf.WaitForExit(240000)) {
        & taskkill.exe /PID $lauf.Id /T /F | Out-Null
        Stopp 'Die Bilder waren nach vier Minuten nicht fertig.'
    }
    Get-Content -LiteralPath (Join-Path $tmp 'fenster-bilder.txt') | ForEach-Object { Write-Host "    $_" }
    Add-Type -AssemblyName System.Drawing
    foreach ($thema in 'dunkel', 'hell') {
        $nr = 0
        foreach ($name in 'start', 'laeuft', 'abschluss', 'belegt', 'abbruch', 'schon-eingerichtet', 'abschluss-offen', 'fehler') {
            $nr++
            $datei = Join-Path $bilder "$nr-$name-$thema.png"
            if (-not (Test-Path -LiteralPath $datei)) { Stopp "Das Bild fehlt: $datei" }
            $bild = [Drawing.Image]::FromFile($datei)
            $mass = "$($bild.Width)x$($bild.Height)"
            $bild.Dispose()
            Write-Host "    $nr-$name-$thema.png $mass"
            if ($mass -ne '1680x1080') { Stopp "Das Bild $datei ist $mass gross, erwartet war 1680x1080 (840 mal 540 Punkte)." }
        }
    }
}
else {
    Stopp "Unbekannter Teil: $Teil"
}
Write-Host 'In Ordnung.'

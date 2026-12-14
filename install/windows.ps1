# knowLinked: Einrichtung unter Windows.
#
# Start mit einer Zeile in PowerShell:
#   irm https://raw.githubusercontent.com/paulybtnr/knowlinked/main/install/windows.ps1 | iex
# oder aus einer Kopie des Projekts:
#   powershell -ExecutionPolicy Bypass -File install\windows.ps1
#
# Was das Skript tut, steht in install/README.md. Es ueberschreibt nichts und
# fragt kein Passwort ab.
#
# Hinweis fuer Mitwirkende: Diese Datei enthaelt nur ASCII-Zeichen. Umlaute in
# den Meldungen entstehen ueber die Variablen $ae, $oe, $ue, $ss. So sehen sie
# in Windows PowerShell 5.1 und in PowerShell 7 gleich aus, egal ob das Skript
# aus einer Datei oder ueber "irm | iex" startet. Kein "exit" im Ablauf, sonst
# schliesst sich bei "irm | iex" das Fenster.

param(
    [string]$Ziel = $env:KNOWLINKED_ZIEL,
    [string]$Quelle = $env:KNOWLINKED_QUELLE,
    [switch]$OhneApps,
    [switch]$OhnePlugin,
    [switch]$Ja
)

function Start-KnowLinkedEinrichtung {
    param(
        [string]$Ziel,
        [string]$Quelle,
        [bool]$OhneApps,
        [bool]$OhnePlugin,
        [bool]$Ja,
        [string]$SkriptOrdner
    )

    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    $ae = [string][char]0xE4
    $oe = [string][char]0xF6
    $ue = [string][char]0xFC
    $ss = [string][char]0xDF
    # PowerShell unterscheidet bei Variablen nicht zwischen Gross und Klein,
    # darum eigene Namen fuer die grossen Umlaute.
    $grossUe = [string][char]0xDC
    $grossOe = [string][char]0xD6

    $repo = 'paulybtnr/knowlinked'
    $archivUrl = "https://github.com/$repo/archive/refs/heads/main.zip"
    # KNOWLINKED_ARCHIV_URL ist fuer Tests und fuer Kopien des Projekts (Forks) da:
    # ein ZIP, das einen Ordner "vault-vorlage" enthaelt.
    if ($env:KNOWLINKED_ARCHIV_URL) { $archivUrl = $env:KNOWLINKED_ARCHIV_URL }
    $plugin = 'uni@knowlinked'
    $seiteObsidian = 'https://obsidian.md/download'
    $seiteClaude = 'https://claude.com/download'

    $offen = New-Object System.Collections.Generic.List[string]
    $tmp = $null

    function Sag([string]$Text) { Write-Host $Text }
    function Schritt([string]$Text) { Write-Host ''; Write-Host "== $Text ==" }
    function Gut([string]$Text) { Write-Host "  + $Text" -ForegroundColor Green }
    function Warne([string]$Text) { Write-Host "  ! $Text" -ForegroundColor Yellow }

    function Frage([string]$Text, [string]$Vorgabe) {
        if ($Ja) { return $Vorgabe }
        $antwort = Read-Host $Text
        if ([string]::IsNullOrWhiteSpace($antwort)) { return $Vorgabe }
        return $antwort.Trim().Trim('"').Trim()
    }

    function Test-Befehl([string]$Name) {
        return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
    }

    function Test-Paket([string]$Id) {
        & winget list --id $Id -e --accept-source-agreements | Out-Null
        return ($LASTEXITCODE -eq 0)
    }

    function Install-App([string]$Name, [string]$Id, [string]$Seite) {
        if (Test-Befehl 'winget') {
            if (Test-Paket $Id) {
                Gut "$Name ist schon installiert."
                return
            }
            Sag "  $Name wird mit winget installiert (winget install --id $Id) ..."
            & winget install --id $Id -e --source winget --accept-source-agreements --accept-package-agreements | Out-Host
            if ($LASTEXITCODE -eq 0) {
                Gut "$Name ist installiert."
                return
            }
            Warne "winget konnte $Name nicht installieren. Weiter ${ue}ber die Download-Seite."
        }
        else {
            Sag "  winget ist auf diesem Rechner nicht vorhanden."
        }
        Sag "  Ich ${oe}ffne die Download-Seite von ${Name}: $Seite"
        try { Start-Process $Seite } catch { Warne "Die Seite lie${ss} sich nicht ${oe}ffnen." }
        if (-not $Ja) {
            [void](Read-Host "  Installiere $Name, dann Enter dr${ue}cken (oder gleich Enter, um das sp${ae}ter zu tun)")
        }
        $offen.Add("$Name installieren, falls noch nicht geschehen: $Seite")
    }

    function Add-PluginHinweis {
        $offen.Add("Plugin in Claude installieren. Im Code-Tab der Claude-App oder in Claude Code, gestartet im Vault-Ordner, nacheinander eingeben:`n      /plugin marketplace add $repo`n      /plugin install $plugin`n    Ohne Plugin geht alles genauso, mit ganzen S${ae}tzen statt Befehlen.")
    }

    function Install-Plugin {
        if (-not (Test-Befehl 'claude')) {
            Sag "  Der Befehl 'claude' (Claude Code) ist auf diesem Rechner nicht vorhanden."
            Sag "  Das Plugin installierst du mit zwei Zeilen in Claude, sie stehen unten."
            Add-PluginHinweis
            return
        }
        $liste = (& claude plugin marketplace list | Out-String)
        if ($liste -notmatch '(^|[^\w/.-])knowlinked($|[^\w/.-])') {
            Sag "  claude plugin marketplace add $repo"
            & claude plugin marketplace add $repo | Out-Host
            if ($LASTEXITCODE -ne 0) {
                Warne "Der Marketplace 'knowlinked' lie${ss} sich nicht hinzuf${ue}gen."
                Add-PluginHinweis
                return
            }
        }
        Sag "  claude plugin install $plugin"
        & claude plugin install $plugin | Out-Host
        if ($LASTEXITCODE -eq 0) {
            Gut "Plugin $plugin ist installiert. Die Befehle hei${ss}en /uni:start, /uni:einlesen, /uni:frage, /uni:lernen, /uni:klausur, /uni:paket, /uni:chats und /uni:stundenplan."
        }
        else {
            Warne "Das Plugin $plugin lie${ss} sich nicht installieren."
            Add-PluginHinweis
        }
    }

    try {
        Sag 'knowLinked einrichten'
        Sag "Obsidian, Claude und dein Studien-Vault. Es wird nichts ${ue}berschrieben."

        Schritt '1. Wohin soll dein Studien-Vault?'
        $vorgabe = Join-Path $env:USERPROFILE 'Studium'
        if ([string]::IsNullOrWhiteSpace($Ziel)) {
            $Ziel = Frage "  Ordner (Enter f${ue}r $vorgabe)" $vorgabe
        }
        $Ziel = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Ziel)
        if (Test-Path -LiteralPath $Ziel) {
            $istOrdner = Test-Path -LiteralPath $Ziel -PathType Container
            $inhalt = @()
            if ($istOrdner) { $inhalt = @(Get-ChildItem -LiteralPath $Ziel -Force) }
            if ((-not $istOrdner) -or ($inhalt.Count -gt 0)) {
                Warne "'$Ziel' gibt es schon und ist nicht leer. Ich ${ue}berschreibe nichts."
                Warne 'Starte noch einmal und nenne einen anderen Ordner.'
                return $false
            }
        }
        Gut "Ziel: $Ziel"

        Schritt '2. Vorlage holen und kopieren'
        $vorlage = $null
        if (-not [string]::IsNullOrWhiteSpace($Quelle)) {
            $vorlage = Join-Path $Quelle 'vault-vorlage'
            if (-not (Test-Path -LiteralPath (Join-Path $vorlage 'CLAUDE.md'))) {
                Warne "In '$Quelle' liegt keine Vorlage (vault-vorlage\CLAUDE.md fehlt)."
                return $false
            }
            Gut "Vorlage aus der Kopie: $Quelle"
        }
        elseif ((-not [string]::IsNullOrWhiteSpace($SkriptOrdner)) -and
            (Test-Path -LiteralPath (Join-Path $SkriptOrdner '..\vault-vorlage\CLAUDE.md'))) {
            $vorlage = (Resolve-Path -LiteralPath (Join-Path $SkriptOrdner '..\vault-vorlage')).Path
            Gut 'Vorlage aus der Kopie neben dem Skript.'
        }
        else {
            Sag '  Vorlage wird von GitHub geladen ...'
            $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('knowlinked-' + [Guid]::NewGuid().ToString('N'))
            [void](New-Item -ItemType Directory -Path $tmp)
            $zip = Join-Path $tmp 'knowlinked.zip'
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
                Invoke-WebRequest -Uri $archivUrl -OutFile $zip -UseBasicParsing
            }
            catch {
                Warne "Der Download von $archivUrl hat nicht geklappt."
                Warne "Pr${ue}fe die Internetverbindung. Solange das Projekt noch nicht ${oe}ffentlich ist,"
                Warne 'geht nur der Start aus einer Kopie des Projekts.'
                return $false
            }
            Expand-Archive -LiteralPath $zip -DestinationPath $tmp
            # Der oberste Ordner im Archiv heisst nach Projekt und Zweig, darum suchen.
            $vorlage = Get-ChildItem -LiteralPath $tmp -Directory |
                ForEach-Object { Join-Path $_.FullName 'vault-vorlage' } |
                Where-Object { Test-Path -LiteralPath (Join-Path $_ 'CLAUDE.md') } |
                Select-Object -First 1
            if (-not $vorlage) {
                Warne 'Im geladenen Archiv fehlt die Vorlage.'
                return $false
            }
            Gut 'Vorlage geladen.'
        }
        if (-not (Test-Path -LiteralPath $Ziel)) {
            [void](New-Item -ItemType Directory -Path $Ziel -Force)
        }
        Get-ChildItem -LiteralPath $vorlage -Force | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination $Ziel -Recurse -Force
        }
        Gut "Studien-Vault angelegt: $Ziel"

        Schritt '3. Obsidian und Claude'
        if ($OhneApps) {
            Sag "  ${grossUe}bersprungen (-OhneApps)."
        }
        else {
            Install-App 'Obsidian' 'Obsidian.Obsidian' $seiteObsidian
            Install-App 'Claude' 'Anthropic.Claude' $seiteClaude
        }

        Schritt "4. Plugin $plugin"
        if ($OhnePlugin) {
            Sag "  ${grossUe}bersprungen (-OhnePlugin)."
        }
        else {
            try {
                Install-Plugin
            }
            catch {
                Warne "Das Plugin $plugin lie${ss} sich nicht installieren: $($_.Exception.Message)"
                Add-PluginHinweis
            }
        }

        Schritt "5. Vault in Obsidian ${oe}ffnen"
        if (-not $OhneApps) {
            try {
                Start-Process 'obsidian://choose-vault'
                Sag '  Obsidian zeigt die Vault-Verwaltung.'
            }
            catch {
                Sag "  ${grossOe}ffne Obsidian ${ue}ber das Startmen${ue}."
            }
        }
        Sag "  W${ae}hle dort 'Ordner als Vault ${oe}ffnen' und dann diesen Ordner:"
        Sag "    $Ziel"
        Sag '  Diesen einen Klick kann das Skript dir nicht abnehmen.'

        Schritt 'Fertig. So geht es weiter'
        Sag "  1. In Obsidian die Notiz 'Start hier' lesen."
        Sag "  2. Claude ${oe}ffnen, anmelden, im Code-Tab den Ordner $Ziel w${ae}hlen."
        Sag "  3. Dort /uni:start eingeben oder schreiben: 'richte meinen Vault ein'."
        Sag "     Mit ChatGPT/Codex hei${ss}t der Befehl `$start, daf${ue}r ist nichts zu installieren."
        Sag "  4. Ob Claude deine Gespr${ae}che zum Training nutzen darf, stellst du in Claude"
        Sag "     unter Einstellungen, Datenschutz ein ('Hilf mit, Claude zu verbessern')."
        if ($offen.Count -gt 0) {
            Write-Host ''
            Sag 'Noch offen:'
            foreach ($punkt in $offen) { Sag "  - $punkt" }
        }
        return $true
    }
    finally {
        if ($tmp -and (Test-Path -LiteralPath $tmp)) {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

$knowLinkedErgebnis = Start-KnowLinkedEinrichtung `
    -Ziel $Ziel `
    -Quelle $Quelle `
    -OhneApps ([bool]$OhneApps -or ($env:KNOWLINKED_OHNE_APPS -eq '1')) `
    -OhnePlugin ([bool]$OhnePlugin -or ($env:KNOWLINKED_OHNE_PLUGIN -eq '1')) `
    -Ja ([bool]$Ja -or ($env:KNOWLINKED_JA -eq '1')) `
    -SkriptOrdner $PSScriptRoot

# Fehlercode nur beim Start aus einer Datei. Bei "irm | iex" bleibt das Fenster offen.
if (($knowLinkedErgebnis -notcontains $true) -and $PSCommandPath) { exit 1 }

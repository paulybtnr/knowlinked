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
    # Ohne Wirkung, fuer alte Aufrufe: Die Befehle liegen im Vault, ein Plugin
    # traegt das Skript nicht mehr ein.
    [switch]$OhnePlugin,
    [switch]$Ja,
    # Die folgenden drei Schalter nutzt das Fenster (windows-fenster.ps1):
    # -NurApps: Der Ordner ist schon eingerichtet, es fehlen nur noch die Apps.
    # -OhneOeffnen: Obsidian nicht starten, das Oeffnen uebernimmt das Fenster.
    # -HaltDatei: Liegt diese Datei da, endet der Ablauf vor dem naechsten Schritt.
    [switch]$NurApps,
    [switch]$OhneOeffnen,
    [string]$HaltDatei
)

function Start-KnowLinkedEinrichtung {
    param(
        [string]$Ziel,
        [string]$Quelle,
        [bool]$OhneApps,
        [bool]$Ja,
        [bool]$NurApps,
        [bool]$OhneOeffnen,
        [string]$HaltDatei,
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
    $an = [string][char]0x201E
    $ab = [string][char]0x201C

    $repo = 'paulybtnr/knowlinked'
    $archivUrl = "https://github.com/$repo/archive/refs/heads/main.zip"
    # KNOWLINKED_ARCHIV_URL ist fuer Tests und fuer Kopien des Projekts (Forks) da:
    # ein ZIP, das einen Ordner "vault-vorlage" enthaelt.
    if ($env:KNOWLINKED_ARCHIV_URL) { $archivUrl = $env:KNOWLINKED_ARCHIV_URL }
    $seiteObsidian = 'https://obsidian.md/download'
    $seiteClaude = 'https://claude.com/download'
    # Der Satz, mit dem die Einrichtung in Claude beginnt. Er steht auch in
    # windows-fenster.ps1 und in mac.sh.
    $satz = 'richte meinen Vault ein'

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

    function Test-Halt {
        if ((-not [string]::IsNullOrWhiteSpace($HaltDatei)) -and (Test-Path -LiteralPath $HaltDatei)) {
            Warne "Angehalten vor dem n${ae}chsten Schritt. Es wurde nichts gel${oe}scht."
            return $true
        }
        return $false
    }

    function Test-Paket([string]$Id) {
        & winget list --id $Id -e --accept-source-agreements | Out-Null
        return ($LASTEXITCODE -eq 0)
    }

    # Text fuer eine Adresse: UTF-8, Byte fuer Byte, alles ausser Buchstaben,
    # Ziffern und . _ ~ - wird zu %XX. So bleiben Leerzeichen, Umlaute und
    # Klammern im Pfad heil, in Windows PowerShell 5.1 wie in PowerShell 7.
    function ConvertTo-Adresstext([string]$Text) {
        $aus = New-Object System.Text.StringBuilder
        foreach ($byte in [Text.Encoding]::UTF8.GetBytes($Text)) {
            $zeichen = [string][char]$byte
            if (($byte -lt 128) -and ($zeichen -cmatch '^[A-Za-z0-9._~-]$')) { [void]$aus.Append($zeichen) }
            else { [void]$aus.Append('%' + $byte.ToString('X2')) }
        }
        return $aus.ToString()
    }

    # Der Link, der Claude im Code-Tab mit diesem Ordner oeffnet und den Satz
    # ins Eingabefeld legt. Claude fragt vorher, ob es dem Ordner vertrauen
    # darf, und sendet nichts von selbst. windows-fenster.ps1 bildet denselben
    # Link fuer den Knopf "Claude oeffnen"; die Pruefung im Repo vergleicht beide.
    function Get-ClaudeLink([string]$Ordner) {
        return 'claude://code/new?folder=' + (ConvertTo-Adresstext $Ordner) + '&q=' + (ConvertTo-Adresstext $satz)
    }

    # Traegt den Link oben in "Start hier.md" des frisch angelegten Ordners
    # ein, gleich nach der Ueberschrift. Die Vorlage im Projekt bleibt ohne
    # Pfad. Die Datei bleibt UTF-8 ohne BOM und behaelt ihre Zeilenenden. Die
    # Pruefung im Repo (startlink-pruefen.py) kennt den Wortlaut; mac.sh
    # schreibt denselben.
    function Add-StartLink([string]$Ordner) {
        $datei = Join-Path $Ordner 'Start hier.md'
        if (-not (Test-Path -LiteralPath $datei -PathType Leaf)) { return $false }
        $utf8 = New-Object System.Text.UTF8Encoding $false
        $text = [IO.File]::ReadAllText($datei, $utf8)
        # [char]10 statt "`n": Die Suche nach einem Text vergleicht in PowerShell 7
        # nach Sprachregeln und findet das Zeilenende hinter einem "`r" nicht sicher.
        $ende = $text.IndexOf([char]10)
        if ((-not $text.StartsWith('# ')) -or ($ende -lt 0) -or $text.Contains('claude://')) { return $false }
        $umbruch = "`n"
        if ($text.Contains("`r`n")) { $umbruch = "`r`n" }
        $zeilen = @(
            '',
            '## Jetzt loslegen',
            '',
            "**[Claude in diesem Ordner ${oe}ffnen]($(Get-ClaudeLink $Ordner))**",
            '',
            "Obsidian fragt, ob es den Link ${oe}ffnen darf: Klick auf ${an}Link ${oe}ffnen${ab}. Claude fragt dann, ob es diesem Ordner vertrauen darf. Best${ae}tige das und dr${ue}ck Enter, der Satz ${an}$satz${ab} steht schon im Feld.",
            '',
            "Bist du in Claude noch nicht angemeldet, melde dich an und klick den Link danach noch einmal. Hast du den Ordner verschoben, gilt der Link nicht mehr: Dann w${ae}hlst du den Ordner in Claude im Reiter ${an}Code${ab} selbst und schreibst den Satz."
        )
        $neu = $text.Substring(0, $ende + 1) + ($zeilen -join $umbruch) + $umbruch + $text.Substring($ende + 1)
        [IO.File]::WriteAllText($datei, $neu, $utf8)
        return $true
    }

    # Das Fenster (windows-fenster.ps1) liest die Ausgabe dieses Skripts mit. Es
    # erkennt "== N.", "  + Studien-Vault angelegt", "  + <App> ist schon
    # installiert.", "  + <App> ist installiert.", "Download-Seite von <App>:",
    # "(-OhneApps)" und "  ! Angehalten". Wer diese Zeilen aendert, passt das Fenster mit an; die
    # Pruefung im Repo laesst beide zusammen laufen.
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

    try {
        Sag 'knowLinked einrichten'
        Sag "Obsidian, Claude und dein Studien-Vault. Es wird nichts ${ue}berschrieben."

        Schritt '1. Wohin soll dein Studien-Vault?'
        $vorgabe = Join-Path $env:USERPROFILE 'Studium'
        if ([string]::IsNullOrWhiteSpace($Ziel)) {
            $Ziel = Frage "  Ordner (Enter f${ue}r $vorgabe)" $vorgabe
        }
        $Ziel = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Ziel)
        if ($NurApps) {
            $schonDa = (Test-Path -LiteralPath (Join-Path $Ziel 'CLAUDE.md')) -and
                (Test-Path -LiteralPath (Join-Path $Ziel 'Start hier.md'))
            if (-not $schonDa) {
                Warne "In '$Ziel' liegt kein eingerichteter Studien-Vault (CLAUDE.md und 'Start hier.md' fehlen)."
                return $false
            }
            Gut "Studien-Vault ist schon da: $Ziel"
        }
        else {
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
            if (Test-Halt) { return $false }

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
            # Der Link zu Claude kommt in die eigene, eben kopierte Notiz. Klappt
            # das nicht, bleibt die Notiz wie in der Vorlage, und es geht weiter.
            try { [void](Add-StartLink $Ziel) } catch { }
            Gut "Studien-Vault angelegt: $Ziel"
            if (Test-Path -LiteralPath (Join-Path $Ziel '.claude\skills\start\SKILL.md')) {
                Gut 'Die Befehle liegen im Vault: /start, /einlesen, /frage, /lernen, /klausur, /paket, /chats und /stundenplan.'
            }
            else {
                Warne "Im Vault fehlen die Befehle (.claude\skills). Mit ganzen S${ae}tzen geht alles genauso."
            }
        }

        if (Test-Halt) { return $false }

        Schritt '3. Obsidian und Claude'
        if ($OhneApps) {
            Sag "  ${grossUe}bersprungen (-OhneApps)."
        }
        else {
            Install-App 'Obsidian' 'Obsidian.Obsidian' $seiteObsidian
            if (Test-Halt) { return $false }
            Install-App 'Claude' 'Anthropic.Claude' $seiteClaude
        }

        if (Test-Halt) { return $false }

        Schritt "4. Vault in Obsidian ${oe}ffnen"
        if (-not ($OhneApps -or $OhneOeffnen)) {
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
        Sag "  2. Claude ${oe}ffnen und anmelden."
        Sag "  3. Diesen Link ${oe}ffnen. Er zeigt Claude im Code-Tab mit deinem Ordner, der Satz"
        Sag "     '$satz' steht schon im Feld:"
        Sag "       $(Get-ClaudeLink $Ziel)"
        $linkInNotiz = $false
        try {
            $startDatei = Join-Path $Ziel 'Start hier.md'
            $linkInNotiz = (Test-Path -LiteralPath $startDatei -PathType Leaf) -and
                [IO.File]::ReadAllText($startDatei).Contains('claude://')
        }
        catch { $linkInNotiz = $false }
        if ($linkInNotiz) {
            Sag "     Er steht auch oben in der Notiz 'Start hier', dort klickst du ihn nur an."
        }
        Sag "     Claude fragt, ob es dem Ordner vertrauen darf. Best${ae}tige das und dr${ue}ck Enter."
        Sag "  4. Ohne den Link: im Code-Tab den Ordner $Ziel w${ae}hlen und /start eingeben"
        Sag "     oder schreiben: '$satz'."
        Sag "     Mit ChatGPT/Codex hei${ss}t der Befehl `$start. Die Befehle bringt der Vault mit."
        Sag "  5. Ob Claude deine Gespr${ae}che zum Training nutzen darf, stellst du in Claude"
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
    -Ja ([bool]$Ja -or ($env:KNOWLINKED_JA -eq '1')) `
    -NurApps ([bool]$NurApps) `
    -OhneOeffnen ([bool]$OhneOeffnen) `
    -HaltDatei $HaltDatei `
    -SkriptOrdner $PSScriptRoot

# Fehlercode nur beim Start aus einer Datei. Bei "irm | iex" bleibt das Fenster offen.
if (($knowLinkedErgebnis -notcontains $true) -and $PSCommandPath) { exit 1 }

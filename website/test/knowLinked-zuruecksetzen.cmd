@echo off
rem knowLinked: Zuruecksetzen fuer einen frischen Test unter Windows.
rem
rem Nur zum Testen gedacht. Die Datei fragt vor jedem Schritt und macht nichts
rem von allein. Sie kann:
rem   1. den Studien-Ordner in den Papierkorb legen (nicht endgueltig loeschen),
rem   2. Obsidian deinstallieren,
rem   3. die Einstellungen von Obsidian in den Papierkorb legen,
rem   4. auf Wunsch die Claude-App deinstallieren.
rem Chats, Projekte und das Konto bei Claude fasst sie nie an, auch keine
rem Daten der Claude-App auf dem Rechner.
rem
rem Hinweis fuer Mitwirkende: nur ASCII, Zeilenenden CRLF, keine Sprungmarken.
rem In der PowerShell-Zeile stehen weder doppelte Anfuehrungszeichen noch
rem Prozentzeichen. Alles unter der Zeile mit der Marke ist PowerShell.
setlocal
set "KNOWLINKED_SELBST=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$t = [IO.File]::ReadAllText($env:KNOWLINKED_SELBST); $m = '#PS-' + 'ANFANG'; Invoke-Expression $t.Substring($t.IndexOf($m))"
echo.
pause
exit /b
#PS-ANFANG
$ErrorActionPreference = 'Stop'
$ae = [string][char]0xE4; $oe = [string][char]0xF6; $ue = [string][char]0xFC; $ss = [string][char]0xDF

function Sag([string]$Text) { Write-Host $Text }
function Frag-Ja([string]$Frage) {
    $antwort = Read-Host ($Frage + ' Tippe ja oder nein')
    return ($antwort.Trim().ToLower() -eq 'ja')
}
function Move-InPapierkorb([string]$Pfad) {
    Add-Type -AssemblyName Microsoft.VisualBasic
    [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory(
        $Pfad,
        [Microsoft.VisualBasic.FileIO.UIOption]::OnlyErrorDialogs,
        [Microsoft.VisualBasic.FileIO.RecycleOption]::SendToRecycleBin)
}
function Test-Winget { return [bool](Get-Command winget -ErrorAction SilentlyContinue) }
function Remove-App([string]$Name, [string]$Id) {
    if (-not (Test-Winget)) {
        Sag "  winget fehlt auf diesem Rechner. Die Liste der Apps ${oe}ffnet sich, dort $Name von Hand entfernen."
        Start-Process 'ms-settings:appsfeatures'
        return "${Name}: von Hand entfernen"
    }
    & winget uninstall --id $Id -e --accept-source-agreements | Out-Host
    if ($LASTEXITCODE -eq 0) { return "${Name}: deinstalliert" }
    Sag "  winget konnte $Name nicht entfernen (Code $LASTEXITCODE). Die Liste der Apps ${oe}ffnet sich."
    Start-Process 'ms-settings:appsfeatures'
    return "${Name}: von Hand entfernen"
}

$ergebnis = @()
Sag ''
Sag "knowLinked zur${ue}cksetzen (nur zum Testen)"
Sag '=========================================='
Sag "Vor jedem Schritt wird gefragt. Chats und Konto bei Claude bleiben unber${ue}hrt."
Sag ''

# --- 1. Studien-Ordner -------------------------------------------------------
Sag '1. Studien-Ordner'
$vorgabe = Join-Path $env:USERPROFILE 'Studium'
$eingabe = Read-Host "   Welcher Ordner? Enter nimmt $vorgabe"
if ([string]::IsNullOrWhiteSpace($eingabe)) { $ordner = $vorgabe } else { $ordner = $eingabe.Trim().Trim('"') }
try {
    if (-not (Test-Path -LiteralPath $ordner -PathType Container)) {
        Sag "   Den Ordner gibt es nicht: $ordner"
        $ergebnis += 'Studien-Ordner: nicht gefunden'
    }
    else {
        $voll = (Resolve-Path -LiteralPath $ordner).Path.TrimEnd('\')
        $profil = $env:USERPROFILE.TrimEnd('\')
        $istKnowLinked = (Test-Path -LiteralPath (Join-Path $voll 'CLAUDE.md')) -and (Test-Path -LiteralPath (Join-Path $voll 'Start hier.md'))
        $zuGross = ($voll -eq $profil) -or ($voll.Length -le 3) -or ($profil.StartsWith($voll + '\'))
        if ($zuGross) {
            Sag "   Das ist kein Studien-Ordner, sondern ein ${ue}bergeordneter Ordner. Er bleibt, wie er ist."
            $ergebnis += 'Studien-Ordner: nicht angefasst (falscher Ordner)'
        }
        elseif (-not $istKnowLinked) {
            Sag "   In dem Ordner fehlen CLAUDE.md und 'Start hier.md'. Er sieht nicht nach knowLinked aus und bleibt, wie er ist."
            $ergebnis += 'Studien-Ordner: nicht angefasst (kein knowLinked-Ordner)'
        }
        else {
            $alle = @(Get-ChildItem -LiteralPath $voll -Recurse -File -Force -ErrorAction SilentlyContinue).Count
            $quellen = 0
            $q = Join-Path $voll 'Quellen'
            if (Test-Path -LiteralPath $q) { $quellen = @(Get-ChildItem -LiteralPath $q -Recurse -File -ErrorAction SilentlyContinue).Count }
            Sag "   Ordner:  $voll"
            Sag "   Inhalt:  $alle Dateien, davon $quellen in Quellen"
            Sag '   Der Ordner kommt in den Papierkorb. Von dort kannst du ihn wiederherstellen.'
            if (Frag-Ja '   Diesen Ordner in den Papierkorb legen?') {
                Move-InPapierkorb $voll
                $ergebnis += "Studien-Ordner: im Papierkorb ($voll)"
            }
            else { $ergebnis += 'Studien-Ordner: bleibt' }
        }
    }
}
catch { Sag "   Das hat nicht geklappt: $_"; $ergebnis += 'Studien-Ordner: Fehler' }
Sag ''

# --- 2. Obsidian -------------------------------------------------------------
Sag '2. Obsidian deinstallieren'
try {
    if (Frag-Ja '   Obsidian von diesem Rechner entfernen?') {
        $laeuft = @(Get-Process -Name 'Obsidian' -ErrorAction SilentlyContinue)
        if ($laeuft.Count -gt 0) {
            Sag "   Obsidian l${ae}uft noch und wird geschlossen."
            $laeuft | Stop-Process -Force
            Start-Sleep -Seconds 2
        }
        $ergebnis += (Remove-App 'Obsidian' 'Obsidian.Obsidian')
    }
    else { $ergebnis += 'Obsidian: bleibt' }
}
catch { Sag "   Das hat nicht geklappt: $_"; $ergebnis += 'Obsidian: Fehler' }
Sag ''

# --- 3. Einstellungen von Obsidian ------------------------------------------
Sag '3. Einstellungen von Obsidian'
try {
    $einstellungen = Join-Path $env:APPDATA 'obsidian'
    if (-not (Test-Path -LiteralPath $einstellungen -PathType Container)) {
        Sag '   Es gibt keine Einstellungen von Obsidian.'
        $ergebnis += 'Einstellungen von Obsidian: keine vorhanden'
    }
    else {
        Sag "   Ordner: $einstellungen"
        Sag "   Darin merkt sich Obsidian, welche Ordner es kennt. Andere Notiz-Ordner bleiben"
        Sag "   erhalten, Obsidian muss sie danach nur neu ${oe}ffnen."
        if (@(Get-Process -Name 'Obsidian' -ErrorAction SilentlyContinue).Count -gt 0) {
            Sag "   Obsidian l${ae}uft noch. Schlie${ss}e es zuerst, dieser Schritt wird ${ue}bersprungen."
            $ergebnis += "Einstellungen von Obsidian: ${ue}bersprungen (Obsidian l${ae}uft)"
        }
        elseif (Frag-Ja '   Die Einstellungen in den Papierkorb legen?') {
            Move-InPapierkorb $einstellungen
            $ergebnis += 'Einstellungen von Obsidian: im Papierkorb'
        }
        else { $ergebnis += 'Einstellungen von Obsidian: bleiben' }
    }
}
catch { Sag "   Das hat nicht geklappt: $_"; $ergebnis += 'Einstellungen von Obsidian: Fehler' }
Sag ''

# --- 4. Claude (nur auf Wunsch) ---------------------------------------------
Sag '4. Claude-App (nur auf Wunsch)'
Sag '   Nur die App wird entfernt. Chats, Projekte und das Konto liegen bei Claude'
Sag "   und bleiben. Daten der App auf diesem Rechner werden nicht gel${oe}scht."
try {
    if (Frag-Ja '   Die Claude-App entfernen?') { $ergebnis += (Remove-App 'Claude' 'Anthropic.Claude') }
    else { $ergebnis += 'Claude: bleibt' }
}
catch { Sag "   Das hat nicht geklappt: $_"; $ergebnis += 'Claude: Fehler' }
Sag ''

Sag 'Fertig. Das ist passiert:'
foreach ($zeile in $ergebnis) { Sag "  - $zeile" }
Sag ''

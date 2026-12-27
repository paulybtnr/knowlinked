@echo off
rem knowLinked: Einrichtung unter Windows per Doppelklick.
rem
rem Diese Datei oeffnet das Einrichtungs-Fenster (windows-fenster.ps1) und
rem beendet sich sofort. Liegt sie in einer Kopie des Projekts (daneben
rem windows-fenster.ps1 und windows.ps1, eine Ebene hoeher vault-vorlage), nimmt
rem sie die Skripte von dort. Sonst laedt sie windows-fenster.ps1 und windows.ps1
rem von GitHub in einen eigenen Ordner bei den temporaeren Dateien und raeumt ihn
rem am Ende weg. Eine fremde Datei, die zufaellig daneben liegt, startet sie nicht.
rem Was dabei passiert, steht in install/README.md. Es wird nichts
rem ueberschrieben und kein Passwort abgefragt.
rem
rem Hinweis fuer Mitwirkende: nur ASCII, Zeilenenden CRLF (siehe .gitattributes),
rem keine Sprungmarken. In der PowerShell-Zeile stehen weder doppelte
rem Anfuehrungszeichen noch Prozentzeichen. KNOWLINKED_BASIS_URL ist fuer Tests
rem und fuer Kopien des Projekts (Forks) da.
setlocal
set "KNOWLINKED_START_ORDNER=%~dp0"
if not defined KNOWLINKED_BASIS_URL set "KNOWLINKED_BASIS_URL=https://raw.githubusercontent.com/paulybtnr/knowlinked/main/install"
start "" /min powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "$ErrorActionPreference = 'Stop'; $t = $null; try { $f = Join-Path $env:KNOWLINKED_START_ORDNER 'windows-fenster.ps1'; $k = (Test-Path -LiteralPath $f) -and (Test-Path -LiteralPath (Join-Path $env:KNOWLINKED_START_ORDNER 'windows.ps1')) -and (Test-Path -LiteralPath (Join-Path $env:KNOWLINKED_START_ORDNER '..\vault-vorlage\CLAUDE.md')); if (-not $k) { $t = Join-Path ([IO.Path]::GetTempPath()) ('knowlinked-start-' + [Guid]::NewGuid().ToString('N')); [void](New-Item -ItemType Directory -Path $t); [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12; foreach ($n in 'windows-fenster.ps1', 'windows.ps1') { Invoke-WebRequest -Uri ($env:KNOWLINKED_BASIS_URL.TrimEnd('/') + '/' + $n) -OutFile (Join-Path $t $n) -UseBasicParsing }; $f = Join-Path $t 'windows-fenster.ps1' }; & $f } catch { if ($env:KNOWLINKED_FENSTER_ERGEBNIS) { Set-Content -LiteralPath $env:KNOWLINKED_FENSTER_ERGEBNIS -Value ('zustand=panne', ('fehler=' + $_)) } else { Add-Type -AssemblyName PresentationFramework; [void][Windows.MessageBox]::Show(('Die Einrichtung lie' + [char]0xDF + ' sich nicht laden. Pr' + [char]0xFC + 'fe deine Internetverbindung und versuch es noch einmal.'), 'knowLinked einrichten') } } finally { if ($t) { Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue } }"

# Wersja awaryjna (bez internetu): tworzy na pulpicie ikonę "Galeria Sztuki",
# która otwiera grę z tego folderu w osobnym oknie (Chrome albo Edge w trybie aplikacji).
# Normalnie lepiej zainstalować grę ze strony internetowej – patrz README.md.

$dir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$html = Join-Path $dir 'index.html'
$icon = Join-Path $dir 'ikona.ico'

$edge = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
  "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

if (-not $edge) { Write-Host 'Nie znaleziono przeglądarki Chrome ani Edge.'; exit 1 }

$url  = 'file:///' + (($html -replace '\\', '/') -replace ' ', '%20')
$desk = [Environment]::GetFolderPath('Desktop')
$ws   = New-Object -ComObject WScript.Shell
$lnk  = $ws.CreateShortcut((Join-Path $desk 'Galeria Sztuki.lnk'))
$lnk.TargetPath       = $edge
$lnk.Arguments        = "--app=`"$url`" --start-maximized"
$lnk.IconLocation     = "$icon,0"
$lnk.WorkingDirectory = $dir
$lnk.Description      = 'Galeria Sztuki – gra matematyczna'
$lnk.Save()
Write-Host "Gotowe: skrót 'Galeria Sztuki' jest na pulpicie ($desk)."

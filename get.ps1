# One-line installer and updater for Habblaud Notch. Run it from PowerShell:
#   irm https://raw.githubusercontent.com/carlosferreirareis/habblaud-notch/main/get.ps1 | iex
# It downloads this repository as a ZIP into %LOCALAPPDATA%\HabblaudNotch and runs install.ps1.
# Running it again updates to the latest version. Optional environment variables:
#   HABBLAUD_NOTCH_DIR=<folder>          install somewhere else
#   HABBLAUD_NOTCH_SKIP_INSTALL=1        only download, do not create the Startup shortcut
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir = if ($env:HABBLAUD_NOTCH_DIR) { $env:HABBLAUD_NOTCH_DIR } else { Join-Path $env:LOCALAPPDATA 'HabblaudNotch' }
$zip = Join-Path $env:TEMP 'habblaud-notch.zip'
$tmp = Join-Path $env:TEMP 'habblaud-notch-src'

Write-Host 'Downloading Habblaud Notch...'
Invoke-WebRequest 'https://github.com/carlosferreirareis/habblaud-notch/archive/refs/heads/main.zip' -OutFile $zip -UseBasicParsing
if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
Expand-Archive $zip $tmp -Force

# A running notch holds its files: close it first (this is how an update replaces it)
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like '*notch.ps1*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

[void](New-Item $dir -ItemType Directory -Force)
Copy-Item (Join-Path $tmp 'habblaud-notch-main\*') $dir -Recurse -Force
Remove-Item $zip, $tmp -Recurse -Force
Write-Host "Files are in $dir"

if ($env:HABBLAUD_NOTCH_SKIP_INSTALL) { Write-Host 'Skipped install (HABBLAUD_NOTCH_SKIP_INSTALL is set).'; return }
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir 'install.ps1')

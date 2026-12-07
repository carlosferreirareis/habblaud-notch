# Removes the notch: stops it, deletes the Startup shortcut. Add -RemoveSettings to also forget its saved position.
# Run:  powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
param([switch]$RemoveSettings)
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like '*notch.ps1*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Notch de uso LLM.lnk'
Remove-Item $lnk -ErrorAction SilentlyContinue
if ($RemoveSettings) { Remove-Item (Join-Path $env:APPDATA 'NotchUsoLLM') -Recurse -ErrorAction SilentlyContinue }
Write-Host 'Uninstalled. (The Habblaud server, if the notch started it, keeps running until you close it.)'

# Installs the notch: creates a Startup shortcut (opens at Windows sign-in, no console window) and opens it now.
# Run:  powershell -ExecutionPolicy Bypass -File .\install.ps1        (add -NoStart to skip opening it now)
param([switch]$NoStart)
$dir = $PSScriptRoot
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Notch de uso LLM.lnk'
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$s.TargetPath = Join-Path $env:WINDIR 'System32\conhost.exe'
# conhost --headless keeps PowerShell from opening a visible Windows Terminal tab
$s.Arguments = "--headless powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File `"$dir\notch.ps1`""
$s.WorkingDirectory = $dir
$s.WindowStyle = 7
$s.Description = 'Usage notch for Claude, Codex and Gemini (Habblaud)'
$s.Save()
Write-Host "Installed. Startup shortcut: $lnk"
if (-not $NoStart) { Start-Process $lnk; Write-Host 'Opened. Look for the small bar on the right edge of your screen.' }

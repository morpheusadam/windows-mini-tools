# Restart KDE Connect if the daemon died (run by Task Scheduler every 3 min)
if (-not (Get-Process kdeconnectd -ErrorAction SilentlyContinue)) {
  Get-Process kdeconnect* -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Process "$env:LOCALAPPDATA\Programs\KDE Connect\bin\kdeconnect-indicator.exe"
  Add-Content "$PSScriptRoot\watch.log" "$(Get-Date -f s) restarted"
}
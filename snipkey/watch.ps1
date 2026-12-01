# Restarts snip.ahk if it is not running (run by Task Scheduler every few minutes).
# AutoHotkey v2 is looked up in the default per-user install path; set $env:AHK_EXE to override.
$exe = if ($env:AHK_EXE) { $env:AHK_EXE } else { "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe" }
$script = Join-Path $PSScriptRoot 'snip.ahk'
$run = Get-CimInstance Win32_Process -Filter "Name like 'AutoHotkey%'" | Where-Object { $_.CommandLine -like '*snip.ahk*' }
if (-not $run) {
    Start-Process $exe -ArgumentList "`"$script`""
    Add-Content (Join-Path $PSScriptRoot 'watch.log') "$(Get-Date -f s) restarted"
}

# Phone Screen: mirror + control an Android phone with scrcpy. USB first; else Wi-Fi (IP from KDE Connect if installed,
# fallback = default gateway, which is the phone itself when it is the hotspot).
# Settings (optional): phone-screen.config.json next to this script (see phone-screen.config.example.json).
$cfgPath = Join-Path $PSScriptRoot 'phone-screen.config.json'
$cfg = if (Test-Path $cfgPath) { Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json } else { [pscustomobject]@{} }
$scr = if ($cfg.scrcpy_dir) { [Environment]::ExpandEnvironmentVariables([string]$cfg.scrcpy_dir) } else { '' }
if ($scr) { $env:PATH = "$scr;$env:PATH" }          # otherwise scrcpy and adb must already be on PATH
$title = if ($cfg.window_title) { [string]$cfg.window_title } else { 'Phone' }
$maxSize = if ($cfg.max_size) { [string]$cfg.max_size } else { '1600' }
$args2 = @('--stay-awake', '--max-size', $maxSize, '--window-title', $title)
$usb = (& adb devices) | Where-Object { $_ -match '\tdevice$' -and $_ -notmatch ':' }
if ($usb) { & adb tcpip 5555 | Out-Null; Start-Sleep 2; Start-Process scrcpy -ArgumentList (@('-d') + $args2) -WindowStyle Hidden; exit }
$ip = $null
$kde = "$env:LOCALAPPDATA\Programs\KDE Connect\bin\kdeconnect-cli.exe"
if (Test-Path $kde) { $m = (& $kde -l) | Select-String 'on (\d+\.\d+\.\d+\.\d+)'; if ($m) { $ip = $m.Matches[0].Groups[1].Value } }
if (-not $ip) { $ip = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object RouteMetric | Select-Object -First 1).NextHop }
& adb connect "${ip}:5555" | Out-Null
Start-Process scrcpy -ArgumentList (@('-s', "${ip}:5555") + $args2) -WindowStyle Hidden

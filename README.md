# windows-mini-tools

Small Windows utilities: a screenshot hotkey, a KDE Connect watchdog, Android screen mirroring with scrcpy, DDC/CI monitor control in Python, and Xiaomi Redmi debloat lists.

![License: MIT](https://img.shields.io/badge/license-MIT-green) ![Platform: Windows](https://img.shields.io/badge/platform-Windows-blue) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE) ![AutoHotkey v2](https://img.shields.io/badge/AutoHotkey-v2-green) ![Python 3](https://img.shields.io/badge/Python-3-3776AB)

Each tool is a few files and does one thing. They are independent, so take only the folder you need.

| Tool | What it does |
|---|---|
| [snipkey](#snipkey) | Ctrl+Shift+S copies a full screenshot of the monitor under the mouse to the clipboard. |
| [kde-connect-watchdog](#kde-connect-watchdog) | Restarts KDE Connect if its daemon died. |
| [phone-screen](#phone-screen) | Mirrors and controls an Android phone with scrcpy over USB or Wi-Fi. |
| [monitor-ddc](#monitor-ddc) | Reads and sets monitor brightness and other settings through DDC/CI. |
| [redmi-debloat-lists](#redmi-debloat-lists) | Package names of Xiaomi apps that were removed or disabled on a Redmi phone. |

## snipkey

An AutoHotkey v2 script. `Ctrl+Shift+S` grabs the whole monitor under the mouse cursor in real pixels (per-monitor DPI aware) and puts it on the clipboard as a bitmap. `watch.ps1` restarts the script if it is not running; `watch.vbs` starts the watcher hidden, for Task Scheduler.

Requires [AutoHotkey v2](https://www.autohotkey.com/). The watcher looks for `%LOCALAPPDATA%\Programs\AutoHotkey\v2\AutoHotkey64.exe`; set the `AHK_EXE` environment variable for another location. Test without the hotkey: `AutoHotkey64.exe snip.ahk test`.

## kde-connect-watchdog

`watch.ps1` checks for the `kdeconnectd` process. If it is gone, it kills leftover KDE Connect processes and starts `kdeconnect-indicator.exe` from `%LOCALAPPDATA%\Programs\KDE Connect\bin`, then logs to `watch.log`. Run `watch.vbs` from Task Scheduler every few minutes to avoid a flashing console window. If you installed KDE Connect elsewhere, edit the path in `watch.ps1`.

## phone-screen

`phone-screen.ps1` starts [scrcpy](https://github.com/Genymobile/scrcpy). With a USB device attached it enables `adb tcpip 5555` and mirrors over USB. Otherwise it finds the phone's IP (from `kdeconnect-cli -l` if KDE Connect is installed, else the default gateway, which is the phone when it is the hotspot) and runs `adb connect` on port 5555.

`scrcpy` and `adb` must be on `PATH`, or set `scrcpy_dir` in `phone-screen.config.json` (copy the example file). USB debugging has to be on, and wireless mode needs one USB connection first.

## monitor-ddc

```
python ddc.py read
python ddc.py set 10 40            # brightness 40 on all DDC-capable monitors
python ddc.py set 10 40 DISPLAY2   # only the monitor whose device name contains DISPLAY2
```

`read` prints the capabilities string and a set of common VCP values (brightness 0x10, contrast 0x12, colour gains, input 0x60, power mode and more) with their maximum. Uses `dxva2.dll` through `ctypes`, no packages needed. Laptop panels usually do not support DDC/CI, and some monitors disable it in their menu.

## redmi-debloat-lists

Plain lists of package names, one per line, taken from a Redmi phone running the Global MIUI/HyperOS build.

- `ads-telemetry.txt`: ad service, analytics and bug report packages.
- `removed-bloat.txt`: other preinstalled apps that were removed (video and music players, browser, cleaner, minus-one screen, Facebook services and others).

Remove for the current user, which can be undone with a factory reset or `cmd package install-existing`:

```
adb shell pm uninstall -k --user 0 com.miui.analytics
```

Or only disable: `adb shell pm disable-user --user 0 <package>`. Check each name against your own ROM first; packages differ between regions and versions, and some removals can break features such as the launcher or system updates.

## FAQ

**Ctrl+Shift+S does nothing.** Another app may own that hotkey, or the script is not running. Start `snip.ahk` and look for the tray icon.

**scrcpy cannot find the device over Wi-Fi.** Connect once by USB so the script can run `adb tcpip 5555`, and keep phone and PC on the same network.

**ddc.py prints nothing for my monitor.** Enable DDC/CI in the monitor's on-screen menu and use a direct cable, not a dock that blocks it.

## Contributing

Issues and pull requests are welcome, especially more package lists for other Xiaomi models.

## License

MIT, see `LICENSE`.

## Credits

[AutoHotkey](https://www.autohotkey.com/), [scrcpy](https://github.com/Genymobile/scrcpy), [KDE Connect](https://kdeconnect.kde.org/), Android Debug Bridge.

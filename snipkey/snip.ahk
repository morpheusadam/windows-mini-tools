#Requires AutoHotkey v2.0
#SingleInstance Force
DllCall("SetThreadDpiAwarenessContext", "ptr", -4, "ptr")   ; per-monitor DPI aware -> real pixels
CoordMode "Mouse", "Screen"

; Ctrl+Shift+S -> full screenshot of the monitor under the mouse, straight to the clipboard
^+s::ShotMonitor()

if (A_Args.Length && A_Args[1] = "test") {
    ShotMonitor()
    ExitApp
}

ShotMonitor() {
    MouseGetPos &mx, &my
    l := 0, t := 0, r := A_ScreenWidth, b := A_ScreenHeight
    Loop MonitorGetCount() {
        MonitorGet A_Index, &ml, &mt, &mr, &mb
        if (mx >= ml && mx < mr && my >= mt && my < mb) {
            l := ml, t := mt, r := mr, b := mb
            break
        }
    }
    w := r - l, h := b - t
    sdc := DllCall("GetDC", "ptr", 0, "ptr")
    mdc := DllCall("CreateCompatibleDC", "ptr", sdc, "ptr")
    hbm := DllCall("CreateCompatibleBitmap", "ptr", sdc, "int", w, "int", h, "ptr")
    obm := DllCall("SelectObject", "ptr", mdc, "ptr", hbm, "ptr")
    DllCall("BitBlt", "ptr", mdc, "int", 0, "int", 0, "int", w, "int", h, "ptr", sdc, "int", l, "int", t, "uint", 0x40CC0020)
    DllCall("SelectObject", "ptr", mdc, "ptr", obm)
    DllCall("DeleteDC", "ptr", mdc)
    DllCall("ReleaseDC", "ptr", 0, "ptr", sdc)
    if DllCall("OpenClipboard", "ptr", A_ScriptHwnd) {
        DllCall("EmptyClipboard")
        DllCall("SetClipboardData", "uint", 2, "ptr", hbm)   ; CF_BITMAP, clipboard owns it now
        DllCall("CloseClipboard")
        ToolTip "Screenshot copied (" w "x" h ")"
        SetTimer () => ToolTip(), -1200
    } else
        DllCall("DeleteObject", "ptr", hbm)
}

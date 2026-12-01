"""ddc.py read | set <code_hex> <value> [device]   - DDC/CI monitor control via dxva2.
read: prints capabilities and common VCP values of every DDC-capable monitor.
set:  writes one VCP code (hex) on all monitors, or only the one whose device name contains [device] (e.g. DISPLAY2).
Example: python ddc.py set 10 40   (brightness 40)"""
import ctypes, ctypes.wintypes as w, sys
if len(sys.argv) < 2 or sys.argv[1] not in ('read', 'set') or (sys.argv[1] == 'set' and len(sys.argv) < 4):
    sys.exit(__doc__)
u, dx = ctypes.windll.user32, ctypes.windll.dxva2


class PHYSICAL_MONITOR(ctypes.Structure):
    _fields_ = [('hPhysicalMonitor', w.HANDLE), ('szPhysicalMonitorDescription', w.WCHAR * 128)]


class MONITORINFOEX(ctypes.Structure):
    _fields_ = [('cbSize', w.DWORD), ('rcMonitor', w.RECT), ('rcWork', w.RECT), ('dwFlags', w.DWORD), ('szDevice', w.WCHAR * 32)]


mons = []
CB = ctypes.WINFUNCTYPE(w.BOOL, w.HMONITOR, w.HDC, ctypes.POINTER(w.RECT), w.LPARAM)
def cb(h, hdc, r, l):
    mi = MONITORINFOEX(); mi.cbSize = ctypes.sizeof(mi); u.GetMonitorInfoW(h, ctypes.byref(mi))
    n = w.DWORD(); dx.GetNumberOfPhysicalMonitorsFromHMONITOR(h, ctypes.byref(n))
    arr = (PHYSICAL_MONITOR * n.value)(); dx.GetPhysicalMonitorsFromHMONITOR(h, n, arr)
    for p in arr: mons.append((mi.szDevice, p.hPhysicalMonitor, p.szPhysicalMonitorDescription))
    return True
u.EnumDisplayMonitors(None, None, CB(cb), 0)

CODES = {0x10: 'brightness', 0x12: 'contrast', 0x14: 'color preset', 0x16: 'red gain', 0x18: 'green gain', 0x1A: 'blue gain',
         0x87: 'sharpness', 0x60: 'input', 0xDC: 'display mode', 0x62: 'volume', 0xD6: 'power mode', 0xCC: 'OSD language'}
for dev, h, desc in mons:
    ok = None
    if sys.argv[1] == 'read':
        L = w.DWORD(); caps = ''
        if dx.GetCapabilitiesStringLength(h, ctypes.byref(L)):
            buf = ctypes.create_string_buffer(L.value); dx.CapabilitiesRequestAndCapabilitiesReply(h, buf, L); caps = buf.value.decode(errors='replace')
        print('==', dev, desc, '\ncaps:', caps[:900])
        for c, n in CODES.items():
            t, cur, mx = w.DWORD(), w.DWORD(), w.DWORD()
            if dx.GetVCPFeatureAndVCPFeatureReply(h, c, ctypes.byref(t), ctypes.byref(cur), ctypes.byref(mx)):
                print('  %02X %-13s = %d / max %d' % (c, n, cur.value, mx.value))
    elif sys.argv[1] == 'set' and (len(sys.argv) < 5 or sys.argv[4].lower() in dev.lower()):
        ok = dx.SetVCPFeature(h, int(sys.argv[2], 16), int(sys.argv[3])); print(dev, 'set', sys.argv[2], sys.argv[3], 'ok' if ok else 'FAILED')
    dx.DestroyPhysicalMonitor(h)

# Studio draws no 3D picture while its window is minimised: captures show the interface on white. This brings ONE Studio window
# back, behind every other window and without taking the focus, so whoever uses the computer is not disturbed.
#
#   powershell -File tools/studio_behind.ps1 -StudioPid 41588
param([Parameter(Mandatory = $true)][int]$StudioPid)

Add-Type @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public class Behind { public delegate bool P(IntPtr h, IntPtr l);
[DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
[DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
[DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int n);
[DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int t, uint f);
public static string Go(uint pid) { string said = "no Studio window with that pid"; EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p);
  if (p == pid && IsWindowVisible(h)) { var s = new StringBuilder(400); GetWindowText(h, s, 400);
    if (s.ToString().EndsWith("- Roblox Studio")) { bool was = IsIconic(h); if (was) ShowWindow(h, 4); SetWindowPos(h, (IntPtr)1, 0, 0, 0, 0, 0x13); said = was ? "was minimised, is back behind the others" : "was open, is behind the others"; } }
  return true; }, IntPtr.Zero); return said; } }
"@
[Behind]::Go([uint32]$StudioPid)

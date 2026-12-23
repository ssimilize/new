# Answers "Save changes to <place>?" of ONE Studio window with "Don't Save", so that close_place comes back.
# Only for places that are built from files (build/studio/*.rbxl): everything in them can be built again.
#
#   powershell -File tools/studio_prompt.ps1 -StudioPid 16096          waits up to 40 s for the prompt
#
# Start it in the background, then call close_place. The window title must hold \build\studio\ or -Lab must be given.
param([Parameter(Mandatory = $true)][int]$StudioPid, [int]$Seconds = 40, [switch]$Lab)

Add-Type @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public class Prompt {
  public delegate bool P(IntPtr h, IntPtr l);
  [StructLayout(LayoutKind.Sequential)] public struct R { public int l, t, r, b; }
  [StructLayout(LayoutKind.Sequential)] public struct PT { public int x, y; }
  [DllImport("user32.dll")] static extern bool EnumWindows(P p, IntPtr l);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr h, ref PT p);
  [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  public static List<KeyValuePair<IntPtr, string>> Windows(uint pid) {
    var list = new List<KeyValuePair<IntPtr, string>>();
    EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) {
      var t = new StringBuilder(400); GetWindowText(h, t, 400); list.Add(new KeyValuePair<IntPtr, string>(h, t.ToString())); } return true; }, IntPtr.Zero);
    return list;
  }
  public static int[] Size(IntPtr h) { R r; GetWindowRect(h, out r); return new int[] { r.r - r.l, r.b - r.t }; }
  // x and y are measured in the whole window, title bar included.
  public static void Click(IntPtr h, int x, int y) {
    R r; GetWindowRect(h, out r); PT o = new PT(); ClientToScreen(h, ref o);
    IntPtr at = (IntPtr)(((y - (o.y - r.t)) << 16) | ((x - (o.x - r.l)) & 0xffff));
    PostMessage(h, 0x0200, IntPtr.Zero, at); System.Threading.Thread.Sleep(60);
    PostMessage(h, 0x0201, (IntPtr)1, at); System.Threading.Thread.Sleep(80);
    PostMessage(h, 0x0202, IntPtr.Zero, at);
  }
}
"@

$until = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $until) {
    $all = [Prompt]::Windows([uint32]$StudioPid)
    $main = $all | Where-Object { $_.Value -like "*- Roblox Studio" } | Select-Object -First 1
    $ask = $all | Where-Object { $_.Value -eq "RobloxStudio" } | Select-Object -First 1
    if ($ask) {
        if (-not $Lab -and $main.Value -notlike "*\build\studio\*") { "not one of our built places: $($main.Value)"; exit 1 }
        $size = [Prompt]::Size($ask.Key)
        if ($size[1] -gt 200) { "another window is open ($($size -join 'x')): look at it yourself"; exit 1 }
        # Three buttons at the right edge: Save, Don't Save, Cancel. Don't Save ends about 88 px before the edge.
        [Prompt]::Click($ask.Key, $size[0] - 127, $size[1] - 32)
        Start-Sleep -Milliseconds 900
        if (-not [Prompt]::IsWindow($ask.Key)) { "answered: Don't Save"; exit 0 }
    }
    Start-Sleep -Milliseconds 400
}
"no prompt seen"
exit 0

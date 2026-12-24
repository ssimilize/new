"""Opens a place of this lab in a Studio of its own and closes only the Studio it opened last time.

  python labs/body/studio.py body      opens build/labs/body.rbxl, prints the process id
  python labs/body/studio.py --close
"""
import glob
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
NOTE = os.path.join(ROOT, "build", "labs", "body_studio.pid")


def close():
    if not os.path.exists(NOTE):
        return
    with open(NOTE) as fh:
        pid = fh.read().strip()
    name = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout
    if "RobloxStudio" in name:
        subprocess.run(["taskkill", "/PID", pid, "/F"], check=True, capture_output=True)
        print("closed", pid)
    os.remove(NOTE)


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) == 2 else "--help"
    if what != "--close" and not os.path.exists(os.path.join(ROOT, "build", "labs", what + ".rbxl")):
        sys.exit(__doc__)
    close()
    if what != "--close":
        exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
        place = os.path.join(ROOT, "build", "labs", sys.argv[1] + ".rbxl")
        started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{place}"', creationflags=0x8)
        with open(NOTE, "w") as fh:
            fh.write(str(started.pid))
        print("studio", started.pid)

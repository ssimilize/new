"""Opens a place of this lab in a Studio of its own and closes only the Studio it opened last time.

  python labs/openland/studio.py bare      opens build/labs/openland_bare.rbxl, prints the process id
  python labs/openland/studio.py --close
"""
import glob
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
NOTE = os.path.join(ROOT, "build", "labs", "openland_studio.pid")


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
    close()
    if sys.argv[1] != "--close":
        exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
        place = os.path.join(ROOT, "build", "labs", "openland_" + sys.argv[1] + ".rbxl")
        started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{place}"', creationflags=0x8)
        with open(NOTE, "w") as fh:
            fh.write(str(started.pid))
        print("studio", started.pid)

"""Films the Studio that labs/body/studio.py opened, and lays pictures of the film side by side.

  python labs/body/film.py place [x y width height]      puts the window there; the picture of the game is found by --crop
  python labs/body/film.py film <name> <seconds>         build/body/<name>.mp4, only the game's picture
  python labs/body/film.py crop <x> <y> <width> <height> where the game's picture lies in the window (kept in build/body/crop.json)
  python labs/body/film.py still <out>                   the whole window now, to find that
  python labs/body/film.py sheet <name> <from> <to> <every> [columns]      build/body/<name>_sheet.png
"""
import ctypes
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "body")
CROP = os.path.join(OUT, "crop.json")
sys.path.insert(0, os.path.join(ROOT, "labs", "pitch"))


def ff(*a):
    subprocess.run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", *map(str, a)], check=True)


def handle():
    import window
    with open(os.path.join(ROOT, "build", "labs", "body_studio.pid")) as fh:
        return window.window(int(fh.read()))


def crop():
    if not os.path.exists(CROP):
        return "null"
    with open(CROP) as fh:
        x, y, w, h = json.load(fh)
    return f"crop={w // 2 * 2}:{h // 2 * 2}:{x}:{y}"


def main():
    os.makedirs(OUT, exist_ok=True)
    what, rest = sys.argv[1], sys.argv[2:]
    if what == "place":
        x, y, w, h = map(int, rest or (0, 0, 1400, 900))
        u = ctypes.windll.user32
        hwnd = handle()
        u.ShowWindow(hwnd, 9)
        u.SetWindowPos(hwnd, 0, x, y, w, h, 0x0014)
    elif what == "crop":
        with open(CROP, "w") as fh:
            json.dump([int(v) for v in rest], fh)
    elif what == "still":
        ff("-filter_complex", f"gfxcapture=hwnd={handle()}:capture_cursor=0:max_framerate=30,hwdownload,format=bgra", "-frames:v", 1, rest[0])
    elif what == "film":
        name, seconds = rest[0], rest[1]
        ff("-filter_complex", f"gfxcapture=hwnd={handle()}:capture_cursor=0:max_framerate=60,hwdownload,format=bgra,{crop()},format=yuv420p", "-t", seconds,
           "-fps_mode", "cfr", "-r", 60, "-c:v", "h264_nvenc", "-preset", "p4", "-rc", "constqp", "-qp", 20, os.path.join(OUT, name + ".mp4"))
        print("filmed", os.path.join(OUT, name + ".mp4"))
    elif what == "sheet":
        name, a, b, every = rest[0], float(rest[1]), float(rest[2]), float(rest[3])
        columns = int(rest[4]) if len(rest) > 4 else 4
        rows = -(-round((b - a) / every) // columns)
        ff("-ss", a, "-t", b - a, "-i", os.path.join(OUT, name + ".mp4"), "-vf", f"fps={1 / every},scale=480:-2,tile={columns}x{rows}", "-frames:v", 1,
           os.path.join(OUT, name + "_sheet.png"))
        print(os.path.join(OUT, name + "_sheet.png"))


if __name__ == "__main__":
    main()

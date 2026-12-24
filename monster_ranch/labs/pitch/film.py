"""Records the film's own Studio window and says when what happened (the lamps of the director).

  python labs/pitch/film.py <name> <seconds>            build/pitch/raw/<name>.mp4 (only the game's picture), then the times and a sheet
  python labs/pitch/film.py --read <name> [every]       the times and the sheet again, a picture every so many seconds
  python labs/pitch/film.py --pair <name>               only the names, times and sounds of its shots again
  python labs/pitch/film.py --still <name> <second>     one picture in full size
  python labs/pitch/film.py --part <name> <from> <to> [pictures]   bigger pictures of a piece, as they will be cut (1920 x 1080)
  python labs/pitch/film.py --shot <name> <shot> [pictures] [from] [to]   the same by the name of the shot, in its own seconds
"""
import datetime
import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
RAW = os.path.join(ROOT, "build", "pitch", "raw")
sys.path.insert(0, HERE)
FPS = 60
LAMP, LAMPS = 16, (7, 200)  # client/init.luau: eight squares of 16 pixels in the corner of the picture; here in the window


def ff(*a, **k):
    return subprocess.run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", *map(str, a)], check=True, **k)


def size(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=width,height", "-of", "csv=p=0", path],
                         capture_output=True, text=True, check=True).stdout.strip().split(",")
    return int(out[0]), int(out[1])


def view(path):
    """Where the game's picture lies in the window that window.py made (1936 x 1348, 196 of it above the screen): x, y, width, height."""
    return 8, 196, 1920, 1080


def film(name, seconds):
    import window
    with open(os.path.join(ROOT, "build", "labs", "pitch_studio.pid")) as fh:
        h = window.window(int(fh.read()))
    os.makedirs(RAW, exist_ok=True)
    whole = os.path.join(RAW, name + "_window.mkv")
    grab = f"gfxcapture=hwnd={h}:capture_cursor=0:max_framerate={FPS}"
    since = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S")
    with open(os.path.join(RAW, name + ".json"), "w") as fh:
        json.dump({"since": since}, fh)
    # The graphics card packs the pictures: that takes nothing from the game. (x264 took four cores, and flights froze for seconds.)
    ff("-filter_complex", grab, "-t", seconds, "-fps_mode", "cfr", "-r", FPS, "-c:v", "h264_nvenc", "-preset", "p4", "-rc", "constqp", "-qp", 14,
       "-rgb_mode", "yuv444", whole)
    print("filmed", f"{os.path.getsize(whole) / 1e6:.0f} MB")
    read(name)


GO, STOP = 165, 90  # client/init.luau: what the lamps say when a shot begins and ends


def lamps(path):
    """The pictures in which a shot begins, and those in which it ends."""
    raw = ff("-i", path, "-vf", f"crop={8 * LAMP}:{LAMP}:{LAMPS[0]}:{LAMPS[1]},scale=8:1:flags=area,format=gray", "-f", "rawvideo", "-", capture_output=True).stdout
    light = np.frombuffer(raw, np.uint8).reshape(-1, 8).astype(int)
    sure = ((light < 60) | (light > 195)).all(axis=1)
    shows = np.where(sure, (light > 128) @ (1 << np.arange(8)), -1)
    first = lambda number: [int(i) for i in np.flatnonzero(shows == number) if i == 0 or shows[i - 1] != number]
    return first(GO), first(STOP), len(shows)


def told(since):
    """What the director wrote into Studio's own log file after this moment (UTC, "2026-12-24T07:00:00"): [[kind, shot, value]]."""
    folder = os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "logs")
    logs = sorted((os.path.join(folder, f) for f in os.listdir(folder) if "Studio" in f), key=os.path.getmtime)[-3:]
    out, parts = [], {}
    for path in logs:
        with open(path, encoding="utf8", errors="replace") as fh:
            for line in fh:
                if "[PitchFilm] " in line and line[:19] >= since:
                    kind, shot, piece, text = line.rstrip("\r\n").split("[PitchFilm] ", 1)[1].split(" ", 3)
                    i, many = map(int, piece.split("/"))
                    parts[kind, shot] = (parts.get((kind, shot), "") if i > 1 else "") + text
                    if i == many:
                        try:
                            out.append([kind, shot, json.loads(parts.pop((kind, shot)))])
                        except json.JSONDecodeError:  # Studio cuts a line of its log after 1,000 letters
                            out.append([kind, shot, []])
    return out


def pair(note):
    """Which log and which sounds belong to which shot of the picture."""
    if note.get("since"):
        note["told"] = told(note["since"])
    starts, ends = note["starts"], note["ends"]
    logs = [row for row in note.get("told", []) if row[0] == "log"]
    heard = [row for row in note.get("told", []) if row[0] == "heard"]
    if starts and ends and ends[0] < starts[0]:  # one was already running when the recording began: its beginning is not here
        logs, heard = logs[1:], heard[1:]
    note["shots"] = []
    for i, start in enumerate(starts):
        shot, log = (logs[i][1], logs[i][2]) if i < len(logs) else (f"shot{i}", [])
        end = next((e for e in ends if e > start), note["pictures"])
        note["shots"].append({"name": shot, "start": start / FPS, "end": end / FPS, "log": [[row[1], row[2]] for row in log], "heard": heard[i][2] if i < len(heard) else []})
        own = next((row[2] for row in log if row[1] == "end"), None)
        wrong = "  WRONG LENGTH" if own and abs(own - (end - start) / FPS) > 0.15 else ""
        print(f"{shot}: from {start / FPS:.2f} to {end / FPS:.2f} s;{wrong}", " ".join(f"{row[1].strip()}@{row[2]:.2f}" for row in log[1:]), f"; {len(note['shots'][-1]['heard'])} sounds")


def read(name, every=1.0):
    whole = os.path.join(RAW, name + "_window.mkv")
    x, y, w, h = view(whole)
    note_path = os.path.join(RAW, name + ".json")
    note = {}
    if os.path.exists(note_path):
        with open(note_path) as fh:
            note = json.load(fh)
    note["starts"], note["ends"], note["pictures"] = lamps(whole)
    pair(note)
    with open(note_path, "w") as fh:
        json.dump(note, fh)
    wide, columns = 372, 5
    tall = round(wide * h / w)
    raw = ff("-i", whole, "-vf", f"crop={w}:{h}:{x}:{y},fps={1 / every},scale={wide}:{tall},format=rgb24", "-f", "rawvideo", "-", capture_output=True).stdout
    small = np.frombuffer(raw, np.uint8).reshape(-1, tall, wide, 3)
    rows = -(-len(small) // columns)
    sheet = Image.new("RGB", (columns * wide, rows * tall))
    draw = ImageDraw.Draw(sheet)
    for i, im in enumerate(small):
        at = (i % columns * wide, i // columns * tall)
        sheet.paste(Image.fromarray(im), at)
        t = i * every + every / 2
        now = [f"{s['name']} {t - s['start']:.1f}" for s in note["shots"] if s["start"] <= t]
        draw.text((at[0] + 5, at[1] + tall - 14), f"{t:.1f} s  {now[-1] if now else ''}", fill="white", stroke_width=2, stroke_fill="black")
    out = os.path.join(ROOT, "build", "pitch", "f", name + ".jpg")
    sheet.save(out, quality=84)
    print("sheet", out, sheet.size)


def still(name, second):
    whole = os.path.join(RAW, name + "_window.mkv")
    x, y, w, h = view(whole)
    out = os.path.join(ROOT, "build", "pitch", "f", f"{name}_{second}.jpg")
    ff("-ss", second, "-i", whole, "-frames:v", 1, "-vf", f"crop={w}:{h}:{x}:{y}", "-q:v", 3, out)
    print(out)


def part(name, first, last, count=16, shot=None, zero=0.0):
    whole = os.path.join(RAW, name + "_window.mkv")
    x, y, w, h = view(whole)
    wide, columns = 480, 4
    tall = round(wide * h / w)
    raw = ff("-ss", first, "-t", last - first, "-i", whole, "-vf", f"crop={w}:{h}:{x}:{y},fps={count / (last - first)},scale={wide}:{tall},format=rgb24", "-f", "rawvideo", "-", capture_output=True).stdout
    small = np.frombuffer(raw, np.uint8).reshape(-1, tall, wide, 3)
    sheet = Image.new("RGB", (columns * wide, -(-len(small) // columns) * tall))
    draw = ImageDraw.Draw(sheet)
    for i, im in enumerate(small):
        at = (i % columns * wide, i // columns * tall)
        sheet.paste(Image.fromarray(im), at)
        draw.text((at[0] + 5, at[1] + tall - 14), f"{first - zero + (i + 0.5) * (last - first) / count:.2f} s", fill="white", stroke_width=2, stroke_fill="black")
    out = os.path.join(ROOT, "build", "pitch", "f", f"{name}_{shot or format(first, 'g')}.jpg")
    sheet.save(out, quality=84)
    print("part", out, sheet.size)


if __name__ == "__main__":
    if sys.argv[1] == "--pair":
        path = os.path.join(RAW, sys.argv[2] + ".json")
        with open(path) as fh:
            whole_note = json.load(fh)
        pair(whole_note)
        with open(path, "w") as fh:
            json.dump(whole_note, fh)
    elif sys.argv[1] == "--read":
        read(sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 1.0)
    elif sys.argv[1] == "--still":
        still(sys.argv[2], float(sys.argv[3]))
    elif sys.argv[1] == "--shot":
        with open(os.path.join(RAW, sys.argv[2] + ".json")) as fh:
            row = next(r for r in json.load(fh)["shots"] if r["name"] == sys.argv[3])
        a = float(sys.argv[5]) if len(sys.argv) > 5 else 0.0
        b = float(sys.argv[6]) if len(sys.argv) > 6 else row["end"] - row["start"]
        part(sys.argv[2], row["start"] + a, row["start"] + b, int(sys.argv[4]) if len(sys.argv) > 4 else 16, sys.argv[3], row["start"])
    elif sys.argv[1] == "--part":
        part(sys.argv[2], float(sys.argv[3]), float(sys.argv[4]), int(sys.argv[5]) if len(sys.argv) > 5 else 16)
    else:
        film(sys.argv[1], float(sys.argv[2]))

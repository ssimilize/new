"""Pictures of the ring from the Roblox mock with our own sounds under them: python labs/heard/film.py  -> build/heard/powers.mp4

Before it: python tools/shot.py labs/heard/a.luau --size 480x270 --scale 1 --strip 0 (b and c too), lune run audio/studio/score heard,
python audio/studio/render.py heard. README.md.
"""
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/heard"


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    files = []
    for part in "abc":
        found = sorted((ROOT / "build/shots" / part).glob(f"{part}-*.png"), key=lambda p: int(p.stem.split("-")[1]))
        assert len(found) == {"a": 108, "b": 108, "c": 57}[part], f"{part}: {len(found)} pictures, a power is missing: run shot.py again"
        files += found
    rows = OUT / "rows.txt"
    rows.write_text("".join(f"file '{p.as_posix()}'\nduration 0.1\n" for p in files), encoding="utf8")
    out = OUT / "powers.mp4"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(rows), "-i", str(ROOT / "build/listen/heard.wav"),
                    "-vf", "fps=30,scale=960:-2:flags=lanczos", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20",
                    "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", str(out)], check=True)
    print(out.as_posix(), len(files), "pictures")


main()

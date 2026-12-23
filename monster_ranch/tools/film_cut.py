"""One film out of the clips of a line: python tools/film_cut.py nullkit "Nullkit" "Voidlynx" "Eventide Lynx" [--parts parts.json]

Takes build/films/<line>_1.mp4 to _6.mp4 (labs/film/README.md: 1 and 4 the baby, 2 and 5 the teen, 3 and 6 the adult) and writes
build/films/<line>_in_the_game.mp4, 1280 wide, with the name of the form in the corner. --parts: { "1": [[from, to], ...], ... } in seconds;
without it every clip goes in whole, but for its first and last second.
"""
import argparse
import json
import os
import subprocess

FILMS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "build", "films")
ORDER = (1, 4, 2, 5, 3, 6)  # she grows up
FONT = "C\\:/Windows/Fonts/seguisb.ttf"


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("line")
    a.add_argument("names", nargs=3)
    a.add_argument("--parts")
    a.add_argument("--quality", type=int, default=25, help="crf of x264: smaller is better and bigger")
    a = a.parse_args()
    parts = json.load(open(a.parts, encoding="utf8")) if a.parts else {}
    files, chain, labels, total = [], [], [], 0
    for clip in ORDER:
        file = os.path.join(FILMS, f"{a.line}_{clip}.mp4")
        if not os.path.exists(file):
            continue
        long = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", file], capture_output=True, text=True, check=True).stdout)
        index = len(files)
        files += ["-i", file]
        name = a.names[(clip - 1) % 3].replace("'", "")
        for start, end in parts.get(str(clip), [[1, long - 1]]):
            tag = f"v{len(labels)}"
            chain.append(
                f"[{index // 2}:v]trim={start}:{min(end, long)},setpts=PTS-STARTPTS,fps=30,scale=1280:-2,"
                f"drawtext=fontfile='{FONT}':text='{name}':x=28:y=h-62:fontsize=34:fontcolor=white:borderw=4:bordercolor=0x1B1436[{tag}]"
            )
            labels.append(f"[{tag}]")
            total += min(end, long) - start
    out = os.path.join(FILMS, a.line + "_in_the_game.mp4")
    graph = ";".join(chain) + ";" + "".join(labels) + f"concat=n={len(labels)}:v=1:a=0[out]"
    subprocess.run(["ffmpeg", "-v", "error", "-y", *files, "-filter_complex", graph, "-map", "[out]", "-c:v", "libx264", "-preset", "veryfast", "-crf", str(a.quality), "-pix_fmt", "yuv420p", "-movflags", "+faststart", out], check=True)
    print(f"{out}  {total:.0f} s, {os.path.getsize(out) / 1e6:.1f} MB")


if __name__ == "__main__":
    main()

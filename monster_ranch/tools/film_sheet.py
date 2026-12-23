"""A contact sheet of a film from Studio's video capture (or any mp4).

    python tools/film_sheet.py <film.mp4> <out.jpg> [--from s] [--to s] [--every s] [--wide px] [--columns n]
"""

import subprocess
import sys

from PIL import Image, ImageDraw


def option(name, default):
    return float(sys.argv[sys.argv.index(name) + 1]) if name in sys.argv else default


def frames(path, start, end, every, wide):
    try:
        import cv2
    except ImportError:
        cv2 = None
    if cv2:
        film = cv2.VideoCapture(path)
        rate = film.get(cv2.CAP_PROP_FPS) or 30
        long = film.get(cv2.CAP_PROP_FRAME_COUNT) / rate
        at = start
        while at < min(end, long):
            film.set(cv2.CAP_PROP_POS_MSEC, at * 1000)
            ok, picture = film.read()
            if ok:
                image = Image.fromarray(cv2.cvtColor(picture, cv2.COLOR_BGR2RGB))
                yield at, image.resize((wide, round(image.height * wide / image.width)), Image.LANCZOS)
            at += every
        return
    probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path], capture_output=True, text=True)
    long = float(probe.stdout.strip() or 60)
    at = start
    while at < min(end, long):
        raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(at), "-i", path, "-frames:v", "1", "-vf", f"scale={wide}:-2", "-f", "image2pipe", "-vcodec", "png", "-"], capture_output=True).stdout
        if raw:
            import io
            yield at, Image.open(io.BytesIO(raw)).convert("RGB")
        at += every


def main():
    path, out = sys.argv[1], sys.argv[2]
    wide = int(option("--wide", 480))
    shots = list(frames(path, option("--from", 0), option("--to", 1e9), option("--every", 1), wide))
    if not shots:
        sys.exit("no pictures in " + path)
    columns = int(option("--columns", 4))
    high = shots[0][1].height
    sheet = Image.new("RGB", (columns * wide, -(-len(shots) // columns) * high))
    for index, (at, image) in enumerate(shots):
        spot = (index % columns * wide, index // columns * high)
        sheet.paste(image, spot)
        ImageDraw.Draw(sheet).text((spot[0] + 6, spot[1] + 4), f"{at:.1f}", fill=(255, 0, 90))
    sheet.save(out, quality=88)
    print(f"{len(shots)} pictures, {sheet.width}x{sheet.height}: {out}")


main()

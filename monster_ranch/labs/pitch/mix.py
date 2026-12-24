"""Music and sounds of the pitch video on top of each other, as loud as videos are heard: build/pitch/mix.wav

  python labs/pitch/mix.py [music dB] [sounds dB]        default 0 and 0

Loudness -14 LUFS over the whole film, no peak above -1 dB. The scores come from labs/pitch/score.luau.
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
LISTEN, OUT = os.path.join(ROOT, "build", "listen"), os.path.join(ROOT, "build", "pitch", "mix.wav")
LOUD, PEAK = -14.0, -1.0


def ffmpeg(*args):
    done = subprocess.run(["ffmpeg", "-y", "-hide_banner", "-nostats", *args], capture_output=True, text=True, encoding="utf8", errors="replace")
    if done.returncode:
        sys.exit(done.stderr[-1500:])
    return done.stderr


def loudness(path):
    text = ffmpeg("-i", path, "-af", "ebur128=peak=true", "-f", "null", "-")
    text = text[text.rindex("Summary:"):]
    return float(re.search(r"I:\s+(-?[\d.]+) LUFS", text)[1]), float(re.search(r"Peak:\s+(-?[\d.]+) dBFS", text)[1])


def main():
    parts = [os.path.join(LISTEN, name + ".wav") for name in ("pitch_music", "pitch_sounds")]
    db = [float(a) for a in sys.argv[1:3]] + [0.0] * (2 - len(sys.argv[1:3]))
    for path in parts:
        print(os.path.basename(path), "%.1f LUFS, peak %.1f dB" % loudness(path))
    gain = 0.0
    for _ in range(4):  # the limiter takes a little loudness away: measure, correct, again
        limit = 10 ** ((PEAK - 0.3) / 20)
        chain = (f"[0:a]volume={db[0]}dB[a];[1:a]volume={db[1]}dB[b];[a][b]amix=inputs=2:normalize=0:duration=longest,"
                 f"volume={gain:.2f}dB,alimiter=limit={limit:.4f}:attack=3:release=60:level=disabled,aresample=48000")
        ffmpeg("-i", parts[0], "-i", parts[1], "-filter_complex", chain, "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le", OUT)
        loud, peak = loudness(OUT)
        if abs(loud - LOUD) < 0.3:
            break
        gain += LOUD - loud
    print(f"{OUT}  {loud:.1f} LUFS, peak {peak:.1f} dB, lifted by {gain:.1f} dB")


if __name__ == "__main__":
    main()

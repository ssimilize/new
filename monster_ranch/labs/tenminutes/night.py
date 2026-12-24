"""Is the night really softer than the day? Reads build/listen/ground_<land>.wav and its marks: python labs/tenminutes/night.py"""
import sys, json, wave
import numpy as np
sys.path.insert(0, "audio/studio")
from judge import weigh, lufs, loudest, PHONE, path
from scipy.signal import sosfilt
for land in sys.argv[1:] or ("toon", "plush", "jelly"):
    marks = json.load(open(path("build", "score", f"ground_{land}.json")))["marks"]
    with wave.open(path("build", "listen", f"ground_{land}.wav")) as f:
        sr, ch = f.getframerate(), f.getnchannels()
        y = np.frombuffer(f.readframes(f.getnframes()), "<i2").reshape(-1, ch)[:, 0] / 32768
    for i, m in enumerate(marks):
        z = y[int(m["t"] * sr): int((marks[i + 1]["t"] if i + 1 < len(marks) else len(y) / sr) * sr)]
        X = np.abs(np.fft.rfft(z)) ** 2; f_ = np.fft.rfftfreq(len(z), 1 / sr)
        print(f"{land:6} {m['name']:22} {lufs(weigh(z)):6.1f} LUFS  loudest {loudest(weigh(z)):6.1f}  phone {lufs(weigh(sosfilt(PHONE, z))):6.1f}  centre {(X * f_).sum() / X.sum():5.0f} Hz  above 2 kHz {X[f_ > 2000].sum() / X.sum():4.0%}")

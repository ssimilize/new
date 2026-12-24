"""Where the film stands still: still.py <video>; and sheets of it: still.py <video> sheet <from> <to> <step> <out>"""
import sys
import cv2
import numpy as np
cap = cv2.VideoCapture(sys.argv[1])
fps = cap.get(cv2.CAP_PROP_FPS)
if len(sys.argv) > 2:
    a, b, step, out = float(sys.argv[3]), float(sys.argv[4]), float(sys.argv[5]), sys.argv[6]
    rows, line, t = [], [], a
    cap.set(cv2.CAP_PROP_POS_FRAMES, round(a * fps))
    at = round(a * fps)
    while t < b - 1e-6:
        want = round(t * fps)
        while at < want:
            cap.grab(); at += 1
        ok, f = cap.read(); at += 1
        if not ok:
            break
        f = cv2.resize(f, (480, 270), interpolation=cv2.INTER_AREA)
        cv2.putText(f, "%.2f" % t, (6, 262), cv2.FONT_HERSHEY_SIMPLEX, 0.55, (0, 0, 0), 4)
        cv2.putText(f, "%.2f" % t, (6, 262), cv2.FONT_HERSHEY_SIMPLEX, 0.55, (255, 255, 255), 1)
        line.append(f)
        if len(line) == 4:
            rows.append(np.hstack(line)); line = []
        t += step
    if line:
        rows.append(np.hstack(line + [np.zeros_like(line[0])] * (4 - len(line))))
    cv2.imwrite(out, np.vstack(rows), [cv2.IMWRITE_JPEG_QUALITY, 88])
else:
    last, since, n, found = None, 0, 0, []
    while True:
        ok, f = cap.read()
        if not ok:
            break
        g = cv2.resize(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (240, 135), interpolation=cv2.INTER_AREA).astype(np.int16)
        if last is not None and np.abs(g - last).mean() < 0.12:
            since += 1
        else:
            if since >= 5:
                found.append("%.2f-%.2f (%d)" % ((n - since - 1) / fps, n / fps, since))
            since = 0
        last = g
        n += 1
    print(n, "pictures;", "stands still:", ", ".join(found) or "nowhere")

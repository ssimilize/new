"""The egg in boots out of the nest session's own picture, cut out: python design/wild/page/make/egg.py -> img/egg.webp"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

im = Image.open("build/shots/nests-nests_kit/nests-nests_kit-01.png").convert("RGB")
k = im.width / 760
im = im.crop((int(400 * k), int(96 * k), int(545 * k), int(288 * k))).resize((int(145 * k * 2), int(192 * k * 2)), Image.LANCZOS)
a = np.asarray(im).astype(int)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
back = ((b > 170) & (b - r > 45)) | ((g > r + 8) & (g > b + 6) & (g < 110))  # sky, grass
lab, n = ndimage.label(~ndimage.binary_opening(back, iterations=1))
body = lab == np.argmax(np.bincount(lab[lab > 0].ravel()))
body = ndimage.binary_fill_holes(ndimage.binary_erosion(body, iterations=1))
alpha = Image.fromarray((body * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(1.1))
im.putalpha(alpha)
im = im.crop(alpha.getbbox())
im.save("design/wild/page/img/egg.webp", quality=90, method=6)


print(im.size)

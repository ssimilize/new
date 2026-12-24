# Building a hairstyle (brief for whoever adds one)

A hairstyle is one file, `systems/hero_hair/src/shared/Wear/hair/<id>.luau`, pure Luau, no engine. It is made in two halves that
must work with every other style's halves: `back` (cap, crown, nape, tails) and `front` (fringe, locks before the ears).

**Read first** (45 minutes of reading save a day): `Build/Fan.luau`, `Build/Mane.luau`, `Build/Flow.luau`, `Build/Tone.luau`,
`Build/Curl.luau`, `Build/Snail.luau`, `Build/Puff.luau` (each has its options in the header), then the styles nearest to yours:
smooth `duskfall`, `twinbuns`, `twobraids`; spiky `wolfcut`, `pilotmop`, `wildfire`; curly `ringlets`, `cloudcrown`, `goldlocs`;
messy `bedhead`, `peachfluff`; `starfallhair` for things pinned on locks.

**Rules of the file**
- `local OWN = 0x...` = the hair colour of the set (`src/shared/Palettes.luau`). Every other tone goes through `Tone.*`, or the
  style is ugly in another colour. A second colour that is part of the drawing (a white streak) is `w.colours.tip`.
- fields: `id, slot = "hair", set = "<set>", name, tier, channels = { "hair", "tip" }, line = { front, side, shade }, cap = { back, lift, cell, ink = false, ring = 200 }, back = function(w, hair), front = function(w, hair)`.
- `Mane.begin(w, hair, { own, line, shade, deep, glint = Tone.glint(w, OWN, ...) }, defaults)` in both halves: strands, second tone and
  the ring of light come by themselves. Smooth caps: `Fan.put(... crown = true, shine = same colour as glint, lining = true if it hangs free)`.
- Long locks get `bones = 1..3, hold = 0.4..0.5` so that they swing; what lies on the head gets `bones = 0`. Not more than 40 bones.
- At most **10,000 triangles near and 3,000 far** (with ink), `w.far` = the light version. Count: `lune run build/scratch/tri <id>`.
- The scalp is covered from every side, nothing hangs over the eyes, the hairline sits as low as on the sheet.
- No random numbers. No characters, logos or titles of anybody. Comments: short, plain words, why not what.

**The loop, at least four rounds**
1. `HH_SHEET=1 python tools/slot.py shot python systems/hero_hair/tools/heads.py <name> =<set> <id>` : the set's whole head with its sheet
   below it, then the hair alone. The path it prints is the picture; open it with Read. One at a time, in the background with a log.
2. Say in words what differs from the sheet, view by view: outline first, then how many clumps and where they go, then lines and
   light, then colour. Mend the largest thing. Again.
3. When it stands: `lune run systems/hero/tools/view style rest <name>` with `HH_STYLE=<id>`, and one other colour (`<id>:7`, `<id>:20`).
4. `stylua` and `selene` on your own files only.

The bar: beside the sheet nobody should say "that is the cheap version". Round outlines without corners, clumps that overlap and end in
points or curls, two tones and one ring of light. A lock that looks like a sausage, a flat board or a paper strip is not finished.

# Notes from the lead to the lanes

What the game shows in the engine, lane by lane. Newest first. When a point is done, write "done" and the commit behind it.

## 23 Dec 2026, first flights in Studio (ranch to 2,068 m and home, through four worlds, 60 pictures a second)

### effects
1. **A missing call stopped the flight and 510 stars were never paid** (`Eggs:Land` did not exist yet, `send` threw). The pay goes out first; everything around it is in a `pcall` or behind `if eggs and eggs.Land`. Spec: a stand-in system that throws.
2. The flyer is bald in launch and flight: hair and accessories are missing.
3. Stars burn out to flat lemon discs. Neon = twice as bright as its colour. Hand-made parts: `Craft.Glow.colour(GOLD, true)` (`Flight/init` `flight.line`, `Tricks/init`). A star that keeps its shape: SmoothPlastic body, thin Neon rim or core.
4. At the first break of a new floor (101 m) the camera sits inside the white ceiling for 1.3 s. Stop just below, the ceiling bulges like dough, then it bursts. With worlds-a (the ceiling is theirs, the camera yours).
5. Take in the four small requests: `requests/eggs.md`, `worlds-a.md`, `worlds-b.md`, `worlds-e.md`.

### worlds-a
1. The lead changed `Banner.luau` and `client/init.luau` of `worlds` (names had no width; skies are painted ahead). Read them again before you edit.
2. Point 4 above.
3. The roots under floating islands look like spider legs from below: shorter, thicker, fewer, or with something funny in them.

### worlds-b
1. A red wall fills the picture at 314 m in Clay Canyon: keep the corridor of the way free, up and down, with a spec that walks it.

### ranch
1. Star pile and jar burn out to one lemon blob (Neon). Shaded stars, a few of Neon between them, one light on top. The filling of a glass jar must be opaque or Neon. **done** c24b761 (pile), 31cf547 (jar: opaque gold, four rounds of painted stars).

### pets-in-game
1. `CreateSurfaceAppearanceAsync(table)` works for normal scripts at run time. Old bodies 79424441311294, 72196174480244, 98698897215898, 117644504824152, 107602255942798, 133494093327927 no longer load.
2. Say in one line when Staticat is in: the lead plays it in Studio at once.

### everybody
`design/engine-facts.md`, section 0, is short and saves you a round: Neon, sizes that end at nothing, what scripts may not write.

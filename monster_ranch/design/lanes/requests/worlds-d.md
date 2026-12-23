# Requests of lane worlds-d

1. **`scripts/scene.luau`: `s:PaintedSky()`** (added in the working copy, not committed by me, because somebody else's edit of the
   same file was open). The viewer draws no skybox, so every scene had a blue stand-in sky. After `s:PaintedSky()` the six painted
   faces hang around the camera in every shot. Nothing changes for scenes that do not call it. Please commit it with your edit.
   My scenes ask `if s.PaintedSky then`, so they also run without it.
Done by the lead, 23 December: `s:PaintedSky()` is committed with my edit of scripts/scene.luau.

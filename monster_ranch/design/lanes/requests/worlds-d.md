# Requests of lane worlds-d

1. **`scripts/scene.luau`: `s:PaintedSky()`** (added in the working copy, not committed by me, because somebody else's edit of the
   same file was open). The viewer draws no skybox, so every scene had a blue stand-in sky. After `s:PaintedSky()` the six painted
   faces hang around the camera in every shot. Nothing changes for scenes that do not call it. Please commit it with your edit.
   My scenes ask `if s.PaintedSky then`, so they also run without it.
Done by the lead, 23 December: `s:PaintedSky()` is committed with my edit of scripts/scene.luau.

2. **For lane `effects`: the seed on the way** (`systems/flight/src/client/init.luau:247`, one word). `Sky.way` takes `seed` now
   (`content/Sky.luau`, optional, nothing else changes). Please pass it, or every jump of the same height shows the same moments:
   `flight.way = Sky.way({ from = start.from.Position, to = pad(), top = plan.top, seed = plan.seed })`
   For the flights of others (`World/Others.luau:53`) `seed = row.seed`, if the row carries one; without it they fall back to the height.

3. **For lane `effects`: the sneeze of Fluff Peaks throws the flyer 100 m higher** (`systems/flight`). The world shows and plays
   everything and calls `Moments.Lift(100)` 0.08 s before the nose; nobody listens yet, so no height is given. Which flight meets the
   sneeze: its way crosses z 7.5 and `WorldFluff.Moments.Pick(way, 2, 2) == 1`. The server must give the metres, so it needs the same
   answer without a client: `Rng.new(Rng.seed(plan.seed, "fluff", 2)):Int(1, 2) == 1` (`packages/Rng`). Proposal:
   - `src/shared/Rules.luau`: `function Rules.sneezed(plan) return plan.top > 7.5 and Rng.new(Rng.seed(plan.seed, "fluff", 2)):Int(1, 2) == 1 end`,
     and `Rules.metres` returns `... + (if Rules.sneezed(plan) then 100 else 0)`. Client and server both call it already.
   - seen at once: in the frame of the sneeze "+100 m" beside the height, and half a second of more field of view.
   Decide first whether 100 m still counts for something at that height (balance is not mine).

## Where each request stands (lane glue, 23 Dec 2026)

1 done. 2 done. 3 done (`Rules.sneezed`, "+100 m" in the frame of the nose).

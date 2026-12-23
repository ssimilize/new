# Lane surfaces: worlds you want to touch

The owner, 23 Dec 2026: "go all out no limits"; about the pets: "modeling the pets to a way lower quality than they should resolve this"; about the worlds: they should have a "recognizable look
players would click on". The pets are being remade against a bar (`monster-ranch-idle/tools/forge/atelier/petkit/lanes/QUALITY.md`). The worlds have the same fault, and one cause sits in the shared
kit: **a thing in a world is a coarse mesh with painted corners. It has no surface.** Beside the new pets (clay with fingerprints, plush with seams and fur, foil with creases) it looks like a draft.

**Quality before number, always. There is no time limit. One craft at a time, one world at a time.**

## What is wrong today (look at these first, large)

| Picture (`build/shots/...-strip.png`) | Fault |
|---|---|
| `world_clay-climb` | the cat's head, the arms and the mouth have 12 to 16 sides one can count; brown and red mud; no fingerprint, no tool mark; two giant skin-coloured arms look eerie, not funny |
| `world_plush-climb` | the bear and the quilt are smooth plastic with corners; colours washed out by haze; nothing says cloth |
| `world_fluff-climb_b` | the animals are piles of stones: hard facets where fur should be |
| `world_foil-climb2` | sky of pink mud; fifty purple things at once; balloons with corners and no crease, no mirror light |
| `world_painted-climb2` | building blocks, stone lumps, birds, a neon cat: five styles; only the sky is a painting |
| `world_moon-climb` | good, but one blue flower a hundred times |
| `world_film-climb_b`, `world_toon-climb`, `world_shrine-fox` | these are the level to reach: few big forms, one clear idea, clean lines |

## Part 1: a surface for every craft (`packages/Craft`, `packages/Shape`, the baker)

The engine lets normal scripts make a surface at run time: `AssetService:CreateSurfaceAppearanceAsync({...})` with pictures from `EditableImage` (colour, normal, roughness, metalness), and
`MeshPart.TextureContent`. A baked picture is multiplied by the vertex paint, so **one small tiling picture a craft is enough for all its things**: the colours stay on the corners as today.

1. Measure first, in Edit mode, never in Play (the lead's Studio, `tools/studio_prompt.ps1`; take the lease with `py -m foundry bridge lease acquire --holder surfaces` in `Documents/foundry`, give it
   back): does vertex paint multiply the colour map of a `SurfaceAppearance`; does the normal map show at 60 studs; memory and time for 256 and 512; does a server-made surface reach the clients;
   what does a phone quality level do with it. Write the numbers into `design/engine-facts.md`.
2. Paint the tiles in code (seamless, 256 or 512, one set a craft, made once, shared by every piece): clay = thumb prints, soft dents, tool lines; plush = short pile and weave, a second one for
   felt; foil = fine creases and a mirror light that wanders; fluff = combed fur; painted = brush strokes with ridges of paint; jelly = clear and wet, tiny bubbles; moon = dust and pores;
   toon and film stay flat: paper grain at most. The pets' own tiles are in `monster-ranch-idle/tools/forge/atelier/petkit/looks/` and `styles/`: look at how they get their effect, same family.
3. UVs come from the builder by itself: box or cylinder mapping in studs, so that a print has the same size on a house and on a cup (`unit` scales it), no stretch, seams where the form turns away.
4. **Round things are round.** No corner may be seen on a silhouette that comes nearer than 40 studs: more sides where the thing is large on the screen, `Soft` normals everywhere. Pay for it with fewer
   things, not with more triangles in total: 60,000 a world stays the limit.
5. Our picture tool must show the same as the engine (`tools/shot.py`): teach it these maps, then compare one still life with the engine once. A picture that lies is worse than none.
6. Cost: at most 6 MB for all tiles on a client, only the crafts of the worlds that are loaded; no draw call more. Below the middle graphics level the plain look is fine.

Proof: `python tools/shot.py world_crafts` before and after, one thing of each craft large enough to fill a phone. A stranger names the material at once. Show the lead (`yard msg lane `lead``, path of the
picture) before anything is rolled out. Then all ten worlds, the decor, food and toys get it by themselves.

## Part 2: world by world

Order: **Clay Canyon, Foil Fair, Plush Hills, Fluff Peaks, Painted Forest**, then what is left. For each:
- One sentence: what is this world, what does a stranger call it at 256 pixels? Everything that does not serve the sentence goes.
- The sky first: one light direction, two main colours and one accent; the things stand out against it (value, not only colour).
- Then: one giant at a time, three middle things, the rest small. Never more than twelve things in the picture. The player always stands out.
- Every giant is remade to the level of the pets: real form, a face with eyes like the pets' (round pupils with light, lids), rounded limbs, the craft visible.
- Eight pictures of the climb and the dive, each beside the old one. A fresh judge (Agent `yard-verifier`, model sonnet, effort high) says for each: clear, beautiful, name of the craft, weakest thing.
  Fix the weakest thing, ask again. Then the lead looks. Only then the next world.

## Rules of the house

`design/lanes/README.md` (one shared tree, commit only your own paths with `tools/commit.py`, no push), `core/client/World/README.md` (recipes), `design/DREAMS.md` (own designs, never copied).
pets-in-game (aaaa0d75) has just changed how the kit reaches the clients (`core/server/Kit.luau`): ask there before you change that file. props (14374921) makes decor, food and toys with the same crafts,
dreams-a (62804a1f) and dreams-b (b6a01cb2) new worlds: tell them when a surface is ready. Glowing things: `Craft.lamp`. Slow commands through `tools/slot.py`. No play in Studio, no upload, no download, no paid
generator. Running note: `yard checkin`.

# Snapshot: pictures of the game without Roblox Studio

```sh
python tools/shot.py selftest_parts                    # core/tests/scenes/selftest_parts.luau
python tools/shot.py ranch/barn --gif                  # systems/ranch/preview/barn.scene.luau
python tools/shot.py ui_gallery --size 568x320         # small phone; also: --scale 2 --strip 3 --out folder --time
```

It prints the path of every PNG and of the strip with all of them (`build/shots/<scene>/`). Open them and look.
`warn:` lines are warnings of the game code, `error:` ends with exit code 1. Two runs draw at a time; a third waits.

## A scene

```lua
return function(s)
	s.Core.Stage.World("moon", 0)                         -- light, sky, dust and music of a world (default: toon)
	local critter = s.Core.Critters.New({ line = "staticat", form = 2 })
	critter:Place(CFrame.new(0, 0, 0))
	s:Avatar(CFrame.new(4, 0, 0))                         -- a grey-box player, 5 studs tall, for scale
	s:Camera(CFrame.lookAt(Vector3.new(6, 4, 8), Vector3.new(0, 2, 0)), 50)
	for index = 1, 6 do
		s:Step(0.1)                                       -- the game runs 0.1 s, in frames of 1/60 s
		s:Shot("walk " .. index)                          -- one picture; the label stands over it in the strip
	end
end
```

`Instance`, `workspace`, `game`, `Enum`, `task` ... work as in a LocalScript. The helper also has:

| | |
|---|---|
| `s.Core.UI / Stage / Critters / World`, `s.kernel` | the real client, started once per scene |
| `s.Content.Worlds`, `s.Packages.Live` | tables and packages, by name |
| `s.gui`, `s.workspace`, `s.size`, `s.player` | PlayerGui, workspace, screen in points, server's player |
| `s:Play({ systems = { "ranch" } }, function(c, h, player) ... end)` | the real server and client of systems: `c` is the ClientHarness, `h` the TestKernel; both also stay as `s.c`, `s.h`. The world is new: take cameras and parts after it |
| `s:Bare()` | an empty world without the game's code, with the engine's own sky |

Quality is 3 and stays there (`s.kernel.Prefs.Quality(1)` shows a weak phone). `s:Camera` sets the camera once; a script of the
game that moves the camera wins at the next `s:Step`.

## What you can trust

Position, size, shape, text layout (real Roblox font files), layering, timing and the colours of the interface come from the
real code. How much darker a material is than its colour was measured in Studio (`design/engine-facts.md` section 8); how
bright the light as a whole is was only judged by eye, so choose Brightness and Ambient in Studio. Only look-alikes:
material textures, soft shadow edges, Atmosphere thickness, bloom, clouds; pictures uploaded to Roblox (a checkerboard),
apart from the pets' bodies, whose files are on this PC. Not drawn: Terrain, voxel light through walls, reflections of
other parts, the top bar and chat. As in the engine: Glass hides see-through things behind it, ViewportFrames have no
shadows and no effects (in white light, `Ambient` 255, a thing in there looks exactly as it is painted), back faces are missing unless `DoubleSided`.

## How it works

`tools/shot.py` runs `scripts/scene.luau` in Lune (mock engine: `scripts/runtime`; what is on screen: `scripts/lib/scene_dump.luau`;
particles and trails: `scene_live.luau`), then `render.mjs` opens headless Chrome on a private port and `viewer/` draws:
`world.js` parts and light, `sky.js`, `materials.js`, `effects.js`, `post.js`, `gui.js` interface. Fonts and built-in
pictures (`rbxasset://`) are read from the Roblox on this PC. `selftest_*` scenes show every feature.
After a font change in the game: `python tools/snapshot/fontmetrics.py`; after new pet meshes: `python tools/snapshot/meshassets.py`.

# Engine facts: how far can a game go with no new uploads? (checked 2026-12-23)

## Summary
- **Far enough to build this way.** Shapes and textures can be made in Luau, frozen ("baked") on the server, then cloned like normal parts. Sound can come from Roblox's public library or from files inside the client.
- **Two hard edges:** a client holds only about 8 live editable meshes, and there are no custom shaders and no live synthesiser. (The third one is gone: baked meshes keep their bones, measured in section 0.)
- **Owner step before any of it works when published:** 13+ and ID-verified owner, plus the "Mesh / Image APIs" switch.
- **Not proven by anyone here:** phone memory and frame time, a published live server, whether built-in files exist on phones.
- **Proven in our own game on this PC:** section 0. Read it before you build anything that shines, hangs in the sky or sizes itself.

Marks: **[D]** official docs or a Roblox staff post. **[C]** community report. **[M]** measured on this PC (Studio 0.747, Windows, 2026-11-18, an upper bound, not a phone). **[F]** seen in this PC's Roblox install today. **[U]** unverified or my own proposal.
Docs are dated 2026-12-22 (creator-docs commit 09adc49c). Already on this PC, copy rather than rewrite: `Documents/six_sides/labs/obstacles/client_editable_budget` and `.../sound_samples_from_code` (cited as LabMesh, LabSound), `.../six_sides/design/research/03-code-only-roblox.md`, `six_sides/packages` (kit).

## 0. What our own game showed in the engine (Studio on this PC, 23 Dec 2026, all [M])
Played twice from the ranch to 2,068 m and home, through four worlds. Everything here was seen or measured, and most of it no headless test can find.

### Light
| Fact | Numbers |
|---|---|
| The light style belongs to the place file | `Lighting.LightingStyle` and `PrioritizeLightingQuality` cannot be written by scripts. A file without the attribute `RBX_LightingTechnologyUnifiedMigration` is migrated when it is opened: `Technology` Future becomes `LightingStyle` Realistic. `default.project.json` carries both. |
| Neon burns | It shines about twice as bright as its colour. One star in gold: 0.8 and 1.0 of the colour = flat lemon (1, 1, 0) with a strong bloom, 0.65 yellow with a soft shine, **0.5 to 0.56 true gold without a shine**, 0.4 brown. Neon is always flat; SmoothPlastic keeps the form, or paint the roundness on it: `Craft.lamp(shape)` (all stars since 23 Dec). `packages/Craft/Glow` dims all things of the kit; hand-made parts use `Glow.colour`. |
| Depth of field smears a painted sky | `FarIntensity` 0.3 turns the whole skybox into a grey blur, because the sky is always the farthest thing. `blurFar` stays 0 in every look. |
| Glass over glass | A see-through thing behind Glass is not drawn: a jar of glass needs a filling of Neon or of an opaque material. |
| The sky washes out matt things | `EnvironmentSpecularScale` mirrors the sky in every material, most in ground seen at a flat angle: lawn painted 74DB4C came out AEEC82, near the camera D7F4A1. 0.35 x (shine of the look)^3 keeps foil and jelly shining and leaves plastic alone (24 Dec, board of painted squares, four hours of the day: `labs/pitch/board.luau`). |
| Sun and shade add up | Both strong = more than white, and every pale colour burns out. What looks at the camera mostly lies in the shade, because the sun stands behind the things: keep the shade, take the sun down to 0.42 of what the look says. All of it in one place: `core/client/Stage/Measure.luau`. Picture of the ranch by day before and after: light 0.78 to 0.61, strength of colour 0.34 to 0.53, nearly white 18 % to 4 %. |
| The air counts from the first metre | `Atmosphere.Density` lies on everything behind the fence already: 0.3 of the painted value, `Offset` 0. |
| A rough surface catches a low sun | The shine of a low sun spreads over a whole hero with `Roughness` 1 and lays a white fog on her. A black `RoughnessMap` (one of 8 x 8 for all) ends it; the glow map then needs `EmissiveStrength` 2.6 by day and 2.4 at night for paint at 0.56. |
| A slow start says nothing about the machine | While the game loads every frame is long. Our own level (`Stage/Quality`) went down to the lowest in those seconds and stayed there for the whole visit: no shadows on a good PC. Frames under a cover do not count now, and soon after the start it tries to go up again. |

- [M] 25 Dec 2026: **a painted sky fades out while the sun is under the horizon** (black behind every night). The sun therefore stands where the moon would, with 0.3 of
  his strength, and the sky stays `Opaque`. Ground of Toon at quality 3, linear: 22 h 0.148 (the engine's own moon 0.092), 6 h 0.278, 18.2 h 0.177 in shade and 0.33 in light, 12 h 0.56.

### Bodies made in the game (the player's figure, 23 Dec, Edit mode)
| Fact | Numbers |
|---|---|
| A baked mesh keeps its bones | Tried with 30, 60, 100 and 200 bones: after `CreateDataModelContentAsync` the part bends with its `Bone` instances, and each clone bends alone. At most 4 bones a vertex. So clothes, hair and wings can be made from numbers on the client and move like uploaded ones. |
| A cloned model stands in its rest pose | `Bone.Transform` is not copied by `Clone` in Roblox (seen in Studio by lane ring, 25 Dec 2026); our mocks copy it, so no spec sees the fault. Write the transforms onto the copy. |
| A picture on Neon does not glow | `MeshPart.TextureContent` on Material Neon is drawn as lit SmoothPlastic; Color and Material count for nothing. Cream 255,248,238 painted at 0.56 comes out 147,162,177 in the shade (Play, client, quality 1 and 21). |
| A surface with a glow map does | `CreateSurfaceAppearanceAsync({ ColorMap = picture, EmissiveMask = white })` and `EmissiveStrength = 3`, paint at 0.56: cream 229,228,225, skin 230,211,195, scarf 232,86,113, trousers 45,48,166: as painted, in shade and sun, at quality 1 too. Strength 4 needs paint at 0.5, 8 needs 0.35. A white picture of 8 x 8, one for all, is enough as mask. |
| What counts under it | `Color` and `EmissiveStrength`, both can be written by scripts at any time. Not the vertex paint: a corner without a place in the picture shows the texel it points at, times 3 (white = a glaring patch). Maps cannot be swapped: write into the live picture (`WritePixelsBuffer`). |
| What it costs | 4 bytes a texel for as long as any clone shows it (1024 = 4 MB, 512 = 1 MB, 256 = 0.25 MB). `core/client/Hero/Live` counts them. |
| A picture on it | A baked picture ignores its own transparency on the part and ignores the part's `Color`; vertex paint multiplies it. See-through hair needs a `SurfaceAppearance`, and its `AlphaMode` can only be written while editing: keep a saved template with `Transparency` in the place and clone it. |

- [M] 25 Dec 2026: **skin and ink hull are one mesh, so a body is either there or not.** With a transparency between 0 and 1 the inner side of the hull is drawn over the skin in
  black rags (trees that faded in, a giant at 0.85). Let things grow, or cut.

### Pictures and relief on things made in the game (23 Dec, Studio 0.751, Edit mode, a ball of 2,000 triangles)
| Fact | Numbers |
|---|---|
| A see-through picture lies over the paint | `ColorMap` with alpha below 1 and `AlphaMode` Overlay (the default): vertex paint and `Part.Color` stay and show through. An opaque one covers both. Without a `ColorMap` only the relief is added. |
| A surface replaces the rest | Under a `SurfaceAppearance` the material and `MeshPart.TextureContent` count for nothing. Metal comes from its own maps and needs `Lighting.EnvironmentSpecularScale` near 1 to mirror the sky. |
| A baked picture as `MeshPart.TextureContent` | Vertex paint and the material (Foil shines, Plaster and Snow keep their grain) stay, `Part.Color` is ignored. Seen at quality levels 1 and 21, smooth far away. A `Decal` on the part shows nothing. |
| Still lifes of six crafts and one clay giant beside our viewer (23 Dec, Edit mode, default Lighting, picture + near coat with relief) | All 43 things baked in 6.4 s, no error; every craft is known at once and carved faces hold from the side and from below. **Clay, foil and paint look better than in our viewer** (real light in prints and creases); clay is browner and darker, so paint terracotta lighter. |
| Read these pictures with care | In the lab the near coat lay on everything, also 60 to 105 studs away: there plush pile turned to salt and pepper. That is the missing mipmap from "Far away" above; the game takes this coat off far things, so it says nothing against the pile. White wool burns out under this light. The pale patches on toon crowns stay without shadows: they are painted, not a fault of light. |
| Quality levels | A painted overlay shows at 1, 5, 10, 14 and 21. Relief (normal maps and a material's own bumps) only at 14 and 21. So paint the light and dark of the relief into the picture. |
| Far away | A live `EditableImage` has **no mipmaps**: fine prints turn into crawling noise from about 80 studs. The same picture baked turns to an even grey. |
| Which way up | With v = world y the first row of the picture is the **lowest**. A normal map with green up in the picture is lit rightly all the same. |
| Memory and time of a live set (colour, relief, shine) | 256: 1.7 MB, 0.7 ms to make. 512: 6.5 MB, 2.4 ms, once 44 ms. Destroy one of its images and every clone turns to glass: keep them as long as the surface. |
| Draw calls | 40 parts of one mesh: 4, with one cloned surface 4, with 40 tints 4, with two surfaces 5. |
| Baked maps in a surface | Work in Studio, not in live games (beta "Mixed Content", 5 Nov 2026, no date from the staff up to 23 Dec). |

### The open world: sizes, streams, bodies (24 Dec; [H] = proven headless by the spec named, [M] = measured in Studio)
| Fact | Numbers |
|---|---|
| A packet over an unreliable remote | The engine drops what is over 1,000 bytes. `ctx.Net:Stream` cuts at 896 bytes between rows, each packet carries its time: 112 rows of 8 bytes in one [H `Stream`]. |
| A hero of any size | One set of meshes at every height from 0.05 to 8 times; clothes, bones, effects and shadow go along [H `HeroSize`]. `hero:Size(k)`, `walker:Size(k)`. |
| A pet of any size | One mesh from 2 to 150 studs, whatever her form [H `CrittersWild`]. |
| What a pet weighs | Full form about 7 MB (up to 2 of mesh, 5.6 of picture), light about 2 MB, computed. 30 pets of ten lines (8 full, 22 light): 107 MB in all [M `labs/openland`]. |
| Bodies at once | 4 / 8 / 12 full and 14 / 22 / 26 light by quality, together at most 50 / 110 / 160 MB: `core/client/Critters/README.md`, "What is loaded when". |
| Joining | 5.3 and 6.8 s from the start of the program to moving; the cover opens then. Goal 10 s [M `labs/play` idle, roam; one player, server on the same PC, so without the road through the net]. |
| What a player is sent | Walking about 0.3 KB/s for himself, 0.5 KB/s in a full server of 20 (Wild.Herd 292 bytes/s, Big 83, Mount 40). The bodies of the pets come once: 2.2 MB in the first 20 s, 4 MB in a minute of roaming (`Bodies.Get`) [M roam; H `scripts/crowd`]. |
| Work of the server | One player: 5 ms a second in Studio, the longest step 97 ms (Big, once). Twenty, headless and without native code: 20 ms a second, of it Wild 12, Tasks 5, Mount 1.2; longest step 55 ms [M, H]. |
| Work of our scripts on the client | About 5 ms a frame with ten pets near on a PC that was busy with other things: Critters.Pose 1.1 to 1.9, Story 1.1, Land.Stream 0.8 to 1.1, Hero.Walk 0.8, Tasks.Shelf 0.5 to 0.7, Hud.Loom 0.4 to 0.6. Budget 4 ms on a phone: open [M]. |
| Lua memory | 817 to 856 MB for server, client and edit together. Budget 40 + 300: far over, see `lune run scripts/heap` [M]. |
| The whole game, bus 2 (24 Dec 19:53Z, one client, quality 3, PC full of other work) | Moving 7.5 to 8.0 s after the start. Pictures a second / 95 of 100 frames under / longest: minute one 44 / 38 ms / 681, ride through four sizes 42 / 41 / 760, fight on the bridge 46 / 37 / 453, building at home 48 / 36 / 534. By size while riding: kitten 24, horse 37, house 55, hill 40 [M `labs/play` minute, ride, fight, home]. |
| Lua memory by side, bus 2 | Client 98 to 155 MB, server 137 to 203 MB, both with garbage; alive on the server after the start 34 MB [M; H `scripts/heap`]. |
| What the client's Lua holds | A built place, 20 s after joining: 45.5 MB that can be seen, 19.1 of it compiled code (1,192 modules, 2.4 bytes of heap for one of stripped source), 26.4 tables and buffers. Roblox lets garbage grow to about as much again, so the tag says 98 to 155: each MB held counts twice [H `scripts/heap -- --walk yes`, M]. |
| Studio is not a phone | Of 6.8 GB in play 5.4 are there in Edit as well. The game itself, client and server together, adds Internal 393, LuaHeap 275, Instances 55, Script 48 MB [M night_1]. `Script` is bytecode: 25 MB for all a client gets. |
| Packed buffers | `EncodingService:CompressBuffer` (zstd, level 1): pictures of bodies, brightness and hue, become a quarter: 40 pictures 6,720 to 1,793 KB. For what is kept and rarely read [D EncodingService, H]. |
| All loaders in one frame | Eight of them had a slice each, 17 ms together. One purse now, 4 ms, 2 while frames are longer than 25 ms, 24 behind the cover: `core/client/Cover`, `Cover.Work` [H `Purse`]. |
| Streaming | Min 64, target 1,024 studs, one value for all devices, no script can set it (`scripts/lib/layout`). No paused frame in flights of 23 s [M `labs/openland`]. |

### Painted skies
| Fact | Numbers |
|---|---|
| Which way round | Looking towards -Z shows Front, -X Right, +X **Left**, +Z Back, none mirrored. **Up and Down show everything 90 degrees further round than the walls**: overhead the top edge of the picture meets the +X wall, underfoot the -X wall. Proven with a sky of compass lines; `core/tests/Skybox.spec` keeps it. |
| Changing it | A new sky is on the screen within 0.1 s, whether the Sky instance is new or the same. Free at run time. |
| Making it | 3.3 to 5.8 s at 3 ms a frame (Painted Forest 9.3 s): paint before the player gets there (`Stage.Ahead`). 3.6 MB each at 512. |
| `CreateDataModelContentAsync` | 16 ms (one frame) for 128 to 512 pixels, 46 ms for 1024. Four faces: 256 = 0.8 MB, 512 = 3.2 MB, 1024 = 17 MB. |
| Sun and moon | `SunTextureContent` is added as light: 24/255 is already white, black is nothing, mirrored. Only for white shining shapes. |
| Haze | Any `Atmosphere.Haze` above 0 covers the painted sky with a hard line at the horizon. Density alone fades far things into the sky: density 0.2 from 260 studs = 12 % at 800, 32 % at 1,800, 55 % at 3,600. |

### Interface
| Fact | Numbers |
|---|---|
| A share of a box without a width is nothing | A TextScaled label of width scale 1 in a frame with `AutomaticSize` X: the frame asks the label, the label takes a share of the frame, both end at 0 and the text shrinks to its smallest size while its outline stays thick. Give the label `AutomaticSize` X and `Size` (0, 1) itself. `c:Problems()` reports such boxes. |
| The first pictures | have a viewport of 1 x 1. |
| A ViewportFrame on a board in the world | is not drawn at all, not even its background, when its `SurfaceGui` lies in the workspace; labels and images beside it are. Put the `SurfaceGui` into PlayerGui with `Adornee` = the part and `ResetOnSpawn` = false, and destroy it together with the part (24 Dec 2026; the flag on the Moon, `systems/world_moon/src/client/Flag.luau`). The picture tool draws both ways. |
| A closed screen | is destroyed, its handlers run after the destruction (`Destroying` is deferred). Setting `Parent = nil` on a destroyed thing is fine, any other parent is an error. |

### What scripts may not write
`Lighting.{LightingStyle, PrioritizeLightingQuality, LightAttenuationMode, ExtendLightRangeTo120}`, every map of a `SurfaceAppearance` (`*MapContent`), `MeshPart.{MeshContent, MeshId, RenderFidelity, CollisionFidelity}`,
the maps of a `Decal` except its colour, `MaterialVariant.{BaseMaterial, TexturePackContent}`, `Terrain.{Decoration, GrassLength, MaterialColors}`, `Workspace.AuthorityMode`. The mock engine refuses them too.
Allowed for normal scripts at run time: `AssetService:CreateSurfaceAppearanceAsync(table)`, `CreateDecalAsync`, `CreateTextureAsync`, `CreateMeshPartAsync`, and `ColorMap` as a string.

### Cost
60 pictures a second with a team of four, the ranch and a flight through four worlds. Our scripts take 0.9 to 1.1 ms a frame; the highest peaks are a flight's course (9.4 ms), a gate (8.7), the plank (8.3), the herd (7.6), the interface (7.2).
Studio with the game: 3.4 GB. Kit: 63 recipes = 170,698 triangles bake in 2.6 s at 12 ms slices.

### Studio itself (for whoever holds the lease)
- `python tools/playable.py play7` builds `build/studio/play7.rbxl` from the last commit. Never build over a file that is open.
- A minimised window draws no 3D picture: captures show the interface on white. `tools/studio_behind.ps1` brings it back behind the other windows.
- `close_place` hangs on the save question: start `tools/studio_prompt.ps1 -StudioPid <pid> -Seconds 45` in the background first. Afterwards the studio has a new id.
- `user_mouse_input` counts y from below the top bar: y of the picture minus 58. The first action needs a position.
- Read the log with `LogService:GetLogHistory()` in `execute_luau`, not with `get_console_output`: it is too long.
- `ServerStorage.QABridge` and `PlayerScripts.QABridge` play the game from outside: stars, pets, screens, worlds, costs.
- [M] 25 Dec 2026: Studio reads a place whose blocks are packed in zstd: 79.8 MB from Rojo (LZ4) are 57.3 MB after `scripts/pack`, in 3 s.
- [M] A film (`video_capture`) begins 1 to 6 s after it is asked for and is lost when the play ends first: a scene waits 6 s before its first moment and stays 10 s after its last.
- [M] One play of the open world with one client takes 8.2 GB; a second client does not fit beside a working day of sessions.

## 1. EditableMesh in a live game
| Question | Answer | Mark, source |
|---|---|---|
| What a published game needs | Toggle "Enable Mesh / Image APIs" (Creator Dashboard > game > Configure > Settings, or Studio security settings). Off = every call fails. | [D] [EditableMesh] |
| Creator verification | Experience owner (or group owner) 13+ and ID-verified. Staff listed this as still required on 2026-09-15. The current class page no longer mentions it, and I found no notice removing it. | [D] [Beta post] 2025-01-16, [Batching] 2026-09-15 |
| Player permission | None for a blank mesh. Permissions apply only when loading an existing asset (owned by or shared with the owner or player). | [D] [EditableMesh] |
| Limits per mesh | 60,000 vertices, 20,000 triangles (a quad counts 2). Over that errors. | [D] [EditableMesh] |
| How many on a client | About 8 meshes made from scratch: each empty one is charged as 20,000 triangles. Measured: the 9th returns nil, empty or full. Server, Studio and plugins are unlimited. | [D] [Batching] staff reply 2026-10-19; [M] LabMesh |
| Budget used up | `CreateEditableMesh` returns nil (no error). Always check. `Destroy()` frees the slot. | [D] [AssetService]; [M] |
| `FixedSize` | Always false for a blank mesh. `CreateEditableMeshAsync(Content.fromObject(mesh))` makes a fixed-size copy (default true): staff advise this to fit more than 8 small meshes. Not tested here. | [D] [AssetService], [Batching] 2026-10-19 |
| Show it | `AssetService:CreateMeshPartAsync(Content.fromObject(mesh), {CollisionFidelity=...})`, then `MeshPart:ApplyMesh` to swap. `MeshPart.MeshContent` cannot be assigned by script. | [D] [AssetService] |
| Many parts, one mesh | Yes: many MeshParts may reference one editable or one baked Content, or clone a template. Ten objects of 13 baked parts drew in 15 calls, the same as one; `Color` tint per copy stayed instanced. | [D] [EditableMesh]; [M] LabMesh |
| Bake to read-only | **Yes, live since 2026-05-18:** `local result, content = AssetService:CreateDataModelContentAsync(Content.fromObject(mesh))`, check `result == Enum.CreateContentResult.Success`, then `mesh:Destroy()`. Outside the editable budget, paged to disk, streamed with LODs. | [D] [Bake] |
| Baked limits | Server-made content capped at 200 MB per server; client-made limited by disk. Content is deleted when no Content property references it: keep templates alive. | [D] [Bake] and staff reply 2026-03-30 |
| Reopen baked content | Docs say `CreateEditableMeshAsync(content)` works. LabMesh saw it fail on the client ("non-forkable Runtime Content"). Do not rely on it. | sources disagree |
| Replication | A live EditableMesh does **not** replicate (still on the staff to-do list). Server-baked content and its MeshParts **do** replicate. Client-baked content stays on that client. | [D] [Bake], [Batching] |
| Normals, UVs | Kept: per-corner normals and UVs are part of the mesh; baked textured meshes rendered. Some automatic normals came out wrong for users; setting them after adding faces fixed it. | [D] [EditableMesh]; [M]; [C] [Bake] |
| Vertex colours | Kept (colour per face corner). Vertex alpha showed only after setting part `Transparency` above 0 (about 0.011). | [C] [Bake] posts 40-41, 2026-03-29 |
| Bones, skinning | A live EditableMesh can have bones and weights, driven by `Bone` instances. Baking **keeps** them (section 0, measured 23 Dec 2026); two users had lost them in May 2026. | [D] [Skinning] 2025-06-13; [M]; old: [C] [Bake] posts 121-123, 2026-05-22 |
| Collision | Box, Default or Hull are cheap. PreciseConvexDecomposition cost 1,182 ms for one mesh. | [M] LabMesh |
| Cost, 2,028 triangles (server, PC) | Fill 2.3 ms with `BatchAdd` (3.3 ms one by one); bake 14 ms; `CreateMeshPartAsync` 16 ms. Bake and part creation each yield about a frame. Slicing 30 meshes + 10 images at 4 ms a frame took 3.2 s. | [M] LabMesh |
| Hitches | About 23 ms spike per bake+part even at 0 triangles; 30 at once far slower than batches of 5. | [C] [Bake] 2026-06-19, 2026-07-17 |
| Client memory once baked | At most 0.18 MB per 2,028-triangle mesh. | [M] LabMesh |
| Batch calls | `BatchAdd` / `BatchSetValues` / `BatchGet*`, live 2026-09-15, "up to 8x faster"; writes are main-thread only. Quads supported since 2026-09-23. | [D] [Batching], [Quads] |

## 2. EditableImage
- Same switch, verification and permission rules as meshes [D] [EditableImage]. Maximum 1024x1024, 4 bytes per pixel, cannot resize [D]. `CreateEditableImage({Size=...})` returns nil when the budget is gone; on this PC that was about 80 MB of pixels (79 images of 512 px) [M].
- Drawing: `WritePixelsBuffer`, `ReadPixelsBuffer`, `DrawCircle`, `DrawRectangle`, `DrawLine`, `DrawImage`, `DrawImageTransformed`, `DrawImageProjected` [D] [EditableImage]. Seven blend modes added 2026-12-03 (Darken, Lighten, Difference, Screen, Overlay, HardLight, SoftLight) [D] [Blend].
- **Only one displayed EditableImage updates per frame**: three animated textures update at a third of the rate each [D].
- Does not replicate. Bake it (same call as meshes) for replication and streaming [D] [Bake].
- Baked client memory: 256 px about 44 KB; 512 px 125-190 KB on 3D surfaces, but **1.35 MB on an ImageLabel** [M].

| Where it can be shown | Live EditableImage | Baked content | Source |
|---|---|---|---|
| ImageLabel.ImageContent | **Yes** [D] | **Yes** [M], costly in memory | [EditableImage], LabMesh |
| Decal / Texture .TextureContent | **Yes** [D] | **Yes** [M] | [AssetService], LabMesh |
| MeshPart.TextureContent | **Yes** [D] | **Yes** [M] | LabMesh |
| Decal colour/normal/roughness/metalness maps | not confirmed | **Yes** in Studio [M]; writable by script [D] | LabMesh |
| SurfaceAppearance colour/normal/roughness/metalness/emissive | **Yes, only via `CreateSurfaceAppearanceAsync`, on the client** (server-made shows checkerboard; up to 12x GPU memory) | **No in live games**: Studio beta "Mixed Content" since 2026-11-05 | [SA runtime], [SA mixed] |
| MaterialVariant | **No** (maps are plugin-only, asset URIs only) [D] | **No** | [MaterialVariant] |
| ParticleEmitter.TextureContent | not confirmed (page says asset URIs) | **Yes** in Studio [M] | LabMesh |
| Beam.TextureContent | not confirmed | **Yes** in Studio [M] | LabMesh |
| Trail.TextureContent | not confirmed | not tested | |
| Sky skybox / sun / moon Content | not confirmed | not tested | |
| ParticleEmitter2D.TextureContent | not confirmed (page says asset URIs) | not tested | [P2D docs] |

## 3. Rendering switches that need no asset
| Switch | What matters | Source |
|---|---|---|
| Lighting.LightingStyle | `Realistic` or `Soft` (flat retro). Script-writable. `Technology` is deprecated. `ShadowSoftness` only in Realistic. | [D] [Lighting] |
| PrioritizeLightingQuality | Chooses whether lighting or view distance drops first on weak devices. | [D] [Lighting] |
| Highlight (outline + fill) | 255 at once per client, extras silently ignored, disabled ones still use a slot; no separate phone number. First costs up to 1 ms GPU on mobile, more if it covers much screen. | [D] [Highlight] |
| ColorCorrection, ColorGrading | Saturation -1 gives black and white. Tonemapper is only `Default` or `Retro`. | [D] [PostFX] |
| Bloom, Blur, DepthOfField, SunRays | Set per client. May not show at low graphics quality: design must survive without them. | [D] [PostFX] |
| Atmosphere, Clouds | Atmosphere now has `StartDistance` (2026-12-09): clear foreground, hazy distance. Clouds: Cover, Density, Color. | [D] [Fog], [Clouds] |
| Materials | Plastic, SmoothPlastic, Neon, Wood(+Planks), Marble, Basalt, Slate, CrackedLava, Concrete, Limestone, Granite, Pavement, Brick, Pebble, Cobblestone, Rock, Sandstone, CorrodedMetal, DiamondPlate, Foil, Metal, Grass, LeafyGrass, Sand, Fabric, Snow, Mud, Ground, Asphalt, Salt, Ice, Glacier, Glass, ForceField, Cardboard, Carpet, CeramicTiles, ClayRoofTiles, RoofShingles, Leather, Plaster, Rubber. | [D] [Material] |
| Built-in material maps | Public Roblox ids usable as tile textures, colour/normal/roughness: Fabric 9920517696 / 9873280412 / 9873282563; Foil 9466552117 / 9424786192 / 9424786620 (metalness 9424786272); Leather 14108670073 / 14108670486 / 14108670748; Plaster 14108671255 / 14108671870 / 14108672378; Cardboard 14108651729 / 14108654002 / 14108654299; Carpet 14108662587 / 14108663154 / 14108663726. Use on Decal/Texture from script not tried. | [D] [Materials] |
| MaterialVariant | Scripts cannot set its maps or base material: author it in the place file. Whether it accepts `rbxasset://` maps: not confirmed. | [D] [MaterialVariant] |
| SurfaceAppearance | Script can change `Color`, `AlphaMode`, `ResampleMode`, emissive strength; cannot swap maps. `ResampleMode = Pixelated` (2026-11-24). | [D] [SurfaceAppearance], [Pixelated] |
| ForceField material | Animated glowing shell; MeshPart texture changes its pattern. No asset needed. | [D] [Material]; pattern detail [U] |
| Glass | No refraction on mobile. Transparent parts, particles, decals, world GUI are often invisible behind Glass. Prefer SmoothPlastic with Transparency for jelly. | [D] [Materials]; [C] [Glass] long-standing |
| Beam, Trail, ParticleEmitter | Flipbooks 2x2/4x4/8x8/custom up to 30 fps (dropped on low memory), Shape, Squash, WindAffectsDrag with GlobalWind, LightEmission. | [D] [Particles] |
| New particle layers | Detail texture, Warp, AlphaErosion (2026-12-04): **Studio beta, not publishable**. | [D] [Detail] |
| ParticleEmitter2D | **Live** (2026-12-09): particles on any GuiObject. | [D] [P2D] |
| UIGradient | Linear, Radial, Conical, Elliptical; tile Clamp/Repeat/Mirror. Live 2026-10-29. | [D] [Gradients] |
| UIShadow | Live 2026-11-05: drop, text, inset (vignettes), knockout, gradient. | [D] [Shadow] |
| Path2D | Stroke only, no fill, 100 control points max. | [D] [Path2D] |
| UIBlur | **Studio beta, not publishable** (2026-12-09). | [D] [Blur] |
| ViewportFrame | No shadows or post effects; Neon and Glass lowest quality; reflections only from a `Sky` child. | [D] [Viewport] |
| Terrain grass | `Terrain.Decoration` + `GrassLength` 0.1-1, moves with GlobalWind, Grass material only. | [D] [Terrain] |

**Shaders, outlines, toon, decals on meshes, instancing (2026):** no custom shader or toon mode was announced, and I found none on the fall roadmap ([Roadmap] 2026-09-18). Outlines = Highlight, or an "inverted hull" second mesh with flipped faces (meshes draw front faces only [D]; the trick itself untested [U]). Projected decals are terrain only, early access ([Terrain EA] 2026-12-02). Instancing is automatic; SLIM now also merges repeated models ([Recap] 2026-12-18). Coat/occlusion material controls are early access, not publishable ([Coat] 2026-12-11).

## 4. Built-in files (`rbxasset://`), seen in the PC player folder [F]
Loading them in a published game is common practice [C]; no policy page; presence on phones **not confirmed**.

| Use | Path |
|---|---|
| Soft glow, ring, puff | `rbxasset://textures/particles/explosion01_implosion_main.dds`, `.../explosion01_shockwave_main.dds`, `.../smoke_main.dds`, `.../explosion01_smoke_main.dds` |
| Star, spark, bubble-like ring | `.../particles/sparkles_main.dds`, `.../forcefield_vortex_main.dds`, `.../fire_main.dds`, `.../SquareParticle.png` (same folder) |
| UI and shapes | `rbxasset://textures/whiteCircle.png`, `smallWhiteCircle.png`, `triangle.png`, `sparkle.png`, `glow.png` (burst), `gradient.png`, `explosion.png`, `shadowblurmask.png` |
| Noise for grain, paper | `rbxasset://textures/noise.dds` (32 px), `rbxasset://sky/bn.dds` (128 px), `rbxasset://sky/cloudDetail.dds` (veins, 256 px) |
| Sky | default `rbxasset://textures/sky/sky512_{bk,dn,ft,lf,rt,up}.tex`, `.../sky/indoor512_*.tex` (dim grey), `rbxasset://sky/moon.jpg`, `rbxasset://sky/sun.jpg` |
| Sounds (11 files) | `rbxasset://sounds/`: `volume_slider.ogg`, `oof.ogg`, `ouch.ogg` (plays as oof), `action_jump.mp3`, `action_jump_land.mp3`, `action_get_up.mp3`, `action_falling.ogg`, `action_footsteps_plastic.mp3`, `action_swim.mp3`, `impact_water.mp3`, `impact_explosion_03.mp3` |
| Fonts | `rbxasset://fonts/families/<Name>.json`: FredokaOne, LuckiestGuy, Bangers, ComicNeueAngular, PatrickHand, IndieFlower, Kalam, PermanentMarker, SpecialElite (typewriter), PressStart2P, Creepster, BuilderSans |
| Meshes (little use) | `rbxasset://avatar/meshes/{torso,leftarm,rightarm,leftleg,rightleg}.mesh`, `rbxasset://avatar/heads/head.mesh` |

## 5. Sound with no uploads
- **No oscillator or synth usable in a live game.** `AudioStreamWriter` (write samples from a buffer) is Studio only, not in Team Create [D] [Writer]; `AudioRecorder` "not available yet" [D]; both raised "not enabled" [M] LabSound.
- Live effects: Fader, PitchShifter, Filter, Equalizer, Echo, Reverb, Chorus, Flanger, Distortion, Compressor, Limiter, Gate, Tremolo; `AudioPlayer.PlaybackSpeed` changes pitch [D] [Audio].
- Pitched voice without assets: a one-cycle loop of `volume_slider.ogg`, within 1.2 cents over two octaves; `Play(atTime)` gives exact timing; ten effects built from client files. No ear has judged them [M] LabSound.
- `AudioTextToSpeech` is live (300 characters, pitch -12..+12, 4 requests/s per client) [D] [TTS].

**Public audio every game may use.** Creator Store > Audio (Studio Toolbox): more than 100,000 licensed effects and tracks [D] [Audio assets]. Partners include APM, Pro Sound Effects, Monstercat (2022 [Audio privacy]), DistroKid ([DistroKid] 2024-2025), Too Lost (2026-07-27 [TooLost]), Epidemic Sound and Symphonic (2026-12-02 [Songs]). Community effects under 10 s that are distributed on the Store are usable by anyone ([SFX] 2024-05-23). Other uploads are private until the owner grants the game.
**Licence** [D] [Terms] 7.1, updated 2026-12-08: non-exclusive, revocable at any time, use only on Roblox, at most 250 distinct licensed tracks in a game, no jukebox or music-library product, no export. Gameplay videos with APM music are allowed ([Video] 2023).

**Ids published by Roblox (user 1).** Name, creator and rounded length read today from the [Toolbox API] (it listed 300 such assets). Store page: `https://create.roblox.com/store/asset/<id>`. Sure of name and creator: high. That they play in our game: very likely, not play-tested. That they sound right: nobody has listened.

| Use | Id and Roblox's name |
|---|---|
| Click, select | 15675059323 UI_Bright_Click; 15675032796 UI_Small_Click; 17208396156 GUI Select; 17208339919 GUI Hover 01; 16480568821 Pinball Bumper_Soft_Click_01 |
| Pop, bubble | 15675055424 UI_Cute_Pop; 17208204604 GUI Bubble |
| Whoosh, swipe | 15675024286 / 15675028888 / 15674975792 / 15675012262 UI_Whoosh_01-04; 12222200 swoosh.wav; 15675046931 UI_Sweep; 17208405682 GUI Swipe; 15675037413 UI_Paper_Swipe |
| Chime, reward | 17208361335 GUI Notification High; 17208319162 GUI Pickup; 17208380755 GUI Purchase; 10066947742 RBLX UI Purchase; 127645268874265 CoinTransfer_01; 15675043410 UI_Tonal_Stinger; 12222253 victory.wav; 15675016548 UI_Piano_Hello |
| Bell | 16480570986 / 16480570779 Pinball Bumper_Low_Bells_02 / 03 |
| Bounce, boing, hit | 12222124 Short spring sound.wav; 12221984 collide.wav; 12222046 hit.wav; 12221944 bass.wav |
| Splash, splat, snap, break | 12222054 Kerplunk.wav; 12222152 splat.wav; 12222140 snap.wav; 12222005 glassbreak.wav; 9120510269 Water Drip |
| Launch, flight, blast | 12222103 Rubber band sling shot.wav; 12222065 Launching rocket.wav; 12222095 Rocket whoosh 01.wav (6 s); 3149249837 Cannon_Explode |
| No, goodbye, whistle | 17208353912 GUI Negative; 15675081158 UI_Cute_Goodbye; 15675062723 UI_Whistle_Low |

**Gaps (drum, kick, clap, thud, sparkle, crack)** have nothing obvious under user 1. From the licensed partner account "ProSoundEffects" (user 7462895450), same confidence: clap 9114771792; punchy kick 9113572552, 9113484620; drum 9125514525 (tom), 9114190253; thud 9113480915, 9113518281; splash 9125703162, 9120585252; sparkle 9126073001; chime 9116394545; crack 9120826936; bounce 9113262444; pop 9112872239.

## 6. Camera, haptics, animation, movement (launch, steered flight, dive)
| Topic | State at 2026-12-23 | Source |
|---|---|---|
| Camera | Scriptable camera, `FieldOfView`, `SetRoll` for banking; no motion blur found. Orthographic is Studio beta, not publishable. | [D] [Camera], [Ortho] 2026-10-30 |
| Haptics | `HapticEffect`: UIHover, UIClick, UINotification, GameplayExplosion, GameplayCollision, Custom (`SetWaveformKeys`); phones and gamepads. | [D] [Haptics] |
| Tilt to steer | Motion sensors in the Input Action System: early access only. | [D] [Motion] 2026-12-08 |
| Procedural animation | Layer offsets on `AnimationConstraint.Transform` (or your own `Motor6D.Transform`) inside `RunService:BindToSimulation`; needs `Workspace.UseFixedSimulation`. | [D] [Procedural] |
| Avatar joints | From **2027-02-18** every R15 game uses AnimationConstraint joints; own Motor6Ds stay. Write rigs for this now. | [D] [AJU] 2026-12-01 |
| Flight physics | Dependable today: client-owned character with `LinearVelocity` + `AlignOrientation`, or `ControllerManager`/`AirController`. Server Authority (live 2026-07-09) if launches must be cheat-proof. | [D] [AirController], [Authority]; choice [U] |
| Character Controller Library | Beta; docs show Dive and Glide abilities, but custom abilities in published games need a granted access request (2026-09-23). High-Fidelity Motion is Studio beta. Do not build on either yet. | [D] [CCL], [HiFi] 2026-12-08 |
| Spawn Effects | On by default since 2026-12-09; turn off in Avatar settings if they break a world's style. | [D] [Spawn] |

## 7. Nine styles: proposed recipes [U: none judged by eye]
| World | No-upload recipe | Main risk |
|---|---|---|
| Cartoon ink | Flat SmoothPlastic, LightingStyle Soft, Highlight outline or inverted hull, strong ColorCorrection | hull doubles triangles |
| Clear jelly | Baked rounded meshes, SmoothPlastic with Transparency, inner core, Highlight rim, squash by scaling | transparency sorting; not Glass |
| Clay with thumbprints | Thumbprints as real vertex dents, stop-motion at 12 poses/s, Plaster maps | normal-map look on rounded mesh untested |
| Felt and stitches | Fabric material or its normal map; stitches as small baked geometry | fuzz edge is flat |
| Mirror foil | Foil/Metal, baked or built-in metalness maps, bright custom Sky | reflects sky, not a true mirror |
| Wet paint | Low-roughness map, drips as geometry, splats drawn into EditableImage | coat layer not shippable yet |
| Black-and-white film | Saturation -1, grain and scratches on UI, elliptical vignette, SpecialElite font | cheapest; do first as a test |
| Fur | Baked tufts in one mesh, or a few alpha shells | heaviest on phones; prototype early |
| Moon dust | Sand/Slate, smoke particles, moon.jpg, black sky, low gravity | few risks |

## 8. Measured in our own lab (Studio 0.75x, Windows, unpublished place, 2026-12-23)
- **Painted light and ink work in one baked mesh**: vertex colours multiply with `Part.Color`; a shell with flipped faces and normals, coloured black,
  draws as an outline around the same mesh (single-sided drawing); clones of the baked part keep both. Mesh of 1,000 triangles: fill 1.7 ms, bake
  12.6 ms, `CreateMeshPartAsync` 17.2 ms. `Result = Enum.CreateContentResult.Success`, the content is `Opaque`.
- A hard edge between light and shade needs **vertices along that edge** (cut the triangles there): painted on the corners of whole triangles it comes out as a blurred staircase.
- No ink shell on transparent things: it shows through as a grey veil.
- **What a material does to a light pink**: as painted: SmoothPlastic, Plastic, Ice (glossy), Neon (much brighter, burns out), Glass (bright rim), CeramicTiles, Brick.
  Slightly darker and good to use: Snow (soft, bumpy), Sand, Salt, Limestone, Plaster (chalky), Leather, Wood, Foil (crumpled, mirrors the sky), Glacier (swirls).
  Clearly darker and greyer: Carpet (looks like felt), Marble, Concrete, Rubber, Metal, Cardboard, Slate, Sandstone. **Much too dark for bright colours: Fabric**, Granite,
  Rock, Basalt, Mud, Ground, Grass, LeafyGrass, Asphalt. CorrodedMetal ignores the colour. So: plush = Carpet with very light colours or Snow; clay = Plaster or Leather;
  fluff = Snow; moon = Sand, Salt or Limestone; foil = Foil; toon, painted, film, jelly = SmoothPlastic.
- **Ground drawn as a live mesh** (25 Dec, five materials at one spot by night, `previews/film/studio_night_1/matt_*.jpg`): SmoothPlastic mirrors a low sun and every lamp in a
  veil over the whole lawn, also with next to no `EnvironmentSpecularScale`. Rubber is as flat and matt, 0.84 of the paint as one sees it; Plaster has the grain of felt or a rough wall
  (0.88), Snow waves, Cardboard ribs and is far too dark (0.6). A mesh without texture coordinates shows the grain all the same.
- `Lighting.LightingStyle` can be set by script. `Realistic` with `GlobalShadows` gives soft contact shadows on the ground (`ShadowSoftness` 0.3 looks right), `Soft` gives none.
  Rule: Realistic for quality 2 and 3, Soft for quality 1.
- Uploaded pet bodies of the old game load in an unpublished place (`HasSkinnedMesh` true).
- All 55 public sound ids of section 5 and the 10 built-in files load (`IsLoaded`, 0.5 s for all). Nobody has listened to them.
- Classes that exist for scripts here: UIShadow, ParticleEmitter2D, ColorGradingEffect, HapticEffect, AudioPlayer, AudioFader, AudioFilter, AudioPitchShifter, Wire, AudioDeviceOutput, Path2D,
  UIDragDetector, UIBlur (creates here, but is Studio beta), AudioTextToSpeech, CanvasGroup, AnimationConstraint; `Atmosphere.StartDistance`.
- `UIGradient.Type` is `Enum.GradientType` (Linear, Radial, Elliptical, Conical), `UIGradient.TileMode` is `Enum.GradientTileMode` (Clamp, Repeat, Mirror), `UIGradient.Scale`
  stretches it. Not on ScrollingFrame and TextBox; at most 6 colours; animate Offset and Rotation, never Color or Transparency (slow).

## Could not confirm
- Phone memory budgets, frame time, mobile hitch size; anything on a published live server (only Studio measurements exist).
- That ID verification is still enforced today (latest staff statement 2026-09-15).
- Whether bones of a server bake move on a client that joined later (in Studio's Edit mode they do for the maker).
- EditableImage on Trail, Sky, ParticleEmitter2D; live (unbaked) editable on ParticleEmitter and Beam.
- `rbxasset://` files on phones and in published games; `CreateEditableImageAsync` on them.
- Test first, in a private published place on a cheap phone: bake a 40-item kit, late join, sounds, textures, frame time.

## Sources (date = posted or read)
Docs, read 2026-12-23 (repo commit 2026-12-22):
[EditableMesh]: https://create.roblox.com/docs/reference/engine/classes/EditableMesh
[EditableImage]: https://create.roblox.com/docs/reference/engine/classes/EditableImage
[AssetService]: https://create.roblox.com/docs/reference/engine/classes/AssetService
[SurfaceAppearance]: https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance
[MaterialVariant]: https://create.roblox.com/docs/reference/engine/classes/MaterialVariant
[Material]: https://create.roblox.com/docs/reference/engine/enums/Material
[Materials]: https://create.roblox.com/docs/parts/materials
[Terrain]: https://create.roblox.com/docs/parts/terrain
[Lighting]: https://create.roblox.com/docs/environment/lighting
[Clouds]: https://create.roblox.com/docs/environment/clouds
[PostFX]: https://create.roblox.com/docs/environment/post-processing-effects
[Highlight]: https://create.roblox.com/docs/effects/highlighting
[Particles]: https://create.roblox.com/docs/effects/particle-emitters
[P2D docs]: https://create.roblox.com/docs/ui/2D-particle-emitters
[Path2D]: https://create.roblox.com/docs/ui/2D-paths
[Viewport]: https://create.roblox.com/docs/ui/viewport-frames
[Writer]: https://create.roblox.com/docs/reference/engine/classes/AudioStreamWriter
[TTS]: https://create.roblox.com/docs/reference/engine/classes/AudioTextToSpeech
[Audio]: https://create.roblox.com/docs/audio/objects
[Audio assets]: https://create.roblox.com/docs/audio/assets
[Camera]: https://create.roblox.com/docs/reference/engine/classes/Camera
[Haptics]: https://create.roblox.com/docs/reference/engine/classes/HapticEffect
[Procedural]: https://create.roblox.com/docs/animation/procedural-animation
[AirController]: https://create.roblox.com/docs/reference/engine/classes/AirController
[CCL]: https://devforum.roblox.com/t/4863739 (2026-09-10, updated 2026-12-10)
DevForum (staff unless marked [C]):
[Beta post]: https://devforum.roblox.com/t/3267293 (2024-11-20, updated 2025-01-16)
[Bake]: https://devforum.roblox.com/t/4541898 (2026-03-27, live 2026-05-18)
[Batching]: https://devforum.roblox.com/t/4779401 (2026-08-06; budget reply 2026-10-19)
[Quads]: https://devforum.roblox.com/t/4890142 (2026-09-23)
[Skinning]: https://devforum.roblox.com/t/3731147 (2025-06-13)
[Blend]: https://devforum.roblox.com/t/5014489 (2026-12-03)
[SA runtime]: https://devforum.roblox.com/t/3866947 (2025-08-07, live 2026-01-26)
[SA mixed]: https://devforum.roblox.com/t/4977713 (2026-11-05)
[Fog]: https://devforum.roblox.com/t/5025106 (2026-12-09)
[Pixelated]: https://devforum.roblox.com/t/5003488 (2026-11-24)
[Detail]: https://devforum.roblox.com/t/5016333 (2026-12-04)
[P2D]: https://devforum.roblox.com/t/4996850 (2026-11-19, live 2026-12-09)
[Gradients]: https://devforum.roblox.com/t/4846594 (2026-09-02, live 2026-10-29)
[Shadow]: https://devforum.roblox.com/t/4934553 (2026-10-14, live 2026-11-05)
[Blur]: https://devforum.roblox.com/t/5025072 (2026-12-09)
[Coat]: https://devforum.roblox.com/t/5027583 (2026-12-11)
[Terrain EA]: https://devforum.roblox.com/t/5012799 (2026-12-02)
[Recap]: https://devforum.roblox.com/t/5038569 (2026-12-18)
[Roadmap]: https://devforum.roblox.com/t/4880208 (2026-09-18)
[Glass]: https://devforum.roblox.com/t/259336 (community, old)
[Audio privacy]: https://devforum.roblox.com/t/1701697 (2022-03-09)
[SFX]: https://devforum.roblox.com/t/2980704 (2024-05-23)
[DistroKid]: https://devforum.roblox.com/t/3164792 (2024-09-19, updated 2025-02-13)
[TooLost]: https://devforum.roblox.com/t/4760221 (2026-07-27)
[Songs]: https://devforum.roblox.com/t/5012645 (2026-12-02)
[Ortho]: https://devforum.roblox.com/t/4966772 (2026-10-30)
[Motion]: https://devforum.roblox.com/t/5023613 (2026-12-08)
[AJU]: https://devforum.roblox.com/t/5011479 (2026-12-01)
[Authority]: https://devforum.roblox.com/t/4727993 (2026-07-09)
[HiFi]: https://devforum.roblox.com/t/5023799 (2026-12-08)
[Spawn]: https://devforum.roblox.com/t/5022561 (2026-12-08)
Other:
[Terms]: https://en.help.roblox.com/hc/en-us/articles/115004647846 (2026-12-08)
[Video]: https://en.help.roblox.com/hc/en-us/articles/360038525351 (2023-06-19)
[Toolbox API]: https://apis.roblox.com/toolbox-service/v2/assets:search?searchCategoryType=Audio&userId=1 (read 2026-12-23)

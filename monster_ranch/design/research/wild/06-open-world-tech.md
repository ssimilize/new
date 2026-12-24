# Open world on Roblox, end of 2026: how large, how alive, built how (read 24 December 2026)

## Summary (short answer)
- **One place, 4,096 x 4,096 studs, ground made of smooth terrain written from a seed, wild creatures that exist on the server only as numbers in a buffer and are drawn by each client, 20 players a server.** Raids and later continents go to their own places.
- How sure: **high** on the creature method and on "SLIM does not help code-made art"; **medium** on terrain over mesh tiles; **low** on every phone number (memory, frame time, animated bodies, mount speed). Nobody has measured those for us and no official figure exists.
- The one thing that changes the plan most: **SLIM, Roblox's new distant level of detail, does not work for models generated at run time.** We must draw our own far view.

Marks: **[O]** official (Roblox docs, staff post, newsroom, or public Roblox API). **[M: who, when]** measured by somebody. **[R: who, when]** reported, not a controlled measurement. **[I]** my inference or proposal.
Already covered, not repeated: `yard docs` report 04 (memory and limits, 18 Nov 2026) and `design/engine-facts.md` (EditableMesh / Image, 23 Dec 2026).

## 0. Recommended numbers
| Decision | Recommendation | Number that carries it |
|---|---|---|
| World size | 4,096 x 4,096 studs playable; ceiling 6,144 after the phone test | 16.8 M voxels at 64 studs thick [I], under the 25 M cells Creatures of Sonaria ships with [O]. 256 s to cross at 16 studs/s [I] |
| Places | 1 overworld + 1 raid place (reserved servers); add a place per later continent | 100 MB per place file [O]; no seamless teleport exists that I found |
| Players a server | 20 in the overworld, up to 30 in the raid place | median of 13 successful games is 20 (section 7) [O] |
| Wild creatures a server | 600 live, ceiling 1,000, spawned around players | 1,000 data creatures = 0.23 ms a tick on this PC [M: this research, 24 Dec] |
| Creatures a screen (2 GB phone) | 8 full (6-10k triangles) + 22 light (about 1k or less); hide the rest | about 100k of a 300k low-end triangle budget [I, report 04] |
| Ground | Smooth terrain, server-written, at least 16 voxels (64 studs) thick | 62 custom materials, scriptable slots [O] |
| Bases | 24 claim sites; a base appears when its owner is on the server; 300 pieces each | 9 bytes a piece = 2.7 KB of a 4 MB key [I / O] |

## 1. Instance streaming
- `StreamingEnabled` is on by default. Recommended: MinRadius **64**, TargetRadius **1024**, `StreamOutBehavior = Opportunistic`, `StreamingIntegrityMode = PauseOutsideLoadedArea`, `ModelStreamingBehavior = Improved`. All are **not scriptable**: one value for every device, set in the place. [O, docs, streaming]
- `ModelStreamingMode`: Nonatomic (default), Atomic, Persistent (never leaves), PersistentPerPlayer (for chosen players). Docs: keep persistent ones very rare. [O]
- **Instances created by client scripts never stream out** (unless parented under a server instance). Our client-drawn creatures and client-built scenery must be culled by our own code. [O]
- Predictive streaming: opt-in, pre-loads spawn points and places just left; skipped on weak devices. [O] A bug with its automatic foci made it stream far too much and crash low-memory devices; staff disabled it for all games on 6 April 2026. [O, staff, devforum 4556742]
- Frustum streaming (`Player.FrustumStreaming`, set by the server): streams along the camera, meant for speed and scopes. **Switches itself off on low graphics quality or low frame rate**, so it does not help the 2 GB phone. [O]
- **SLIM** (cloud-made distant stand-ins): models must exist at **edit time**, be anchored and static, have no Humanoid and no animation; needs Team Create and a published place. "Models generated at runtime" are excluded. [O, docs, streaming/slim] So none of our code-made world gets it, unless meshes are published as assets and placed in Studio (the recap of 18 Dec says `CreateAssetAsync` is now full release and handles editables [O]; that is an upload, so the owner decides).
  - Roblox's demo, streaming plus SLIM: 159,745 to 92,536 client instances, 20 M to 3.35 M triangles, 2,402 to 1,454 draw calls. [O, newsroom, Dec 2025]
  - Status: docs show it as usable with published example games; a staff post had it as client beta (Oct 2025 to Feb 2026) and a Sept 2026 reply says "SLIM V2" is not fully released. **Sources are unclear on live status.**
- Texture streaming (rolled out from March 2026) does **not** cover EditableImage. [O, report 04] Our baked pictures are our own memory to manage.
- Occlusion culling is live on all platforms including Android (27 Jan 2025); terrain support added June 2025; avatars were still being worked on. No memory benefit is claimed. [O, devforum 3300953]
- Mesh streaming / improved LoDs: opt-in (`MeshStreamingAndImprovedLods`), announced to become default about July 2026; I could not confirm that it did. Whether it applies to baked runtime content is unknown.
- **Memory on 2 GB:** no official budget. About 800 MB usable is a single developer report [R, devforum 3305729, 2025]; report 04 proposes a 600 MB target. Roblox says about 60 % of Android players have 2-4 GB. [O, report 04]
- How popular games use it: Creatures of Sonaria hit memory limits, cut its terrain from **99 M to about 25 M cells** and streams it [O, newsroom, July 2026]. 99 Nights in the Forest keeps "part, vertices, and instance counts low across our large map" for phones, no figures [O, creator spotlight, 31 Oct 2025].

## 2. Ground: smooth terrain or mesh tiles
### Terrain facts
- Voxel 4 studs. `WriteVoxels` / `WriteVoxelChannels` take at most **4,194,304 voxels a call**, resolution 4. Editable range is plus or minus 128,000 studs. [O, class reference, read 24 Dec]
- Writes are not marked safe for parallel Luau (compute in Actors, write in serial). [O tags; R: developer threads]
- **Custom terrain materials: full launch 22 October 2026.** 62 editable slots; `SetMaterialSlot(slot, base, variantName, colour)` works from scripts, so colours per biome need no upload. Custom textures need a MaterialVariant with texture assets. [O]
- Expanded Terrain (a place switch, not scriptable): terrain leaves the place file size and becomes its own asset with a 250 MB limit; "90 % less CPU memory overhead, 45 % lower meshing latency" in one benchmark of unstated size. [O, devforum 4950620] **The client speed-ups were rolled back after launch and are due early January 2027** (update of 15 Dec). [O, staff]
- The only MB figure with a before and after: CPU memory overhead **352 MB to 35 MB**, meshing 30.6 to 16.6 ms, place 23 MB to 430 KB; size of the test world and device not given. [O, early access post, June 2026] Staff claim 40-60 % less client memory.
- **Thin terrain (under 16 voxels) can vanish on clients with streaming and a small radius**; making it thinner saves little or nothing with Expanded Terrain. [O, docs] Author the ground thick.
- Signed distance field terrain (smoother shapes) is early access, not publishable. [O, Sept-Dec 2026]
- Animated grass: `Decoration` + `GrassLength`, Grass material only, set in Studio. [O, engine-facts]
- Client-written terrain stays on that client (terrain regions do not replicate [O]). How it behaves beside server streaming is **not documented** and I found no test. Do not build the world client-side.
- **Not found:** WriteVoxels / FillBlock milliseconds on server or phone; terrain MB per area on a phone.

### Mesh tiles (the alternative)
- Server-baked content replicates and streams, but **server-made baked content is capped at 200 MB a server** [O, engine-facts]. A baked 2,028-triangle mesh cost at most 0.18 MB [M: this PC, engine-facts]. 4,096 world in 128-stud tiles = 1,024 tiles, up to about 184 MB; 8,192 world = about 737 MB, over the cap. [I, using client memory as a stand-in for content size]
- Unique tiles give no SLIM and no far view; a bake and part cost about 30 ms on PC and hitch about 23 ms each [M: this PC; R: devforum, June-July 2026].
- **Verdict [I]:** terrain for the ground (engine streaming, collision, far rendering, grass, no editable budget); baked meshes only as a **reused kit** (rocks, trees, ruins; same mesh many times is one draw call).
- How to make it [I]: generate once from the seed in Studio (plugin or command script) and save into the place, rather than writing 16.8 M voxels at every server start. Rojo cannot author terrain (report 03), so this is a build step outside `rojo build`.

### Far view [I]
The docs say distant terrain can stay visible when not streamed ("when configured") [O]; I did not confirm how good it looks on a weak phone. Fallback that we control: a client-held, very coarse world shell from the same height function (64 tiles of 512 studs, about 1-2k triangles each). Test the engine's version first.

## 3. Creatures
### Server
- Roblox's advice: no Humanoid for NPCs, play animation on the client, custom movement. [O, performance docs]
- Own probe, `lune` on this PC, data only (wander with noise, spatial hash, one snapshot buffer per player within 256 studs, 8 bytes a creature, 10 Hz, 30 players) [M: this research, 24 Dec 2026]:

| Creatures | Near each player | Server ms a tick | KB/s a player |
|---|---|---|---|
| 300 | 16 | 0.11 | 1.2 |
| 1,000 | 52 | 0.24 | 4.1 |
| 3,000 | 148 | 0.56 | 11.6 |

  It leaves out ground height, collision, fighting and engine send cost, and a Roblox server core is slower than this PC. Treat as "simulation is not the limit", not as a budget.
- `UnreliableRemoteEvent`: 1,000 bytes a packet [O, report 04]. So about 120 creatures a packet at 8 bytes. [I]
- Others: 500 humanoids by engine replication about 160 KB/s against a throttle near 50 KB/s; custom buffers far lower [R: Downrest, devforum 4202236, Dec 2025]. 10,000 NPCs at 55-60 fps on an iPhone 8 Plus, receive 100-120 KB/s; a later 500-NPC version about 15 KB/s; fps fell when all were in view; triangle count not given [R: Vantoanvh, devforum 3660293, May 2025 to Jan 2026]. 400 animated NPCs with AnimationControllers, 40-50 fps, device not given; half speed at 1,000 [R: TheLegendaryDragon99, devforum 4780557, Aug 2026].
- **Server authority** (live July 2026, improved 16 Dec): needs streaming; it predicts physics assemblies and rolls back [O]. Not needed for data creatures. With `NextGenerationReplication` physics replication goes 15 to 60 Hz, up to 4x bandwidth [O, devforum 5035614]. A developer saw rollbacks of 15-31 ms with 30 NPCs under client load [R, devforum 4949968].

### Client
- **No trustworthy count of animated skinned creatures on a weak phone exists.** Reports range from "any number of skinned NPCs hurts my phone" (2023) to thousands with custom systems.
- Skinned MeshParts in a Model without a Humanoid are grouped in spatial clusters that are rebuilt when they move [O, performance docs]; SLIM excludes NPCs [O].
- Method [I]: nearest 8 at full mesh and full animation; next 22 light copies posed at 10-15 Hz, shadows off; beyond about 200 studs none (or a billboard); pool models per species; bake species on demand and keep a small cache.

## 4. One place or several
- One big place wins when players meet by walking and the content streams. Several win for: instanced fights, a place file near 100 MB, a different streaming setup, or a different player cap (all streaming settings are per place). [I]
- `TeleportAsync` from the server; reserved server with `TeleportOptions.ReservedServerId`; same experience only; can fail after the call succeeds (`TeleportInitFailed`); custom loading screen allowed; testable in Studio since November 2026. [O, docs, teleport]
- **Teleport time on phones: no measured figure found.** No engine feature for seamless travel between places found; the usual cover is a gate or flight animation as the loading screen (scripts in it do not run). [O / I]
- A report of 2026: low-end devices crashing after teleports between dense areas inside one place, tied to the predictive-streaming bug above. [R, devforum 4556742]
- MemoryStore is small at low player counts: **64 KB + 1.2 KB a user**, requests 1,000 + 120 a user a minute, for the whole game [O, docs]. At 100 users: 184 KB. Fine for party and raid tickets, not for a shared world.

## 5. Raids, mounts, speed
- 8 to 30 players: boss and minions as data, server decides damage, clients draw. The load on the phone is avatars plus everyone's creatures, so draw allies' creatures light and cap effects. SLIM avatars (opt-in, `EnableSLIMAvatars`) render far or heavy avatars cheaply; not for custom proportions. [O / I]
- **No published safe speed** for streaming. A Driving Empire bug (26 May 2026): players drove off the loaded world when `RequestStreamAroundAsync` and several replication foci were used together; mitigated by a flag the next day, proper fix then still open. [O, staff replies, devforum 4654501]
- Arithmetic [I]: at 80 studs/s the 64-stud guaranteed ring is crossed in 0.8 s, 256 studs in 3.2 s. Start flying mounts at **60-80 studs/s**, fly high over a far view that is already on the client, land only where the ground has arrived, and add one replication focus ahead only if the test shows gaps (each focus costs server work and client memory [O]).

## 6. Player bases
- Patterns [I]: (a) fixed plots per server, the usual tycoon or garden layout; (b) instanced base behind a door or teleport; (c) claim sites in the shared world, filled when the owner joins and cleared when they leave. Recommend (c), with more sites than players (24 for 20).
- Save: a versioned buffer of records `{piece id u16, x y z i16, rotation u8}` = 9 bytes; 1,000 pieces = 9 KB (about 12 KB if base64). Key limit **4,194,304 characters**, write 4 MB a minute a key; experience storage **500 MB + 1 MB a lifetime user**, measured compressed. [O, DataStore limits, read 24 Dec; size arithmetic I]
- Parts: cap 300 pieces a base; 20 bases = 6,000 instances of a reused kit against a 40,000 low-end instance budget [I, report 04]. Server-created Atomic model per base so it streams; no SLIM (run-time built); mark only the sign or beacon as always visible.

## 7. Successful open-world games
Server size read from `games.roblox.com/v1/games` on 24 December 2026 [O, public API]; "playing" is the count at that moment.

| Game | Players a server | Playing | World size / parts |
|---|---|---|---|
| Blox Fruits | 12 | 1,853,000 | not published |
| Adopt Me! | 35 | 258,000 | not published |
| 99 Nights in the Forest | 25 | 238,000 | no figures; "kept low" [O, 2025]. Fan estimate 2.3 km2 [R] |
| Fisch | 20 | 218,000 | not published |
| Pet Simulator 99 | 10 | 68,000 | not published (zones) |
| Driving Empire | 22 | 56,000 | large map, used 3 hand LODs before SLIM [R: press on RDC] |
| Grow a Garden | 4 | 55,000 | plots, not an open world |
| Dead Rails | 16 | 29,000 | not published |
| Creatures of Sonaria | 75 | 21,000 | terrain 99 M to about 25 M cells [O, July 2026] |
| Bloxburg | 12 | 10,000 | not published |
| Jailbreak | 30 | 11,000 | 19,000-20,000 parts counted by one developer [R: BloodSpring, 18 Mar 2021, old]; size not confirmed |
| Dragon Adventures | 20 | 6,500 | not published |
| The Wild West | 30 | 700 | not published |

**I did not find current, published size AND part count for any of them.** The brief's item 7 is only partly answered: server sizes are solid, the rest is missing.

## 8. Three biggest risks and the smallest test for each (all on a real 2 GB Android, published private place)
1. **Creatures drawn by code are too heavy.** Test: one flat place, spawn 10, 20, 40 animated rigs of 10k and 1k triangles; read fps, `Stats:GetTotalMemoryUsageMb()`, bake hitches. Pass: 30 fps and under 600 MB with 8 full + 22 light.
2. **The world does not fit or load.** Test: 4,096 x 4,096 x 64 terrain from a noise seed, saved in the place; read join time, memory after a 10-minute walk, crashes, far view. Pass: under 700 MB, no crash, flat memory.
3. **A flying mount outruns streaming.** Test: scripted straight flight at 60, 100, 160 studs/s over that terrain; count `GameplayPaused` and frames where a downward ray finds no ground. Pass: none at the shipping speed.

## 9. Not found or not confirmed
- Animated-creature count, terrain memory per area and frame time on a 2 GB phone.
- WriteVoxels / FillBlock speed on server or client; client-written terrain under streaming.
- Teleport duration on phones; any seamless cross-place feature.
- A safe mount speed from anyone.
- Map size and part counts of current top games.
- Live status of SLIM and of default mesh streaming.
- Whether Expanded Terrain's client gains are back (due early January 2027).

## Sources (date = posted, or read on 2026-12-24)
- Streaming: https://create.roblox.com/docs/workspace/streaming ; source files https://github.com/Roblox/creator-docs/tree/main/content/en-us/workspace/streaming (index, slim, techniques, frustum; read 24 Dec)
- SLIM demo numbers: https://about.roblox.com/newsroom/2025/12/introducing-roblox-slim-scalable-lightweight-interactive-models (Dec 2025); beta thread https://devforum.roblox.com/t/4034709 (Oct 2025 on)
- Weekly recap 14-18 Dec 2026: https://devforum.roblox.com/t/5038569
- Predictive streaming bug: https://devforum.roblox.com/t/4556742 (3-6 Apr 2026). Streaming speed bug: https://devforum.roblox.com/t/4654501 (26-27 May 2026). Occlusion culling: https://devforum.roblox.com/t/3300953
- Terrain: https://create.roblox.com/docs/reference/engine/classes/Terrain ; https://create.roblox.com/docs/parts/terrain ; https://create.roblox.com/docs/parts/custom-terrain-materials ; full launch https://devforum.roblox.com/t/4950620 (22 Oct, updated 15 Dec 2026); early access https://devforum.roblox.com/t/4703282 (25 Jun 2026)
- Performance advice: https://create.roblox.com/docs/performance-optimization/improve
- NPCs: https://devforum.roblox.com/t/3660293 ; https://devforum.roblox.com/t/4202236 ; https://devforum.roblox.com/t/4780557
- Server authority: https://create.roblox.com/docs/projects/server-authority ; https://devforum.roblox.com/t/5035614 (16 Dec 2026) ; https://devforum.roblox.com/t/4949968
- Teleport: https://create.roblox.com/docs/projects/teleport . Memory stores: https://create.roblox.com/docs/cloud-services/memory-stores . Data stores: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- Sonaria: https://about.roblox.com/newsroom/2026/07/roblox-studio-fidelity-creator-interviews-twin-atlas-fluorlite-maximillian-ecos . 99 Nights: https://devforum.roblox.com/t/4036940
- Server sizes: https://games.roblox.com/v1/games (read 24 Dec 2026). Jailbreak part count: https://devforum.roblox.com/t/1116692 (18 Mar 2021, community)
- 2 GB crash report: https://devforum.roblox.com/t/3305729
- Own probe: `lune` 0.10.1 on this PC, 24 Dec 2026 (throw-away script, not in the repo).

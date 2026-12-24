# Monster Ranch: architecture and rules

Read this before you write code here. What the game is: `design/PITCH.md`, `design/wild/DESIGN.md` and the bible in
`design/fathom/` (`fathom ask "<question>"`). The old game (`../monster-ranch-idle/`) is a reference:
take proven engine code from it, never its rules, screens or look, and never edit it.

## 1. The shape

| Folder | What | Lands in Roblox as |
|---|---|---|
| `packages/` | pure libraries both sides use: Bin, Pool, Signal, T, Rng, TableUtil, Live, Providers, Contracts, MemoryBudget, Num, Ease, Spring, Text | `ReplicatedStorage.Packages` |
| `content/` | data that more than one system reads: worlds, pet lines, foods, materials, release switches | `ReplicatedStorage.Content` |
| `core/server/` | the server kernel: lifecycle, saves, network, state, bus, adapters to Roblox services | `ServerScriptService.Core` |
| `core/client/` | the client kernel, the UI kit, the stage (camera, effects, sound, celebrations), pet bodies, world building | `StarterPlayerScripts.Core` |
| `systems/<id>/` | one game system, everything about it in one folder | see section 2 |
| `boot/` | the two scripts that start both sides | `Boot` |
| `scripts/` | Lune: test runner, the harness in `scripts/runtime/`, scene export, project file writer | never ships |
| `tools/` | Python and Node tools | never ships |

`default.project.json` is **generated** by `lune run scripts/project` from the folder list. Never edit it by
hand; after a merge, run the script again.

## 2. One system, one folder

```
systems/<id>/
  system.json              id, name, purpose, depends_on, api, events, budget (Shipyard)
  README.md                what the player sees, the rules with numbers, the API other systems call
  src/shared/Contract.luau everything that crosses a border: actions, events, topics, cues, state
  src/shared/Config.luau   numbers and tables
  src/shared/Rules.luau    pure rules, used by server and client; no Roblox services, no clock, no random of its own
  src/shared/Text.luau     Spanish and Portuguese for every text the player can see (English is the key)
  src/server/init.luau     the server module (section 4)
  src/client/init.luau     the client module (section 5); Screens/<Name>.luau and World/<Name>.luau beside it
  tests/*.spec.luau        rules, server (cheating included), client (played through the real interface)
  preview/make.luau        pictures of it; `yard preview`
```

There is no central list to add a system to. The boot scripts start every folder found, except those
switched off in `content/Release.luau`. The system's Name is the folder id in PascalCase:
`great_launch` is `GreatLaunch`. Shared files land in `ReplicatedStorage.Systems.<Name>`, server files in
`ServerScriptService.Systems.<Name>`, client files in `StarterPlayerScripts.Systems.<Name>`.

A builder edits its own system folder and nothing else. When it needs a change elsewhere it says so in its
report, with the exact change.

## 3. The contract comes first

```lua
-- systems/seesaw/src/shared/Contract.luau
return function(T, Content)
	return {
		Actions = { -- client asks, server answers: "Seesaw.Launch"
			Launch = { args = T.struct({ grade = T.integer(0, 3) }), rate = 2 }, -- rate: calls a second
		},
		Events = { "Landed" },      -- server tells a client: "Seesaw.Landed"
		Topics = { "Landed" },      -- server systems tell each other: "Seesaw.Landed"
		Cues = { "FlightStarted" }, -- client systems tell each other: "Seesaw.FlightStarted"
		State = { profile = true, session = true, global = false }, -- roots this system replicates
	}
end
```

The kernel refuses anything that is not declared. Names carry the system's prefix, which the kernel adds and
checks, so two systems can never clash.

## 4. The server module

```lua
return {
	Name = "Seesaw",
	Dependencies = { "Pets" },            -- must be there; decides the start order
	OptionalDependencies = { "Weather" }, -- may be missing; look it up when you need it, never in Init
	Profile = { Version = 1, Default = function() return {} end, Migrate = nil, Private = nil },
	Init = function(ctx) end, Start = function() end,
	PlayerAdded = function(player, info) end, -- info = { firstJoin, awaySeconds, lastSeen }
	PlayerRemoving = function(player) end, BeforeSave = function(player) end,
}
```

`ctx` is the only way out: `Net:Handle / Fire / FireAll`, `Net:Stream(player, event, buffer, row?)` (where things are, many times
a second: may get lost, what is late is thrown away; the client's `Net:On` gets `(buffer, at)`, `at` = server time), `Bus:Publish / Subscribe`, `GetSystem / HasSystem`,
`Section(player)` (saved), `Session(player)`, `Global()`, `Dirty / DirtySession / DirtyGlobal(path…)`, `Players`,
`IsReady`, `PlayerByUserId`, `Now`, `Day`, `Every`, `After`, `Fail(message)` (a refusal the player reads),
`Notify`, `RequestSave`, `SaveNow`, `Rng`, `Services` (every Roblox service; faked in tests), `Analytics`, `Log`.

Saved data: lists without holes, `false` for empty, string keys that are never only digits (`"u" .. userId`), no
instances. A change of shape raises `Version`, adds `Migrate` and a spec that loads the old shape.

Other systems change a number through a **provider**, never by editing your rules: publish a
`Register<Thing>(name, fn)` in your API where an extension is likely (rates, caps, bonuses), and list it in your README.

## 5. The client module

```lua
return {
	Name = "Seesaw", Dependencies = { "Pets" },
	Init = function(ctx) end, Start = function() end,
	Screens = { "Team" }, -- src/client/Screens/Team.luau, built the first time it opens
}
```

Client `ctx`: `Net:Request(action, args) -> ok, data or reason`, `Net:On(event, fn)`, `Store:Get / Watch(path)`,
`Use(path)` (the same as a live UI value), `Cue:Publish / Subscribe`, `Router`, `UI` (the kit), `Stage` (camera, effects,
sound, celebrations), `Critters` (pet bodies), `World` (building), `Get(name)` (another client system), `Now()`,
`OnStep(fn, { hz?, name })` (the only way to run something every frame), `StepCosts()`, `Bin` (everything you create goes in here).

The client shows and asks. It never decides what a player gets.

## 6. Rules that every change keeps

1. **The server decides.** For every action write down the laziest cheat and the most it can gain; a spec proves it.
2. **An answer within 100 ms.** Every touch moves something and makes a sound at once, before the server replies.
3. **Phone first.** Fits 568 × 320, touch targets of at least 44 px, text of at least 15 px, playable with one thumb, with
   a gamepad and with reduced motion on.
4. **Kind.** Nothing a player has is ever lost or taken. No paid randomness, no paid skipping of a timer, chances are
   shown, no text that blames a player for being away.
5. **Three languages.** Every text goes through the kit in English and has a line in `Text.luau`; a spec fails on a gap.
6. **Memory is a gate.** What you create goes in a `Bin`; what comes and goes uses a `Pool` with a maximum. `budgets.json`
   is checked by `yard check`.
7. **Pets have bodies.** Nothing happens to a pet only in a menu: the pet itself reacts.
8. **Nothing is done because the code exists.** Done is: rules spec, server spec with a cheat in it, client spec that plays
   it through the interface, texts, README, preview picture looked at, check green.

## 7. Commands (from `monster_ranch/`)

```sh
lune run scripts/test                     # everything, several processes at once
lune run scripts/test -- seesaw pets core # these systems; core = packages/ and core/
lune run scripts/project                  # rewrite default.project.json from the folders
python tools/check.py [ids]               # format, lint, project file, tests, build: what CI runs
lune run scripts/crowd                    # 20 players without Studio: bytes to each and server time, by system
python labs/play/play.py                  # 1 to 8 clients in Studio: join time, frames, memory, costs (labs/play/README.md)
yard check --system <id>                  # the same through Shipyard, with budgets
```

Which game runs: `content/Release.luau`, `Set`. After changing it run `lune run scripts/project`: the open world has a place of its own
(streaming, no flat ground, characters come from `core/server/Arrival` once `Land:Ready()` says that the ground carries).

Several builders share this PC: give `scripts/test` and `tools/check.py` `--jobs 3` unless you are alone.

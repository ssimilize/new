# Several players in the real engine

One place, one line, one table: join time, frames, memory and network by system, with one server and 1 to 8 clients of Studio.
Without Studio and with twenty players: `lune run scripts/crowd` (network and server time only).

```sh
yard ram --wait                          # every client is a Studio of 1 to 2 GB: 8 GB free for two of them
python labs/play/play.py                 # builds the game of the last commit + this folder as it is into build/labs/play.rbxl and opens it (--now: every file as it is)
python labs/play/play.py --build, then --open # the same on a full PC: --open stands in the line of tools/slot.py for 6 GB and for the only Studio, in the background
python labs/play/play.py --lua roam 3 40 # prints the line to run in it: scene, clients, seconds
python labs/play/play.py --show out.json # the answer as tables
python labs/play/play.py --close         # closes only the Studio it opened
```

1. Take the lease of the Foundry bridge for this Studio in mode `play` before the line runs, give it back at the end.
2. Run the printed line through `execute_luau` (Edit, `timeout` 300). It comes back when the test is over; the answer is the JSON.
3. The place runs on stores in memory (`QA_MemoryProfiles`), so nothing reaches a real save.

## A scene
`scenes/<name>.luau`. Both functions may run for all the seconds; what they throw stands in the report.

```lua
return {
	seconds = 40,
	hour = 10,                                      -- the hour the film begins at; 10 when the scene says nothing
	film = true,                                    -- the film of minute one plays; without this it is skipped at once
	server = function(stage) stage.call("system", { system = "Mount", method = "Where", ... }) end,   -- core/server/QABridge
	client = function(stage)                         -- stage.index: 1, 2 .. who is who; stage.seconds
		stage.call("request", { action = "Big.Set", payload = { ... } })                                 -- core/client/QABridge
		stage.note("name", value)                      -- goes into the report
	end,
}
```

| Scene | Shows |
|---|---|
| `idle` | what joining and standing there costs |
| `roam` | a normal minute: walking about, changing size |
| `sizes` | one monster through all sizes; `PlayStep` changes when a picture is worth taking |
| `ride` | one thumb, a minute: four sizes, a herd, the lake, up the beanstalk and down (lane body; `thumb` is its helper, not a scene) |
| `road`, `giant` | film one, shots 3 and 10: a kitten is a horse and off; a hill in the village and over the seam |
| `toys` | film one, shot 6: a mushroom from kitten to hill under her, over the roofs; a cottage that throws her over the brook (lane body) |
| `feet` | on her own feet: off a horse, a house, a hill (she sails), the monster at her side, on again (lane body) |
| `hero` | the player's character on her monster: pull, pour, pop, gallop, house, the four calls, the twelve powers, won, lost (lane hero) |
| `heroes` | thirty different heroes around the player: memory, frame time, what is left when they go |
| `wire` | how large an unreliable packet may be and how many get lost |
| `home` | with 1 or 2 clients: a house out of the pocket through its four sizes, a tower, the room, the neighbour, night (film two, shots 1, 2, 5, 12) |
| `bricks` | four bricks from kitten to hill, then thirty round a curve, set off by walking into the first: frames while they fall, things (film two, shots 3 and 4; lane tools) |
| `fight` | two whole fights, tapped through the ladder 0.45 s after the wild one has changed: a house and what comes after it, an old hill; frames and beats of each (lane ring) |
| `stuffs` | nine cats near and at thirty metres by day and night, a bath, thirty wild ones in three weathers (frames, memory of the coats), the twelve powers and nine stuffs of the ring, each held still for a picture; `PlayOnly` on workspace plays one part (lane stuff) |
| `shelf` | what there is to do, played by the hint of each place with the real client around it: turnip, under the dog, three mouse homes, sumo, herd, hat, zip, parcel; `PlayOnly` = "drain,zip" plays only these (lane games) |
| `shelves` | what a player is not sent at joining (packages/Shelf; build with `--shelves`): seconds until a piece, a sky, a monster and 200 pieces arrive, and what an unrequired module costs in memory (head of the file) |
| `still` | holds still at a place, an hour and a weather that are set from outside while it runs, and lays single values over the light: to find a night by eye (lane land; how: head of the file) |
| `gong` | twenty bots who ride, sixty monsters, twenty hills at the weakest quality: frames, draws, memory (NUMBERS 14.11) |

The clients share this PC: their frames say which system is dear and whether something jumps, not how fast a phone is. Windows that are not in front
draw less often. A film: start the recording of the window (`video_capture`) after `PlayScene` is set.

# Review `weather`: the weather is hers

24 Dec 2026, 14:30 to 14:45. Read by code, both sides, state of commit 28038d50 and the working tree. Nothing was run in the engine; one small `lune` calculation for number 11.
"Proven" means: read to the end on both sides. Where a size or a picture is only guessed it says "unproven".

## Findings, the worst first

### 1. I made the weather, my friends won golden ones in it, and nobody ever thanks me (lost)
`systems/clouds/src/server/init.luau` (`Clouds:Thank`), `systems/friends/src/server/init.luau:286-288`
Nobody calls `Clouds:Thank`: outside clouds and its spec the word does not occur in `systems` or `core`. So no heart flies, the 20 stars are never paid, `thanks` stays 0,
the heart on the page of weathers stays chalk, and rain cape, thunder drum and crown of all weathers (`sky/thanks10`, `30`, `100`) cannot be got by anybody.
**Mend:** in `Friends:Join`, beside `rain(...)`: `local maker = Clouds:Maker(land)`, and if there is one, `Clouds:Thank(maker, player)`. Clouds as an optional dependency.
**Lane:** wild (friends). Proven.

### 2. I hold my cloud up to the evening sun, wring out gold, and nothing happens to the land (wrong, often)
`systems/land/src/server/init.luau:81-85` (`weather`), `systems/land/src/shared/Air.luau` (`WEATHER.toon`)
`weather()` returns at once when the land has that coat already: no new front, no wall, no `Land.Weather`. Gold is made from 17 to 19 o'clock, and from 17 to 21 the sky of Toon is golden by itself
in half of all evenings. She sees a splash and hears a fanfare, nobody changes, and the land takes no other weather for eight minutes. A Hill's own golden rain has the same fault.
**Mend:** return early only when `from` is nil; with `from` always write the front. `WeatherAt` then says "clear" until it has passed, so they change again before her eyes.
**Lane:** land. Proven.

### 3. The golden one that led me to its secret comes home in its everyday coat (lost)
`systems/wild/src/server/init.luau:350-374` (`Wild:Give`), `systems/tasks/src/server/Ways.luau:62`, `systems/story/src/server/Toon.luau:180`, `systems/wild/src/server/LostBaby.luau:206`, `Bowl.luau:131`
`look(m)` and the client's `dress()` make no exception for one that came with a way: it wears the weather like all others. `Wild:Give` hands on only line and stuff, no coat, so the friend
is plain, the look is not in the book and no quarter heart is sewn. "Who is won while she wears it, keeps it" holds only for those won in the ring.
**Mend:** in `Wild:Give`: `coat = who.coat or` the weather where the player stands (`WeatherAt`, "clear" is nil), into the row for `Hold:Offer` and into `Friends:Join`.
**Lane:** wild. Proven.

### 4. My second golden friend sews nothing at the patch, in no land, ever again (wrong)
`systems/friends/src/server/init.luau:286`
A quarter heart comes only when `Friends:Looks` lacks the coat, and that asks the whole book, all families and all lands. So there are ten quarters in the whole game, not eight in each land.
The simulation behind the numbers counts a look for each family (`design/fathom/economy.json`, `coat`: max 360, "families x skies"), and `CLOUDS.md` says "this look on this page".
**Mend:** ask the page: call `Friends:Page` first and sew when it answers that the look is new there. If ten in all is meant, say so in `NUMBERS.md` 19.1 and take six of the eight pieces out.
**Lane:** wild (friends). The code is proven; which of the two is meant is for the lead to say.

### 5. With a pad I take a cloud and never get rid of it (stuck, as long as she is a hill)
`systems/clouds/src/client/init.luau` (`offer`, `hold`, `Clouds.Start`), `Touch.luau`
Only a finger or the left mouse button that rests on the cloud lets it go. The prompt takes it with one press, and while it is not full there is no prompt at all; the jump button does nothing while one is held.
A white one cannot be wrung out with a pad either. Beside it: `held` in `offer` means "somebody holds it", so at a friend's full cloud the button asks for `Wring` and the answer is "Not now." instead of a second pair of paws.
**Mend:** ask `Clouds:Held() == id` in `offer`; while mine is not full, offer "let go" (`Drop`); at somebody else's, offer `Take`.
**Lane:** tools. Proven.

### 6. I wring it out, become small to win a golden one, and my screen is white (wrong)
`systems/clouds/src/client/init.luau` (`paws`, `step`), `systems/clouds/src/server/init.luau` (`wring`, `Every(TICK)`)
Wringing does not let go: the empty cloud stays in her paws. The moment she pours her lights back, `paws` puts it at half the height of what she is now, so 60 studs of wool stand around a kitten and her camera
until the server looks (up to 0.5 s) and its answer has come. Everybody who does what the page asks for meets this, every time.
**Mend:** in `step`, take the paws only while `seen.tall` is that of a hill (over 60), else `Sky.at`; on the server let go at `Big.Sized` too, not only at the next tick.
**Lane:** tools. The way is proven, the picture unproven.

### 7. I jump as a hill beside a cloud, and it rattles and snows feathers (wrong)
`systems/clouds/src/client/init.luau` (`Clouds.Start`, `bat`)
`JumpRequest` may fire many times for one press, Roblox's own page says to put a pause behind it. Here each one kicks the cloud, plays the bounce, bursts feathers, buzzes the phone and sends `Bat`;
the server takes one a second and the rest fail without a word. Also every ordinary jump within 70 studs of a cloud bats it, also one behind her back.
**Mend:** in `bat`: nothing within `Config.BAT` seconds of the last one of this cloud; for the button only a cloud in front of her.
**Lane:** tools. Proven; how often it fires while the button is held is unproven.

### 8. Nine sleeping clouds cost every phone something in every frame (slow, size unproven)
`systems/clouds/src/client/init.luau` (`step`, `FAR` 1700), `Puff.luau` (`Puff:Step`, `set`)
Toon, Plush and Jelly lie side by side, so from the middle of Toon all nine are nearer than 1700 studs. Each writes `Size` and `CFrame` of every part of three storeys and a face in each frame, because it breathes:
at least 36 parts, 72 writes, for a kitten in minute one too, who cannot reach any. Clouds are not in the table of `frame.md`.
**Mend:** a cloud that sleeps and is further than about 400 studs: 5 times a second and only `CFrame` (`BulkMoveTo`); breath and squash only near by or when touched.
**Lane:** tools. The count is proven, the milliseconds are not.

### 9. The gold runs over them and they change late (slow, size unproven)
`systems/wild/src/client/init.luau:243-257` (`paint`), `core/client/Critters/init.luau:477-486` (`Ahead`)
`Ahead` keeps one weather only and throws the other away. `paint` calls it twice in one look: first the weather that is here, then what the sky's own clock has in 12 seconds. While a made gold hangs and the sky's own
spell is thunder, the gold is dropped in the same moment and thunder is painted that nobody will see. In the same way the 20 seconds that a Hill gives beforehand (`Fact` "cloud") can be lost.
**Mend:** in `paint` only one: the weather that is here if it is not clear, else the coming one; and not while a Hill has announced its own.
**Lane:** wild. The code is proven, how late they change is unproven.

### 10. From up here nobody is golden (not understood)
`systems/wild/src/client/Far.luau` (`dress`)
Whoever is only a few pixels tall is drawn as balls in the colour of its family; the weather it wears is not asked for. So the one who made the weather, high up on her hill, sees the wall of colour run over herds
that stay as they were, and from a horse they turn golden only when one is near.
**Mend:** in `dress`, mix the colour with `Coats.ById[row.coat or row.sky].colour` by about 0.6, and do it again when `row.sky` changes.
**Lane:** wild. Proven.

### 11. Comet: from the edge of her reach the third tap comes too late, whatever she does (not understood)
`systems/clouds/src/shared/Config.luau` (`ROLL`, `FLIGHT`, `REACH`), `systems/clouds/src/server/init.luau` (`bat`), `content/Big.luau:32`
The cloud rolls 220 studs in 5 s, a hill runs 44 a second. Reckoned for a straight run: tapped from right below there is time enough; from 40 studs away, with 0.15 s of ping, the third tap has a window of 0.4 s;
from 60 studs or with 0.3 s there is none or next to none. A tap that comes too late counts as the first again, and nothing tells her.
**Mend:** count the taps on for one second after it has come to rest, or `ROLL` 150 when it is hit in the air.
**Lane:** tools. Reckoned, not played; a bounce off the rim of the land makes it easier.

### 12. I carry a cloud about and nothing tells me what it wants, or that this land takes none just now (not understood)
`systems/clouds/src/client/init.luau` (`step`, `mood`; `wring`), `systems/clouds/src/server/init.luau` (`Rain`, `Busy`)
`CLOUDS.md` promises that the cloud looks towards the right thing near by and is puzzled at the wrong one. In the code a held cloud has the one face "oh" until it drinks.
And after any made rain, a Hill's too, the land takes no other for four more minutes; she learns that only when she wrings, after she has filled it.
**Mend:** "sleep" for a held one that finds nothing here, "oh" when a source is within 200 studs; the drop in the prompt grey while `rain[land].till + REST` is not over (it is in the global state already).
**Lane:** tools. Proven.

## Read and found sound

1. **Clouds, two and two:** one a player, two paws at one cloud, a hit cloud that somebody takes meanwhile, leaving, shrinking, a fight or a dream with a cloud in the paws: it is let go inside its land and keeps what it has drunk.
   Borrowed lights that run out lose nothing. Batting at one that is held does nothing.
2. **A weather ends:** `called` falls after its time and the sky's own comes back; a trick no longer wipes a made one (`Clouds:Busy` in powers, `cheaters.md` 6 is mended); a Hill's rain leaves a player's alone. Joining in the middle: state and
   front are global, the light fades in over 9 s.
3. **Won in the ring:** the look is taken at the challenge and goes through ring, hold and `Join`, also when the weather ends during the fight. The first golden one runs once a weather, never to somebody who is busy, and only one she could win.
4. **All ten, three lands:** hours over midnight are split, each land has its field, camp, water and sleeping Hills, the nine Hills have nine different coats, every coat has its fall, wall, scarf and cloud on the page. An egg takes a look after a
   whole minute, once. That the three waters are 3 studs deep where a hill can stand (rainbow) is taken from the design, not measured.
5. **A phone in the rain:** at the lowest quality one emitter with 85 drops a second, 5 pads, 4 puddles, no ring under a roof. In a dream it stops. In the Hollow and under the Bell see `ground.md` 7. Not read to the end: painting of coats, Story's own clock
   on the first evening against the hours of the server.

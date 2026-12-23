# Films of the pets in the real game

The whole game without the opening, plus one client system that directs: a line of pets on the player's ranch, with the hero, in three clips.
The owner asked for it on 23 December 2026: "film them in game".

```sh
python labs/film/build.py film_3          # build/labs/film_3.rbxl
python labs/film/studio.py film_3         # opens it in a Studio of its own, keeps its process id
python labs/film/studio.py --close        # closes only that Studio
```

1. Take the lease of the Foundry bridge (`py -m foundry bridge lease acquire ... --mode play`), release it at the end.
2. Edit: `workspace:SetAttribute("QA_MemoryProfiles", true)`, then Play. On the server give the player a hero through `ServerStorage.QABridge`
   (`set` `HeroStudio.looks.1`, `HeroStudio.on` = 1, `HeroStudio.first` = true).
3. Client: wait for the attribute `FilmState` "ready", set `Film` to `"<line> <clip>"`, wait for "films", start the recording, set `FilmGo` = true,
   stop when `FilmState` is "done" (a recording ends by itself at 30 s).
4. `python tools/film_sheet.py <film>.mp4 <sheet>.jpg --every 1 --wide 370 --columns 5` and look at every picture.

| Clip | What happens |
|---|---|
| 1 | The hatchling runs in, cheers, is petted; the hero steps aside; all her own tricks; she falls asleep |
| 2 | She eats and becomes a teen, trots, leaps, all tricks |
| 3 | She becomes an adult, all tricks, lies down beside the hero |

The camera holds the whole pet: it steps back and looks up when she jumps or grows, and what stands or flies between her and the camera is out of
the picture for that time. The place is the round open grass of the plot (`FilmX`, `FilmZ`, `FilmTurn` move it).
**The sun**: a day at home runs from 9.3 to 16.7 o'clock and back in 16 minutes. Her face is in the sun in the morning (`Lighting.ClockTime` below 13);
in the afternoon set `FilmTurn` to 150.
A form fails only by what a film shows: something through an eye, a mouth or another part, a hole or a spike, eyes that look wrong, feet that float
or sink, a part that is missing.

# Review: wardrobe (I am somebody)

Read on 24 Dec 2026, working tree of that evening. Only read; one `lune` probe of `Look`, `Rules`, `Rows` and the lane's own `tools/census`. "Unproven" = the code allows it, nobody has seen it.
Paths: `studio` = `systems/hero_studio/src`, `heroes` = `core/client/Hero`.

## Findings, the worst first

**1. I only tried something on, closed the wardrobe, and my own hat is gone (lost, saved).** Lane: studio
`studio/client/State.luau:161-182` (Put), `:214-223` (Set), `:287-296` (Keep), `:323-325` (Code), `studio/shared/Look.luau:141-154` (clean)
A borrowed piece takes the place of hers in the look; on closing, `Code` strips what she does not own, but nothing puts hers back, and `Keep` saves that. The probe: own hat and top on, one borrowed hat tried,
closed: no hat. One tap on a **set** to look at it: hat gone, top and shoes are the plain first ones, and all colours of single pieces and the fabric are wiped. The pages invite exactly this. The specs only
check that the borrowed wings are gone, with nothing worn there before.
Mend: `State` remembers for each slot what she last wore of her own (piece and paint) and `Code` puts it back where the piece shown is not hers; the same for a set and for a friend's code.

**2. Other players are avatars of Roblox, with their account names over their heads (wrong, against the rule).** Lane: hero, engine (layout)
`heroes/Walker.luau:383-412`, `scripts/lib/layout.luau:73` (`NameDisplayDistance` 60, `default.project.json:378`)
Only my own character is kept unseen while its hero is made (`self._own` in line 402). Of others the avatar is seen (a) until their hero is sewn, one after the other in slices, so after joining a full server it
is everybody at first, (b) for ever if it fails, (c) whenever they are more than 260 studs away; for a rider on a kitten, a quarter as tall, that is 130 (line 393), and a full-size avatar stands on a kitten. No code
in the open world turns the name tags off. That an unseen head still carries its name in the engine is unproven here (one look with two players shows it); in the cases a to c it does.
Mend: in the open world `NameDisplayDistance` 0 (not `DisplayDistanceType` None: Walker line 380 reads that as "somebody else shows her" and would hide the hero); hide every character always, also far away.

**3. I pressed skip, I like who I am, and now the wardrobe asks "Who are you?" every time (stuck for the evening).** Lane: studio
`studio/server/init.luau:134-143`, `studio/client/init.luau:106-109, 117-126`, `studio/client/Visit.luau:60-72`
Skip sends the look she was born with, which the save already holds (probe: the same code for 300 of 300 players), so `changed` is false: `own.first` becomes true on the server, but `Dirty` stands inside
`if changed` and the client never hears it. `New()` stays true until she joins again, and Gulp opens the questions instead of the wardrobe. The spec "whoever skips" looks at the server's save only.
Mend: `ctx:Dirty(player, "first")` whenever `first` was false, before `if changed`.

**4. Twenty-five footsteps, nine ways to walk, eight to stand and six to fly are won and paid for, and never seen (wrong).** Lane: hero, studio; body for the way down
`heroes/Walker.luau:447-461, 543-554`, `heroes/Worn.luau:136`, `systems/mount/src/server/init.luau:380` (action `Foot`: no client in the tree asks for it)
From her first friend on she always rides; while she is carried `ground` is false, so `steps` never begin, and Ride chooses her pose, so `go`, `idle` and `fly` are never asked for. Three of them cost 45 units at the
tailor of Toon (`go/ninja`, `steps/book`, `fly/flydart`), two stand at Plush; the Baron of Jelly and Plush, a small thing in Toon and wonders give others.
Mend: play `steps` under the paws of her monster (place and floor from `critter.place`, on ground, moving) and lay `idle` over the seat when it stands; or build the way to get off. Until then take them out of tailors and patch.

**5. Thirty entrances are never played in the open world (wrong).** Lane: hero, with studio
`systems/hero/src/client/init.luau:358-363` is the only caller of `Walker:Arrive`, on `Ranch.CameHome`; system Ranch is off in the open world (`content/Release.luau`, ONLY.sky)
The entrance is the finale of a whole set (HERO.md 4) and a gift of four wonders. She sees it once in the mirror and nobody else ever does. Also in the old game only the own screen was told.
Mend: play it for everybody when a player's hero is there for the first time, when she comes home, and out of a dream; `Worn:Arrive` is ready, but it needs her place on the monster (`Shift`, `Show`).

**6. The mirror sells sixty pieces for a star and answers "Another one comes first." to nearly all of them (not understood).** Lane: studio
`studio/client/Ways.luau:84-86`, `studio/client/Screens/Studio.luau:1352-1369`, `studio/server/Wild.luau:41-43`, `studio/shared/Rules.luau:139-147`
The server sells only the six of today's window; the client calls `Rules.offer` for tailors only, so nothing anywhere shows which six, nor that it is one a week. The list has 64 pieces today: at
least nine taps in ten on the big star button are refused, and the text does not say why. The filter "near" shows all 64 as well.
Mend: in `Ways.buy` and `Near` ask `Rules.offer(save, "shop", day)`; for the others show "another day" instead of the star; a page "today" with the six and the one, two, three hands of the week.

**7. Eighteen pieces for the wonders of the week come from nowhere (never to be won).** Lane: hills (Clock), studio
`content/Wardrobe.luau:280-290`; `HeroStudio:Earn` has no caller in the tree; `studio/server/Wild.luau:4-5` says so itself
No system has a wonder of the week, so all nine sources of this kind never fire, but the wardrobe shows the pieces with an icon of northern lights and only the name of the land. The same gap: nobody sews the silver piece `wonder`
(`content/Hearts.luau:39`, by hills), so the silver patch of a land can never be whole.
Mend: a row in the Clock of hills that calls `Earn(player, "wonder/" .. land)` and `Story:Sew(player, land, "wonder")`; until then hide them, or give the six of the first three lands to something that exists.

**8. The great weather and its thanks give no clothes at all (promised, not there).** Lane: wear, studio
`content/Wardrobe.luau:293-308` (COMING): ten scarves, the raincape, the drum, the crown
The code fires all of it rightly (`clouds/server/init.luau:350, 419`), only none of the thirteen pieces is made: the second week, which is the weather's (NUMBERS 18.3), dresses nobody. When they come, whoever has made a weather before
must wring the same one again, because `Wild.come` looks through patch and friends only.
Mend: one scarf recipe with ten palettes is enough for the first release; in `Wild.come` also ask `Clouds:Made(player)` and the count of thanks.

**9. I helped a Hill get up and won wings, and all I see is one line of text (not understood).** Lane: studio, with hud
`studio/client/init.luau:165-179`, `studio/client/Visit.luau` (the only place in the open world that opens the wardrobe)
Every piece won (27 Hills, patch, first friends, dreams) is a toast "New for your hero: X" with the icon of a hanger: no picture, not on her, nothing to press, and it comes in the same second as thanks, stars and hearts. To put it on
she has to ride home and find it; the sparkle that marks it (`Fresh`) is kept on the client only and is gone after the next join. In a dream three pieces may come in one frame.
Mend: a card with the small picture (`Portrait` can do it) and one button "put it on" that sends `Save` with the piece in its slot; one after the other, when no fight, film or page is open; keep `Fresh` in the save.

**10. My ranch walks away and the wardrobe stays standing in the meadow (wrong).** Lane: studio, home
`studio/client/Visit.luau:75-92` (place taken once), `:129-146`; `systems/home/src/client/World/Yard.luau:493-530` (Place moves the plot every frame)
Gulp and its hanger stand in the numbers of the world of the moment it came. When the giant carries the ranch, `far` is measured to the moving plot, stays small, and so Gulp is never put up again where the ranch is now; the prompt hangs
where the ranch was. The others of the yard follow because they are `extras` with `Moved`. Seen in the code to its end, not in a picture.
Mend: keep `home` as an offset and give `gulp.Home = yard:Frame(...)` in every step, and the offer an `at = fn` instead of x, y, z (Hud takes one).

**11. I tap the eye on a piece I want, it goes "pling", and nothing ever happens (not understood).** Lane: studio
`studio/client/Screens/Studio.luau:1352-1369`, `studio/server/init.luau:168-177`; the only reader of a wish is `studio/client/Hud.luau`, which starts in the old game only
For everything that cannot be bought the big button saves a wish. In the open world no screen shows it, nothing marks the place, and the button looks the same afterwards.
Mend: let it put a mark on the map or the edge of the screen for sources that have a place (tailor, Hill, champion, hole), and show on the card that it is wished for; or leave the button out.

**12. "Make a new friend", "Help a waking Hill": the card does not say which one (not understood).** Lane: studio
`studio/client/Ways.luau:65-68, 73-75`
There are 36 faces that hang on one family each and 27 backs that hang on one Hill each, and all of them say the same sentence; a land that is not open yet looks like any other. HERO.md 4 promises "each place knows the next piece you lack and shows it".
Mend: the silhouette of the family or the name of the land in the line (`from.line`, `from.land` are there), and a cloud for a land that is still folded.

**13. The first friend of all teaches no face until tomorrow (small).** Lane: studio, friends
`systems/friends/src/server/init.luau:277-282` (no `Joined` for way "mama"), `studio/server/Wild.luau:81-92, 112-114`
Only the look through the save at the next join gives it, then as a toast in the first seconds. Mend: `Wild` asks `Friends:List` once more when Story has done "mama" (or "place", when Gulp comes: then the first visit has something new in it).

## Every source of content/Wardrobe against the code that fires it

| Kind | Fired by | Verdict |
|---|---|---|
| tailor (toon, jelly, plush) | `Buy`, place and stuff checked on the server | sound, 47 pieces; five of them are never seen (4) |
| tailor (the other six lands) | no shop yet, lands folded | later, as planned |
| shop | `Buy` in the mirror | works for six of 64 (6) |
| hill | `Hills.Over` with `key`, all nine of the first lands have rows with these keys | sound, also for who leaves in the middle |
| sewn | `Story.Heart`; champion folk, hole / wrong / game / shape tasks, baron story, kin friends, ride hills | sound: each of the 34 of the three lands has a caller and six holes, three champions, a lookout, a game exist |
| friend | `Friends.Joined`, and the save at the join | sound but for the very first (13) |
| dream | `Dreams.Began` + `Dreams.Woke`, `floors // 3`, all 15 places have the same names; Dreams leaves before HeroStudio, so an early leaver keeps hers | sound |
| wonder | nobody | dead: 18 pieces (7) |
| sky | `Clouds.Made`, `Clouds.Thanked` | fires, 13 pieces not made (8) |
| set (aura, entrance, awakening) | the last other piece, `Rules.whole` | sound; the awakening is played when the monster becomes a hill; the entrance never (5) |

The census also names eleven new pieces without a place (among them `top/blacktie`, `wings/throwssomeshade`, `hand/rollwithit`): until they get one the shop sells them.

## Read and found sound

1. **Never undressed:** the suit under everything is painted on the skin and cannot be left out; a piece that fails is left out alone; a change of clothes swaps only when the new one is whole; before the first choice she is a good person by the dice of her id, on both sides the same.
2. **Saving:** what is worn is cleaned on the server against what is owned, a last fast change is told late but told, eight hangers do not mix, buying gives and takes in one frame without a yield, the hands of tailor and shop count right over days and weeks.
3. **Twenty dressed people:** five at most with pictures, all others in corner colours, effects of 0, 2 or 4 others by quality, their clothes every two seconds at most, live pictures counted and let go. Not measured on a phone.
4. **Riding:** clothes, hair, wings go on with her size and pose, dances and poses are laid over the ride, the awakening comes with the hill. Whether wings or capes cut through fur, in water or in a dream, cannot be read in code: unproven, needs pictures.
5. Not read to the end: `Shoot`, `Film`, `Show` (old game), `Line`, the single pieces of `hero_wear`, `hero_hair`, `hero_fx`; pad and small screen of the wardrobe only as far as `thumbs.md` has not.

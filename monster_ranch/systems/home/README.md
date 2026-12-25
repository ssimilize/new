# Home

A player's ranch on a sleeping giant: where it is, what stands there, who lives there, who may touch it.

Contract, cheat and budget: `design/wild/CONTRACTS.md`, section home. Messages: `src/shared/Contract.luau`. State and API: the headers of
`src/server/init.luau` and `src/client/init.luau`. Numbers: `src/shared/Config.luau`.

## What the player sees

1. **Out there** a thing as small as a kitten offers a bag. One touch: it flies into the pocket.
2. **At home** the hammer: the camera looks down, the bag is a shelf along the lower edge. Tap a thing and it stands. Pull it with a finger, one
   button turns it, four buttons are its sizes, one puts it back into the bag. Nothing asks "are you sure", nothing gets lost.
3. **Sizes cost the lights of the home** (0, 1, 3, 8): the families that live there and whose own land is open (`Friends:Families`, 36 at most) + 2 a step + what the own pool cannot hold. Steps 3, 7 and 9 give the player a light of her own (`content/Big` GRANTS `step_3|5|7`). What does not fit in stays as it is.
4. **It plays.** Whoever walks into a thing starts its act: 121 toys of `decor` with acts of their own, 1,400 things of the lands by what they are
   (`Kinds`: house, bounce, ring, leaf, beast, wet, spin). A thing two sizes smaller is a toy to a giant.
5. **A step of the home** is no menu: the one underneath opens his eyes when one has enough, a touch, the ground heaves, the edge runs out.
6. **Who is there** (`client/World/Folk`): friends who neither walk with you nor work run to meet you, play, sleep at night; large ones sleep outside and
   are seen from the horizon. Visitors come every six hours, chosen by what stands there, carry a present, take
   a treat for it, and stay after the third liking. Where somebody works at the call tower they come every three hours.
7. **The village under the doorstep:** a plank on four legs. Every thing as small as a kitten near it is a house, and somebody a stud high moves in. With four
   houses one more visitor comes.
8. **Others** walk in and play with everything. A hammer over a guest's head, one question with her face: from now on she builds here too, with things out
   of her own bag, which go back to her. At my gate are the faces of all who may; a touch and the check mark take one off.
9. **At night,** in the rain and under the shadow at noon (`Land:Dark`), each house has a lantern at its door as large as the house, each bell flower a light in its bell, the gate its heart. To the eye a light never
   gets smaller than a star, so from the horizon a home is a handful of lights. Smoke by day and night.
10. **Keepsakes of dreams** (bag kind `dream`) stand here too, and each does one small thing: the socks hug, the lamp goes out when one looks.

11. **On and in each other** (`shared/Stack`): let go over the upper half of a thing and it stands on top, over the lower half of a hollow one and it is inside:
    first the heart in the middle, then shelf and corners. It rides along with every hop of what carries it. 12 on top of each other, 300 studs high.
12. **More of it:** pull the tail of a chosen thing and beads show where the next ones will stand, also round a bend (`Row`). A finger that rests on it: once more with
    everything on and in it (`Copy`). The bag gives first, then stars and stuff. The curled arrow takes back the last twenty things done.
13. **Suitcases:** a furnished house goes into the bag as one card and comes out furnished, in its sizes, as far as the lights reach. A seed keeps its light.
14. **Rooms** (`shared/Rooms`, `client/World/Inside`): whoever is a size smaller than a house walks in at its door. Only on this phone the shell goes and a lining stands
    there whose walls face inwards, so one looks in over the near one. Out through the door again, no button. While building, the house button opens it from above.
    Two houses that stand closer than four studs are sewn together with a golden thread (`client/World/Seams`), and inside an arch leads on into the next one.
15. **Towers** (`shared/Sway`, `client/World/Towers`, `client/World/Ropes`): the more, the higher and thinner, they sway on the beat, lean to where one
    walks, and lean far over when something is put on top, think about it, and stay. Only the picture leans: for whoever is on one it stands still. Behind
    each hangs a rope: up at 40 studs a second, down faster.
16. **Three lanterns at the gate** (`client/World/Moods`), from the second step on: hold one and it keeps how large everything is; touch it and all is that large again, in a
    wave from the gate to the far edge.

17. **The one underneath** has eight lamps over his brow, as many burn as the home has lights. With all eight he wants to get up at the next Hill that does,
    wherever it is. No other waiting. Step 3 comes after his first walk. A sign before his face shows as pictures what the next step brings and what is still missing;
    a step takes the whole sum of its row, spread over the kinds of the open lands (`Rules.share`). He waits until she is at home; then the eye opens wide and a wave runs over the ranch (`Home:Giant`, topic `Rises`; walking is `walk`).
18. **The first visitor** comes within twenty seconds of the first thing one puts down, and tries that thing, also in the evening.

19. **A finger** works at home as out there, without the hammer: slide on a thing and it grows or shrinks, tap it and it plays (`Yard:Touchable`, `Big:RegisterThings`).
20. **He walks** (`Home:RegisterFrame`, server and phones): the frame is the ranch's own, gate at +z, y = the deck. All of it goes along: pieces, edge, gate, eye,
    lamps, lanterns, threads. Friends and visitors sit and wave, the village holds on inside, houses are shut, ropes and swaying rest. What is solid lies in
    the moving ground `h_<user>_0` (`Mount:Frames`, set by walk **before** the first frame).
    When the frame has stood still for a second he lies: a ranch like any other in that land, doors open, everybody on their feet, on that land's ground.
    `yard.walks` = it moves just now (his eye is gone, he has a head of his own), `yard.deck` = away from its hill.

21. **Coming back:** away for ten minutes or more, she wakes at her own gate, wherever he lies (his deck, too). Her friend stretches, his eye goes up, and up to four
    things say what has happened (`Home:Morning`): the camera looks there, a light goes up over it and stays until she has been there. No list, no number.
    Two of the things are scenes near the gate (`shared/Pranks`, `client/World/Pranks`): what friends who stayed at home did over night. One has something for
    her (a digger in a hole, a cushion tower, mud pies, a doll of herself), one needs her (stuck in a pot, wound up in wool, up on a pile, spilled paint).
    A touch, and it goes to its end; `Home.Prank` pays a treat or a handful of stuff, once. Nobody at home smaller than a house: no scene.
    Shorter than that (a line that broke, another server): where she was. What was finished at work has a morning of its own (`work`), which goes first.
22. **A present** lies beside the first house that is as large as a house. Touched, four bricks hop out into a row; what they do is `chain`.
23. **Memories** for `Friends:Remember`: house (the first thing put down at home), nap (a friend sleeps at home by night), visitor (a visitor was thanked).
24. **A thing in a foreign stuff** (`toon/cottage@jelly`) stands, is lived in and copied like the plain one; inside it has the walls of the land of its stuff.
25. **An opened house** is a doll's house: thick cut walls, their colour outside and paper inside, skirting and beams; the walls between eye and room step
    aside; the big one has a kitten's door. What stands in every house (`Rooms.nooks`): a stove with a face whose belly glows, a bed for one friend, two sills with flowers, a shelf
    with cups, a scarf, pennants, the picture of the first friend of her team (`client/World/Portrait`), and by day the sun on the floor.
    Her own things come first (`Rooms.furnish`): what she puts on place 3 or 6 of the shelf takes that of the bed or the stove, nights won take
    that of the pennants, and nothing stands in the way to the house next door.
    **A house on a house:** a striped pole goes to the hole in the ceiling (`Inside:Climb`): hand over hand up, whee down, for whoever fits
    into the other room. What stands on the roof is out of the picture while one looks into the room below.
26. **The gate** (`client/Invite`): the mark with the friends opens three pictures that ask who may come in: everybody, friends, nobody (`Home:Open`). Whoever hides from me on the wheel
    finds it shut. While the hammer is out or a night runs, toys rest for guests (`Home:Busy`). A tap on a guest: "To the gate".
27. **Friends side by side:** two friends on Roblox get ranches as near to each other as are free, and a small lantern over each other's head
    (`client/World/Beacons`, `session.Home.friends`, for the map as well).
28. **What the steps leave standing** (`client/World/Gains`), as his sign promised it: 3 a bell at the gate that calls all who live here, 6 the hem round the lawn,
    7 the letterbox (`client/World/Box`), 8 the flag beside the gate, 10 a little one asleep on his head.
29. **The letterbox:** one thing a day for each neighbour; its flag is up while something lies in it. It works while its owner is in the same server.
30. **The washing line** (`client/World/Line`): the nightcaps she has won hang there.  **Over the windows** hang the nights won with somebody (`client/World/Nights`).
31. **With a pad** (`client/World/Pad`): the right stick pushes the thing, the left one the picture; A sets down, X turns, Y makes a second one, B puts away, LB and RB
    go to the next thing.

32. **Something new every Saturday:** a family that is a guest in a land, held there for the first time that week, gives a toy of another land sewn out of the stuff of
    the land it visits (`Rules.brings`, the same for everybody). It hangs over her head for four seconds and lies in the bag.

33. **What a guest leaves** (`client/World/Left`, `client/World/Tuck`, spec `together`): at the gate one of her free lights, a lantern with her face. It burns till six
    in the morning of the land (four minutes at least), three at a gate, one for each guest, and that long the home has one light more (`RegisterLights("left")`);
    then what was made large with it sinks back. The owner finds it: treats for both, once a day for each pair. She takes it home with a touch. Her hand is one
    light shorter meanwhile (`Big:Leave`). Should she run so short that Big sends it home early, the lantern burns on till six: nobody loses anything by it.
    Over a friend who sleeps at home she pulls a blanket with her face; whoever lies under it sleeps on until the owner takes it off and hears whose it was (saved).
34. **An invitation taken back** (`shared/Undo`) sets back what the guest did in the last ten minutes, the newest first: moved, put down, put away, resized. What
    somebody else has touched since stays, and so does what finds its place taken. Only as long as the server lives.

35. **The second step waits for her first Hollow** (the bible, round twelve): `Home:RegisterStep("hollow")`, only where the system hills runs. Home hears it from
    `Friends.Remembered` (kind hollow) and keeps `down` in the save. Until then his lid stays shut and the sign shows what the step brings and a lock, no sums.
36. **A first hill by a friend's light** (NUMBERS 22.13): when she becomes a hill for the first time and a friend's light is in her hand (`Big:Givers`, asked of body), a
    click on both phones, and a picture with both faces hangs over the last window of both houses (`World/Nights`, save `hill`, `pairs`). A hill alone hangs nothing, a
    round does not count. Without `Big:Givers` nothing happens and nothing is lost.
37. **The lawn** (`shared/Lawn`, `client/World/Lawn`, spec `lawn`, scene `lawn`): clover and her two own flowers along the wreath and round the well, high grass in
    corners, daisies and clover here and there, one molehill; the way from the gate stays mown. Drawn from 85 studs on, 45 to 150 plants by quality. What she puts
    down makes them duck into the ground, and they come back when it is gone. The mown stripes are paint in the ground (land, asked #2621).
38. **What stands before the lens goes aside**: the gate fades while the lens is under it (`Place:_veil`); a visitor stops beside her, never between her and the
    lens (`Folk` `beside`).
39. **What pays once a day** is written into the save (`gave`): the two scenes of the night and the light at the gate pay once, also after ten minutes away
    and on another server (spec `cheat_home`).
40. **Far ranches doze** (`Yard:_dozes`, spec `far`): from 310 studs on two steps a second with all the time in them, unless something there grows, plays or is
    carried. Toys of the others as large as hills are drawn to 1,400 studs, houses to 4,000. On a weak phone (quality 1) what only stands takes turns, a third
    in each frame.
41. **A Hill she knows** (helped or beaten) has told its family's young about her: when she comes by, one looks up and murmurs, the next answers
    (`Folk:_murmur`, at most two, once a minute).
42. **The room before the front**: its meshes are asked for from 30 studs on, the front goes in one puff when they are all here (after 4 s at the
    door floor and walls will do; without them nobody goes in). Never half seen through: skin and ink are one mesh, that makes a black house. The floor lies 0.8 over the numbers of the ground (`Stack.FLOOR`).
43. **A suitcase from an older game** gives back everything the game still knows, also when the thing it stood on is gone (spec `save_home`).
44. **People** (design/wild/PEOPLE.md, spec `people`): whoever hides somebody ends everything between the two (invitation with its last ten
    minutes, light, blanket, picture on the wall); letterbox, light, blanket and gate say "not just now" and no more. Out is out until the next
    real day or an invitation. The save knows ids, never names; a present passes from bag to letterbox through `ctx.Handover`.
45. **Each new kind of thing pays 45 stars** the first time it finds its place, once for ever; the purse hops out of the thing itself.
46. **Asked twice is done once:** Place, Copy, Row and Away carry a number (`ask`); the same number again gets the same answer.
47. **The one underneath dreams** of a Hill after an hour of play without a gong, or by the next day. His sign draws only what comes today.
48. **Costs** (spec `far`, on this PC): a far ranch of 110 pieces 0.072 ms a frame, dozing 0.017; mine with 301 pieces 8.8 ms, on a weak phone 4.7.

49. **What is missing** (`client/Errand`, spec `errand`, scene `cards`): a card she cannot build yet shows the one thing that is missing first, the crumb or the
    star itself, and "1/3". A touch puts the hammer away and a pin stands at the nearest crumb of that stuff (or at the nearest thing to play that pays), the next one,
    and when there is enough at home. The board before his face does the same for the next step. An empty bag opens on what can be made; the first toy is a present
    (`Config.FIRST_TOY`). `Home:Errand()` for whoever lights the way.
50. **Umble asleep** (`client/World/Sleeper`, spec `sleeper`, scene `umble`): from 1,100 studs on he lies round the ranch with the body and face walk made for him, two
    plain things from far away. Stand under his nose and one eye opens; stroke it and he smiles; a step makes him look, be amazed and be glad. Until his evening in
    the story (`seen.eye`) he sleeps on, whatever one does.
51. **The morning is one film with one voice:** the first of `Config.TOLD` speaks, the others only shine. After three days away those at home have built her
    and dance round it, after two weeks they have kept something for her. Taking the hammer ends it.
52. **The tiny one with the suitcase** (`shared/Tiny`, `client/World/Tiny`): once a real day somebody a stud high stands before the plank and thinks of one of her own
    small things. Put it near the plank and it moves in; those who live there build a lamp, a ladder, a flag, a bridge, a string of lanterns; after every fifth
    they dance at night.

## Decided here

- Her body belongs to the mount: toys throw and carry her through `Mount:Fling` and `Mount:Carry` (`client/World/Me`), never through her character.
- A question about a ranch says whose (`user`): one that arrives late does nothing, instead of touching the same slot at my own home.

- In Toon Meadows every ranch has its gate to the middle of the land, because one comes from there; he turns round once before he sets off. In the beds the ranch lies along `Line.out`.
- From inside a room nothing of the neighbours is seen that reaches through its walls.

- Nobody stands in anybody: workers, friends and visitors ask the yard for a spot (`Yard:Room`).
- At most three things as large as hills. Dreams and bell flowers cannot be copied: there is only this one.
- A pocketed thing of a land is a kitten by nature and costs lights to grow. Toys and workplaces are a horse by nature and cost nothing at that size.
- Free ground is asked only for setting down and moving. A thing that grows may stand into its neighbour, and pushes out whoever stands in it.
- A workplace is moved but never put away. Toys are made at home of stuff and stars, on the same shelf.
- Another system adds things: `Home:Rows` (how it looks and plays), `Home:Makes` (made on the shelf), `Yard:Extra` (somebody who moves there).
- Who comes as a visitor follows from the ranch, the player and the hour, never from the moment of asking. A visitor with a present waits for ever.

## Checks

`lune run scripts/test -- home`; pictures: `python tools/shot.py home/ranch --strip 3 --size 568x320`,
the first evening at home played through on the real ground: `home/first --strip 3 --size 568x320`;
on the real ground of the land with towers, rows and a room: `home/hands --strip 3 --size 568x320`;
two homes that look nothing alike: `home/two --strip 2 --size 1136x640`. `tools/` measures the things of the lands
(`src/shared/Measure.luau`): run it again when a kit of a land changed.

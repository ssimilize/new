# Jelly: what Jelly Lagoon asks of the hands

Page: `design/wild/lands/jelly.md`. Gate: `design/wild/BUILD.md` 6. Ground and things are `land`'s; here is what happens there.

**One verb: tap when you touch it.** Jelly throws everybody back who falls on it. In time she flies a quarter higher than she fell, else a
little lower. **Every flight ends on a beat**, so the music says when to tap: nobody counts, nothing blinks, no bar on the screen.

| What | Where | What it asks |
|---|---|---|
| the bounce | `shared/Bounce` | one tap at the landing; hammering does not count; water gives less back; at most 130 studs |
| the lagoon by itself | `shared/Clock` | heart every 8 beats, bubble every 16, her mouth open for two, the cow every two minutes, the Long Breath once a week: `land` takes the water out (RegisterTide), her bubble swells with it, on the floor stand cups and the first road (`shared/Kit`) |
| the piano in the frog | `shared/Piano`, `client/Frog` | a kitten goes in at the mouse door of his jar; a gumdrop throws her onto the keys, left for low, right for high; each key is a note, always in time. Eight notes, or four and a rest, are a tune: he hums it for everybody until the next one (`global.Jelly.tune`) |
| sugar for the ants | `shared/Sugar`, `client/Sugar` | on the beach at 140, 362: five crumbs taller than a kitten, she rolls them by walking. One that comes to the ants' road is carried up their hill, a step a beat; five are a castle, 10 stars a day |
| the toe in the sock | `shared/Toe`, `client/Sock` | in the jar of the hippo, every day another of five toes. Under it a gumdrop: no tap is a hop of one beat, a tap in time throws a kitten up to it, two beats. It peeks out on its own beats of eight, so one looks and taps one beat before. Five tickles and it laughs: 10 stars a day, all five toes 50 more |
| the goldfish's bubble | `shared/Lift`, `client/Fish` | in the jar of the axolotl: every eight beats he sighs a bubble, it waits five beats before his mouth. A kitten who stands in it is carried up through the jelly, past the axolotl's face and down between her feathers, 20 beats; a press lets it burst anywhere. The look from up there is 10 stars a day |
| Under the Bell | `shared/Bell`, `client/Hall`, server | fall at least 45 studs into her mouth while it is open: 16 pearls, one tap each, up to the first bubble; the second miss bursts a pearl. 30 stars there once a day; the door leads out at any time. A Hill does not fit |
| the hiccups (way 7) | `shared/Hic`, `server/Hiccups`, `client/Hics` | in every open land one of Bubblin, Staticat, Mudpuff, Cindlet, here on the shore by the tubs. Creep up behind it as a kitten for six seconds, at half a thumb, then be a house between two hics. Too early, on a hic or seen: it turns round, ten seconds. The third fright always works. A friend in front of it holds its eyes, and gets one too. The rings around the kitten's feet turn gold when it is time |
| gumdrop steps, harp bridge | `shared/Toys` | five in a row; a miss costs a bounce, never the way |
| sugar drizzle | `Bounce.next(.., sweet)` | while it rains `candy` over her, a tap goes half as high again and a miss costs no height; 130 studs stay the most |
| dusk | `Clock.yawn`, `client/Heads` | at 19 o'clock the four heads yawn one after another, clockwise from the hippo, five seconds apart |
| her face | `shared/Face`, `FaceKit`, `client/Face` | two eyes that follow whoever flies highest and jump to where somebody lands; blinks one eye after the other; a landing on her nose makes her squint and laugh, on an eye shuts it, four taps in a row tickle; the laugh runs round her 16 scallops |
| the night | `shared/Night`, `NightKit`, `client/Night` | from dusk eight small jellyfish rise out of the shallows, 13 to 60 studs, and go round her as lamps with their light on the water; light from under her hem; on the canes of the candy wood kittens of light, touched they wake |
| those who answer | `shared/Glad`, `client/Glad` | a house or larger pushes the last spoon over: the pudding is glad for 50 seconds. Stand between the eight bears: they throw her up, and from paw to paw for every tap in time; after eight high up. The octopus juggles, one ball more for a landing in time on his head |
| the old ones | `client/Sleepers` | in the Long Breath old Gulperlings sleep in the four large shells on the floor, each with its pearl; come close and one wakes |

The clock is `Stage.LandBeat()`, two beats a second, the same number on every phone and on the server. Nothing of all this is sent, only the tune of the frog.

## Decided here
- A flight is steered to its place by `Mount:Fling` while it lasts, so it lands on the beat at every size and frame rate.
- The top slice of the cake is at 140, a flight ends at 130: the third slice is jelly too, one bounces up from there.
- The footprint pond and the sea in the bathtub are `story`'s; the bath at the tubs is `mount`'s.

- Her heart, the cow's wave and every bounce are movement on the own phone; the server only knows what one stands on (`shared/Place`).
- The bubble and the cow are drawn here as soon as the land no longer puts its own there (`client/Show`).

## Not there yet
Nothing has been played in Studio. Her face and the kitten of light were looked at with `labs/hollow` (shapes, not light); scenes: face, night, glad, bounce, sugar, bell, lagoon. What the octopus juggles is what a landing gives him; he does not yet catch a thing one throws. The mouse holes (piano, sock, glass, under_candy) are all four burrows of three rooms (tasks, kind `hole`); they and the seven activities are `games`'. Way 22 is `wild`'s, way 27 `story`'s.

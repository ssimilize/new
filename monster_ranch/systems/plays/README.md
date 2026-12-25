# Plays

Short rounds on a lawn, one lawn in every open land, for two to twelve players with equal lights. Design: `design/wild/MORE.md` 2.

Whoever steps onto the lawn is in, whoever walks away is out. No button, no window, no name over anybody. Alone it is played with folk.

## How it goes

`idle` -> `call` (the thing in the middle hops) -> `run` (a light runs round the rim; whoever stands here then is in) -> three times `play`
with `rest` between -> `feast` (everybody round the thing, the best on top of it, one picture) -> `call` again for whoever stays.

A lawn calls by itself every 684 seconds, the three lawns shifted by 228. Whoever steps onto it at any other time wakes it: eleven
seconds later the light runs. So nobody waits longer than fifteen seconds.

## Files

- `shared/Config` where, how wide, when, what it pays. `shared/Rules` the lawn as pure numbers, the same on both sides.
- `server/Lawn` clock, who stands there, equal lights, folk, end, pay. `server/Folk` how folk move and err.
- `client/init` only what one sees from afar; `client/Lawn` everything else, loaded within 500 studs. `Cast` folk, `Eye` camera, slow
  bodies and the edge, `Marks` numbers and crown, `Photo` the end, `Ribbons` the rosette in the fur, `Ball` the ball with a cold.
- `*/Games/<Game>` one game: its rules, its server, its picture.

A new game: a row in `Config.GAMES`, three modules `Games/<Name>` (what the server's must have stands in `server/Lawn`, the client's in
`client/Lawn`), a line in `Games` of both Lawns, and in `client/init` SIGN what one sees of it from afar.

## Decided here

- The lawn wakes for one player at any time; the calls by the clock are for being seen.
- It is 126 studs wide, not 140: the free places of the three lands are no larger.
- In Hot Big a size takes three seconds, not four: with four, nobody but the luckiest ever became a house (measured over ten matches).
- Speeds in Hot Big: without it 17 studs a second, with it 20, 30, 20, 22 by size. So the ball first makes quick and then heavy.
- The breath belongs to the ball, not to the holder: passing it on does not calm it. Whoever takes it late takes the sneeze.
- The first ball of a match goes to one of the folk, so that one sees what it does before one has it.
- A round ends with the first sneeze after 34 seconds, never in the middle of somebody's turn.
- After a sneeze the ball goes to whoever has the fewest points.
- Whoever has not run at least forty studs gets neither stars nor ribbon.
- The ribbon goes to whoever has the most points, also when that is one of the folk: then no player gets one.

- The best of a match stands on the rim in gold until the sun rises (`client/Statue`): that is what stays in the world.
- Sock football: two shoes at the ends of the lawn, two teams, one hand of eight lights for each team. The ladder stays on the screen and
  is allowed for her own body and for the ball (`Big` kind `l`, key `l_<land>`). When folk hold the lights that a player wishes for, they
  give way. After 28 seconds without a goal the shoes yawn wider, after 80 it was a draw; the first with three goals has won.
- The ball runs on both sides by the same numbers. My own kick shows at once; what the server says is blended in.
- The floor is soup: nine slices float in three rings round the middle, neighbours in opposite directions. They go soft with each step; two
  lights make one larger again. What carries too much goes under; after 2.8 seconds in the soup a bubble throws her onto the next slice.
  The ladle takes whoever stands dry within 18 studs of the middle. All together: each who is carried up counts for all in the ladle.
- Relay: once round for each of four sizes. What lies in the way slows for a moment; only the hill wants to run into it. The light goes over
  when two touch after a whole lap; when both run it gives a push. A lap counts along the track only.
- Only what has been played to the end and seen stands in `Config.GAMES`; `Plays:Wake(land, game)` wakes any of them.
- The eye: at a start it turns to where it goes, a finger always wins, a ball behind her comes round by itself after 1.5 seconds. When somebody
  large stands before her it rises and looks over him; it is never brought down into the grass before him.
- No piece above 2,500 triangles (big ones 6,000), all together under 60,000: a stripe is a colour of whole faces (`shared/Tint`), not a cut.
- Colours say who belongs together (blue, orange): a ring under everybody, the lights round the mouth of the own shoe.

## Checks

`tests/hot` rules, `tests/server` a match alone, with others, with twenty; leaving, cheating. `tests/client_hot` on a phone with one thumb.
`tests/sock` the ball as numbers and three matches, `tests/client_sock` on a phone, `tests/client_out` leaving, and taken down when far.
Pictures: `python tools/shot.py plays/hot --size 568x320 --scale 2 --strip 3` (a match), `plays/plays_kit` (the things).
Before a picture: `SCENE=sock lune run scripts/runtime/worker -- systems/plays/tools/dry.spec.luau` plays the scene without drawing it and says
for every picture where she, the ball and the holder are. A film waits an hour in the queue, this takes one minute.

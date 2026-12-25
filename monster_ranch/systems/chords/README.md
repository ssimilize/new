# Chords

Six of the thirty ways to get a monster (`design/wild/WAYS.md`): the ones that only work together. "Together" is always players, friends you set
down, or both, so each of them can be played alone.

| Way | Sign | What you do | Alone |
|---|---|---|---|
| `yawn` 29 | sleepers at night, a yawn floats from one to the next | stand in its way in the size that is next, hand it on to the one that never sleeps | yes |
| `braggart` 10 | a kitten with a sash on a molehill | three beats lost in its ring, and tapped all the same | one at a time |
| `earedCloud` 30 | a cloud with two ears (`systems/clouds`) | wring it out: who sat in it stays, in the coat of that weather | yes |
| `twinEgg` 21 | an egg with two hearts | one on each side, the same size, three gates | a child of the village takes the other side |
| `missingNote` 8 | a cushion that hums | three heights on three cushions; fetch whoever answers while they are kept | your friends are the notes |
| `exchange` 20 | five round a fire, one with a suitcase | leave one of yours there, show the guest three new things | yes |

## How it is made
- `shared/<Way>` pure rules and the row of `global.Chords` it draws from; `server/<Way>` chooses the place and checks; `client/<Way>` only draws.
  Server and client share nothing but that row. A new way: these three, a line in `WAYS` of `server/init`, one in `MODULES` of `client/init`.
- Each way: `Look(now)` every 5 s (who could have it near here), `Step(now)`, `Begin(player, line)`, `Where(player, land)` for its nightcap.
- When it opens: `Config.OPEN`; at once for whoever a cap sends (`Caps.Rose`). Clocks, rests and gifts are those of `Wild`.
- Everybody who helped gets one of their own. A slip costs a few seconds and nothing else.

## Good to know
- What is open for a player is worked out when something happens (a friend, a light, a cap, a way that ended) or when a rest or her hours of
  play are due (`look` in `server/init`), never in a sweep. The ways read that list.
- Fire, stage, molehill, puddle and whoever answers keep the tall grass away (`Land:Roof`): all of them are kittens.
- Braggart: a fight of the ring with kind `rival` and brains `proud` / `swagger`, added to `Ring.Brains.Rows` when the server starts. It picks the body
  yours beats, so losing takes thought. Losing without tapping (`real = false`) does not count.
- Exchange: yours leaves the team and stays on your list; `profile.Chords.guest` is written in the same step. Put it into the team, and it is back.
- Missing note: the chords are the same for everybody and for ever (`Note.CHORDS`). After six tries the cushions show the heights.

## Runs
`python tools/line.py chords + test chords --limit 900`, one way: `+ test chords/note`. Pictures: `+ shot chords/all --size 568x320 --scale 2 --strip 4 --limit 3000` for all six,
`chords/<yawn|braggart|eared|twin|note|exchange>` for one. `tests/Set` is the world of the pictures; its camera keeps out of trees and hills.

Where a way stands (`server/Sites`): flat, off the roads and at least 13 studs beside the rails, nothing wide overhead; in a land that is all
waves (Jelly) a little steeper, on the rails never. `tests/sites` looks at 60 of them: 56 lie as they should, none on the rails.

## Not built
The ones who own twins do not see them glow while both are online. The braggart takes one player at a time.

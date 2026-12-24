# Caps

Half the world has been asleep since the Baron took the Big. At every sunrise of the land (every 24 minutes) one nightcap flies up and hangs like a
kite over something she has never done; when she comes, it comes down and somebody is awake. Rules: `design/wild/NUMBERS.md` 21.1. Rows, their order,
what proves them and what they need: `content/Firsts.luau`. **A new thing to do is a row there and a place here; caps itself does not change.**

## When a cap flies
- The very first one two minutes after her house stands; at once for whoever had one before there were caps.
- Then at every sunrise at which none hangs, and at once when she leaves her ranch on a new real day (05:00 UTC). That one is the cap of the
  next sunrise brought forward: the sunrise after it brings none, also when she has come to it already. The sunrises of the days she was
  not here do not add up: the first cap of the day waits until she is out and can see it fly.
- It waits as long as it likes, also over night. She is there at 40 studs (and half her body): it comes down, played or not. Done without going there: down as well.
- Nobody knows for half a minute where its thing is: another one flies instead, and this one gets its turn again later.

## What others call
| Who | What | When |
|---|---|---|
| whoever owns a row that is no kind of `tasks` | `Caps:Register(id, function(player, land) return { x = , z = } end)` | in `Start`, not in `Init` (the order of optional ones is open) |
| `tasks` | `Caps:Awake(player, kind)` | before it offers, marks or begins a kind; false only for rows with `sleeps` |
| `tasks` | `Caps:Wake(player, kind)` | a house stamps beside the sleeper, or she joins somebody's game; the next sunrise then brings none |
| `home`, `hud` | `profile.Caps.woken`, topic `Woke { id, n }` | the caps on her line, the page in the book |
| anybody on the client | `Caps:Cap(id, parent)` -> `cap:At(cframe, scale)`, `cap:Destroy()` | a cap on a head (scale 1 = 2 studs wide) or on the line |

`fn` of `Register` gets the land where the row wants to be and, if it answers nil, is asked again without one: then anywhere. nil twice: the row is
skipped. It is asked when a cap is chosen and every five seconds while it hangs, so it may move. `Caps` belongs into `OptionalDependencies`.
Caps asks `Tasks:Ever(player, kind) -> boolean` (has she ever finished one of this kind) when she comes in, as soon as tasks has it.

## How it is made
One shape in three pieces that are only tinted: cloth, trim, and one of thirteen felt bands (`shared/Kit`, `Rules.band` maps the names of the patterns;
one nobody knows is dots). It is at least 30 pixels high (5 % of a large screen). From more than 320 studs away it is drawn at 320, as much smaller as it is
nearer, thread and all: the same picture, and no haze takes it. Pictures: `python tools/shot.py caps/kite --strip 3 --size 568x320 --scale 2`.

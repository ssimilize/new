# Caps

Half the world has been asleep since the Baron took the Big. At every sunrise of the land (`Lands.DAY`) one nightcap flies up and hangs like a
kite over something she has never done; when she comes, it comes down and somebody is awake. Rules: `design/wild/NUMBERS.md` 21.1. Rows, their order,
what proves them and what they need: `content/Firsts.luau`. **A new thing to do is a row there and a place here; caps itself does not change.**

## When a cap flies
- The very first one two minutes after her house stands; at once for whoever had one before there were caps.
- Then at every sunrise at which none hangs, and at once when she leaves her ranch on a new real day (05:00 UTC). That one is the cap of the
  next sunrise brought forward: the sunrise after it brings none, also when she has come to it already. The sunrises of the days she was
  not here do not add up: the first cap of the day waits until she is out and can see it fly.
- **Five minutes without anything new** (`QUIET`: no cap, first time, page, Hill, wonder, heart, step, new rival; `News.NEW`) and the next one does
  not wait for the sun: a sleeper's cap flies at once (like her stamping never more than one sunrise ahead), one of the endless row is **found**, see below.
  On seven evenings of 52 minutes, strolling through the meadow, there are never six minutes without one (`tests/news.spec`). What she has just come to has her for two minutes at least.
- A large thing (`opens`: care, giants, night, cup, dreams ..) has its cap only once it has **called** her (below); on that day it goes before all sleepers,
  and one that hung there makes room.
- Never somebody who is not there: rows whose moment comes and goes (hiccups, stowaway, on your back, the row at home, shadow, yawn, care) have a place only
  while it is there (`Places`), and those with `others` in `content/Firsts` only when somebody else is.
- It waits as long as it likes, also over night. She is there at 40 studs (and half her body): it comes down, played or not. Done without going there: down as well.
- Nobody knows for half a minute where its thing is: another one flies instead, and this one gets its turn again later.

## When nobody sleeps any more
The row goes on for ever: over what is most worthwhile for HER today (`shared/News` which, `server/Wants` what there is). A guest's wish, a wonder she has not
seen, a Hill she has never helped, a family she lacks or a way to one, a flag, a champion, a first time one of her three lacks, a page,
a look while its weather hangs, a golden thing, the camp fire of the day, a sleeper she has walked past,
tonight's giant when she has never met him, a need of a Hill she has never tended, a place she knows under a great weather she has never won it in,
a golden thing she knows in a body she has never touched it in, a page she has in a weather it has never seen, a family beaten the way it loves, the rule
of the cups while its patch is not on her belt, a toy she could build for the first time, a place hers would dream of, something she has not done for three days.

**It is never a list of chores.** One of them hangs in the sky with each sunrise. All others are found: a small cap low over something within 300 studs of where
she walks (`up.near`), not to be seen from afar, and gone when she is 480 away. The sun waits for it, not the other way round.
Of what is used up once (`News.STANDS`) two a day, from her thirtieth day on one (`News.DAILY`), however long she plays, so that there is some of it for months.
**Never longer than six minutes without one:** when a look round finds nothing, the next one, 20 seconds later, also takes what she has only not done *today*, as far as
she can see it (400 studs) and of the kind of the last one; the third looks past the daily limit. Counted out for 20, 45, 52 and 90 minutes a day:
`previews/reports/news.md`, `tests/year.spec`. Never the same kind twice in a row, never the same thing within thirty as long as there
is another, only what she can do now with the lights she has.

Such a cap has the id `news <kind> <what>` and looks like its kind; a place wears the cap its sleeper had. **Under it, on a pale disc as wide as the cap, hangs a picture** (`shared/Signs`): the
golden thing itself and the body to touch it with, the toy, the patch, a cloud in the colour of the weather. Never a word.
Pictures: `python tools/shot.py caps/signs --strip 4 --size 844x390`.

## What calls her
Once a real day `content/Opening.invite` is asked: the large things call one at a time, three own days apart, two lands seven (`NUMBERS.md` 22.25). `calls` = own
day of each, `call` = the one now, topic `Called`. What she has done by herself, and every land she has stood in, is ticked off. It closes nothing.
Five seconds after the cap of that morning it calls (`client/Invite`, loaded when the first one does): a letter flies up to her, opens and flies ahead to where
it is, or a light rises over the horizon there and stays until she has looked. **What it shows is a row in `shared/Calls.luau`**, put together from pieces the Kit has
already; whoever builds the thing may give it a better one. One she has not gone to calls again when she comes back, until the next thing calls.
A new large thing: a row in `content/Opening` (LIST and CALLS), one in `shared/Calls`, and in `content/Firsts` its row with `opens = "<id>"`: that is its cap.
Without that row it calls nobody. What comes and goes (a giant, a train) registers its place only while it is there or about to come: it calls when somebody can
get to it, and whoever comes too late has not been there.
Pictures: `python tools/shot.py caps/calls --strip 3 --size 568x320`.

## What others call
| Who | What | When |
|---|---|---|
| whoever owns a row that is no kind of `tasks` | `Caps:Register(id, function(player, land) return { x = , z = } end)` | in `Start`, not in `Init` (the order of optional ones is open) |
| `tasks` | `Caps:Awake(player, kind)` | before it offers, marks or begins a kind; false only for rows with `sleeps` |
| `tasks` | `Caps:Wake(player, kind)` | a house stamps beside the sleeper, or she joins somebody's game; the next sunrise then brings none |
| whoever knows one more thing to do | `Caps:RegisterNews(kind, function(player) return { { what = , x = , z = , worth = 0..1 } } end)` | the kind needs a line in `News.WORTH`, `LOOK` and `shared/Signs` |
| whoever shows a sign that ends or moves | `Caps:Coming(id, x, z)` | true: somebody runs to it, keep it; up to 90 s, once for each id (id = this thing this time). Caps do it themselves |
| anybody | `Caps:Call(player)`, topic `Called { id, day, x, z }` | who calls her, and where it is |
| `home`, `hud` | `profile.Caps.woken`, topic `Woke { id, n }` | the caps on her line, the page in the book |
| anybody on the client | `Caps:Cap(id, parent)` -> `cap:At(cframe, scale)`, `cap:Destroy()` | a cap on a head (scale 1 = 2 studs wide) or on the line |

Whoever has not registered is looked up in `src/server/Places.luau`: one line a row, read from the shared Config or the API of its system. The owner's
`Register` always wins, so it is worth it as soon as the place changes. `tests/places.spec` starts the whole server and names every row without a place.
`fn` of `Register` gets the land where the row wants to be and, if it answers nil, is asked again without one: then anywhere. nil twice: the row is
skipped. It is asked when a cap is chosen and every five seconds while it hangs, so it may move. `Caps` belongs into `OptionalDependencies`.
When she comes in, caps asks `Tasks:Ever(player, kind)` what she finished before there were caps.

## How it is made
One shape in three pieces that are only tinted: cloth, trim, and one of thirteen felt bands (`shared/Kit`, `Rules.band` maps the names of the patterns;
one nobody knows is dots). It is at least 30 pixels high (5 % of a large screen). From more than 320 studs away it is drawn at 320, as much smaller as it is
nearer, thread and all: the same picture, and no haze takes it. Pictures: `python tools/shot.py caps/kite --strip 3 --size 568x320 --scale 2`.

# The weather is hers (what is new in the second week)

Decided 24 Dec 2026, 18:50Z, after the fifth simulation (`NUMBERS.md` 18). System `clouds`, lane `tools`.

**In one sentence:** a monster as big as a hill reaches the clouds, and they are her balls of wool; what she soaks one in
rains down on the whole land, and for four minutes every wild one there wears it.

**Why this:** the own hill comes about hour 4, and after it nothing new came for a week. Being a hill was a view, now it is a
job for everybody else: the big one makes the weather, the small ones run and win golden friends in it. Nearly all of it
exists: ten great weathers with sky and sound (`land`), ten looks on every monster (`content/Coats`), eggs that take the look
(`nests`), `Land:SetWeather`. New is only the ball of wool.

## What one does

Three clouds hang over every open land, 130 studs high, 60 wide, made of the land's own stuff (ink outline, cotton with a
thread hanging out, a bag of jelly). They drift. They have a face and sleep. A white one is empty.

| She (a hill with a rider) | what happens |
|---|---|
| **tap** a cloud in reach | she bats it: it rolls through the sky like wool, bounces off hills and off the rim of the land, comes to rest after 5 s. A toy; needs no reason |
| **hold** | she takes it between her paws, one at a time, and walks about with it |
| goes to the right place with it | for 8 s it **drinks**: the colour rises in it from below like in a glass, and its face knows (it shivers, blushes, sniffs, hiccups) |
| **tap** with a full one in her paws | she **wrings it out.** That is the picture of the second week |
| tap with a white one | a shower on whoever stands below: footprints fill (`WAYS.md` puddle), everybody shakes |
| hold again | she lets it float |

**One prompt at a time, as everywhere.** Kittens, horses and houses cannot reach one; a cloud never comes down to them.

## What fills a cloud: ten finds, no list

| Weather | what she does with it | where in the first release |
|---|---|---|
| rainbow | stands in water up to her belly with it, by day | the pond, the lagoon |
| golden | holds it up against the **low** sun (6 to 8, 17 to 19 o'clock) | anywhere |
| shadow | the same at **noon** (11 to 13) | anywhere |
| aurora | the same against the **moon** (22 to 2) | anywhere |
| frost | stands on the back of a sleeping Hill with it: up there it is cold | nine sleeping Hills |
| ember | holds it into the smoke of a camp | the camps of the rivals |
| candy | rolls it through a field of blossoms: candy floss | one field in each land (a row, land places it) |
| thunder | bats one white cloud into another | anywhere |
| comet | keeps it in the air at night: three taps before it comes to rest, each higher; the third knocks a star loose | anywhere |
| prism | bats a full one into another full one of a different weather | anywhere |

Whoever has found *golden* will try noon and night by herself; whoever has seen thunder will try it with full ones. Near the
right thing the cloud looks there. The last page of the book shows ten empty clouds; what one has made once is drawn in.

**Two hills on one cloud** (both hold it): it grows to double its size and rains eight minutes instead of four. So a friend with
a hill is worth asking.

## What rains

- `Land:SetWeather(land, coat, 240)`. From the cloud outward **a front runs over the land in 8 s**, a wall of colour one sees
  coming; every wild one it passes wears that look, one after the other. After 240 s the look falls off again.
- **Who is won while she wears it, keeps it** (book: this look on this page). A fight that began in gold ends in gold.
- An egg on a back takes the look after a whole minute, as before. Works at home take their note "the right weather" from it,
  if the giant lies in this land.
- It holds for the sky's own weathers too: they are the same on every server and every land has its three.
- **The catch:** she needs all eight lights to do it, and then the other two are kittens. Whoever wants one of the golden ones
  has to pour her lights back and ride down, and has four minutes. *Who should be big now?*

**Thanks.** Whoever wins a look that is new to her book in a weather somebody made sends a heart up to the maker: both see it fly.

**It sews.** The same win sews a quarter of a heart at the patch of that land, at most eight in a land, in the weathers of the sky too
(`NUMBERS.md` 19.1). So a day of golden friends brings the land's own Hill closer.

**The first one comes by herself.** The first time a great weather runs over a player whose book has no look yet, the nearest wild one
of a family she lacks, one she could win now, runs towards her as soon as the front has passed it. Nobody has to tell her what gold means.

## Numbers

- Reach: 70 studs from her head to the middle of the cloud, flat. Bat 60 studs/s, at most one a second. Wring 1.2 s.
- A made weather cannot be changed while it rains, and the same land takes the next one 240 s after its end. Other clouds may be
  filled meanwhile. After wringing the cloud is white.
- Pays 60 stars once a game day and land; each thanks 20, at most ten a weather. The first of each of the ten: a scarf of that
  weather for the hero; 10, 30 and 100 thanks: rain cape, thunder drum, crown of all weathers (`content/Wardrobe`, new kind
  "sky", 13 pieces, lane wear).
- **After every gong:** 90 s after a Hill has got up (the photo is over) it wrings out a cloud itself, its own weather, four
  minutes. Rows: Toon golden, thunder, rainbow; Plush frost, shadow, aurora; Jelly candy, comet, ember. No Hill knows prism.
  So the first evening has its first golden friend at minute 34, and a gong is worth riding to for everybody.
- In the giant minute of the first evening a cloud hangs right there: with borrowed lights one may bat it as well.

## Contract

```
Depends on big, mount, land, hills.   Must not give looks itself: wild and nests read Land:Weather.
Actions  Bat { cloud, dx, dz } 2      Take { cloud } 2      Wring {} 1      Drop {} 2
Events   Wrung { cloud, land, coat, user, x, z } to all      Heart { from, coat } to the maker and to her who sends it
Topics   Made { land, coat, first }      Thanked { n }
G  clouds = { [id] = { x, z, vx, vz, at, full = coat | false, by = { user } , drinks = { coat, since } | false } }
P  made = { [coat] = n }, thanks = n
Server   Rain(land, coat, x, z, seconds, user?)  hills and the gong call it       Made(player, coat) -> n
Client   Held() -> id | nil
```

Where a cloud is follows from the row and the time, the same on both sides; one row is sent when somebody touches it, nothing
in between. The server checks size, reach, hour, water, smoke and blossoms itself. What a cloud can be soaked in are rows
(`content/Skies.luau`): a new weather needs no code.

Others: **wild** hears `Weather` and dresses its members when the front has reached them; `Wild:Get(key).coat` is the look, and
`Friends:Join` gets it. **stuff** says how thirty monsters change their look within 8 s on a phone (no new texture for each).
**hills** calls `Clouds:Rain` 90 s after a Hill stands. **land** paints the front and places one field of blossoms a land.
**nests**: a new wish "a certain sky", its bubble stands as high as a house, so that a hill sees from above who wants what.

## Done when

1. Spec: ten recipes each by a bot, each also at the wrong hour or place (nothing happens, the cloud looks puzzled), twenty
   players and nine clouds, nobody smaller than a hill can touch one, no weather over a weather.
2. Pictures at 568 x 320: a cat as tall as a hill with a cloud between her paws; the wringing; the golden front in the middle of a
   meadow with one half golden, one half not; a storm seen from three lands away.
3. In Studio: thirty wild ones change within 8 s without a dropped picture at quality 3.

# Warm: all for one

Every sixth gong (114 minutes) a small grey kitten sits on the square of one open land after the other, under a thin blanket and a cloud of her own, and
shivers. The whole server warms her with its lights. When she is warm she stands up and calls for a minute, and then she grows for twelve seconds:
horse, house, hill, through the clouds. Whoever was near her is carried up on her head, for ten minutes. Page: `design/wild/MORE.md` 6.

| File | What |
|---|---|
| `shared/Config` | all numbers, and where she sits in each land (`STANDS`) |
| `shared/Hour` | the rules of the hour, pure: who gives, how warm, what comes next |
| `shared/Ride` | the growing and everything up there, pure: her size and feet at any moment, the way up and down, clouds, ears, the shoal |
| `shared/Form`, `shared/Fur` | her shape as numbers (what is solid, where the ground of her head is) and her colour at every warmth |
| `shared/Kit` | her sixteen pieces, blanket, cloud, ice, flowers, star fish |
| `server` | gives, calls, carries, pays; her head is a frame of `Mount` (`warm_head`) |
| `client/init` | from afar: the mark, her cloud over the roofs, the star over the land; under 6 KB |
| `client/Place` | her, the ice and the flowers, my hand · `client/Grow` the twelve seconds and the way down · `client/Top` everything on her head |

Give a light: slide up on her, tap her, the key that makes one larger, or the button. On the clouds one only walks: they throw. The tuft beside an ear
throws one to its tip, and down it goes.

## Decided here

- **Whoever has helped her in this hour, or has a hand on her while she calls, goes up**, from as far as 165 studs. Nobody else is taken: he was not asked.
- Whoever comes late, or only stood there, lays a hand on her paw and is lifted up; each gets a seat of his own, and the ride counts for him, too.
- **A glow is a share of what was wanted when it was given.** Who joins or leaves never makes her colder.
- The windows of the land give up to 60 %, but only while a player has given one in the last eleven minutes: whoever begins is followed. Alone it
  takes about 55 minutes, and what is missing is there at the next hour, in the next land.
- It is the same cat in every land. Her fur is painted in light and shade only, its colour comes from her warmth. One body from 5.5 to 430 studs, no light
  of its own.
- **Every touch is answered**, at once and as large as whoever touches (`Place:_stroke`): a wave of warmth, hearts (over his own head when he is a house), a
  purr, an ear. There is a button as long as she can be reached, also while a hand rests and while she sleeps; then it only strokes.
- After a touch the buds round her show what is missing: grey and small are the lights she still wants.
- **Once she is warm she comes first** (`Hills:Claim`, `{ first = true }`): at once when no giant is up and nothing has been called, else right behind it. She
  asks again only when a giant has gone home; whoever asks gives up the place that he had. Measured by `labs/warm/wait.spec.luau`.
- Warm, but a giant is about ("soon"): after a touch the ring of flowers is a clock, and she looks up to the sky.
- **All her lights in her own body?** Then the kitten gets one of those: she becomes one size smaller, and the light that comes free flies.
- **She grows backwards:** her front paws stay where they were, her back goes into the meadow (`TAKEN.md`).
- She grows in six breaths, not evenly: each one holds still long enough to be seen.
- Everybody comes down on a star, to where she looks (620 studs, dry ground, this land); else beside the kitten.
- The shoal swims in three rings. A kitten reaches the inner one; the great stars far out want a house or a hill, and count as two and as three.
- When she is not warm after an hour she curls up and sleeps as warm as she is.
- The star over the land has as many points as there were helpers (24 are drawn at most) and stands there a game day.
- Pay (130 stars a minute of play): a glow 43, six a game day; the ride 433, once a game day; a star fish 65, twelve a game day.

## Good to know

- Speeds of `Mount:Fling` and `Mount:Seen` are those of the world, also on her head; places of `Ride` turn with her. In Toon both are the same, so test
  in Jelly.
- A land that opens needs a row in `STANDS`; `lune run labs/warm/map <land>` shows where there is room.
- Stills without a slot: `lune run labs/warm/see build/warm.json` (with `up toon`: the growing, on her true place), then `python labs/warm/view.py build/warm.json build/shots/warm.jpg`.

## Runs

`bash labs/warm/spec.sh systems/warm/tests/<hour|server|client_warm>.spec.luau`. Pictures: `python tools/line.py warm + shot warm/<square|rise|top> --size 568x320 --scale 2 --strip 3`.

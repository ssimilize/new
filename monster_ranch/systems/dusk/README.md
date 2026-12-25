# Dusk

At every third sunset (72 minutes) a giant out of a dream comes over the horizon, stands in the field of blossoms of an open land and has three wishes. Each is for another size of body, and one sees which by what grows out of the ground around him. Then he is happy for a minute, in his own way, and goes back over the horizon. Whoever has helped gets 150 to 500 stars and a piece of his world for the home.

## The five

The seed of the evening chooses among those whose day has come (`Visit.who`), never the same twice in a row. By the outline alone one knows from afar who it is.

| Giant | From day | Outline | Character | Wishes, in this order | How he is happy | What he brings (six each, `gifts`) |
|---|---|---|---|---|---|---|
| **King Pudding** | 7 | a bell with a crown | proud, wobbles when he talks | cherry, tower, and one of race, wobble and hug, in any order | jumps, everybody flies | sweets |
| **Calico kitten** | 14 | tall and thin, two ears, a neck like rubber | wild, then asleep at once | **mouse**; cherry, race or wobble; **cradle** | pats the ground with both paws and grows | wool, beds, toys |
| **Lamp fish** | 28 | a round fish under a lamp that shines over the hills | afraid of the dark | **glow**; cherry or hug; **shade** | swims in circles through the air, one floats behind him | lamps, sea |
| **Kraken** | 42 | low and wide, eight arms, a very small hat | wants to do everything at once | **skip**; wobble or hug; **juggle** | a wave runs round along his arms, each slaps the ground | sea, splashing |
| **Five sheep in one coat** | 56 | a stout gentleman with a top hat | sure that nobody notices | **leap**; cherry or race; **thump** | the coat flies up, they fall apart and hop, each for herself | wool, clouds |

## The wishes

| Wish | Body | What stands there | What one does |
|---|---|---|---|
| cherry | kitten | six cakes, one is ticklish | find under which it is, twice (four times from four players on) |
| race | horse | a star that runs round him | gallop with it |
| wobble | house | eight seats | stand on one and wobble with him |
| tower | house | three wafers before him, two when somebody is alone | a house on each: they rise until the three together are as tall as he is. Friends one has set down count; whoever holds the foot of it helps |
| hug | hill, or eight lights together | one great biscuit | be as large as he is |

Each of the four younger ones has two that nobody else has (`shared/Own`, drawn by `client/Own`), one for small bodies and one for large ones:

| Wish | Whose | What one does |
|---|---|---|
| mouse | kitten | her paw hangs over you: run, so that it comes down beside you |
| cradle | kitten | two hands hold her thread: one as large as a hill AND one as large as a house, at the same time (from eleven lights on one does both with a friend; whoever cannot gets the tower) |
| glow | fish | be large to gather light, then small at once: it all flies up into his lamp |
| shade | fish | stand between his lamp and the cloth so that the shadow fits: size times distance |
| skip | kraken | one arm turns over the grass like a skipping rope; jump |
| juggle | kraken | sit small under the ball and grow when it touches: it goes up again |
| leap | sheep | be as large as the print says, and a sheep of that size jumps over you |
| thump | sheep | come down on the pad of the seesaw: the larger you are, the higher all five fly |

What does not count is in the specs: flying over it, standing there large all the time, being beside it.

- Rules `shared/Visit`, wishes `shared/Wishes`, numbers `shared/Config`. Server: who is there, thanks. Client: `Figures/King` (his body and his sweets are copies from `world_sugar`, which the open world does not have: `shared/Kit`, `shared/Sweet`), `Table` (what stands round him).
- He asks `Hills:Claim` for his time once, 20 minutes ahead (`BOOKS`), because gongs, wonders and the train are told ten minutes ahead; people hear of him one minute ahead (`TOLD`). A wonder due at the same time moves behind him (up to about 38 minutes, `tests/clock.spec`). If he would come ten minutes late (`LATE`) he stays away and gives the time back; the same when somebody turns the clock.
- If nobody can fulfil a wish he helps himself after 72 seconds and goes on.
- Whoever ran along for more than 40 studs while a wish was being fulfilled is thanked too, so that nobody of twenty goes home without thanks.
- A giant is a row in `shared/Config`, a way of being happy in `shared/Joy` (server and client count the same beats), a figure in `client/Figures`, pieces in `shared/Kit` with a prefix of his own, and a day in `content/Opening` (GIANTS). Only the one who comes is ever loaded. Kraken and sheep are copies from `world_pirate` and `world_meadow`, which the open world does not have.
- Stills without a slot: `lune run labs/hollow/giant kraken build/giant.json [far,comes,calm,skip@11,joy@4,...]`, then `python labs/hollow/giant.py build/giant.json build/shots/giant.jpg`. Film: `python tools/line.py dusk + shot dusk/kraken --strip 3 --size 568x320` (scenes king, kitten, angler, kraken, sheep: the true rules with bots).
- Decided here: the visit lasts five to seven minutes, not fifteen, so that it fits between two gongs. "Ten minutes on his back" is his jumping. Cherry and tower every time (D164) hold for the king only; the others have one wish for small and one for large bodies every time instead. The four come on day 14, 28, 42 and 56.

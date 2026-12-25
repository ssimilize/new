# Dusk

At every third sunset (72 minutes) a giant out of a dream comes hopping over the horizon, stands in the field of blossoms of an open land and has three wishes: the cherry and the tower every time (D164: he comes from day 7 on, to players with five to eight lights), and one of the others. Each is for another size of body, and one sees which by what grows out of the ground around him:

| Wish | Body | What stands there | What one does |
|---|---|---|---|
| cherry | kitten | six cakes, one is ticklish | find under which it is, twice (four times from four players on) |
| race | horse | a star that runs round him | gallop with it |
| wobble | house | eight seats | stand on one and wobble with him |
| tower | house | three wafers before him, two when somebody is alone | a house on each: they rise until the three together are as tall as he is. Friends one has set down count; whoever holds the foot of it helps |
| hug | hill, or eight lights together | one great biscuit | be as large as he is |

Then he is happy: for a minute he jumps every three seconds, and everybody near flies with him. He goes back over the horizon. Whoever has helped gets 150 to 500 stars and a piece of his world for the home.

- Rules `shared/Visit`, wishes `shared/Wishes`, numbers `shared/Config`. Server: who is there, thanks. Client: `Figures/King` (his body and his sweets are copies from `world_sugar`, which the open world does not have: `shared/Kit`, `shared/Sweet`), `Table` (what stands round him).
- `Hills:Claim` keeps gongs and wonders out of his time; if he would come ten minutes late he stays away.
- If nobody can fulfil a wish he helps himself after 72 seconds and goes on.
- **Two giants, by turns:** King Pudding, and the calico kitten of the Toy Room with her ball of wool (`Figures/Kitten`: a chain of links, so she gets as long as the
  tower beside her; she turns on her bottom after the clockwork mice). What stands round a giant is his own (`things` in Config): sweets for him, for her drums, tin mice, boxes with a bow, blocks, a
  cushion. The next one is a row there and a figure. Stills without a slot: `lune run labs/hollow/giant kitten build/giant.json`, then `python labs/hollow/view.py build/giant.json giant build/shots/giant.jpg`.
- Decided here: the visit lasts five to seven minutes, not fifteen, so that it fits between two gongs. "Ten minutes on his back" is his jumping.

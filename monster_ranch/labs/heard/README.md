# Heard: the powers and the light as a film with sound

The real pictures of the ring (`systems/ring`, drawn by the mock, ten a second) and the sounds of `core/client/Stage/Duels.luau` and
`Golden.luau` at the same seconds. Made for the ear of the owner: no Studio needed, but it is not the real engine either.

```sh
for p in a b c; do python tools/shot.py labs/heard/$p.luau --size 480x270 --scale 1 --strip 0; done
lune run audio/studio/score heard && python audio/studio/render.py heard && python labs/heard/film.py     # build/heard/powers.mp4
```

Two sounds a power: it goes with this beat (`ring.ready`), and the hit half a second later (`clash` and `ring.power`). Then one, three and
eight lights fly over (`light.pour`).

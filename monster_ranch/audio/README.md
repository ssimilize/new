# audio

Music, voices and noises are code: `core/client/Stage/{Songs,Music,Band,Instruments,Sounds,Voices,Rooms,Samples}.luau`, played from slices of the
sound files every Roblox client already carries. Nothing is uploaded. What a person still has to judge by ear: `tools/listen.md`.

`studio/` hears them without Roblox. The score comes from the real Band and Sound on a clock of its own; the renderer uses the same lines for loudness,
pitch and filters as the game (`Samples.plan`, `level`, `bent`).

```sh
lune run audio/studio/score songs            # build/score/<song>.json: home, roll, climb, fever, top, dive, landing; `songs dreams`: the nine of the dreams
python audio/studio/judge.py songs toon foil # build/listen/<song>.wav and .png (every bar), loudness of every part, is the tune clear, its key
python audio/studio/judge.py harmony         # rubs of a semitone, how much of the tune comes back
lune run audio/studio/score takes toon       # eight launches in a row
lune run audio/studio/score lift             # nine worlds, one gate after the other
lune run audio/studio/score instruments && python audio/studio/tune.py    # one loudness for all instruments, written into the table
python audio/studio/level.py                 # one loudness for all climbs, written into the songs
python audio/studio/render.py lift           # only the wav
lune run audio/studio/score flight           # one flight with everything a player does; `flight 1` on a weak phone
python audio/studio/judge.py masking flight  # how far every effect stands out of the music, on a phone
lune run audio/studio/score sounds && python audio/studio/shelf.py        # every effect on its shelf of loudness, written into Sounds.luau
lune run audio/studio/score jokes && python audio/studio/jokes.py            # the 48 own sounds of tricks and finales: clean, on their shelf, how alike; --shelf writes Jokes.luau
lune run audio/studio/score awakes && python audio/studio/jokes.py awakes    # the same for the hero's awakenings, Awakes.luau
lune run audio/studio/score show && python audio/studio/judge.py stands      # is every joke heard over the music, on a phone
python audio/studio/page.py                # one page on which all of them can be clicked, for the owner's Pagebox
lune run audio/studio/score sizes && python audio/studio/jokes.py sizes      # what depends on a body (Sizes.luau); also growls and wilds (Wilds.luau); --shelf writes SizesShelf.luau
lune run audio/studio/score ring toon        # the music of a fight; `ground toon`: the song of a land for four bodies, at night, in dreams; `works`: home
lune run audio/studio/score ten && python audio/studio/open.py             # the ten sounds of the open world on one page, for the owner
lune run audio/studio/score throats && python audio/studio/throats.py     # one loudness for all throats, written into Voices.luau
lune run audio/studio/score voices           # 36 lines at four weights; `voice staticat`: all she says
lune run audio/studio/score air              # every place without music, then the wind of a flight
python audio/studio/actions.py               # CALLS.md: every call in the game that makes a sound, and names nobody has
```

`ACTIONS.md` says what a player does and what answers, `CALLS.md` where in the code. Render one wav at a time: long ones need much memory.

Not in the renderer: what the engine's own echo, reverb and limiter do exactly (they are imitated), and public sounds by number.

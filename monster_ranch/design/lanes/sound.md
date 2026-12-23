Read `design/lanes/README.md` first; it wins where this page says something else (you commit your own files, you may use helpers).

# Lane `sound`: the music, the voices, every noise

Model Opus 5.6, effort high: half of the feeling, made from nothing but code and the sound files every Roblox client already carries; nothing may be uploaded.

**Yours:** `core/client/Stage/{Audio,Band,Beat,Instruments,Music,Samples,Sound,Sounds}.luau`, `core/client/Stage/Songs/**`, `audio/**`, `tools/listen.md`, the specs `StageMusic*`.

You cannot hear, so measure: songs and sounds can be rendered to `build/listen/*.wav` on this PC (see `tools/listen.md` and `audio/README.md`); write yourself the tools you need to judge them (spectrum, loudness, onset grid, key, dissonance, masking of effects by music, a picture of every bar) and compare with how good game music is built.

1. **Nine songs worth humming**: each with a melody a child can sing after two flights, sections for home, roll before the bang, climb, fever, top, dive and landing that change on the bar while the game plays, variations so that the tenth flight is not the first, and its own instruments for its world (toy piano and kazoo, water and marimba, wood blocks, music box and hand claps,
   fairground organ, harp and flute, ragtime with crackle, humming choir, glass and space). Gates change songs on the beat; keys are chosen so that this sounds like a lift.
2. **Voices** for all 36 lines: happy, asks, eats, effort, giggle, snore, proud, surprised, sad for one second; one voice grows with the weight from a squeak to a mountain's hum; a giant whispers when she is close. They sing along with the band on the beat.
3. **Every action its sound**, in tune with the song that plays: catches climb the scale, chains harmonise, a miss is funny and never punishing. Go through all calls of `Stage.Sound`, `Stage.Moment` and `Buzz` in `systems/` and make a table: what has none, what is dull, what is too much. Loudness and priorities so that a full fever is still clear on a phone speaker.
4. **Rooms**: the ranch in the morning, evening and night, each world's air, wind by speed, the quiet at the top.

Then: `design/lanes/requests/sound.md`: which twenty sounds would gain most from real recordings or uploads, with exact wishes, for the owner to decide.

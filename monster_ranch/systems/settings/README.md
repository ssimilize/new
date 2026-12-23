# Settings

What the player prefers, and the fan of round buttons behind `More` (HUD, left, order 4).

**One place for the truth**: `ctx.Prefs` (core/client/Prefs). The client puts the save into it once; from then on every change of
`Prefs` is sent, 0.6 s after the last one, whoever made it. Only what differs travels. A lost message is sent again after 4 s.

| Save | Prefs | |
|---|---|---|
| `music`, `effects` | Music, Effects | 0 to 1, in hundredths |
| `buzz`, `left`, `motion` | Haptics, LeftHanded, Motion | |
| `quality` | Auto and Quality | 0: the game measures and chooses; what it chose is never saved |
| `language` | Language | en, es, pt |

A key that is missing was never touched: then the device decides (language, reduced motion).

**The fan** (`src/shared/Config.luau`, `FAN`): medals, photo, wardrobe, season, shop, settings. A button is there as soon as the
client of that system runs. Nothing to register: its `OpenMore()` is called, or its first screen opens. With `MoreNew() -> boolean`
(Live-aware) the button wobbles once. More than three buttons stand on two arcs, so no name covers another.

`More` has no name under it: on a phone of 568x320 there is no room for a fourth one.

**Specs**: rules, server (kept over a rejoin, refuses nonsense, a hammering client), client (every switch, a turned knob is one
message, half of all calls lost, three languages, ten rounds without a leak). **Picture**: `settings_more`.

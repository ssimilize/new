# Every call that makes a sound

Written by `python audio/studio/actions.py`; what the player does and hears is in ACTIONS.md.

Asked for, but nobody has it: systems/work/src/shared/Places.luau:278 sound horn.

There, but nobody asks for it by name yet: back, call, power.blackhole, power.bloom, power.bolt, power.bubble, power.cloud, power.comet, power.copy, power.echo, power.float, power.lasso, power.slam, power.updraft, release, step.heavy, step.light, topple, work.

## bag

| where | in | call | sound |
|---|---|---|---|
| [init.luau:106](../systems/bag/src/client/init.luau#L106) | Bag.Start | `Sound:Play("pick", { volume = 0.6 })` | pick |

## band

| where | in | call | sound |
|---|---|---|---|
| [Hud.luau:24](../systems/band/src/client/Hud.luau#L24) |  | `Band:Open()` |  |
| [Lead.luau:63](../systems/band/src/client/Lead.luau#L63) | Lead:_tap | `Sound:Play("squeak", { volume = 0.4 })` | squeak |
| [Lead.luau:67](../systems/band/src/client/Lead.luau#L67) | Lead:_tap | `Band:Hit(if quality == 3 then "crash" else "tom", { gain = 0.5 })` |  |
| [Lead.luau:68](../systems/band/src/client/Lead.luau#L68) | Lead:_tap | `Buzz(if quality == 3 then "medium" else "light")` |  |
| [Lead.luau:73](../systems/band/src/client/Lead.luau#L73) | Lead:_tap | `Sound:Play("cheer", { volume = 0.5 })` | cheer |
| [Lead.luau:184](../systems/band/src/client/Lead.luau#L184) | Lead:Record | `Sound:Play("ready")` | ready |
| [Player.luau:5](../systems/band/src/client/Player.luau#L5) |  | `Band:Another()` |  |
| [Stage.luau:250](../systems/band/src/client/Screens/Stage.luau#L250) | build | `Band:Go()` |  |
| [Stage.luau:252](../systems/band/src/client/Screens/Stage.luau#L252) | build | `Band:Conduct()` |  |
| [Show.luau:121](../systems/band/src/client/Show.luau#L121) | Show:_come | `Sound:Play("jump", { at = from, line = seat.line, kg = seat.kg, volume = 0.6 })` | jump |
| [init.luau:104](../systems/band/src/client/init.luau#L104) | look | `Band:Guest(nil)` |  |
| [init.luau:109](../systems/band/src/client/init.luau#L109) | look | `Band:Another()` |  |
| [init.luau:110](../systems/band/src/client/init.luau#L110) | look | `Band:Guest(player)` |  |
| [init.luau:219](../systems/band/src/client/init.luau#L219) | open | `Band:Hit(if hit.hit == 3 then "crash" else "tom", { gain = 0.35 })` |  |
| [init.luau:224](../systems/band/src/client/init.luau#L224) | open | `Sound:Play("record", { volume = 0.7 })` | record |
| [init.luau:251](../systems/band/src/client/init.luau#L251) | open | `Band:Open()` |  |
| [init.luau:259](../systems/band/src/client/init.luau#L259) | open | `Band:Guest(nil)` |  |
| [init.luau:267](../systems/band/src/client/init.luau#L267) | open | `Band:Open()` |  |
| [init.luau:274](../systems/band/src/client/init.luau#L274) | Band:Open | `Band:Go()` |  |
| [init.luau:287](../systems/band/src/client/init.luau#L287) | Band:Go | `Band:Conduct()` |  |
| [init.luau:292](../systems/band/src/client/init.luau#L292) | Band:Conduct | `Band:_parts()` |  |

## big

| where | in | call | sound |
|---|---|---|---|
| [Touch.luau:132](../systems/big/src/client/Touch.luau#L132) | Touch:_grab | `Sound:Play("light", { count = hold.size + 1, volume = 0.5 })` | light |
| [Touch.luau:133](../systems/big/src/client/Touch.luau#L133) | Touch:_grab | `Buzz("light")` |  |
| [init.luau:165](../systems/big/src/client/init.luau#L165) | Big:Nod | `Sound:Play("size.no", { body = Big:Size(thing.key, thing.natural) })` | size.no |
| [init.luau:234](../systems/big/src/client/init.luau#L234) | Big:Lend | `Sound:Play("size.no", { body = 0 })` | size.no |
| [init.luau:244](../systems/big/src/client/init.luau#L244) | Big:Lend | `Sound:Play("light", { count = now })` | light |
| [init.luau:250](../systems/big/src/client/init.luau#L250) | Big:Lend | `Sound:Play("size.no", { body = 0 })` | size.no |
| [init.luau:337](../systems/big/src/client/init.luau#L337) | fly | `Sound:Play("lights", { count = Big:Free(), was = Big:Free() + n })` | lights |
| [init.luau:348](../systems/big/src/client/init.luau#L348) | fly | `Sound:Play("light", { count = math.clamp(arrived, 1, 12) })` | light |
| [init.luau:441](../systems/big/src/client/init.luau#L441) | Big.Start | `Sound:Play("light", { count = math.ceil(left), volume = 0.25, at = thing.at })` | light |

## chain

| where | in | call | sound |
|---|---|---|---|
| [Brick.luau:52](../systems/chain/src/client/Brick.luau#L52) | Brick.face | `:Sound("squeak", 1.2, 0.5)` | squeak |
| [Row.luau:112](../systems/chain/src/client/Row.luau#L112) | Row:_note | `Sound:Play("wood", { at = piece and piece.At.Position, pitch = pitch, volume = vo...)` | wood |
| [Row.luau:160](../systems/chain/src/client/Row.luau#L160) | Row:_mark | `Sound:Play("land", { at = foot, pitch = OCTAVE[size + 1], volume = 0.5 + size * 0...)` | land |
| [Row.luau:215](../systems/chain/src/client/Row.luau#L215) | Row:Up | `Sound:Play("rewind", { volume = 0.6 })` | rewind |
| [Row.luau:238](../systems/chain/src/client/Row.luau#L238) | Row:Step | `Sound:Play( "giggle", { at = piece.At.Position, pitch = OCTAVE[last.size + 1] ^ 0...)` | giggle |
| [init.luau:110](../systems/chain/src/client/init.luau#L110) | laugh | `Sound:Play("giggle", { at = at, pitch = 0.35, volume = strong })` | giggle |

## decor

| where | in | call | sound |
|---|---|---|---|
| [Chest.luau:70](../systems/decor/src/client/Screens/Chest.luau#L70) |  | `Sound:Play("unlock", { pitch = 1.1 })` | unlock |
| [Build.luau:229](../systems/decor/src/client/World/Build.luau#L229) | Build:_aim | `Sound:Play("tick", { pitch = 1.1 + 0.02 * ((x + z) % 5), volume = 0.4 })` | tick |
| [Build.luau:230](../systems/decor/src/client/World/Build.luau#L230) | Build:_aim | `Buzz("light")` |  |
| [Build.luau:259](../systems/decor/src/client/World/Build.luau#L259) | Build:_lift | `:Sound("pick")` | pick |
| [Build.luau:340](../systems/decor/src/client/World/Build.luau#L340) | Build:Turn | `Sound:Play("whoosh", { pitch = 1.5, volume = 0.4 })` | whoosh |
| [Build.luau:371](../systems/decor/src/client/World/Build.luau#L371) | Build:Put | `Buzz("medium")` |  |
| [Build.luau:411](../systems/decor/src/client/World/Build.luau#L411) | Build:Away | `:Sound("pop", 0.7)` | pop |
| [Troupe.luau:263](../systems/decor/src/client/World/Troupe.luau#L263) | Troupe:Pop | `:Sound("land", 1.2, 0.6)` | land |
| [Troupe.luau:264](../systems/decor/src/client/World/Troupe.luau#L264) | Troupe:Pop | `:Sound("pop", 0.9)` | pop |
| [Kit.luau:67](../systems/decor/src/shared/Acts/Kit.luau#L67) | Kit.slide | `:Sound("slide")` | slide |
| [Kit.luau:182](../systems/decor/src/shared/Acts/Kit.luau#L182) | Kit.swing | `:Sound(if index % 2 == 0 then "whoosh" else "creak", 0.9, 0.4)` | whoosh, creak |
| [clay.luau:10](../systems/decor/src/shared/Acts/clay.luau#L10) |  | `:Sound("whoosh", 0.7)` | whoosh |
| [clay.luau:19](../systems/decor/src/shared/Acts/clay.luau#L19) |  | `:Sound("surprised", 0.8)` | surprised |
| [clay.luau:54](../systems/decor/src/shared/Acts/clay.luau#L54) |  | `:Sound("land", ({ 1, 0.75, 1.5 })[hit[2]], 0.8)` | land |
| [clay.luau:63](../systems/decor/src/shared/Acts/clay.luau#L63) |  | `:Sound("bang", 0.6, 0.8)` | bang |
| [clay.luau:71](../systems/decor/src/shared/Acts/clay.luau#L71) |  | `:Sound("creak", 0.7)` | creak |
| [clay.luau:83](../systems/decor/src/shared/Acts/clay.luau#L83) |  | `:Sound("pop", 0.8)` | pop |
| [clay.luau:91](../systems/decor/src/shared/Acts/clay.luau#L91) |  | `:Sound("splat", 0.8)` | splat |
| [clay.luau:116](../systems/decor/src/shared/Acts/clay.luau#L116) |  | `:Sound("fire", 1, 0.6)` | fire |
| [clay.luau:126](../systems/decor/src/shared/Acts/clay.luau#L126) |  | `:Sound("bell", 1.8)` | bell |
| [clay.luau:146](../systems/decor/src/shared/Acts/clay.luau#L146) |  | `:Sound("eat")` | eat |
| [clay.luau:166](../systems/decor/src/shared/Acts/clay.luau#L166) |  | `:Sound("purr", 0.6)` | purr |
| [clay.luau:172](../systems/decor/src/shared/Acts/clay.luau#L172) |  | `:Sound("pop", 0.6 + 0.12 * index)` | pop |
| [clay.luau:184](../systems/decor/src/shared/Acts/clay.luau#L184) |  | `:Sound("proud", 0.8)` | proud |
| [clay.luau:195](../systems/decor/src/shared/Acts/clay.luau#L195) |  | `:Sound("bang", 0.8)` | bang |
| [clay.luau:215](../systems/decor/src/shared/Acts/clay.luau#L215) |  | `:Sound("giggle", 1.3)` | giggle |
| [clay.luau:218](../systems/decor/src/shared/Acts/clay.luau#L218) |  | `:Sound("effort", 1 / index)` | effort |
| [clay.luau:228](../systems/decor/src/shared/Acts/clay.luau#L228) |  | `:Sound("sad", 0.8)` | sad |
| [clay.luau:268](../systems/decor/src/shared/Acts/clay.luau#L268) |  | `:Sound("splat", 0.8)` | splat |
| [clay.luau:275](../systems/decor/src/shared/Acts/clay.luau#L275) |  | `:Sound("splat", 0.4, 1)` | splat |
| [clay.luau:302](../systems/decor/src/shared/Acts/clay.luau#L302) |  | `:Sound("asks", 0.6)` | asks |
| [clay.luau:332](../systems/decor/src/shared/Acts/clay.luau#L332) |  | `:Sound("creak", 0.8, 0.5)` | creak |
| [clay.luau:336](../systems/decor/src/shared/Acts/clay.luau#L336) |  | `:Sound("proud", 0.5)` | proud |
| [clay.luau:342](../systems/decor/src/shared/Acts/clay.luau#L342) |  | `:Sound("creak", 0.5)` | creak |
| [clay.luau:356](../systems/decor/src/shared/Acts/clay.luau#L356) |  | `:Sound("splat", 1 + 0.1 * index, 0.5)` | splat |
| [clay.luau:365](../systems/decor/src/shared/Acts/clay.luau#L365) |  | `:Sound("ready")` | ready |
| [clay.luau:373](../systems/decor/src/shared/Acts/clay.luau#L373) |  | `:Sound("splat", 0.8)` | splat |
| [clay.luau:379](../systems/decor/src/shared/Acts/clay.luau#L379) |  | `:Sound("effort", 0.6)` | effort |
| [clay.luau:383](../systems/decor/src/shared/Acts/clay.luau#L383) |  | `:Sound("splat", 0.5)` | splat |
| [clay.luau:408](../systems/decor/src/shared/Acts/clay.luau#L408) |  | `:Sound("surprised", 0.6)` | surprised |
| [clay.luau:442](../systems/decor/src/shared/Acts/clay.luau#L442) |  | `:Sound("squeak", 1.2 + 0.2 * index)` | squeak |
| [clay.luau:467](../systems/decor/src/shared/Acts/clay.luau#L467) |  | `:Sound("squeak", 1.6)` | squeak |
| [corner.luau:43](../systems/decor/src/shared/Acts/corner.luau#L43) | wave | `:Sound("clink", 1.2 + 0.1 * index, 0.4)` | clink |
| [corner.luau:114](../systems/decor/src/shared/Acts/corner.luau#L114) | open | `:Sound("bell", 1.5)` | bell |
| [corner.luau:125](../systems/decor/src/shared/Acts/corner.luau#L125) | open | `:Sound("whoosh", 1.3, 0.6)` | whoosh |
| [corner.luau:147](../systems/decor/src/shared/Acts/corner.luau#L147) | open | `:Sound("surprised", 1.5)` | surprised |
| [corner.luau:149](../systems/decor/src/shared/Acts/corner.luau#L149) | open | `:Sound("thud", 1.4)` | thud |
| [corner.luau:155](../systems/decor/src/shared/Acts/corner.luau#L155) | open | `:Sound("creak", 1.6, 0.5)` | creak |
| [corner.luau:162](../systems/decor/src/shared/Acts/corner.luau#L162) | open | `:Sound("pop", 0.9)` | pop |
| [corner.luau:177](../systems/decor/src/shared/Acts/corner.luau#L177) | open | `:Sound("wood", 1.1 + 0.15 * index, 0.7)` | wood |
| [corner.luau:186](../systems/decor/src/shared/Acts/corner.luau#L186) | open | `:Sound("open", 1)` | open |
| [corner.luau:187](../systems/decor/src/shared/Acts/corner.luau#L187) | open | `:Sound("creak", 1.2, 0.5)` | creak |
| [corner.luau:192](../systems/decor/src/shared/Acts/corner.luau#L192) | open | `:Sound("wood", 0.9)` | wood |
| [corner.luau:216](../systems/decor/src/shared/Acts/corner.luau#L216) | open | `:Sound("gulp", 0.9)` | gulp |
| [corner.luau:222](../systems/decor/src/shared/Acts/corner.luau#L222) | open | `:Sound("wobble", 1.2, 0.5)` | wobble |
| [corner.luau:227](../systems/decor/src/shared/Acts/corner.luau#L227) | open | `:Sound("burp", 1.1)` | burp |
| [corner.luau:240](../systems/decor/src/shared/Acts/corner.luau#L240) | open | `:Sound("star", 1.3)` | star |
| [corner.luau:247](../systems/decor/src/shared/Acts/corner.luau#L247) | open | `:Sound("star", 1.5)` | star |
| [corner.luau:266](../systems/decor/src/shared/Acts/corner.luau#L266) | open | `:Sound("surprised", 1.4)` | surprised |
| [film.luau:18](../systems/decor/src/shared/Acts/film.luau#L18) |  | `:Sound("tick", 1 + 0.2 * index)` | tick |
| [film.luau:31](../systems/decor/src/shared/Acts/film.luau#L31) |  | `:Sound("press", 1.4)` | press |
| [film.luau:41](../systems/decor/src/shared/Acts/film.luau#L41) |  | `:Sound("press", 1)` | press |
| [film.luau:62](../systems/decor/src/shared/Acts/film.luau#L62) |  | `:Sound("giggle", 0.7)` | giggle |
| [film.luau:77](../systems/decor/src/shared/Acts/film.luau#L77) |  | `:Sound("bang", 0.6, 0.6)` | bang |
| [film.luau:81](../systems/decor/src/shared/Acts/film.luau#L81) |  | `:Sound("pop", 0.9)` | pop |
| [film.luau:91](../systems/decor/src/shared/Acts/film.luau#L91) |  | `:Sound("slide", 1.4)` | slide |
| [film.luau:105](../systems/decor/src/shared/Acts/film.luau#L105) |  | `:Sound("bump", 1.1)` | bump |
| [film.luau:119](../systems/decor/src/shared/Acts/film.luau#L119) |  | `:Sound("splat", 1.4, 0.5)` | splat |
| [film.luau:123](../systems/decor/src/shared/Acts/film.luau#L123) |  | `:Sound("giggle", 1.2)` | giggle |
| [film.luau:132](../systems/decor/src/shared/Acts/film.luau#L132) |  | `:Sound("splat", 1.2)` | splat |
| [film.luau:134](../systems/decor/src/shared/Acts/film.luau#L134) |  | `:Sound("slide", 0.6)` | slide |
| [film.luau:137](../systems/decor/src/shared/Acts/film.luau#L137) |  | `:Sound("bang", 0.5, 0.7)` | bang |
| [film.luau:150](../systems/decor/src/shared/Acts/film.luau#L150) |  | `:Sound("press", 0.6)` | press |
| [film.luau:156](../systems/decor/src/shared/Acts/film.luau#L156) |  | `:Sound("tick", 1 + 0.1 * index)` | tick |
| [film.luau:164](../systems/decor/src/shared/Acts/film.luau#L164) |  | `:Sound("pop", 0.7)` | pop |
| [film.luau:167](../systems/decor/src/shared/Acts/film.luau#L167) |  | `:Sound("giggle", 1)` | giggle |
| [film.luau:178](../systems/decor/src/shared/Acts/film.luau#L178) |  | `:Sound("bang", 0.4, 1)` | bang |
| [film.luau:206](../systems/decor/src/shared/Acts/film.luau#L206) |  | `:Sound("rain", 1.2, 0.5)` | rain |
| [film.luau:226](../systems/decor/src/shared/Acts/film.luau#L226) |  | `:Sound("breath", 0.6)` | breath |
| [film.luau:246](../systems/decor/src/shared/Acts/film.luau#L246) |  | `:Sound("land", 1.8)` | land |
| [film.luau:259](../systems/decor/src/shared/Acts/film.luau#L259) |  | `:Sound("land", 2)` | land |
| [film.luau:269](../systems/decor/src/shared/Acts/film.luau#L269) |  | `:Sound("bang", 1.2, 0.8)` | bang |
| [film.luau:308](../systems/decor/src/shared/Acts/film.luau#L308) |  | `:Sound("bell", 0.4)` | bell |
| [film.luau:311](../systems/decor/src/shared/Acts/film.luau#L311) |  | `:Sound("cheer", 0.6)` | cheer |
| [film.luau:324](../systems/decor/src/shared/Acts/film.luau#L324) |  | `:Sound("press", 0.8)` | press |
| [film.luau:326](../systems/decor/src/shared/Acts/film.luau#L326) |  | `:Sound("cheer", 1.1, 0.6)` | cheer |
| [film.luau:370](../systems/decor/src/shared/Acts/film.luau#L370) |  | `:Sound("asks", 0.8)` | asks |
| [film.luau:378](../systems/decor/src/shared/Acts/film.luau#L378) |  | `:Sound("cheer")` | cheer |
| [film.luau:409](../systems/decor/src/shared/Acts/film.luau#L409) |  | `:Sound(if index % 2 == 0 then "bump" else "clink", 1.5, 0.4)` | bump, clink |
| [film.luau:417](../systems/decor/src/shared/Acts/film.luau#L417) |  | `:Sound("creak", 0.6)` | creak |
| [film.luau:419](../systems/decor/src/shared/Acts/film.luau#L419) |  | `:Sound("bell", 1.2)` | bell |
| [film.luau:448](../systems/decor/src/shared/Acts/film.luau#L448) |  | `:Sound("bell", 1.5)` | bell |
| [film.luau:451](../systems/decor/src/shared/Acts/film.luau#L451) |  | `:Sound("effort", 2, 0.6)` | effort |
| [film.luau:478](../systems/decor/src/shared/Acts/film.luau#L478) |  | `:Sound("effort", 2.4, 0.8)` | effort |
| [film.luau:495](../systems/decor/src/shared/Acts/film.luau#L495) |  | `:Sound("whoosh", 1.1)` | whoosh |
| [film.luau:516](../systems/decor/src/shared/Acts/film.luau#L516) |  | `:Sound("ready")` | ready |
| [film.luau:524](../systems/decor/src/shared/Acts/film.luau#L524) |  | `:Sound("whoosh", 0.6)` | whoosh |
| [fluff.luau:17](../systems/decor/src/shared/Acts/fluff.luau#L17) |  | `:Sound("clink", 1.3)` | clink |
| [fluff.luau:22](../systems/decor/src/shared/Acts/fluff.luau#L22) |  | `:Sound("wind", 1.4, 0.4)` | wind |
| [fluff.luau:43](../systems/decor/src/shared/Acts/fluff.luau#L43) |  | `:Sound("surprised", 0.5)` | surprised |
| [fluff.luau:55](../systems/decor/src/shared/Acts/fluff.luau#L55) |  | `:Sound("bounce", 0.7)` | bounce |
| [fluff.luau:64](../systems/decor/src/shared/Acts/fluff.luau#L64) |  | `:Sound("squeak", 0.8)` | squeak |
| [fluff.luau:71](../systems/decor/src/shared/Acts/fluff.luau#L71) |  | `:Sound("bounce", 0.8)` | bounce |
| [fluff.luau:93](../systems/decor/src/shared/Acts/fluff.luau#L93) |  | `:Sound("purr", 0.6)` | purr |
| [fluff.luau:108](../systems/decor/src/shared/Acts/fluff.luau#L108) |  | `:Sound("breath", 0.7)` | breath |
| [fluff.luau:112](../systems/decor/src/shared/Acts/fluff.luau#L112) |  | `:Sound("wind", 1.6, 0.7)` | wind |
| [fluff.luau:125](../systems/decor/src/shared/Acts/fluff.luau#L125) |  | `:Sound("bounce", 1.3)` | bounce |
| [fluff.luau:132](../systems/decor/src/shared/Acts/fluff.luau#L132) |  | `:Sound("pop", 1.2)` | pop |
| [fluff.luau:143](../systems/decor/src/shared/Acts/fluff.luau#L143) |  | `:Sound("effort", 0.6)` | effort |
| [fluff.luau:146](../systems/decor/src/shared/Acts/fluff.luau#L146) |  | `:Sound("wind", 0.8, 1)` | wind |
| [fluff.luau:168](../systems/decor/src/shared/Acts/fluff.luau#L168) |  | `:Sound("whoosh", 1.3, 0.5)` | whoosh |
| [fluff.luau:176](../systems/decor/src/shared/Acts/fluff.luau#L176) |  | `:Sound("splat", 1.5, 0.6)` | splat |
| [fluff.luau:191](../systems/decor/src/shared/Acts/fluff.luau#L191) |  | `:Sound("proud", 0.7)` | proud |
| [fluff.luau:199](../systems/decor/src/shared/Acts/fluff.luau#L199) |  | `:Sound("effort", 0.6)` | effort |
| [fluff.luau:211](../systems/decor/src/shared/Acts/fluff.luau#L211) |  | `:Sound("splat", 0.6)` | splat |
| [fluff.luau:249](../systems/decor/src/shared/Acts/fluff.luau#L249) |  | `:Sound("splash", 0.8)` | splash |
| [fluff.luau:257](../systems/decor/src/shared/Acts/fluff.luau#L257) |  | `:Sound("breath", 0.9)` | breath |
| [fluff.luau:266](../systems/decor/src/shared/Acts/fluff.luau#L266) |  | `:Sound("gulp", 0.6)` | gulp |
| [fluff.luau:271](../systems/decor/src/shared/Acts/fluff.luau#L271) |  | `:Sound("burp", 0.5)` | burp |
| [fluff.luau:305](../systems/decor/src/shared/Acts/fluff.luau#L305) |  | `:Sound("pop", 0.7 + 0.08 * n)` | pop |
| [fluff.luau:317](../systems/decor/src/shared/Acts/fluff.luau#L317) |  | `:Sound("giggle", 0.8 + 0.1 * index, 0.5)` | giggle |
| [fluff.luau:322](../systems/decor/src/shared/Acts/fluff.luau#L322) |  | `:Sound("pop", 0.5)` | pop |
| [fluff.luau:335](../systems/decor/src/shared/Acts/fluff.luau#L335) |  | `:Sound("land", 0.7)` | land |
| [fluff.luau:390](../systems/decor/src/shared/Acts/fluff.luau#L390) |  | `:Sound("squeak", 0.7 + 0.1 * index)` | squeak |
| [fluff.luau:401](../systems/decor/src/shared/Acts/fluff.luau#L401) |  | `:Sound("snore", 1, 0.5)` | snore |
| [fluff.luau:408](../systems/decor/src/shared/Acts/fluff.luau#L408) |  | `:Sound("effort", 1.6)` | effort |
| [fluff.luau:420](../systems/decor/src/shared/Acts/fluff.luau#L420) |  | `:Sound("breath", 1.1)` | breath |
| [fluff.luau:424](../systems/decor/src/shared/Acts/fluff.luau#L424) |  | `:Sound("wind", 1.8, 0.5)` | wind |
| [fluff.luau:442](../systems/decor/src/shared/Acts/fluff.luau#L442) |  | `:Sound("bubble", 1 + 0.05 * index, 0.25)` | bubble |
| [fluff.luau:518](../systems/decor/src/shared/Acts/fluff.luau#L518) |  | `:Sound("slide", 0.9)` | slide |
| [fluff.luau:520](../systems/decor/src/shared/Acts/fluff.luau#L520) |  | `:Sound("clink", 0.7)` | clink |
| [fluff.luau:521](../systems/decor/src/shared/Acts/fluff.luau#L521) |  | `:Sound("squeak", 1.4)` | squeak |
| [fluff.luau:538](../systems/decor/src/shared/Acts/fluff.luau#L538) |  | `:Sound(if fallen == 6 then "bullseye" else "ready")` | bullseye, ready |
| [fluff.luau:549](../systems/decor/src/shared/Acts/fluff.luau#L549) |  | `:Sound("squeak", 1.2)` | squeak |
| [fluff.luau:579](../systems/decor/src/shared/Acts/fluff.luau#L579) |  | `:Sound("bang", 0.7, 0.6)` | bang |
| [fluff.luau:598](../systems/decor/src/shared/Acts/fluff.luau#L598) |  | `:Sound("crack", 1.2)` | crack |
| [fluff.luau:610](../systems/decor/src/shared/Acts/fluff.luau#L610) |  | `:Sound("bump", 1.2 - 0.2 * index, 0.6)` | bump |
| [fluff.luau:626](../systems/decor/src/shared/Acts/fluff.luau#L626) |  | `:Sound("land", 1 + 0.2 * step, 0.6)` | land |
| [fluff.luau:632](../systems/decor/src/shared/Acts/fluff.luau#L632) |  | `:Sound(if n == 3 then "proud" else "giggle", 1.2)` | proud, giggle |
| [fluff.luau:649](../systems/decor/src/shared/Acts/fluff.luau#L649) |  | `:Sound("breath", 0.6)` | breath |
| [fluff.luau:652](../systems/decor/src/shared/Acts/fluff.luau#L652) |  | `:Sound("wind", 1, 0.7)` | wind |
| [fluff.luau:675](../systems/decor/src/shared/Acts/fluff.luau#L675) |  | `:Sound("proud", 0.5)` | proud |
| [fluff.luau:681](../systems/decor/src/shared/Acts/fluff.luau#L681) |  | `:Sound("cheer", 0.5)` | cheer |
| [fluff.luau:686](../systems/decor/src/shared/Acts/fluff.luau#L686) |  | `:Sound("land", 0.6)` | land |
| [foil.luau:36](../systems/decor/src/shared/Acts/foil.luau#L36) | colour | `:Sound("fever", 1, 0.5)` | fever |
| [foil.luau:110](../systems/decor/src/shared/Acts/foil.luau#L110) | colour | `:Sound("squeak", 1.4)` | squeak |
| [foil.luau:112](../systems/decor/src/shared/Acts/foil.luau#L112) | colour | `:Sound("squeak", 1.7)` | squeak |
| [foil.luau:120](../systems/decor/src/shared/Acts/foil.luau#L120) | colour | `:Sound("wind", 1.6, 0.5)` | wind |
| [foil.luau:135](../systems/decor/src/shared/Acts/foil.luau#L135) | colour | `:Sound("pop", 1.2)` | pop |
| [foil.luau:146](../systems/decor/src/shared/Acts/foil.luau#L146) | colour | `:Sound("charge", 1.5, 0.5)` | charge |
| [foil.luau:151](../systems/decor/src/shared/Acts/foil.luau#L151) | colour | `:Sound("bang", 1.6, 0.6)` | bang |
| [foil.luau:161](../systems/decor/src/shared/Acts/foil.luau#L161) | colour | `:Sound("bang", 1.1)` | bang |
| [foil.luau:175](../systems/decor/src/shared/Acts/foil.luau#L175) | colour | `:Sound("land", 0.8)` | land |
| [foil.luau:177](../systems/decor/src/shared/Acts/foil.luau#L177) | colour | `:Sound("rocket", 1.4, 0.5)` | rocket |
| [foil.luau:183](../systems/decor/src/shared/Acts/foil.luau#L183) | colour | `:Sound("bell", 1)` | bell |
| [foil.luau:192](../systems/decor/src/shared/Acts/foil.luau#L192) | colour | `:Sound("bump")` | bump |
| [foil.luau:201](../systems/decor/src/shared/Acts/foil.luau#L201) | colour | `:Sound("bang", 0.8)` | bang |
| [foil.luau:205](../systems/decor/src/shared/Acts/foil.luau#L205) | colour | `:Sound("bell", 0.7)` | bell |
| [foil.luau:216](../systems/decor/src/shared/Acts/foil.luau#L216) | colour | `:Sound("bell", 1.2)` | bell |
| [foil.luau:229](../systems/decor/src/shared/Acts/foil.luau#L229) | colour | `:Sound("fire", 1.2, 0.5)` | fire |
| [foil.luau:246](../systems/decor/src/shared/Acts/foil.luau#L246) | colour | `:Sound("bump")` | bump |
| [foil.luau:257](../systems/decor/src/shared/Acts/foil.luau#L257) | colour | `:Sound("creak", 0.5)` | creak |
| [foil.luau:275](../systems/decor/src/shared/Acts/foil.luau#L275) | colour | `:Sound("ready", 1.4)` | ready |
| [foil.luau:288](../systems/decor/src/shared/Acts/foil.luau#L288) | colour | `:Sound("giggle", 0.8)` | giggle |
| [foil.luau:309](../systems/decor/src/shared/Acts/foil.luau#L309) | colour | `:Sound("pop", 1.2 + 0.05 * (index % 5), 0.6)` | pop |
| [foil.luau:326](../systems/decor/src/shared/Acts/foil.luau#L326) | colour | `:Sound("bang", 1.3, 0.6)` | bang |
| [foil.luau:347](../systems/decor/src/shared/Acts/foil.luau#L347) | colour | `:Sound("wobble", 1.2)` | wobble |
| [foil.luau:373](../systems/decor/src/shared/Acts/foil.luau#L373) | colour | `:Sound("giggle", 1.2)` | giggle |
| [foil.luau:380](../systems/decor/src/shared/Acts/foil.luau#L380) | colour | `:Sound("surprised", 1.4)` | surprised |
| [foil.luau:405](../systems/decor/src/shared/Acts/foil.luau#L405) | colour | `:Sound("bell", 1.4)` | bell |
| [foil.luau:442](../systems/decor/src/shared/Acts/foil.luau#L442) | colour | `:Sound("whoosh", 0.7)` | whoosh |
| [foil.luau:453](../systems/decor/src/shared/Acts/foil.luau#L453) | colour | `:Sound("fire", 1.4, 0.5)` | fire |
| [foil.luau:459](../systems/decor/src/shared/Acts/foil.luau#L459) | colour | `:Sound("sad", 1.8)` | sad |
| [foil.luau:463](../systems/decor/src/shared/Acts/foil.luau#L463) | colour | `:Sound("rocket", 0.9 + 0.2 * index, 0.7)` | rocket |
| [foil.luau:478](../systems/decor/src/shared/Acts/foil.luau#L478) | colour | `:Sound("bang", 1.2, 0.5)` | bang |
| [foil.luau:483](../systems/decor/src/shared/Acts/foil.luau#L483) | colour | `:Sound("pop")` | pop |
| [foil.luau:505](../systems/decor/src/shared/Acts/foil.luau#L505) | colour | `:Sound("rocket", 0.6)` | rocket |
| [foil.luau:530](../systems/decor/src/shared/Acts/foil.luau#L530) | colour | `:Sound("splash", 1.2)` | splash |
| [foil.luau:534](../systems/decor/src/shared/Acts/foil.luau#L534) | colour | `:Sound("squeak", 0.8 + 0.25 * index)` | squeak |
| [foil.luau:544](../systems/decor/src/shared/Acts/foil.luau#L544) | colour | `:Sound("gulp", 0.6)` | gulp |
| [foil.luau:551](../systems/decor/src/shared/Acts/foil.luau#L551) | colour | `:Sound("squeak", 1.6)` | squeak |
| [foil.luau:566](../systems/decor/src/shared/Acts/foil.luau#L566) | colour | `Band:Hit( if index % 4 == 1 then "kick" elseif index % 4 == 3 then "snare" else...)` |  |
| [foil.luau:572](../systems/decor/src/shared/Acts/foil.luau#L572) | colour | `:Sound("clink", 0.8)` | clink |
| [foil.luau:583](../systems/decor/src/shared/Acts/foil.luau#L583) | colour | `:Sound("land", 0.8 + 0.08 * index, 0.7)` | land |
| [jelly.luau:27](../systems/decor/src/shared/Acts/jelly.luau#L27) | wobble | `:Sound("bounce", 0.8)` | bounce |
| [jelly.luau:30](../systems/decor/src/shared/Acts/jelly.luau#L30) | wobble | `:Sound("splat", 1.2, 0.5)` | splat |
| [jelly.luau:35](../systems/decor/src/shared/Acts/jelly.luau#L35) | wobble | `:Sound("splat", 0.6)` | splat |
| [jelly.luau:48](../systems/decor/src/shared/Acts/jelly.luau#L48) | wobble | `:Sound("breath", 0.6)` | breath |
| [jelly.luau:52](../systems/decor/src/shared/Acts/jelly.luau#L52) | wobble | `:Sound("bubble", 0.8)` | bubble |
| [jelly.luau:70](../systems/decor/src/shared/Acts/jelly.luau#L70) | wobble | `:Sound("pop", 1.4)` | pop |
| [jelly.luau:91](../systems/decor/src/shared/Acts/jelly.luau#L91) | wobble | `:Sound("unlock")` | unlock |
| [jelly.luau:121](../systems/decor/src/shared/Acts/jelly.luau#L121) | wobble | `:Sound("whoosh", 0.6)` | whoosh |
| [jelly.luau:156](../systems/decor/src/shared/Acts/jelly.luau#L156) | wobble | `:Sound("squeak", 0.7 + 0.2 * index)` | squeak |
| [jelly.luau:170](../systems/decor/src/shared/Acts/jelly.luau#L170) | wobble | `:Sound("burp", 1.6 - 0.2 * index, 0.7)` | burp |
| [jelly.luau:174](../systems/decor/src/shared/Acts/jelly.luau#L174) | wobble | `:Sound("splash", 0.7)` | splash |
| [jelly.luau:247](../systems/decor/src/shared/Acts/jelly.luau#L247) | wobble | `:Sound("splat", 1.1)` | splat |
| [jelly.luau:278](../systems/decor/src/shared/Acts/jelly.luau#L278) | wobble | `:Sound("bubble", 1.3)` | bubble |
| [jelly.luau:285](../systems/decor/src/shared/Acts/jelly.luau#L285) | wobble | `:Sound("bubble", 0.6)` | bubble |
| [jelly.luau:293](../systems/decor/src/shared/Acts/jelly.luau#L293) | wobble | `:Sound("coin")` | coin |
| [jelly.luau:299](../systems/decor/src/shared/Acts/jelly.luau#L299) | wobble | `:Sound("pop", 0.8)` | pop |
| [jelly.luau:305](../systems/decor/src/shared/Acts/jelly.luau#L305) | wobble | `:Sound("rare")` | rare |
| [jelly.luau:324](../systems/decor/src/shared/Acts/jelly.luau#L324) | wobble | `:Sound("bubble", 1.5)` | bubble |
| [jelly.luau:330](../systems/decor/src/shared/Acts/jelly.luau#L330) | wobble | `:Sound("coin", 0.6)` | coin |
| [jelly.luau:340](../systems/decor/src/shared/Acts/jelly.luau#L340) | wobble | `:Sound("wobble")` | wobble |
| [jelly.luau:355](../systems/decor/src/shared/Acts/jelly.luau#L355) | wobble | `:Sound("wobble", 0.5)` | wobble |
| [jelly.luau:380](../systems/decor/src/shared/Acts/jelly.luau#L380) | wobble | `:Sound("purr", 0.8)` | purr |
| [jelly.luau:389](../systems/decor/src/shared/Acts/jelly.luau#L389) | wobble | `:Sound("pop", 0.8)` | pop |
| [jelly.luau:415](../systems/decor/src/shared/Acts/jelly.luau#L415) | wobble | `:Sound("surprised", 1.6, 0.4)` | surprised |
| [jelly.luau:424](../systems/decor/src/shared/Acts/jelly.luau#L424) | wobble | `:Sound("slide", 0.8)` | slide |
| [jelly.luau:426](../systems/decor/src/shared/Acts/jelly.luau#L426) | wobble | `:Sound("land", 1.4, 0.6)` | land |
| [jelly.luau:432](../systems/decor/src/shared/Acts/jelly.luau#L432) | wobble | `:Sound("surprised", 1.2)` | surprised |
| [jelly.luau:444](../systems/decor/src/shared/Acts/jelly.luau#L444) | wobble | `:Sound("gulp")` | gulp |
| [jelly.luau:450](../systems/decor/src/shared/Acts/jelly.luau#L450) | wobble | `:Sound("pop", 0.6)` | pop |
| [jelly.luau:454](../systems/decor/src/shared/Acts/jelly.luau#L454) | wobble | `:Sound("giggle", 1.2)` | giggle |
| [lantern.luau:48](../systems/decor/src/shared/Acts/lantern.luau#L48) | smooth | `:Sound("breath", 0.8)` | breath |
| [lantern.luau:61](../systems/decor/src/shared/Acts/lantern.luau#L61) | smooth | `:Sound("snore", 1.3)` | snore |
| [lantern.luau:70](../systems/decor/src/shared/Acts/lantern.luau#L70) | smooth | `:Sound("surprised", 1.3)` | surprised |
| [lantern.luau:80](../systems/decor/src/shared/Acts/lantern.luau#L80) | smooth | `:Sound("rustle", 0.7)` | rustle |
| [lantern.luau:104](../systems/decor/src/shared/Acts/lantern.luau#L104) | smooth | `:Sound("fire", 1.1)` | fire |
| [lantern.luau:121](../systems/decor/src/shared/Acts/lantern.luau#L121) | smooth | `:Sound("giggle", 1 + 0.15 * index)` | giggle |
| [lantern.luau:129](../systems/decor/src/shared/Acts/lantern.luau#L129) | smooth | `:Sound("gulp", 1)` | gulp |
| [lantern.luau:135](../systems/decor/src/shared/Acts/lantern.luau#L135) | smooth | `:Sound("pop", 0.7)` | pop |
| [lantern.luau:147](../systems/decor/src/shared/Acts/lantern.luau#L147) | smooth | `:Sound("pop", 1.5)` | pop |
| [lantern.luau:156](../systems/decor/src/shared/Acts/lantern.luau#L156) | smooth | `:Sound("breath", 0.6)` | breath |
| [lantern.luau:165](../systems/decor/src/shared/Acts/lantern.luau#L165) | smooth | `:Sound("fire", 0.8)` | fire |
| [lantern.luau:182](../systems/decor/src/shared/Acts/lantern.luau#L182) | smooth | `:Sound("ready", 1.2)` | ready |
| [lantern.luau:185](../systems/decor/src/shared/Acts/lantern.luau#L185) | smooth | `:Sound("bell", 1.5)` | bell |
| [lantern.luau:221](../systems/decor/src/shared/Acts/lantern.luau#L221) | smooth | `:Sound("perfect", 1)` | perfect |
| [lantern.luau:226](../systems/decor/src/shared/Acts/lantern.luau#L226) | smooth | `:Sound("giggle", 1.2)` | giggle |
| [lantern.luau:231](../systems/decor/src/shared/Acts/lantern.luau#L231) | smooth | `:Sound("splash", 1.6, 0.4)` | splash |
| [lantern.luau:238](../systems/decor/src/shared/Acts/lantern.luau#L238) | smooth | `:Sound("splash", 0.5)` | splash |
| [lantern.luau:252](../systems/decor/src/shared/Acts/lantern.luau#L252) | smooth | `:Sound("splash", 1.1 + 0.1 * index)` | splash |
| [lantern.luau:267](../systems/decor/src/shared/Acts/lantern.luau#L267) | smooth | `:Sound("creak", 0.9)` | creak |
| [lantern.luau:288](../systems/decor/src/shared/Acts/lantern.luau#L288) | smooth | `:Sound("yawn", 0.7)` | yawn |
| [lantern.luau:297](../systems/decor/src/shared/Acts/lantern.luau#L297) | smooth | `:Sound("snore", 0.7)` | snore |
| [lantern.luau:304](../systems/decor/src/shared/Acts/lantern.luau#L304) | smooth | `:Sound("bounce", 0.5)` | bounce |
| [lantern.luau:314](../systems/decor/src/shared/Acts/lantern.luau#L314) | smooth | `:Sound("creak", 0.6)` | creak |
| [lantern.luau:315](../systems/decor/src/shared/Acts/lantern.luau#L315) | smooth | `:Sound("snore", 0.6)` | snore |
| [lantern.luau:354](../systems/decor/src/shared/Acts/lantern.luau#L354) | smooth | `:Sound("cheer", 1.3)` | cheer |
| [lantern.luau:384](../systems/decor/src/shared/Acts/lantern.luau#L384) | smooth | `:Sound( if index % 4 == 3 then "bell" else "wood", if index % 2 == 0 then 0.8...)` | bell, wood |
| [lantern.luau:401](../systems/decor/src/shared/Acts/lantern.luau#L401) | smooth | `:Sound("bump", 1.2)` | bump |
| [lantern.luau:410](../systems/decor/src/shared/Acts/lantern.luau#L410) | smooth | `:Sound("squeak", 0.6 + 0.2 * index)` | squeak |
| [lantern.luau:446](../systems/decor/src/shared/Acts/lantern.luau#L446) | smooth | `:Sound("bell", 0.6)` | bell |
| [lantern.luau:464](../systems/decor/src/shared/Acts/lantern.luau#L464) | smooth | `:Sound("effort", 1.5)` | effort |
| [lantern.luau:480](../systems/decor/src/shared/Acts/lantern.luau#L480) | smooth | `:Sound("pop", 0.9 + 0.3 * index)` | pop |
| [lantern.luau:484](../systems/decor/src/shared/Acts/lantern.luau#L484) | smooth | `:Sound("squeak", 0.8)` | squeak |
| [moon.luau:13](../systems/decor/src/shared/Acts/moon.luau#L13) |  | `:Sound("whoosh", 0.5, 0.6)` | whoosh |
| [moon.luau:34](../systems/decor/src/shared/Acts/moon.luau#L34) |  | `:Sound("charge", 0.6)` | charge |
| [moon.luau:49](../systems/decor/src/shared/Acts/moon.luau#L49) |  | `:Sound("tick", 1.6 - 0.2 * index)` | tick |
| [moon.luau:63](../systems/decor/src/shared/Acts/moon.luau#L63) |  | `:Sound("rocket", 1.5, 0.5)` | rocket |
| [moon.luau:70](../systems/decor/src/shared/Acts/moon.luau#L70) |  | `:Sound("bump")` | bump |
| [moon.luau:76](../systems/decor/src/shared/Acts/moon.luau#L76) |  | `:Sound("creak", 0.5)` | creak |
| [moon.luau:79](../systems/decor/src/shared/Acts/moon.luau#L79) |  | `:Sound("rocket", 0.8)` | rocket |
| [moon.luau:89](../systems/decor/src/shared/Acts/moon.luau#L89) |  | `:Sound("bounce", 0.6)` | bounce |
| [moon.luau:107](../systems/decor/src/shared/Acts/moon.luau#L107) |  | `:Sound("asks", 1.2)` | asks |
| [moon.luau:120](../systems/decor/src/shared/Acts/moon.luau#L120) |  | `:Sound("surprised", 1)` | surprised |
| [moon.luau:129](../systems/decor/src/shared/Acts/moon.luau#L129) |  | `:Sound("surprised", 0.7)` | surprised |
| [moon.luau:155](../systems/decor/src/shared/Acts/moon.luau#L155) |  | `:Sound("squeak", 0.8 + 0.3 * index)` | squeak |
| [moon.luau:178](../systems/decor/src/shared/Acts/moon.luau#L178) |  | `:Sound("squeak", 1.6)` | squeak |
| [moon.luau:212](../systems/decor/src/shared/Acts/moon.luau#L212) |  | `:Sound("duet", 1.2, 0.6)` | duet |
| [moon.luau:224](../systems/decor/src/shared/Acts/moon.luau#L224) |  | `:Sound("cheer", 0.8 + 0.25 * index, 0.8 / index)` | cheer |
| [moon.luau:237](../systems/decor/src/shared/Acts/moon.luau#L237) |  | `:Sound("evolve", 0.7, 0.5)` | evolve |
| [moon.luau:269](../systems/decor/src/shared/Acts/moon.luau#L269) |  | `:Sound("squeak", 1.7)` | squeak |
| [moon.luau:277](../systems/decor/src/shared/Acts/moon.luau#L277) |  | `:Sound("effort", 1.6)` | effort |
| [moon.luau:283](../systems/decor/src/shared/Acts/moon.luau#L283) |  | `:Sound("pop", 0.8)` | pop |
| [moon.luau:306](../systems/decor/src/shared/Acts/moon.luau#L306) |  | `:Sound("ready", 0.8)` | ready |
| [moon.luau:321](../systems/decor/src/shared/Acts/moon.luau#L321) |  | `:Sound("squeak", 1.2)` | squeak |
| [moon.luau:345](../systems/decor/src/shared/Acts/moon.luau#L345) |  | `:Sound("eat", 1 + 0.1 * index)` | eat |
| [moon.luau:352](../systems/decor/src/shared/Acts/moon.luau#L352) |  | `:Sound("squeak", 1.8)` | squeak |
| [moon.luau:359](../systems/decor/src/shared/Acts/moon.luau#L359) |  | `:Sound("pop", 0.8)` | pop |
| [moon.luau:367](../systems/decor/src/shared/Acts/moon.luau#L367) |  | `:Sound("gulp", 0.5)` | gulp |
| [moon.luau:375](../systems/decor/src/shared/Acts/moon.luau#L375) |  | `:Sound("pop", 0.7)` | pop |
| [moon.luau:385](../systems/decor/src/shared/Acts/moon.luau#L385) |  | `:Sound("whoosh", 1.3)` | whoosh |
| [moon.luau:393](../systems/decor/src/shared/Acts/moon.luau#L393) |  | `:Sound("whoosh", 1)` | whoosh |
| [moon.luau:401](../systems/decor/src/shared/Acts/moon.luau#L401) |  | `:Sound("star", 1.1)` | star |
| [moon.luau:416](../systems/decor/src/shared/Acts/moon.luau#L416) |  | `:Sound("star", 0.8)` | star |
| [moon.luau:430](../systems/decor/src/shared/Acts/moon.luau#L430) |  | `:Sound("whoosh", 0.8)` | whoosh |
| [moon.luau:461](../systems/decor/src/shared/Acts/moon.luau#L461) |  | `:Sound("whoosh", 0.5)` | whoosh |
| [moon.luau:473](../systems/decor/src/shared/Acts/moon.luau#L473) |  | `:Sound("squeak", 1.5, 0.5)` | squeak |
| [moon.luau:482](../systems/decor/src/shared/Acts/moon.luau#L482) |  | `:Sound("squeak", 0.45, 1)` | squeak |
| [moon.luau:494](../systems/decor/src/shared/Acts/moon.luau#L494) |  | `:Sound("squeak", 2)` | squeak |
| [moon.luau:507](../systems/decor/src/shared/Acts/moon.luau#L507) |  | `:Sound("pop", 1.1)` | pop |
| [moon.luau:512](../systems/decor/src/shared/Acts/moon.luau#L512) |  | `:Sound("breath", 1.6)` | breath |
| [moon.luau:525](../systems/decor/src/shared/Acts/moon.luau#L525) |  | `:Sound("clink", 0.7 + 0.2 * index)` | clink |
| [painted.luau:31](../systems/decor/src/shared/Acts/painted.luau#L31) | blot | `:Sound("splat", 1.3 + 0.1 * index, 0.5)` | splat |
| [painted.luau:52](../systems/decor/src/shared/Acts/painted.luau#L52) | blot | `:Sound("ready")` | ready |
| [painted.luau:63](../systems/decor/src/shared/Acts/painted.luau#L63) | blot | `:Sound("splat", 0.7)` | splat |
| [painted.luau:75](../systems/decor/src/shared/Acts/painted.luau#L75) | blot | `:Sound("splash", 1.3)` | splash |
| [painted.luau:102](../systems/decor/src/shared/Acts/painted.luau#L102) | blot | `:Sound("splash", 0.5)` | splash |
| [painted.luau:147](../systems/decor/src/shared/Acts/painted.luau#L147) | blot | `:Sound("splash", 0.9)` | splash |
| [painted.luau:151](../systems/decor/src/shared/Acts/painted.luau#L151) | blot | `:Sound("gulp", 0.5)` | gulp |
| [painted.luau:153](../systems/decor/src/shared/Acts/painted.luau#L153) | blot | `:Sound("burp", 0.6)` | burp |
| [painted.luau:175](../systems/decor/src/shared/Acts/painted.luau#L175) | blot | `:Sound("whoosh", 0.7)` | whoosh |
| [painted.luau:214](../systems/decor/src/shared/Acts/painted.luau#L214) | blot | `:Sound("charge", 1.4, 0.5)` | charge |
| [painted.luau:216](../systems/decor/src/shared/Acts/painted.luau#L216) | blot | `:Sound("rare", 1.1, 0.6)` | rare |
| [painted.luau:233](../systems/decor/src/shared/Acts/painted.luau#L233) | blot | `:Sound("pop", 1.3)` | pop |
| [painted.luau:242](../systems/decor/src/shared/Acts/painted.luau#L242) | blot | `:Sound("rare", 0.8)` | rare |
| [painted.luau:266](../systems/decor/src/shared/Acts/painted.luau#L266) | blot | `:Sound("splat", 0.9 + 0.1 * (n % 4))` | splat |
| [painted.luau:269](../systems/decor/src/shared/Acts/painted.luau#L269) | blot | `:Sound("giggle", 1.1)` | giggle |
| [painted.luau:279](../systems/decor/src/shared/Acts/painted.luau#L279) | blot | `:Sound("splat", 0.4, 1)` | splat |
| [painted.luau:296](../systems/decor/src/shared/Acts/painted.luau#L296) | blot | `:Sound("wind", 1.2, 0.6)` | wind |
| [painted.luau:315](../systems/decor/src/shared/Acts/painted.luau#L315) | blot | `:Sound("effort", 1.4)` | effort |
| [painted.luau:337](../systems/decor/src/shared/Acts/painted.luau#L337) | blot | `:Sound("perfect", 1, 0.7)` | perfect |
| [painted.luau:359](../systems/decor/src/shared/Acts/painted.luau#L359) | blot | `:Sound("squeak", 0.8 + 0.2 * index, 0.6)` | squeak |
| [painted.luau:363](../systems/decor/src/shared/Acts/painted.luau#L363) | blot | `:Sound("rocket", 1.2, 0.6)` | rocket |
| [painted.luau:364](../systems/decor/src/shared/Acts/painted.luau#L364) | blot | `:Sound("splat", 0.8)` | splat |
| [painted.luau:383](../systems/decor/src/shared/Acts/painted.luau#L383) | blot | `:Sound("bump", 0.8)` | bump |
| [painted.luau:394](../systems/decor/src/shared/Acts/painted.luau#L394) | blot | `:Sound("splat", 0.5, 1)` | splat |
| [painted.luau:416](../systems/decor/src/shared/Acts/painted.luau#L416) | blot | `:Sound("evolve", 1.6, 0.35)` | evolve |
| [painted.luau:477](../systems/decor/src/shared/Acts/painted.luau#L477) | blot | `:Sound("surprised", 1.4)` | surprised |
| [plush.luau:12](../systems/decor/src/shared/Acts/plush.luau#L12) |  | `:Sound("yawn", 0.7)` | yawn |
| [plush.luau:36](../systems/decor/src/shared/Acts/plush.luau#L36) |  | `:Sound("bell", 1.6, 0.5)` | bell |
| [plush.luau:61](../systems/decor/src/shared/Acts/plush.luau#L61) |  | `:Sound("bounce", 1)` | bounce |
| [plush.luau:66](../systems/decor/src/shared/Acts/plush.luau#L66) |  | `:Sound("clink", 1.2 + 0.2 * index, 0.4)` | clink |
| [plush.luau:74](../systems/decor/src/shared/Acts/plush.luau#L74) |  | `:Sound("surprised", 0.6)` | surprised |
| [plush.luau:84](../systems/decor/src/shared/Acts/plush.luau#L84) |  | `:Sound("bounce", 0.8)` | bounce |
| [plush.luau:105](../systems/decor/src/shared/Acts/plush.luau#L105) |  | `:Sound("whoosh", 0.7)` | whoosh |
| [plush.luau:111](../systems/decor/src/shared/Acts/plush.luau#L111) |  | `:Sound("bounce", 0.6)` | bounce |
| [plush.luau:122](../systems/decor/src/shared/Acts/plush.luau#L122) |  | `:Sound("bounce", 0.8 + 0.04 * index, 0.6)` | bounce |
| [plush.luau:149](../systems/decor/src/shared/Acts/plush.luau#L149) |  | `:Sound("surprised", 0.8)` | surprised |
| [plush.luau:169](../systems/decor/src/shared/Acts/plush.luau#L169) |  | `:Sound("gulp", 0.8)` | gulp |
| [plush.luau:180](../systems/decor/src/shared/Acts/plush.luau#L180) |  | `:Sound("pop", 0.9)` | pop |
| [plush.luau:204](../systems/decor/src/shared/Acts/plush.luau#L204) |  | `:Sound("sneeze", 0.8)` | sneeze |
| [plush.luau:219](../systems/decor/src/shared/Acts/plush.luau#L219) |  | `:Sound("clink", 0.7 + 0.1 * index, 0.5)` | clink |
| [plush.luau:266](../systems/decor/src/shared/Acts/plush.luau#L266) |  | `:Sound("whoosh")` | whoosh |
| [plush.luau:282](../systems/decor/src/shared/Acts/plush.luau#L282) |  | `:Sound("bump", 1.2, 0.6)` | bump |
| [plush.luau:310](../systems/decor/src/shared/Acts/plush.luau#L310) |  | `:Sound("purr", 0.6)` | purr |
| [plush.luau:338](../systems/decor/src/shared/Acts/plush.luau#L338) |  | `:Sound("snore", 1, 0.5)` | snore |
| [plush.luau:346](../systems/decor/src/shared/Acts/plush.luau#L346) |  | `:Sound("bounce", 0.5)` | bounce |
| [plush.luau:364](../systems/decor/src/shared/Acts/plush.luau#L364) |  | `:Sound(line[3], line[4])` |  |
| [plush.luau:370](../systems/decor/src/shared/Acts/plush.luau#L370) |  | `:Sound("pop", 1.4)` | pop |
| [plush.luau:395](../systems/decor/src/shared/Acts/plush.luau#L395) |  | `:Sound("surprised", 1.5)` | surprised |
| [plush.luau:404](../systems/decor/src/shared/Acts/plush.luau#L404) |  | `:Sound("rip", 1.4, 0.6)` | rip |
| [plush.luau:415](../systems/decor/src/shared/Acts/plush.luau#L415) |  | `:Sound("gulp", 0.7)` | gulp |
| [plush.luau:420](../systems/decor/src/shared/Acts/plush.luau#L420) |  | `:Sound("bubble", 1 + 0.1 * index, 0.5)` | bubble |
| [plush.luau:426](../systems/decor/src/shared/Acts/plush.luau#L426) |  | `:Sound("burp", 0.9)` | burp |
| [plush.luau:445](../systems/decor/src/shared/Acts/plush.luau#L445) |  | `:Sound("surprised", 0.7)` | surprised |
| [plush.luau:449](../systems/decor/src/shared/Acts/plush.luau#L449) |  | `:Sound("burp", 0.5)` | burp |
| [plush.luau:464](../systems/decor/src/shared/Acts/plush.luau#L464) |  | `:Sound("purr", 0.8)` | purr |
| [spring.luau:49](../systems/decor/src/shared/Acts/spring.luau#L49) | leap | `:Sound("bounce", CROAK[frog])` | bounce |
| [spring.luau:65](../systems/decor/src/shared/Acts/spring.luau#L65) | leap | `:Sound("splash", 0.7 + 0.35 * frog, 0.6)` | splash |
| [spring.luau:85](../systems/decor/src/shared/Acts/spring.luau#L85) | stamp | `:Sound("press", 0.9 + 0.15 * index)` | press |
| [spring.luau:86](../systems/decor/src/shared/Acts/spring.luau#L86) | stamp | `:Sound("wood", 1.2, 0.5)` | wood |
| [spring.luau:155](../systems/decor/src/shared/Acts/spring.luau#L155) | stamp | `:Sound("giggle", 1.5, 0.6)` | giggle |
| [spring.luau:166](../systems/decor/src/shared/Acts/spring.luau#L166) | stamp | `:Sound("splash", 0.45)` | splash |
| [spring.luau:199](../systems/decor/src/shared/Acts/spring.luau#L199) | stamp | `:Sound("pop", if p.State.shy then 0.9 else 1.3 + 0.1 * index, 0.35)` | pop |
| [spring.luau:207](../systems/decor/src/shared/Acts/spring.luau#L207) | stamp | `:Sound("effort", 1.2)` | effort |
| [spring.luau:228](../systems/decor/src/shared/Acts/spring.luau#L228) | stamp | `:Sound("proud", 1.1)` | proud |
| [spring.luau:236](../systems/decor/src/shared/Acts/spring.luau#L236) | stamp | `:Sound("squeak", 1.2 + 0.1 * (index % 3), 0.35)` | squeak |
| [spring.luau:244](../systems/decor/src/shared/Acts/spring.luau#L244) | stamp | `:Sound("pop", 1.2)` | pop |
| [spring.luau:254](../systems/decor/src/shared/Acts/spring.luau#L254) | stamp | `:Sound("eat", 1.1)` | eat |
| [spring.luau:255](../systems/decor/src/shared/Acts/spring.luau#L255) | stamp | `:Sound("gulp", 1.1, 0.6)` | gulp |
| [spring.luau:261](../systems/decor/src/shared/Acts/spring.luau#L261) | stamp | `:Sound("pop", 1.6)` | pop |
| [spring.luau:270](../systems/decor/src/shared/Acts/spring.luau#L270) | stamp | `:Sound("squeak", 0.6)` | squeak |
| [spring.luau:281](../systems/decor/src/shared/Acts/spring.luau#L281) | stamp | `:Sound("pop", 0.9 + 0.15 * index)` | pop |
| [spring.luau:308](../systems/decor/src/shared/Acts/spring.luau#L308) | stamp | `:Sound("purr", 0.5)` | purr |
| [spring.luau:316](../systems/decor/src/shared/Acts/spring.luau#L316) | stamp | `:Sound("rain", 1)` | rain |
| [spring.luau:342](../systems/decor/src/shared/Acts/spring.luau#L342) | stamp | `:Sound("breath", 1.2)` | breath |
| [spring.luau:349](../systems/decor/src/shared/Acts/spring.luau#L349) | stamp | `:Sound("sneeze", 1.3)` | sneeze |
| [spring.luau:359](../systems/decor/src/shared/Acts/spring.luau#L359) | stamp | `:Sound("crack", 1.5, 0.6)` | crack |
| [spring.luau:365](../systems/decor/src/shared/Acts/spring.luau#L365) | stamp | `:Sound("rare", 1)` | rare |
| [spring.luau:379](../systems/decor/src/shared/Acts/spring.luau#L379) | stamp | `:Sound("squeak", 0.7)` | squeak |
| [spring.luau:385](../systems/decor/src/shared/Acts/spring.luau#L385) | stamp | `:Sound("sneeze", 0.6)` | sneeze |
| [spring.luau:407](../systems/decor/src/shared/Acts/spring.luau#L407) | stamp | `:Sound("open", 1.3)` | open |
| [spring.luau:429](../systems/decor/src/shared/Acts/spring.luau#L429) | stamp | `:Sound("coin", 1.2)` | coin |
| [spring.luau:437](../systems/decor/src/shared/Acts/spring.luau#L437) | stamp | `:Sound("rustle", 1.4, 0.6)` | rustle |
| [spring.luau:440](../systems/decor/src/shared/Acts/spring.luau#L440) | stamp | `:Sound("whoosh", 1.2, 0.6)` | whoosh |
| [spring.luau:445](../systems/decor/src/shared/Acts/spring.luau#L445) | stamp | `:Sound("wood", 0.9, 0.4)` | wood |
| [spring.luau:449](../systems/decor/src/shared/Acts/spring.luau#L449) | stamp | `:Sound("surprised", 1.3, 0.6)` | surprised |
| [spring.luau:457](../systems/decor/src/shared/Acts/spring.luau#L457) | stamp | `:Sound("press", 0.5)` | press |
| [spring.luau:468](../systems/decor/src/shared/Acts/spring.luau#L468) | stamp | `:Sound("bump", 1.2 + 0.1 * index)` | bump |
| [spring.luau:490](../systems/decor/src/shared/Acts/spring.luau#L490) | stamp | `:Sound("surprised", 1.2)` | surprised |
| [spring.luau:504](../systems/decor/src/shared/Acts/spring.luau#L504) | stamp | `:Sound("squeak", 1.7, 0.6)` | squeak |
| [spring.luau:507](../systems/decor/src/shared/Acts/spring.luau#L507) | stamp | `:Sound("giggle", 0.8)` | giggle |
| [spring.luau:524](../systems/decor/src/shared/Acts/spring.luau#L524) | stamp | `:Sound("giggle", 0.7)` | giggle |
| [spring.luau:542](../systems/decor/src/shared/Acts/spring.luau#L542) | stamp | `:Sound("rustle", 0.7)` | rustle |
| [spring.luau:547](../systems/decor/src/shared/Acts/spring.luau#L547) | stamp | `:Sound("sad", 1.4, 0.6)` | sad |
| [spring.luau:554](../systems/decor/src/shared/Acts/spring.luau#L554) | stamp | `:Sound("evolve", 1.3, 0.7)` | evolve |
| [spring.luau:563](../systems/decor/src/shared/Acts/spring.luau#L563) | stamp | `:Sound("rustle", 0.5)` | rustle |
| [spring.luau:574](../systems/decor/src/shared/Acts/spring.luau#L574) | stamp | `:Sound("squeak", 1.6)` | squeak |
| [spring.luau:601](../systems/decor/src/shared/Acts/spring.luau#L601) | stamp | `:Sound("whoosh", 0.8, 0.5)` | whoosh |
| [spring.luau:611](../systems/decor/src/shared/Acts/spring.luau#L611) | stamp | `:Sound("bump", 0.8 + 0.1 * index, 0.4)` | bump |
| [spring.luau:615](../systems/decor/src/shared/Acts/spring.luau#L615) | stamp | `:Sound("pop", 0.9)` | pop |
| [spring.luau:627](../systems/decor/src/shared/Acts/spring.luau#L627) | stamp | `:Sound("asks", 1)` | asks |
| [spring.luau:630](../systems/decor/src/shared/Acts/spring.luau#L630) | stamp | `:Sound("surprised", 1.1)` | surprised |
| [spring.luau:644](../systems/decor/src/shared/Acts/spring.luau#L644) | stamp | `:Sound("bounce", 0.6)` | bounce |
| [spring.luau:658](../systems/decor/src/shared/Acts/spring.luau#L658) | stamp | `:Sound("thud", 1.2)` | thud |
| [spring.luau:662](../systems/decor/src/shared/Acts/spring.luau#L662) | stamp | `:Sound("cheer", 1.2)` | cheer |
| [toon.luau:12](../systems/decor/src/shared/Acts/toon.luau#L12) | boing | `:Sound("bounce", 1.5 - 0.05 * studs)` | bounce |
| [toon.luau:46](../systems/decor/src/shared/Acts/toon.luau#L46) | press | `:Sound("bounce", 1 + 0.1 * index, 0.7)` | bounce |
| [toon.luau:53](../systems/decor/src/shared/Acts/toon.luau#L53) | press | `:Sound("bounce", 0.4, 1)` | bounce |
| [toon.luau:70](../systems/decor/src/shared/Acts/toon.luau#L70) | press | `:Sound("gulp", 0.7)` | gulp |
| [toon.luau:77](../systems/decor/src/shared/Acts/toon.luau#L77) | press | `:Sound("giggle", 0.8)` | giggle |
| [toon.luau:96](../systems/decor/src/shared/Acts/toon.luau#L96) | press | `:Sound("bang", 0.7, 0.5)` | bang |
| [toon.luau:106](../systems/decor/src/shared/Acts/toon.luau#L106) | press | `:Sound("sad")` | sad |
| [toon.luau:112](../systems/decor/src/shared/Acts/toon.luau#L112) | press | `:Sound("splash")` | splash |
| [toon.luau:126](../systems/decor/src/shared/Acts/toon.luau#L126) | press | `:Sound("gulp", 0.6)` | gulp |
| [toon.luau:134](../systems/decor/src/shared/Acts/toon.luau#L134) | press | `:Sound("burp", 0.7)` | burp |
| [toon.luau:143](../systems/decor/src/shared/Acts/toon.luau#L143) | press | `:Sound("splash")` | splash |
| [toon.luau:155](../systems/decor/src/shared/Acts/toon.luau#L155) | press | `:Sound("rain", 1, 0.5)` | rain |
| [toon.luau:171](../systems/decor/src/shared/Acts/toon.luau#L171) | press | `:Sound("creak", 1.2 + 0.2 * index, 0.5)` | creak |
| [toon.luau:181](../systems/decor/src/shared/Acts/toon.luau#L181) | press | `:Sound("squeak", 1.3)` | squeak |
| [toon.luau:182](../systems/decor/src/shared/Acts/toon.luau#L182) | press | `:Sound("bounce", 1.2)` | bounce |
| [toon.luau:215](../systems/decor/src/shared/Acts/toon.luau#L215) | press | `:Sound("eat")` | eat |
| [toon.luau:221](../systems/decor/src/shared/Acts/toon.luau#L221) | press | `:Sound("pop")` | pop |
| [toon.luau:229](../systems/decor/src/shared/Acts/toon.luau#L229) | press | `:Sound("gulp", 0.5)` | gulp |
| [toon.luau:243](../systems/decor/src/shared/Acts/toon.luau#L243) | press | `:Sound("charge", 1.3, 0.6)` | charge |
| [toon.luau:247](../systems/decor/src/shared/Acts/toon.luau#L247) | press | `:Sound("bang", 1.4, 0.7)` | bang |
| [toon.luau:281](../systems/decor/src/shared/Acts/toon.luau#L281) | press | `:Sound("bang", 0.7)` | bang |
| [toon.luau:292](../systems/decor/src/shared/Acts/toon.luau#L292) | press | `:Sound("whoosh")` | whoosh |
| [toon.luau:308](../systems/decor/src/shared/Acts/toon.luau#L308) | press | `:Sound("ready")` | ready |
| [toon.luau:317](../systems/decor/src/shared/Acts/toon.luau#L317) | press | `:Sound("creak", 0.6)` | creak |
| [toon.luau:325](../systems/decor/src/shared/Acts/toon.luau#L325) | press | `:Sound("breath", 1.2)` | breath |
| [toon.luau:330](../systems/decor/src/shared/Acts/toon.luau#L330) | press | `:Sound("sneeze", 0.9)` | sneeze |
| [toon.luau:349](../systems/decor/src/shared/Acts/toon.luau#L349) | press | `:Sound("rustle", 0.6)` | rustle |
| [toon.luau:352](../systems/decor/src/shared/Acts/toon.luau#L352) | press | `:Sound("sneeze", 0.7)` | sneeze |
| [toon.luau:368](../systems/decor/src/shared/Acts/toon.luau#L368) | press | `:Sound("slide", 1.3)` | slide |
| [toon.luau:381](../systems/decor/src/shared/Acts/toon.luau#L381) | press | `:Sound("pop", 0.7)` | pop |
| [toon.luau:390](../systems/decor/src/shared/Acts/toon.luau#L390) | press | `:Sound("pop", 0.4)` | pop |
| [toon.luau:413](../systems/decor/src/shared/Acts/toon.luau#L413) | press | `:Sound("bell", 1.4)` | bell |
| [toon.luau:424](../systems/decor/src/shared/Acts/toon.luau#L424) | press | `:Sound("bell", 1.1)` | bell |
| [toon.luau:435](../systems/decor/src/shared/Acts/toon.luau#L435) | press | `:Sound("squeak", 1.4)` | squeak |
| [toon.luau:446](../systems/decor/src/shared/Acts/toon.luau#L446) | press | `:Sound("bell", 0.5, 1)` | bell |
| [toon.luau:458](../systems/decor/src/shared/Acts/toon.luau#L458) | press | `:Sound("bell", 0.3, 1)` | bell |
| [toon.luau:459](../systems/decor/src/shared/Acts/toon.luau#L459) | press | `:Sound("bang", 0.5, 0.6)` | bang |
| [Piece.luau:21](../systems/decor/src/shared/World/Piece.luau#L21) |  | `:Sound(name, pitch?, volume?)` |  |
| [Piece.luau:297](../systems/decor/src/shared/World/Piece.luau#L297) | Piece:Sound | `Sound:Play( name, { at = self:Out(place(self, nil)), pitch = deep(self, pitch), v...)` |  |
| [Piece.luau:306](../systems/decor/src/shared/World/Piece.luau#L306) | Piece:Note | `Sound:Note(step, { volume = 0.7 })` |  |
| [Piece.luau:381](../systems/decor/src/shared/World/Piece.luau#L381) | Piece:Flat | `:Sound("bounce", 0.8)` | bounce |
| [Piece.luau:403](../systems/decor/src/shared/World/Piece.luau#L403) | Piece:Touch | `:Sound("squeak", 0.7)` | squeak |

## dreams

| where | in | call | sound |
|---|---|---|---|
| [Calls.luau:94](../systems/dreams/src/client/Calls.luau#L94) | Calls.morning | `Sound:Play("size", { body = 0, was = 3 })` | size |
| [Live.luau:314](../systems/dreams/src/client/World/Live.luau#L314) | Live:Act | `Sound:Play("clash", { body = act.size or 1, other = 1 })` | clash |
| [Live.luau:317](../systems/dreams/src/client/World/Live.luau#L317) | Live:Act | `Sound:Play("squeak", { at = at })` | squeak |
| [Memory.luau:70](../systems/dreams/src/client/World/Memory.luau#L70) | Memory:Known | `Sound:Voice(self._who.line, "happy", { body = 0, at = at })` |  |
| [Trouble.luau:67](../systems/dreams/src/client/World/Trouble.luau#L67) | ball | `Sound:Play("burp", {})` | burp |
| [Trouble.luau:74](../systems/dreams/src/client/World/Trouble.luau#L74) | ball | `Sound:Play("bubble", {})` | bubble |
| [Trouble.luau:91](../systems/dreams/src/client/World/Trouble.luau#L91) | ball | `Sound:Play("trick.blackhole", {})` | trick.blackhole |
| [Trouble.luau:107](../systems/dreams/src/client/World/Trouble.luau#L107) | ball | `Sound:Play("thud", {})` | thud |
| [Trouble.luau:113](../systems/dreams/src/client/World/Trouble.luau#L113) | ball | `Sound:Play("trick.lasso", {})` | trick.lasso |
| [Trouble.luau:227](../systems/dreams/src/client/World/Trouble.luau#L227) | Trouble:Step | `Sound:Play("sizzle", {})` | sizzle |
| [Trouble.luau:364](../systems/dreams/src/client/World/Trouble.luau#L364) | Trouble:Lent | `Sound:Play("trick." .. power.id, {})` | trick. |
| [Trouble.luau:379](../systems/dreams/src/client/World/Trouble.luau#L379) | Trouble:Act | `Sound:Play("thunder", { volume = 0.6 })` | thunder |
| [Trouble.luau:384](../systems/dreams/src/client/World/Trouble.luau#L384) | Trouble:Act | `Sound:Play("trick.bloom", {})` | trick.bloom |
| [Trouble.luau:387](../systems/dreams/src/client/World/Trouble.luau#L387) | Trouble:Act | `Sound:Play("trick.echo", {})` | trick.echo |
| [Wish.luau:25](../systems/dreams/src/client/World/Wish.luau#L25) | Wish:Step | `Sound:Play("unlock", {})` | unlock |
| [Wish.luau:58](../systems/dreams/src/client/World/Wish.luau#L58) | Wish:True | `Sound:Play("fanfare", {})` | fanfare |
| [init.luau:288](../systems/dreams/src/client/init.luau#L288) | step | `Sound:Play(if now.body.Tossed then "whoosh" else "jump", {})` | whoosh, jump |
| [init.luau:298](../systems/dreams/src/client/init.luau#L298) | step | `Sound:Voice(row.sleepers[1].line, "snore", { body = 3 })` |  |
| [init.luau:357](../systems/dreams/src/client/init.luau#L357) | Dreams.Init | `Sound:Note(act.size * 4, {})` |  |

## eggs

| where | in | call | sound |
|---|---|---|---|
| [Born.luau:153](../systems/eggs/src/client/Born.luau#L153) | Born:Show | `Sound:Play("sticker", { volume = 0.9 })` | sticker |
| [Born.luau:192](../systems/eggs/src/client/Born.luau#L192) | Born:Fly | `Sound:Play("sticker", { pitch = 1.2 })` | sticker |
| [Born.luau:193](../systems/eggs/src/client/Born.luau#L193) | Born:Fly | `Buzz("light")` |  |
| [Book.luau:78](../systems/eggs/src/client/Screens/Book.luau#L78) | exact | `Sound:Play("page", { pitch = 0.96 + 0.02 * to })` | page |
| [Book.luau:129](../systems/eggs/src/client/Screens/Book.luau#L129) | exact | `Sound:Play("sticker")` | sticker |
| [Book.luau:130](../systems/eggs/src/client/Screens/Book.luau#L130) | exact | `Buzz("medium")` |  |
| [Book.luau:136](../systems/eggs/src/client/Screens/Book.luau#L136) | exact | `Sound:Play("unlock")` | unlock |
| [Board.luau:189](../systems/eggs/src/client/World/Board.luau#L189) | Board:Poke | `Sound:Play("bounce", { volume = 0.5, pitch = 1.3 })` | bounce |
| [Board.luau:190](../systems/eggs/src/client/World/Board.luau#L190) | Board:Poke | `Sound:Note((table.find(Coats.List, row) or 1) - 1)` |  |
| [Board.luau:191](../systems/eggs/src/client/World/Board.luau#L191) | Board:Poke | `Buzz("light")` |  |
| [Board.luau:200](../systems/eggs/src/client/World/Board.luau#L200) | Board:Ahead | `Sound:Play("tick", { pitch = 0.8 + 0.15 * to })` | tick |
| [Board.luau:201](../systems/eggs/src/client/World/Board.luau#L201) | Board:Ahead | `Sound:Play("tap", { pitch = 0.9 + 0.1 * to })` | tap |
| [Board.luau:202](../systems/eggs/src/client/World/Board.luau#L202) | Board:Ahead | `Buzz("light")` |  |
| [Board.luau:441](../systems/eggs/src/client/World/Board.luau#L441) | Board:Step | `Sound:Play("tick", { pitch = 0.7, volume = 0.6 })` | tick |
| [Cell.luau:93](../systems/eggs/src/client/World/Cell.luau#L93) | Cell:Fill | `Sound:Play("tick", { pitch = 2 ^ (self._lit / 12), volume = 0.7 })` | tick |
| [Egg.luau:145](../systems/eggs/src/client/World/Egg.luau#L145) | Egg:Hiccup | `Sound:Play("pop", { at = self.Host, pitch = 1.7 - 0.2 * self.Size, volume = 0.5 })` | pop |
| [Egg.luau:170](../systems/eggs/src/client/World/Egg.luau#L170) | Egg:Touch | `Sound:Play("squeak", { at = self.Host, pitch = 1.5 - 0.15 * self.Size, volume = 0...)` | squeak |
| [Egg.luau:171](../systems/eggs/src/client/World/Egg.luau#L171) | Egg:Touch | `Buzz("light")` |  |
| [Egg.luau:179](../systems/eggs/src/client/World/Egg.luau#L179) | Egg:_whim | `Sound:Play( "wobble", { at = self.Host, pitch = 1.35 - 0.12 * self.Size, volume =...)` | wobble |
| [Egg.luau:191](../systems/eggs/src/client/World/Egg.luau#L191) | Egg:_whim | `Sound:Play("purr", { at = self.Host, pitch = 1.6, volume = 0.35 })` | purr |
| [Egg.luau:259](../systems/eggs/src/client/World/Egg.luau#L259) | Egg:Charge | `Sound:Play("charge", { at = self.Host })` | charge |
| [Hatch.luau:589](../systems/eggs/src/client/World/Hatch.luau#L589) | Hatch:_crack | `Moment( "crack", egg.Host, { size = egg.Scale * (0.7 + 0.25 * level), pitch =...)` | crack |
| [Hatch.luau:627](../systems/eggs/src/client/World/Hatch.luau#L627) | Hatch:_light | `Sound:Play("charge", { at = egg.Host, pitch = 0.9 + 0.12 * shell.rarity })` | charge |
| [Hatch.luau:639](../systems/eggs/src/client/World/Hatch.luau#L639) | Hatch:_light | `Moment("legendary", egg.Host.Position, { colour = rarity.colour, size = 1.3 })` | breath, legendary |
| [Hatch.luau:677](../systems/eggs/src/client/World/Hatch.luau#L677) | Hatch:_open | `Moment("hatch", middle, { size = 0.7 * scale + 0.2, colour = rarity.colour })` | hatch |
| [Hatch.luau:735](../systems/eggs/src/client/World/Hatch.luau#L735) | Hatch:_speak | `Sound:Voice(show.shell.line, "surprised", { kg = Laws.NEWBORN_KG, at = if body and...)` |  |
| [Hatch.luau:841](../systems/eggs/src/client/World/Hatch.luau#L841) | Endings.hat | `Sound:Play("pop", { at = lid.Host, pitch = 1.2 })` | pop |
| [Hatch.luau:847](../systems/eggs/src/client/World/Hatch.luau#L847) | Endings.hat | `Sound:Play("flick", { at = lid.Host })` | flick |
| [Hatch.luau:861](../systems/eggs/src/client/World/Hatch.luau#L861) | Endings.roll | `Sound:Play("roll", { at = cup.Host })` | roll |
| [Hatch.luau:889](../systems/eggs/src/client/World/Hatch.luau#L889) | Endings.back | `Sound:Play("sneeze", { at = body:Anchor("head"), pitch = 1.2 })` | sneeze |
| [Hatch.luau:919](../systems/eggs/src/client/World/Hatch.luau#L919) | Endings.spin | `Sound:Play("spin", { at = lid.Host })` | spin |
| [Hatch.luau:947](../systems/eggs/src/client/World/Hatch.luau#L947) | Hatch:_finish | `Sound:Play("flick", { at = show.lid.Host })` | flick |
| [Hatch.luau:1028](../systems/eggs/src/client/World/Hatch.luau#L1028) | States.roll | `Sound:Play( "bounce", { at = egg.Host, pitch = 1.2 - 0.1 * egg.Size + 0.1 * bounc...)` | bounce |
| [Hatch.luau:1044](../systems/eggs/src/client/World/Hatch.luau#L1044) | States.roll | `Sound:Play("rustle", { at = egg.Host })` | rustle |
| [Hatch.luau:1084](../systems/eggs/src/client/World/Hatch.luau#L1084) | States.sit | `Sound:Play("poof", { at = egg.Host.Position })` | poof |
| [Hatch.luau:1098](../systems/eggs/src/client/World/Hatch.luau#L1098) | States.glow | `Moment("rare", egg.Host.Position, { colour = Lines.Rarities[3].colour, size =...)` | breath, rare |
| [Lights.luau:99](../systems/eggs/src/client/World/Lights.luau#L99) | Lights:_begin | `Sound:Play(if light.rarity == 4 then "legendary" else "rare", { volume = 0.35 })` | legendary, rare |
| [Rim.luau:99](../systems/eggs/src/client/World/Rim.luau#L99) | Rim:_land | `Sound:Play("press", { at = at, pitch = 0.62, volume = 1.1 })` | press |
| [Rim.luau:100](../systems/eggs/src/client/World/Rim.luau#L100) | Rim:_land | `Sound:Play("splat", { at = at, pitch = 0.9 + 0.03 * index, volume = 0.7 })` | splat |
| [Rim.luau:102](../systems/eggs/src/client/World/Rim.luau#L102) | Rim:_land | `Buzz("light")` |  |
| [Rim.luau:109](../systems/eggs/src/client/World/Rim.luau#L109) | Rim:_light | `Sound:Play("star", { at = at, pitch = 0.8 * STEP ^ (index - 1), volume = 0.8 })` | star |
| [Rim.luau:227](../systems/eggs/src/client/World/Rim.luau#L227) | Rim:Step | `Sound:Play( "star", { at = give.egg.Host, pitch = 0.8 * STEP ^ (index - 1), volum...)` | star |
| [Runs.luau:279](../systems/eggs/src/client/World/Runs.luau#L279) | Runs.new | `Sound:Play(row.sound, { at = body:Anchor("head"), pitch = row.pitch or 1.2, volum...)` |  |
| [Toys.luau:80](../systems/eggs/src/client/World/Toys.luau#L80) | Toys:Add | `Sound:Play("bounce", { at = host, pitch = 1.3 })` | bounce |
| [Toys.luau:81](../systems/eggs/src/client/World/Toys.luau#L81) | Toys:Add | `Buzz("light")` |  |
| [Toys.luau:122](../systems/eggs/src/client/World/Toys.luau#L122) | Toy:_step | `Sound:Play("bounce", { at = self.Host, pitch = 1.25, volume = loud })` | bounce |
| [Whims.luau:74](../systems/eggs/src/client/World/Whims.luau#L74) | Plays.sneeze | `Sound:Play("sniff", { at = egg.Host, pitch = 1.3 + 0.15 * breath, volume = 0.6 })` | sniff |
| [Whims.luau:83](../systems/eggs/src/client/World/Whims.luau#L83) | Plays.sneeze | `Sound:Play("sneeze", { at = egg.Host, pitch = 1.5 })` | sneeze |
| [Whims.luau:90](../systems/eggs/src/client/World/Whims.luau#L90) | Plays.sneeze | `Sound:Play("giggle", { at = egg.Host, pitch = 1.5, volume = 0.6 })` | giggle |
| [Whims.luau:117](../systems/eggs/src/client/World/Whims.luau#L117) | Plays.roll | `Sound:Play("roll", { at = egg.Host, volume = 0.7 })` | roll |
| [Whims.luau:142](../systems/eggs/src/client/World/Whims.luau#L142) | Plays.roll | `Sound:Play("squeak", { at = egg.Host, pitch = 1.4 })` | squeak |
| [Whims.luau:152](../systems/eggs/src/client/World/Whims.luau#L152) | Plays.roll | `Sound:Play("rustle", { at = egg.Host })` | rustle |
| [Whims.luau:175](../systems/eggs/src/client/World/Whims.luau#L175) | Plays.hum | `Band:Hit("hum", { midi = C5 + note + Stage.Band:Key(), length = math.min(rest, ...)` |  |
| [Whims.luau:176](../systems/eggs/src/client/World/Whims.luau#L176) | Plays.hum | `Band:Key()` |  |
| [Whims.luau:226](../systems/eggs/src/client/World/Whims.luau#L226) | Plays.dream | `Sound:Play("snore", { at = egg.Host, pitch = 1.7, volume = 0.6 })` | snore |
| [Whims.luau:235](../systems/eggs/src/client/World/Whims.luau#L235) | Plays.dream | `Sound:Play("bubble", { at = egg.Host, pitch = 1 + 0.12 * at, volume = 0.6 })` | bubble |
| [Whims.luau:250](../systems/eggs/src/client/World/Whims.luau#L250) | Whims:Stop | `Sound:Play("pop", { at = self._show.egg.Host, pitch = 1.3 })` | pop |
| [init.luau:181](../systems/eggs/src/client/init.luau#L181) | arrive | `Sound:Play("pop")` | pop |

## flight

| where | in | call | sound |
|---|---|---|---|
| [Act.luau:38](../systems/flight/src/client/Tricks/Act.luau#L38) |  | `:Sound(name, pitch?, volume?)` |  |
| [Act.luau:196](../systems/flight/src/client/Tricks/Act.luau#L196) | Act:Do | `Sound:Voice(self.line.id, says, { kg = self._t.kg(self.line.id), volume = 0.8 })` |  |
| [Act.luau:420](../systems/flight/src/client/Tricks/Act.luau#L420) | Act:Sound | `Sound:Play(name, { pitch = (pitch or 1) * PITCH[self.k], volume = volume or 0.9 })` |  |
| [Act.luau:424](../systems/flight/src/client/Tricks/Act.luau#L424) | Act | `:Own(name: string)` |  |
| [Act.luau:425](../systems/flight/src/client/Tricks/Act.luau#L425) | Act:Own | `Sound:Play(name, { pitch = PITCH[self.k], volume = 0.9, baby = self.k == 1 })` |  |
| [Duets.luau:16](../systems/flight/src/client/Tricks/Duets.luau#L16) |  | `:Sound(name, pitch?, volume?)` |  |
| [Duets.luau:145](../systems/flight/src/client/Tricks/Duets.luau#L145) | Finale:Sound | `Sound:Play(name, { pitch = pitch or 1, volume = volume or 0.8 })` |  |
| [Duets.luau:708](../systems/flight/src/client/Tricks/Duets.luau#L708) | spin | `:Sound("heart")` | heart |
| [Gifts.luau:61](../systems/flight/src/client/Tricks/Gifts.luau#L61) | alone | `Sound:Note(index + 2, { volume = 0.9 })` |  |
| [batterfly.luau:44](../systems/flight/src/client/Tricks/batterfly.luau#L44) |  | `:Sound("trick.echo", 0.6)` | trick.echo |
| [boolet.luau:56](../systems/flight/src/client/Tricks/boolet.luau#L56) |  | `:Sound("trick.bubble", 1.5, 0.6)` | trick.bubble |
| [bubblin.luau:69](../systems/flight/src/client/Tricks/bubblin.luau#L69) |  | `:Sound("tap", 1.5)` | tap |
| [castlet.luau:77](../systems/flight/src/client/Tricks/castlet.luau#L77) |  | `:Sound("bump")` | bump |
| [gravitoad.luau:32](../systems/flight/src/client/Tricks/gravitoad.luau#L32) |  | `:Sound("gulp", 1 + index * 0.1, 0.5)` | gulp |
| [init.luau:237](../systems/flight/src/client/Tricks/init.luau#L237) | Tricks:Start | `:Own("trick." .. line)` |  |
| [init.luau:350](../systems/flight/src/client/Tricks/init.luau#L350) | Tricks:_play | `Sound:Play("tap", { pitch = 1.4 })` | tap |
| [pebblet.luau:63](../systems/flight/src/client/Tricks/pebblet.luau#L63) |  | `:Sound("wood", 1.2, 0.8)` | wood |
| [wyrmlet.luau:55](../systems/flight/src/client/Tricks/wyrmlet.luau#L55) |  | `:Sound("clink", 0.6, 1)` | clink |
| [yetikit.luau:62](../systems/flight/src/client/Tricks/yetikit.luau#L62) |  | `:Sound("splat", 1.2, 0.8)` | splat |
| [Smash.luau:139](../systems/flight/src/client/World/Smash.luau#L139) | Smash:_cue | `Sound:Play(row.sound, { pitch = row.pitch or 1, volume = 0.9 })` |  |
| [Smash.luau:185](../systems/flight/src/client/World/Smash.luau#L185) | Smash:Step | `:_cue(way.cue[self._done])` |  |
| [init.luau:403](../systems/flight/src/client/init.luau#L403) | fever | `Moment("fever", flight.flyer.Middle().Position, { ride = scarf, stream = back...)` | fever |
| [init.luau:405](../systems/flight/src/client/init.luau#L405) | fever | `Band:Energy(1)` |  |
| [init.luau:415](../systems/flight/src/client/init.luau#L415) | fever | `Band:Energy(0.7)` |  |
| [init.luau:416](../systems/flight/src/client/init.luau#L416) | fever | `Sound:Play("feverEnd")` | feverEnd |
| [init.luau:434](../systems/flight/src/client/init.luau#L434) | event | `Sound:Note(min(tally.chain + flight.streak % 8, LOUDEST), { volume = 0.8, grid = ...)` |  |
| [init.luau:441](../systems/flight/src/client/init.luau#L441) | event | `Sound:Play("ring", { pitch = 1 + 0.045 * (tally.chain % 10) })` | ring |
| [init.luau:442](../systems/flight/src/client/init.luau#L442) | event | `Sound:Note(min(tally.chain + 2, LOUDEST), { volume = 1 })` |  |
| [init.luau:443](../systems/flight/src/client/init.luau#L443) | event | `Buzz("light")` |  |
| [init.luau:456](../systems/flight/src/client/init.luau#L456) | event | `Sound:Play("miss")` | miss |
| [init.luau:463](../systems/flight/src/client/init.luau#L463) | event | `Moment("hazard", at)` | bump |
| [init.luau:465](../systems/flight/src/client/init.luau#L465) | event | `Sound:Play("wobble")` | wobble |
| [init.luau:477](../systems/flight/src/client/init.luau#L477) | event | `Sound:Play(if what == "smash" then "shatter" else "pop")` | shatter, pop |
| [init.luau:479](../systems/flight/src/client/init.luau#L479) | event | `Buzz("medium")` |  |
| [init.luau:485](../systems/flight/src/client/init.luau#L485) | event | `Sound:Note(tally.glow + 3, { volume = 1 })` |  |
| [init.luau:486](../systems/flight/src/client/init.luau#L486) | event | `Buzz("light")` |  |
| [init.luau:492](../systems/flight/src/client/init.luau#L492) | event | `Sound:Play("weather")` | weather |
| [init.luau:495](../systems/flight/src/client/init.luau#L495) | event | `Buzz("medium")` |  |
| [init.luau:517](../systems/flight/src/client/init.luau#L517) | Flight._trick | `Buzz("medium")` |  |
| [init.luau:682](../systems/flight/src/client/init.luau#L682) | rules | `Sound:Play("rule")` | rule |
| [init.luau:721](../systems/flight/src/client/init.luau#L721) | gauges | `Sound:Play("ready")` | ready |
| [init.luau:744](../systems/flight/src/client/init.luau#L744) | fly | `Sound:Play("pop")` | pop |
| [init.luau:863](../systems/flight/src/client/init.luau#L863) | rocket | `Band:Hush({ roll = 0.5 })` |  |
| [init.luau:880](../systems/flight/src/client/init.luau#L880) | record | `Moment("record", at)` | record |
| [init.luau:889](../systems/flight/src/client/init.luau#L889) | best | `Sound:Play("perfect")` | perfect |
| [init.luau:891](../systems/flight/src/client/init.luau#L891) | best | `Buzz("light")` |  |
| [init.luau:902](../systems/flight/src/client/init.luau#L902) | ladder | `Band:Hush({ chord = true })` |  |
| [init.luau:903](../systems/flight/src/client/init.luau#L903) | ladder | `Sound:Play("breath")` | breath |
| [init.luau:950](../systems/flight/src/client/init.luau#L950) | gift | `Band:Hush({ roll = GIFT + quiet })` |  |
| [init.luau:951](../systems/flight/src/client/init.luau#L951) | gift | `Sound:Play("breath")` | breath |
| [init.luau:979](../systems/flight/src/client/init.luau#L979) | giving | `Sound:Play("clunk", { pitch = 1.3, volume = 0.7 })` | clunk |
| [init.luau:982](../systems/flight/src/client/init.luau#L982) | giving | `Buzz("light")` |  |
| [init.luau:1013](../systems/flight/src/client/init.luau#L1013) | topping | `Sound:Play("rocket", { pitch = 0.8 + 0.05 * rung })` | rocket |
| [init.luau:1014](../systems/flight/src/client/init.luau#L1014) | topping | `Sound:Note(rung + 1, { volume = 1 })` |  |
| [init.luau:1015](../systems/flight/src/client/init.luau#L1015) | topping | `Buzz("light")` |  |
| [init.luau:1188](../systems/flight/src/client/init.luau#L1188) | Flight._dive | `Sound:Play("whoosh")` | whoosh |
| [init.luau:1189](../systems/flight/src/client/init.luau#L1189) | Flight._dive | `Band:Bang()` |  |
| [init.luau:1190](../systems/flight/src/client/init.luau#L1190) | Flight._dive | `Band:Energy(0.7)` |  |
| [init.luau:1191](../systems/flight/src/client/init.luau#L1191) | Flight._dive | `Buzz("medium")` |  |
| [init.luau:1229](../systems/flight/src/client/init.luau#L1229) | canopy | `Sound:Play("parachute")` | parachute |
| [init.luau:1232](../systems/flight/src/client/init.luau#L1232) | canopy | `Buzz("medium")` |  |
| [init.luau:1264](../systems/flight/src/client/init.luau#L1264) | diving | `Sound:Play("clunk")` | clunk |
| [init.luau:1265](../systems/flight/src/client/init.luau#L1265) | diving | `Sound:Play("fall", { volume = 0.5 })` | fall |
| [init.luau:1295](../systems/flight/src/client/init.luau#L1295) | diving | `Sound:Play("aim", { pitch = AIM[beat] })` | aim |
| [init.luau:1328](../systems/flight/src/client/init.luau#L1328) | tapped | `Sound:Play("tap")` | tap |
| [init.luau:1338](../systems/flight/src/client/init.luau#L1338) | bullseye | `Moment("bullseye", at)` | bullseye |
| [init.luau:1343](../systems/flight/src/client/init.luau#L1343) | bullseye | `Sound:Play("near")` | near |
| [init.luau:1358](../systems/flight/src/client/init.luau#L1358) | land | `Moment("land.light", spot.Position)` | land |
| [init.luau:1528](../systems/flight/src/client/init.luau#L1528) | home | `Band:Resume()` |  |
| [init.luau:1529](../systems/flight/src/client/init.luau#L1529) | home | `Band:Energy(0.1)` |  |
| [init.luau:1815](../systems/flight/src/client/init.luau#L1815) | Flight:Begin | `Band:Energy(0.7)` |  |
| [init.luau:1846](../systems/flight/src/client/init.luau#L1846) | Flight:Answer | `Sound:Play("rewind")` | rewind |
| [init.luau:1923](../systems/flight/src/client/init.luau#L1923) | Flight._sum | `Sound:Play("tally")` | tally |
| [init.luau:1925](../systems/flight/src/client/init.luau#L1925) | Flight._sum | `Sound:Play(if all then "fanfare" else "tally", { pitch = if all then 1 else 1.12 ...)` | fanfare, tally |

## folk

| where | in | call | sound |
|---|---|---|---|
| [Blanket.luau:91](../systems/folk/src/client/World/Blanket.luau#L91) | Blanket:_body | `Sound:Play("pop", { at = place.Position, pitch = 1.2 })` | pop |
| [Blanket.luau:226](../systems/folk/src/client/World/Blanket.luau#L226) | Blanket:Row | `Sound:Play("rustle", { at = self._place.Position })` | rustle |
| [Blanket.luau:261](../systems/folk/src/client/World/Blanket.luau#L261) | Blanket:_raised | `Sound:Play("heart", { at = at.Position, pitch = 1.2 })` | heart |
| [Blanket.luau:294](../systems/folk/src/client/World/Blanket.luau#L294) | Blanket:Swapped | `Sound:Voice(event.got.line, "happy", { kg = 3, at = at })` |  |
| [Lanterns.luau:63](../systems/folk/src/client/World/Lanterns.luau#L63) | Lanterns:Press | `Sound:Play("ding", { at = self:Bowl(lights) })` | ding |
| [Lanterns.luau:174](../systems/folk/src/client/World/Lanterns.luau#L174) | Lanterns:Row | `Sound:Play("bell", { at = self.Middle })` | bell |
| [Lanterns.luau:176](../systems/folk/src/client/World/Lanterns.luau#L176) | Lanterns:Row | `Sound:Play("fanfare", { at = self.Middle })` | fanfare |
| [Person.luau:110](../systems/folk/src/client/World/Person.luau#L110) | Person:Greeted | `Sound:Play("giggle", { at = self.Host, pitch = 1.2 })` | giggle |
| [Person.luau:127](../systems/folk/src/client/World/Person.luau#L127) | Person:Won | `Sound:Play("giggle", { at = self.Host })` | giggle |
| [Person.luau:153](../systems/folk/src/client/World/Person.luau#L153) | Person:_tell | `Sound:Play("squeak", { at = self.Host, pitch = 1.9 })` | squeak |
| [Person.luau:205](../systems/folk/src/client/World/Person.luau#L205) | Person:Step | `Sound:Play("asks", { at = self.Host, pitch = 1.35, volume = 0.7 })` | asks |
| [Sack.luau:90](../systems/folk/src/client/World/Sack.luau#L90) | Sack:_fly | `Sound:Play("pop", { at = self.Host, pitch = 0.8 + 0.2 * (self._row.step or 1) })` | pop |
| [Sack.luau:92](../systems/folk/src/client/World/Sack.luau#L92) | Sack:_fly | `Buzz("medium")` |  |
| [Sack.luau:144](../systems/folk/src/client/World/Sack.luau#L144) | Sack:Pull | `Sound:Play("squeak", { at = self.Host, pitch = 1.1 })` | squeak |
| [Sack.luau:145](../systems/folk/src/client/World/Sack.luau#L145) | Sack:Pull | `Buzz("light")` |  |
| [Sack.luau:154](../systems/folk/src/client/World/Sack.luau#L154) | Sack:Pull | `Sound:Play("giggle", { at = self.Host, pitch = 1.5, volume = 0.8 })` | giggle |
| [Sack.luau:173](../systems/folk/src/client/World/Sack.luau#L173) | Sack:Free | `Moment("hatch", self.Host, { size = 1.4 })` | hatch |
| [Sack.luau:263](../systems/folk/src/client/World/Sack.luau#L263) | Sack:Step | `Sound:Voice(self._freed.line, "surprised", { kg = 3, at = body.place.Position })` |  |
| [Sack.luau:280](../systems/folk/src/client/World/Sack.luau#L280) | Sack:Step | `Sound:Play("heart", { at = body.place.Position })` | heart |
| [init.luau:314](../systems/folk/src/client/init.luau#L314) | toss | `Sound:Play("whoosh", { at = from })` | whoosh |
| [init.luau:326](../systems/folk/src/client/init.luau#L326) | flying | `Sound:Play("jar", { at = at })` | jar |
| [init.luau:328](../systems/folk/src/client/init.luau#L328) | flying | `Buzz("light")` |  |
| [init.luau:416](../systems/folk/src/client/init.luau#L416) | Folk.Start | `Sound:Play("asks", {})` | asks |

## friends

| where | in | call | sound |
|---|---|---|---|
| [Pal.luau:124](../systems/friends/src/client/Pal.luau#L124) | Pal:_idle | `:Own("boop")` |  |
| [Pal.luau:126](../systems/friends/src/client/Pal.luau#L126) | Pal:_idle | `:Own(if rng:Next() < 0.5 then "play" else "boop")` |  |
| [Pal.luau:144](../systems/friends/src/client/Pal.luau#L144) | Pal:_idle | `:Own(SOLO[rng:Int(1, #SOLO)])` |  |

## hero

| where | in | call | sound |
|---|---|---|---|
| [Feels.luau:103](../systems/hero/src/client/Feels.luau#L103) | Feels.said | `Sound:Play( row.sound, { at = place, volume = (row.volume or 0.5) * (if own then ...)` |  |
| [starstorm.luau:384](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L384) |  | `:Sound("breath")` | breath |
| [starstorm.luau:392](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L392) |  | `:Sound("charge")` | charge |
| [starstorm.luau:408](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L408) |  | `:Sound("whoosh")` | whoosh |
| [starstorm.luau:438](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L438) |  | `:Sound("legendary")` | legendary |
| [starstorm.luau:439](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L439) |  | `:Sound("thunder")` | thunder |

## hero_fx

| where | in | call | sound |
|---|---|---|---|
| [Come.luau:12](../systems/hero_fx/src/shared/Build/Come.luau#L12) |  | `:Sound(name, volume?)` |  |
| [Come.luau:64](../systems/hero_fx/src/shared/Build/Come.luau#L64) | Come:Sound | `Sound:Play( name, { at = kit.hero.Parts[1], volume = (volume or 1) * (if kit.own ...)` |  |
| [Reel.luau:12](../systems/hero_fx/src/shared/Build/Reel.luau#L12) |  | `Reel.sound(when, name)` |  |
| [Reel.luau:13](../systems/hero_fx/src/shared/Build/Reel.luau#L13) |  | `Reel.short(when, sounds, face?)` |  |
| [Reel.luau:83](../systems/hero_fx/src/shared/Build/Reel.luau#L83) | Reel.hide | `Reel.sound(when: number, name: string)` |  |
| [Reel.luau:87](../systems/hero_fx/src/shared/Build/Reel.luau#L87) | Reel.sound | `:Sound(name)` |  |
| [Reel.luau:92](../systems/hero_fx/src/shared/Build/Reel.luau#L92) | Reel.sound | `Reel.short(when: number, sounds: { string }, face: string?)` |  |
| [Reel.luau:98](../systems/hero_fx/src/shared/Build/Reel.luau#L98) | Reel.short | `:Sound(sounds[1])` |  |
| [Reel.luau:109](../systems/hero_fx/src/shared/Build/Reel.luau#L109) | Reel.short | `:Sound(sounds[i])` |  |
| [comet.luau:501](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L501) | piece.step | `Reel.sound(0.12, "page")` | page |
| [comet.luau:509](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L509) | piece.step | `:Sound("wind")` | wind |
| [comet.luau:515](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L515) | piece.step | `:Sound("fall")` | fall |
| [comet.luau:522](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L522) | piece.step | `:Sound("alarm")` | alarm |
| [comet.luau:531](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L531) | piece.step | `:Sound("jump")` | jump |
| [comet.luau:532](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L532) | piece.step | `:Sound("whoosh")` | whoosh |
| [comet.luau:540](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L540) | piece.step | `:Sound("land")` | land |
| [comet.luau:549](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L549) | piece.step | `:Sound("rocket")` | rocket |
| [comet.luau:560](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L560) | piece.step | `:Sound("plink")` | plink |
| [comet.luau:564](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L564) | piece.step | `Reel.sound(SULK, "sad")` | sad |
| [comet.luau:568](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L568) | piece.step | `:Sound("crack")` | crack |
| [comet.luau:572](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L572) | piece.step | `Reel.sound(BORN - 1, "rise.comet")` | rise.comet |
| [comet.luau:576](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L576) | piece.step | `:Sound("shatter")` | shatter |
| [comet.luau:577](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L577) | piece.step | `:Sound("squeak")` | squeak |
| [comet.luau:586](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L586) | piece.step | `:Sound("heart")` | heart |
| [comet.luau:594](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L594) | piece.step | `:Sound("grow")` | grow |
| [comet.luau:608](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L608) | piece.step | `:Sound("awake.comet")` | awake.comet |
| [comet.luau:612](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L612) | piece.step | `Reel.sound(BORN + 0.4, "thunder")` | thunder |
| [comet.luau:619](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L619) | piece.step | `:Sound("cheer")` | cheer |
| [comet.luau:629](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L629) | piece.step | `:Sound("page")` | page |
| [comet.luau:636](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L636) | piece.step | `:Sound("thunder")` | thunder |
| [comet.luau:645](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L645) | piece.step | `:Sound("heart")` | heart |
| [comet.luau:651](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L651) | piece.step | `Reel.sound(SHUT - 0.26, "page")` | page |
| [comet.luau:660](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L660) | piece.step | `:Sound("pop")` | pop |
| [comet.luau:667](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L667) | piece.step | `Reel.short(0.35, { "charge", "awake.comet" })` | charge, awake.comet |
| [comet.luau:672](../systems/hero_fx/src/shared/Wear/awakening/comet.luau#L672) | piece.step | `Reel.short(0.55, { "charge", "awake.comet" })` | charge, awake.comet |
| [cometunit.luau:574](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L574) | ding | `:Sound(sound)` |  |
| [cometunit.luau:586](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L586) | ding | `:Sound("slide")` | slide |
| [cometunit.luau:593](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L593) | ding | `:Sound("bang")` | bang |
| [cometunit.luau:604](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L604) | ding | `:Sound("ratchet")` | ratchet |
| [cometunit.luau:624](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L624) | ding | `:Sound("alarm")` | alarm |
| [cometunit.luau:637](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L637) | ding | `:Sound("clank")` | clank |
| [cometunit.luau:644](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L644) | ding | `:Sound("ding")` | ding |
| [cometunit.luau:645](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L645) | ding | `:Sound("good")` | good |
| [cometunit.luau:653](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L653) | ding | `:Sound("rise.cometunit")` | rise.cometunit |
| [cometunit.luau:668](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L668) | ding | `:Sound("creak")` | creak |
| [cometunit.luau:682](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L682) | ding | `:Sound("awake.cometunit")` | awake.cometunit |
| [cometunit.luau:691](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L691) | ding | `:Sound("cheer")` | cheer |
| [cometunit.luau:701](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L701) | ding | `:Sound("purr")` | purr |
| [cometunit.luau:707](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L707) | ding | `:Sound("plink")` | plink |
| [cometunit.luau:733](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L733) | awake | `:Sound("charge")` | charge |
| [cometunit.luau:743](../systems/hero_fx/src/shared/Wear/awakening/cometunit.luau#L743) | awake | `:Sound("awake.cometunit")` | awake.cometunit |
| [crosswind.luau:602](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L602) | piece.step | `:Sound("gust")` | gust |
| [crosswind.luau:606](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L606) | piece.step | `Reel.sound(0.36, "flap")` | flap |
| [crosswind.luau:614](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L614) | piece.step | `:Sound("wind")` | wind |
| [crosswind.luau:622](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L622) | piece.step | `:Sound("ratchet")` | ratchet |
| [crosswind.luau:623](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L623) | piece.step | `:Sound("clank")` | clank |
| [crosswind.luau:629](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L629) | piece.step | `:Sound("thud")` | thud |
| [crosswind.luau:630](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L630) | piece.step | `:Sound("squeak")` | squeak |
| [crosswind.luau:643](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L643) | piece.step | `:Sound("slide")` | slide |
| [crosswind.luau:651](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L651) | piece.step | `:Sound("clunk")` | clunk |
| [crosswind.luau:654](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L654) | piece.step | `Reel.sound(EYE, "grow")` | grow |
| [crosswind.luau:655](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L655) | piece.step | `Reel.sound(EYE + 0.24, "blip")` | blip |
| [crosswind.luau:662](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L662) | piece.step | `:Sound("thunder")` | thunder |
| [crosswind.luau:663](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L663) | piece.step | `:Sound("splash")` | splash |
| [crosswind.luau:671](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L671) | piece.step | `:Sound("rise.crosswind")` | rise.crosswind |
| [crosswind.luau:680](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L680) | piece.step | `:Sound("gulp")` | gulp |
| [crosswind.luau:681](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L681) | piece.step | `:Sound("creak")` | creak |
| [crosswind.luau:684](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L684) | piece.step | `Reel.sound(BEND, "sad")` | sad |
| [crosswind.luau:695](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L695) | piece.step | `:Sound("sticker")` | sticker |
| [crosswind.luau:696](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L696) | piece.step | `:Sound("heart")` | heart |
| [crosswind.luau:709](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L709) | piece.step | `:Sound("awake.crosswind")` | awake.crosswind |
| [crosswind.luau:713](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L713) | piece.step | `Reel.sound(BORN + 0.3, "flap")` | flap |
| [crosswind.luau:714](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L714) | piece.step | `Reel.sound(BORN + 0.55, "whoosh")` | whoosh |
| [crosswind.luau:719](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L719) | piece.step | `:Sound("cheer")` | cheer |
| [crosswind.luau:722](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L722) | piece.step | `Reel.sound(NAME + 0.4, "flap")` | flap |
| [crosswind.luau:730](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L730) | piece.step | `:Sound("purr")` | purr |
| [crosswind.luau:731](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L731) | piece.step | `:Sound("bell")` | bell |
| [crosswind.luau:737](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L737) | piece.step | `:Sound("squeak")` | squeak |
| [crosswind.luau:738](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L738) | piece.step | `:Sound("fall")` | fall |
| [crosswind.luau:746](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L746) | piece.step | `:Sound("thud")` | thud |
| [crosswind.luau:751](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L751) | piece.step | `Reel.sound(WHO + 0.12, "blip")` | blip |
| [crosswind.luau:752](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L752) | piece.step | `Reel.sound(SHUT - 0.2, "flap")` | flap |
| [crosswind.luau:761](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L761) | piece.step | `:Sound("bell")` | bell |
| [crosswind.luau:768](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L768) | piece.step | `Reel.short(0.35, { "gust", "awake.crosswind" })` | gust, awake.crosswind |
| [crosswind.luau:773](../systems/hero_fx/src/shared/Wear/awakening/crosswind.luau#L773) | piece.step | `Reel.short(0.55, { "gust", "awake.crosswind" })` | gust, awake.crosswind |
| [dragonlord.luau:527](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L527) | piece.stop | `:Sound("rustle")` | rustle |
| [dragonlord.luau:528](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L528) | piece.stop | `:Sound("slide")` | slide |
| [dragonlord.luau:539](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L539) | piece.stop | `:Sound("wind")` | wind |
| [dragonlord.luau:546](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L546) | piece.stop | `:Sound("floor")` | floor |
| [dragonlord.luau:547](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L547) | piece.stop | `:Sound("rustle")` | rustle |
| [dragonlord.luau:553](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L553) | piece.stop | `:Sound("bend")` | bend |
| [dragonlord.luau:563](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L563) | piece.stop | `:Sound("gust")` | gust |
| [dragonlord.luau:564](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L564) | piece.stop | `:Sound("purr")` | purr |
| [dragonlord.luau:573](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L573) | piece.stop | `:Sound("jump")` | jump |
| [dragonlord.luau:581](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L581) | piece.stop | `:Sound("thud")` | thud |
| [dragonlord.luau:587](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L587) | piece.stop | `:Sound("rise.dragonlord")` | rise.dragonlord |
| [dragonlord.luau:594](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L594) | piece.stop | `:Sound("rare")` | rare |
| [dragonlord.luau:601](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L601) | piece.stop | `:Sound("sad")` | sad |
| [dragonlord.luau:602](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L602) | piece.stop | `:Sound("sniff")` | sniff |
| [dragonlord.luau:615](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L615) | piece.stop | `:Sound("awake.dragonlord")` | awake.dragonlord |
| [dragonlord.luau:623](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L623) | piece.stop | `:Sound("cheer")` | cheer |
| [dragonlord.luau:633](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L633) | piece.stop | `:Sound("purr")` | purr |
| [dragonlord.luau:634](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L634) | piece.stop | `:Sound("thud")` | thud |
| [dragonlord.luau:642](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L642) | piece.stop | `:Sound("giggle")` | giggle |
| [dragonlord.luau:648](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L648) | piece.stop | `:Sound("fire")` | fire |
| [dragonlord.luau:649](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L649) | piece.stop | `:Sound("whoosh")` | whoosh |
| [dragonlord.luau:671](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L671) | awake | `:Sound("rustle")` | rustle |
| [dragonlord.luau:681](../systems/hero_fx/src/shared/Wear/awakening/dragonlord.luau#L681) | awake | `:Sound("awake.dragonlord")` | awake.dragonlord |
| [encore.luau:732](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L732) | number | `:Sound(if n == 3 then "great" elseif n == 2 then "good" else "tick")` | great, good, tick |
| [encore.luau:746](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L746) | beat | `:Sound(if n % 2 == 0 then "thud" else "land")` | thud, land |
| [encore.luau:758](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L758) | beat | `:Sound("slide")` | slide |
| [encore.luau:769](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L769) | beat | `:Sound("clunk")` | clunk |
| [encore.luau:786](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L786) | beat | `:Sound("rise.encore")` | rise.encore |
| [encore.luau:813](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L813) | beat | `:Sound("awake.encore")` | awake.encore |
| [encore.luau:814](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L814) | beat | `:Sound("cheer")` | cheer |
| [encore.luau:824](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L824) | beat | `:Sound("cheer")` | cheer |
| [encore.luau:836](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L836) | beat | `:Sound("whoosh")` | whoosh |
| [encore.luau:837](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L837) | beat | `:Sound("cheer")` | cheer |
| [encore.luau:846](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L846) | beat | `:Sound("slide")` | slide |
| [encore.luau:867](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L867) | awake | `:Sound("tick")` | tick |
| [encore.luau:874](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L874) | awake | `:Sound("tick")` | tick |
| [encore.luau:889](../systems/hero_fx/src/shared/Wear/awakening/encore.luau#L889) | awake | `:Sound("thud")` | thud |
| [firstcheese.luau:475](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L475) | piece.step | `Reel.sound(0.14, "sniff")` | sniff |
| [firstcheese.luau:476](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L476) | piece.step | `Reel.sound(0.36, "honk")` | honk |
| [firstcheese.luau:484](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L484) | piece.step | `:Sound("breath")` | breath |
| [firstcheese.luau:490](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L490) | piece.step | `:Sound("thud")` | thud |
| [firstcheese.luau:491](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L491) | piece.step | `:Sound("squeak")` | squeak |
| [firstcheese.luau:505](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L505) | piece.step | `Reel.sound(BITE + 0.14, "eat")` | eat |
| [firstcheese.luau:506](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L506) | piece.step | `Reel.sound(BITE + 0.4, "eat")` | eat |
| [firstcheese.luau:511](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L511) | piece.step | `:Sound("proud")` | proud |
| [firstcheese.luau:521](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L521) | piece.step | `:Sound("surprised")` | surprised |
| [firstcheese.luau:530](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L530) | piece.step | `:Sound("thunder")` | thunder |
| [firstcheese.luau:535](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L535) | piece.step | `Reel.sound(BORN - 1, "rise.firstcheese")` | rise.firstcheese |
| [firstcheese.luau:539](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L539) | piece.step | `:Sound("whoosh")` | whoosh |
| [firstcheese.luau:547](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L547) | piece.step | `:Sound("gulp")` | gulp |
| [firstcheese.luau:548](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L548) | piece.step | `:Sound("heart")` | heart |
| [firstcheese.luau:563](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L563) | piece.step | `:Sound("awake.firstcheese")` | awake.firstcheese |
| [firstcheese.luau:571](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L571) | piece.step | `:Sound("unlock")` | unlock |
| [firstcheese.luau:579](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L579) | piece.step | `:Sound("cheer")` | cheer |
| [firstcheese.luau:589](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L589) | piece.step | `:Sound("snore")` | snore |
| [firstcheese.luau:595](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L595) | piece.step | `:Sound("burp")` | burp |
| [firstcheese.luau:596](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L596) | piece.step | `:Sound("pop")` | pop |
| [firstcheese.luau:603](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L603) | piece.step | `Reel.sound(SHUT - 0.34, "sniff")` | sniff |
| [firstcheese.luau:604](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L604) | piece.step | `Reel.sound(SHUT - 0.04, "honk")` | honk |
| [firstcheese.luau:613](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L613) | piece.step | `:Sound("land")` | land |
| [firstcheese.luau:620](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L620) | piece.step | `Reel.short(0.35, { "unlock", "awake.firstcheese" })` | unlock, awake.firstcheese |
| [firstcheese.luau:625](../systems/hero_fx/src/shared/Wear/awakening/firstcheese.luau#L625) | piece.step | `Reel.short(0.55, { "unlock", "awake.firstcheese" })` | unlock, awake.firstcheese |
| [foxlantern.luau:531](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L531) | piece.stop | `:Sound("whoosh")` | whoosh |
| [foxlantern.luau:552](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L552) | piece.stop | `:Sound("floor")` | floor |
| [foxlantern.luau:566](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L566) | piece.stop | `:Sound("bend")` | bend |
| [foxlantern.luau:572](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L572) | piece.stop | `:Sound("rise.foxlantern")` | rise.foxlantern |
| [foxlantern.luau:581](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L581) | piece.stop | `:Sound("thunder")` | thunder |
| [foxlantern.luau:590](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L590) | piece.stop | `:Sound("sniff")` | sniff |
| [foxlantern.luau:596](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L596) | piece.stop | `:Sound("plink")` | plink |
| [foxlantern.luau:610](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L610) | piece.stop | `:Sound("awake.foxlantern")` | awake.foxlantern |
| [foxlantern.luau:618](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L618) | piece.stop | `:Sound("cheer")` | cheer |
| [foxlantern.luau:628](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L628) | piece.stop | `:Sound("purr")` | purr |
| [foxlantern.luau:629](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L629) | piece.stop | `:Sound("thud")` | thud |
| [foxlantern.luau:636](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L636) | piece.stop | `:Sound("giggle")` | giggle |
| [foxlantern.luau:642](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L642) | piece.stop | `:Sound("poof")` | poof |
| [foxlantern.luau:661](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L661) | piece.stop | `:Sound("whoosh")` | whoosh |
| [foxlantern.luau:670](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L670) | piece.stop | `:Sound(if i == LAMPS then "star" else "tick")` | star, tick |
| [foxlantern.luau:678](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L678) | piece.stop | `:Sound("pop")` | pop |
| [foxlantern.luau:693](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L693) | awake | `:Sound("whoosh")` | whoosh |
| [foxlantern.luau:703](../systems/hero_fx/src/shared/Wear/awakening/foxlantern.luau#L703) | awake | `:Sound("awake.foxlantern")` | awake.foxlantern |
| [gemqueen.luau:513](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L513) | piece.step | `:Sound("slide")` | slide |
| [gemqueen.luau:517](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L517) | piece.step | `Reel.sound(0.36, "tally")` | tally |
| [gemqueen.luau:530](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L530) | piece.step | `:Sound("flap")` | flap |
| [gemqueen.luau:531](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L531) | piece.step | `:Sound("whoosh")` | whoosh |
| [gemqueen.luau:539](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L539) | piece.step | `:Sound("sneeze")` | sneeze |
| [gemqueen.luau:550](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L550) | piece.step | `:Sound("asks")` | asks |
| [gemqueen.luau:556](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L556) | piece.step | `:Sound("tap")` | tap |
| [gemqueen.luau:557](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L557) | piece.step | `:Sound("yawn")` | yawn |
| [gemqueen.luau:564](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L564) | piece.step | `:Sound("roll")` | roll |
| [gemqueen.luau:569](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L569) | piece.step | `Reel.sound(LIST + 0.3, "count")` | count |
| [gemqueen.luau:574](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L574) | piece.step | `:Sound("ding")` | ding |
| [gemqueen.luau:575](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L575) | piece.step | `:Sound("honk")` | honk |
| [gemqueen.luau:589](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L589) | piece.step | `Reel.sound(BORN - 1, "rise.gemqueen")` | rise.gemqueen |
| [gemqueen.luau:596](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L596) | piece.step | `:Sound("pop")` | pop |
| [gemqueen.luau:602](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L602) | piece.step | `:Sound("heart")` | heart |
| [gemqueen.luau:603](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L603) | piece.step | `:Sound("crack")` | crack |
| [gemqueen.luau:608](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L608) | piece.step | `Reel.sound(HIT + 0.2, "crack")` | crack |
| [gemqueen.luau:619](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L619) | piece.step | `:Sound("awake.gemqueen")` | awake.gemqueen |
| [gemqueen.luau:623](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L623) | piece.step | `Reel.sound(BORN + 0.65, "plink")` | plink |
| [gemqueen.luau:630](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L630) | piece.step | `:Sound("cheer")` | cheer |
| [gemqueen.luau:633](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L633) | piece.step | `Reel.sound(BORN + 1.28, "heart")` | heart |
| [gemqueen.luau:641](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L641) | piece.step | `:Sound("bell")` | bell |
| [gemqueen.luau:642](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L642) | piece.step | `:Sound("purr")` | purr |
| [gemqueen.luau:648](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L648) | piece.step | `:Sound("bump")` | bump |
| [gemqueen.luau:649](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L649) | piece.step | `:Sound("honk")` | honk |
| [gemqueen.luau:654](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L654) | piece.step | `Reel.sound(SHUT - 0.3, "tally")` | tally |
| [gemqueen.luau:663](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L663) | piece.step | `:Sound("sweep")` | sweep |
| [gemqueen.luau:670](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L670) | piece.step | `Reel.short(0.35, { "plink", "awake.gemqueen" })` | plink, awake.gemqueen |
| [gemqueen.luau:675](../systems/hero_fx/src/shared/Wear/awakening/gemqueen.luau#L675) | piece.step | `Reel.short(0.55, { "plink", "awake.gemqueen" })` | plink, awake.gemqueen |
| [hatched.luau:747](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L747) | sound | `:Sound(name)` |  |
| [hatched.luau:759](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L759) | sound | `:Sound("whoosh")` | whoosh |
| [hatched.luau:766](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L766) | sound | `:Sound("crack")` | crack |
| [hatched.luau:777](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L777) | sound | `:Sound("snore")` | snore |
| [hatched.luau:783](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L783) | sound | `:Sound("tap")` | tap |
| [hatched.luau:784](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L784) | sound | `:Sound("crack")` | crack |
| [hatched.luau:793](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L793) | sound | `:Sound("tap")` | tap |
| [hatched.luau:800](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L800) | sound | `:Sound("tap")` | tap |
| [hatched.luau:801](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L801) | sound | `:Sound("crack")` | crack |
| [hatched.luau:818](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L818) | sound | `:Sound("rise.hatched")` | rise.hatched |
| [hatched.luau:825](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L825) | sound | `:Sound("shatter")` | shatter |
| [hatched.luau:835](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L835) | sound | `:Sound("squeak")` | squeak |
| [hatched.luau:850](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L850) | sound | `:Sound("awake.hatched")` | awake.hatched |
| [hatched.luau:861](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L861) | sound | `:Sound("cheer")` | cheer |
| [hatched.luau:872](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L872) | sound | `:Sound("asks")` | asks |
| [hatched.luau:878](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L878) | sound | `:Sound("ding")` | ding |
| [hatched.luau:885](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L885) | sound | `:Sound("effort")` | effort |
| [hatched.luau:886](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L886) | sound | `:Sound("flap")` | flap |
| [hatched.luau:894](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L894) | sound | `:Sound("poof")` | poof |
| [hatched.luau:895](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L895) | sound | `:Sound("bounce")` | bounce |
| [hatched.luau:903](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L903) | sound | `:Sound("pop")` | pop |
| [hatched.luau:904](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L904) | sound | `:Sound("purr")` | purr |
| [hatched.luau:911](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L911) | sound | `:Sound("yawn")` | yawn |
| [hatched.luau:921](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L921) | sound | `:Sound("crack")` | crack |
| [hatched.luau:934](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L934) | awake | `:Sound("tap")` | tap |
| [hatched.luau:944](../systems/hero_fx/src/shared/Wear/awakening/hatched.luau#L944) | awake | `:Sound("awake.hatched")` | awake.hatched |
| [lanternmoth.luau:667](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L667) | sound | `:Sound(name)` |  |
| [lanternmoth.luau:680](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L680) | sound | `:Sound("breath")` | breath |
| [lanternmoth.luau:689](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L689) | sound | `:Sound("wind")` | wind |
| [lanternmoth.luau:703](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L703) | sound | `:Sound("ding")` | ding |
| [lanternmoth.luau:719](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L719) | sound | `:Sound("whoosh")` | whoosh |
| [lanternmoth.luau:720](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L720) | sound | `:Sound("shatter")` | shatter |
| [lanternmoth.luau:733](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L733) | sound | `:Sound("rise.lanternmoth")` | rise.lanternmoth |
| [lanternmoth.luau:740](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L740) | sound | `:Sound("rip")` | rip |
| [lanternmoth.luau:754](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L754) | sound | `:Sound("awake.lanternmoth")` | awake.lanternmoth |
| [lanternmoth.luau:763](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L763) | sound | `:Sound("star")` | star |
| [lanternmoth.luau:771](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L771) | sound | `:Sound("breath")` | breath |
| [lanternmoth.luau:778](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L778) | sound | `:Sound("poof")` | poof |
| [lanternmoth.luau:785](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L785) | sound | `:Sound("press")` | press |
| [lanternmoth.luau:797](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L797) | sound | `:Sound("giggle")` | giggle |
| [lanternmoth.luau:808](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L808) | sound | `:Sound("star")` | star |
| [lanternmoth.luau:819](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L819) | awake | `:Sound("breath")` | breath |
| [lanternmoth.luau:829](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L829) | awake | `:Sound("awake.lanternmoth")` | awake.lanternmoth |
| [lanternmoth.luau:844](../systems/hero_fx/src/shared/Wear/awakening/lanternmoth.luau#L844) | awake | `:Sound("whoosh")` | whoosh |
| [laurel.luau:488](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L488) | piece.step | `Reel.sound(0.14, "toggle")` | toggle |
| [laurel.luau:496](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L496) | piece.step | `:Sound("wind")` | wind |
| [laurel.luau:502](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L502) | piece.step | `:Sound("cheer")` | cheer |
| [laurel.luau:503](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L503) | piece.step | `:Sound("pop")` | pop |
| [laurel.luau:511](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L511) | piece.step | `:Sound("record")` | record |
| [laurel.luau:520](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L520) | piece.step | `:Sound("near")` | near |
| [laurel.luau:525](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L525) | piece.step | `Reel.sound(BIRD - 0.2, "flap")` | flap |
| [laurel.luau:529](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L529) | piece.step | `:Sound("purr")` | purr |
| [laurel.luau:533](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L533) | piece.step | `Reel.sound(BORN - 1, "rise.laurel")` | rise.laurel |
| [laurel.luau:538](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L538) | piece.step | `:Sound("sniff")` | sniff |
| [laurel.luau:552](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L552) | piece.step | `:Sound("sneeze")` | sneeze |
| [laurel.luau:553](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L553) | piece.step | `:Sound("crack")` | crack |
| [laurel.luau:561](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L561) | piece.step | `Reel.sound(ACHOO + 0.2, "shatter")` | shatter |
| [laurel.luau:571](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L571) | piece.step | `:Sound("awake.laurel")` | awake.laurel |
| [laurel.luau:575](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L575) | piece.step | `Reel.sound(BORN + 0.34, "thunder")` | thunder |
| [laurel.luau:582](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L582) | piece.step | `:Sound("cheer")` | cheer |
| [laurel.luau:592](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L592) | piece.step | `:Sound("cheer")` | cheer |
| [laurel.luau:599](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L599) | piece.step | `:Sound("record")` | record |
| [laurel.luau:607](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L607) | piece.step | `:Sound("giggle")` | giggle |
| [laurel.luau:612](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L612) | piece.step | `Reel.sound(SHUT, "toggle")` | toggle |
| [laurel.luau:621](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L621) | piece.step | `:Sound("toggle")` | toggle |
| [laurel.luau:628](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L628) | piece.step | `Reel.short(0.35, { "crack", "awake.laurel" })` | crack, awake.laurel |
| [laurel.luau:633](../systems/hero_fx/src/shared/Wear/awakening/laurel.luau#L633) | piece.step | `Reel.short(0.55, { "crack", "awake.laurel" })` | crack, awake.laurel |
| [moonwitch.luau:604](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L604) | sound | `:Sound(name)` |  |
| [moonwitch.luau:617](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L617) | sound | `:Sound("slide")` | slide |
| [moonwitch.luau:629](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L629) | sound | `:Sound("wind")` | wind |
| [moonwitch.luau:636](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L636) | sound | `:Sound("bell")` | bell |
| [moonwitch.luau:647](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L647) | sound | `:Sound("effort")` | effort |
| [moonwitch.luau:648](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L648) | sound | `:Sound("ratchet")` | ratchet |
| [moonwitch.luau:659](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L659) | sound | `:Sound("bounce")` | bounce |
| [moonwitch.luau:668](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L668) | sound | `:Sound("rise.moonwitch")` | rise.moonwitch |
| [moonwitch.luau:682](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L682) | sound | `:Sound("giggle")` | giggle |
| [moonwitch.luau:683](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L683) | sound | `:Sound("coin")` | coin |
| [moonwitch.luau:697](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L697) | sound | `:Sound("awake.moonwitch")` | awake.moonwitch |
| [moonwitch.luau:706](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L706) | sound | `:Sound("cheer")` | cheer |
| [moonwitch.luau:714](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L714) | sound | `:Sound("snore")` | snore |
| [moonwitch.luau:723](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L723) | sound | `:Sound("asks")` | asks |
| [moonwitch.luau:730](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L730) | sound | `:Sound("burp")` | burp |
| [moonwitch.luau:731](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L731) | sound | `:Sound("whoosh")` | whoosh |
| [moonwitch.luau:754](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L754) | awake | `:Sound("bell")` | bell |
| [moonwitch.luau:764](../systems/hero_fx/src/shared/Wear/awakening/moonwitch.luau#L764) | awake | `:Sound("awake.moonwitch")` | awake.moonwitch |
| [paperwind.luau:700](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L700) | flap | `:Sound(name)` |  |
| [paperwind.luau:714](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L714) | flap | `:Sound("slide")` | slide |
| [paperwind.luau:723](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L723) | flap | `:Sound("unwrap")` | unwrap |
| [paperwind.luau:745](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L745) | flap | `:Sound("whoosh")` | whoosh |
| [paperwind.luau:752](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L752) | flap | `:Sound("rise.paperwind")` | rise.paperwind |
| [paperwind.luau:762](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L762) | flap | `:Sound("breath")` | breath |
| [paperwind.luau:776](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L776) | flap | `:Sound("awake.paperwind")` | awake.paperwind |
| [paperwind.luau:786](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L786) | flap | `:Sound("cheer")` | cheer |
| [paperwind.luau:796](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L796) | flap | `:Sound("whoosh")` | whoosh |
| [paperwind.luau:807](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L807) | flap | `:Sound("clunk")` | clunk |
| [paperwind.luau:821](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L821) | awake | `:Sound("flap")` | flap |
| [paperwind.luau:828](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L828) | awake | `:Sound("flap")` | flap |
| [paperwind.luau:837](../systems/hero_fx/src/shared/Wear/awakening/paperwind.luau#L837) | awake | `:Sound("awake.paperwind")` | awake.paperwind |
| [shadowking.luau:588](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L588) | piece.stop | `:Sound("whoosh")` | whoosh |
| [shadowking.luau:599](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L599) | piece.stop | `:Sound("snore")` | snore |
| [shadowking.luau:607](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L607) | piece.stop | `:Sound("bubble")` | bubble |
| [shadowking.luau:608](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L608) | piece.stop | `:Sound("pop")` | pop |
| [shadowking.luau:616](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L616) | piece.stop | `:Sound("squeak")` | squeak |
| [shadowking.luau:622](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L622) | piece.stop | `:Sound("creak")` | creak |
| [shadowking.luau:630](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L630) | piece.stop | `:Sound("thunder")` | thunder |
| [shadowking.luau:637](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L637) | piece.stop | `:Sound("rise.shadowking")` | rise.shadowking |
| [shadowking.luau:646](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L646) | piece.stop | `:Sound("yawn")` | yawn |
| [shadowking.luau:652](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L652) | piece.stop | `:Sound("gulp")` | gulp |
| [shadowking.luau:667](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L667) | piece.stop | `:Sound("awake.shadowking")` | awake.shadowking |
| [shadowking.luau:675](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L675) | piece.stop | `:Sound("clunk")` | clunk |
| [shadowking.luau:684](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L684) | piece.stop | `:Sound("purr")` | purr |
| [shadowking.luau:693](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L693) | piece.stop | `:Sound("yawn")` | yawn |
| [shadowking.luau:701](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L701) | piece.stop | `:Sound("snore")` | snore |
| [shadowking.luau:710](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L710) | piece.stop | `:Sound("bubble")` | bubble |
| [shadowking.luau:711](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L711) | piece.stop | `:Sound("pop")` | pop |
| [shadowking.luau:725](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L725) | awake | `:Sound("whoosh")` | whoosh |
| [shadowking.luau:732](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L732) | awake | `:Sound("thunder")` | thunder |
| [shadowking.luau:741](../systems/hero_fx/src/shared/Wear/awakening/shadowking.luau#L741) | awake | `:Sound("awake.shadowking")` | awake.shadowking |
| [sixwings.luau:520](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L520) | chord | `:Sound("gust")` | gust |
| [sixwings.luau:532](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L532) | chord | `:Sound("poof")` | poof |
| [sixwings.luau:543](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L543) | chord | `:Sound("duet")` | duet |
| [sixwings.luau:550](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L550) | chord | `:Sound("miss")` | miss |
| [sixwings.luau:551](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L551) | chord | `:Sound("wobble")` | wobble |
| [sixwings.luau:558](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L558) | chord | `:Sound("rewind")` | rewind |
| [sixwings.luau:559](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L559) | chord | `:Sound("slide")` | slide |
| [sixwings.luau:568](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L568) | chord | `:Sound("sniff")` | sniff |
| [sixwings.luau:569](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L569) | chord | `:Sound("sweep")` | sweep |
| [sixwings.luau:575](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L575) | chord | `:Sound("rise.sixwings")` | rise.sixwings |
| [sixwings.luau:604](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L604) | chord | `:Sound("awake.sixwings")` | awake.sixwings |
| [sixwings.luau:612](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L612) | chord | `:Sound("cheer")` | cheer |
| [sixwings.luau:622](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L622) | chord | `:Sound("flap")` | flap |
| [sixwings.luau:629](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L629) | chord | `:Sound("miss")` | miss |
| [sixwings.luau:630](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L630) | chord | `:Sound("wobble")` | wobble |
| [sixwings.luau:638](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L638) | chord | `:Sound("giggle")` | giggle |
| [sixwings.luau:644](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L644) | chord | `:Sound("poof")` | poof |
| [sixwings.luau:672](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L672) | awake | `:Sound("good")` | good |
| [sixwings.luau:678](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L678) | awake | `:Sound("great")` | great |
| [sixwings.luau:687](../systems/hero_fx/src/shared/Wear/awakening/sixwings.luau#L687) | awake | `:Sound("awake.sixwings")` | awake.sixwings |
| [stillwet.luau:467](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L467) | piece.stop | `Reel.sound(0.06, "page")` | page |
| [stillwet.luau:473](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L473) | piece.stop | `:Sound("slide")` | slide |
| [stillwet.luau:476](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L476) | piece.stop | `Reel.sound(0.7, "blip")` | blip |
| [stillwet.luau:481](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L481) | piece.stop | `:Sound("whoosh")` | whoosh |
| [stillwet.luau:487](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L487) | piece.stop | `:Sound("thud")` | thud |
| [stillwet.luau:491](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L491) | piece.stop | `Reel.sound(SWELL + 0.04, "bubble")` | bubble |
| [stillwet.luau:492](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L492) | piece.stop | `Reel.sound(FALL, "fall")` | fall |
| [stillwet.luau:496](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L496) | piece.stop | `:Sound("splat")` | splat |
| [stillwet.luau:497](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L497) | piece.stop | `:Sound("splash")` | splash |
| [stillwet.luau:503](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L503) | piece.stop | `Reel.sound(DRAW + 0.1, "rustle")` | rustle |
| [stillwet.luau:504](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L504) | piece.stop | `Reel.sound(DRAW + 0.5, "slide")` | slide |
| [stillwet.luau:508](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L508) | piece.stop | `:Sound("pop")` | pop |
| [stillwet.luau:512](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L512) | piece.stop | `Reel.sound(BORN - 1 + 0.02, "charge")` | charge |
| [stillwet.luau:513](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L513) | piece.stop | `Reel.sound(SMALL, "pop")` | pop |
| [stillwet.luau:514](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L514) | piece.stop | `Reel.sound(FINE, "pop")` | pop |
| [stillwet.luau:518](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L518) | piece.stop | `:Sound("perfect")` | perfect |
| [stillwet.luau:532](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L532) | piece.stop | `:Sound("legendary")` | legendary |
| [stillwet.luau:542](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L542) | piece.stop | `:Sound("cheer")` | cheer |
| [stillwet.luau:545](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L545) | piece.stop | `Reel.sound(NAME + 0.14, "slide")` | slide |
| [stillwet.luau:551](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L551) | piece.stop | `:Sound("ding")` | ding |
| [stillwet.luau:554](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L554) | piece.stop | `Reel.sound(TURN, "page")` | page |
| [stillwet.luau:564](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L564) | piece.stop | `:Sound("pop")` | pop |
| [stillwet.luau:571](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L571) | piece.stop | `Reel.short(0.55, { "splat", "legendary" }, "surprised")` | splat, legendary, surprised |
| [stillwet.luau:576](../systems/hero_fx/src/shared/Wear/awakening/stillwet.luau#L576) | piece.stop | `Reel.short(0.84, { "splat", "legendary" }, "surprised")` | splat, legendary, surprised |
| [stitches.luau:511](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L511) | piece.step | `Reel.sound(0.1, "rustle")` | rustle |
| [stitches.luau:519](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L519) | piece.step | `:Sound("creak")` | creak |
| [stitches.luau:522](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L522) | piece.step | `Reel.sound(0.64, "plink")` | plink |
| [stitches.luau:527](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L527) | piece.step | `:Sound("near")` | near |
| [stitches.luau:532](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L532) | piece.step | `Reel.sound(PEEK + 0.1, "squeak")` | squeak |
| [stitches.luau:536](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L536) | piece.step | `:Sound("flap")` | flap |
| [stitches.luau:537](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L537) | piece.step | `:Sound("sad")` | sad |
| [stitches.luau:545](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L545) | piece.step | `:Sound("thunder")` | thunder |
| [stitches.luau:546](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L546) | piece.step | `:Sound("weather")` | weather |
| [stitches.luau:555](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L555) | piece.step | `:Sound("poof")` | poof |
| [stitches.luau:556](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L556) | piece.step | `:Sound("deflate")` | deflate |
| [stitches.luau:561](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L561) | piece.step | `Reel.sound(PLOP + 0.26, "bump")` | bump |
| [stitches.luau:566](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L566) | piece.step | `:Sound("whoosh")` | whoosh |
| [stitches.luau:571](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L571) | piece.step | `Reel.sound(STITCH[1], "tick")` | tick |
| [stitches.luau:572](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L572) | piece.step | `Reel.sound(BORN - 1, "rise.stitches")` | rise.stitches |
| [stitches.luau:573](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L573) | piece.step | `Reel.sound(STITCH[2], "tick")` | tick |
| [stitches.luau:574](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L574) | piece.step | `Reel.sound(STITCH[3], "tick")` | tick |
| [stitches.luau:578](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L578) | piece.step | `:Sound("heart")` | heart |
| [stitches.luau:587](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L587) | piece.step | `:Sound("purr")` | purr |
| [stitches.luau:588](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L588) | piece.step | `:Sound("grow")` | grow |
| [stitches.luau:603](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L603) | piece.step | `:Sound("awake.stitches")` | awake.stitches |
| [stitches.luau:607](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L607) | piece.step | `Reel.sound(BORN + 0.4, "giggle")` | giggle |
| [stitches.luau:614](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L614) | piece.step | `:Sound("cheer")` | cheer |
| [stitches.luau:624](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L624) | piece.step | `:Sound("close")` | close |
| [stitches.luau:631](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L631) | piece.step | `:Sound("plink")` | plink |
| [stitches.luau:636](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L636) | piece.step | `Reel.sound(OUT, "squeak")` | squeak |
| [stitches.luau:640](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L640) | piece.step | `:Sound("heart")` | heart |
| [stitches.luau:646](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L646) | piece.step | `Reel.sound(SHUT - 0.28, "rustle")` | rustle |
| [stitches.luau:655](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L655) | piece.step | `:Sound("poof")` | poof |
| [stitches.luau:662](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L662) | piece.step | `Reel.short(0.35, { "rustle", "awake.stitches" })` | rustle, awake.stitches |
| [stitches.luau:667](../systems/hero_fx/src/shared/Wear/awakening/stitches.luau#L667) | piece.step | `Reel.short(0.55, { "rustle", "awake.stitches" })` | rustle, awake.stitches |
| [streamcat.luau:868](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L868) | ping | `:Sound(sound)` |  |
| [streamcat.luau:881](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L881) | ping | `:Sound("slide")` | slide |
| [streamcat.luau:894](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L894) | ping | `:Sound("yawn")` | yawn |
| [streamcat.luau:900](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L900) | ping | `:Sound("ding")` | ding |
| [streamcat.luau:910](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L910) | ping | `:Sound("pop")` | pop |
| [streamcat.luau:919](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L919) | ping | `:Sound("pop")` | pop |
| [streamcat.luau:928](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L928) | ping | `:Sound("unwrap")` | unwrap |
| [streamcat.luau:929](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L929) | ping | `:Sound("bubble")` | bubble |
| [streamcat.luau:937](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L937) | ping | `:Sound("pop")` | pop |
| [streamcat.luau:945](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L945) | ping | `:Sound("rise.streamcat")` | rise.streamcat |
| [streamcat.luau:951](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L951) | ping | `:Sound("squeak")` | squeak |
| [streamcat.luau:958](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L958) | ping | `:Sound("creak")` | creak |
| [streamcat.luau:974](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L974) | ping | `:Sound("awake.streamcat")` | awake.streamcat |
| [streamcat.luau:983](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L983) | ping | `:Sound("cheer")` | cheer |
| [streamcat.luau:994](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L994) | ping | `:Sound("yawn")` | yawn |
| [streamcat.luau:1001](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L1001) | ping | `:Sound("snore")` | snore |
| [streamcat.luau:1009](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L1009) | ping | `:Sound("press")` | press |
| [streamcat.luau:1010](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L1010) | ping | `:Sound("deflate")` | deflate |
| [streamcat.luau:1031](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L1031) | awake | `:Sound("ding")` | ding |
| [streamcat.luau:1041](../systems/hero_fx/src/shared/Wear/awakening/streamcat.luau#L1041) | awake | `:Sound("awake.streamcat")` | awake.streamcat |
| [surge.luau:702](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L702) | piece.stop | `:Sound("deflate")` | deflate |
| [surge.luau:709](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L709) | piece.stop | `:Sound("whoosh")` | whoosh |
| [surge.luau:722](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L722) | piece.stop | `:Sound("creak")` | creak |
| [surge.luau:728](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L728) | piece.stop | `:Sound("thunder")` | thunder |
| [surge.luau:736](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L736) | piece.stop | `:Sound("flick")` | flick |
| [surge.luau:745](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L745) | piece.stop | `:Sound("charge")` | charge |
| [surge.luau:751](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L751) | piece.stop | `:Sound("rise.surge")` | rise.surge |
| [surge.luau:771](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L771) | piece.stop | `:Sound("awake.surge")` | awake.surge |
| [surge.luau:782](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L782) | piece.stop | `:Sound("cheer")` | cheer |
| [surge.luau:788](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L788) | piece.stop | `:Sound("breath")` | breath |
| [surge.luau:798](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L798) | piece.stop | `:Sound("gust")` | gust |
| [surge.luau:807](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L807) | piece.stop | `:Sound("fire")` | fire |
| [surge.luau:808](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L808) | piece.stop | `:Sound("giggle")` | giggle |
| [surge.luau:816](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L816) | piece.stop | `:Sound("whoosh")` | whoosh |
| [surge.luau:835](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L835) | awake | `:Sound("charge")` | charge |
| [surge.luau:845](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L845) | awake | `:Sound("awake.surge")` | awake.surge |
| [tinyterror.luau:861](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L861) | sound | `:Sound(name)` |  |
| [tinyterror.luau:873](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L873) | sound | `:Sound("slide")` | slide |
| [tinyterror.luau:880](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L880) | sound | `:Sound("thud")` | thud |
| [tinyterror.luau:891](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L891) | sound | `:Sound("alarm")` | alarm |
| [tinyterror.luau:897](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L897) | sound | `:Sound("land")` | land |
| [tinyterror.luau:905](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L905) | sound | `:Sound("land")` | land |
| [tinyterror.luau:914](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L914) | sound | `:Sound("pop")` | pop |
| [tinyterror.luau:922](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L922) | sound | `:Sound("bounce")` | bounce |
| [tinyterror.luau:933](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L933) | sound | `:Sound("thunder")` | thunder |
| [tinyterror.luau:934](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L934) | sound | `:Sound("honk")` | honk |
| [tinyterror.luau:943](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L943) | sound | `:Sound("press")` | press |
| [tinyterror.luau:944](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L944) | sound | `:Sound("clunk")` | clunk |
| [tinyterror.luau:951](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L951) | sound | `:Sound("giggle")` | giggle |
| [tinyterror.luau:965](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L965) | sound | `:Sound("rise.tinyterror")` | rise.tinyterror |
| [tinyterror.luau:972](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L972) | sound | `:Sound("creak")` | creak |
| [tinyterror.luau:979](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L979) | sound | `:Sound("thunder")` | thunder |
| [tinyterror.luau:993](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L993) | sound | `:Sound("awake.tinyterror")` | awake.tinyterror |
| [tinyterror.luau:1001](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L1001) | sound | `:Sound("cheer")` | cheer |
| [tinyterror.luau:1010](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L1010) | sound | `:Sound("creak")` | creak |
| [tinyterror.luau:1019](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L1019) | sound | `:Sound("squeak")` | squeak |
| [tinyterror.luau:1044](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L1044) | awake | `:Sound("creak")` | creak |
| [tinyterror.luau:1054](../systems/hero_fx/src/shared/Wear/awakening/tinyterror.luau#L1054) | awake | `:Sound("awake.tinyterror")` | awake.tinyterror |
| [toasted.luau:550](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L550) | piece.step | `Reel.sound(0.1, "eat")` | eat |
| [toasted.luau:551](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L551) | piece.step | `Reel.sound(0.23, "eat")` | eat |
| [toasted.luau:552](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L552) | piece.step | `Reel.sound(0.36, "gulp")` | gulp |
| [toasted.luau:560](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L560) | piece.step | `:Sound("breath")` | breath |
| [toasted.luau:561](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L561) | piece.step | `:Sound("bubble")` | bubble |
| [toasted.luau:564](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L564) | piece.step | `Reel.sound(PUSH - 0.18, "jump")` | jump |
| [toasted.luau:568](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L568) | piece.step | `:Sound("clunk")` | clunk |
| [toasted.luau:569](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L569) | piece.step | `:Sound("ratchet")` | ratchet |
| [toasted.luau:578](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L578) | piece.step | `:Sound("sizzle")` | sizzle |
| [toasted.luau:583](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L583) | piece.step | `Reel.sound(DIAL + 0.14, "toggle")` | toggle |
| [toasted.luau:587](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L587) | piece.step | `:Sound("toggle")` | toggle |
| [toasted.luau:595](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L595) | piece.step | `:Sound("toggle")` | toggle |
| [toasted.luau:596](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L596) | piece.step | `:Sound("sizzle")` | sizzle |
| [toasted.luau:597](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L597) | piece.step | `:Sound("charge")` | charge |
| [toasted.luau:609](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L609) | piece.step | `:Sound("thud")` | thud |
| [toasted.luau:610](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L610) | piece.step | `:Sound("rustle")` | rustle |
| [toasted.luau:614](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L614) | piece.step | `Reel.sound(BORN - 1, "rise.toasted")` | rise.toasted |
| [toasted.luau:615](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L615) | piece.step | `Reel.sound(OUT + 0.2, "thud")` | thud |
| [toasted.luau:616](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L616) | piece.step | `Reel.sound(OUT + 0.38, "thud")` | thud |
| [toasted.luau:623](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L623) | piece.step | `Reel.sound(PING, "plink")` | plink |
| [toasted.luau:634](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L634) | piece.step | `:Sound("awake.toasted")` | awake.toasted |
| [toasted.luau:642](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L642) | piece.step | `:Sound("flap")` | flap |
| [toasted.luau:650](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L650) | piece.step | `:Sound("cheer")` | cheer |
| [toasted.luau:653](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L653) | piece.step | `Reel.sound(BORN + 1.25, "ding")` | ding |
| [toasted.luau:661](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L661) | piece.step | `:Sound("land")` | land |
| [toasted.luau:662](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L662) | piece.step | `:Sound("clink")` | clink |
| [toasted.luau:668](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L668) | piece.step | `:Sound("bump")` | bump |
| [toasted.luau:669](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L669) | piece.step | `:Sound("sizzle")` | sizzle |
| [toasted.luau:675](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L675) | piece.step | `Reel.sound(MELT - 0.24, "jump")` | jump |
| [toasted.luau:679](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L679) | piece.step | `:Sound("splat")` | splat |
| [toasted.luau:680](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L680) | piece.step | `:Sound("heart")` | heart |
| [toasted.luau:684](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L684) | piece.step | `Reel.sound(SHUT - 0.36, "eat")` | eat |
| [toasted.luau:685](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L685) | piece.step | `Reel.sound(SHUT - 0.23, "eat")` | eat |
| [toasted.luau:686](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L686) | piece.step | `Reel.sound(SHUT - 0.1, "gulp")` | gulp |
| [toasted.luau:695](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L695) | piece.step | `:Sound("burp")` | burp |
| [toasted.luau:702](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L702) | piece.step | `Reel.short(0.35, { "ding", "awake.toasted" })` | ding, awake.toasted |
| [toasted.luau:707](../systems/hero_fx/src/shared/Wear/awakening/toasted.luau#L707) | piece.step | `Reel.short(0.55, { "ding", "awake.toasted" })` | ding, awake.toasted |
| [windup.luau:560](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L560) | pose | `:Sound("whoosh")` | whoosh |
| [windup.luau:564](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L564) | pose | `Reel.sound(0.3, "wood")` | wood |
| [windup.luau:572](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L572) | pose | `:Sound("whoosh")` | whoosh |
| [windup.luau:575](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L575) | pose | `Reel.sound(CLIMB, "squeak")` | squeak |
| [windup.luau:579](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L579) | pose | `:Sound("ratchet")` | ratchet |
| [windup.luau:580](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L580) | pose | `:Sound("creak")` | creak |
| [windup.luau:585](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L585) | pose | `Reel.sound(TURN + 0.24, "tick")` | tick |
| [windup.luau:586](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L586) | pose | `Reel.sound(TURN + 0.36, "tick")` | tick |
| [windup.luau:587](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L587) | pose | `Reel.sound(TURN + 0.48, "tick")` | tick |
| [windup.luau:591](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L591) | pose | `:Sound("deflate")` | deflate |
| [windup.luau:600](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L600) | pose | `:Sound("ding")` | ding |
| [windup.luau:601](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L601) | pose | `:Sound("giggle")` | giggle |
| [windup.luau:608](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L608) | pose | `:Sound("ratchet")` | ratchet |
| [windup.luau:609](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L609) | pose | `:Sound("rewind")` | rewind |
| [windup.luau:614](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L614) | pose | `Reel.sound(FAST + 0.3, "ratchet")` | ratchet |
| [windup.luau:618](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L618) | pose | `:Sound("ratchet")` | ratchet |
| [windup.luau:619](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L619) | pose | `:Sound("alarm")` | alarm |
| [windup.luau:624](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L624) | pose | `Reel.sound(BORN - 1, "rise.windup")` | rise.windup |
| [windup.luau:628](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L628) | pose | `:Sound("bump")` | bump |
| [windup.luau:643](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L643) | pose | `:Sound("plink")` | plink |
| [windup.luau:647](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L647) | pose | `Reel.sound(PING + 0.42, "plink")` | plink |
| [windup.luau:658](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L658) | pose | `:Sound("awake.windup")` | awake.windup |
| [windup.luau:662](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L662) | pose | `Reel.sound(BORN + BEAT, "thud")` | thud |
| [windup.luau:663](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L663) | pose | `Reel.sound(BORN + BEAT * 1.5, "bell")` | bell |
| [windup.luau:669](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L669) | pose | `:Sound("cheer")` | cheer |
| [windup.luau:670](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L670) | pose | `:Sound("thud")` | thud |
| [windup.luau:677](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L677) | pose | `:Sound("deflate")` | deflate |
| [windup.luau:688](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L688) | pose | `:Sound("clank")` | clank |
| [windup.luau:691](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L691) | pose | `Reel.sound(HOME + 0.16, "wood")` | wood |
| [windup.luau:695](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L695) | pose | `:Sound("ratchet")` | ratchet |
| [windup.luau:700](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L700) | pose | `Reel.sound(AGAIN + 0.22, "giggle")` | giggle |
| [windup.luau:701](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L701) | pose | `Reel.sound(SHUT - 0.14, "wood")` | wood |
| [windup.luau:710](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L710) | pose | `:Sound("bell")` | bell |
| [windup.luau:717](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L717) | pose | `Reel.short(0.35, { "ratchet", "awake.windup" })` | ratchet, awake.windup |
| [windup.luau:722](../systems/hero_fx/src/shared/Wear/awakening/windup.luau#L722) | pose | `Reel.short(0.55, { "ratchet", "awake.windup" })` | ratchet, awake.windup |
| [yellowrooms.luau:465](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L465) | piece.step | `Reel.sound(0.14, "slide")` | slide |
| [yellowrooms.luau:466](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L466) | piece.step | `Reel.sound(0.38, "thud")` | thud |
| [yellowrooms.luau:474](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L474) | piece.step | `:Sound("creak")` | creak |
| [yellowrooms.luau:477](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L477) | piece.step | `Reel.sound(OUTS[1], "clank")` | clank |
| [yellowrooms.luau:481](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L481) | piece.step | `:Sound("clank")` | clank |
| [yellowrooms.luau:486](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L486) | piece.step | `Reel.sound(OUTS[3], "clank")` | clank |
| [yellowrooms.luau:491](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L491) | piece.step | `:Sound("squeak")` | squeak |
| [yellowrooms.luau:492](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L492) | piece.step | `:Sound("thunder")` | thunder |
| [yellowrooms.luau:498](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L498) | piece.step | `Reel.sound(SHADE + 0.24, "squeak")` | squeak |
| [yellowrooms.luau:499](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L499) | piece.step | `Reel.sound(SHADE + 0.44, "squeak")` | squeak |
| [yellowrooms.luau:504](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L504) | piece.step | `:Sound("roll")` | roll |
| [yellowrooms.luau:505](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L505) | piece.step | `:Sound("poof")` | poof |
| [yellowrooms.luau:512](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L512) | piece.step | `:Sound("squeak")` | squeak |
| [yellowrooms.luau:513](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L513) | piece.step | `:Sound("heart")` | heart |
| [yellowrooms.luau:518](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L518) | piece.step | `Reel.sound(BORN - 1, "rise.yellowrooms")` | rise.yellowrooms |
| [yellowrooms.luau:522](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L522) | piece.step | `:Sound("jump")` | jump |
| [yellowrooms.luau:531](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L531) | piece.step | `:Sound("whoosh")` | whoosh |
| [yellowrooms.luau:538](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L538) | piece.step | `Reel.sound(RIDE + 0.3, "whoosh")` | whoosh |
| [yellowrooms.luau:548](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L548) | piece.step | `:Sound("awake.yellowrooms")` | awake.yellowrooms |
| [yellowrooms.luau:556](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L556) | piece.step | `:Sound("unlock")` | unlock |
| [yellowrooms.luau:564](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L564) | piece.step | `:Sound("cheer")` | cheer |
| [yellowrooms.luau:574](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L574) | piece.step | `:Sound("close")` | close |
| [yellowrooms.luau:581](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L581) | piece.step | `:Sound("squeak")` | squeak |
| [yellowrooms.luau:582](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L582) | piece.step | `:Sound("thunder")` | thunder |
| [yellowrooms.luau:590](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L590) | piece.step | `:Sound("squeak")` | squeak |
| [yellowrooms.luau:591](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L591) | piece.step | `:Sound("plink")` | plink |
| [yellowrooms.luau:598](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L598) | piece.step | `:Sound("heart")` | heart |
| [yellowrooms.luau:604](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L604) | piece.step | `Reel.sound(SHUT - 0.3, "slide")` | slide |
| [yellowrooms.luau:605](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L605) | piece.step | `Reel.sound(SHUT - 0.05, "thud")` | thud |
| [yellowrooms.luau:614](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L614) | piece.step | `:Sound("toggle")` | toggle |
| [yellowrooms.luau:621](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L621) | piece.step | `Reel.short(0.35, { "creak", "awake.yellowrooms" })` | creak, awake.yellowrooms |
| [yellowrooms.luau:626](../systems/hero_fx/src/shared/Wear/awakening/yellowrooms.luau#L626) | piece.step | `Reel.short(0.55, { "creak", "awake.yellowrooms" })` | creak, awake.yellowrooms |
| [anvil.luau:279](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L279) | mouse | `:Sound("fall")` | fall |
| [anvil.luau:281](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L281) | mouse | `:Sound("pop", 0.7)` | pop |
| [anvil.luau:285](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L285) | mouse | `:Sound("thud")` | thud |
| [anvil.luau:286](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L286) | mouse | `:Sound("squeak")` | squeak |
| [anvil.luau:289](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L289) | mouse | `:Sound("jump")` | jump |
| [anvil.luau:291](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L291) | mouse | `:Sound("squeak", 0.7)` | squeak |
| [anvil.luau:295](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L295) | mouse | `:Sound("bounce")` | bounce |
| [anvil.luau:299](../systems/hero_fx/src/shared/Wear/entrance/anvil.luau#L299) | mouse | `:Sound("giggle")` | giggle |
| [cannon.luau:389](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L389) | duck | `:Sound("roll")` | roll |
| [cannon.luau:391](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L391) | duck | `:Sound("sizzle", 0.7)` | sizzle |
| [cannon.luau:393](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L393) | duck | `:Sound("poof", 0.6)` | poof |
| [cannon.luau:395](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L395) | duck | `:Sound("near", 0.6)` | near |
| [cannon.luau:397](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L397) | duck | `:Sound("breath")` | breath |
| [cannon.luau:401](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L401) | duck | `:Sound("sneeze")` | sneeze |
| [cannon.luau:402](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L402) | duck | `:Sound("bang")` | bang |
| [cannon.luau:405](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L405) | duck | `:Sound("bounce", 0.7)` | bounce |
| [cannon.luau:409](../systems/hero_fx/src/shared/Wear/entrance/cannon.luau#L409) | duck | `:Sound("cheer", 0.8)` | cheer |
| [comet.luau:173](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L173) |  | `:Sound("sweep")` | sweep |
| [comet.luau:175](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L175) |  | `:Sound("fall")` | fall |
| [comet.luau:179](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L179) |  | `:Sound("thunder")` | thunder |
| [comet.luau:180](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L180) |  | `:Sound("land")` | land |
| [comet.luau:186](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L186) |  | `:Sound("poof", 0.6)` | poof |
| [comet.luau:189](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L189) |  | `:Sound("creak")` | creak |
| [comet.luau:192](../systems/hero_fx/src/shared/Wear/entrance/comet.luau#L192) |  | `:Sound("sticker")` | sticker |
| [cometunit.luau:91](../systems/hero_fx/src/shared/Wear/entrance/cometunit.luau#L91) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [crosswind.luau:255](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L255) | rays | `:Sound("tick", 0.6)` | tick |
| [crosswind.luau:363](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L363) | rays | `:Sound(if i == 2 then "wood" else "rustle", 0.9)` | wood, rustle |
| [crosswind.luau:365](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L365) | rays | `:Sound("flick", 0.7)` | flick |
| [crosswind.luau:367](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L367) | rays | `:Sound("honk", 0.6)` | honk |
| [crosswind.luau:372](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L372) | rays | `:Sound("sticker", 0.8)` | sticker |
| [crosswind.luau:374](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L374) | rays | `:Sound("creak")` | creak |
| [crosswind.luau:375](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L375) | rays | `:Sound("bump", 0.8)` | bump |
| [crosswind.luau:378](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L378) | rays | `:Sound("wobble", 0.8)` | wobble |
| [crosswind.luau:381](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L381) | rays | `:Sound("unlock")` | unlock |
| [crosswind.luau:382](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L382) | rays | `:Sound("rare", 0.7)` | rare |
| [crosswind.luau:387](../systems/hero_fx/src/shared/Wear/entrance/crosswind.luau#L387) | rays | `:Sound("coin", 0.8)` | coin |
| [dragonlord.luau:73](../systems/hero_fx/src/shared/Wear/entrance/dragonlord.luau#L73) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [encore.luau:104](../systems/hero_fx/src/shared/Wear/entrance/encore.luau#L104) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [firstcheese.luau:72](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L72) |  | `:Sound("parachute", 0.8)` | parachute |
| [firstcheese.luau:175](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L175) |  | `:Sound("land")` | land |
| [firstcheese.luau:179](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L179) |  | `:Sound("flap")` | flap |
| [firstcheese.luau:180](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L180) |  | `:Sound("deflate", 0.6)` | deflate |
| [firstcheese.luau:183](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L183) |  | `:Sound("rustle")` | rustle |
| [firstcheese.luau:185](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L185) |  | `:Sound("squeak", 0.7)` | squeak |
| [firstcheese.luau:188](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L188) |  | `:Sound("whoosh")` | whoosh |
| [firstcheese.luau:189](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L189) |  | `:Sound("pop")` | pop |
| [firstcheese.luau:193](../systems/hero_fx/src/shared/Wear/entrance/firstcheese.luau#L193) |  | `:Sound("fanfare", 0.6)` | fanfare |
| [foxlantern.luau:72](../systems/hero_fx/src/shared/Wear/entrance/foxlantern.luau#L72) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [gemqueen.luau:187](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L187) | eyes | `:Sound("clink")` | clink |
| [gemqueen.luau:189](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L189) | eyes | `:Sound("poof", 0.6)` | poof |
| [gemqueen.luau:192](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L192) | eyes | `:Sound("poof", 0.8)` | poof |
| [gemqueen.luau:195](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L195) | eyes | `:Sound("breath")` | breath |
| [gemqueen.luau:196](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L196) | eyes | `:Sound("squeak", 0.6)` | squeak |
| [gemqueen.luau:198](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L198) | eyes | `:Sound("gust")` | gust |
| [gemqueen.luau:199](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L199) | eyes | `:Sound("sneeze", 0.8)` | sneeze |
| [gemqueen.luau:203](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L203) | eyes | `:Sound("star")` | star |
| [gemqueen.luau:204](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L204) | eyes | `:Sound("fanfare", 0.5)` | fanfare |
| [gemqueen.luau:207](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L207) | eyes | `:Sound("burp", 0.6)` | burp |
| [gemqueen.luau:211](../systems/hero_fx/src/shared/Wear/entrance/gemqueen.luau#L211) | eyes | `:Sound("plink", 0.6)` | plink |
| [hatched.luau:237](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L237) | snail | `:Sound("tap", 0.7)` | tap |
| [hatched.luau:241](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L241) | snail | `:Sound("bounce", 0.7)` | bounce |
| [hatched.luau:243](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L243) | snail | `:Sound("bounce", 0.6)` | bounce |
| [hatched.luau:245](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L245) | snail | `:Sound("crack")` | crack |
| [hatched.luau:247](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L247) | snail | `:Sound("pop")` | pop |
| [hatched.luau:250](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L250) | snail | `:Sound("squeak")` | squeak |
| [hatched.luau:251](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L251) | snail | `:Sound("effort", 0.6)` | effort |
| [hatched.luau:255](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L255) | snail | `:Sound("shatter", 0.8)` | shatter |
| [hatched.luau:256](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L256) | snail | `:Sound("hatch")` | hatch |
| [hatched.luau:262](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L262) | snail | `:Sound("bounce", 0.7)` | bounce |
| [hatched.luau:263](../systems/hero_fx/src/shared/Wear/entrance/hatched.luau#L263) | snail | `:Sound("cheer", 0.5)` | cheer |
| [lanternmoth.luau:80](../systems/hero_fx/src/shared/Wear/entrance/lanternmoth.luau#L80) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [laurel.luau:160](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L160) |  | `:Sound(if i == #HITS then "shatter" else "tick")` | shatter, tick |
| [laurel.luau:163](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L163) |  | `:Sound("fanfare", 0.7)` | fanfare |
| [laurel.luau:167](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L167) |  | `:Sound("crack", 0.5)` | crack |
| [laurel.luau:174](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L174) |  | `:Sound("proud")` | proud |
| [laurel.luau:176](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L176) |  | `:Sound("honk", 0.7)` | honk |
| [laurel.luau:178](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L178) |  | `:Sound("whoosh", 0.7)` | whoosh |
| [laurel.luau:180](../systems/hero_fx/src/shared/Wear/entrance/laurel.luau#L180) |  | `:Sound("poof", 0.6)` | poof |
| [letter.luau:364](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L364) | plane | `:Sound("flap")` | flap |
| [letter.luau:367](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L367) | plane | `:Sound("thud", 0.6)` | thud |
| [letter.luau:370](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L370) | plane | `:Sound("bang", 0.8)` | bang |
| [letter.luau:371](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L371) | plane | `:Sound("clunk")` | clunk |
| [letter.luau:373](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L373) | plane | `:Sound("effort", 0.6)` | effort |
| [letter.luau:375](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L375) | plane | `:Sound("unwrap")` | unwrap |
| [letter.luau:379](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L379) | plane | `:Sound("pop")` | pop |
| [letter.luau:380](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L380) | plane | `:Sound("fanfare", 0.6)` | fanfare |
| [letter.luau:383](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L383) | plane | `:Sound("bounce", 0.7)` | bounce |
| [letter.luau:385](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L385) | plane | `:Sound("rustle")` | rustle |
| [letter.luau:389](../systems/hero_fx/src/shared/Wear/entrance/letter.luau#L389) | plane | `:Sound("whoosh", 0.7)` | whoosh |
| [moonwitch.luau:78](../systems/hero_fx/src/shared/Wear/entrance/moonwitch.luau#L78) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [paperwind.luau:69](../systems/hero_fx/src/shared/Wear/entrance/paperwind.luau#L69) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [saucer.luau:318](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L318) | cow | `:Sound("whoosh")` | whoosh |
| [saucer.luau:320](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L320) | cow | `:Sound("charge", 0.6)` | charge |
| [saucer.luau:322](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L322) | cow | `:Sound("moo")` | moo |
| [saucer.luau:324](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L324) | cow | `:Sound("page")` | page |
| [saucer.luau:326](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L326) | cow | `:Sound("nope")` | nope |
| [saucer.luau:329](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L329) | cow | `:Sound("charge", 0.6)` | charge |
| [saucer.luau:332](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L332) | cow | `:Sound("bounce", 0.7)` | bounce |
| [saucer.luau:333](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L333) | cow | `:Sound("ding")` | ding |
| [saucer.luau:337](../systems/hero_fx/src/shared/Wear/entrance/saucer.luau#L337) | cow | `:Sound("whoosh")` | whoosh |
| [shadowking.luau:78](../systems/hero_fx/src/shared/Wear/entrance/shadowking.luau#L78) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [sixwings.luau:68](../systems/hero_fx/src/shared/Wear/entrance/sixwings.luau#L68) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [stillwet.luau:195](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L195) |  | `:Sound("fall")` | fall |
| [stillwet.luau:197](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L197) |  | `:Sound("splat")` | splat |
| [stillwet.luau:198](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L198) |  | `:Sound("splash", 0.6)` | splash |
| [stillwet.luau:201](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L201) |  | `:Sound("bubble")` | bubble |
| [stillwet.luau:203](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L203) |  | `:Sound("pop")` | pop |
| [stillwet.luau:205](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L205) |  | `:Sound("blip", 0.6)` | blip |
| [stillwet.luau:207](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L207) |  | `:Sound("grow")` | grow |
| [stillwet.luau:209](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L209) |  | `:Sound("wobble")` | wobble |
| [stillwet.luau:212](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L212) |  | `:Sound("splash")` | splash |
| [stillwet.luau:215](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L215) |  | `:Sound("poof")` | poof |
| [stillwet.luau:220](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L220) |  | `:Sound("ding")` | ding |
| [stillwet.luau:224](../systems/hero_fx/src/shared/Wear/entrance/stillwet.luau#L224) |  | `:Sound("plink", 0.6)` | plink |
| [stitches.luau:187](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L187) |  | `:Sound("ratchet", 0.6)` | ratchet |
| [stitches.luau:189](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L189) |  | `:Sound("flap")` | flap |
| [stitches.luau:191](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L191) |  | `:Sound("near", 0.7)` | near |
| [stitches.luau:194](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L194) |  | `:Sound("pop")` | pop |
| [stitches.luau:195](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L195) |  | `:Sound("fanfare", 0.7)` | fanfare |
| [stitches.luau:199](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L199) |  | `:Sound("plink")` | plink |
| [stitches.luau:203](../systems/hero_fx/src/shared/Wear/entrance/stitches.luau#L203) |  | `:Sound("poof", 0.4 + 0.2 * i)` | poof |
| [streamcat.luau:71](../systems/hero_fx/src/shared/Wear/entrance/streamcat.luau#L71) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [surge.luau:142](../systems/hero_fx/src/shared/Wear/entrance/surge.luau#L142) | cap | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [tinyterror.luau:93](../systems/hero_fx/src/shared/Wear/entrance/tinyterror.luau#L93) |  | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |
| [toasted.luau:163](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L163) |  | `:Sound("clank")` | clank |
| [toasted.luau:166](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L166) |  | `:Sound("ratchet")` | ratchet |
| [toasted.luau:168](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L168) |  | `:Sound("ding")` | ding |
| [toasted.luau:171](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L171) |  | `:Sound("bump", 0.7)` | bump |
| [toasted.luau:172](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L172) |  | `:Sound("nope", 0.5)` | nope |
| [toasted.luau:174](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L174) |  | `:Sound("ratchet")` | ratchet |
| [toasted.luau:175](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L175) |  | `:Sound("sizzle")` | sizzle |
| [toasted.luau:178](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L178) |  | `:Sound("ding")` | ding |
| [toasted.luau:179](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L179) |  | `:Sound("whoosh")` | whoosh |
| [toasted.luau:183](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L183) |  | `:Sound("land")` | land |
| [toasted.luau:184](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L184) |  | `:Sound("fanfare", 0.6)` | fanfare |
| [toasted.luau:188](../systems/hero_fx/src/shared/Wear/entrance/toasted.luau#L188) |  | `:Sound("poof", 0.6)` | poof |
| [windup.luau:182](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L182) |  | `:Sound("chain")` | chain |
| [windup.luau:184](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L184) |  | `:Sound("clank")` | clank |
| [windup.luau:185](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L185) |  | `:Sound("squeak", 0.6)` | squeak |
| [windup.luau:187](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L187) |  | `:Sound("miss")` | miss |
| [windup.luau:189](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L189) |  | `:Sound("bump", 0.7)` | bump |
| [windup.luau:191](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L191) |  | `:Sound("clank")` | clank |
| [windup.luau:192](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L192) |  | `:Sound("nope", 0.7)` | nope |
| [windup.luau:194](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L194) |  | `:Sound("whoosh")` | whoosh |
| [windup.luau:197](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L197) |  | `:Sound("clank")` | clank |
| [windup.luau:198](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L198) |  | `:Sound("ratchet")` | ratchet |
| [windup.luau:201](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L201) |  | `:Sound("ding")` | ding |
| [windup.luau:203](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L203) |  | `:Sound("toggle")` | toggle |
| [windup.luau:206](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L206) |  | `:Sound("fanfare")` | fanfare |
| [windup.luau:210](../systems/hero_fx/src/shared/Wear/entrance/windup.luau#L210) |  | `:Sound("poof", 0.6)` | poof |
| [yellowrooms.luau:150](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L150) |  | `:Sound("pop")` | pop |
| [yellowrooms.luau:152](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L152) |  | `:Sound("creak")` | creak |
| [yellowrooms.luau:153](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L153) |  | `:Sound("proud", 0.5)` | proud |
| [yellowrooms.luau:155](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L155) |  | `:Sound("honk", 0.6)` | honk |
| [yellowrooms.luau:157](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L157) |  | `:Sound("thud", 0.8)` | thud |
| [yellowrooms.luau:159](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L159) |  | `:Sound("creak")` | creak |
| [yellowrooms.luau:162](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L162) |  | `:Sound("unlock")` | unlock |
| [yellowrooms.luau:163](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L163) |  | `:Sound("fall", 0.7)` | fall |
| [yellowrooms.luau:168](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L168) |  | `:Sound("land")` | land |
| [yellowrooms.luau:172](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L172) |  | `:Sound("creak", 0.6)` | creak |
| [yellowrooms.luau:173](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L173) |  | `:Sound("cheer", 0.6)` | cheer |
| [yellowrooms.luau:175](../systems/hero_fx/src/shared/Wear/entrance/yellowrooms.luau#L175) |  | `:Sound("poof", 0.6)` | poof |

## hero_hair

| where | in | call | sound |
|---|---|---|---|
| [Candle.luau:86](../systems/hero_hair/src/shared/Live/Candle.luau#L86) | Candle.step | `Sound:Play("pop", { volume = 0.35 })` | pop |
| [Sense.luau:51](../systems/hero_hair/src/shared/Live/Sense.luau#L51) | Sense.sound | `Sound:Play(name, { volume = much })` |  |

## hero_studio

| where | in | call | sound |
|---|---|---|---|
| [Film.luau:142](../systems/hero_studio/src/client/Film.luau#L142) | Film:_does | `Sound:Play("whoosh")` | whoosh |
| [Film.luau:145](../systems/hero_studio/src/client/Film.luau#L145) | Film:_does | `Sound:Play("jump")` | jump |
| [Film.luau:151](../systems/hero_studio/src/client/Film.luau#L151) | Film:_does | `Sound:Play("legendary")` | legendary |
| [Film.luau:152](../systems/hero_studio/src/client/Film.luau#L152) | Film:_does | `Buzz("heavy")` |  |
| [Moves.luau:62](../systems/hero_studio/src/client/Moves.luau#L62) | Moves:Show | `Sound:Play(if uses then row.sound or "pop" elseif row then "pop" else "tap")` | pop, tap |
| [Moves.luau:132](../systems/hero_studio/src/client/Moves.luau#L132) | Moves:_strip | `Sound:Play("page")` | page |
| [Moves.luau:214](../systems/hero_studio/src/client/Moves.luau#L214) | Moves:Toggle | `Sound:Play(if open then "open" else "close")` | open, close |
| [Room.luau:14](../systems/hero_studio/src/client/Room.luau#L14) |  | `Moment(row)` |  |
| [Room.luau:243](../systems/hero_studio/src/client/Room.luau#L243) | Room: | `Moment(row: any)` |  |
| [Room.luau:287](../systems/hero_studio/src/client/Room.luau#L287) | Room:Moment | `Sound:Play("ready")` | ready |
| [Room.luau:316](../systems/hero_studio/src/client/Room.luau#L316) | Room:_moment | `Sound:Play(if moment.much then "legendary" else "rare")` | legendary, rare |
| [Room.luau:318](../systems/hero_studio/src/client/Room.luau#L318) | Room:_moment | `Buzz("heavy")` |  |
| [Room.luau:438](../systems/hero_studio/src/client/Room.luau#L438) | Room:Alone | `Sound:Play(if on then "whoosh" else "pop")` | whoosh, pop |
| [Room.luau:486](../systems/hero_studio/src/client/Room.luau#L486) | Room:Step | `Sound:Play("wobble")` | wobble |
| [First.luau:172](../systems/hero_studio/src/client/Screens/First.luau#L172) | pathOf | `Sound:Play("pop")` | pop |
| [First.luau:173](../systems/hero_studio/src/client/Screens/First.luau#L173) | pathOf | `Buzz("light")` |  |
| [First.luau:253](../systems/hero_studio/src/client/Screens/First.luau#L253) | pathOf | `Sound:Play("pop")` | pop |
| [Studio.luau:196](../systems/hero_studio/src/client/Screens/Studio.luau#L196) | hex | `Moment(row)` |  |
| [Studio.luau:218](../systems/hero_studio/src/client/Screens/Studio.luau#L218) | hex | `Sound:Play("pop")` | pop |
| [Studio.luau:219](../systems/hero_studio/src/client/Screens/Studio.luau#L219) | hex | `Buzz("light")` |  |
| [Studio.luau:231](../systems/hero_studio/src/client/Screens/Studio.luau#L231) | hex | `Sound:Play("nope")` | nope |
| [Studio.luau:249](../systems/hero_studio/src/client/Screens/Studio.luau#L249) | hex | `Sound:Play("gulp")` | gulp |
| [Studio.luau:300](../systems/hero_studio/src/client/Screens/Studio.luau#L300) | hex | `Sound:Play( if what == "colour" then "splash" elseif what == "off" then "gulp" el...)` | splash, gulp, pop |
| [Studio.luau:303](../systems/hero_studio/src/client/Screens/Studio.luau#L303) | hex | `Buzz("light")` |  |
| [Studio.luau:650](../systems/hero_studio/src/client/Screens/Studio.luau#L650) | hex | `Sound:Play("nope")` | nope |
| [Studio.luau:861](../systems/hero_studio/src/client/Screens/Studio.luau#L861) | hex | `Sound:Play("page")` | page |
| [Studio.luau:875](../systems/hero_studio/src/client/Screens/Studio.luau#L875) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1039](../systems/hero_studio/src/client/Screens/Studio.luau#L1039) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1058](../systems/hero_studio/src/client/Screens/Studio.luau#L1058) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1110](../systems/hero_studio/src/client/Screens/Studio.luau#L1110) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1136](../systems/hero_studio/src/client/Screens/Studio.luau#L1136) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1251](../systems/hero_studio/src/client/Screens/Studio.luau#L1251) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1409](../systems/hero_studio/src/client/Screens/Studio.luau#L1409) | hex | `Sound:Play("lock")` | lock |
| [Studio.luau:1420](../systems/hero_studio/src/client/Screens/Studio.luau#L1420) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1446](../systems/hero_studio/src/client/Screens/Studio.luau#L1446) | hex | `Sound:Play("burp")` | burp |
| [Studio.luau:1450](../systems/hero_studio/src/client/Screens/Studio.luau#L1450) | hex | `Sound:Play(row and row.sound or "pop")` |  |
| [Studio.luau:1452](../systems/hero_studio/src/client/Screens/Studio.luau#L1452) | hex | `Sound:Play( if what == "head" then "heart" elseif what == "belly" then "giggle" e...)` | heart, giggle, squeak |
| [Studio.luau:1537](../systems/hero_studio/src/client/Screens/Studio.luau#L1537) | hex | `Sound:Note(i, { volume = 0.5 })` |  |
| [Tailor.luau:77](../systems/hero_studio/src/client/Screens/Tailor.luau#L77) | peek | `Sound:Play("rustle")` | rustle |
| [Tailor.luau:91](../systems/hero_studio/src/client/Screens/Tailor.luau#L91) | peek | `Sound:Play("nope")` | nope |
| [Tailor.luau:113](../systems/hero_studio/src/client/Screens/Tailor.luau#L113) | peek | `Sound:Play("click")` | click |
| [Tailor.luau:114](../systems/hero_studio/src/client/Screens/Tailor.luau#L114) | peek | `Buzz("light")` |  |
| [Tailor.luau:125](../systems/hero_studio/src/client/Screens/Tailor.luau#L125) | peek | `Moment(row)` |  |
| [Tailor.luau:128](../systems/hero_studio/src/client/Screens/Tailor.luau#L128) | peek | `Sound:Play("star")` | star |
| [Unpack.luau:116](../systems/hero_studio/src/client/Screens/Unpack.luau#L116) |  | `Sound:Play("bounce")` | bounce |
| [Unpack.luau:118](../systems/hero_studio/src/client/Screens/Unpack.luau#L118) |  | `Buzz("light")` |  |
| [Unpack.luau:122](../systems/hero_studio/src/client/Screens/Unpack.luau#L122) |  | `Sound:Play("rustle")` | rustle |
| [Unpack.luau:123](../systems/hero_studio/src/client/Screens/Unpack.luau#L123) |  | `Buzz("light")` |  |
| [Unpack.luau:128](../systems/hero_studio/src/client/Screens/Unpack.luau#L128) |  | `Sound:Play("gulp")` | gulp |
| [Unpack.luau:132](../systems/hero_studio/src/client/Screens/Unpack.luau#L132) |  | `Buzz("medium")` |  |
| [Unpack.luau:144](../systems/hero_studio/src/client/Screens/Unpack.luau#L144) |  | `Buzz("heavy")` |  |
| [Unpack.luau:146](../systems/hero_studio/src/client/Screens/Unpack.luau#L146) |  | `Moment(row)` |  |
| [Unpack.luau:150](../systems/hero_studio/src/client/Screens/Unpack.luau#L150) |  | `Sound:Play("star")` | star |
| [Unpack.luau:200](../systems/hero_studio/src/client/Screens/Unpack.luau#L200) |  | `Sound:Play("pop")` | pop |
| [Shoot.luau:488](../systems/hero_studio/src/client/Shoot.luau#L488) | Shoot.view | `Sound:Play("pop")` | pop |
| [Shoot.luau:548](../systems/hero_studio/src/client/Shoot.luau#L548) | Shoot.view | `Sound:Play("pop")` | pop |
| [Shoot.luau:585](../systems/hero_studio/src/client/Shoot.luau#L585) | Shoot.view | `Sound:Play("page")` | page |
| [Shoot.luau:628](../systems/hero_studio/src/client/Shoot.luau#L628) | Shoot.view | `Sound:Play("ready")` | ready |
| [Shoot.luau:636](../systems/hero_studio/src/client/Shoot.luau#L636) | Shoot.view | `Sound:Play("click")` | click |
| [Shoot.luau:637](../systems/hero_studio/src/client/Shoot.luau#L637) | Shoot.view | `Buzz("medium")` |  |
| [Shoot.luau:736](../systems/hero_studio/src/client/Shoot.luau#L736) | Shoot.view | `Sound:Play("whoosh")` | whoosh |
| [Shoot.luau:771](../systems/hero_studio/src/client/Shoot.luau#L771) | Shoot.view | `Sound:Play("page")` | page |
| [Show.luau:246](../systems/hero_studio/src/client/Show.luau#L246) | Show.start | `Sound:Play("cheer", { at = Spots.STAGE.Position })` | cheer |
| [Show.luau:264](../systems/hero_studio/src/client/Show.luau#L264) | Show.start | `Sound:Play("star", { at = Spots.STAGE.Position })` | star |
| [Sky.luau:44](../systems/hero_studio/src/client/Sky.luau#L44) | Sky.start | `Sound:Play("star")` | star |
| [Sky.luau:87](../systems/hero_studio/src/client/Sky.luau#L87) | Sky.start | `Sound:Play("unlock")` | unlock |
| [Sky.luau:88](../systems/hero_studio/src/client/Sky.luau#L88) | Sky.start | `Buzz("medium")` |  |
| [Visit.luau:110](../systems/hero_studio/src/client/Visit.luau#L110) |  | `Sound:Play("bounce", { at = at })` | bounce |
| [Visit.luau:116](../systems/hero_studio/src/client/Visit.luau#L116) |  | `Buzz("light")` |  |
| [Visit.luau:124](../systems/hero_studio/src/client/Visit.luau#L124) |  | `Sound:Play("burp", { at = home.Position })` | burp |
| [init.luau:131](../systems/hero_studio/src/client/init.luau#L131) | ask | `Sound:Play(sound)` |  |
| [init.luau:176](../systems/hero_studio/src/client/init.luau#L176) | HeroStudio.Init | `Sound:Play("unlock")` | unlock |

## hills

| where | in | call | sound |
|---|---|---|---|
| [Actor.luau:154](../systems/hills/src/client/Actor.luau#L154) | Actor:_wake | `Sound:Play("hill.gong", { at = self.at })` | hill.gong |
| [Actor.luau:159](../systems/hills/src/client/Actor.luau#L159) | Actor:_wake | `Sound:Play("rustle", { at = self.at })` | rustle |
| [Actor.luau:162](../systems/hills/src/client/Actor.luau#L162) | Actor:_wake | `Sound:Play("hill.rise", { at = self.at, stuff = self.stuff })` | hill.rise |
| [Actor.luau:175](../systems/hills/src/client/Actor.luau#L175) | Actor:_wake | `Moment("land.giant", self.at, { size = 5 })` | thud, step.giant |
| [Actor.luau:207](../systems/hills/src/client/Actor.luau#L207) | Actor:_wake | `Sound:Voice(self.row.line, "yawn", { kg = 4000, at = self.at })` |  |
| [Actor.luau:239](../systems/hills/src/client/Actor.luau#L239) | Actor:_lying | `Sound:Play("hill.laugh", { body = 3, at = self.at, stuff = self.stuff })` | hill.laugh |
| [Actor.luau:288](../systems/hills/src/client/Actor.luau#L288) | Actor:_walk | `Sound:Play("hill.laugh", { body = see.size, at = self.at, stuff = self.stuff })` | hill.laugh |
| [Actor.luau:315](../systems/hills/src/client/Actor.luau#L315) | Actor:_home | `Moment("land.giant", self.at, { size = 5 })` | thud, step.giant |
| [Actor.luau:316](../systems/hills/src/client/Actor.luau#L316) | Actor:_home | `Sound:Play("hill.sleep", { at = self.at })` | hill.sleep |
| [Actor.luau:363](../systems/hills/src/client/Actor.luau#L363) | Actor:Fact | `Sound:Play("pop", { at = self.at, body = fact.size, pitch = 0.6 + (2 - fact.size)...)` | pop |
| [Actor.luau:366](../systems/hills/src/client/Actor.luau#L366) | Actor:Fact | `Moment("land.heavy", self.at, { size = 2 })` | thud |
| [Actor.luau:373](../systems/hills/src/client/Actor.luau#L373) | Actor:Fact | `Sound:Voice(self.row.line, "surprised", { kg = 2, at = self.at })` |  |
| [Actor.luau:375](../systems/hills/src/client/Actor.luau#L375) | Actor:Fact | `Sound:Play("grow", { at = self.at, body = fact.size })` | grow |
| [Cave.luau:55](../systems/hills/src/client/Cave.luau#L55) | Cave:Door | `Sound:Play("hill.hollow", { at = at.Position })` | hill.hollow |
| [Cave.luau:87](../systems/hills/src/client/Cave.luau#L87) | Cave:Go | `Sound:Play("hill.hollow", {})` | hill.hollow |
| [Cave.luau:171](../systems/hills/src/client/Cave.luau#L171) | Cave:Step | `Sound:Play("bounce", { at = up })` | bounce |
| [Cave.luau:208](../systems/hills/src/client/Cave.luau#L208) | Cave:Step | `Sound:Voice(self.row.line, "yawn", { kg = 4000 })` |  |
| [Tufts.luau:118](../systems/hills/src/client/Tufts.luau#L118) | Tufts:Step | `Sound:Play( "rustle", { at = self.bed.At(one.x, one.z).Position, pitch = 1.3 - op...)` | rustle |
| [Tufts.luau:137](../systems/hills/src/client/Tufts.luau#L137) | Tufts:Done | `Sound:Play("purr", { at = at, line = self.bed.row.line, body = 3 })` | purr |
| [Ways.luau:59](../systems/hills/src/client/Ways.luau#L59) | Ways:_land | `Sound:Play("step.giant", { at = at })` | step.giant |
| [Ways.luau:120](../systems/hills/src/client/Ways.luau#L120) | Ways:_garden | `Sound:Play("poof", { at = at })` | poof |
| [Ways.luau:121](../systems/hills/src/client/Ways.luau#L121) | Ways:_garden | `Sound:Voice(self.row.line, "surprised", { kg = 1, at = at })` |  |
| [init.luau:89](../systems/hills/src/client/init.luau#L89) | tap | `Sound:Play("rustle", { at = at, pitch = 1.4 - size() * 0.2 })` | rustle |
| [init.luau:120](../systems/hills/src/client/init.luau#L120) | pull | `Sound:Play("hill.pull", { at = at, count = 1 + math.floor(see.pulled / 9) })` | hill.pull |
| [init.luau:121](../systems/hills/src/client/init.luau#L121) | pull | `Buzz("light")` |  |
| [init.luau:235](../systems/hills/src/client/init.luau#L235) | step | `Band:Still(Clock.QUIET)` |  |
| [init.luau:250](../systems/hills/src/client/init.luau#L250) | Hills.Init | `Sound:Play("cheer")` | cheer |

## hold

| where | in | call | sound |
|---|---|---|---|
| [Lap.luau:171](../systems/hold/src/client/Lap.luau#L171) | Lap:_say | `Sound:Voice( self.now.line, what, { body = 0, stuff = self.now.stuff, at = at, vol...)` |  |
| [Lap.luau:202](../systems/hold/src/client/Lap.luau#L202) | Lap:_play | `Buzz("light")` |  |
| [Lap.luau:212](../systems/hold/src/client/Lap.luau#L212) | Lap:_play | `Buzz("light")` |  |
| [Lap.luau:229](../systems/hold/src/client/Lap.luau#L229) | Lap:_play | `Buzz("medium")` |  |
| [Lap.luau:359](../systems/hold/src/client/Lap.luau#L359) | Lap:_circle | `Sound:Play("light", { count = index })` | light |
| [Lap.luau:432](../systems/hold/src/client/Lap.luau#L432) | Lap:Back | `Sound:Play("hold.back", { body = size, stuff = self.now.stuff, line = self.now.li...)` | hold.back |
| [Lap.luau:439](../systems/hold/src/client/Lap.luau#L439) | Lap:Keep | `Sound:Play("hold.keep")` | hold.keep |
| [Lap.luau:470](../systems/hold/src/client/Lap.luau#L470) | Lap:_leave | `Moment("size", down, { body = go.size, was = 0, stuff = self.now.stuff, line ...)` | size |
| [init.luau:153](../systems/hold/src/client/init.luau#L153) | close | `Band:RingHold(false)` |  |
| [init.luau:266](../systems/hold/src/client/init.luau#L266) | begin | `Band:RingHold(true)` |  |

## home

| where | in | call | sound |
|---|---|---|---|
| [Invite.luau:30](../systems/home/src/client/Invite.luau#L30) | Invite:_ask | `Sound:Play("unlock", {})` | unlock |
| [Invite.luau:31](../systems/home/src/client/Invite.luau#L31) | Invite:_ask | `Buzz("medium")` |  |
| [Pocket.luau:79](../systems/home/src/client/Pocket.luau#L79) | Pocket:Take | `Sound:Play("home.pocket", { body = 0, at = from })` | home.pocket |
| [Pocket.luau:80](../systems/home/src/client/Pocket.luau#L80) | Pocket:Take | `Buzz("medium")` |  |
| [Pocket.luau:91](../systems/home/src/client/Pocket.luau#L91) | Pocket:Take | `Sound:Play("pop", { pitch = 1.3 })` | pop |
| [Build.luau:302](../systems/home/src/client/World/Build.luau#L302) | Build:Undo | `Sound:Play("whoosh", { pitch = 0.7, volume = 0.5 })` | whoosh |
| [Build.luau:307](../systems/home/src/client/World/Build.luau#L307) | Build:Undo | `Sound:Play("size.no", { body = 0 })` | size.no |
| [Build.luau:381](../systems/home/src/client/World/Build.luau#L381) | Build:_lift | `:Sound("pick")` | pick |
| [Build.luau:398](../systems/home/src/client/World/Build.luau#L398) | Build:_letGo | `:Sound("land", 1.2, 0.5)` | land |
| [Build.luau:411](../systems/home/src/client/World/Build.luau#L411) | Build:_inside | `:Sound("pop", 0.7)` | pop |
| [Build.luau:471](../systems/home/src/client/World/Build.luau#L471) | Build:Take | `Buzz("medium")` |  |
| [Build.luau:537](../systems/home/src/client/World/Build.luau#L537) | Build:Turn | `Sound:Play("whoosh", { pitch = 1.5, volume = 0.4 })` | whoosh |
| [Build.luau:562](../systems/home/src/client/World/Build.luau#L562) | Build:Size | `Sound:Play("size.no", { body = size })` | size.no |
| [Build.luau:620](../systems/home/src/client/World/Build.luau#L620) | Build:Away | `Sound:Play("home.pocket", { body = 0, at = it.piece.At.Position })` | home.pocket |
| [Build.luau:640](../systems/home/src/client/World/Build.luau#L640) | Build:Copy | `:Sound("pop", 1.4)` | pop |
| [Build.luau:641](../systems/home/src/client/World/Build.luau#L641) | Build:Copy | `Buzz("medium")` |  |
| [Build.luau:682](../systems/home/src/client/World/Build.luau#L682) | Build:_string | `Sound:Play("tick", { pitch = 0.9, volume = 0.4 })` | tick |
| [Build.luau:689](../systems/home/src/client/World/Build.luau#L689) | Build:_string | `Sound:Play("size.no", { body = spot.size })` | size.no |
| [Build.luau:700](../systems/home/src/client/World/Build.luau#L700) | Build:_string | `Buzz("light")` |  |
| [Build.luau:701](../systems/home/src/client/World/Build.luau#L701) | Build:_string | `Sound:Play("tick", { pitch = 1 + 0.08 * #beads, volume = 0.5 })` | tick |
| [Build.luau:758](../systems/home/src/client/World/Build.luau#L758) | Build:_aim | `Sound:Play("tick", { pitch = 1.1 + 0.02 * ((x + z) % 5), volume = 0.4 })` | tick |
| [Build.luau:759](../systems/home/src/client/World/Build.luau#L759) | Build:_aim | `Buzz("light")` |  |
| [Build.luau:822](../systems/home/src/client/World/Build.luau#L822) | Build:_onto | `:Sound(if now.at == "top" then "land" else "pop", 1.3, 0.6)` | land, pop |
| [Build.luau:823](../systems/home/src/client/World/Build.luau#L823) | Build:_onto | `Buzz("light")` |  |
| [Folk.luau:262](../systems/home/src/client/World/Folk.luau#L262) | Folk:Greet | `Sound:Play(if news.joined then "duet" elseif news.food then "gulp" else "unwrap",...)` | duet, gulp, unwrap |
| [Folk.luau:266](../systems/home/src/client/World/Folk.luau#L266) | Folk:Greet | `Buzz("medium")` |  |
| [Grown.luau:31](../systems/home/src/client/World/Grown.luau#L31) |  | `:Sound("purr", 1.7, 0.5)` | purr |
| [Inside.luau:88](../systems/home/src/client/World/Inside.luau#L88) | Inside:_open | `Sound:Play("whoosh", { pitch = 0.8, volume = 0.5, at = frame.Position })` | whoosh |
| [Keeps.luau:31](../systems/home/src/client/World/Keeps.luau#L31) | count | `:Sound("purr", 1.3)` | purr |
| [Keeps.luau:35](../systems/home/src/client/World/Keeps.luau#L35) | count | `:Sound("pop", 1.2)` | pop |
| [Keeps.luau:48](../systems/home/src/client/World/Keeps.luau#L48) | count | `:Sound("giggle", 0.9 + count(p, 4) * 0.12)` | giggle |
| [Keeps.luau:59](../systems/home/src/client/World/Keeps.luau#L59) | count | `:Sound("snore", 1.2)` | snore |
| [Keeps.luau:78](../systems/home/src/client/World/Keeps.luau#L78) | count | `:Sound("whoosh", 1.6, 0.5)` | whoosh |
| [Keeps.luau:84](../systems/home/src/client/World/Keeps.luau#L84) | count | `:Sound("cheer", 1.4, 0.6)` | cheer |
| [Keeps.luau:93](../systems/home/src/client/World/Keeps.luau#L93) | count | `:Sound("clink", 1)` | clink |
| [Keeps.luau:108](../systems/home/src/client/World/Keeps.luau#L108) | count | `:Sound("gulp", 1.1)` | gulp |
| [Keeps.luau:112](../systems/home/src/client/World/Keeps.luau#L112) | count | `:Sound("pop", 0.9 + count(p, 5) * 0.08)` | pop |
| [Keeps.luau:123](../systems/home/src/client/World/Keeps.luau#L123) | count | `:Sound("squeak", 1.4, 0.6)` | squeak |
| [Keeps.luau:137](../systems/home/src/client/World/Keeps.luau#L137) | count | `:Sound("snore", 1, 0.6)` | snore |
| [Keeps.luau:149](../systems/home/src/client/World/Keeps.luau#L149) | count | `:Sound("proud", 1.3)` | proud |
| [Keeps.luau:153](../systems/home/src/client/World/Keeps.luau#L153) | count | `:Sound("wobble", 1.2)` | wobble |
| [Keeps.luau:160](../systems/home/src/client/World/Keeps.luau#L160) | count | `:Sound("rustle", 1.2)` | rustle |
| [Keeps.luau:169](../systems/home/src/client/World/Keeps.luau#L169) | count | `:Sound("whoosh", 0.9)` | whoosh |
| [Moods.luau:96](../systems/home/src/client/World/Moods.luau#L96) | Moods:Take | `Sound:Play("size", { body = 2, was = 0, at = one.frame.Position, volume = 0.6 })` | size |
| [Moods.luau:98](../systems/home/src/client/World/Moods.luau#L98) | Moods:Take | `Buzz("medium")` |  |
| [Moods.luau:107](../systems/home/src/client/World/Moods.luau#L107) | Moods:Keep | `Sound:Play("unlock", { at = one.frame.Position })` | unlock |
| [Moods.luau:108](../systems/home/src/client/World/Moods.luau#L108) | Moods:Keep | `Buzz("medium")` |  |
| [Natures.luau:26](../systems/home/src/client/World/Natures.luau#L26) | top | `:Sound("wood", 1.1 + index * 0.1)` | wood |
| [Natures.luau:32](../systems/home/src/client/World/Natures.luau#L32) | top | `:Sound("bell", 1.2, 0.6)` | bell |
| [Natures.luau:44](../systems/home/src/client/World/Natures.luau#L44) | top | `:Sound("bounce", 1)` | bounce |
| [Natures.luau:66](../systems/home/src/client/World/Natures.luau#L66) | top | `:Sound("rustle", 1)` | rustle |
| [Natures.luau:75](../systems/home/src/client/World/Natures.luau#L75) | top | `:Sound(if (p.State.n or 0) % 3 == 2 then "giggle" else "squeak", 1)` | giggle, squeak |
| [Natures.luau:84](../systems/home/src/client/World/Natures.luau#L84) | top | `:Sound("splash", 1)` | splash |
| [Natures.luau:91](../systems/home/src/client/World/Natures.luau#L91) | top | `:Sound("whoosh", 1.2, 0.6)` | whoosh |
| [Natures.luau:103](../systems/home/src/client/World/Natures.luau#L103) | top | `:Sound("wobble", 1.2, 0.7)` | wobble |
| [Place.luau:71](../systems/home/src/client/World/Place.luau#L71) | row | `:Sound("rustle", 1, 0.6)` | rustle |
| [Place.luau:79](../systems/home/src/client/World/Place.luau#L79) | row | `:Sound(if p.clock % 2 < 1 then "giggle" else "sneeze", 1.9, 0.35)` | giggle, sneeze |
| [Place.luau:85](../systems/home/src/client/World/Place.luau#L85) | row | `:Sound("purr", 0.5, 0.7)` | purr |
| [Place.luau:159](../systems/home/src/client/World/Place.luau#L159) | Place:_heave | `Sound:Play("size", { body = 3, was = 2, at = at })` | size |
| [Place.luau:194](../systems/home/src/client/World/Place.luau#L194) | Place:Grow | `Buzz("heavy")` |  |
| [Yard.luau:390](../systems/home/src/client/World/Yard.luau#L390) | Yard:Pop | `Sound:Play( "home.place", { body = if spot then spot.size or 0 else 0, at = piece...)` | home.place |
| [Yard.luau:426](../systems/home/src/client/World/Yard.luau#L426) | Yard:_pop | `Sound:Play("size", { body = size, was = was, at = at })` | size |
| [init.luau:305](../systems/home/src/client/init.luau#L305) | make | `Sound:Play("unlock", {})` | unlock |
| [init.luau:325](../systems/home/src/client/init.luau#L325) | make | `Sound:Play("unlock", {})` | unlock |

## hud

| where | in | call | sound |
|---|---|---|---|
| [Choice.luau:31](../systems/hud/src/client/Kit/Choice.luau#L31) |  | `Env.sound("tick", { pitch = 0.8 + share * 0.5 })` | tick |
| [Choice.luau:70](../systems/hud/src/client/Kit/Choice.luau#L70) |  | `Env.sound("press")` | press |
| [init.luau:1020](../systems/hud/src/client/Kit/init.luau#L1020) | Kit.Pressable | `Env.sound("error")` | error |
| [init.luau:1027](../systems/hud/src/client/Kit/init.luau#L1027) | Kit.Pressable | `Env.sound(props.Sound or "press", { pitch = props.Pitch })` |  |
| [init.luau:1028](../systems/hud/src/client/Kit/init.luau#L1028) | Kit.Pressable | `Env.buzz(if props.Heavy then "medium" else "light")` |  |
| [init.luau:1039](../systems/hud/src/client/Kit/init.luau#L1039) | Kit.Pressable | `Env.buzz("medium")` |  |
| [Photo.luau:214](../systems/hud/src/client/Screens/Photo.luau#L214) | keep | `Sound:Play("click")` | click |
| [Settings.luau:92](../systems/hud/src/client/Screens/Settings.luau#L92) |  | `Buzz("heavy")` |  |
| [World.luau:168](../systems/hud/src/client/World.luau#L168) |  | `Env.sound("tick")` | tick |
| [init.luau:372](../systems/hud/src/client/init.luau#L372) | nextToast | `Env.sound("toast")` | toast |

## land

| where | in | call | sound |
|---|---|---|---|
| [Express.luau:85](../systems/land/src/client/Express.luau#L85) | Express:Step | `Sound:Play("whoosh", { at = first.Position, volume = 0.12, pitch = 1.7 })` | whoosh |
| [Express.luau:91](../systems/land/src/client/Express.luau#L91) | Express:Step | `Sound:Play("bell", { at = first.Position, volume = 0.5 })` | bell |
| [Lamps.luau:136](../systems/land/src/client/Lamps.luau#L136) | Lamps:Step | `Sound:Play( if on then "ding" else "clink", { at = at, pitch = 0.85 + lamp.when *...)` | ding, clink |
| [Sky.luau:107](../systems/land/src/client/Sky.luau#L107) | Sky:_fall | `Sound:Loop(row.sound, { volume = 0.35 })` |  |
| [Sky.luau:175](../systems/land/src/client/Sky.luau#L175) | Sky:Step | `Sound:Play("thunder", { volume = 0.35, pitch = 0.8 })` | thunder |

## leap

| where | in | call | sound |
|---|---|---|---|
| [Flight.luau:80](../systems/leap/src/client/Flight.luau#L80) | Flight.new | `Sound:Play("whoosh", { at = top, volume = 0.6 })` | whoosh |
| [Flight.luau:134](../systems/leap/src/client/Flight.luau#L134) | Flight:Tap | `Sound:Play("tick", { volume = 0.8 })` | tick |
| [Flight.luau:145](../systems/leap/src/client/Flight.luau#L145) | Flight:Tap | `Sound:Play("whoosh", { pitch = 1 + 0.12 * min(self.tricks, 6), volume = 0.7 })` | whoosh |
| [Flight.luau:185](../systems/leap/src/client/Flight.luau#L185) | Flight:_throw | `Moment( ({ "land.light", "land.heavy", "land.heavy", "land.giant" })[self.opt...)` | land, thud, step.giant |
| [Flight.luau:191](../systems/leap/src/client/Flight.luau#L191) | Flight:_throw | `Sound:Play("launch", { volume = 1 })` | launch |
| [Flight.luau:252](../systems/leap/src/client/Flight.luau#L252) | Flight:_stars | `Sound:Play( "star", { pitch = 2 ^ (({ 0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26 }...)` | star |
| [Flight.luau:377](../systems/leap/src/client/Flight.luau#L377) | Flight:_land | `Moment( ({ "land.light", "land.heavy", "land.heavy", "land.giant" })[self.opt...)` | land, thud, step.giant |

## milestones

| where | in | call | sound |
|---|---|---|---|
| [Book.luau:163](../systems/milestones/src/client/Screens/Book.luau#L163) |  | `Sound:Play("fanfare")` | fanfare |
| [Book.luau:166](../systems/milestones/src/client/Screens/Book.luau#L166) |  | `Sound:Play("nope")` | nope |
| [Shelf.luau:312](../systems/milestones/src/client/Shelf.luau#L312) | Shelf:Step | `Sound:Play("clunk", { at = at, volume = fall.power })` | clunk |
| [init.luau:78](../systems/milestones/src/client/init.luau#L78) | news | `Sound:Play("unlock")` | unlock |
| [init.luau:79](../systems/milestones/src/client/init.luau#L79) | news | `Buzz("medium")` |  |
| [init.luau:176](../systems/milestones/src/client/init.luau#L176) | Milestones.Start | `Sound:Play("page")` | page |

## mount

| where | in | call | sound |
|---|---|---|---|
| [Feel.luau:146](../systems/mount/src/client/Feel.luau#L146) | Feel:_unload | `Sound:Play("jump", { pitch = 1.4, volume = 0.5, at = V3(me.x, me.y + me.tall, me....)` | jump |
| [Feel.luau:316](../systems/mount/src/client/Feel.luau#L316) | Feel:Popped | `Moment("size", feet, { body = me.size, was = from, stuff = stuff, line = line...)` | size |
| [Feel.luau:329](../systems/mount/src/client/Feel.luau#L329) | Feel:PoppedOther | `Sound:Play( "size", { body = body.size, was = from, stuff = body.stuff, line = bo...)` | size |
| [Feel.luau:339](../systems/mount/src/client/Feel.luau#L339) | Feel:Landing | `Sound:Play("drop", { body = body.size, stuff = body.stuff, force = force, at = at...)` | drop |
| [Feel.luau:346](../systems/mount/src/client/Feel.luau#L346) | Feel:Flung | `Sound:Play("jump", { at = at })` | jump |
| [Feel.luau:354](../systems/mount/src/client/Feel.luau#L354) | Feel:Rewound | `Sound:Play( if begins then "whoosh" else "jump", { at = at, pitch = if begins the...)` | whoosh, jump |
| [Feel.luau:363](../systems/mount/src/client/Feel.luau#L363) | Feel:No | `Sound:Play("size.no", { body = me and me.size or 0 })` | size.no |
| [Feel.luau:378](../systems/mount/src/client/Feel.luau#L378) | Feel:Did | `Sound:Play("jump", { at = at, pitch = ({ 1.5, 1.05, 0.7, 0.45 })[me.size + 1] })` | jump |
| [Feel.luau:392](../systems/mount/src/client/Feel.luau#L392) | Feel:Did | `Moment("drop", at, { body = me.size, stuff = stuff, force = min(force, 1) })` | drop |
| [Feel.luau:395](../systems/mount/src/client/Feel.luau#L395) | Feel:Did | `Sound:Play("drop", { body = me.size, stuff = stuff, force = force, at = at })` | drop |
| [Feel.luau:406](../systems/mount/src/client/Feel.luau#L406) | Feel:Did | `Sound:Play("launch", { at = at, pitch = ({ 1.4, 1, 0.7, 0.5 })[me.size + 1] })` | launch |
| [Feel.luau:418](../systems/mount/src/client/Feel.luau#L418) | Feel:Did | `Sound:Play("bump", { at = at })` | bump |
| [Feel.luau:432](../systems/mount/src/client/Feel.luau#L432) | Feel:Did | `Sound:Play("nope", { at = at })` | nope |
| [Feel.luau:437](../systems/mount/src/client/Feel.luau#L437) | Feel:Did | `Sound:Play( if name == "flat" then "splat" else "whoosh", { at = at, volume = 0.5...)` | splat, whoosh |
| [Feel.luau:443](../systems/mount/src/client/Feel.luau#L443) | Feel:Did | `Sound:Play("splash", { at = at, pitch = ({ 1.4, 1, 0.75, 0.5 })[me.size + 1] })` | splash |
| [Feel.luau:469](../systems/mount/src/client/Feel.luau#L469) | Feel:Step | `Sound:Play("step", { body = 0, stuff = (dressOf(self)), volume = 0.3 })` | step |
| [init.luau:290](../systems/mount/src/client/init.luau#L290) | climb | `Sound:Play("whoosh", { pitch = 1.3 })` | whoosh |

## nests

| where | in | call | sound |
|---|---|---|---|
| [Back.luau:103](../systems/nests/src/client/World/Back.luau#L103) | Back:Wish | `Sound:Play("asks", { at = self.Egg.Host, pitch = 1.5, volume = 0.7 })` | asks |
| [Egg.luau:144](../systems/nests/src/client/World/Egg.luau#L144) | Egg:Coat | `Sound:Play("weather", { at = self.Host, pitch = 1.1 })` | weather |
| [Egg.luau:188](../systems/nests/src/client/World/Egg.luau#L188) | Egg:Look | `Sound:Play("pop", { at = self.Host, pitch = 0.9 + 0.15 * stage })` | pop |
| [Egg.luau:293](../systems/nests/src/client/World/Egg.luau#L293) | Egg:Touch | `Sound:Play("squeak", { at = self.Host, pitch = 1.35, volume = 0.7 })` | squeak |
| [Egg.luau:294](../systems/nests/src/client/World/Egg.luau#L294) | Egg:Touch | `Buzz("light")` |  |
| [Egg.luau:296](../systems/nests/src/client/World/Egg.luau#L296) | Egg:Touch | `Sound:Play("giggle", { at = self.Host, pitch = 1.4, volume = 0.5 })` | giggle |
| [Egg.luau:307](../systems/nests/src/client/World/Egg.luau#L307) | Egg:_whim | `Sound:Play("wobble", { at = self.Host, pitch = 1.3, volume = 0.3 })` | wobble |
| [Egg.luau:310](../systems/nests/src/client/World/Egg.luau#L310) | Egg:_whim | `Sound:Play("pop", { at = self.Host, pitch = 1.6, volume = 0.4 })` | pop |
| [Egg.luau:320](../systems/nests/src/client/World/Egg.luau#L320) | Egg:_whim | `Sound:Play("purr", { at = self.Host, pitch = 1.6, volume = 0.3 })` | purr |
| [Egg.luau:414](../systems/nests/src/client/World/Egg.luau#L414) | Egg:Step | `Sound:Play("wood", { at = self.Host, pitch = one.pitch, volume = one.loud })` | wood |
| [Hatch.luau:60](../systems/nests/src/client/World/Hatch.luau#L60) | Gags.ink | `Sound:Play("splat", { at = place.Position })` | splat |
| [Hatch.luau:81](../systems/nests/src/client/World/Hatch.luau#L81) | Gags.jelly | `Sound:Play("bounce", { at = place.Position, pitch = 1 + 0.18 * index })` | bounce |
| [Hatch.luau:90](../systems/nests/src/client/World/Hatch.luau#L90) | Gags.clay | `Sound:Play("thud", { at = place.Position, pitch = 1.5 })` | thud |
| [Hatch.luau:96](../systems/nests/src/client/World/Hatch.luau#L96) | Gags.clay | `Sound:Play("pop", { at = place.Position, pitch = 0.8 })` | pop |
| [Hatch.luau:108](../systems/nests/src/client/World/Hatch.luau#L108) | Gags.plush | `Sound:Play("sneeze", { at = place.Position, pitch = 1.5 })` | sneeze |
| [Hatch.luau:122](../systems/nests/src/client/World/Hatch.luau#L122) | Gags.foil | `Sound:Play("squeak", { at = place.Position, pitch = 0.8 + 0.25 * index })` | squeak |
| [Hatch.luau:128](../systems/nests/src/client/World/Hatch.luau#L128) | Gags.foil | `Sound:Play("deflate", { at = place.Position, pitch = 1.4 })` | deflate |
| [Hatch.luau:145](../systems/nests/src/client/World/Hatch.luau#L145) | Gags.paint | `Sound:Play( "splat", { at = place.Position, pitch = 1.1 + 0.15 * index, volume = ...)` | splat |
| [Hatch.luau:164](../systems/nests/src/client/World/Hatch.luau#L164) | Gags.film | `Sound:Play("click", { at = place.Position, pitch = 0.9 + 0.1 * index })` | click |
| [Hatch.luau:188](../systems/nests/src/client/World/Hatch.luau#L188) | Gags.fluff | `Sound:Play("yawn", { at = place.Position, pitch = 1.6 })` | yawn |
| [Hatch.luau:256](../systems/nests/src/client/World/Hatch.luau#L256) | burst | `Moment("hatch", middle, { size = 0.9, colour = colour })` | hatch |
| [Hatch.luau:297](../systems/nests/src/client/World/Hatch.luau#L297) | Hatch.new | `Sound:Play("jump", { at = what.egg.Host, pitch = 1.3 })` | jump |
| [Hatch.luau:406](../systems/nests/src/client/World/Hatch.luau#L406) | Hatch:_crack | `Moment( "crack", egg.Host, { size = K * (0.7 + 0.25 * self._taps), pitch = ST...)` | crack |
| [Hatch.luau:414](../systems/nests/src/client/World/Hatch.luau#L414) | Hatch:_crack | `Sound:Play("charge", { at = egg.Host, pitch = 1.15 })` | charge |
| [Hatch.luau:432](../systems/nests/src/client/World/Hatch.luau#L432) | States.hop | `Sound:Play("land", { at = self._egg.Host, pitch = 1.4, volume = 0.7 })` | land |
| [Hatch.luau:488](../systems/nests/src/client/World/Hatch.luau#L488) | States.born | `Sound:Voice(self._born.line, "surprised", { kg = 1, at = body.place.Position })` |  |
| [Hatch.luau:493](../systems/nests/src/client/World/Hatch.luau#L493) | States.born | `Sound:Play("heart", { at = body.place.Position })` | heart |
| [Nest.luau:393](../systems/nests/src/client/World/Nest.luau#L393) | Nest:Step | `Sound:Play("rustle", { at = held.egg.Host })` | rustle |
| [Nest.luau:394](../systems/nests/src/client/World/Nest.luau#L394) | Nest:Step | `Sound:Play("pop", { at = held.egg.Host, pitch = 1.2 })` | pop |
| [Tail.luau:69](../systems/nests/src/client/World/Tail.luau#L69) | Tail:Wish | `Sound:Play("asks", { at = self.Egg.Host, pitch = 1.4 })` | asks |
| [Tail.luau:108](../systems/nests/src/client/World/Tail.luau#L108) | Tail:Sat | `Sound:Play("purr", { at = egg.Host, pitch = 1.2 })` | purr |
| [Tail.luau:114](../systems/nests/src/client/World/Tail.luau#L114) | Tail:Sat | `Sound:Play("yawn", { at = egg.Host, pitch = 1.5, volume = 0.6 })` | yawn |
| [Tail.luau:149](../systems/nests/src/client/World/Tail.luau#L149) | Tail:Step | `Sound:Play("tap", { at = egg.Host, pitch = 1.3 + 0.2 * math.random(), volume = 0....)` | tap |
| [Toys.luau:81](../systems/nests/src/client/World/Toys.luau#L81) | Toys:Add | `Sound:Play("bounce", { at = host, pitch = 1.3 })` | bounce |
| [Toys.luau:82](../systems/nests/src/client/World/Toys.luau#L82) | Toys:Add | `Buzz("light")` |  |
| [Toys.luau:123](../systems/nests/src/client/World/Toys.luau#L123) | Toy:_step | `Sound:Play("bounce", { at = self.Host, pitch = 1.25, volume = loud })` | bounce |
| [init.luau:55](../systems/nests/src/client/init.luau#L55) | flyHome | `Sound:Play("jump", { at = egg.Host, pitch = 1.4 })` | jump |
| [init.luau:233](../systems/nests/src/client/init.luau#L233) | lay | `Sound:Play("flap", { at = at })` | flap |
| [init.luau:488](../systems/nests/src/client/init.luau#L488) | Nests.Init | `Sound:Play("pick", {})` | pick |
| [init.luau:493](../systems/nests/src/client/init.luau#L493) | Nests.Init | `Sound:Play("rustle", {})` | rustle |
| [init.luau:500](../systems/nests/src/client/init.luau#L500) | Nests.Init | `Sound:Play("pour", {})` | pour |
| [init.luau:509](../systems/nests/src/client/init.luau#L509) | Nests.Init | `Sound:Play("giggle", { at = egg.Host, pitch = 1.3 })` | giggle |
| [init.luau:510](../systems/nests/src/client/init.luau#L510) | Nests.Init | `Sound:Play("heart", { at = egg.Host })` | heart |
| [init.luau:517](../systems/nests/src/client/init.luau#L517) | Nests.Init | `Buzz("light")` |  |

## opening

| where | in | call | sound |
|---|---|---|---|
| [Beats.luau:242](../systems/opening/src/client/Beats.luau#L242) | Beats:_sit | `Sound:Play("cheer", { at = body.place.Position })` | cheer |
| [Beats.luau:351](../systems/opening/src/client/Beats.luau#L351) | Beats:_proud | `Sound:Play("purr", { at = body.place.Position, pitch = 0.45 })` | purr |
| [First.luau:103](../systems/opening/src/client/First.luau#L103) | First:Step | `Buzz("light")` |  |
| [Guide.luau:48](../systems/opening/src/client/Guide.luau#L48) | Guide:_arrive | `Sound:Play("squeak", { at = body.place.Position, volume = 0.7 })` | squeak |
| [Rain.luau:65](../systems/opening/src/client/Rain.luau#L65) | Rain:_land | `Sound:Play("splat", { at = at, pitch = self.rng:Float(1.1, 1.7), volume = 0.35 })` | splat |
| [init.luau:220](../systems/opening/src/client/init.luau#L220) | throw | `Sound:Play("yawn", { pitch = 0.45 })` | yawn |

## pets

| where | in | call | sound |
|---|---|---|---|
| [Feeding.luau:272](../systems/pets/src/client/Feeding.luau#L272) | Feeding:_empty | `Sound:Play("bell", { at = jar.Middle, pitch = 0.8 })` | bell |
| [Feeding.luau:322](../systems/pets/src/client/Feeding.luau#L322) | Feeding:_mouthful | `Sound:Note(note)` |  |
| [Feeding.luau:348](../systems/pets/src/client/Feeding.luau#L348) | Feeding:_burp | `Sound:Play("gulp", { at = body.place.Position, pitch = deep, volume = 1.4 })` | gulp |
| [Feeding.luau:349](../systems/pets/src/client/Feeding.luau#L349) | Feeding:_burp | `Sound:Play("bubble", { at = body.place.Position, pitch = deep, delay = 0.08 })` | bubble |
| [Herd.luau:660](../systems/pets/src/client/Herd.luau#L660) | Herd:_say | `Sound:Voice(entry.line, what, { kg = kg, at = entry.body:Anchor("head") })` |  |
| [Herd.luau:879](../systems/pets/src/client/Herd.luau#L879) | Herd:_twin | `Sound:Play("duet", { at = middle.Position })` | duet |
| [Jar.luau:148](../systems/pets/src/client/Jar.luau#L148) | Jar:_stream | `Sound:Play("jar", { at = top })` | jar |
| [Jar.luau:165](../systems/pets/src/client/Jar.luau#L165) | Jar:_stream | `Sound:Note(index // 2)` |  |
| [Team.luau:91](../systems/pets/src/client/Screens/Team.luau#L91) | climb | `Sound:Note(math.floor(climb(after) * 24))` |  |
| [Team.luau:93](../systems/pets/src/client/Screens/Team.luau#L93) | climb | `Sound:Play("wood", { pitch = 0.9 })` | wood |
| [Team.luau:169](../systems/pets/src/client/Screens/Team.luau#L169) | climb | `Sound:Play("pop")` | pop |
| [init.luau:435](../systems/pets/src/client/init.luau#L435) | touch | `Buzz("light")` |  |
| [init.luau:613](../systems/pets/src/client/init.luau#L613) | Pets:Gift | `Sound:Play("unwrap", { at = entry.body:Anchor("head") })` | unwrap |

## postcards

| where | in | call | sound |
|---|---|---|---|
| [Group.luau:189](../systems/postcards/src/client/Group.luau#L189) | Group:Pose | `Sound:Play("squeak", { at = self.Middle, volume = 0.7 })` | squeak |
| [Photo.luau:140](../systems/postcards/src/client/Screens/Photo.luau#L140) |  | `Sound:Play("sticker")` | sticker |
| [Photo.luau:141](../systems/postcards/src/client/Screens/Photo.luau#L141) |  | `Buzz("light")` |  |
| [Photo.luau:159](../systems/postcards/src/client/Screens/Photo.luau#L159) |  | `Buzz("light")` |  |
| [Photo.luau:203](../systems/postcards/src/client/Screens/Photo.luau#L203) |  | `Sound:Play("tap")` | tap |
| [Photo.luau:206](../systems/postcards/src/client/Screens/Photo.luau#L206) |  | `Sound:Play("rip")` | rip |
| [Photo.luau:209](../systems/postcards/src/client/Screens/Photo.luau#L209) |  | `Sound:Play("sticker")` | sticker |
| [Photo.luau:223](../systems/postcards/src/client/Screens/Photo.luau#L223) |  | `Sound:Play("ready")` | ready |
| [Photo.luau:232](../systems/postcards/src/client/Screens/Photo.luau#L232) |  | `Sound:Play("land", { volume = 0.8 })` | land |
| [Photo.luau:233](../systems/postcards/src/client/Screens/Photo.luau#L233) |  | `Buzz("heavy")` |  |
| [Photo.luau:251](../systems/postcards/src/client/Screens/Photo.luau#L251) |  | `Sound:Play("click")` | click |
| [Photo.luau:332](../systems/postcards/src/client/Screens/Photo.luau#L332) |  | `Sound:Play("nope")` | nope |
| [Photo.luau:337](../systems/postcards/src/client/Screens/Photo.luau#L337) |  | `Sound:Play("page")` | page |
| [Photo.luau:461](../systems/postcards/src/client/Screens/Photo.luau#L461) |  | `Sound:Play("whoosh", { volume = 0.5 })` | whoosh |

## powers

| where | in | call | sound |
|---|---|---|---|
| [Answers.luau:318](../systems/powers/src/client/Answers.luau#L318) | gestures.slam | `Sound:Play("chain", { at = one.root, pitch = clamp(6 / high, 0.4, 1.4), volume = ...)` | chain |
| [Play.luau:106](../systems/powers/src/client/Play.luau#L106) | Play:Show | `Sound:Play("power." .. told.power, { body = told.size, at = cast.from, volume = i...)` | power. |

## ranch

| where | in | call | sound |
|---|---|---|---|
| [Cat.luau:86](../systems/ranch/src/client/World/Cat.luau#L86) | Cat:Step | `Sound:Play("purr", { at = (self.plot * AT * CFrame.new(Gate.HEAD)).Position })` | purr |
| [Growth.luau:100](../systems/ranch/src/client/World/Growth.luau#L100) | Growth:Step | `Sound:Play("land", { at = ground })` | land |
| [Keepsakes.luau:144](../systems/ranch/src/client/World/Keepsakes.luau#L144) | Keepsakes:_gather | `Sound:Play("good", { at = show.middle, pitch = 2 ^ (({ 0, 2, 4, 7, 9 })[index] / ...)` | good |
| [Keepsakes.luau:149](../systems/ranch/src/client/World/Keepsakes.luau#L149) | Keepsakes:_gather | `Sound:Voice( "staticat", "squeak", { at = show.middle, kg = 40 * index, volume = 0...)` |  |
| [Keepsakes.luau:196](../systems/ranch/src/client/World/Keepsakes.luau#L196) | Keepsakes:_gather | `Sound:Play("bounce", { at = show.middle, pitch = 0.8 })` | bounce |
| [Keepsakes.luau:197](../systems/ranch/src/client/World/Keepsakes.luau#L197) | Keepsakes:_gather | `Sound:Play("pop", { at = show.middle, pitch = 0.7 })` | pop |
| [Keepsakes.luau:218](../systems/ranch/src/client/World/Keepsakes.luau#L218) | Keepsakes:_gather | `Buzz("light")` |  |
| [Keepsakes.luau:254](../systems/ranch/src/client/World/Keepsakes.luau#L254) | Keepsakes:_gather | `Sound:Play("poof", { at = at })` | poof |
| [Keepsakes.luau:303](../systems/ranch/src/client/World/Keepsakes.luau#L303) | Keepsakes:_gather | `Sound:Play("shatter", { at = at, volume = 0.6 })` | shatter |
| [Keepsakes.luau:346](../systems/ranch/src/client/World/Keepsakes.luau#L346) | Keepsakes:_gather | `Sound:Play("sneeze", { at = mouth.Position, pitch = 0.7 })` | sneeze |
| [Keepsakes.luau:368](../systems/ranch/src/client/World/Keepsakes.luau#L368) | Keepsakes:_gather | `Sound:Play("giggle", { at = aim, volume = 0.6 })` | giggle |
| [Keepsakes.luau:537](../systems/ranch/src/client/World/Keepsakes.luau#L537) | Keepsakes:_gather | `Sound:Play( "bubble", { at = show.middle, pitch = 1.1 + (#show.tiles % 5) * 0.08,...)` | bubble |
| [Keepsakes.luau:543](../systems/ranch/src/client/World/Keepsakes.luau#L543) | Keepsakes:_gather | `Sound:Play("great", { at = show.middle })` | great |
| [Keepsakes.luau:578](../systems/ranch/src/client/World/Keepsakes.luau#L578) | Keepsakes:_gather | `Sound:Play("ratchet", { at = show.middle })` | ratchet |
| [Keepsakes.luau:604](../systems/ranch/src/client/World/Keepsakes.luau#L604) | Keepsakes:_gather | `Sound:Play(if show.number % 2 == 0 then "honk" else "bounce", { at = show.middle,...)` | honk, bounce |
| [Keepsakes.luau:625](../systems/ranch/src/client/World/Keepsakes.luau#L625) | Keepsakes:_gather | `Sound:Play("yawn", { at = show.middle, pitch = 0.8 })` | yawn |
| [Keepsakes.luau:644](../systems/ranch/src/client/World/Keepsakes.luau#L644) | Keepsakes:_gather | `Sound:Play("snore", { at = show.middle, volume = 0.7 })` | snore |
| [Keepsakes.luau:657](../systems/ranch/src/client/World/Keepsakes.luau#L657) | Keepsakes:_gather | `Sound:Play("sneeze", { at = show.middle, pitch = 0.9 })` | sneeze |
| [Keepsakes.luau:685](../systems/ranch/src/client/World/Keepsakes.luau#L685) | Keepsakes:_gather | `Sound:Play("whoosh", { at = show.middle, pitch = 0.5 })` | whoosh |
| [Keepsakes.luau:703](../systems/ranch/src/client/World/Keepsakes.luau#L703) | Keepsakes:_gather | `Sound:Play("bubble", { at = show.middle, pitch = 0.5 })` | bubble |
| [Keepsakes.luau:751](../systems/ranch/src/client/World/Keepsakes.luau#L751) | Keepsakes:Pages | `Sound:Play("great", { at = at })` | great |
| [Keepsakes.luau:767](../systems/ranch/src/client/World/Keepsakes.luau#L767) | Keepsakes:Touch | `Buzz("light")` |  |
| [Keepsakes.luau:768](../systems/ranch/src/client/World/Keepsakes.luau#L768) | Keepsakes:Touch | `Sound:Play("pop", { at = middle })` | pop |
| [Mama.luau:150](../systems/ranch/src/client/World/Mama.luau#L150) | Mama:_turnOver | `Buzz("light")` |  |
| [Mama.luau:154](../systems/ranch/src/client/World/Mama.luau#L154) | Mama:_turnOver | `Sound:Voice("staticat", "sneeze", { at = head, kg = KG })` |  |
| [Mama.luau:161](../systems/ranch/src/client/World/Mama.luau#L161) | Mama:_turnOver | `Sound:Voice("staticat", if self.pokes % 2 == 1 then "purr" else "yawn", { at = hea...)` |  |
| [Mama.luau:176](../systems/ranch/src/client/World/Mama.luau#L176) | Mama:_scare | `Sound:Play( "squeak", { at = from.Position, pitch = 1.5 + index * 0.12, volume = ...)` | squeak |
| [Mama.luau:197](../systems/ranch/src/client/World/Mama.luau#L197) | Mama:_hats | `Sound:Voice("staticat", "yawn", { at = mouth.Position, kg = KG })` |  |
| [Mama.luau:198](../systems/ranch/src/client/World/Mama.luau#L198) | Mama:_hats | `Sound:Play("whoosh", { at = mouth.Position, pitch = 0.6 })` | whoosh |
| [Mama.luau:379](../systems/ranch/src/client/World/Mama.luau#L379) | Mama:_around | `Sound:Play("thud", { at = self.bed.Position, pitch = 0.7, volume = 0.6 })` | thud |
| [Morning.luau:82](../systems/ranch/src/client/World/Morning.luau#L82) | Morning:Step | `Sound:Play("gust", { at = (self.plot * CFrame.new(-50 + index * 17, 8, -56)).Posi...)` | gust |
| [Neighbours.luau:237](../systems/ranch/src/client/World/Neighbours.luau#L237) | Neighbours:_arrive | `Sound:Voice(line, "purr", { at = body.place.Position, kg = guest.pet.kg })` |  |
| [Neighbours.luau:239](../systems/ranch/src/client/World/Neighbours.luau#L239) | Neighbours:_arrive | `Buzz("light")` |  |
| [Neighbours.luau:375](../systems/ranch/src/client/World/Neighbours.luau#L375) | Neighbours:_launch | `Sound:Play("whoosh", { at = to, volume = 0.5 })` | whoosh |
| [Neighbours.luau:451](../systems/ranch/src/client/World/Neighbours.luau#L451) | Neighbours:_greet | `Sound:Voice( line, "happy", { at = guest.body.place.Position, kg = guest.pet.kg } )` |  |
| [Odd.luau:86](../systems/ranch/src/client/World/Odd.luau#L86) | Odd.new | `Buzz("light")` |  |
| [Odd.luau:107](../systems/ranch/src/client/World/Odd.luau#L107) | Odd:_say | `Sound:Play(name, o)` |  |
| [Odd.luau:776](../systems/ranch/src/client/World/Odd.luau#L776) | THINGS.stones | `Sound:Note( TUNE[(stones.played - 1) % #TUNE + 1], { volume = 0.5, grid = 0.25 } )` |  |
| [Pile.luau:134](../systems/ranch/src/client/World/Pile.luau#L134) | Pile:Burst | `Sound:Play(if index >= 5 then "great" else "good", { at = middle })` | great, good |
| [Pile.luau:135](../systems/ranch/src/client/World/Pile.luau#L135) | Pile:Burst | `Sound:Play("pop", { at = middle, pitch = 1.25 - index * 0.06 })` | pop |
| [Pile.luau:136](../systems/ranch/src/client/World/Pile.luau#L136) | Pile:Burst | `Buzz(if index >= 5 then "medium" else "light")` |  |
| [Pile.luau:199](../systems/ranch/src/client/World/Pile.luau#L199) | Pile:_show | `Sound:Play("plink", { at = self.at.Position })` | plink |
| [Pile.luau:213](../systems/ranch/src/client/World/Pile.luau#L213) | Pile:Drip | `Sound:Play("plink", { at = self.at.Position, volume = 0.35 })` | plink |
| [Plot.luau:218](../systems/ranch/src/client/World/Plot.luau#L218) | Plot:Socks | `Sound:Play("gust", { at = at })` | gust |
| [Plot.luau:222](../systems/ranch/src/client/World/Plot.luau#L222) | Plot:Socks | `Sound:Play("deflate", { at = at })` | deflate |
| [Sky.luau:371](../systems/ranch/src/client/World/Sky.luau#L371) | Sky:Switch | `Sound:Play(if on then "ding" else "clink", { at = at, pitch = 0.9 + 0.08 * index,...)` | ding, clink |
| [Sky.luau:535](../systems/ranch/src/client/World/Sky.luau#L535) | Sky:_blow | `Sound:Loop(row.sound, { volume = 0.35 })` |  |
| [Sky.luau:553](../systems/ranch/src/client/World/Sky.luau#L553) | Sky:_strike | `Sound:Play("thunder", { volume = 0.35, pitch = 0.8 })` | thunder |
| [Small.luau:128](../systems/ranch/src/client/World/Small.luau#L128) | Small:Splash | `Sound:Play("splash", { at = at })` | splash |
| [Small.luau:130](../systems/ranch/src/client/World/Small.luau#L130) | Small:Splash | `Buzz("light")` |  |
| [Small.luau:166](../systems/ranch/src/client/World/Small.luau#L166) | Small:_swim | `Sound:Play( "splash", { at = (self.plot * self.pool).Position, volume = 0.25, pit...)` | splash |
| [Small.luau:248](../systems/ranch/src/client/World/Small.luau#L248) | Small:Leap | `Sound:Play("honk", { at = from.Position, pitch = 1.7, volume = 0.6 })` | honk |
| [Small.luau:249](../systems/ranch/src/client/World/Small.luau#L249) | Small:Leap | `Buzz("light")` |  |
| [Small.luau:280](../systems/ranch/src/client/World/Small.luau#L280) | Small:_frog | `Sound:Play("giggle", { at = at, pitch = 0.8 })` | giggle |
| [Small.luau:286](../systems/ranch/src/client/World/Small.luau#L286) | Small:_frog | `Sound:Play("splash", { at = at, volume = 0.4 })` | splash |
| [Small.luau:298](../systems/ranch/src/client/World/Small.luau#L298) | Small:Bell | `Sound:Play("bell", { at = at.Position })` | bell |
| [Small.luau:300](../systems/ranch/src/client/World/Small.luau#L300) | Small:Bell | `Buzz("light")` |  |
| [Small.luau:397](../systems/ranch/src/client/World/Small.luau#L397) | Small:_puddles | `Sound:Play("splash", { at = (self.plot * one.at).Position, pitch = 1.3 })` | splash |
| [Small.luau:416](../systems/ranch/src/client/World/Small.luau#L416) | Small:_feet | `Sound:Play("splash", { at = root.Position, volume = 0.5, pitch = 1.2 })` | splash |
| [Small.luau:432](../systems/ranch/src/client/World/Small.luau#L432) | Small:_feet | `Sound:Play("bounce", { at = root.Position, pitch = 0.6 })` | bounce |
| [Small.luau:433](../systems/ranch/src/client/World/Small.luau#L433) | Small:_feet | `Sound:Play("giggle", { at = mama.bed.Position, pitch = 0.5 })` | giggle |
| [Small.luau:434](../systems/ranch/src/client/World/Small.luau#L434) | Small:_feet | `Buzz("medium")` |  |
| [Wishes.luau:112](../systems/ranch/src/client/World/Wishes.luau#L112) | Wishes:_say | `Sound:Play("bubble")` | bubble |
| [Wishes.luau:114](../systems/ranch/src/client/World/Wishes.luau#L114) | Wishes:_say | `Sound:Voice(one.line, "asks", { at = one.body and one.body.place and one.body.plac...)` |  |
| [Wishes.luau:116](../systems/ranch/src/client/World/Wishes.luau#L116) | Wishes:_say | `Buzz("light")` |  |
| [Wishes.luau:198](../systems/ranch/src/client/World/Wishes.luau#L198) | Wishes:_celebrate | `Sound:Play("pop", { at = at })` | pop |
| [Wishes.luau:199](../systems/ranch/src/client/World/Wishes.luau#L199) | Wishes:_celebrate | `Sound:Play("heart", { at = at })` | heart |
| [Wishes.luau:202](../systems/ranch/src/client/World/Wishes.luau#L202) | Wishes:_celebrate | `Buzz("medium")` |  |
| [Wishes.luau:266](../systems/ranch/src/client/World/Wishes.luau#L266) | Wishes:Fly | `Sound:Play("whoosh", { volume = 0.5 })` | whoosh |
| [Homes.luau:180](../systems/ranch/src/shared/Homes.luau#L180) |  | `:Own("eat")` |  |

## rides

| where | in | call | sound |
|---|---|---|---|
| [Mount.luau:144](../systems/rides/src/client/Mount.luau#L144) | Mount:Do | `Moment( if tall < 12 then "land.light" elseif tall < 22 then "land.heavy" els...)` | land, thud, step.giant |
| [Mount.luau:151](../systems/rides/src/client/Mount.luau#L151) | Mount:Do | `Sound:Play("splash", { at = at })` | splash |
| [Mount.luau:160](../systems/rides/src/client/Mount.luau#L160) | Mount:Do | `Sound:Play("yawn", { at = body.place.Position, pitch = math.clamp(8 / body.height...)` | yawn |
| [Mount.luau:166](../systems/rides/src/client/Mount.luau#L166) | Mount:Do | `Sound:Play("surprised", { at = body.place.Position, volume = 0.5 })` | surprised |
| [Mount.luau:185](../systems/rides/src/client/Mount.luau#L185) | Mount:Do | `Sound:Play("giggle", { at = top, volume = 0.6 })` | giggle |
| [Mount.luau:188](../systems/rides/src/client/Mount.luau#L188) | Mount:Do | `Sound:Play("splash", { at = body.place.Position })` | splash |
| [Mount.luau:208](../systems/rides/src/client/Mount.luau#L208) | water | `Sound:Play("splash", { at = at })` | splash |
| [Mount.luau:223](../systems/rides/src/client/Mount.luau#L223) | water | `Sound:Play("splash", { at = at, volume = 0.35, pitch = 1.25 })` | splash |
| [Mount.luau:268](../systems/rides/src/client/Mount.luau#L268) | Mount:Step | `Sound:Play("purr", { at = body.place.Position })` | purr |
| [Race.luau:158](../systems/rides/src/client/Race.luau#L158) | Race:Cheer | `Sound:Play("squeak", { pitch = 0.9 + 0.06 * runner.mine })` | squeak |
| [Race.luau:159](../systems/rides/src/client/Race.luau#L159) | Race:Cheer | `Buzz("light")` |  |
| [Race.luau:182](../systems/rides/src/client/Race.luau#L182) | Race:_count | `Sound:Play("tick", { pitch = 1 + 0.12 * (3 - number) })` | tick |
| [Race.luau:184](../systems/rides/src/client/Race.luau#L184) | Race:_count | `Sound:Play("whoosh", { at = at })` | whoosh |
| [Race.luau:185](../systems/rides/src/client/Race.luau#L185) | Race:_count | `Sound:Play("cheer", { at = at, volume = 0.6 })` | cheer |
| [Race.luau:208](../systems/rides/src/client/Race.luau#L208) | Race:_run | `Sound:Play(if run.home == 1 then "fanfare" else "good", { at = at, volume = 0.8 })` | fanfare, good |
| [Race.luau:221](../systems/rides/src/client/Race.luau#L221) | Race:_run | `Sound:Play("sniff", { at = at })` | sniff |
| [Race.luau:262](../systems/rides/src/client/Race.luau#L262) | Race:_prizes | `Sound:Play("sticker", { pitch = 1 + 0.1 * lane })` | sticker |
| [Rider.luau:71](../systems/rides/src/client/Rider.luau#L71) | Rider:_up | `Sound:Play("jump")` | jump |
| [Rider.luau:289](../systems/rides/src/client/Rider.luau#L289) | Rider:Step | `Sound:Play("bounce", { at = seat.Position })` | bounce |
| [Rider.luau:291](../systems/rides/src/client/Rider.luau#L291) | Rider:Step | `Buzz("light")` |  |
| [Washing.luau:87](../systems/rides/src/client/Washing.luau#L87) | Washing:_catch | `Sound:Play("flap", { at = body.place.Position })` | flap |
| [Washing.luau:88](../systems/rides/src/client/Washing.luau#L88) | Washing:_catch | `Sound:Play("giggle", { at = body.place.Position, volume = 0.7 })` | giggle |
| [Washing.luau:110](../systems/rides/src/client/Washing.luau#L110) | Washing:_worn | `Sound:Play("whoosh", { at = thing.from.Position, pitch = 1.4, volume = 0.6 })` | whoosh |
| [Washing.luau:118](../systems/rides/src/client/Washing.luau#L118) | Washing:_worn | `Sound:Play("plink", { at = peg(line, thing).Position })` | plink |
| [Washing.luau:152](../systems/rides/src/client/Washing.luau#L152) | Washing:_step | `Sound:Play("creak", { at = ducks.Body.place.Position, volume = 0.5 })` | creak |

## ring

| where | in | call | sound |
|---|---|---|---|
| [Clashes.luau:43](../systems/ring/src/client/Clashes.luau#L43) | sound | `Sound:Play(name, { at = c.l.at, pitch = pitch or 1, volume = volume or 1 })` |  |
| [Clashes.luau:60](../systems/ring/src/client/Clashes.luau#L60) | land | `Buzz(if shake > 0.3 then "heavy" else "medium")` |  |
| [Clashes.luau:247](../systems/ring/src/client/Clashes.luau#L247) | land | `Buzz("medium")` |  |
| [Clashes.luau:403](../systems/ring/src/client/Clashes.luau#L403) | land | `Buzz("heavy")` |  |
| [Clashes.luau:543](../systems/ring/src/client/Clashes.luau#L543) | middle | `Buzz("medium")` |  |
| [Clashes.luau:580](../systems/ring/src/client/Clashes.luau#L580) | middle | `Buzz("heavy")` |  |
| [Clashes.luau:655](../systems/ring/src/client/Clashes.luau#L655) | middle | `Buzz("heavy")` |  |
| [Doors.luau:51](../systems/ring/src/client/Doors.luau#L51) | Doors:_go | `Sound:Play("ring.pick", { body = 0 })` | ring.pick |
| [Doors.luau:52](../systems/ring/src/client/Doors.luau#L52) | Doors:_go | `Buzz("medium")` |  |
| [Doors.luau:145](../systems/ring/src/client/Doors.luau#L145) | Doors:Asked | `Sound:Play("asks", {})` | asks |
| [Fighter.luau:213](../systems/ring/src/client/Fighter.luau#L213) | Fighter:_swap | `Moment( "size", self.stand:World(pop.start), { body = pop.to, was = pop.from,...)` | size |
| [Fighter.luau:293](../systems/ring/src/client/Fighter.luau#L293) | Fighter:Stars | `Moment("ring.star", self.body.place * self.body:Local("head"), { count = coun...)` | ring.star |
| [Magic.luau:125](../systems/ring/src/client/Magic.luau#L125) | Magic:_sound | `Sound:Play(name, { at = at, pitch = pitch, volume = volume })` |  |
| [Magic.luau:275](../systems/ring/src/client/Magic.luau#L275) | past | `Buzz("heavy")` |  |
| [Magic.luau:402](../systems/ring/src/client/Magic.luau#L402) | bubble | `Buzz("heavy")` |  |
| [Magic.luau:595](../systems/ring/src/client/Magic.luau#L595) | Magic:Use | `Sound:Play( "power." .. power, { body = min(1, me.size), at = self.stand:World(me...)` | power. |
| [Ribbon.luau:50](../systems/ring/src/client/Ribbon.luau#L50) | Ribbon:Fly | `Sound:Play("light", { count = i })` | light |
| [Show.luau:104](../systems/ring/src/client/Show.luau#L104) | Show.new | `Sound:Play("ring.bow", { body = self.its, stuff = row.foe.stuff, line = row.foe.l...)` | ring.bow |
| [Show.luau:220](../systems/ring/src/client/Show.luau#L220) | Show:Row | `Band:Ring({ closes = row.ends, beat = Config.beat(math.min(3, row.foe.max)), siz...)` |  |
| [Show.luau:322](../systems/ring/src/client/Show.luau#L322) | Show:Sees | `Sound:Voice(self.it.line, if what.kitten then "giggle" else "growl", { body = if w...)` |  |
| [Show.luau:551](../systems/ring/src/client/Show.luau#L551) | Show:_meeting | `Sound:Play("whoosh", { at = m.c.l.at, pitch = 1.9 })` | whoosh |
| [Show.luau:596](../systems/ring/src/client/Show.luau#L596) | Show:_glow | `Sound:Play("ring.pick", { body = self.its, at = self.it.home, pitch = 0.7 })` | ring.pick |
| [Show.luau:633](../systems/ring/src/client/Show.luau#L633) | Show:_beside | `Sound:Play("bounce", { at = fighter.at, pitch = 1.25, volume = 0.5 })` | bounce |
| [Show.luau:691](../systems/ring/src/client/Show.luau#L691) | Show:_hit | `Moment("clash", self.stand:World(c.m), { body = c.w.size, other = c.l.size, s...)` | clash |
| [Show.luau:750](../systems/ring/src/client/Show.luau#L750) | Show:_rest | `Moment( "ring.sit", self.stand:World(fighter.at), { body = fighter.size, stuf...)` | ring.sit |
| [Show.luau:768](../systems/ring/src/client/Show.luau#L768) | Show:_dressFoe | `Sound:Play("ring.swap", { body = 0, stuff = one.stuff, line = one.line })` | ring.swap |
| [Show.luau:798](../systems/ring/src/client/Show.luau#L798) | Show:_finish | `Sound:Voice( fighter.line, "giggle", { body = fighter.size, stuff = fighter.stuff,...)` |  |
| [Show.luau:804](../systems/ring/src/client/Show.luau#L804) | Show:_finish | `Band:RingOver("won")` |  |
| [Show.luau:811](../systems/ring/src/client/Show.luau#L811) | Show:_finish | `Moment( "ring.sit", self.stand:World(down.at), { body = down.size, stuff = do...)` | ring.sit |
| [Show.luau:820](../systems/ring/src/client/Show.luau#L820) | Show:_finish | `Moment(if won then "ring.win" else "ring.lose", self.stand:World(self.it.at),...)` | ring.win, ring.lose |
| [Show.luau:821](../systems/ring/src/client/Show.luau#L821) | Show:_finish | `Band:RingOver(if won then "won" else "lost")` |  |
| [Show.luau:906](../systems/ring/src/client/Show.luau#L906) | Show:Step | `Sound:Voice( self.it.line, "growl", { body = plan.foe, stuff = self.it.stuff, at =...)` |  |
| [Show.luau:1022](../systems/ring/src/client/Show.luau#L1022) | Show:_swap | `Sound:Play("ring.swap", { body = 0, stuff = monster.stuff, line = monster.line })` | ring.swap |
| [Show.luau:1055](../systems/ring/src/client/Show.luau#L1055) | Show:Destroy | `Band:RingOver(nil)` |  |
| [Stand.luau:102](../systems/ring/src/client/Stand.luau#L102) | Stand.new | `Sound:Play(name, moved(more))` |  |
| [Stand.luau:105](../systems/ring/src/client/Stand.luau#L105) | Stand.new | `Sound:Voice(line, act, moved(more))` |  |
| [init.luau:69](../systems/ring/src/client/init.luau#L69) | tap | `Sound:Play("ring.pick", { body = size })` | ring.pick |
| [init.luau:72](../systems/ring/src/client/init.luau#L72) | tap | `Sound:Play("size.no", { volume = 0.5 })` | size.no |
| [init.luau:81](../systems/ring/src/client/init.luau#L81) | power | `Band:RingPower()` |  |

## season

| where | in | call | sound |
|---|---|---|---|
| [Road.luau:91](../systems/season/src/client/Screens/Road.luau#L91) | row | `Sound:Play("unlock")` | unlock |
| [Road.luau:93](../systems/season/src/client/Screens/Road.luau#L93) | row | `Buzz("medium")` |  |
| [Road.luau:109](../systems/season/src/client/Screens/Road.luau#L109) | row | `Sound:Play("toggle")` | toggle |
| [Road.luau:186](../systems/season/src/client/Screens/Road.luau#L186) | row | `Sound:Play("tap")` | tap |
| [init.luau:24](../systems/season/src/client/init.luau#L24) | start | `Sound:Play("legendary")` | legendary |
| [init.luau:32](../systems/season/src/client/init.luau#L32) | start | `Sound:Play("bell")` | bell |

## seesaw

| where | in | call | sound |
|---|---|---|---|
| [Ruler.luau:188](../systems/seesaw/src/client/Ruler.luau#L188) | Ruler:_signs | `Sound:Play("nope", { at = self.mark.Position })` | nope |
| [Ruler.luau:296](../systems/seesaw/src/client/Ruler.luau#L296) | Ruler:_paint | `Sound:Play("trick.float", { at = middle, volume = 0.5 })` | trick.float |
| [Ruler.luau:316](../systems/seesaw/src/client/Ruler.luau#L316) | Ruler:_hero | `Sound:Play("squeak", { at = self.hero:GetPivot().Position })` | squeak |
| [Ruler.luau:386](../systems/seesaw/src/client/Ruler.luau#L386) | Ruler:Step | `Sound:Play("ratchet", { at = self.mark.Position })` | ratchet |
| [Show.luau:94](../systems/seesaw/src/client/Show.luau#L94) | Show.new | `Sound:Play("whoosh")` | whoosh |
| [Show.luau:95](../systems/seesaw/src/client/Show.luau#L95) | Show.new | `Band:Hush({ roll = 0.12 })` |  |
| [Show.luau:96](../systems/seesaw/src/client/Show.luau#L96) | Show.new | `Buzz("medium")` |  |
| [Show.luau:330](../systems/seesaw/src/client/Show.luau#L330) | Show:_leap | `Sound:Play("bend", { at = from, pitch = 0.5, volume = 1 })` | bend |
| [Show.luau:344](../systems/seesaw/src/client/Show.luau#L344) | Show:_away | `Sound:Play("jump", { at = jumper.origin, pitch = pitch })` | jump |
| [Show.luau:346](../systems/seesaw/src/client/Show.luau#L346) | Show:_away | `Sound:Play("whoosh", { pitch = pitch })` | whoosh |
| [Show.luau:401](../systems/seesaw/src/client/Show.luau#L401) | Show:_land | `Moment("land." .. jumper.weight, place, { size = math.clamp(jumper.studs / 12...)` |  |
| [Show.luau:410](../systems/seesaw/src/client/Show.luau#L410) | Show:_land | `Band:Hit("tom", { pitch = own * 2 ^ (step * 2 / 12) })` |  |
| [Show.luau:411](../systems/seesaw/src/client/Show.luau#L411) | Show:_land | `Sound:Play("creak", { at = place, pitch = 1.15 - 0.09 * step, volume = 0.7 })` | creak |
| [Show.luau:412](../systems/seesaw/src/client/Show.luau#L412) | Show:_land | `Sound:Play("bend", { at = place, pitch = 0.9 + 0.1 * step, volume = 0.6 })` | bend |
| [Show.luau:413](../systems/seesaw/src/client/Show.luau#L413) | Show:_land | `Band:Hush({ roll = 0.15 + 0.85 * jumper.index / self.count })` |  |
| [Show.luau:432](../systems/seesaw/src/client/Show.luau#L432) | Show:Down | `Sound:Play("wood", { pitch = 1.2, volume = 0.35 })` | wood |
| [Show.luau:443](../systems/seesaw/src/client/Show.luau#L443) | Show:Down | `Sound:Play(SOUNDS[grade], { pitch = 2 ^ ((index - 1) * 2 / 12) })` |  |
| [Show.luau:444](../systems/seesaw/src/client/Show.luau#L444) | Show:Down | `Buzz(if grade == 1 then "medium" else "light")` |  |
| [Show.luau:525](../systems/seesaw/src/client/Show.luau#L525) | Show:_bang | `Moment("together", self.options.many, { ground = self.plot.Y })` | bang, thunder, cheer, launch |
| [Show.luau:527](../systems/seesaw/src/client/Show.luau#L527) | Show:_bang | `Moment("bang", place, { kg = kg, ground = self.plot.Y })` | bang, launch |
| [Show.luau:580](../systems/seesaw/src/client/Show.luau#L580) | Show:_fullBeat | `Moment("fullbeat", self.plank:High().Position)` | fullbeat |
| [Show.luau:647](../systems/seesaw/src/client/Show.luau#L647) | Show:Answer | `Sound:Play("nope")` | nope |
| [Show.luau:686](../systems/seesaw/src/client/Show.luau#L686) | Show:_calm | `Band:Resume()` |  |
| [Show.luau:687](../systems/seesaw/src/client/Show.luau#L687) | Show:_calm | `Band:Energy(0.1)` |  |
| [Show.luau:816](../systems/seesaw/src/client/Show.luau#L816) | Show:_carry | `Sound:Play("wood", { at = spot, pitch = 1 })` | wood |
| [Show.luau:862](../systems/seesaw/src/client/Show.luau#L862) | Show:Step | `Band:Hush({})` |  |
| [Spots.luau:146](../systems/seesaw/src/client/Spots.luau#L146) | Spots:_want | `Sound:Play("nope", { at = row.anchor.Position })` | nope |
| [Spots.luau:158](../systems/seesaw/src/client/Spots.luau#L158) | Spots:Bang | `Sound:Play("unlock", { at = at })` | unlock |
| [Spots.luau:163](../systems/seesaw/src/client/Spots.luau#L163) | Spots:Bang | `Buzz("heavy")` |  |
| [Spots.luau:164](../systems/seesaw/src/client/Spots.luau#L164) | Spots:Bang | `Band:Hit("crash")` |  |

## settings

| where | in | call | sound |
|---|---|---|---|
| [More.luau:73](../systems/settings/src/client/Screens/More.luau#L73) |  | `Sound:Play("tick", { pitch = 0.9 + 0.09 * index, volume = 0.5 })` | tick |
| [Settings.luau:110](../systems/settings/src/client/Screens/Settings.luau#L110) |  | `Sound:Play("squeak")` | squeak |
| [Settings.luau:114](../systems/settings/src/client/Screens/Settings.luau#L114) |  | `Buzz("heavy")` |  |

## shop

| where | in | call | sound |
|---|---|---|---|
| [Shelf.luau:123](../systems/shop/src/client/Screens/Shelf.luau#L123) | recipe | `Sound:Play("tap")` | tap |
| [init.luau:31](../systems/shop/src/client/init.luau#L31) | party | `Sound:Play(sound)` |  |
| [init.luau:33](../systems/shop/src/client/init.luau#L33) | party | `Buzz("medium")` |  |

## starbirth

| where | in | call | sound |
|---|---|---|---|
| [Drawing.luau:100](../systems/starbirth/src/client/Drawing.luau#L100) | Drawing:_star | `Sound:Note(self.count)` |  |
| [Drawing.luau:102](../systems/starbirth/src/client/Drawing.luau#L102) | Drawing:_star | `Buzz("light")` |  |
| [Drawing.luau:133](../systems/starbirth/src/client/Drawing.luau#L133) | Drawing:_look | `Sound:Play("plink", { volume = 0.8, pitch = 1.2 + 0.2 * eye.side })` | plink |
| [Farewell.luau:81](../systems/starbirth/src/client/Farewell.luau#L81) | Farewell.new | `Band:Energy(0.2)` |  |
| [Farewell.luau:82](../systems/starbirth/src/client/Farewell.luau#L82) | Farewell.new | `Band:Hush({ chord = true })` |  |
| [Farewell.luau:90](../systems/starbirth/src/client/Farewell.luau#L90) | Farewell.new | `Sound:Play("bend", { at = self.from, pitch = 0.5, volume = 0.9 })` | bend |
| [Farewell.luau:160](../systems/starbirth/src/client/Farewell.luau#L160) | Farewell:_come | `Moment("land.giant", self.low, { size = math.clamp(o.studs / 12, 1, 2.6), gro...)` | thud, step.giant |
| [Farewell.luau:258](../systems/starbirth/src/client/Farewell.luau#L258) | Farewell:_rise | `Band:Hush({ chord = true })` |  |
| [Farewell.luau:283](../systems/starbirth/src/client/Farewell.luau#L283) | Farewell:_open | `Moment("birth", middle, { colour = self.glow, size = math.clamp(o.studs / 5, ...)` | birth |
| [Farewell.luau:306](../systems/starbirth/src/client/Farewell.luau#L306) | Farewell:_burst | `Sound:Play("fanfare", { volume = 0.7 })` | fanfare |
| [Farewell.luau:307](../systems/starbirth/src/client/Farewell.luau#L307) | Farewell:_burst | `Buzz("medium")` |  |
| [Farewell.luau:326](../systems/starbirth/src/client/Farewell.luau#L326) | Farewell:_stay | `Sound:Play("fall")` | fall |
| [Farewell.luau:357](../systems/starbirth/src/client/Farewell.luau#L357) | Farewell:_fall | `Moment("land.light", ground, { size = 1.4, ground = plot.Y })` | land |
| [Farewell.luau:392](../systems/starbirth/src/client/Farewell.luau#L392) | Farewell:_egg | `Moment("crack", rest, { colour = self.glow, pitch = 1 + 0.15 * self.steps })` | crack |
| [Farewell.luau:403](../systems/starbirth/src/client/Farewell.luau#L403) | Farewell:_hatch | `Moment("hatch", rest, { colour = self.glow, size = 1.3 })` | hatch |
| [Farewell.luau:468](../systems/starbirth/src/client/Farewell.luau#L468) | Farewell:_back | `Moment("land.heavy", here, { size = 1.6, ground = self.o.plot.Y })` | thud |
| [Farewell.luau:553](../systems/starbirth/src/client/Farewell.luau#L553) | Farewell:_end | `Band:Resume()` |  |
| [Farewell.luau:554](../systems/starbirth/src/client/Farewell.luau#L554) | Farewell:_end | `Band:Energy(0.1)` |  |
| [Theirs.luau:36](../systems/starbirth/src/client/Theirs.luau#L36) | Theirs:Fly | `Sound:Play("whoosh", { at = from, volume = 0.6 })` | whoosh |
| [Theirs.luau:64](../systems/starbirth/src/client/Theirs.luau#L64) | Theirs:_step | `Sound:Play("birth", { at = one.at.Position, volume = 0.5 })` | birth |

## story

| where | in | call | sound |
|---|---|---|---|
| [Bloom.luau:81](../systems/story/src/client/Bloom.luau#L81) | Bloom:_burst | `Sound:Play("chain", { n = bed.n, at = top })` | chain |
| [Bloom.luau:82](../systems/story/src/client/Bloom.luau#L82) | Bloom:_burst | `Sound:Play("grow", { at = top })` | grow |
| [Chime.luau:34](../systems/story/src/client/Chime.luau#L34) | Chime:_strike | `Sound:Play("bell", { at = eye + (if far > 1 then way.Unit else Vector3.yAxis) * m...)` | bell |
| [Eye.luau:27](../systems/story/src/client/Eye.luau#L27) | Eye.new | `Sound:Play("purr", { at = place.At.Position, pitch = 0.4 })` | purr |
| [Eye.luau:80](../systems/story/src/client/Eye.luau#L80) | Eye:Step | `Sound:Play("purr", { at = at, pitch = 0.36 })` | purr |
| [Eye.luau:86](../systems/story/src/client/Eye.luau#L86) | Eye:Step | `Sound:Play("breath", { at = at, pitch = 0.5 })` | breath |
| [Eye.luau:90](../systems/story/src/client/Eye.luau#L90) | Eye:Step | `Sound:Play("ready", {})` | ready |
| [Eye.luau:92](../systems/story/src/client/Eye.luau#L92) | Eye:Step | `Sound:Play("purr", { at = at, pitch = 0.5 })` | purr |
| [Eye.luau:101](../systems/story/src/client/Eye.luau#L101) | Eye:Step | `Sound:Play("thud", { at = at, pitch = 0.5 })` | thud |
| [Gust.luau:44](../systems/story/src/client/Gust.luau#L44) | Gust:Step | `Sound:Play("gust", {})` | gust |
| [Gust.luau:45](../systems/story/src/client/Gust.luau#L45) | Gust:Step | `Sound:Play("cheer", {})` | cheer |
| [Lambs.luau:132](../systems/story/src/client/Lambs.luau#L132) | Lambs:_three | `Sound:Play("honk", { at = at, pitch = 2.7, volume = 0.5 * ears })` | honk |
| [Lambs.luau:175](../systems/story/src/client/Lambs.luau#L175) | Lambs:_sleeper | `Sound:Play("snore", { at = from, pitch = 1.1 })` | snore |
| [Lambs.luau:237](../systems/story/src/client/Lambs.luau#L237) | Lambs:_counts | `Sound:Play("bell", { at = rail, pitch = 0.6 * 2 ^ (({ 0, 2, 4, 7, 9, 12, 14, 16, ...)` | bell |
| [Lambs.luau:253](../systems/story/src/client/Lambs.luau#L253) | Lambs:_counts | `Sound:Play("yawn", { at = V(cat.x, 60, cat.z), pitch = 0.5 })` | yawn |
| [Lambs.luau:263](../systems/story/src/client/Lambs.luau#L263) | Lambs:_counts | `Sound:Play("ready", {})` | ready |
| [Lambs.luau:300](../systems/story/src/client/Lambs.luau#L300) | Lambs:_prompts | `Sound:Play("giggle", { at = self:_floor(spot), pitch = 1.6 })` | giggle |
| [Lambs.luau:307](../systems/story/src/client/Lambs.luau#L307) | Lambs:_prompts | `Sound:Play("cheer", { volume = 0.5 })` | cheer |
| [Lion.luau:63](../systems/story/src/client/Lion.luau#L63) | Lion:Paint | `Sound:Play("splash", { at = self.ground(C.PAN), pitch = 0.8 })` | splash |
| [Lion.luau:82](../systems/story/src/client/Lion.luau#L82) | Lion:_pop | `Sound:Play("bell", { at = at, pitch = 0.7 * 2 ^ (note / 12) })` | bell |
| [Lion.luau:173](../systems/story/src/client/Lion.luau#L173) | Lion:_guides | `Sound:Play("purr", { at = self.head.Position, pitch = 0.7 })` | purr |
| [Lion.luau:281](../systems/story/src/client/Lion.luau#L281) | Lion:_sneezes | `Sound:Play("yawn", { at = self.head.Position, pitch = 0.6 })` | yawn |
| [Lion.luau:283](../systems/story/src/client/Lion.luau#L283) | Lion:_sneezes | `Sound:Play("breath", { at = self.head.Position, pitch = 0.5 })` | breath |
| [Lion.luau:286](../systems/story/src/client/Lion.luau#L286) | Lion:_sneezes | `Sound:Play("sneeze", { at = nose, pitch = 0.45 })` | sneeze |
| [Lion.luau:338](../systems/story/src/client/Lion.luau#L338) | Lion:_brush | `Sound:Play("grow", { at = foot })` | grow |
| [Lion.luau:350](../systems/story/src/client/Lion.luau#L350) | Lion:_brush | `Sound:Play("whoosh", { at = foot })` | whoosh |
| [Lion.luau:353](../systems/story/src/client/Lion.luau#L353) | Lion:_brush | `Sound:Play("fanfare", {})` | fanfare |
| [Flock.luau:100](../systems/story/src/client/Minute/Flock.luau#L100) | Flock:Step | `Sound:Play(kind.voice, { at = one.at, pitch = 0.9 + 0.3 * math.abs(sin(one.phase)...)` |  |
| [Flock.luau:129](../systems/story/src/client/Minute/Flock.luau#L129) | Flock:Step | `Sound:Play("pop", { at = one.at, pitch = 1 + 0.08 * (self.Swallowed % 6), volume ...)` | pop |
| [init.luau:181](../systems/story/src/client/Minute/init.luau#L181) | Minute.new | `Band:Energy(0.5)` |  |
| [init.luau:225](../systems/story/src/client/Minute/init.luau#L225) | Minute:_play | `Sound:Play(name, options)` |  |
| [init.luau:345](../systems/story/src/client/Minute/init.luau#L345) | Minute:_pop | `Moment("size", feet, { body = size, was = was, stuff = "ink", line = LINE })` | size |
| [init.luau:375](../systems/story/src/client/Minute/init.luau#L375) | Minute:_wake | `Sound:Voice(LINE, "happy", { body = 3, at = self:_head().Position })` |  |
| [init.luau:379](../systems/story/src/client/Minute/init.luau#L379) | Minute:_wake | `Band:Energy(0.85)` |  |
| [init.luau:471](../systems/story/src/client/Minute/init.luau#L471) | Minute:_thief | `Band:Energy(0.2)` |  |
| [init.luau:481](../systems/story/src/client/Minute/init.luau#L481) | Minute:_thief | `Sound:Loop("wind", { volume = 0.5 })` |  |
| [init.luau:536](../systems/story/src/client/Minute/init.luau#L536) | Minute:_thief | `Band:Energy(0.6)` |  |
| [init.luau:585](../systems/story/src/client/Minute/init.luau#L585) | Minute:_calm | `Band:Energy(0.1)` |  |
| [init.luau:644](../systems/story/src/client/Minute/init.luau#L644) | Minute:_sneeze | `Sound:Voice(LINE, "sad", { body = 0, at = self.handsAt.Position })` |  |
| [Pond.luau:58](../systems/story/src/client/Pond.luau#L58) | Pond:_ring | `Sound:Play( "bell", { at = at, pitch = 0.5 * 2 ^ (NOTE[toe.stand] / 12), volume =...)` | bell |
| [Pond.luau:80](../systems/story/src/client/Pond.luau#L80) | Pond:Reset | `Sound:Play("bounce", { at = V(self.rule.heel.x, 8, self.rule.heel.z), pitch = 0.7...)` | bounce |
| [Pond.luau:114](../systems/story/src/client/Pond.luau#L114) | Pond:_dances | `Sound:Play("bell", { at = feet, pitch = 0.5 * 2 ^ (({ 0, 7, 12, 4, 7, 12, 16 })[s...)` | bell |
| [Pond.luau:137](../systems/story/src/client/Pond.luau#L137) | Pond:_dances | `Sound:Play("giggle", { at = feet, pitch = 0.8 })` | giggle |
| [Pond.luau:138](../systems/story/src/client/Pond.luau#L138) | Pond:_dances | `Sound:Play("splash", { at = feet, pitch = 0.6 })` | splash |
| [Pond.luau:156](../systems/story/src/client/Pond.luau#L156) | Pond:_waves | `Sound:Play("splash", { at = feet, pitch = 0.8 })` | splash |
| [Pool.luau:50](../systems/story/src/client/Pool.luau#L50) | Pool:Press | `Sound:Play("bell", { at = at, pitch = PITCH[n] })` | bell |
| [Pool.luau:51](../systems/story/src/client/Pool.luau#L51) | Pool:Press | `Sound:Play("creak", { at = at, pitch = PITCH[n], volume = 0.6 })` | creak |
| [Pool.luau:56](../systems/story/src/client/Pool.luau#L56) | Pool:Reset | `Sound:Play("slide", { at = self:_place(2) })` | slide |
| [Pool.luau:78](../systems/story/src/client/Pool.luau#L78) | Pool:Play | `Sound:Play("slide", { at = back, pitch = 0.6 })` | slide |
| [Pool.luau:89](../systems/story/src/client/Pool.luau#L89) | Pool:_hidden | `Sound:Play("squeak", { at = play.back, pitch = 0.7 + 0.35 * i })` | squeak |
| [Pool.luau:163](../systems/story/src/client/Pool.luau#L163) | Pool:_games | `Sound:Play("giggle", { at = play.back, pitch = 0.6 })` | giggle |
| [Pool.luau:167](../systems/story/src/client/Pool.luau#L167) | Pool:_games | `Sound:Play("poof", { at = play.back })` | poof |
| [Pool.luau:172](../systems/story/src/client/Pool.luau#L172) | Pool:_games | `Sound:Play("giggle", { pitch = 1.9, volume = 0.7 })` | giggle |
| [Print.luau:118](../systems/story/src/client/Print.luau#L118) | Print:_sequence | `Sound:Play("breath", { pitch = 0.5 })` | breath |
| [Print.luau:123](../systems/story/src/client/Print.luau#L123) | Print:_sequence | `Sound:Play("ready", {})` | ready |
| [Print.luau:129](../systems/story/src/client/Print.luau#L129) | Print:_sequence | `Sound:Play("bell", { pitch = 2 ^ (PITCH[i] / 12) })` | bell |
| [Print.luau:135](../systems/story/src/client/Print.luau#L135) | Print:_sequence | `Sound:Play("whoosh", {})` | whoosh |
| [Puddle.luau:54](../systems/story/src/client/Puddle.luau#L54) | Puddle:_note | `Sound:Play("bell", { at = self:_place(n), pitch = PITCH[n], volume = loud })` | bell |
| [Puddle.luau:69](../systems/story/src/client/Puddle.luau#L69) | Puddle:Reset | `Sound:Play("splash", { at = self.heel, pitch = 0.7 })` | splash |
| [Puddle.luau:79](../systems/story/src/client/Puddle.luau#L79) | Puddle:Play | `Sound:Play("size", { at = self.heel, pitch = 0.7 })` | size |
| [Puddle.luau:116](../systems/story/src/client/Puddle.luau#L116) | Puddle:_looks | `Sound:Play("step", { at = play.feet, pitch = 0.7 })` | step |
| [Puddle.luau:120](../systems/story/src/client/Puddle.luau#L120) | Puddle:_looks | `Sound:Play("giggle", { at = play.feet, pitch = 0.65 })` | giggle |
| [Puddle.luau:124](../systems/story/src/client/Puddle.luau#L124) | Puddle:_looks | `Sound:Play("drop", { at = self.heel, pitch = 1.3 })` | drop |
| [Seam.luau:77](../systems/story/src/client/Seam.luau#L77) | Seam:_sound | `Sound:Play(name, { at = at, pitch = pitch })` |  |
| [Seam.luau:87](../systems/story/src/client/Seam.luau#L87) | Seam:Thread | `Sound:Play("flick", {})` | flick |
| [Seam.luau:253](../systems/story/src/client/Seam.luau#L253) | Seam:_paws | `Sound:Play("giggle", {})` | giggle |
| [Seam.luau:483](../systems/story/src/client/Seam.luau#L483) | Seam:_done | `Sound:Play("fanfare", {})` | fanfare |
| [Spark.luau:63](../systems/story/src/client/Spark.luau#L63) | Spark:Lead | `Sound:Play("ready", { at = self.part.Position, pitch = 1.2, volume = 0.6 })` | ready |
| [Spark.luau:101](../systems/story/src/client/Spark.luau#L101) | Spark:_fly | `Sound:Play("light", { at = at, count = 9 })` | light |
| [Trail.luau:94](../systems/story/src/client/Trail.luau#L94) | Trail:Step | `Sound:Play("light", { count = math.min(12, self.got), at = at })` | light |
| [Tub.luau:63](../systems/story/src/client/Tub.luau#L63) | Tub:_note | `Sound:Play("honk", { at = self:_place(n), pitch = PITCH[n], volume = 0.8 })` | honk |
| [Tub.luau:76](../systems/story/src/client/Tub.luau#L76) | Tub:Reset | `Sound:Play("bounce", { at = self:_door(), pitch = 0.8 })` | bounce |
| [Tub.luau:103](../systems/story/src/client/Tub.luau#L103) | Tub:_measures | `Sound:Play("size", { at = door, pitch = 0.6 })` | size |
| [Tub.luau:119](../systems/story/src/client/Tub.luau#L119) | Tub:_measures | `Sound:Play("bell", { at = beside, pitch = 0.6 + 0.1 * n })` | bell |
| [Tub.luau:151](../systems/story/src/client/Tub.luau#L151) | Tub:_measures | `Sound:Play("honk", { at = door, pitch = 1.25 })` | honk |
| [Washing.luau:85](../systems/story/src/client/Washing.luau#L85) | Washing:_blow | `Sound:Play("asks", { at = self.ropes.wind.ground })` | asks |
| [Washing.luau:98](../systems/story/src/client/Washing.luau#L98) | Washing:_throw | `Sound:Play("whoosh", { at = hub })` | whoosh |
| [Washing.luau:99](../systems/story/src/client/Washing.luau#L99) | Washing:_throw | `Sound:Play("launch", { at = hub })` | launch |
| [Washing.luau:123](../systems/story/src/client/Washing.luau#L123) | Washing:_prompts | `Sound:Play("creak", { at = self.ropes.rope.ground })` | creak |
| [Washing.luau:193](../systems/story/src/client/Washing.luau#L193) | Washing:_whole | `Sound:Play("fanfare", {})` | fanfare |
| [Washing.luau:228](../systems/story/src/client/Washing.luau#L228) | Washing:_guest | `Sound:Play("snore", { at = row.ground, pitch = 1.5 })` | snore |
| [Washing.luau:251](../systems/story/src/client/Washing.luau#L251) | Washing:_rope | `Sound:Play("launch", { at = low })` | launch |
| [Washing.luau:252](../systems/story/src/client/Washing.luau#L252) | Washing:_rope | `Sound:Play(if id == "snail" then "surprised" else "giggle", { at = low })` | surprised, giggle |
| [Washing.luau:321](../systems/story/src/client/Washing.luau#L321) | Washing:Step | `Sound:Play(if grew then "grow" else "deflate", { at = mill:Hub() })` | grow, deflate |

## tasks

| where | in | call | sound |
|---|---|---|---|
| [Boo.luau:77](../systems/tasks/src/client/Boo.luau#L77) | boo | `Sound:Play("cheer", { at = at, pitch = 1.5 })` | cheer |
| [Boo.luau:79](../systems/tasks/src/client/Boo.luau#L79) | boo | `Buzz("medium")` |  |
| [Boo.luau:81](../systems/tasks/src/client/Boo.luau#L81) | boo | `Moment("bullseye", at)` | bullseye |
| [Bedtime.luau:82](../systems/tasks/src/client/Kinds/Bedtime.luau#L82) | Bedtime:Show | `Sound:Play("pick", { at = spot, pitch = 0.8 })` | pick |
| [Bedtime.luau:83](../systems/tasks/src/client/Kinds/Bedtime.luau#L83) | Bedtime:Show | `Buzz("light")` |  |
| [Bedtime.luau:113](../systems/tasks/src/client/Kinds/Bedtime.luau#L113) | Bedtime:_breathe | `Sound:Voice(self.plan.line, "snore", { at = nose, body = if studs > 14 then 2 else...)` |  |
| [Bedtime.luau:209](../systems/tasks/src/client/Kinds/Bedtime.luau#L209) | Bedtime:Oops | `Sound:Play("bounce", { at = at, pitch = 1.3 })` | bounce |
| [Bedtime.luau:211](../systems/tasks/src/client/Kinds/Bedtime.luau#L211) | Bedtime:Oops | `Buzz("light")` |  |
| [Bedtime.luau:217](../systems/tasks/src/client/Kinds/Bedtime.luau#L217) | Bedtime:Feast | `Moment("bullseye", at)` | bullseye |
| [Bedtime.luau:219](../systems/tasks/src/client/Kinds/Bedtime.luau#L219) | Bedtime:Feast | `Buzz("medium")` |  |
| [Bridge.luau:214](../systems/tasks/src/client/Kinds/Bridge.luau#L214) | squeak | `Sound:Play(name, { at = self.frame.Position + V(0, 8, 0), pitch = pitch })` |  |
| [Bridge.luau:222](../systems/tasks/src/client/Kinds/Bridge.luau#L222) | Bridge:_mode | `Buzz("light")` |  |
| [Bridge.luau:242](../systems/tasks/src/client/Kinds/Bridge.luau#L242) | Bridge:_mode | `Buzz("medium")` |  |
| [Bridge.luau:321](../systems/tasks/src/client/Kinds/Bridge.luau#L321) | Bridge:_walk | `Sound:Note(self.note % 8)` |  |
| [Bridge.luau:427](../systems/tasks/src/client/Kinds/Bridge.luau#L427) | Bridge:Oops | `Sound:Play("splash", { at = water, pitch = 1.3 - self.shelf.Size() * 0.25 })` | splash |
| [Bridge.luau:428](../systems/tasks/src/client/Kinds/Bridge.luau#L428) | Bridge:Oops | `Buzz("light")` |  |
| [Bridge.luau:442](../systems/tasks/src/client/Kinds/Bridge.luau#L442) | Bridge:Feast | `Moment("bullseye", top)` | bullseye |
| [Bridge.luau:447](../systems/tasks/src/client/Kinds/Bridge.luau#L447) | Bridge:Feast | `Buzz("medium")` |  |
| [Copy.luau:61](../systems/tasks/src/client/Kinds/Copy.luau#L61) | Copy:_sing | `Sound:Voice(LINE, "happy", { at = at, body = size, volume = 1 })` |  |
| [Copy.luau:72](../systems/tasks/src/client/Kinds/Copy.luau#L72) | Copy:_play | `Sound:Play("great", { at = self.frame.Position })` | great |
| [Copy.luau:81](../systems/tasks/src/client/Kinds/Copy.luau#L81) | Copy:_play | `Sound:Note(this.step, { volume = 0.9 })` |  |
| [Copy.luau:82](../systems/tasks/src/client/Kinds/Copy.luau#L82) | Copy:_play | `Buzz("light")` |  |
| [Copy.luau:146](../systems/tasks/src/client/Kinds/Copy.luau#L146) | Copy:Oops | `Sound:Play("giggle", { at = at, pitch = 0.7 })` | giggle |
| [Copy.luau:147](../systems/tasks/src/client/Kinds/Copy.luau#L147) | Copy:Oops | `Sound:Play("nope", { at = at, volume = 0.6 })` | nope |
| [Copy.luau:153](../systems/tasks/src/client/Kinds/Copy.luau#L153) | Copy:Feast | `Moment("bullseye", at)` | bullseye |
| [Copy.luau:155](../systems/tasks/src/client/Kinds/Copy.luau#L155) | Copy:Feast | `Buzz("medium")` |  |
| [Dash.luau:90](../systems/tasks/src/client/Kinds/Dash.luau#L90) | Dash:Show | `Sound:Play("jump", { at = V(now.x, 4, now.z), pitch = 1.3 })` | jump |
| [Dash.luau:98](../systems/tasks/src/client/Kinds/Dash.luau#L98) | Dash:_falls | `Sound:Play("pop", { at = at, pitch = 0.8 })` | pop |
| [Dash.luau:99](../systems/tasks/src/client/Kinds/Dash.luau#L99) | Dash:_falls | `Sound:Play("pick", { at = at, pitch = 1.4 - self.now.left * 0.12 })` | pick |
| [Dash.luau:101](../systems/tasks/src/client/Kinds/Dash.luau#L101) | Dash:_falls | `Buzz("medium")` |  |
| [Dash.luau:148](../systems/tasks/src/client/Kinds/Dash.luau#L148) | Dash:_things | `Sound:Play("bounce", { at = one.to, pitch = 0.6 })` | bounce |
| [Dash.luau:187](../systems/tasks/src/client/Kinds/Dash.luau#L187) | Dash:Step | `Sound:Play("tap", { at = V(x, ground, z), pitch = 1.5, volume = 0.4 })` | tap |
| [Dash.luau:232](../systems/tasks/src/client/Kinds/Dash.luau#L232) | Dash:Oops | `Sound:Play("giggle", { at = self.at.Position, pitch = 1.3 })` | giggle |
| [Dash.luau:238](../systems/tasks/src/client/Kinds/Dash.luau#L238) | Dash:Feast | `Moment("bullseye", at)` | bullseye |
| [Dash.luau:240](../systems/tasks/src/client/Kinds/Dash.luau#L240) | Dash:Feast | `Buzz("medium")` |  |
| [Herd.luau:64](../systems/tasks/src/client/Kinds/Herd.luau#L64) | Herd:Show | `Sound:Play("bounce", { at = V(now.x, 4, now.z), pitch = 1.5 })` | bounce |
| [Herd.luau:66](../systems/tasks/src/client/Kinds/Herd.luau#L66) | Herd:Show | `Sound:Play("pick", { at = V(now.x, 4, now.z), pitch = 1.4 })` | pick |
| [Herd.luau:144](../systems/tasks/src/client/Kinds/Herd.luau#L144) | Herd:Feast | `Moment("bullseye", at)` | bullseye |
| [Herd.luau:146](../systems/tasks/src/client/Kinds/Herd.luau#L146) | Herd:Feast | `Buzz("medium")` |  |
| [Hole.luau:119](../systems/tasks/src/client/Kinds/Hole.luau#L119) | Hole:_enter | `Sound:Play("pop", { pitch = 0.6 })` | pop |
| [Hole.luau:120](../systems/tasks/src/client/Kinds/Hole.luau#L120) | Hole:_enter | `Buzz("light")` |  |
| [Hole.luau:151](../systems/tasks/src/client/Kinds/Hole.luau#L151) | Hole:_open | `Sound:Play(if room.kind == "mole" then "giggle" else "bounce", { at = at, pitch =...)` | giggle, bounce |
| [Hole.luau:153](../systems/tasks/src/client/Kinds/Hole.luau#L153) | Hole:_open | `Buzz("light")` |  |
| [Hole.luau:263](../systems/tasks/src/client/Kinds/Hole.luau#L263) | Hole:Oops | `Sound:Play("bounce", { at = self.frame.Position, pitch = 0.8 })` | bounce |
| [Hole.luau:273](../systems/tasks/src/client/Kinds/Hole.luau#L273) | Hole:Feast | `Moment("bullseye", at)` | bullseye |
| [Hole.luau:275](../systems/tasks/src/client/Kinds/Hole.luau#L275) | Hole:Feast | `Buzz("medium")` |  |
| [Keyhole.luau:105](../systems/tasks/src/client/Kinds/Keyhole.luau#L105) | Keyhole:_went | `Sound:Play("pick", { at = spot, pitch = 1.2 })` | pick |
| [Keyhole.luau:106](../systems/tasks/src/client/Kinds/Keyhole.luau#L106) | Keyhole:_went | `Buzz("light")` |  |
| [Keyhole.luau:108](../systems/tasks/src/client/Kinds/Keyhole.luau#L108) | Keyhole:_went | `Sound:Play("pop", { at = spot, pitch = 1.3 })` | pop |
| [Keyhole.luau:111](../systems/tasks/src/client/Kinds/Keyhole.luau#L111) | Keyhole:_went | `Sound:Play("cheer", { at = spot })` | cheer |
| [Keyhole.luau:208](../systems/tasks/src/client/Kinds/Keyhole.luau#L208) | Keyhole:Oops | `Sound:Play("pop", { at = door, pitch = 0.6 })` | pop |
| [Keyhole.luau:209](../systems/tasks/src/client/Kinds/Keyhole.luau#L209) | Keyhole:Oops | `Sound:Play("bounce", { at = door })` | bounce |
| [Keyhole.luau:212](../systems/tasks/src/client/Kinds/Keyhole.luau#L212) | Keyhole:Oops | `Buzz("medium")` |  |
| [Keyhole.luau:222](../systems/tasks/src/client/Kinds/Keyhole.luau#L222) | Keyhole:Feast | `Moment("bullseye", at)` | bullseye |
| [Keyhole.luau:224](../systems/tasks/src/client/Kinds/Keyhole.luau#L224) | Keyhole:Feast | `Sound:Play("giggle", { at = at, pitch = 1.5 })` | giggle |
| [Keyhole.luau:225](../systems/tasks/src/client/Kinds/Keyhole.luau#L225) | Keyhole:Feast | `Buzz("medium")` |  |
| [LookOut.luau:169](../systems/tasks/src/client/Kinds/LookOut.luau#L169) | LookOut:_tap | `Sound:Play("pick", { pitch = 0.7, volume = 0.5 })` | pick |
| [LookOut.luau:182](../systems/tasks/src/client/Kinds/LookOut.luau#L182) | LookOut:_find | `Sound:Play("pick", { pitch = 1 + self.found * 0.18 })` | pick |
| [LookOut.luau:183](../systems/tasks/src/client/Kinds/LookOut.luau#L183) | LookOut:_find | `Buzz("light")` |  |
| [LookOut.luau:215](../systems/tasks/src/client/Kinds/LookOut.luau#L215) | LookOut:_name | `Sound:Play("toggle", { pitch = 1.4, volume = 0.5 })` | toggle |
| [LookOut.luau:300](../systems/tasks/src/client/Kinds/LookOut.luau#L300) | LookOut:Oops | `Sound:Play("giggle", { at = self.stand.Position, pitch = 1.5 })` | giggle |
| [LookOut.luau:305](../systems/tasks/src/client/Kinds/LookOut.luau#L305) | LookOut:Feast | `Moment("bullseye", at)` | bullseye |
| [LookOut.luau:306](../systems/tasks/src/client/Kinds/LookOut.luau#L306) | LookOut:Feast | `Buzz("medium")` |  |
| [Race.luau:79](../systems/tasks/src/client/Kinds/Race.luau#L79) | chime | `Sound:Play("pick", { at = at, pitch = 0.9 + 0.12 * n })` | pick |
| [Race.luau:81](../systems/tasks/src/client/Kinds/Race.luau#L81) | chime | `Buzz("light")` |  |
| [Race.luau:126](../systems/tasks/src/client/Kinds/Race.luau#L126) | Race:Step | `Sound:Play("bounce", { at = hoop.at.Position, pitch = 0.7 })` | bounce |
| [Race.luau:147](../systems/tasks/src/client/Kinds/Race.luau#L147) | Race:Feast | `Moment("bullseye", at)` | bullseye |
| [Race.luau:149](../systems/tasks/src/client/Kinds/Race.luau#L149) | Race:Feast | `Buzz("medium")` |  |
| [Scales.luau:102](../systems/tasks/src/client/Kinds/Scales.luau#L102) | Scales:Step | `Sound:Play("toggle", { at = self.frame.Position, pitch = 1.3 })` | toggle |
| [Scales.luau:134](../systems/tasks/src/client/Kinds/Scales.luau#L134) | Scales:Step | `Sound:Play("giggle", { at = self.bird:GetPivot().Position, pitch = 1.6 })` | giggle |
| [Scales.luau:156](../systems/tasks/src/client/Kinds/Scales.luau#L156) | Scales:Feast | `Moment("bullseye", at)` | bullseye |
| [Scales.luau:158](../systems/tasks/src/client/Kinds/Scales.luau#L158) | Scales:Feast | `Buzz("medium")` |  |
| [Trail.luau:98](../systems/tasks/src/client/Kinds/Trail.luau#L98) | Trail:_opened | `Sound:Play("pick", { at = one.at.Position, pitch = 0.8 + n * 0.07 })` | pick |
| [Trail.luau:100](../systems/tasks/src/client/Kinds/Trail.luau#L100) | Trail:_opened | `Buzz("light")` |  |
| [Trail.luau:131](../systems/tasks/src/client/Kinds/Trail.luau#L131) | Trail:Step | `Sound:Play("pop", { at = step.at.Position, pitch = 1.8, volume = 0.3 })` | pop |
| [Trail.luau:153](../systems/tasks/src/client/Kinds/Trail.luau#L153) | Trail:Step | `Sound:Play( "bounce", { at = me, pitch = 0.8 + Big.SIZES[print.size + 1].studs * ...)` | bounce |
| [Trail.luau:164](../systems/tasks/src/client/Kinds/Trail.luau#L164) | Trail:Feast | `Moment("bullseye", at)` | bullseye |
| [Trail.luau:166](../systems/tasks/src/client/Kinds/Trail.luau#L166) | Trail:Feast | `Buzz("medium")` |  |
| [Steam.luau:107](../systems/tasks/src/client/Problems/Steam.luau#L107) | Steam:Step | `Sound:Play("bounce", { at = me, pitch = if size == 0 then 1.6 else 1 })` | bounce |
| [Steam.luau:109](../systems/tasks/src/client/Problems/Steam.luau#L109) | Steam:Step | `Buzz("light")` |  |
| [Steam.luau:113](../systems/tasks/src/client/Problems/Steam.luau#L113) | Steam:Step | `Sound:Play("toggle", { at = frame.Position, pitch = 0.6 })` | toggle |
| [Steam.luau:121](../systems/tasks/src/client/Problems/Steam.luau#L121) | Steam:Feast | `Moment("bullseye", at)` | bullseye |
| [Steam.luau:123](../systems/tasks/src/client/Problems/Steam.luau#L123) | Steam:Feast | `Buzz("medium")` |  |
| [Thing.luau:73](../systems/tasks/src/client/Thing.luau#L73) | Thing:Grow | `Sound:Play( "pop", { at = self.cframe.Position, pitch = if size == 0 then 1.7 els...)` | pop |
| [Tug.luau:85](../systems/tasks/src/client/Tug.luau#L85) | start | `Sound:Voice(friend.line, "asks", { at = body.model.PrimaryPart.Position })` |  |

## together

| where | in | call | sound |
|---|---|---|---|
| [Bubble.luau:53](../systems/together/src/client/Bubble.luau#L53) | Bubble:Ride | `Sound:Play("whoosh", { pitch = 1.3 })` | whoosh |
| [Bubble.luau:54](../systems/together/src/client/Bubble.luau#L54) | Bubble:Ride | `Buzz("light")` |  |
| [Bubble.luau:71](../systems/together/src/client/Bubble.luau#L71) | Bubble:Finish | `Sound:Play("pop")` | pop |
| [Catch.luau:78](../systems/together/src/client/Catch.luau#L78) | Catch:Join | `Sound:Play("bubble")` | bubble |
| [Catch.luau:162](../systems/together/src/client/Catch.luau#L162) | Catch:_fly | `Sound:Play("bounce", { at = self.ball.Position, pitch = 1.2 })` | bounce |
| [Catch.luau:166](../systems/together/src/client/Catch.luau#L166) | Catch:_fly | `Buzz("medium")` |  |
| [Catch.luau:167](../systems/together/src/client/Catch.luau#L167) | Catch:_fly | `Sound:Play("surprised")` | surprised |
| [Catch.luau:180](../systems/together/src/client/Catch.luau#L180) | Catch:Popped | `Sound:Play("pop", { at = at, pitch = 0.7 })` | pop |
| [Catch.luau:181](../systems/together/src/client/Catch.luau#L181) | Catch:Popped | `Sound:Play("cheer", { at = at, volume = if mine then 1 else 0.6 })` | cheer |
| [Circle.luau:124](../systems/together/src/client/Circle.luau#L124) | Circle:Sit | `Sound:Play("bounce", { at = seat.Position, pitch = 1.2 })` | bounce |
| [Circle.luau:184](../systems/together/src/client/Circle.luau#L184) | Circle:_call | `Sound:Play("poof", { at = at.Position, volume = 0.6 })` | poof |
| [Circle.luau:242](../systems/together/src/client/Circle.luau#L242) | Circle:_look | `Sound:Play("heart", { at = self.middle, pitch = 0.9 + 0.1 * count })` | heart |
| [Circle.luau:282](../systems/together/src/client/Circle.luau#L282) | Circle:Step | `Sound:Play("purr", { at = pet.body.place.Position, volume = 0.6 })` | purr |
| [Gather.luau:96](../systems/together/src/client/Gather.luau#L96) | Gather:_leave | `Sound:Play("poof", { at = critter.place.Position })` | poof |
| [Gather.luau:143](../systems/together/src/client/Gather.luau#L143) | Gather:_wait | `Moment( "land." .. weight, entry.spot.Position, { size = math.clamp(critter.h...)` |  |
| [Gather.luau:377](../systems/together/src/client/Gather.luau#L377) | Gather:_puppets | `Moment("land.heavy", row.to, { size = math.clamp(critter.height / 12, 0.5, 2....)` | thud |
| [Gather.luau:389](../systems/together/src/client/Gather.luau#L389) | Gather:_puppets | `Sound:Play("cheer", { at = Spots.PLAZA.Position, delay = 0.1 })` | cheer |
| [Gather.luau:394](../systems/together/src/client/Gather.luau#L394) | Gather:_puppets | `Sound:Play("bang", { at = plank:High().Position })` | bang |
| [Hello.luau:77](../systems/together/src/client/Hello.luau#L77) | Hello:Waved | `Sound:Play("pop", { at = at, pitch = 1.2 })` | pop |
| [Hello.luau:146](../systems/together/src/client/Hello.luau#L146) | Hello:Hand | `Sound:Play("pop", { at = at })` | pop |
| [Hello.luau:241](../systems/together/src/client/Hello.luau#L241) | Hello:Step | `Sound:Play("perfect", { at = middle })` | perfect |
| [Hello.luau:242](../systems/together/src/client/Hello.luau#L242) | Hello:Step | `Sound:Play("wood", { at = middle, pitch = 1.6 })` | wood |
| [Hello.luau:243](../systems/together/src/client/Hello.luau#L243) | Hello:Step | `Buzz("medium")` |  |
| [Names.luau:96](../systems/together/src/client/Names.luau#L96) | Names:Step | `Sound:Play("cheer", { volume = 0.5 })` | cheer |
| [Plaza.luau:129](../systems/together/src/client/Plaza.luau#L129) | Plaza:Step | `Sound:Play("alarm", { at = self.clockAt.Position, pitch = 0.7 })` | alarm |
| [Plaza.luau:147](../systems/together/src/client/Plaza.luau#L147) | Plaza:Step | `Sound:Play("tick", { at = self.clockAt.Position, pitch = if left < 5 then 1.5 els...)` | tick |
| [Plaza.luau:197](../systems/together/src/client/Screens/Plaza.luau#L197) | build | `Band:Go()` |  |
| [Plaza.luau:318](../systems/together/src/client/Screens/Plaza.luau#L318) | build | `Sound:Play("heart")` | heart |
| [Tower.luau:181](../systems/together/src/client/Tower.luau#L181) | Tower:_leave | `Sound:Play("squeak", { at = to, volume = 0.5 })` | squeak |
| [Tower.luau:233](../systems/together/src/client/Tower.luau#L233) | Tower:Take | `Sound:Play("whoosh", { at = self.at.Position, pitch = 1.4, volume = 0.6 })` | whoosh |
| [Tower.luau:287](../systems/together/src/client/Tower.luau#L287) | Tower:Drop | `Sound:Play("pop", { at = mine.critter.place.Position })` | pop |
| [Tower.luau:341](../systems/together/src/client/Tower.luau#L341) | Tower:_land | `Sound:Play("land", { at = at, line = body.row.line, kg = body.row.kg, volume = 0....)` | land |
| [Tower.luau:342](../systems/together/src/client/Tower.luau#L342) | Tower:_land | `Sound:Play("squeak", { at = at, pitch = 0.9 + 0.05 * index })` | squeak |
| [Tower.luau:345](../systems/together/src/client/Tower.luau#L345) | Tower:_land | `Buzz("light")` |  |
| [Tower.luau:361](../systems/together/src/client/Tower.luau#L361) | Tower:_party | `Sound:Play("cheer", { at = top })` | cheer |
| [Tower.luau:362](../systems/together/src/client/Tower.luau#L362) | Tower:_party | `Moment("record", top)` | record |
| [Tower.luau:377](../systems/together/src/client/Tower.luau#L377) | Tower:_crash | `Sound:Play("giggle", { at = top })` | giggle |
| [Tower.luau:378](../systems/together/src/client/Tower.luau#L378) | Tower:_crash | `Sound:Play("bounce", { at = top })` | bounce |
| [Visit.luau:117](../systems/together/src/client/Visit.luau#L117) | Visit:Stick | `Sound:Play("sticker", { at = at })` | sticker |
| [Visit.luau:119](../systems/together/src/client/Visit.luau#L119) | Visit:Stick | `Buzz("light")` |  |
| [Visit.luau:209](../systems/together/src/client/Visit.luau#L209) | Visit:_send | `Sound:Play("poof", { at = critter.place.Position })` | poof |
| [Visit.luau:308](../systems/together/src/client/Visit.luau#L308) | Visit:Step | `Moment( if critter.height > 14 then "land.giant" else "land.heavy", entry.spo...)` | thud, step.giant |
| [Wall.luau:178](../systems/together/src/client/Wall.luau#L178) | Wall.new | `Sound:Play("sticker", { at = spot })` | sticker |
| [Weekly.luau:77](../systems/together/src/client/Weekly.luau#L77) | Weekly:_crouch | `Sound:Play("bend", { at = self.plaza:Top().Position, pitch = 1.2 })` | bend |
| [Weekly.luau:78](../systems/together/src/client/Weekly.luau#L78) | Weekly:_crouch | `Band:Hush({ roll = 0.4 })` |  |
| [Weekly.luau:98](../systems/together/src/client/Weekly.luau#L98) | Weekly:_crouch | `Band:Resume()` |  |
| [Weekly.luau:99](../systems/together/src/client/Weekly.luau#L99) | Weekly:_crouch | `Band:Energy(0.1)` |  |
| [Weekly.luau:147](../systems/together/src/client/Weekly.luau#L147) | Weekly:_throw | `Moment("bang", top.Position, { size = 0.9 })` | bang, launch |
| [Weekly.luau:267](../systems/together/src/client/Weekly.luau#L267) | Weekly:Done | `Moment("record", self.world.feet())` | record |
| [init.luau:240](../systems/together/src/client/init.luau#L240) | news | `Sound:Play("cheer", { volume = if mine then 1 else 0.6 })` | cheer |
| [init.luau:243](../systems/together/src/client/init.luau#L243) | news | `Moment("record", world.feet())` | record |
| [init.luau:267](../systems/together/src/client/init.luau#L267) | news | `Sound:Play("heart")` | heart |

## toys

| where | in | call | sound |
|---|---|---|---|
| [Basket.luau:83](../systems/toys/src/client/Screens/Basket.luau#L83) | recipe | `Sound:Play("toggle")` | toggle |
| [Basket.luau:84](../systems/toys/src/client/Screens/Basket.luau#L84) | recipe | `Buzz("light")` |  |
| [Basket.luau:99](../systems/toys/src/client/Screens/Basket.luau#L99) | recipe | `Sound:Play("unlock", { pitch = 1.1 })` | unlock |
| [Ball.luau:39](../systems/toys/src/client/World/Ball.luau#L39) | play | `Sound:Play(name, { at = world(self, at), pitch = pitch, volume = volume })` |  |
| [Ball.luau:100](../systems/toys/src/client/World/Ball.luau#L100) | Ball:Throw | `Sound:Play("whoosh", { pitch = 1.3, volume = 0.7 })` | whoosh |
| [Ball.luau:101](../systems/toys/src/client/World/Ball.luau#L101) | Ball:Throw | `Buzz("light")` |  |
| [Ball.luau:256](../systems/toys/src/client/World/Ball.luau#L256) | Ball:_take | `Sound:Note(self.count)` |  |
| [Ball.luau:257](../systems/toys/src/client/World/Ball.luau#L257) | Ball:_take | `Buzz("light")` |  |
| [Crew.luau:221](../systems/toys/src/client/World/Crew.luau#L221) | Member:Say | `Sound:Voice(self.line, voice, { at = self.body.place.Position, kg = self.body.kg, ...)` |  |
| [Hand.luau:252](../systems/toys/src/client/World/Hand.luau#L252) | Hand:Open | `Sound:Play("pick")` | pick |
| [Hand.luau:357](../systems/toys/src/client/World/Hand.luau#L357) | Hand:Step | `Sound:Play("pop", { pitch = 1.2, volume = 0.5 })` | pop |
| [Lure.luau:77](../systems/toys/src/client/World/Lure.luau#L77) | Lure:_pounce | `Sound:Play("squeak", { at = self.hand.plot * self.at, pitch = 1.3 })` | squeak |
| [Lure.luau:78](../systems/toys/src/client/World/Lure.luau#L78) | Lure:_pounce | `Sound:Note(self.count)` |  |
| [Lure.luau:79](../systems/toys/src/client/World/Lure.luau#L79) | Lure:_pounce | `Buzz("medium")` |  |
| [Meal.luau:56](../systems/toys/src/client/World/Meal.luau#L56) | Meal:_drag | `Sound:Play("tick", { pitch = 1.4, volume = 0.5 })` | tick |
| [Meal.luau:183](../systems/toys/src/client/World/Meal.luau#L183) | Meal:_eat | `Sound:Play("eat", { at = mouth, line = member.line, kg = body.kg })` | eat |
| [Meal.luau:210](../systems/toys/src/client/World/Meal.luau#L210) | Meal:_happy | `Buzz("medium")` |  |
| [Meal.luau:222](../systems/toys/src/client/World/Meal.luau#L222) | Meal:_happy | `Sound:Play("unlock")` | unlock |
| [Meal.luau:245](../systems/toys/src/client/World/Meal.luau#L245) | Meal:_refuse | `Sound:Play("splat", { at = body.place.Position, pitch = 1.4 })` | splat |
| [Meal.luau:258](../systems/toys/src/client/World/Meal.luau#L258) | Meal:_refuse | `Sound:Play("bump", { at = self.hand.plot * lies })` | bump |
| [Stand.luau:81](../systems/toys/src/client/World/Stand.luau#L81) | new | `Sound:Play("page")` | page |

## wild

| where | in | call | sound |
|---|---|---|---|
| [Body.luau:115](../systems/wild/src/client/Body.luau#L115) | Body:_do | `:Own(name)` |  |
| [Bowl.luau:122](../systems/wild/src/client/Bowl.luau#L122) | Bowl.start | `Sound:Play("pop", { volume = 0.5 })` | pop |

## work

| where | in | call | sound |
|---|---|---|---|
| [Crew.luau:160](../systems/work/src/client/Crew.luau#L160) | Crew:_fly | `Sound:Play("pick", { pitch = 1 + 0.04 * (#self.flying % 8), volume = 0.5 })` | pick |
| [init.luau:131](../systems/work/src/client/init.luau#L131) | Work:Show | `Buzz("medium")` |  |
| [init.luau:138](../systems/work/src/client/init.luau#L138) | Work:Show | `Sound:Play("proud", { at = piece.At.Position })` | proud |
| [init.luau:216](../systems/work/src/client/init.luau#L216) | fetch | `Buzz("light")` |  |
| [Places.luau:70](../systems/work/src/shared/Places.luau#L70) | nod | `:Sound("pop", 1.1, 0.6)` | pop |
| [Places.luau:83](../systems/work/src/shared/Places.luau#L83) | nod | `:Sound("whoosh", 1, 0.6)` | whoosh |
| [Places.luau:103](../systems/work/src/shared/Places.luau#L103) | nod | `:Sound("whoosh", 1.3, 0.6)` | whoosh |
| [Places.luau:129](../systems/work/src/shared/Places.luau#L129) | nod | `:Sound("gulp", 1, 0.7)` | gulp |
| [Places.luau:141](../systems/work/src/shared/Places.luau#L141) | nod | `:Sound("pop", 0.9, 0.7)` | pop |
| [Places.luau:160](../systems/work/src/shared/Places.luau#L160) | nod | `:Sound("whoosh", 0.7, 0.6)` | whoosh |
| [Places.luau:162](../systems/work/src/shared/Places.luau#L162) | nod | `:Sound("bell", 1.3, 0.5)` | bell |
| [Places.luau:185](../systems/work/src/shared/Places.luau#L185) | nod | `:Sound("land", 0.8, 0.8)` | land |
| [Places.luau:214](../systems/work/src/shared/Places.luau#L214) | nod | `:Sound("splash", 1.1, 0.5)` | splash |
| [Places.luau:231](../systems/work/src/shared/Places.luau#L231) | nod | `:Sound("splash", 1.4, 0.4)` | splash |
| [Places.luau:244](../systems/work/src/shared/Places.luau#L244) | nod | `:Sound("charge", 1.2, 0.4)` | charge |
| [Places.luau:259](../systems/work/src/shared/Places.luau#L259) | nod | `:Sound("pop", 0.8, 0.6)` | pop |
| [Places.luau:261](../systems/work/src/shared/Places.luau#L261) | nod | `:Sound("pop", 0.8, 0.6)` | pop |
| [Places.luau:278](../systems/work/src/shared/Places.luau#L278) | nod | `:Sound("horn", 1.2 - 0.12 * size, 0.6)` | horn |

## world_academy

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:107](../systems/world_academy/src/client/Moments.luau#L107) | stage | `Sound:Play("whoosh", { at = data.top.Position, volume = 0.9 })` | whoosh |
| [Moments.luau:170](../systems/world_academy/src/client/Moments.luau#L170) | stage | `Sound:Play("purr", { at = data.home.Position, volume = 0.6 })` | purr |
| [Moments.luau:174](../systems/world_academy/src/client/Moments.luau#L174) | stage | `Sound:Play("pop", { at = data.home.Position, volume = 0.9 })` | pop |
| [Moments.luau:273](../systems/world_academy/src/client/Moments.luau#L273) | stage | `Sound:Play("rocket", { at = here.Position, volume = 0.5 })` | rocket |
| [Moments.luau:277](../systems/world_academy/src/client/Moments.luau#L277) | stage | `Sound:Play("pop", { at = data.home.Position, volume = 0.9 })` | pop |
| [Moments.luau:278](../systems/world_academy/src/client/Moments.luau#L278) | stage | `Sound:Play("clunk", { at = data.home.Position, volume = 0.7 })` | clunk |
| [Moments.luau:369](../systems/world_academy/src/client/Moments.luau#L369) | stage | `Sound:Play("purr", { at = here.Position, volume = 0.6 })` | purr |

## world_castle

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:98](../systems/world_castle/src/client/Moments.luau#L98) | stage | `Sound:Note(index, { volume = 0.5, grid = 0.25 })` |  |
| [Moments.luau:99](../systems/world_castle/src/client/Moments.luau#L99) | stage | `Sound:Play("clunk", { at = at.cframe.Position, volume = 0.45 })` | clunk |
| [Moments.luau:151](../systems/world_castle/src/client/Moments.luau#L151) | stage | `Sound:Play("thunder", { at = at.data.spot, volume = 0.7 })` | thunder |
| [Moments.luau:225](../systems/world_castle/src/client/Moments.luau#L225) | stage | `Sound:Play("rocket", { at = at.data.spot, volume = 0.6 })` | rocket |
| [Moments.luau:229](../systems/world_castle/src/client/Moments.luau#L229) | stage | `Sound:Play("cheer", { at = at.data.wall.Position, volume = 0.7 })` | cheer |
| [Moments.luau:316](../systems/world_castle/src/client/Moments.luau#L316) | stage | `Sound:Play("whoosh", { at = body.Position, volume = 0.7 })` | whoosh |

## world_clay

| where | in | call | sound |
|---|---|---|---|
| [Lens.luau:33](../systems/world_clay/src/client/Lens.luau#L33) | Lens.Start | `Sound:Play("splat")` | splat |
| [Moments.luau:46](../systems/world_clay/src/client/Moments.luau#L46) | noise | `Sound:Play(name)` |  |
| [Wheel.luau:121](../systems/world_clay/src/client/Wheel.luau#L121) | Wheel.Burst | `Sound:Play("splat", { at = cframe.Position })` | splat |

## world_comic

| where | in | call | sound |
|---|---|---|---|
| [Comet.luau:21](../systems/world_comic/src/client/Comet.luau#L21) | Comet.Build | `:Own(function() data.comet = nil end)` |  |
| [Moments.luau:91](../systems/world_comic/src/client/Moments.luau#L91) | along | `Sound:Play("page", { at = page.cframe.Position, volume = 0.9 })` | page |
| [Moments.luau:180](../systems/world_comic/src/client/Moments.luau#L180) | line | `Sound:Note(4, { volume = 0.5, grid = 0.25 })` |  |
| [Moments.luau:239](../systems/world_comic/src/client/Moments.luau#L239) | line | `Sound:Play("page", { at = at.cframe.Position, volume = 1 })` | page |
| [Moments.luau:312](../systems/world_comic/src/client/Moments.luau#L312) | line | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.7 })` | cheer |
| [Moments.luau:348](../systems/world_comic/src/client/Moments.luau#L348) | lid | `Sound:Play("page", { at = at.data.spot, volume = 1 })` | page |
| [Pages.luau:127](../systems/world_comic/src/client/Pages.luau#L127) | Pages.Lid | `:Own(function() if place.Data.lidPage == page then place.Data.lidPage = nil...)` |  |

## world_deep

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:109](../systems/world_deep/src/client/Moments.luau#L109) | move | `Sound:Play("whoosh", { at = here.Position, volume = 0.8 })` | whoosh |
| [Moments.luau:113](../systems/world_deep/src/client/Moments.luau#L113) | move | `Sound:Play("bounce", { at = here.Position, volume = 0.8 })` | bounce |
| [Moments.luau:166](../systems/world_deep/src/client/Moments.luau#L166) | move | `Sound:Play("heart", { at = data.home.Position, volume = 0.6 })` | heart |
| [Moments.luau:170](../systems/world_deep/src/client/Moments.luau#L170) | move | `Sound:Play("squeak", { at = data.home.Position, volume = 1 })` | squeak |
| [Moments.luau:237](../systems/world_deep/src/client/Moments.luau#L237) | move | `Sound:Play("toggle", { at = data.home.Position, volume = 0.9 })` | toggle |
| [Moments.luau:246](../systems/world_deep/src/client/Moments.luau#L246) | move | `Sound:Note(index // 3 + 1, { volume = 0.45 })` |  |
| [Moments.luau:314](../systems/world_deep/src/client/Moments.luau#L314) | move | `Sound:Play("fanfare", { at = here.Position, volume = 0.5 })` | fanfare |

## world_film

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:96](../systems/world_film/src/client/Moments.luau#L96) | room | `Sound:Play("fall", { at = at.cframe.Position, volume = 0.7 })` | fall |
| [Moments.luau:101](../systems/world_film/src/client/Moments.luau#L101) | room | `Sound:Note(step, { volume = 0.9, grid = 0.25 })` |  |
| [Moments.luau:103](../systems/world_film/src/client/Moments.luau#L103) | room | `Sound:Play("wood", { at = at.cframe.Position })` | wood |
| [Moments.luau:149](../systems/world_film/src/client/Moments.luau#L149) | room | `Sound:Play("wood", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })` | wood |
| [Moments.luau:213](../systems/world_film/src/client/Moments.luau#L213) | room | `Sound:Play("breath", { at = at.cframe.Position, volume = 0.8, pitch = 1.4 })` | breath |
| [Moments.luau:252](../systems/world_film/src/client/Moments.luau#L252) | room | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.5 + 0.2 * index })` | cheer |
| [Moments.luau:294](../systems/world_film/src/client/Moments.luau#L294) | room | `Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.9 })` | whoosh |
| [Moments.luau:345](../systems/world_film/src/client/Moments.luau#L345) | room | `Sound:Play("toggle", { at = at.data.home.Position })` | toggle |
| [Place.luau:247](../systems/world_film/src/client/Place.luau#L247) | step | `:Own(function() if data.air then data.air:Release(0.25) data.air = nil end ...)` |  |
| [Place.luau:269](../systems/world_film/src/client/Place.luau#L269) | step | `Sound:Play("rip", { volume = 0.9 })` | rip |
| [Reel.luau:164](../systems/world_film/src/client/Reel.luau#L164) | Reel.Step | `Sound:Play( "toggle", { at = V(eye.X, place.Floor, eye.Z), pitch = 0.7 + 0.2 * (3...)` | toggle |

## world_fluff

| where | in | call | sound |
|---|---|---|---|
| [Cat.luau:202](../systems/world_fluff/src/client/Cat.luau#L202) | Cat.Lift | `Sound:Play("purr")` | purr |
| [Moments.luau:124](../systems/world_fluff/src/client/Moments.luau#L124) | idle | `Sound:Play("thud", { at = at.cframe.Position, volume = 0.5, pitch = 1.3 })` | thud |
| [Moments.luau:157](../systems/world_fluff/src/client/Moments.luau#L157) | idle | `Sound:Note(index * 2 - 2, { volume = 0.9, grid = 0.25 })` |  |
| [Moments.luau:158](../systems/world_fluff/src/client/Moments.luau#L158) | idle | `Sound:Play("bounce", { at = at.cframe.Position, volume = 0.5 })` | bounce |
| [Moments.luau:173](../systems/world_fluff/src/client/Moments.luau#L173) | idle | `Sound:Note(7, { volume = 1, grid = 0.25 })` |  |
| [Moments.luau:208](../systems/world_fluff/src/client/Moments.luau#L208) | idle | `Sound:Play("breath", { at = at.data.home.Position, volume = 1, pitch = 0.6 })` | breath |
| [Moments.luau:214](../systems/world_fluff/src/client/Moments.luau#L214) | idle | `Sound:Play("sneeze", { at = at.data.home.Position, volume = 1.3, pitch = 0.55 })` | sneeze |
| [Moments.luau:219](../systems/world_fluff/src/client/Moments.luau#L219) | idle | `Buzz("heavy")` |  |
| [Moments.luau:278](../systems/world_fluff/src/client/Moments.luau#L278) | idle | `Sound:Play("purr", { at = at.cframe.Position, volume = 1 })` | purr |
| [Moments.luau:282](../systems/world_fluff/src/client/Moments.luau#L282) | idle | `Sound:Play("squeak", { at = at.cframe.Position, volume = 0.7 })` | squeak |
| [Moments.luau:324](../systems/world_fluff/src/client/Moments.luau#L324) | idle | `Sound:Play("rustle", { at = at.cframe.Position, volume = 1 })` | rustle |
| [Moments.luau:328](../systems/world_fluff/src/client/Moments.luau#L328) | idle | `Sound:Note(step, { volume = 0.5, grid = 0.25 })` |  |
| [Moments.luau:372](../systems/world_fluff/src/client/Moments.luau#L372) | idle | `Sound:Note(({ 7, 4, 2, 4, 5, 2, 1, 0 })[index], { volume = 0.7, grid = 0.25 })` |  |
| [Place.luau:61](../systems/world_fluff/src/client/Place.luau#L61) | tower | `Sound:Play("sneeze", { at = nose.Position, volume = 0.6, pitch = 0.8 })` | sneeze |
| [Place.luau:169](../systems/world_fluff/src/client/Place.luau#L169) | step | `:Own(function() if data.air then data.air:Release(0.3) data.air = nil end d...)` |  |
| [Place.luau:182](../systems/world_fluff/src/client/Place.luau#L182) | step | `Sound:Play("sneeze", { volume = 0.9 })` | sneeze |
| [Place.luau:186](../systems/world_fluff/src/client/Place.luau#L186) | step | `Sound:Play("sneeze", { at = camera * CFrame.new((index - 2) * 60, 0, -60), volume...)` | sneeze |

## world_foil

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:65](../systems/world_foil/src/client/Moments.luau#L65) | near | `place:Say(at, since, -1.3, "creak", { pitch = 0.8 })` | creak |
| [Moments.luau:116](../systems/world_foil/src/client/Moments.luau#L116) | near | `Sound:Play("whoosh", { at = mouth.Position, pitch = 0.7, volume = 0.7 })` | whoosh |
| [Moments.luau:184](../systems/world_foil/src/client/Moments.luau#L184) | helix | `place:Say(at, since, -2.4, "chuff")` | chuff |
| [Moments.luau:186](../systems/world_foil/src/client/Moments.luau#L186) | helix | `place:Say(at, since, (REACH - 65) / data.speed, "cheer", { at = data.rail(REACH ...)` | cheer |
| [Moments.luau:250](../systems/world_foil/src/client/Moments.luau#L250) | helix | `place:Say(at, since, -1.4, "proud", { at = diva.Position, pitch = 0.7 })` | proud |
| [Moments.luau:251](../systems/world_foil/src/client/Moments.luau#L251) | helix | `place:Say(at, since, 0.2, "proud", { at = diva.Position, pitch = 1.05 })` | proud |
| [Moments.luau:296](../systems/world_foil/src/client/Moments.luau#L296) | helix | `place:Say(at, since, -1.2, "shatter", { volume = 0.6 })` | shatter |
| [Moments.luau:365](../systems/world_foil/src/client/Moments.luau#L365) | helix | `place:Say(at, since, claw.s / data.speed + 0.12, "clank", { at = tip })` | clank |
| [Place.luau:84](../systems/world_foil/src/client/Place.luau#L84) | near | `:Own(function() if here == place then here = nil end end)` |  |
| [Place.luau:158](../systems/world_foil/src/client/Place.luau#L158) | strike | `Sound:Play("bell", { at = V(0, place.Floor + BELL, 0), pitch = 0.6, volume = 0.9 ...)` | bell |
| [Place.luau:195](../systems/world_foil/src/client/Place.luau#L195) | flee | `Sound:Play( "squeak", { at = one.home.Position, pitch = 0.9 + one.seed % 0.5, vol...)` | squeak |

## world_halls

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:80](../systems/world_halls/src/client/Moments.luau#L80) | shout | `Sound:Note(index - 1, { volume = 0.55, grid = 0.25 })` |  |
| [Moments.luau:81](../systems/world_halls/src/client/Moments.luau#L81) | shout | `Sound:Play("creak", { at = one.frame.Position, volume = 0.35 })` | creak |
| [Moments.luau:141](../systems/world_halls/src/client/Moments.luau#L141) | cast | `Sound:Play("thud", { at = at.cframe.Position, volume = 0.7 })` | thud |
| [Moments.luau:188](../systems/world_halls/src/client/Moments.luau#L188) | cast | `Sound:Play("squeak", { at = at.data.wall.Position, volume = 0.9 })` | squeak |
| [Moments.luau:237](../systems/world_halls/src/client/Moments.luau#L237) | cast | `Sound:Play("heart", { at = at.cframe.Position, volume = 0.8 })` | heart |
| [Moments.luau:240](../systems/world_halls/src/client/Moments.luau#L240) | cast | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })` | cheer |

## world_jelly

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:26](../systems/world_jelly/src/client/Moments.luau#L26) | note | `Sound:Note(step, { volume = volume, grid = 0.25 })` |  |
| [Moments.luau:52](../systems/world_jelly/src/client/Moments.luau#L52) | note | `Sound:Play("wobble", { at = at.cframe.Position })` | wobble |
| [Moments.luau:192](../systems/world_jelly/src/client/Moments.luau#L192) | note | `Sound:Play("wobble", { volume = 0.9 })` | wobble |
| [Moments.luau:202](../systems/world_jelly/src/client/Moments.luau#L202) | note | `Sound:Play("splash")` | splash |
| [Moments.luau:234](../systems/world_jelly/src/client/Moments.luau#L234) | note | `Sound:Play("wobble", { at = d.home.Position })` | wobble |
| [More.luau:72](../systems/world_jelly/src/client/More.luau#L72) | beside | `Sound:Play("bounce", { at = d.board.Position })` | bounce |
| [More.luau:75](../systems/world_jelly/src/client/More.luau#L75) | beside | `Sound:Play("whoosh", { at = at.cframe.Position })` | whoosh |
| [More.luau:81](../systems/world_jelly/src/client/More.luau#L81) | beside | `Sound:Play("splash", { volume = 0.8 })` | splash |
| [More.luau:152](../systems/world_jelly/src/client/More.luau#L152) | beside | `Sound:Note(TUNE[whole % count + 1], { volume = 0.6, grid = 0.25 })` |  |
| [More.luau:156](../systems/world_jelly/src/client/More.luau#L156) | beside | `Sound:Play("wobble", { at = at.cframe.Position })` | wobble |
| [More.luau:205](../systems/world_jelly/src/client/More.luau#L205) | beside | `Sound:Play("cheer", { at = at.cframe.Position })` | cheer |
| [Place.luau:200](../systems/world_jelly/src/client/Place.luau#L200) | far | `Sound:Note(step, { volume = 0.3 })` |  |

## world_kaiju

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:145](../systems/world_kaiju/src/client/Moments.luau#L145) | speed | `Sound:Play("pop", { at = one.home.Position, volume = 0.7, pitch = 0.8 * 2 ^ (inde...)` | pop |
| [Moments.luau:214](../systems/world_kaiju/src/client/Moments.luau#L214) | closer | `Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.7, pitch = 0.6 })` | whoosh |
| [Moments.luau:220](../systems/world_kaiju/src/client/Moments.luau#L220) | closer | `Band:Hit("tom", { pitch = 0.5, gain = 1.3 })` |  |
| [Moments.luau:221](../systems/world_kaiju/src/client/Moments.luau#L221) | closer | `Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })` | thud |
| [Moments.luau:362](../systems/world_kaiju/src/client/Moments.luau#L362) | closer | `:Own(function() made:Destroy() end)` |  |
| [Moments.luau:402](../systems/world_kaiju/src/client/Moments.luau#L402) | closer | `Band:Hit("tom", { pitch = 0.4, gain = 1.4 })` |  |
| [Moments.luau:403](../systems/world_kaiju/src/client/Moments.luau#L403) | closer | `Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.5 })` | thud |
| [Moments.luau:517](../systems/world_kaiju/src/client/Moments.luau#L517) | closer | `Sound:Play("bell", { at = at.cframe.Position, volume = 0.8, pitch = 0.8 })` | bell |
| [Place.luau:286](../systems/world_kaiju/src/client/Place.luau#L286) | weather | `:Own(function() weather(place, false) data.owned = nil end)` |  |

## world_meadow

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:110](../systems/world_meadow/src/client/Moments.luau#L110) | stage | `Sound:Note(index * 2 - 1, { volume = 0.5 })` |  |
| [Moments.luau:111](../systems/world_meadow/src/client/Moments.luau#L111) | stage | `Sound:Play("thud", { at = here.Position, volume = 0.5 })` | thud |
| [Moments.luau:169](../systems/world_meadow/src/client/Moments.luau#L169) | stage | `Sound:Play("creak", { at = data.home.Position, volume = 0.6 })` | creak |
| [Moments.luau:173](../systems/world_meadow/src/client/Moments.luau#L173) | stage | `Sound:Play("pop", { at = data.home.Position, volume = 0.9 })` | pop |
| [Moments.luau:251](../systems/world_meadow/src/client/Moments.luau#L251) | stage | `Sound:Play("whoosh", { at = here.Position, volume = 0.6 })` | whoosh |
| [Moments.luau:252](../systems/world_meadow/src/client/Moments.luau#L252) | stage | `Sound:Play("cheer", { at = here.Position, volume = 0.6 })` | cheer |
| [Moments.luau:315](../systems/world_meadow/src/client/Moments.luau#L315) | stage | `Sound:Play("whoosh", { at = here.Position, volume = 0.6 })` | whoosh |

## world_mecha

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:101](../systems/world_mecha/src/client/Moments.luau#L101) | stage | `Sound:Note(index + 1, { volume = 0.5 })` |  |
| [Moments.luau:161](../systems/world_mecha/src/client/Moments.luau#L161) | stage | `Sound:Play("rocket", { at = here.Position, volume = 0.6 })` | rocket |
| [Moments.luau:173](../systems/world_mecha/src/client/Moments.luau#L173) | stage | `Sound:Play("pop", { at = spot(1, since), volume = 0.8 })` | pop |
| [Moments.luau:174](../systems/world_mecha/src/client/Moments.luau#L174) | stage | `Sound:Play("cheer", { at = spot(1, since), volume = 0.6 })` | cheer |
| [Moments.luau:293](../systems/world_mecha/src/client/Moments.luau#L293) | stage | `Sound:Play("fanfare", { at = spot.Position, volume = 0.6 })` | fanfare |
| [Moments.luau:299](../systems/world_mecha/src/client/Moments.luau#L299) | stage | `Sound:Play("thud", { at = at.data.goal, volume = 0.8 })` | thud |

## world_moon

| where | in | call | sound |
|---|---|---|---|
| [Biscuit.luau:176](../systems/world_moon/src/client/Biscuit.luau#L176) | Biscuit.Step | `Sound:Play( "surprised", { at = V(eye.X, place.Floor, eye.Z), volume = 0.9, pitch...)` | surprised |
| [Biscuit.luau:195](../systems/world_moon/src/client/Biscuit.luau#L195) | Biscuit.Step | `Sound:Play("surprised", { at = V(0, place.Floor, 0), volume = 1, pitch = 0.5 })` | surprised |
| [Flag.luau:74](../systems/world_moon/src/client/Flag.luau#L74) | Flag.Raise | `:Own(function() gui:Destroy() board:Destroy() end)` |  |
| [Moments.luau:29](../systems/world_moon/src/client/Moments.luau#L29) | outside | `place:Say(at, since, -1.7, "moo")` | moo |
| [Moments.luau:83](../systems/world_moon/src/client/Moments.luau#L83) | outside | `place:Say(at, since, -2.1, "ding")` | ding |
| [Moments.luau:84](../systems/world_moon/src/client/Moments.luau#L84) | outside | `place:Say(at, since, -0.3, "sizzle")` | sizzle |
| [Moments.luau:124](../systems/world_moon/src/client/Moments.luau#L124) | outside | `place:Say(at, since, -1.8, "creak", { pitch = 0.8 })` | creak |
| [Moments.luau:125](../systems/world_moon/src/client/Moments.luau#L125) | outside | `place:Say(at, since, -0.7, "surprised", { pitch = 0.8 })` | surprised |
| [Moments.luau:180](../systems/world_moon/src/client/Moments.luau#L180) | outside | `place:Say(at, since, moon.wakes, "ding", { pitch = 0.8 + 0.12 * index, volume = ...)` | ding |
| [Weather.luau:68](../systems/world_moon/src/client/Weather.luau#L68) | Weather:_flash | `Sound:Play("thunder", { volume = 0.35, pitch = 0.85 + self.turn * 0.17 % 0.3 })` | thunder |

## world_neon

| where | in | call | sound |
|---|---|---|---|
| [Idol.luau:59](../systems/world_neon/src/client/Idol.luau#L59) | Idol.Build | `:Own(function() data.idol = nil end)` |  |
| [Idol.luau:153](../systems/world_neon/src/client/Idol.luau#L153) | Idol.Step | `Sound:Note(step % 8, { volume = 0.7, grid = 0.25 })` |  |
| [Moments.luau:80](../systems/world_neon/src/client/Moments.luau#L80) | title | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.7 })` | cheer |
| [Moments.luau:134](../systems/world_neon/src/client/Moments.luau#L134) | title | `Sound:Note(index, { volume = 0.6, grid = 0.25 })` |  |
| [Moments.luau:190](../systems/world_neon/src/client/Moments.luau#L190) | title | `Sound:Play("rocket", { at = at.cframe.Position, volume = 0.5 })` | rocket |
| [Moments.luau:247](../systems/world_neon/src/client/Moments.luau#L247) | heart | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })` | cheer |
| [Moments.luau:253](../systems/world_neon/src/client/Moments.luau#L253) | heart | `Sound:Play("heart", { at = at.cframe.Position, volume = 0.7 })` | heart |
| [Moments.luau:299](../systems/world_neon/src/client/Moments.luau#L299) | roof | `Sound:Play("rocket", { at = at.cframe.Position, volume = 0.35 })` | rocket |
| [Place.luau:154](../systems/world_neon/src/client/Place.luau#L154) | step | `Sound:Note(answer.step, { volume = 0.35, grid = 0.5 })` |  |
| [Roof.luau:54](../systems/world_neon/src/client/Roof.luau#L54) | Roof.Build | `:Own(function() if place.Data.roof == roof then place.Data.roof = nil end e...)` |  |

## world_painted

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:97](../systems/world_painted/src/client/Moments.luau#L97) | near | `Sound:Play("whoosh", { at = tip, pitch = 0.8 + index * 0.06, volume = 0.7 })` | whoosh |
| [Moments.luau:171](../systems/world_painted/src/client/Moments.luau#L171) | near | `:Own(function() if data.dusk then data.dusk:Release(0.35) data.dusk = nil e...)` |  |
| [Moments.luau:203](../systems/world_painted/src/client/Moments.luau#L203) | near | `Sound:Play("bell", { at = data.frame.Position, pitch = 1.5, volume = 0.7 })` | bell |
| [Moments.luau:208](../systems/world_painted/src/client/Moments.luau#L208) | near | `Sound:Play("purr", { at = data.frame.Position, volume = 0.8 })` | purr |
| [Moments.luau:270](../systems/world_painted/src/client/Moments.luau#L270) | near | `Sound:Play("rip", { at = at.cframe.Position, volume = 1 })` | rip |
| [Moments.luau:271](../systems/world_painted/src/client/Moments.luau#L271) | near | `Sound:Play("bell", { at = at.cframe.Position, pitch = 1.3, volume = 0.5 })` | bell |
| [Moments.luau:393](../systems/world_painted/src/client/Moments.luau#L393) | near | `Sound:Play("rustle", { at = data.joint, pitch = 0.8, volume = 1 })` | rustle |
| [Moments.luau:394](../systems/world_painted/src/client/Moments.luau#L394) | near | `Sound:Play("bell", { at = data.joint, pitch = 0.9, volume = 0.5 })` | bell |
| [Moments.luau:441](../systems/world_painted/src/client/Moments.luau#L441) | near | `Sound:Play("splash", { at = at.cframe.Position, pitch = 0.6, volume = 1 })` | splash |
| [Place.luau:179](../systems/world_painted/src/client/Place.luau#L179) | air | `:Own(function() local data = place.Data if data.ink then data.ink:Release(0...)` |  |
| [Place.luau:243](../systems/world_painted/src/client/Place.luau#L243) | Pack.Bump | `Sound:Play("splat", { pitch = 0.6, volume = 0.9 })` | splat |
| [Season.luau:130](../systems/world_painted/src/client/Season.luau#L130) | Season.Step | `Sound:Play( "splat", { at = at, pitch = ({ 0.8, 0.9, 1, 1.2, 1.35 })[data.note], ...)` | splat |

## world_pirate

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:113](../systems/world_pirate/src/client/Moments.luau#L113) | stage | `Sound:Play("thud", { at = data.ships[1].Position, volume = 0.7 })` | thud |
| [Moments.luau:114](../systems/world_pirate/src/client/Moments.luau#L114) | stage | `Sound:Play("pop", { at = data.ships[-1].Position, volume = 0.7 })` | pop |
| [Moments.luau:196](../systems/world_pirate/src/client/Moments.luau#L196) | stage | `Sound:Play("splash", { at = at.cframe.Position, volume = 0.8 })` | splash |
| [Moments.luau:282](../systems/world_pirate/src/client/Moments.luau#L282) | stage | `Sound:Play("creak", { at = spot, volume = 0.7 })` | creak |
| [Moments.luau:286](../systems/world_pirate/src/client/Moments.luau#L286) | stage | `Sound:Play("squeak", { at = spot, volume = 0.8 })` | squeak |
| [Moments.luau:287](../systems/world_pirate/src/client/Moments.luau#L287) | stage | `Sound:Play("heart", { at = spot, volume = 0.7 })` | heart |
| [Moments.luau:333](../systems/world_pirate/src/client/Moments.luau#L333) | stage | `Sound:Play("whoosh", { at = here.Position, volume = 0.6 })` | whoosh |

## world_pixel

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:113](../systems/world_pixel/src/client/Moments.luau#L113) | square | `Sound:Play("squeak", { at = here.Position, volume = 0.7 })` | squeak |
| [Moments.luau:114](../systems/world_pixel/src/client/Moments.luau#L114) | square | `Sound:Play("toggle", { at = here.Position, volume = 0.6 })` | toggle |
| [Moments.luau:186](../systems/world_pixel/src/client/Moments.luau#L186) | square | `Sound:Play("thud", { at = data.home.Position, volume = 0.8 })` | thud |
| [Moments.luau:190](../systems/world_pixel/src/client/Moments.luau#L190) | square | `Sound:Play("cheer", { at = data.home.Position, volume = 0.7 })` | cheer |
| [Moments.luau:191](../systems/world_pixel/src/client/Moments.luau#L191) | square | `Sound:Play("heart", { at = data.home.Position, volume = 0.7 })` | heart |
| [Moments.luau:329](../systems/world_pixel/src/client/Moments.luau#L329) | square | `Sound:Play("toggle", { at = data.home.Position, volume = 0.9 })` | toggle |
| [Moments.luau:330](../systems/world_pixel/src/client/Moments.luau#L330) | square | `Sound:Play("bounce", { at = data.home.Position, volume = 0.7 })` | bounce |
| [Moments.luau:387](../systems/world_pixel/src/client/Moments.luau#L387) | square | `Sound:Play("heart", { at = here.Position, volume = 0.6 })` | heart |

## world_plush

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:18](../systems/world_plush/src/client/Moments.luau#L18) | noise | `Sound:Play(name)` |  |
| [Quilt.luau:181](../systems/world_plush/src/client/Quilt.luau#L181) | zip | `Sound:Play("rip")` | rip |
| [Quilt.luau:253](../systems/world_plush/src/client/Quilt.luau#L253) | Quilt.Burst | `Sound:Play("rip")` | rip |
| [Tangle.luau:23](../systems/world_plush/src/client/Tangle.luau#L23) | Tangle.Start | `Sound:Play(name)` |  |

## world_shrine

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:123](../systems/world_shrine/src/client/Moments.luau#L123) | idle | `Band:Hit("tom", { pitch = 2 ^ ((SCALE[index] - 7) / 12), gain = 1 })` |  |
| [Moments.luau:180](../systems/world_shrine/src/client/Moments.luau#L180) | idle | `Band:Hit("tom", { pitch = 0.62 + 0.05 * index, gain = 0.8 })` |  |
| [Moments.luau:186](../systems/world_shrine/src/client/Moments.luau#L186) | idle | `Band:Hit("tom", { pitch = 0.42, gain = 1.4 })` |  |
| [Moments.luau:187](../systems/world_shrine/src/client/Moments.luau#L187) | idle | `Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.6 })` | thud |
| [Moments.luau:284](../systems/world_shrine/src/client/Moments.luau#L284) | ahead | `Sound:Play("bell", { at = at.cframe.Position, volume = 0.8 })` | bell |
| [Moments.luau:380](../systems/world_shrine/src/client/Moments.luau#L380) | ahead | `Sound:Play("pop", { at = one.home.Position, volume = 0.6, pitch = 1.2 })` | pop |
| [Place.luau:257](../systems/world_shrine/src/client/Place.luau#L257) | weather | `:Own(function() weather(place, false) data.owned = nil end)` |  |

## world_sugar

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:104](../systems/world_sugar/src/client/Moments.luau#L104) | stage | `Sound:Play("toggle", { at = arc.Position, volume = 0.6 })` | toggle |
| [Moments.luau:167](../systems/world_sugar/src/client/Moments.luau#L167) | stage | `Sound:Play("thud", { at = at.data.home.Position, volume = 0.7 })` | thud |
| [Moments.luau:171](../systems/world_sugar/src/client/Moments.luau#L171) | stage | `Sound:Play("wobble", { at = at.data.home.Position, volume = 0.8 })` | wobble |
| [Moments.luau:289](../systems/world_sugar/src/client/Moments.luau#L289) | stage | `Sound:Play("splat", { at = seat.Position, volume = 0.8 })` | splat |
| [Moments.luau:290](../systems/world_sugar/src/client/Moments.luau#L290) | stage | `Sound:Play("cheer", { at = seat.Position, volume = 0.6 })` | cheer |
| [Moments.luau:358](../systems/world_sugar/src/client/Moments.luau#L358) | stage | `Sound:Play("splash", { at = here.Position, volume = 0.7 })` | splash |

## world_temple

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:95](../systems/world_temple/src/client/Moments.luau#L95) | shout | `Sound:Note(index - 1, { volume = 0.55, grid = 0.25 })` |  |
| [Moments.luau:112](../systems/world_temple/src/client/Moments.luau#L112) | shout | `Sound:Play("thud", { at = at.cframe.Position, volume = 0.5 })` | thud |
| [Moments.luau:160](../systems/world_temple/src/client/Moments.luau#L160) | turn | `Sound:Play("clunk", { at = at.cframe.Position, volume = 0.7 })` | clunk |
| [Moments.luau:218](../systems/world_temple/src/client/Moments.luau#L218) | turn | `Sound:Play("thunder", { at = there.Position, volume = 0.6 })` | thunder |
| [Moments.luau:222](../systems/world_temple/src/client/Moments.luau#L222) | turn | `Sound:Play("squeak", { at = there.Position, volume = 0.9 })` | squeak |
| [Moments.luau:272](../systems/world_temple/src/client/Moments.luau#L272) | turn | `Sound:Play("fanfare", { at = at.cframe.Position, volume = 0.7 })` | fanfare |
| [Moments.luau:275](../systems/world_temple/src/client/Moments.luau#L275) | turn | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })` | cheer |

## world_toon

| where | in | call | sound |
|---|---|---|---|
| [Dog.luau:149](../systems/world_toon/src/client/Dog.luau#L149) | Hound.Step | `Sound:Play("yawn", { at = own.home.Position, volume = 1, pitch = 0.55 })` | yawn |
| [Meadow.luau:168](../systems/world_toon/src/client/Meadow.luau#L168) | Meadow.Ground | `:Own(function() was.count -= 1 if was.count == 0 then ground.Color, ground....)` |  |
| [Moments.luau:42](../systems/world_toon/src/client/Moments.luau#L42) |  | `place:Say(at, since, -3, "honk", { volume = 0.6 })` | honk |
| [Moments.luau:43](../systems/world_toon/src/client/Moments.luau#L43) |  | `place:Say(at, since, -0.55, "honk", { pitch = 1.25 })` | honk |
| [Moments.luau:44](../systems/world_toon/src/client/Moments.luau#L44) |  | `place:Say(at, since, -0.35, "flap")` | flap |
| [Moments.luau:93](../systems/world_toon/src/client/Moments.luau#L93) |  | `place:Say(at, since, -3, "sweep")` | sweep |
| [Moments.luau:94](../systems/world_toon/src/client/Moments.luau#L94) |  | `place:Say(at, since, -1, "sweep")` | sweep |
| [Moments.luau:95](../systems/world_toon/src/client/Moments.luau#L95) |  | `place:Say(at, since, 1, "sweep")` | sweep |
| [Moments.luau:121](../systems/world_toon/src/client/Moments.luau#L121) |  | `place:Say(at, since, -1.4, "flap", { pitch = 0.7 })` | flap |
| [Moments.luau:122](../systems/world_toon/src/client/Moments.luau#L122) |  | `place:Say(at, since, 0, "bounce", { pitch = 0.7 })` | bounce |
| [More.luau:63](../systems/world_toon/src/client/More.luau#L63) | view | `Sound:Play("squeak", { at = at.cframe.Position })` | squeak |
| [More.luau:139](../systems/world_toon/src/client/More.luau#L139) | view | `Sound:Play("whoosh", { at = at.cframe.Position })` | whoosh |
| [More.luau:142](../systems/world_toon/src/client/More.luau#L142) | view | `Sound:Play("squeak", { at = at.cframe.Position })` | squeak |
| [More.luau:191](../systems/world_toon/src/client/More.luau#L191) | view | `Sound:Play("yawn", { at = at.cframe.Position })` | yawn |

## world_toys

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:117](../systems/world_toys/src/client/Moments.luau#L117) | stage | `Sound:Note(3, { volume = 0.5 })` |  |
| [Moments.luau:118](../systems/world_toys/src/client/Moments.luau#L118) | stage | `Sound:Note(5, { volume = 0.5 })` |  |
| [Moments.luau:192](../systems/world_toys/src/client/Moments.luau#L192) | stage | `Sound:Play("page", { at = at.data.book.Position, volume = 0.6 })` | page |
| [Moments.luau:288](../systems/world_toys/src/client/Moments.luau#L288) | stage | `Sound:Play("squeak", { at = at.data.goal, volume = 0.8 })` | squeak |

## worlds

| where | in | call | sound |
|---|---|---|---|
| [Tower.luau:309](../systems/worlds/src/client/Screens/Tower.luau#L309) | build | `Sound:Note(place)` |  |
| [Tower.luau:537](../systems/worlds/src/client/Screens/Tower.luau#L537) | build | `Sound:Note(place)` |  |
| [init.luau:122](../systems/worlds/src/client/init.luau#L122) | through | `Sound:Play("blip", { pitch = math.min(2, 1 + 0.1 * (index - 1)) })` | blip |
| [init.luau:130](../systems/worlds/src/client/init.luau#L130) | through | `Sound:Play("floor", { volume = 0.6 })` | floor |
| [init.luau:133](../systems/worlds/src/client/init.luau#L133) | through | `Band:Bang()` |  |
| [init.luau:134](../systems/worlds/src/client/init.luau#L134) | through | `Moment("floor", at, { colour = Worlds:Look(to).colours.base, normal = Vector3...)` | floor |
| [init.luau:202](../systems/worlds/src/client/init.luau#L202) | Worlds:Climb | `Band:Hush({ roll = HOLD })` |  |
| [init.luau:288](../systems/worlds/src/client/init.luau#L288) | Worlds.Init | `Sound:Play("tally", { pitch = 0.9 + 0.1 * won.medal })` | tally |

## UI

| where | in | call | sound |
|---|---|---|---|
| [Buttons.luau:140](../core/client/UI/Buttons.luau#L140) | pressable | `Env.sound("error")` | error |
| [Buttons.luau:143](../core/client/UI/Buttons.luau#L143) | pressable | `Env.sound(props.Sound or "press", { pitch = props.Pitch or Env.Skin().pitch })` |  |
| [Buttons.luau:144](../core/client/UI/Buttons.luau#L144) | pressable | `Env.buzz(if props.Heavy then "medium" else "light")` |  |
| [Buttons.luau:600](../core/client/UI/Buttons.luau#L600) | Buttons.Slider | `Env.sound("tick", { pitch = 0.8 + share * 0.5 })` | tick |
| [Buttons.luau:640](../core/client/UI/Buttons.luau#L640) | Buttons.Slider | `Env.sound("press")` | press |
| [Buttons.luau:749](../core/client/UI/Buttons.luau#L749) | Buttons.Tabs | `Env.sound("tab")` | tab |
| [Buttons.luau:750](../core/client/UI/Buttons.luau#L750) | Buttons.Tabs | `Env.buzz("light")` |  |
| [Env.luau:70](../core/client/UI/Env.luau#L70) | Env.beat | `Env.sound(name: string, options: any?)` |  |
| [Env.luau:77](../core/client/UI/Env.luau#L77) | Env.sound | `Env.buzz(strength: string)` |  |
| [Overlay.luau:173](../core/client/UI/Overlay.luau#L173) | presenter.Show | `Env.sound("open")` | open |
| [Overlay.luau:212](../core/client/UI/Overlay.luau#L212) | presenter.Hide | `Env.sound("close")` | close |
| [Overlay.luau:300](../core/client/UI/Overlay.luau#L300) | toast | `Env.sound(if (t.Kind or "info") == "bad" then "error" else "toast")` | error, toast |
| [Overlay.luau:422](../core/client/UI/Overlay.luau#L422) | Overlay.Ask | `Env.sound("close")` | close |
| [Overlay.luau:535](../core/client/UI/Overlay.luau#L535) | Overlay.Ask | `Env.sound("open")` | open |
| [Overlay.luau:784](../core/client/UI/Overlay.luau#L784) | buildSelection | `Env.sound("tap")` | tap |

## Critters

| where | in | call | sound |
|---|---|---|---|
| [Critter.luau:768](../core/client/Critters/Critter.luau#L768) | Critter | `:Own(name: string?, options)` |  |
| [Critter.luau:778](../core/client/Critters/Critter.luau#L778) | Critter:Own | `:Own(name)` |  |
| [Puppet.luau:15](../core/client/Critters/Puppet.luau#L15) |  | `:Own(name)` |  |
| [Puppet.luau:231](../core/client/Critters/Puppet.luau#L231) | Puppet | `:Own(name: string)` |  |
| [Stories.luau:146](../core/client/Critters/Stories.luau#L146) | kittens.after | `:Own("thunderclap")` |  |
| [init.luau:32](../core/client/Critters/init.luau#L32) |  | `Moment("land.light" | "land.heavy" | "land.giant")` | land, thud, step.giant |
| [init.luau:33](../core/client/Critters/init.luau#L33) |  | `:Own(name?, { seconds? })` |  |
| [init.luau:38](../core/client/Critters/init.luau#L38) |  | `Moment("evolve")` | charge, evolve |
| [init.luau:248](../core/client/Critters/init.luau#L248) | World:Idea | `:Own()` |  |
| [init.luau:318](../core/client/Critters/init.luau#L318) | World:_cue | `Sound:Play("step", sound)` | step |
| [init.luau:320](../core/client/Critters/init.luau#L320) | World:_cue | `Sound:Play("step." .. weight(h), sound)` | step. |
| [init.luau:330](../core/client/Critters/init.luau#L330) | World:_cue | `Sound:Play("step", sound)` | step |
| [init.luau:333](../core/client/Critters/init.luau#L333) | World:_cue | `Moment("land." .. weight(h), at, { size = clamp(h / 12, 0.6, 3) })` |  |
| [init.luau:339](../core/client/Critters/init.luau#L339) | World:_cue | `Sound:Play("drop", sound)` | drop |
| [init.luau:341](../core/client/Critters/init.luau#L341) | World:_cue | `Sound:Play(if h > 5 then "thud" else "land", sound)` | thud, land |
| [init.luau:351](../core/client/Critters/init.luau#L351) | World:_cue | `Moment("evolve", middle, options)` | charge, evolve |
| [init.luau:353](../core/client/Critters/init.luau#L353) | World:_cue | `Sound:Play("evolve", sound)` | evolve |
| [init.luau:360](../core/client/Critters/init.luau#L360) | World:_cue | `Sound:Play(cue[1], sound)` |  |

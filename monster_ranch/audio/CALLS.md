# Every call that makes a sound

Written by `python audio/studio/actions.py`; what the player does and hears is in ACTIONS.md.

Asked for, but nobody has it: systems/decor/src/client/World/Build.luau:259 sound pick; systems/eggs/src/client/World/Hatch.luau:672 moment hatch; systems/hero_fx/src/shared/Wear/awakening/surge.luau:726 sound growl; systems/hero_studio/src/client/Screens/Studio.luau:1077 sound lock; systems/postcards/src/client/Screens/Photo.luau:251 sound click; systems/seesaw/src/client/Show.luau:527 moment bang; systems/starbirth/src/client/Farewell.luau:403 moment hatch; systems/together/src/client/Weekly.luau:147 moment bang; systems/toys/src/client/World/Hand.luau:252 sound pick; systems/worlds/src/client/init.luau:134 moment floor.

There, but nobody asks for it by name yet: back, count, grow, pour, step.heavy, step.light.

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
| [Show.luau:122](../systems/band/src/client/Show.luau#L122) | Show:_come | `Sound:Play("jump", { at = from, line = seat.line, kg = seat.kg, volume = 0.6 })` | jump |
| [init.luau:104](../systems/band/src/client/init.luau#L104) | look | `Band:Guest(nil)` |  |
| [init.luau:109](../systems/band/src/client/init.luau#L109) | look | `Band:Another()` |  |
| [init.luau:110](../systems/band/src/client/init.luau#L110) | look | `Band:Guest(player)` |  |
| [init.luau:213](../systems/band/src/client/init.luau#L213) | open | `Band:Hit(if hit.hit == 3 then "crash" else "tom", { gain = 0.35 })` |  |
| [init.luau:218](../systems/band/src/client/init.luau#L218) | open | `Sound:Play("record", { volume = 0.7 })` | record |
| [init.luau:245](../systems/band/src/client/init.luau#L245) | open | `Band:Open()` |  |
| [init.luau:253](../systems/band/src/client/init.luau#L253) | open | `Band:Guest(nil)` |  |
| [init.luau:261](../systems/band/src/client/init.luau#L261) | open | `Band:Open()` |  |
| [init.luau:268](../systems/band/src/client/init.luau#L268) | Band:Open | `Band:Go()` |  |
| [init.luau:281](../systems/band/src/client/init.luau#L281) | Band:Go | `Band:Conduct()` |  |
| [init.luau:286](../systems/band/src/client/init.luau#L286) | Band:Conduct | `Band:_parts()` |  |

## decor

| where | in | call | sound |
|---|---|---|---|
| [Kit.luau:67](../systems/decor/src/client/Acts/Kit.luau#L67) | Kit.slide | `:Sound("slide")` | slide |
| [Kit.luau:182](../systems/decor/src/client/Acts/Kit.luau#L182) | Kit.swing | `:Sound(if index % 2 == 0 then "whoosh" else "creak", 0.9, 0.4)` | whoosh, creak |
| [clay.luau:10](../systems/decor/src/client/Acts/clay.luau#L10) |  | `:Sound("whoosh", 0.7)` | whoosh |
| [clay.luau:19](../systems/decor/src/client/Acts/clay.luau#L19) |  | `:Sound("surprised", 0.8)` | surprised |
| [clay.luau:54](../systems/decor/src/client/Acts/clay.luau#L54) |  | `:Sound("land", ({ 1, 0.75, 1.5 })[hit[2]], 0.8)` | land |
| [clay.luau:63](../systems/decor/src/client/Acts/clay.luau#L63) |  | `:Sound("bang", 0.6, 0.8)` | bang |
| [clay.luau:71](../systems/decor/src/client/Acts/clay.luau#L71) |  | `:Sound("creak", 0.7)` | creak |
| [clay.luau:83](../systems/decor/src/client/Acts/clay.luau#L83) |  | `:Sound("pop", 0.8)` | pop |
| [clay.luau:91](../systems/decor/src/client/Acts/clay.luau#L91) |  | `:Sound("splat", 0.8)` | splat |
| [clay.luau:116](../systems/decor/src/client/Acts/clay.luau#L116) |  | `:Sound("fire", 1, 0.6)` | fire |
| [clay.luau:126](../systems/decor/src/client/Acts/clay.luau#L126) |  | `:Sound("bell", 1.8)` | bell |
| [clay.luau:146](../systems/decor/src/client/Acts/clay.luau#L146) |  | `:Sound("eat")` | eat |
| [clay.luau:166](../systems/decor/src/client/Acts/clay.luau#L166) |  | `:Sound("purr", 0.6)` | purr |
| [clay.luau:172](../systems/decor/src/client/Acts/clay.luau#L172) |  | `:Sound("pop", 0.6 + 0.12 * index)` | pop |
| [clay.luau:184](../systems/decor/src/client/Acts/clay.luau#L184) |  | `:Sound("proud", 0.8)` | proud |
| [clay.luau:195](../systems/decor/src/client/Acts/clay.luau#L195) |  | `:Sound("bang", 0.8)` | bang |
| [clay.luau:215](../systems/decor/src/client/Acts/clay.luau#L215) |  | `:Sound("giggle", 1.3)` | giggle |
| [clay.luau:218](../systems/decor/src/client/Acts/clay.luau#L218) |  | `:Sound("effort", 1 / index)` | effort |
| [clay.luau:228](../systems/decor/src/client/Acts/clay.luau#L228) |  | `:Sound("sad", 0.8)` | sad |
| [clay.luau:268](../systems/decor/src/client/Acts/clay.luau#L268) |  | `:Sound("splat", 0.8)` | splat |
| [clay.luau:275](../systems/decor/src/client/Acts/clay.luau#L275) |  | `:Sound("splat", 0.4, 1)` | splat |
| [clay.luau:302](../systems/decor/src/client/Acts/clay.luau#L302) |  | `:Sound("asks", 0.6)` | asks |
| [clay.luau:332](../systems/decor/src/client/Acts/clay.luau#L332) |  | `:Sound("creak", 0.8, 0.5)` | creak |
| [clay.luau:336](../systems/decor/src/client/Acts/clay.luau#L336) |  | `:Sound("proud", 0.5)` | proud |
| [clay.luau:342](../systems/decor/src/client/Acts/clay.luau#L342) |  | `:Sound("creak", 0.5)` | creak |
| [clay.luau:356](../systems/decor/src/client/Acts/clay.luau#L356) |  | `:Sound("splat", 1 + 0.1 * index, 0.5)` | splat |
| [clay.luau:365](../systems/decor/src/client/Acts/clay.luau#L365) |  | `:Sound("ready")` | ready |
| [clay.luau:373](../systems/decor/src/client/Acts/clay.luau#L373) |  | `:Sound("splat", 0.8)` | splat |
| [clay.luau:379](../systems/decor/src/client/Acts/clay.luau#L379) |  | `:Sound("effort", 0.6)` | effort |
| [clay.luau:383](../systems/decor/src/client/Acts/clay.luau#L383) |  | `:Sound("splat", 0.5)` | splat |
| [clay.luau:408](../systems/decor/src/client/Acts/clay.luau#L408) |  | `:Sound("surprised", 0.6)` | surprised |
| [clay.luau:442](../systems/decor/src/client/Acts/clay.luau#L442) |  | `:Sound("squeak", 1.2 + 0.2 * index)` | squeak |
| [clay.luau:467](../systems/decor/src/client/Acts/clay.luau#L467) |  | `:Sound("squeak", 1.6)` | squeak |
| [corner.luau:43](../systems/decor/src/client/Acts/corner.luau#L43) | wave | `:Sound("clink", 1.2 + 0.1 * index, 0.4)` | clink |
| [corner.luau:114](../systems/decor/src/client/Acts/corner.luau#L114) | open | `:Sound("bell", 1.5)` | bell |
| [corner.luau:125](../systems/decor/src/client/Acts/corner.luau#L125) | open | `:Sound("whoosh", 1.3, 0.6)` | whoosh |
| [corner.luau:147](../systems/decor/src/client/Acts/corner.luau#L147) | open | `:Sound("surprised", 1.5)` | surprised |
| [corner.luau:149](../systems/decor/src/client/Acts/corner.luau#L149) | open | `:Sound("thud", 1.4)` | thud |
| [corner.luau:155](../systems/decor/src/client/Acts/corner.luau#L155) | open | `:Sound("creak", 1.6, 0.5)` | creak |
| [corner.luau:162](../systems/decor/src/client/Acts/corner.luau#L162) | open | `:Sound("pop", 0.9)` | pop |
| [corner.luau:177](../systems/decor/src/client/Acts/corner.luau#L177) | open | `:Sound("wood", 1.1 + 0.15 * index, 0.7)` | wood |
| [corner.luau:186](../systems/decor/src/client/Acts/corner.luau#L186) | open | `:Sound("open", 1)` | open |
| [corner.luau:187](../systems/decor/src/client/Acts/corner.luau#L187) | open | `:Sound("creak", 1.2, 0.5)` | creak |
| [corner.luau:192](../systems/decor/src/client/Acts/corner.luau#L192) | open | `:Sound("wood", 0.9)` | wood |
| [corner.luau:216](../systems/decor/src/client/Acts/corner.luau#L216) | open | `:Sound("gulp", 0.9)` | gulp |
| [corner.luau:222](../systems/decor/src/client/Acts/corner.luau#L222) | open | `:Sound("wobble", 1.2, 0.5)` | wobble |
| [corner.luau:227](../systems/decor/src/client/Acts/corner.luau#L227) | open | `:Sound("burp", 1.1)` | burp |
| [corner.luau:240](../systems/decor/src/client/Acts/corner.luau#L240) | open | `:Sound("star", 1.3)` | star |
| [corner.luau:247](../systems/decor/src/client/Acts/corner.luau#L247) | open | `:Sound("star", 1.5)` | star |
| [corner.luau:266](../systems/decor/src/client/Acts/corner.luau#L266) | open | `:Sound("surprised", 1.4)` | surprised |
| [film.luau:18](../systems/decor/src/client/Acts/film.luau#L18) |  | `:Sound("tick", 1 + 0.2 * index)` | tick |
| [film.luau:31](../systems/decor/src/client/Acts/film.luau#L31) |  | `:Sound("press", 1.4)` | press |
| [film.luau:41](../systems/decor/src/client/Acts/film.luau#L41) |  | `:Sound("press", 1)` | press |
| [film.luau:62](../systems/decor/src/client/Acts/film.luau#L62) |  | `:Sound("giggle", 0.7)` | giggle |
| [film.luau:77](../systems/decor/src/client/Acts/film.luau#L77) |  | `:Sound("bang", 0.6, 0.6)` | bang |
| [film.luau:81](../systems/decor/src/client/Acts/film.luau#L81) |  | `:Sound("pop", 0.9)` | pop |
| [film.luau:91](../systems/decor/src/client/Acts/film.luau#L91) |  | `:Sound("slide", 1.4)` | slide |
| [film.luau:105](../systems/decor/src/client/Acts/film.luau#L105) |  | `:Sound("bump", 1.1)` | bump |
| [film.luau:119](../systems/decor/src/client/Acts/film.luau#L119) |  | `:Sound("splat", 1.4, 0.5)` | splat |
| [film.luau:123](../systems/decor/src/client/Acts/film.luau#L123) |  | `:Sound("giggle", 1.2)` | giggle |
| [film.luau:132](../systems/decor/src/client/Acts/film.luau#L132) |  | `:Sound("splat", 1.2)` | splat |
| [film.luau:134](../systems/decor/src/client/Acts/film.luau#L134) |  | `:Sound("slide", 0.6)` | slide |
| [film.luau:137](../systems/decor/src/client/Acts/film.luau#L137) |  | `:Sound("bang", 0.5, 0.7)` | bang |
| [film.luau:150](../systems/decor/src/client/Acts/film.luau#L150) |  | `:Sound("press", 0.6)` | press |
| [film.luau:156](../systems/decor/src/client/Acts/film.luau#L156) |  | `:Sound("tick", 1 + 0.1 * index)` | tick |
| [film.luau:164](../systems/decor/src/client/Acts/film.luau#L164) |  | `:Sound("pop", 0.7)` | pop |
| [film.luau:167](../systems/decor/src/client/Acts/film.luau#L167) |  | `:Sound("giggle", 1)` | giggle |
| [film.luau:178](../systems/decor/src/client/Acts/film.luau#L178) |  | `:Sound("bang", 0.4, 1)` | bang |
| [film.luau:206](../systems/decor/src/client/Acts/film.luau#L206) |  | `:Sound("rain", 1.2, 0.5)` | rain |
| [film.luau:226](../systems/decor/src/client/Acts/film.luau#L226) |  | `:Sound("breath", 0.6)` | breath |
| [film.luau:246](../systems/decor/src/client/Acts/film.luau#L246) |  | `:Sound("land", 1.8)` | land |
| [film.luau:259](../systems/decor/src/client/Acts/film.luau#L259) |  | `:Sound("land", 2)` | land |
| [film.luau:269](../systems/decor/src/client/Acts/film.luau#L269) |  | `:Sound("bang", 1.2, 0.8)` | bang |
| [film.luau:308](../systems/decor/src/client/Acts/film.luau#L308) |  | `:Sound("bell", 0.4)` | bell |
| [film.luau:311](../systems/decor/src/client/Acts/film.luau#L311) |  | `:Sound("cheer", 0.6)` | cheer |
| [film.luau:324](../systems/decor/src/client/Acts/film.luau#L324) |  | `:Sound("press", 0.8)` | press |
| [film.luau:326](../systems/decor/src/client/Acts/film.luau#L326) |  | `:Sound("cheer", 1.1, 0.6)` | cheer |
| [film.luau:374](../systems/decor/src/client/Acts/film.luau#L374) |  | `:Sound("asks", 0.8)` | asks |
| [film.luau:382](../systems/decor/src/client/Acts/film.luau#L382) |  | `:Sound("cheer")` | cheer |
| [film.luau:413](../systems/decor/src/client/Acts/film.luau#L413) |  | `:Sound(if index % 2 == 0 then "bump" else "clink", 1.5, 0.4)` | bump, clink |
| [film.luau:421](../systems/decor/src/client/Acts/film.luau#L421) |  | `:Sound("creak", 0.6)` | creak |
| [film.luau:423](../systems/decor/src/client/Acts/film.luau#L423) |  | `:Sound("bell", 1.2)` | bell |
| [film.luau:452](../systems/decor/src/client/Acts/film.luau#L452) |  | `:Sound("bell", 1.5)` | bell |
| [film.luau:455](../systems/decor/src/client/Acts/film.luau#L455) |  | `:Sound("effort", 2, 0.6)` | effort |
| [film.luau:482](../systems/decor/src/client/Acts/film.luau#L482) |  | `:Sound("effort", 2.4, 0.8)` | effort |
| [film.luau:499](../systems/decor/src/client/Acts/film.luau#L499) |  | `:Sound("whoosh", 1.1)` | whoosh |
| [film.luau:520](../systems/decor/src/client/Acts/film.luau#L520) |  | `:Sound("ready")` | ready |
| [film.luau:528](../systems/decor/src/client/Acts/film.luau#L528) |  | `:Sound("whoosh", 0.6)` | whoosh |
| [fluff.luau:17](../systems/decor/src/client/Acts/fluff.luau#L17) |  | `:Sound("clink", 1.3)` | clink |
| [fluff.luau:22](../systems/decor/src/client/Acts/fluff.luau#L22) |  | `:Sound("wind", 1.4, 0.4)` | wind |
| [fluff.luau:43](../systems/decor/src/client/Acts/fluff.luau#L43) |  | `:Sound("surprised", 0.5)` | surprised |
| [fluff.luau:55](../systems/decor/src/client/Acts/fluff.luau#L55) |  | `:Sound("bounce", 0.7)` | bounce |
| [fluff.luau:64](../systems/decor/src/client/Acts/fluff.luau#L64) |  | `:Sound("squeak", 0.8)` | squeak |
| [fluff.luau:71](../systems/decor/src/client/Acts/fluff.luau#L71) |  | `:Sound("bounce", 0.8)` | bounce |
| [fluff.luau:93](../systems/decor/src/client/Acts/fluff.luau#L93) |  | `:Sound("purr", 0.6)` | purr |
| [fluff.luau:108](../systems/decor/src/client/Acts/fluff.luau#L108) |  | `:Sound("breath", 0.7)` | breath |
| [fluff.luau:112](../systems/decor/src/client/Acts/fluff.luau#L112) |  | `:Sound("wind", 1.6, 0.7)` | wind |
| [fluff.luau:125](../systems/decor/src/client/Acts/fluff.luau#L125) |  | `:Sound("bounce", 1.3)` | bounce |
| [fluff.luau:132](../systems/decor/src/client/Acts/fluff.luau#L132) |  | `:Sound("pop", 1.2)` | pop |
| [fluff.luau:143](../systems/decor/src/client/Acts/fluff.luau#L143) |  | `:Sound("effort", 0.6)` | effort |
| [fluff.luau:146](../systems/decor/src/client/Acts/fluff.luau#L146) |  | `:Sound("wind", 0.8, 1)` | wind |
| [fluff.luau:168](../systems/decor/src/client/Acts/fluff.luau#L168) |  | `:Sound("whoosh", 1.3, 0.5)` | whoosh |
| [fluff.luau:180](../systems/decor/src/client/Acts/fluff.luau#L180) |  | `:Sound("splat", 1.5, 0.6)` | splat |
| [fluff.luau:195](../systems/decor/src/client/Acts/fluff.luau#L195) |  | `:Sound("proud", 0.7)` | proud |
| [fluff.luau:203](../systems/decor/src/client/Acts/fluff.luau#L203) |  | `:Sound("effort", 0.6)` | effort |
| [fluff.luau:215](../systems/decor/src/client/Acts/fluff.luau#L215) |  | `:Sound("splat", 0.6)` | splat |
| [fluff.luau:253](../systems/decor/src/client/Acts/fluff.luau#L253) |  | `:Sound("splash", 0.8)` | splash |
| [fluff.luau:261](../systems/decor/src/client/Acts/fluff.luau#L261) |  | `:Sound("breath", 0.9)` | breath |
| [fluff.luau:270](../systems/decor/src/client/Acts/fluff.luau#L270) |  | `:Sound("gulp", 0.6)` | gulp |
| [fluff.luau:275](../systems/decor/src/client/Acts/fluff.luau#L275) |  | `:Sound("burp", 0.5)` | burp |
| [fluff.luau:309](../systems/decor/src/client/Acts/fluff.luau#L309) |  | `:Sound("pop", 0.7 + 0.08 * n)` | pop |
| [fluff.luau:321](../systems/decor/src/client/Acts/fluff.luau#L321) |  | `:Sound("giggle", 0.8 + 0.1 * index, 0.5)` | giggle |
| [fluff.luau:326](../systems/decor/src/client/Acts/fluff.luau#L326) |  | `:Sound("pop", 0.5)` | pop |
| [fluff.luau:339](../systems/decor/src/client/Acts/fluff.luau#L339) |  | `:Sound("land", 0.7)` | land |
| [fluff.luau:394](../systems/decor/src/client/Acts/fluff.luau#L394) |  | `:Sound("squeak", 0.7 + 0.1 * index)` | squeak |
| [fluff.luau:405](../systems/decor/src/client/Acts/fluff.luau#L405) |  | `:Sound("snore", 1, 0.5)` | snore |
| [fluff.luau:412](../systems/decor/src/client/Acts/fluff.luau#L412) |  | `:Sound("effort", 1.6)` | effort |
| [fluff.luau:424](../systems/decor/src/client/Acts/fluff.luau#L424) |  | `:Sound("breath", 1.1)` | breath |
| [fluff.luau:428](../systems/decor/src/client/Acts/fluff.luau#L428) |  | `:Sound("wind", 1.8, 0.5)` | wind |
| [fluff.luau:446](../systems/decor/src/client/Acts/fluff.luau#L446) |  | `:Sound("bubble", 1 + 0.05 * index, 0.25)` | bubble |
| [fluff.luau:522](../systems/decor/src/client/Acts/fluff.luau#L522) |  | `:Sound("slide", 0.9)` | slide |
| [fluff.luau:524](../systems/decor/src/client/Acts/fluff.luau#L524) |  | `:Sound("clink", 0.7)` | clink |
| [fluff.luau:525](../systems/decor/src/client/Acts/fluff.luau#L525) |  | `:Sound("squeak", 1.4)` | squeak |
| [fluff.luau:542](../systems/decor/src/client/Acts/fluff.luau#L542) |  | `:Sound(if fallen == 6 then "bullseye" else "ready")` | bullseye, ready |
| [fluff.luau:553](../systems/decor/src/client/Acts/fluff.luau#L553) |  | `:Sound("squeak", 1.2)` | squeak |
| [fluff.luau:583](../systems/decor/src/client/Acts/fluff.luau#L583) |  | `:Sound("bang", 0.7, 0.6)` | bang |
| [fluff.luau:602](../systems/decor/src/client/Acts/fluff.luau#L602) |  | `:Sound("crack", 1.2)` | crack |
| [fluff.luau:614](../systems/decor/src/client/Acts/fluff.luau#L614) |  | `:Sound("bump", 1.2 - 0.2 * index, 0.6)` | bump |
| [fluff.luau:630](../systems/decor/src/client/Acts/fluff.luau#L630) |  | `:Sound("land", 1 + 0.2 * step, 0.6)` | land |
| [fluff.luau:636](../systems/decor/src/client/Acts/fluff.luau#L636) |  | `:Sound(if n == 3 then "proud" else "giggle", 1.2)` | proud, giggle |
| [fluff.luau:653](../systems/decor/src/client/Acts/fluff.luau#L653) |  | `:Sound("breath", 0.6)` | breath |
| [fluff.luau:656](../systems/decor/src/client/Acts/fluff.luau#L656) |  | `:Sound("wind", 1, 0.7)` | wind |
| [fluff.luau:679](../systems/decor/src/client/Acts/fluff.luau#L679) |  | `:Sound("proud", 0.5)` | proud |
| [fluff.luau:685](../systems/decor/src/client/Acts/fluff.luau#L685) |  | `:Sound("cheer", 0.5)` | cheer |
| [fluff.luau:690](../systems/decor/src/client/Acts/fluff.luau#L690) |  | `:Sound("land", 0.6)` | land |
| [foil.luau:36](../systems/decor/src/client/Acts/foil.luau#L36) | colour | `:Sound("fever", 1, 0.5)` | fever |
| [foil.luau:109](../systems/decor/src/client/Acts/foil.luau#L109) | colour | `:Sound("squeak", 1.4)` | squeak |
| [foil.luau:111](../systems/decor/src/client/Acts/foil.luau#L111) | colour | `:Sound("squeak", 1.7)` | squeak |
| [foil.luau:119](../systems/decor/src/client/Acts/foil.luau#L119) | colour | `:Sound("wind", 1.6, 0.5)` | wind |
| [foil.luau:134](../systems/decor/src/client/Acts/foil.luau#L134) | colour | `:Sound("pop", 1.2)` | pop |
| [foil.luau:145](../systems/decor/src/client/Acts/foil.luau#L145) | colour | `:Sound("charge", 1.5, 0.5)` | charge |
| [foil.luau:150](../systems/decor/src/client/Acts/foil.luau#L150) | colour | `:Sound("bang", 1.6, 0.6)` | bang |
| [foil.luau:160](../systems/decor/src/client/Acts/foil.luau#L160) | colour | `:Sound("bang", 1.1)` | bang |
| [foil.luau:174](../systems/decor/src/client/Acts/foil.luau#L174) | colour | `:Sound("land", 0.8)` | land |
| [foil.luau:176](../systems/decor/src/client/Acts/foil.luau#L176) | colour | `:Sound("rocket", 1.4, 0.5)` | rocket |
| [foil.luau:182](../systems/decor/src/client/Acts/foil.luau#L182) | colour | `:Sound("bell", 1)` | bell |
| [foil.luau:191](../systems/decor/src/client/Acts/foil.luau#L191) | colour | `:Sound("bump")` | bump |
| [foil.luau:200](../systems/decor/src/client/Acts/foil.luau#L200) | colour | `:Sound("bang", 0.8)` | bang |
| [foil.luau:204](../systems/decor/src/client/Acts/foil.luau#L204) | colour | `:Sound("bell", 0.7)` | bell |
| [foil.luau:215](../systems/decor/src/client/Acts/foil.luau#L215) | colour | `:Sound("bell", 1.2)` | bell |
| [foil.luau:228](../systems/decor/src/client/Acts/foil.luau#L228) | colour | `:Sound("fire", 1.2, 0.5)` | fire |
| [foil.luau:245](../systems/decor/src/client/Acts/foil.luau#L245) | colour | `:Sound("bump")` | bump |
| [foil.luau:256](../systems/decor/src/client/Acts/foil.luau#L256) | colour | `:Sound("creak", 0.5)` | creak |
| [foil.luau:274](../systems/decor/src/client/Acts/foil.luau#L274) | colour | `:Sound("ready", 1.4)` | ready |
| [foil.luau:287](../systems/decor/src/client/Acts/foil.luau#L287) | colour | `:Sound("giggle", 0.8)` | giggle |
| [foil.luau:308](../systems/decor/src/client/Acts/foil.luau#L308) | colour | `:Sound("pop", 1.2 + 0.05 * (index % 5), 0.6)` | pop |
| [foil.luau:325](../systems/decor/src/client/Acts/foil.luau#L325) | colour | `:Sound("bang", 1.3, 0.6)` | bang |
| [foil.luau:346](../systems/decor/src/client/Acts/foil.luau#L346) | colour | `:Sound("wobble", 1.2)` | wobble |
| [foil.luau:372](../systems/decor/src/client/Acts/foil.luau#L372) | colour | `:Sound("giggle", 1.2)` | giggle |
| [foil.luau:379](../systems/decor/src/client/Acts/foil.luau#L379) | colour | `:Sound("surprised", 1.4)` | surprised |
| [foil.luau:404](../systems/decor/src/client/Acts/foil.luau#L404) | colour | `:Sound("bell", 1.4)` | bell |
| [foil.luau:441](../systems/decor/src/client/Acts/foil.luau#L441) | colour | `:Sound("whoosh", 0.7)` | whoosh |
| [foil.luau:452](../systems/decor/src/client/Acts/foil.luau#L452) | colour | `:Sound("fire", 1.4, 0.5)` | fire |
| [foil.luau:458](../systems/decor/src/client/Acts/foil.luau#L458) | colour | `:Sound("sad", 1.8)` | sad |
| [foil.luau:462](../systems/decor/src/client/Acts/foil.luau#L462) | colour | `:Sound("rocket", 0.9 + 0.2 * index, 0.7)` | rocket |
| [foil.luau:477](../systems/decor/src/client/Acts/foil.luau#L477) | colour | `:Sound("bang", 1.2, 0.5)` | bang |
| [foil.luau:482](../systems/decor/src/client/Acts/foil.luau#L482) | colour | `:Sound("pop")` | pop |
| [foil.luau:504](../systems/decor/src/client/Acts/foil.luau#L504) | colour | `:Sound("rocket", 0.6)` | rocket |
| [foil.luau:529](../systems/decor/src/client/Acts/foil.luau#L529) | colour | `:Sound("splash", 1.2)` | splash |
| [foil.luau:533](../systems/decor/src/client/Acts/foil.luau#L533) | colour | `:Sound("squeak", 0.8 + 0.25 * index)` | squeak |
| [foil.luau:543](../systems/decor/src/client/Acts/foil.luau#L543) | colour | `:Sound("gulp", 0.6)` | gulp |
| [foil.luau:550](../systems/decor/src/client/Acts/foil.luau#L550) | colour | `:Sound("squeak", 1.6)` | squeak |
| [foil.luau:565](../systems/decor/src/client/Acts/foil.luau#L565) | colour | `Band:Hit( if index % 4 == 1 then "kick" elseif index % 4 == 3 then "snare" else...)` |  |
| [foil.luau:571](../systems/decor/src/client/Acts/foil.luau#L571) | colour | `:Sound("clink", 0.8)` | clink |
| [foil.luau:582](../systems/decor/src/client/Acts/foil.luau#L582) | colour | `:Sound("land", 0.8 + 0.08 * index, 0.7)` | land |
| [jelly.luau:27](../systems/decor/src/client/Acts/jelly.luau#L27) | wobble | `:Sound("bounce", 0.8)` | bounce |
| [jelly.luau:30](../systems/decor/src/client/Acts/jelly.luau#L30) | wobble | `:Sound("splat", 1.2, 0.5)` | splat |
| [jelly.luau:35](../systems/decor/src/client/Acts/jelly.luau#L35) | wobble | `:Sound("splat", 0.6)` | splat |
| [jelly.luau:48](../systems/decor/src/client/Acts/jelly.luau#L48) | wobble | `:Sound("breath", 0.6)` | breath |
| [jelly.luau:52](../systems/decor/src/client/Acts/jelly.luau#L52) | wobble | `:Sound("bubble", 0.8)` | bubble |
| [jelly.luau:70](../systems/decor/src/client/Acts/jelly.luau#L70) | wobble | `:Sound("pop", 1.4)` | pop |
| [jelly.luau:91](../systems/decor/src/client/Acts/jelly.luau#L91) | wobble | `:Sound("unlock")` | unlock |
| [jelly.luau:121](../systems/decor/src/client/Acts/jelly.luau#L121) | wobble | `:Sound("whoosh", 0.6)` | whoosh |
| [jelly.luau:156](../systems/decor/src/client/Acts/jelly.luau#L156) | wobble | `:Sound("squeak", 0.7 + 0.2 * index)` | squeak |
| [jelly.luau:170](../systems/decor/src/client/Acts/jelly.luau#L170) | wobble | `:Sound("burp", 1.6 - 0.2 * index, 0.7)` | burp |
| [jelly.luau:174](../systems/decor/src/client/Acts/jelly.luau#L174) | wobble | `:Sound("splash", 0.7)` | splash |
| [jelly.luau:247](../systems/decor/src/client/Acts/jelly.luau#L247) | wobble | `:Sound("splat", 1.1)` | splat |
| [jelly.luau:278](../systems/decor/src/client/Acts/jelly.luau#L278) | wobble | `:Sound("bubble", 1.3)` | bubble |
| [jelly.luau:285](../systems/decor/src/client/Acts/jelly.luau#L285) | wobble | `:Sound("bubble", 0.6)` | bubble |
| [jelly.luau:293](../systems/decor/src/client/Acts/jelly.luau#L293) | wobble | `:Sound("coin")` | coin |
| [jelly.luau:299](../systems/decor/src/client/Acts/jelly.luau#L299) | wobble | `:Sound("pop", 0.8)` | pop |
| [jelly.luau:305](../systems/decor/src/client/Acts/jelly.luau#L305) | wobble | `:Sound("rare")` | rare |
| [jelly.luau:324](../systems/decor/src/client/Acts/jelly.luau#L324) | wobble | `:Sound("bubble", 1.5)` | bubble |
| [jelly.luau:330](../systems/decor/src/client/Acts/jelly.luau#L330) | wobble | `:Sound("coin", 0.6)` | coin |
| [jelly.luau:340](../systems/decor/src/client/Acts/jelly.luau#L340) | wobble | `:Sound("wobble")` | wobble |
| [jelly.luau:355](../systems/decor/src/client/Acts/jelly.luau#L355) | wobble | `:Sound("wobble", 0.5)` | wobble |
| [jelly.luau:380](../systems/decor/src/client/Acts/jelly.luau#L380) | wobble | `:Sound("purr", 0.8)` | purr |
| [jelly.luau:389](../systems/decor/src/client/Acts/jelly.luau#L389) | wobble | `:Sound("pop", 0.8)` | pop |
| [jelly.luau:415](../systems/decor/src/client/Acts/jelly.luau#L415) | wobble | `:Sound("surprised", 1.6, 0.4)` | surprised |
| [jelly.luau:424](../systems/decor/src/client/Acts/jelly.luau#L424) | wobble | `:Sound("slide", 0.8)` | slide |
| [jelly.luau:426](../systems/decor/src/client/Acts/jelly.luau#L426) | wobble | `:Sound("land", 1.4, 0.6)` | land |
| [jelly.luau:432](../systems/decor/src/client/Acts/jelly.luau#L432) | wobble | `:Sound("surprised", 1.2)` | surprised |
| [jelly.luau:444](../systems/decor/src/client/Acts/jelly.luau#L444) | wobble | `:Sound("gulp")` | gulp |
| [jelly.luau:450](../systems/decor/src/client/Acts/jelly.luau#L450) | wobble | `:Sound("pop", 0.6)` | pop |
| [jelly.luau:454](../systems/decor/src/client/Acts/jelly.luau#L454) | wobble | `:Sound("giggle", 1.2)` | giggle |
| [lantern.luau:48](../systems/decor/src/client/Acts/lantern.luau#L48) | smooth | `:Sound("breath", 0.8)` | breath |
| [lantern.luau:61](../systems/decor/src/client/Acts/lantern.luau#L61) | smooth | `:Sound("snore", 1.3)` | snore |
| [lantern.luau:70](../systems/decor/src/client/Acts/lantern.luau#L70) | smooth | `:Sound("surprised", 1.3)` | surprised |
| [lantern.luau:80](../systems/decor/src/client/Acts/lantern.luau#L80) | smooth | `:Sound("rustle", 0.7)` | rustle |
| [lantern.luau:104](../systems/decor/src/client/Acts/lantern.luau#L104) | smooth | `:Sound("fire", 1.1)` | fire |
| [lantern.luau:121](../systems/decor/src/client/Acts/lantern.luau#L121) | smooth | `:Sound("giggle", 1 + 0.15 * index)` | giggle |
| [lantern.luau:129](../systems/decor/src/client/Acts/lantern.luau#L129) | smooth | `:Sound("gulp", 1)` | gulp |
| [lantern.luau:135](../systems/decor/src/client/Acts/lantern.luau#L135) | smooth | `:Sound("pop", 0.7)` | pop |
| [lantern.luau:147](../systems/decor/src/client/Acts/lantern.luau#L147) | smooth | `:Sound("pop", 1.5)` | pop |
| [lantern.luau:156](../systems/decor/src/client/Acts/lantern.luau#L156) | smooth | `:Sound("breath", 0.6)` | breath |
| [lantern.luau:165](../systems/decor/src/client/Acts/lantern.luau#L165) | smooth | `:Sound("fire", 0.8)` | fire |
| [lantern.luau:182](../systems/decor/src/client/Acts/lantern.luau#L182) | smooth | `:Sound("ready", 1.2)` | ready |
| [lantern.luau:185](../systems/decor/src/client/Acts/lantern.luau#L185) | smooth | `:Sound("bell", 1.5)` | bell |
| [lantern.luau:221](../systems/decor/src/client/Acts/lantern.luau#L221) | smooth | `:Sound("perfect", 1)` | perfect |
| [lantern.luau:226](../systems/decor/src/client/Acts/lantern.luau#L226) | smooth | `:Sound("giggle", 1.2)` | giggle |
| [lantern.luau:231](../systems/decor/src/client/Acts/lantern.luau#L231) | smooth | `:Sound("splash", 1.6, 0.4)` | splash |
| [lantern.luau:238](../systems/decor/src/client/Acts/lantern.luau#L238) | smooth | `:Sound("splash", 0.5)` | splash |
| [lantern.luau:252](../systems/decor/src/client/Acts/lantern.luau#L252) | smooth | `:Sound("splash", 1.1 + 0.1 * index)` | splash |
| [lantern.luau:267](../systems/decor/src/client/Acts/lantern.luau#L267) | smooth | `:Sound("creak", 0.9)` | creak |
| [lantern.luau:288](../systems/decor/src/client/Acts/lantern.luau#L288) | smooth | `:Sound("yawn", 0.7)` | yawn |
| [lantern.luau:297](../systems/decor/src/client/Acts/lantern.luau#L297) | smooth | `:Sound("snore", 0.7)` | snore |
| [lantern.luau:304](../systems/decor/src/client/Acts/lantern.luau#L304) | smooth | `:Sound("bounce", 0.5)` | bounce |
| [lantern.luau:314](../systems/decor/src/client/Acts/lantern.luau#L314) | smooth | `:Sound("creak", 0.6)` | creak |
| [lantern.luau:315](../systems/decor/src/client/Acts/lantern.luau#L315) | smooth | `:Sound("snore", 0.6)` | snore |
| [lantern.luau:354](../systems/decor/src/client/Acts/lantern.luau#L354) | smooth | `:Sound("cheer", 1.3)` | cheer |
| [lantern.luau:384](../systems/decor/src/client/Acts/lantern.luau#L384) | smooth | `:Sound( if index % 4 == 3 then "bell" else "wood", if index % 2 == 0 then 0.8...)` | bell, wood |
| [lantern.luau:401](../systems/decor/src/client/Acts/lantern.luau#L401) | smooth | `:Sound("bump", 1.2)` | bump |
| [lantern.luau:410](../systems/decor/src/client/Acts/lantern.luau#L410) | smooth | `:Sound("squeak", 0.6 + 0.2 * index)` | squeak |
| [lantern.luau:446](../systems/decor/src/client/Acts/lantern.luau#L446) | smooth | `:Sound("bell", 0.6)` | bell |
| [lantern.luau:464](../systems/decor/src/client/Acts/lantern.luau#L464) | smooth | `:Sound("effort", 1.5)` | effort |
| [lantern.luau:480](../systems/decor/src/client/Acts/lantern.luau#L480) | smooth | `:Sound("pop", 0.9 + 0.3 * index)` | pop |
| [lantern.luau:484](../systems/decor/src/client/Acts/lantern.luau#L484) | smooth | `:Sound("squeak", 0.8)` | squeak |
| [moon.luau:13](../systems/decor/src/client/Acts/moon.luau#L13) |  | `:Sound("whoosh", 0.5, 0.6)` | whoosh |
| [moon.luau:34](../systems/decor/src/client/Acts/moon.luau#L34) |  | `:Sound("charge", 0.6)` | charge |
| [moon.luau:49](../systems/decor/src/client/Acts/moon.luau#L49) |  | `:Sound("tick", 1.6 - 0.2 * index)` | tick |
| [moon.luau:63](../systems/decor/src/client/Acts/moon.luau#L63) |  | `:Sound("rocket", 1.5, 0.5)` | rocket |
| [moon.luau:70](../systems/decor/src/client/Acts/moon.luau#L70) |  | `:Sound("bump")` | bump |
| [moon.luau:76](../systems/decor/src/client/Acts/moon.luau#L76) |  | `:Sound("creak", 0.5)` | creak |
| [moon.luau:79](../systems/decor/src/client/Acts/moon.luau#L79) |  | `:Sound("rocket", 0.8)` | rocket |
| [moon.luau:89](../systems/decor/src/client/Acts/moon.luau#L89) |  | `:Sound("bounce", 0.6)` | bounce |
| [moon.luau:107](../systems/decor/src/client/Acts/moon.luau#L107) |  | `:Sound("asks", 1.2)` | asks |
| [moon.luau:120](../systems/decor/src/client/Acts/moon.luau#L120) |  | `:Sound("surprised", 1)` | surprised |
| [moon.luau:129](../systems/decor/src/client/Acts/moon.luau#L129) |  | `:Sound("surprised", 0.7)` | surprised |
| [moon.luau:155](../systems/decor/src/client/Acts/moon.luau#L155) |  | `:Sound("squeak", 0.8 + 0.3 * index)` | squeak |
| [moon.luau:178](../systems/decor/src/client/Acts/moon.luau#L178) |  | `:Sound("squeak", 1.6)` | squeak |
| [moon.luau:212](../systems/decor/src/client/Acts/moon.luau#L212) |  | `:Sound("duet", 1.2, 0.6)` | duet |
| [moon.luau:224](../systems/decor/src/client/Acts/moon.luau#L224) |  | `:Sound("cheer", 0.8 + 0.25 * index, 0.8 / index)` | cheer |
| [moon.luau:237](../systems/decor/src/client/Acts/moon.luau#L237) |  | `:Sound("evolve", 0.7, 0.5)` | evolve |
| [moon.luau:269](../systems/decor/src/client/Acts/moon.luau#L269) |  | `:Sound("squeak", 1.7)` | squeak |
| [moon.luau:277](../systems/decor/src/client/Acts/moon.luau#L277) |  | `:Sound("effort", 1.6)` | effort |
| [moon.luau:283](../systems/decor/src/client/Acts/moon.luau#L283) |  | `:Sound("pop", 0.8)` | pop |
| [moon.luau:306](../systems/decor/src/client/Acts/moon.luau#L306) |  | `:Sound("ready", 0.8)` | ready |
| [moon.luau:321](../systems/decor/src/client/Acts/moon.luau#L321) |  | `:Sound("squeak", 1.2)` | squeak |
| [moon.luau:345](../systems/decor/src/client/Acts/moon.luau#L345) |  | `:Sound("eat", 1 + 0.1 * index)` | eat |
| [moon.luau:352](../systems/decor/src/client/Acts/moon.luau#L352) |  | `:Sound("squeak", 1.8)` | squeak |
| [moon.luau:359](../systems/decor/src/client/Acts/moon.luau#L359) |  | `:Sound("pop", 0.8)` | pop |
| [moon.luau:367](../systems/decor/src/client/Acts/moon.luau#L367) |  | `:Sound("gulp", 0.5)` | gulp |
| [moon.luau:375](../systems/decor/src/client/Acts/moon.luau#L375) |  | `:Sound("pop", 0.7)` | pop |
| [moon.luau:385](../systems/decor/src/client/Acts/moon.luau#L385) |  | `:Sound("whoosh", 1.3)` | whoosh |
| [moon.luau:393](../systems/decor/src/client/Acts/moon.luau#L393) |  | `:Sound("whoosh", 1)` | whoosh |
| [moon.luau:401](../systems/decor/src/client/Acts/moon.luau#L401) |  | `:Sound("star", 1.1)` | star |
| [moon.luau:416](../systems/decor/src/client/Acts/moon.luau#L416) |  | `:Sound("star", 0.8)` | star |
| [moon.luau:430](../systems/decor/src/client/Acts/moon.luau#L430) |  | `:Sound("whoosh", 0.8)` | whoosh |
| [moon.luau:461](../systems/decor/src/client/Acts/moon.luau#L461) |  | `:Sound("whoosh", 0.5)` | whoosh |
| [moon.luau:473](../systems/decor/src/client/Acts/moon.luau#L473) |  | `:Sound("squeak", 1.5, 0.5)` | squeak |
| [moon.luau:482](../systems/decor/src/client/Acts/moon.luau#L482) |  | `:Sound("squeak", 0.45, 1)` | squeak |
| [moon.luau:494](../systems/decor/src/client/Acts/moon.luau#L494) |  | `:Sound("squeak", 2)` | squeak |
| [moon.luau:507](../systems/decor/src/client/Acts/moon.luau#L507) |  | `:Sound("pop", 1.1)` | pop |
| [moon.luau:512](../systems/decor/src/client/Acts/moon.luau#L512) |  | `:Sound("breath", 1.6)` | breath |
| [moon.luau:525](../systems/decor/src/client/Acts/moon.luau#L525) |  | `:Sound("clink", 0.7 + 0.2 * index)` | clink |
| [painted.luau:31](../systems/decor/src/client/Acts/painted.luau#L31) | blot | `:Sound("splat", 1.3 + 0.1 * index, 0.5)` | splat |
| [painted.luau:52](../systems/decor/src/client/Acts/painted.luau#L52) | blot | `:Sound("ready")` | ready |
| [painted.luau:63](../systems/decor/src/client/Acts/painted.luau#L63) | blot | `:Sound("splat", 0.7)` | splat |
| [painted.luau:75](../systems/decor/src/client/Acts/painted.luau#L75) | blot | `:Sound("splash", 1.3)` | splash |
| [painted.luau:102](../systems/decor/src/client/Acts/painted.luau#L102) | blot | `:Sound("splash", 0.5)` | splash |
| [painted.luau:147](../systems/decor/src/client/Acts/painted.luau#L147) | blot | `:Sound("splash", 0.9)` | splash |
| [painted.luau:151](../systems/decor/src/client/Acts/painted.luau#L151) | blot | `:Sound("gulp", 0.5)` | gulp |
| [painted.luau:153](../systems/decor/src/client/Acts/painted.luau#L153) | blot | `:Sound("burp", 0.6)` | burp |
| [painted.luau:175](../systems/decor/src/client/Acts/painted.luau#L175) | blot | `:Sound("whoosh", 0.7)` | whoosh |
| [painted.luau:214](../systems/decor/src/client/Acts/painted.luau#L214) | blot | `:Sound("charge", 1.4, 0.5)` | charge |
| [painted.luau:216](../systems/decor/src/client/Acts/painted.luau#L216) | blot | `:Sound("rare", 1.1, 0.6)` | rare |
| [painted.luau:233](../systems/decor/src/client/Acts/painted.luau#L233) | blot | `:Sound("pop", 1.3)` | pop |
| [painted.luau:242](../systems/decor/src/client/Acts/painted.luau#L242) | blot | `:Sound("rare", 0.8)` | rare |
| [painted.luau:266](../systems/decor/src/client/Acts/painted.luau#L266) | blot | `:Sound("splat", 0.9 + 0.1 * (n % 4))` | splat |
| [painted.luau:269](../systems/decor/src/client/Acts/painted.luau#L269) | blot | `:Sound("giggle", 1.1)` | giggle |
| [painted.luau:279](../systems/decor/src/client/Acts/painted.luau#L279) | blot | `:Sound("splat", 0.4, 1)` | splat |
| [painted.luau:296](../systems/decor/src/client/Acts/painted.luau#L296) | blot | `:Sound("wind", 1.2, 0.6)` | wind |
| [painted.luau:315](../systems/decor/src/client/Acts/painted.luau#L315) | blot | `:Sound("effort", 1.4)` | effort |
| [painted.luau:337](../systems/decor/src/client/Acts/painted.luau#L337) | blot | `:Sound("perfect", 1, 0.7)` | perfect |
| [painted.luau:359](../systems/decor/src/client/Acts/painted.luau#L359) | blot | `:Sound("squeak", 0.8 + 0.2 * index, 0.6)` | squeak |
| [painted.luau:363](../systems/decor/src/client/Acts/painted.luau#L363) | blot | `:Sound("rocket", 1.2, 0.6)` | rocket |
| [painted.luau:364](../systems/decor/src/client/Acts/painted.luau#L364) | blot | `:Sound("splat", 0.8)` | splat |
| [painted.luau:383](../systems/decor/src/client/Acts/painted.luau#L383) | blot | `:Sound("bump", 0.8)` | bump |
| [painted.luau:394](../systems/decor/src/client/Acts/painted.luau#L394) | blot | `:Sound("splat", 0.5, 1)` | splat |
| [painted.luau:416](../systems/decor/src/client/Acts/painted.luau#L416) | blot | `:Sound("evolve", 1.6, 0.35)` | evolve |
| [painted.luau:477](../systems/decor/src/client/Acts/painted.luau#L477) | blot | `:Sound("surprised", 1.4)` | surprised |
| [plush.luau:12](../systems/decor/src/client/Acts/plush.luau#L12) |  | `:Sound("yawn", 0.7)` | yawn |
| [plush.luau:36](../systems/decor/src/client/Acts/plush.luau#L36) |  | `:Sound("bell", 1.6, 0.5)` | bell |
| [plush.luau:61](../systems/decor/src/client/Acts/plush.luau#L61) |  | `:Sound("bounce", 1)` | bounce |
| [plush.luau:66](../systems/decor/src/client/Acts/plush.luau#L66) |  | `:Sound("clink", 1.2 + 0.2 * index, 0.4)` | clink |
| [plush.luau:74](../systems/decor/src/client/Acts/plush.luau#L74) |  | `:Sound("surprised", 0.6)` | surprised |
| [plush.luau:84](../systems/decor/src/client/Acts/plush.luau#L84) |  | `:Sound("bounce", 0.8)` | bounce |
| [plush.luau:105](../systems/decor/src/client/Acts/plush.luau#L105) |  | `:Sound("whoosh", 0.7)` | whoosh |
| [plush.luau:111](../systems/decor/src/client/Acts/plush.luau#L111) |  | `:Sound("bounce", 0.6)` | bounce |
| [plush.luau:122](../systems/decor/src/client/Acts/plush.luau#L122) |  | `:Sound("bounce", 0.8 + 0.04 * index, 0.6)` | bounce |
| [plush.luau:149](../systems/decor/src/client/Acts/plush.luau#L149) |  | `:Sound("surprised", 0.8)` | surprised |
| [plush.luau:169](../systems/decor/src/client/Acts/plush.luau#L169) |  | `:Sound("gulp", 0.8)` | gulp |
| [plush.luau:180](../systems/decor/src/client/Acts/plush.luau#L180) |  | `:Sound("pop", 0.9)` | pop |
| [plush.luau:204](../systems/decor/src/client/Acts/plush.luau#L204) |  | `:Sound("sneeze", 0.8)` | sneeze |
| [plush.luau:219](../systems/decor/src/client/Acts/plush.luau#L219) |  | `:Sound("clink", 0.7 + 0.1 * index, 0.5)` | clink |
| [plush.luau:266](../systems/decor/src/client/Acts/plush.luau#L266) |  | `:Sound("whoosh")` | whoosh |
| [plush.luau:282](../systems/decor/src/client/Acts/plush.luau#L282) |  | `:Sound("bump", 1.2, 0.6)` | bump |
| [plush.luau:310](../systems/decor/src/client/Acts/plush.luau#L310) |  | `:Sound("purr", 0.6)` | purr |
| [plush.luau:338](../systems/decor/src/client/Acts/plush.luau#L338) |  | `:Sound("snore", 1, 0.5)` | snore |
| [plush.luau:346](../systems/decor/src/client/Acts/plush.luau#L346) |  | `:Sound("bounce", 0.5)` | bounce |
| [plush.luau:364](../systems/decor/src/client/Acts/plush.luau#L364) |  | `:Sound(line[3], line[4])` |  |
| [plush.luau:370](../systems/decor/src/client/Acts/plush.luau#L370) |  | `:Sound("pop", 1.4)` | pop |
| [plush.luau:395](../systems/decor/src/client/Acts/plush.luau#L395) |  | `:Sound("surprised", 1.5)` | surprised |
| [plush.luau:404](../systems/decor/src/client/Acts/plush.luau#L404) |  | `:Sound("rip", 1.4, 0.6)` | rip |
| [plush.luau:415](../systems/decor/src/client/Acts/plush.luau#L415) |  | `:Sound("gulp", 0.7)` | gulp |
| [plush.luau:420](../systems/decor/src/client/Acts/plush.luau#L420) |  | `:Sound("bubble", 1 + 0.1 * index, 0.5)` | bubble |
| [plush.luau:426](../systems/decor/src/client/Acts/plush.luau#L426) |  | `:Sound("burp", 0.9)` | burp |
| [plush.luau:445](../systems/decor/src/client/Acts/plush.luau#L445) |  | `:Sound("surprised", 0.7)` | surprised |
| [plush.luau:449](../systems/decor/src/client/Acts/plush.luau#L449) |  | `:Sound("burp", 0.5)` | burp |
| [plush.luau:464](../systems/decor/src/client/Acts/plush.luau#L464) |  | `:Sound("purr", 0.8)` | purr |
| [spring.luau:49](../systems/decor/src/client/Acts/spring.luau#L49) | leap | `:Sound("bounce", CROAK[frog])` | bounce |
| [spring.luau:65](../systems/decor/src/client/Acts/spring.luau#L65) | leap | `:Sound("splash", 0.7 + 0.35 * frog, 0.6)` | splash |
| [spring.luau:85](../systems/decor/src/client/Acts/spring.luau#L85) | stamp | `:Sound("press", 0.9 + 0.15 * index)` | press |
| [spring.luau:86](../systems/decor/src/client/Acts/spring.luau#L86) | stamp | `:Sound("wood", 1.2, 0.5)` | wood |
| [spring.luau:155](../systems/decor/src/client/Acts/spring.luau#L155) | stamp | `:Sound("giggle", 1.5, 0.6)` | giggle |
| [spring.luau:166](../systems/decor/src/client/Acts/spring.luau#L166) | stamp | `:Sound("splash", 0.45)` | splash |
| [spring.luau:199](../systems/decor/src/client/Acts/spring.luau#L199) | stamp | `:Sound("pop", if p.State.shy then 0.9 else 1.3 + 0.1 * index, 0.35)` | pop |
| [spring.luau:207](../systems/decor/src/client/Acts/spring.luau#L207) | stamp | `:Sound("effort", 1.2)` | effort |
| [spring.luau:228](../systems/decor/src/client/Acts/spring.luau#L228) | stamp | `:Sound("proud", 1.1)` | proud |
| [spring.luau:236](../systems/decor/src/client/Acts/spring.luau#L236) | stamp | `:Sound("squeak", 1.2 + 0.1 * (index % 3), 0.35)` | squeak |
| [spring.luau:244](../systems/decor/src/client/Acts/spring.luau#L244) | stamp | `:Sound("pop", 1.2)` | pop |
| [spring.luau:254](../systems/decor/src/client/Acts/spring.luau#L254) | stamp | `:Sound("eat", 1.1)` | eat |
| [spring.luau:255](../systems/decor/src/client/Acts/spring.luau#L255) | stamp | `:Sound("gulp", 1.1, 0.6)` | gulp |
| [spring.luau:261](../systems/decor/src/client/Acts/spring.luau#L261) | stamp | `:Sound("pop", 1.6)` | pop |
| [spring.luau:270](../systems/decor/src/client/Acts/spring.luau#L270) | stamp | `:Sound("squeak", 0.6)` | squeak |
| [spring.luau:281](../systems/decor/src/client/Acts/spring.luau#L281) | stamp | `:Sound("pop", 0.9 + 0.15 * index)` | pop |
| [spring.luau:308](../systems/decor/src/client/Acts/spring.luau#L308) | stamp | `:Sound("purr", 0.5)` | purr |
| [spring.luau:316](../systems/decor/src/client/Acts/spring.luau#L316) | stamp | `:Sound("rain", 1)` | rain |
| [spring.luau:342](../systems/decor/src/client/Acts/spring.luau#L342) | stamp | `:Sound("breath", 1.2)` | breath |
| [spring.luau:349](../systems/decor/src/client/Acts/spring.luau#L349) | stamp | `:Sound("sneeze", 1.3)` | sneeze |
| [spring.luau:359](../systems/decor/src/client/Acts/spring.luau#L359) | stamp | `:Sound("crack", 1.5, 0.6)` | crack |
| [spring.luau:365](../systems/decor/src/client/Acts/spring.luau#L365) | stamp | `:Sound("rare", 1)` | rare |
| [spring.luau:379](../systems/decor/src/client/Acts/spring.luau#L379) | stamp | `:Sound("squeak", 0.7)` | squeak |
| [spring.luau:385](../systems/decor/src/client/Acts/spring.luau#L385) | stamp | `:Sound("sneeze", 0.6)` | sneeze |
| [spring.luau:407](../systems/decor/src/client/Acts/spring.luau#L407) | stamp | `:Sound("open", 1.3)` | open |
| [spring.luau:429](../systems/decor/src/client/Acts/spring.luau#L429) | stamp | `:Sound("coin", 1.2)` | coin |
| [spring.luau:437](../systems/decor/src/client/Acts/spring.luau#L437) | stamp | `:Sound("rustle", 1.4, 0.6)` | rustle |
| [spring.luau:440](../systems/decor/src/client/Acts/spring.luau#L440) | stamp | `:Sound("whoosh", 1.2, 0.6)` | whoosh |
| [spring.luau:445](../systems/decor/src/client/Acts/spring.luau#L445) | stamp | `:Sound("wood", 0.9, 0.4)` | wood |
| [spring.luau:449](../systems/decor/src/client/Acts/spring.luau#L449) | stamp | `:Sound("surprised", 1.3, 0.6)` | surprised |
| [spring.luau:457](../systems/decor/src/client/Acts/spring.luau#L457) | stamp | `:Sound("press", 0.5)` | press |
| [spring.luau:468](../systems/decor/src/client/Acts/spring.luau#L468) | stamp | `:Sound("bump", 1.2 + 0.1 * index)` | bump |
| [spring.luau:490](../systems/decor/src/client/Acts/spring.luau#L490) | stamp | `:Sound("surprised", 1.2)` | surprised |
| [spring.luau:504](../systems/decor/src/client/Acts/spring.luau#L504) | stamp | `:Sound("squeak", 1.7, 0.6)` | squeak |
| [spring.luau:507](../systems/decor/src/client/Acts/spring.luau#L507) | stamp | `:Sound("giggle", 0.8)` | giggle |
| [spring.luau:524](../systems/decor/src/client/Acts/spring.luau#L524) | stamp | `:Sound("giggle", 0.7)` | giggle |
| [spring.luau:542](../systems/decor/src/client/Acts/spring.luau#L542) | stamp | `:Sound("rustle", 0.7)` | rustle |
| [spring.luau:547](../systems/decor/src/client/Acts/spring.luau#L547) | stamp | `:Sound("sad", 1.4, 0.6)` | sad |
| [spring.luau:554](../systems/decor/src/client/Acts/spring.luau#L554) | stamp | `:Sound("evolve", 1.3, 0.7)` | evolve |
| [spring.luau:563](../systems/decor/src/client/Acts/spring.luau#L563) | stamp | `:Sound("rustle", 0.5)` | rustle |
| [spring.luau:574](../systems/decor/src/client/Acts/spring.luau#L574) | stamp | `:Sound("squeak", 1.6)` | squeak |
| [spring.luau:601](../systems/decor/src/client/Acts/spring.luau#L601) | stamp | `:Sound("whoosh", 0.8, 0.5)` | whoosh |
| [spring.luau:611](../systems/decor/src/client/Acts/spring.luau#L611) | stamp | `:Sound("bump", 0.8 + 0.1 * index, 0.4)` | bump |
| [spring.luau:615](../systems/decor/src/client/Acts/spring.luau#L615) | stamp | `:Sound("pop", 0.9)` | pop |
| [spring.luau:627](../systems/decor/src/client/Acts/spring.luau#L627) | stamp | `:Sound("asks", 1)` | asks |
| [spring.luau:630](../systems/decor/src/client/Acts/spring.luau#L630) | stamp | `:Sound("surprised", 1.1)` | surprised |
| [spring.luau:644](../systems/decor/src/client/Acts/spring.luau#L644) | stamp | `:Sound("bounce", 0.6)` | bounce |
| [spring.luau:658](../systems/decor/src/client/Acts/spring.luau#L658) | stamp | `:Sound("thud", 1.2)` | thud |
| [spring.luau:662](../systems/decor/src/client/Acts/spring.luau#L662) | stamp | `:Sound("cheer", 1.2)` | cheer |
| [toon.luau:12](../systems/decor/src/client/Acts/toon.luau#L12) | boing | `:Sound("bounce", 1.5 - 0.05 * studs)` | bounce |
| [toon.luau:46](../systems/decor/src/client/Acts/toon.luau#L46) | press | `:Sound("bounce", 1 + 0.1 * index, 0.7)` | bounce |
| [toon.luau:53](../systems/decor/src/client/Acts/toon.luau#L53) | press | `:Sound("bounce", 0.4, 1)` | bounce |
| [toon.luau:70](../systems/decor/src/client/Acts/toon.luau#L70) | press | `:Sound("gulp", 0.7)` | gulp |
| [toon.luau:77](../systems/decor/src/client/Acts/toon.luau#L77) | press | `:Sound("giggle", 0.8)` | giggle |
| [toon.luau:96](../systems/decor/src/client/Acts/toon.luau#L96) | press | `:Sound("bang", 0.7, 0.5)` | bang |
| [toon.luau:106](../systems/decor/src/client/Acts/toon.luau#L106) | press | `:Sound("sad")` | sad |
| [toon.luau:112](../systems/decor/src/client/Acts/toon.luau#L112) | press | `:Sound("splash")` | splash |
| [toon.luau:126](../systems/decor/src/client/Acts/toon.luau#L126) | press | `:Sound("gulp", 0.6)` | gulp |
| [toon.luau:134](../systems/decor/src/client/Acts/toon.luau#L134) | press | `:Sound("burp", 0.7)` | burp |
| [toon.luau:143](../systems/decor/src/client/Acts/toon.luau#L143) | press | `:Sound("splash")` | splash |
| [toon.luau:155](../systems/decor/src/client/Acts/toon.luau#L155) | press | `:Sound("rain", 1, 0.5)` | rain |
| [toon.luau:171](../systems/decor/src/client/Acts/toon.luau#L171) | press | `:Sound("creak", 1.2 + 0.2 * index, 0.5)` | creak |
| [toon.luau:181](../systems/decor/src/client/Acts/toon.luau#L181) | press | `:Sound("squeak", 1.3)` | squeak |
| [toon.luau:182](../systems/decor/src/client/Acts/toon.luau#L182) | press | `:Sound("bounce", 1.2)` | bounce |
| [toon.luau:215](../systems/decor/src/client/Acts/toon.luau#L215) | press | `:Sound("eat")` | eat |
| [toon.luau:221](../systems/decor/src/client/Acts/toon.luau#L221) | press | `:Sound("pop")` | pop |
| [toon.luau:229](../systems/decor/src/client/Acts/toon.luau#L229) | press | `:Sound("gulp", 0.5)` | gulp |
| [toon.luau:243](../systems/decor/src/client/Acts/toon.luau#L243) | press | `:Sound("charge", 1.3, 0.6)` | charge |
| [toon.luau:247](../systems/decor/src/client/Acts/toon.luau#L247) | press | `:Sound("bang", 1.4, 0.7)` | bang |
| [toon.luau:281](../systems/decor/src/client/Acts/toon.luau#L281) | press | `:Sound("bang", 0.7)` | bang |
| [toon.luau:292](../systems/decor/src/client/Acts/toon.luau#L292) | press | `:Sound("whoosh")` | whoosh |
| [toon.luau:308](../systems/decor/src/client/Acts/toon.luau#L308) | press | `:Sound("ready")` | ready |
| [toon.luau:317](../systems/decor/src/client/Acts/toon.luau#L317) | press | `:Sound("creak", 0.6)` | creak |
| [toon.luau:325](../systems/decor/src/client/Acts/toon.luau#L325) | press | `:Sound("breath", 1.2)` | breath |
| [toon.luau:330](../systems/decor/src/client/Acts/toon.luau#L330) | press | `:Sound("sneeze", 0.9)` | sneeze |
| [toon.luau:349](../systems/decor/src/client/Acts/toon.luau#L349) | press | `:Sound("rustle", 0.6)` | rustle |
| [toon.luau:352](../systems/decor/src/client/Acts/toon.luau#L352) | press | `:Sound("sneeze", 0.7)` | sneeze |
| [toon.luau:368](../systems/decor/src/client/Acts/toon.luau#L368) | press | `:Sound("slide", 1.3)` | slide |
| [toon.luau:381](../systems/decor/src/client/Acts/toon.luau#L381) | press | `:Sound("pop", 0.7)` | pop |
| [toon.luau:390](../systems/decor/src/client/Acts/toon.luau#L390) | press | `:Sound("pop", 0.4)` | pop |
| [toon.luau:413](../systems/decor/src/client/Acts/toon.luau#L413) | press | `:Sound("bell", 1.4)` | bell |
| [toon.luau:424](../systems/decor/src/client/Acts/toon.luau#L424) | press | `:Sound("bell", 1.1)` | bell |
| [toon.luau:435](../systems/decor/src/client/Acts/toon.luau#L435) | press | `:Sound("squeak", 1.4)` | squeak |
| [toon.luau:446](../systems/decor/src/client/Acts/toon.luau#L446) | press | `:Sound("bell", 0.5, 1)` | bell |
| [toon.luau:458](../systems/decor/src/client/Acts/toon.luau#L458) | press | `:Sound("bell", 0.3, 1)` | bell |
| [toon.luau:459](../systems/decor/src/client/Acts/toon.luau#L459) | press | `:Sound("bang", 0.5, 0.6)` | bang |
| [Chest.luau:70](../systems/decor/src/client/Screens/Chest.luau#L70) |  | `Sound:Play("unlock", { pitch = 1.1 })` | unlock |
| [Build.luau:229](../systems/decor/src/client/World/Build.luau#L229) | Build:_aim | `Sound:Play("tick", { pitch = 1.1 + 0.02 * ((x + z) % 5), volume = 0.4 })` | tick |
| [Build.luau:230](../systems/decor/src/client/World/Build.luau#L230) | Build:_aim | `Buzz("light")` |  |
| [Build.luau:259](../systems/decor/src/client/World/Build.luau#L259) | Build:_lift | `:Sound("pick")` | pick |
| [Build.luau:340](../systems/decor/src/client/World/Build.luau#L340) | Build:Turn | `Sound:Play("whoosh", { pitch = 1.5, volume = 0.4 })` | whoosh |
| [Build.luau:371](../systems/decor/src/client/World/Build.luau#L371) | Build:Put | `Buzz("medium")` |  |
| [Build.luau:411](../systems/decor/src/client/World/Build.luau#L411) | Build:Away | `:Sound("pop", 0.7)` | pop |
| [Piece.luau:18](../systems/decor/src/client/World/Piece.luau#L18) |  | `:Sound(name, pitch?, volume?)` |  |
| [Piece.luau:223](../systems/decor/src/client/World/Piece.luau#L223) | Piece:Sound | `Sound:Play(name, { at = place(self, nil), pitch = pitch, volume = volume })` |  |
| [Piece.luau:229](../systems/decor/src/client/World/Piece.luau#L229) | Piece:Note | `Sound:Note(step, { volume = 0.7 })` |  |
| [Piece.luau:304](../systems/decor/src/client/World/Piece.luau#L304) | Piece:Flat | `:Sound("bounce", 0.8)` | bounce |
| [Piece.luau:326](../systems/decor/src/client/World/Piece.luau#L326) | Piece:Touch | `:Sound("squeak", 0.7)` | squeak |
| [Troupe.luau:263](../systems/decor/src/client/World/Troupe.luau#L263) | Troupe:Pop | `:Sound("land", 1.2, 0.6)` | land |
| [Troupe.luau:264](../systems/decor/src/client/World/Troupe.luau#L264) | Troupe:Pop | `:Sound("pop", 0.9)` | pop |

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
| [Board.luau:177](../systems/eggs/src/client/World/Board.luau#L177) | Board:Poke | `Sound:Play("bounce", { volume = 0.5, pitch = 1.3 })` | bounce |
| [Board.luau:178](../systems/eggs/src/client/World/Board.luau#L178) | Board:Poke | `Sound:Note((table.find(Coats.List, row) or 1) - 1)` |  |
| [Board.luau:179](../systems/eggs/src/client/World/Board.luau#L179) | Board:Poke | `Buzz("light")` |  |
| [Board.luau:188](../systems/eggs/src/client/World/Board.luau#L188) | Board:Ahead | `Sound:Play("tick", { pitch = 0.8 + 0.15 * to })` | tick |
| [Board.luau:189](../systems/eggs/src/client/World/Board.luau#L189) | Board:Ahead | `Sound:Play("tap", { pitch = 0.9 + 0.1 * to })` | tap |
| [Board.luau:190](../systems/eggs/src/client/World/Board.luau#L190) | Board:Ahead | `Buzz("light")` |  |
| [Board.luau:428](../systems/eggs/src/client/World/Board.luau#L428) | Board:Step | `Sound:Play("tick", { pitch = 0.7, volume = 0.6 })` | tick |
| [Cell.luau:93](../systems/eggs/src/client/World/Cell.luau#L93) | Cell:Fill | `Sound:Play("tick", { pitch = 2 ^ (self._lit / 12), volume = 0.7 })` | tick |
| [Egg.luau:124](../systems/eggs/src/client/World/Egg.luau#L124) | Egg:Hiccup | `Sound:Play("pop", { at = self.Host, pitch = 1.7 - 0.2 * self.Size, volume = 0.5 })` | pop |
| [Egg.luau:149](../systems/eggs/src/client/World/Egg.luau#L149) | Egg:Touch | `Sound:Play("squeak", { at = self.Host, pitch = 1.5 - 0.15 * self.Size, volume = 0...)` | squeak |
| [Egg.luau:150](../systems/eggs/src/client/World/Egg.luau#L150) | Egg:Touch | `Buzz("light")` |  |
| [Egg.luau:158](../systems/eggs/src/client/World/Egg.luau#L158) | Egg:_whim | `Sound:Play( "wobble", { at = self.Host, pitch = 1.35 - 0.12 * self.Size, volume =...)` | wobble |
| [Egg.luau:170](../systems/eggs/src/client/World/Egg.luau#L170) | Egg:_whim | `Sound:Play("purr", { at = self.Host, pitch = 1.6, volume = 0.35 })` | purr |
| [Egg.luau:238](../systems/eggs/src/client/World/Egg.luau#L238) | Egg:Charge | `Sound:Play("charge", { at = self.Host })` | charge |
| [Hatch.luau:584](../systems/eggs/src/client/World/Hatch.luau#L584) | Hatch:_crack | `Moment( "crack", egg.Host, { size = egg.Scale * (0.7 + 0.25 * level), pitch =...)` | crack, hatch |
| [Hatch.luau:622](../systems/eggs/src/client/World/Hatch.luau#L622) | Hatch:_light | `Sound:Play("charge", { at = egg.Host, pitch = 0.9 + 0.12 * shell.rarity })` | charge |
| [Hatch.luau:634](../systems/eggs/src/client/World/Hatch.luau#L634) | Hatch:_light | `Moment("legendary", egg.Host.Position, { colour = rarity.colour, size = 1.3 })` | breath, legendary |
| [Hatch.luau:672](../systems/eggs/src/client/World/Hatch.luau#L672) | Hatch:_open | `Moment("hatch", middle, { size = 0.7 * scale + 0.2, colour = rarity.colour })` | ? |
| [Hatch.luau:730](../systems/eggs/src/client/World/Hatch.luau#L730) | Hatch:_speak | `Sound:Voice(show.shell.line, "surprised", { kg = Laws.NEWBORN_KG, at = if body and...)` |  |
| [Hatch.luau:836](../systems/eggs/src/client/World/Hatch.luau#L836) | Endings.hat | `Sound:Play("pop", { at = lid.Host, pitch = 1.2 })` | pop |
| [Hatch.luau:842](../systems/eggs/src/client/World/Hatch.luau#L842) | Endings.hat | `Sound:Play("flick", { at = lid.Host })` | flick |
| [Hatch.luau:856](../systems/eggs/src/client/World/Hatch.luau#L856) | Endings.roll | `Sound:Play("roll", { at = cup.Host })` | roll |
| [Hatch.luau:884](../systems/eggs/src/client/World/Hatch.luau#L884) | Endings.back | `Sound:Play("sneeze", { at = body:Anchor("head"), pitch = 1.2 })` | sneeze |
| [Hatch.luau:914](../systems/eggs/src/client/World/Hatch.luau#L914) | Endings.spin | `Sound:Play("spin", { at = lid.Host })` | spin |
| [Hatch.luau:942](../systems/eggs/src/client/World/Hatch.luau#L942) | Hatch:_finish | `Sound:Play("flick", { at = show.lid.Host })` | flick |
| [Hatch.luau:1023](../systems/eggs/src/client/World/Hatch.luau#L1023) | States.roll | `Sound:Play( "bounce", { at = egg.Host, pitch = 1.2 - 0.1 * egg.Size + 0.1 * bounc...)` | bounce |
| [Hatch.luau:1039](../systems/eggs/src/client/World/Hatch.luau#L1039) | States.roll | `Sound:Play("rustle", { at = egg.Host })` | rustle |
| [Hatch.luau:1079](../systems/eggs/src/client/World/Hatch.luau#L1079) | States.sit | `Sound:Play("poof", { at = egg.Host.Position })` | poof |
| [Hatch.luau:1093](../systems/eggs/src/client/World/Hatch.luau#L1093) | States.glow | `Moment("rare", egg.Host.Position, { colour = Lines.Rarities[3].colour, size =...)` | breath, rare |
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
| [init.luau:174](../systems/eggs/src/client/init.luau#L174) | arrive | `Sound:Play("pop")` | pop |

## flight

| where | in | call | sound |
|---|---|---|---|
| [Act.luau:37](../systems/flight/src/client/Tricks/Act.luau#L37) |  | `:Sound(name, pitch?, volume?)` |  |
| [Act.luau:192](../systems/flight/src/client/Tricks/Act.luau#L192) | Act:Do | `Sound:Voice(self.line.id, says, { kg = self._t.kg(self.line.id), volume = 0.8 })` |  |
| [Act.luau:382](../systems/flight/src/client/Tricks/Act.luau#L382) | Act:Sound | `Sound:Play(name, { pitch = (pitch or 1) * PITCH[self.k], volume = volume or 0.9 })` |  |
| [Duets.luau:15](../systems/flight/src/client/Tricks/Duets.luau#L15) |  | `:Sound(name, pitch?, volume?)` |  |
| [Duets.luau:144](../systems/flight/src/client/Tricks/Duets.luau#L144) | Finale:Sound | `Sound:Play(name, { pitch = pitch or 1, volume = volume or 0.8 })` |  |
| [Duets.luau:229](../systems/flight/src/client/Tricks/Duets.luau#L229) | spin | `:Sound("yawn", 0.7)` | yawn |
| [Duets.luau:232](../systems/flight/src/client/Tricks/Duets.luau#L232) | spin | `:Sound("sneeze", 0.7)` | sneeze |
| [Duets.luau:233](../systems/flight/src/client/Tricks/Duets.luau#L233) | spin | `:Sound("thunder")` | thunder |
| [Duets.luau:269](../systems/flight/src/client/Tricks/Duets.luau#L269) | spin | `:Sound("pop", 0.7)` | pop |
| [Duets.luau:310](../systems/flight/src/client/Tricks/Duets.luau#L310) | spin | `:Sound("whoosh", 0.6)` | whoosh |
| [Duets.luau:312](../systems/flight/src/client/Tricks/Duets.luau#L312) | spin | `:Sound("rustle", 1.2)` | rustle |
| [Duets.luau:353](../systems/flight/src/client/Tricks/Duets.luau#L353) | spin | `:Sound("tick", 0.7)` | tick |
| [Duets.luau:354](../systems/flight/src/client/Tricks/Duets.luau#L354) | spin | `:Sound("perfect")` | perfect |
| [Duets.luau:390](../systems/flight/src/client/Tricks/Duets.luau#L390) | spin | `:Sound("gulp", 0.6)` | gulp |
| [Duets.luau:392](../systems/flight/src/client/Tricks/Duets.luau#L392) | spin | `:Sound("burp", 0.55)` | burp |
| [Duets.luau:440](../systems/flight/src/client/Tricks/Duets.luau#L440) | spin | `:Sound("bounce", 0.8)` | bounce |
| [Duets.luau:443](../systems/flight/src/client/Tricks/Duets.luau#L443) | spin | `:Sound("bounce", 0.55)` | bounce |
| [Duets.luau:444](../systems/flight/src/client/Tricks/Duets.luau#L444) | spin | `:Sound("release")` | release |
| [Duets.luau:492](../systems/flight/src/client/Tricks/Duets.luau#L492) | spin | `:Sound("squeak", 0.8)` | squeak |
| [Duets.luau:494](../systems/flight/src/client/Tricks/Duets.luau#L494) | spin | `:Sound("pop", 0.5)` | pop |
| [Duets.luau:495](../systems/flight/src/client/Tricks/Duets.luau#L495) | spin | `:Sound("splash")` | splash |
| [Duets.luau:533](../systems/flight/src/client/Tricks/Duets.luau#L533) | spin | `:Sound("squeak", 1)` | squeak |
| [Duets.luau:535](../systems/flight/src/client/Tricks/Duets.luau#L535) | spin | `:Sound("squeak", 1.5)` | squeak |
| [Duets.luau:536](../systems/flight/src/client/Tricks/Duets.luau#L536) | spin | `:Sound("splash")` | splash |
| [Duets.luau:556](../systems/flight/src/client/Tricks/Duets.luau#L556) | spin | `:Sound("thunder", 1.5, 0.5)` | thunder |
| [Duets.luau:573](../systems/flight/src/client/Tricks/Duets.luau#L573) | spin | `:Sound("pop", 1.1 + index * 0.1, 0.7)` | pop |
| [Duets.luau:578](../systems/flight/src/client/Tricks/Duets.luau#L578) | spin | `:Sound("release")` | release |
| [Duets.luau:615](../systems/flight/src/client/Tricks/Duets.luau#L615) | spin | `:Sound("whoosh", 0.8)` | whoosh |
| [Duets.luau:617](../systems/flight/src/client/Tricks/Duets.luau#L617) | spin | `:Sound("yawn", 1.6, 0.4)` | yawn |
| [Duets.luau:620](../systems/flight/src/client/Tricks/Duets.luau#L620) | spin | `:Sound("crack", 1.3, 0.6)` | crack |
| [Duets.luau:657](../systems/flight/src/client/Tricks/Duets.luau#L657) | spin | `:Sound("wood", 0.5)` | wood |
| [Duets.luau:659](../systems/flight/src/client/Tricks/Duets.luau#L659) | spin | `:Sound("shatter", 1.2, 0.6)` | shatter |
| [Duets.luau:660](../systems/flight/src/client/Tricks/Duets.luau#L660) | spin | `:Sound("wood", 1.2)` | wood |
| [Duets.luau:703](../systems/flight/src/client/Tricks/Duets.luau#L703) | spin | `:Sound("feverEnd", 1.4, 0.5)` | feverEnd |
| [Duets.luau:705](../systems/flight/src/client/Tricks/Duets.luau#L705) | spin | `:Sound("cheer")` | cheer |
| [Duets.luau:737](../systems/flight/src/client/Tricks/Duets.luau#L737) | spin | `:Sound("heart")` | heart |
| [Gifts.luau:61](../systems/flight/src/client/Tricks/Gifts.luau#L61) | alone | `Sound:Note(index + 2, { volume = 0.9 })` |  |
| [aurowl.luau:28](../systems/flight/src/client/Tricks/aurowl.luau#L28) |  | `:Sound("page", 1 + index * 0.06, 0.5)` | page |
| [batterfly.luau:15](../systems/flight/src/client/Tricks/batterfly.luau#L15) |  | `:Sound("trick.echo", 1.3 - index * 0.15, 1 - index * 0.25)` | trick.echo |
| [batterfly.luau:45](../systems/flight/src/client/Tricks/batterfly.luau#L45) |  | `:Sound("trick.echo", 0.6)` | trick.echo |
| [boolet.luau:10](../systems/flight/src/client/Tricks/boolet.luau#L10) |  | `:Sound("trick.bubble", 0.7)` | trick.bubble |
| [boolet.luau:57](../systems/flight/src/client/Tricks/boolet.luau#L57) |  | `:Sound("trick.bubble", 1.5, 0.6)` | trick.bubble |
| [brassling.luau:10](../systems/flight/src/client/Tricks/brassling.luau#L10) |  | `:Sound("trick.cloud", 0.7)` | trick.cloud |
| [brassling.luau:32](../systems/flight/src/client/Tricks/brassling.luau#L32) |  | `:Sound("tick", 1.4 - index * 0.25, 0.9)` | tick |
| [bubblin.luau:23](../systems/flight/src/client/Tricks/bubblin.luau#L23) |  | `:Sound("tap", 0.8 + big * 0.9, 0.4)` | tap |
| [bubblin.luau:31](../systems/flight/src/client/Tricks/bubblin.luau#L31) |  | `:Sound("splat")` | splat |
| [bubblin.luau:73](../systems/flight/src/client/Tricks/bubblin.luau#L73) |  | `:Sound("tap", 1.5)` | tap |
| [castlet.luau:12](../systems/flight/src/client/Tricks/castlet.luau#L12) |  | `:Sound("bump")` | bump |
| [castlet.luau:31](../systems/flight/src/client/Tricks/castlet.luau#L31) |  | `:Sound("chain")` | chain |
| [castlet.luau:79](../systems/flight/src/client/Tricks/castlet.luau#L79) |  | `:Sound("bump")` | bump |
| [cindlet.luau:12](../systems/flight/src/client/Tricks/cindlet.luau#L12) |  | `:Sound("trick.updraft", 1.1 + index * 0.15, 0.4)` | trick.updraft |
| [drizzlet.luau:34](../systems/flight/src/client/Tricks/drizzlet.luau#L34) |  | `:Sound("chain")` | chain |
| [eclipsette.luau:26](../systems/flight/src/client/Tricks/eclipsette.luau#L26) |  | `:Sound("clink")` | clink |
| [floelet.luau:32](../systems/flight/src/client/Tricks/floelet.luau#L32) |  | `:Sound("trick.float", 0.8)` | trick.float |
| [frostfly.luau:11](../systems/flight/src/client/Tricks/frostfly.luau#L11) |  | `:Sound("shatter", 1.4)` | shatter |
| [frostfly.luau:19](../systems/flight/src/client/Tricks/frostfly.luau#L19) |  | `:Sound("clink", 1.2)` | clink |
| [gravitoad.luau:32](../systems/flight/src/client/Tricks/gravitoad.luau#L32) |  | `:Sound("gulp", 1 + index * 0.1, 0.7)` | gulp |
| [gulperling.luau:39](../systems/flight/src/client/Tricks/gulperling.luau#L39) |  | `:Sound("gulp", 1.3, 0.4)` | gulp |
| [gulperling.luau:44](../systems/flight/src/client/Tricks/gulperling.luau#L44) |  | `:Sound("burp", if s.k == 1 then 1.6 else 0.8)` | burp |
| [init.luau:229](../systems/flight/src/client/Tricks/init.luau#L229) | Tricks:Start | `:Sound(if self:_has(own) then own else "trick." .. row.trick)` | trick. |
| [init.luau:359](../systems/flight/src/client/Tricks/init.luau#L359) | Tricks:_play | `Sound:Play("tap", { pitch = 1.4 })` | tap |
| [inklet.luau:43](../systems/flight/src/client/Tricks/inklet.luau#L43) |  | `:Sound("chain")` | chain |
| [jellow.luau:15](../systems/flight/src/client/Tricks/jellow.luau#L15) |  | `:Sound("jump", 0.8 + index * 0.2, 0.7)` | jump |
| [lanternling.luau:14](../systems/flight/src/client/Tricks/lanternling.luau#L14) |  | `:Sound("gulp")` | gulp |
| [lodebug.luau:49](../systems/flight/src/client/Tricks/lodebug.luau#L49) |  | `:Sound("clink", 0.7, 1)` | clink |
| [mochibun.luau:8](../systems/flight/src/client/Tricks/mochibun.luau#L8) |  | `:Sound("yawn", 1.2)` | yawn |
| [mochibun.luau:42](../systems/flight/src/client/Tricks/mochibun.luau#L42) |  | `:Sound("bump", 1.4)` | bump |
| [mossbun.luau:23](../systems/flight/src/client/Tricks/mossbun.luau#L23) |  | `:Sound("trick.bloom", 1.2)` | trick.bloom |
| [mudpuff.luau:29](../systems/flight/src/client/Tricks/mudpuff.luau#L29) |  | `:Sound("splat", 1.3, 0.6)` | splat |
| [mudpuff.luau:40](../systems/flight/src/client/Tricks/mudpuff.luau#L40) |  | `:Sound("chain")` | chain |
| [nullkit.luau:12](../systems/flight/src/client/Tricks/nullkit.luau#L12) |  | `:Sound("trick.blackhole", 0.8)` | trick.blackhole |
| [nullkit.luau:15](../systems/flight/src/client/Tricks/nullkit.luau#L15) |  | `:Sound("jump")` | jump |
| [orbiton.luau:38](../systems/flight/src/client/Tricks/orbiton.luau#L38) |  | `:Sound("clink")` | clink |
| [orbiton.luau:42](../systems/flight/src/client/Tricks/orbiton.luau#L42) |  | `:Sound("whoosh")` | whoosh |
| [pebblet.luau:11](../systems/flight/src/client/Tricks/pebblet.luau#L11) |  | `:Sound("wobble")` | wobble |
| [pebblet.luau:41](../systems/flight/src/client/Tricks/pebblet.luau#L41) |  | `:Sound("wood")` | wood |
| [pebblet.luau:42](../systems/flight/src/client/Tricks/pebblet.luau#L42) |  | `:Sound("bump", 1.3)` | bump |
| [pebblet.luau:51](../systems/flight/src/client/Tricks/pebblet.luau#L51) |  | `:Sound("tap", 0.7)` | tap |
| [pebblet.luau:68](../systems/flight/src/client/Tricks/pebblet.luau#L68) |  | `:Sound("wood", 1.2, 0.8)` | wood |
| [prismite.luau:17](../systems/flight/src/client/Tricks/prismite.luau#L17) |  | `:Sound("clink", 1.3)` | clink |
| [scarabit.luau:17](../systems/flight/src/client/Tricks/scarabit.luau#L17) |  | `:Sound("bump")` | bump |
| [scarabit.luau:23](../systems/flight/src/client/Tricks/scarabit.luau#L23) |  | `:Sound("jump")` | jump |
| [silklet.luau:38](../systems/flight/src/client/Tricks/silklet.luau#L38) |  | `:Sound("chain")` | chain |
| [tempestray.luau:20](../systems/flight/src/client/Tricks/tempestray.luau#L20) |  | `:Sound("tap")` | tap |
| [tempestray.luau:26](../systems/flight/src/client/Tricks/tempestray.luau#L26) |  | `:Sound("thunder", 1, 0.8)` | thunder |
| [tinselkit.luau:31](../systems/flight/src/client/Tricks/tinselkit.luau#L31) |  | `:Sound("trick.echo", 1.1)` | trick.echo |
| [twinklet.luau:19](../systems/flight/src/client/Tricks/twinklet.luau#L19) |  | `:Sound("tick", 1.6, 0.5)` | tick |
| [wyrmlet.luau:7](../systems/flight/src/client/Tricks/wyrmlet.luau#L7) |  | `:Sound("fall", 1, 0.6)` | fall |
| [wyrmlet.luau:30](../systems/flight/src/client/Tricks/wyrmlet.luau#L30) |  | `:Sound("bump", 0.6, 1)` | bump |
| [wyrmlet.luau:43](../systems/flight/src/client/Tricks/wyrmlet.luau#L43) |  | `:Sound("jump")` | jump |
| [wyrmlet.luau:58](../systems/flight/src/client/Tricks/wyrmlet.luau#L58) |  | `:Sound("clink", 0.6, 1)` | clink |
| [yetikit.luau:24](../systems/flight/src/client/Tricks/yetikit.luau#L24) |  | `:Sound("splat", 0.8)` | splat |
| [yetikit.luau:63](../systems/flight/src/client/Tricks/yetikit.luau#L63) |  | `:Sound("splat", 1.2, 0.8)` | splat |
| [Smash.luau:139](../systems/flight/src/client/World/Smash.luau#L139) | Smash:_cue | `Sound:Play(row.sound, { pitch = row.pitch or 1, volume = 0.9 })` |  |
| [Smash.luau:185](../systems/flight/src/client/World/Smash.luau#L185) | Smash:Step | `:_cue(way.cue[self._done])` |  |
| [init.luau:368](../systems/flight/src/client/init.luau#L368) | fever | `Moment("fever", flight.flyer.Middle().Position, { ride = scarf, stream = back...)` | fever, floor |
| [init.luau:369](../systems/flight/src/client/init.luau#L369) | fever | `Band:Energy(1)` |  |
| [init.luau:379](../systems/flight/src/client/init.luau#L379) | fever | `Band:Energy(0.7)` |  |
| [init.luau:380](../systems/flight/src/client/init.luau#L380) | fever | `Sound:Play("feverEnd")` | feverEnd |
| [init.luau:394](../systems/flight/src/client/init.luau#L394) | event | `Sound:Note(min(tally.chain + flight.streak % 8, LOUDEST), { volume = 0.8, grid = ...)` |  |
| [init.luau:401](../systems/flight/src/client/init.luau#L401) | event | `Sound:Play("ring", { pitch = 1 + 0.045 * (tally.chain % 10) })` | ring |
| [init.luau:402](../systems/flight/src/client/init.luau#L402) | event | `Sound:Note(min(tally.chain + 2, LOUDEST), { volume = 1 })` |  |
| [init.luau:403](../systems/flight/src/client/init.luau#L403) | event | `Buzz("light")` |  |
| [init.luau:416](../systems/flight/src/client/init.luau#L416) | event | `Sound:Play("miss")` | miss |
| [init.luau:423](../systems/flight/src/client/init.luau#L423) | event | `Moment("hazard", at)` | bump, bang, launch |
| [init.luau:425](../systems/flight/src/client/init.luau#L425) | event | `Sound:Play("wobble")` | wobble |
| [init.luau:437](../systems/flight/src/client/init.luau#L437) | event | `Sound:Play(if what == "smash" then "shatter" else "pop")` | shatter, pop |
| [init.luau:439](../systems/flight/src/client/init.luau#L439) | event | `Buzz("medium")` |  |
| [init.luau:445](../systems/flight/src/client/init.luau#L445) | event | `Sound:Note(tally.glow + 3, { volume = 1 })` |  |
| [init.luau:446](../systems/flight/src/client/init.luau#L446) | event | `Buzz("light")` |  |
| [init.luau:452](../systems/flight/src/client/init.luau#L452) | event | `Sound:Play("weather")` | weather |
| [init.luau:455](../systems/flight/src/client/init.luau#L455) | event | `Buzz("medium")` |  |
| [init.luau:477](../systems/flight/src/client/init.luau#L477) | Flight._trick | `Buzz("medium")` |  |
| [init.luau:642](../systems/flight/src/client/init.luau#L642) | rules | `Sound:Play("rule")` | rule |
| [init.luau:681](../systems/flight/src/client/init.luau#L681) | gauges | `Sound:Play("ready")` | ready |
| [init.luau:704](../systems/flight/src/client/init.luau#L704) | fly | `Sound:Play("pop")` | pop |
| [init.luau:822](../systems/flight/src/client/init.luau#L822) | rocket | `Band:Hush({ roll = 0.5 })` |  |
| [init.luau:839](../systems/flight/src/client/init.luau#L839) | record | `Moment("record", at)` | record |
| [init.luau:848](../systems/flight/src/client/init.luau#L848) | best | `Sound:Play("perfect")` | perfect |
| [init.luau:850](../systems/flight/src/client/init.luau#L850) | best | `Buzz("light")` |  |
| [init.luau:861](../systems/flight/src/client/init.luau#L861) | ladder | `Band:Hush({ chord = true })` |  |
| [init.luau:862](../systems/flight/src/client/init.luau#L862) | ladder | `Sound:Play("breath")` | breath |
| [init.luau:909](../systems/flight/src/client/init.luau#L909) | gift | `Band:Hush({ roll = GIFT + quiet })` |  |
| [init.luau:910](../systems/flight/src/client/init.luau#L910) | gift | `Sound:Play("breath")` | breath |
| [init.luau:936](../systems/flight/src/client/init.luau#L936) | giving | `Sound:Play("clunk", { pitch = 1.3, volume = 0.7 })` | clunk |
| [init.luau:939](../systems/flight/src/client/init.luau#L939) | giving | `Buzz("light")` |  |
| [init.luau:967](../systems/flight/src/client/init.luau#L967) | topping | `Sound:Play("rocket", { pitch = 0.8 + 0.05 * rung })` | rocket |
| [init.luau:968](../systems/flight/src/client/init.luau#L968) | topping | `Sound:Note(rung + 1, { volume = 1 })` |  |
| [init.luau:969](../systems/flight/src/client/init.luau#L969) | topping | `Buzz("light")` |  |
| [init.luau:1141](../systems/flight/src/client/init.luau#L1141) | Flight._dive | `Sound:Play("whoosh")` | whoosh |
| [init.luau:1142](../systems/flight/src/client/init.luau#L1142) | Flight._dive | `Band:Bang()` |  |
| [init.luau:1143](../systems/flight/src/client/init.luau#L1143) | Flight._dive | `Band:Energy(0.7)` |  |
| [init.luau:1144](../systems/flight/src/client/init.luau#L1144) | Flight._dive | `Buzz("medium")` |  |
| [init.luau:1182](../systems/flight/src/client/init.luau#L1182) | canopy | `Sound:Play("parachute")` | parachute |
| [init.luau:1185](../systems/flight/src/client/init.luau#L1185) | canopy | `Buzz("medium")` |  |
| [init.luau:1217](../systems/flight/src/client/init.luau#L1217) | diving | `Sound:Play("clunk")` | clunk |
| [init.luau:1218](../systems/flight/src/client/init.luau#L1218) | diving | `Sound:Play("fall", { volume = 0.5 })` | fall |
| [init.luau:1248](../systems/flight/src/client/init.luau#L1248) | diving | `Sound:Play("aim", { pitch = AIM[beat] })` | aim |
| [init.luau:1281](../systems/flight/src/client/init.luau#L1281) | tapped | `Sound:Play("tap")` | tap |
| [init.luau:1291](../systems/flight/src/client/init.luau#L1291) | bullseye | `Moment("bullseye", at)` | bullseye |
| [init.luau:1296](../systems/flight/src/client/init.luau#L1296) | bullseye | `Sound:Play("near")` | near |
| [init.luau:1311](../systems/flight/src/client/init.luau#L1311) | land | `Moment("land.light", spot.Position)` | land |
| [init.luau:1481](../systems/flight/src/client/init.luau#L1481) | home | `Band:Resume()` |  |
| [init.luau:1482](../systems/flight/src/client/init.luau#L1482) | home | `Band:Energy(0.1)` |  |
| [init.luau:1766](../systems/flight/src/client/init.luau#L1766) | Flight:Begin | `Band:Energy(0.7)` |  |
| [init.luau:1797](../systems/flight/src/client/init.luau#L1797) | Flight:Answer | `Sound:Play("rewind")` | rewind |
| [init.luau:1873](../systems/flight/src/client/init.luau#L1873) | Flight._sum | `Sound:Play("tally")` | tally |
| [init.luau:1875](../systems/flight/src/client/init.luau#L1875) | Flight._sum | `Sound:Play(if all then "fanfare" else "tally", { pitch = if all then 1 else 1.12 ...)` | fanfare, tally |

## hero

| where | in | call | sound |
|---|---|---|---|
| [starstorm.luau:384](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L384) |  | `:Sound("breath")` | breath |
| [starstorm.luau:392](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L392) |  | `:Sound("charge")` | charge |
| [starstorm.luau:408](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L408) |  | `:Sound("whoosh")` | whoosh |
| [starstorm.luau:438](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L438) |  | `:Sound("legendary")` | legendary |
| [starstorm.luau:439](../systems/hero/src/shared/Wear/awakening/starstorm.luau#L439) |  | `:Sound("thunder")` | thunder |

## hero_fx

| where | in | call | sound |
|---|---|---|---|
| [surge.luau:700](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L700) | piece.stop | `:Sound("deflate")` | deflate |
| [surge.luau:707](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L707) | piece.stop | `:Sound("whoosh")` | whoosh |
| [surge.luau:720](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L720) | piece.stop | `:Sound("creak")` | creak |
| [surge.luau:726](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L726) | piece.stop | `:Sound("growl")` | growl |
| [surge.luau:734](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L734) | piece.stop | `:Sound("flick")` | flick |
| [surge.luau:743](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L743) | piece.stop | `:Sound("charge")` | charge |
| [surge.luau:750](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L750) | piece.stop | `:Sound("breath")` | breath |
| [surge.luau:764](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L764) | piece.stop | `:Sound("fanfare")` | fanfare |
| [surge.luau:765](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L765) | piece.stop | `:Sound("fire")` | fire |
| [surge.luau:776](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L776) | piece.stop | `:Sound("cheer")` | cheer |
| [surge.luau:782](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L782) | piece.stop | `:Sound("breath")` | breath |
| [surge.luau:792](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L792) | piece.stop | `:Sound("gust")` | gust |
| [surge.luau:801](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L801) | piece.stop | `:Sound("fire")` | fire |
| [surge.luau:802](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L802) | piece.stop | `:Sound("giggle")` | giggle |
| [surge.luau:810](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L810) | piece.stop | `:Sound("whoosh")` | whoosh |
| [surge.luau:830](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L830) | awake | `:Sound("charge")` | charge |
| [surge.luau:840](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L840) | awake | `:Sound("fire")` | fire |
| [surge.luau:841](../systems/hero_fx/src/shared/Wear/awakening/surge.luau#L841) | awake | `:Sound("pop")` | pop |
| [surge.luau:142](../systems/hero_fx/src/shared/Wear/entrance/surge.luau#L142) | cap | `Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })` |  |

## hero_studio

| where | in | call | sound |
|---|---|---|---|
| [First.luau:105](../systems/hero_studio/src/client/Screens/First.luau#L105) | starts | `Sound:Play("pop")` | pop |
| [First.luau:106](../systems/hero_studio/src/client/Screens/First.luau#L106) | starts | `Buzz("light")` |  |
| [First.luau:183](../systems/hero_studio/src/client/Screens/First.luau#L183) | starts | `Sound:Play("pop")` | pop |
| [Studio.luau:146](../systems/hero_studio/src/client/Screens/Studio.luau#L146) | hex | `Sound:Play("nope")` | nope |
| [Studio.luau:171](../systems/hero_studio/src/client/Screens/Studio.luau#L171) | hex | `Sound:Play( if what == "colour" then "splash" elseif what == "off" then "gulp" el...)` | splash, gulp, pop |
| [Studio.luau:174](../systems/hero_studio/src/client/Screens/Studio.luau#L174) | hex | `Buzz("light")` |  |
| [Studio.luau:491](../systems/hero_studio/src/client/Screens/Studio.luau#L491) | hex | `Sound:Play("nope")` | nope |
| [Studio.luau:732](../systems/hero_studio/src/client/Screens/Studio.luau#L732) | hex | `Sound:Play("page")` | page |
| [Studio.luau:787](../systems/hero_studio/src/client/Screens/Studio.luau#L787) | hex | `Sound:Play("page")` | page |
| [Studio.luau:808](../systems/hero_studio/src/client/Screens/Studio.luau#L808) | hex | `Sound:Play("page")` | page |
| [Studio.luau:914](../systems/hero_studio/src/client/Screens/Studio.luau#L914) | hex | `Sound:Play("page")` | page |
| [Studio.luau:1077](../systems/hero_studio/src/client/Screens/Studio.luau#L1077) | hex | `Sound:Play("lock")` | lock |
| [Studio.luau:1088](../systems/hero_studio/src/client/Screens/Studio.luau#L1088) | hex | `Sound:Play("page")` | page |
| [Unpack.luau:105](../systems/hero_studio/src/client/Screens/Unpack.luau#L105) |  | `Sound:Play("bounce")` | bounce |
| [Unpack.luau:107](../systems/hero_studio/src/client/Screens/Unpack.luau#L107) |  | `Buzz("light")` |  |
| [Unpack.luau:111](../systems/hero_studio/src/client/Screens/Unpack.luau#L111) |  | `Sound:Play("rustle")` | rustle |
| [Unpack.luau:112](../systems/hero_studio/src/client/Screens/Unpack.luau#L112) |  | `Buzz("light")` |  |
| [Unpack.luau:117](../systems/hero_studio/src/client/Screens/Unpack.luau#L117) |  | `Sound:Play("gulp")` | gulp |
| [Unpack.luau:121](../systems/hero_studio/src/client/Screens/Unpack.luau#L121) |  | `Buzz("medium")` |  |
| [Unpack.luau:131](../systems/hero_studio/src/client/Screens/Unpack.luau#L131) |  | `Sound:Play("star")` | star |
| [Unpack.luau:132](../systems/hero_studio/src/client/Screens/Unpack.luau#L132) |  | `Buzz("heavy")` |  |
| [Unpack.luau:176](../systems/hero_studio/src/client/Screens/Unpack.luau#L176) |  | `Sound:Play("pop")` | pop |
| [Show.luau:95](../systems/hero_studio/src/client/Show.luau#L95) | Show.start | `Sound:Play("cheer", { at = Spots.STAGE.Position })` | cheer |
| [Show.luau:110](../systems/hero_studio/src/client/Show.luau#L110) | Show.start | `Sound:Play("star", { at = Spots.STAGE.Position })` | star |
| [Sky.luau:42](../systems/hero_studio/src/client/Sky.luau#L42) | Sky.start | `Sound:Play("star")` | star |
| [Sky.luau:80](../systems/hero_studio/src/client/Sky.luau#L80) | Sky.start | `Sound:Play("unlock")` | unlock |
| [Sky.luau:81](../systems/hero_studio/src/client/Sky.luau#L81) | Sky.start | `Buzz("medium")` |  |
| [init.luau:83](../systems/hero_studio/src/client/init.luau#L83) | ask | `Sound:Play(sound)` |  |
| [init.luau:127](../systems/hero_studio/src/client/init.luau#L127) | HeroStudio.Init | `Sound:Play("unlock")` | unlock |

## milestones

| where | in | call | sound |
|---|---|---|---|
| [Book.luau:163](../systems/milestones/src/client/Screens/Book.luau#L163) |  | `Sound:Play("fanfare")` | fanfare |
| [Book.luau:166](../systems/milestones/src/client/Screens/Book.luau#L166) |  | `Sound:Play("nope")` | nope |
| [Shelf.luau:312](../systems/milestones/src/client/Shelf.luau#L312) | Shelf:Step | `Sound:Play("clunk", { at = at, volume = fall.power })` | clunk |
| [init.luau:69](../systems/milestones/src/client/init.luau#L69) | news | `Sound:Play("unlock")` | unlock |
| [init.luau:70](../systems/milestones/src/client/init.luau#L70) | news | `Buzz("medium")` |  |
| [init.luau:167](../systems/milestones/src/client/init.luau#L167) | Milestones.Start | `Sound:Play("page")` | page |

## opening

| where | in | call | sound |
|---|---|---|---|
| [Beats.luau:242](../systems/opening/src/client/Beats.luau#L242) | Beats:_sit | `Sound:Play("cheer", { at = body.place.Position })` | cheer |
| [Beats.luau:351](../systems/opening/src/client/Beats.luau#L351) | Beats:_proud | `Sound:Play("purr", { at = body.place.Position, pitch = 0.45 })` | purr |
| [First.luau:103](../systems/opening/src/client/First.luau#L103) | First:Step | `Buzz("light")` |  |
| [Guide.luau:48](../systems/opening/src/client/Guide.luau#L48) | Guide:_arrive | `Sound:Play("squeak", { at = body.place.Position, volume = 0.7 })` | squeak |
| [Rain.luau:65](../systems/opening/src/client/Rain.luau#L65) | Rain:_land | `Sound:Play("splat", { at = at, pitch = self.rng:Float(1.1, 1.7), volume = 0.35 })` | splat |
| [init.luau:215](../systems/opening/src/client/init.luau#L215) | throw | `Sound:Play("yawn", { pitch = 0.45 })` | yawn |

## pets

| where | in | call | sound |
|---|---|---|---|
| [Feeding.luau:272](../systems/pets/src/client/Feeding.luau#L272) | Feeding:_empty | `Sound:Play("bell", { at = jar.Middle, pitch = 0.8 })` | bell |
| [Feeding.luau:322](../systems/pets/src/client/Feeding.luau#L322) | Feeding:_mouthful | `Sound:Note(note)` |  |
| [Feeding.luau:348](../systems/pets/src/client/Feeding.luau#L348) | Feeding:_burp | `Sound:Play("gulp", { at = body.place.Position, pitch = deep, volume = 1.4 })` | gulp |
| [Feeding.luau:349](../systems/pets/src/client/Feeding.luau#L349) | Feeding:_burp | `Sound:Play("bubble", { at = body.place.Position, pitch = deep, delay = 0.08 })` | bubble |
| [Herd.luau:643](../systems/pets/src/client/Herd.luau#L643) | Herd:_say | `Sound:Voice(entry.line, what, { kg = kg, at = entry.body:Anchor("head") })` |  |
| [Herd.luau:862](../systems/pets/src/client/Herd.luau#L862) | Herd:_twin | `Sound:Play("duet", { at = middle.Position })` | duet |
| [Jar.luau:148](../systems/pets/src/client/Jar.luau#L148) | Jar:_stream | `Sound:Play("jar", { at = top })` | jar |
| [Jar.luau:165](../systems/pets/src/client/Jar.luau#L165) | Jar:_stream | `Sound:Note(index // 2)` |  |
| [Team.luau:91](../systems/pets/src/client/Screens/Team.luau#L91) | climb | `Sound:Note(math.floor(climb(after) * 24))` |  |
| [Team.luau:93](../systems/pets/src/client/Screens/Team.luau#L93) | climb | `Sound:Play("wood", { pitch = 0.9 })` | wood |
| [Team.luau:169](../systems/pets/src/client/Screens/Team.luau#L169) | climb | `Sound:Play("pop")` | pop |
| [init.luau:420](../systems/pets/src/client/init.luau#L420) | touch | `Buzz("light")` |  |
| [init.luau:598](../systems/pets/src/client/init.luau#L598) | Pets:Gift | `Sound:Play("unwrap", { at = entry.body:Anchor("head") })` | unwrap |

## postcards

| where | in | call | sound |
|---|---|---|---|
| [Group.luau:178](../systems/postcards/src/client/Group.luau#L178) | Group:Pose | `Sound:Play("squeak", { at = self.Middle, volume = 0.7 })` | squeak |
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
| [Neighbours.luau:348](../systems/ranch/src/client/World/Neighbours.luau#L348) | Neighbours:_launch | `Sound:Play("whoosh", { at = to, volume = 0.5 })` | whoosh |
| [Neighbours.luau:424](../systems/ranch/src/client/World/Neighbours.luau#L424) | Neighbours:_greet | `Sound:Voice( line, "happy", { at = guest.body.place.Position, kg = guest.pet.kg } )` |  |
| [Odd.luau:84](../systems/ranch/src/client/World/Odd.luau#L84) | Odd.new | `Buzz("light")` |  |
| [Odd.luau:105](../systems/ranch/src/client/World/Odd.luau#L105) | Odd:_say | `Sound:Play(name, o)` |  |
| [Odd.luau:736](../systems/ranch/src/client/World/Odd.luau#L736) | THINGS.stones | `Sound:Note( TUNE[(stones.played - 1) % #TUNE + 1], { volume = 0.5, grid = 0.25 } )` |  |
| [Pile.luau:134](../systems/ranch/src/client/World/Pile.luau#L134) | Pile:Burst | `Sound:Play(if index >= 5 then "great" else "good", { at = middle })` | great, good |
| [Pile.luau:135](../systems/ranch/src/client/World/Pile.luau#L135) | Pile:Burst | `Sound:Play("pop", { at = middle, pitch = 1.25 - index * 0.06 })` | pop |
| [Pile.luau:136](../systems/ranch/src/client/World/Pile.luau#L136) | Pile:Burst | `Buzz(if index >= 5 then "medium" else "light")` |  |
| [Pile.luau:199](../systems/ranch/src/client/World/Pile.luau#L199) | Pile:_show | `Sound:Play("plink", { at = self.at.Position })` | plink |
| [Pile.luau:213](../systems/ranch/src/client/World/Pile.luau#L213) | Pile:Drip | `Sound:Play("plink", { at = self.at.Position, volume = 0.35 })` | plink |
| [Plot.luau:218](../systems/ranch/src/client/World/Plot.luau#L218) | Plot:Socks | `Sound:Play("gust", { at = at })` | gust |
| [Plot.luau:222](../systems/ranch/src/client/World/Plot.luau#L222) | Plot:Socks | `Sound:Play("deflate", { at = at })` | deflate |
| [Sky.luau:314](../systems/ranch/src/client/World/Sky.luau#L314) | Sky:Switch | `Sound:Play(if on then "ding" else "clink", { at = at, pitch = 0.9 + 0.08 * index,...)` | ding, clink |
| [Sky.luau:469](../systems/ranch/src/client/World/Sky.luau#L469) | Sky:_blow | `Sound:Loop(row.sound, { volume = 0.35 })` |  |
| [Sky.luau:487](../systems/ranch/src/client/World/Sky.luau#L487) | Sky:_strike | `Sound:Play("thunder", { volume = 0.35, pitch = 0.8 })` | thunder |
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
| [Show.luau:527](../systems/seesaw/src/client/Show.luau#L527) | Show:_bang | `Moment("bang", place, { kg = kg, ground = self.plot.Y })` | ? |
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
| [Farewell.luau:392](../systems/starbirth/src/client/Farewell.luau#L392) | Farewell:_egg | `Moment("crack", rest, { colour = self.glow, pitch = 1 + 0.15 * self.steps })` | crack, hatch |
| [Farewell.luau:403](../systems/starbirth/src/client/Farewell.luau#L403) | Farewell:_hatch | `Moment("hatch", rest, { colour = self.glow, size = 1.3 })` | ? |
| [Farewell.luau:468](../systems/starbirth/src/client/Farewell.luau#L468) | Farewell:_back | `Moment("land.heavy", here, { size = 1.6, ground = self.o.plot.Y })` | thud |
| [Farewell.luau:553](../systems/starbirth/src/client/Farewell.luau#L553) | Farewell:_end | `Band:Resume()` |  |
| [Farewell.luau:554](../systems/starbirth/src/client/Farewell.luau#L554) | Farewell:_end | `Band:Energy(0.1)` |  |
| [Theirs.luau:36](../systems/starbirth/src/client/Theirs.luau#L36) | Theirs:Fly | `Sound:Play("whoosh", { at = from, volume = 0.6 })` | whoosh |
| [Theirs.luau:64](../systems/starbirth/src/client/Theirs.luau#L64) | Theirs:_step | `Sound:Play("birth", { at = one.at.Position, volume = 0.5 })` | birth |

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
| [Plaza.luau:122](../systems/together/src/client/Plaza.luau#L122) | Plaza:Step | `Sound:Play("alarm", { at = self.clockAt.Position, pitch = 0.7 })` | alarm |
| [Plaza.luau:140](../systems/together/src/client/Plaza.luau#L140) | Plaza:Step | `Sound:Play("tick", { at = self.clockAt.Position, pitch = if left < 5 then 1.5 els...)` | tick |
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
| [Visit.luau:113](../systems/together/src/client/Visit.luau#L113) | Visit:Stick | `Sound:Play("sticker", { at = at })` | sticker |
| [Visit.luau:115](../systems/together/src/client/Visit.luau#L115) | Visit:Stick | `Buzz("light")` |  |
| [Visit.luau:205](../systems/together/src/client/Visit.luau#L205) | Visit:_send | `Sound:Play("poof", { at = critter.place.Position })` | poof |
| [Visit.luau:304](../systems/together/src/client/Visit.luau#L304) | Visit:Step | `Moment( if critter.height > 14 then "land.giant" else "land.heavy", entry.spo...)` | thud, step.giant |
| [Wall.luau:178](../systems/together/src/client/Wall.luau#L178) | Wall.new | `Sound:Play("sticker", { at = spot })` | sticker |
| [Weekly.luau:77](../systems/together/src/client/Weekly.luau#L77) | Weekly:_crouch | `Sound:Play("bend", { at = self.plaza:Top().Position, pitch = 1.2 })` | bend |
| [Weekly.luau:78](../systems/together/src/client/Weekly.luau#L78) | Weekly:_crouch | `Band:Hush({ roll = 0.4 })` |  |
| [Weekly.luau:98](../systems/together/src/client/Weekly.luau#L98) | Weekly:_crouch | `Band:Resume()` |  |
| [Weekly.luau:99](../systems/together/src/client/Weekly.luau#L99) | Weekly:_crouch | `Band:Energy(0.1)` |  |
| [Weekly.luau:147](../systems/together/src/client/Weekly.luau#L147) | Weekly:_throw | `Moment("bang", top.Position, { size = 0.9 })` | ? |
| [Weekly.luau:267](../systems/together/src/client/Weekly.luau#L267) | Weekly:Done | `Moment("record", self.world.feet())` | record |
| [init.luau:232](../systems/together/src/client/init.luau#L232) | news | `Sound:Play("cheer", { volume = if mine then 1 else 0.6 })` | cheer |
| [init.luau:235](../systems/together/src/client/init.luau#L235) | news | `Moment("record", world.feet())` | record |
| [init.luau:259](../systems/together/src/client/init.luau#L259) | news | `Sound:Play("heart")` | heart |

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

## world_clay

| where | in | call | sound |
|---|---|---|---|
| [Lens.luau:33](../systems/world_clay/src/client/Lens.luau#L33) | Lens.Start | `Sound:Play("splat")` | splat |
| [Moments.luau:46](../systems/world_clay/src/client/Moments.luau#L46) | noise | `Sound:Play(name)` |  |
| [Wheel.luau:134](../systems/world_clay/src/client/Wheel.luau#L134) | Wheel.Burst | `Sound:Play("splat", { at = cframe.Position })` | splat |

## world_comic

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:91](../systems/world_comic/src/client/Moments.luau#L91) | along | `Sound:Play("page", { at = page.cframe.Position, volume = 0.9 })` | page |
| [Moments.luau:180](../systems/world_comic/src/client/Moments.luau#L180) | line | `Sound:Note(4, { volume = 0.5, grid = 0.25 })` |  |
| [Moments.luau:239](../systems/world_comic/src/client/Moments.luau#L239) | line | `Sound:Play("page", { at = at.cframe.Position, volume = 1 })` | page |
| [Moments.luau:307](../systems/world_comic/src/client/Moments.luau#L307) | line | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.7 })` | cheer |
| [Moments.luau:343](../systems/world_comic/src/client/Moments.luau#L343) | lid | `Sound:Play("page", { at = at.data.spot, volume = 1 })` | page |

## world_film

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:96](../systems/world_film/src/client/Moments.luau#L96) | room | `Sound:Play("fall", { at = at.cframe.Position, volume = 0.7 })` | fall |
| [Moments.luau:101](../systems/world_film/src/client/Moments.luau#L101) | room | `Sound:Note(step, { volume = 0.9, grid = 0.25 })` |  |
| [Moments.luau:103](../systems/world_film/src/client/Moments.luau#L103) | room | `Sound:Play("wood", { at = at.cframe.Position })` | wood |
| [Moments.luau:149](../systems/world_film/src/client/Moments.luau#L149) | room | `Sound:Play("wood", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })` | wood |
| [Moments.luau:213](../systems/world_film/src/client/Moments.luau#L213) | room | `Sound:Play("breath", { at = at.cframe.Position, volume = 0.8, pitch = 1.4 })` | breath |
| [Moments.luau:252](../systems/world_film/src/client/Moments.luau#L252) | room | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.5 + 0.2 * index })` | cheer |
| [Moments.luau:293](../systems/world_film/src/client/Moments.luau#L293) | room | `Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.9 })` | whoosh |
| [Moments.luau:338](../systems/world_film/src/client/Moments.luau#L338) | room | `Sound:Play("toggle", { at = at.data.home.Position })` | toggle |
| [Place.luau:191](../systems/world_film/src/client/Place.luau#L191) | step | `Sound:Play("rip", { volume = 0.9 })` | rip |

## world_fluff

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:124](../systems/world_fluff/src/client/Moments.luau#L124) | idle | `Sound:Play("thud", { at = at.cframe.Position, volume = 0.5, pitch = 1.3 })` | thud |
| [Moments.luau:157](../systems/world_fluff/src/client/Moments.luau#L157) | idle | `Sound:Note(index * 2 - 2, { volume = 0.9, grid = 0.25 })` |  |
| [Moments.luau:158](../systems/world_fluff/src/client/Moments.luau#L158) | idle | `Sound:Play("bounce", { at = at.cframe.Position, volume = 0.5 })` | bounce |
| [Moments.luau:173](../systems/world_fluff/src/client/Moments.luau#L173) | idle | `Sound:Note(7, { volume = 1, grid = 0.25 })` |  |
| [Moments.luau:207](../systems/world_fluff/src/client/Moments.luau#L207) | idle | `Sound:Play("breath", { at = at.data.home.Position, volume = 1, pitch = 0.6 })` | breath |
| [Moments.luau:216](../systems/world_fluff/src/client/Moments.luau#L216) | idle | `Sound:Play("sneeze", { at = at.data.home.Position, volume = 1.3, pitch = 0.55 })` | sneeze |
| [Moments.luau:221](../systems/world_fluff/src/client/Moments.luau#L221) | idle | `Buzz("heavy")` |  |
| [Moments.luau:271](../systems/world_fluff/src/client/Moments.luau#L271) | idle | `Sound:Play("purr", { at = at.cframe.Position, volume = 1 })` | purr |
| [Moments.luau:275](../systems/world_fluff/src/client/Moments.luau#L275) | idle | `Sound:Play("squeak", { at = at.cframe.Position, volume = 0.7 })` | squeak |
| [Moments.luau:317](../systems/world_fluff/src/client/Moments.luau#L317) | idle | `Sound:Play("rustle", { at = at.cframe.Position, volume = 1 })` | rustle |
| [Moments.luau:321](../systems/world_fluff/src/client/Moments.luau#L321) | idle | `Sound:Note(step, { volume = 0.5, grid = 0.25 })` |  |
| [Moments.luau:365](../systems/world_fluff/src/client/Moments.luau#L365) | idle | `Sound:Note(({ 7, 4, 2, 4, 5, 2, 1, 0 })[index], { volume = 0.7, grid = 0.25 })` |  |
| [Place.luau:211](../systems/world_fluff/src/client/Place.luau#L211) | step | `Sound:Play("sneeze", { volume = 0.9 })` | sneeze |
| [Place.luau:215](../systems/world_fluff/src/client/Place.luau#L215) | step | `Sound:Play("sneeze", { at = camera * CFrame.new((index - 2) * 60, 0, -60), volume...)` | sneeze |

## world_foil

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:65](../systems/world_foil/src/client/Moments.luau#L65) | near | `place:Say(at, since, -1.3, "creak", { pitch = 0.8 })` | creak |
| [Moments.luau:116](../systems/world_foil/src/client/Moments.luau#L116) | near | `Sound:Play("whoosh", { at = mouth.Position, pitch = 0.7, volume = 0.7 })` | whoosh |
| [Moments.luau:184](../systems/world_foil/src/client/Moments.luau#L184) | helix | `place:Say(at, since, -2.4, "chuff")` | chuff |
| [Moments.luau:186](../systems/world_foil/src/client/Moments.luau#L186) | helix | `place:Say(at, since, (REACH - 65) / data.speed, "cheer", { at = data.rail(REACH ...)` | cheer |
| [Moments.luau:252](../systems/world_foil/src/client/Moments.luau#L252) | helix | `place:Say(at, since, -1.4, "proud", { at = diva.Position, pitch = 0.7 })` | proud |
| [Moments.luau:253](../systems/world_foil/src/client/Moments.luau#L253) | helix | `place:Say(at, since, 0.2, "proud", { at = diva.Position, pitch = 1.05 })` | proud |
| [Moments.luau:304](../systems/world_foil/src/client/Moments.luau#L304) | helix | `place:Say(at, since, -1.2, "shatter", { volume = 0.6 })` | shatter |
| [Moments.luau:383](../systems/world_foil/src/client/Moments.luau#L383) | helix | `place:Say(at, since, claw.s / data.speed + 0.12, "clank", { at = tip })` | clank |
| [Place.luau:230](../systems/world_foil/src/client/Place.luau#L230) | strike | `Sound:Play("bell", { at = V(0, place.Floor + BELL, 0), pitch = 0.6, volume = 0.9 ...)` | bell |
| [Place.luau:253](../systems/world_foil/src/client/Place.luau#L253) | flee | `Sound:Play( "squeak", { at = one.home.Position, pitch = 0.9 + one.seed % 0.5, vol...)` | squeak |

## world_jelly

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:26](../systems/world_jelly/src/client/Moments.luau#L26) | note | `Sound:Note(step, { volume = volume, grid = 0.25 })` |  |
| [Moments.luau:52](../systems/world_jelly/src/client/Moments.luau#L52) | note | `Sound:Play("wobble", { at = at.cframe.Position })` | wobble |
| [Moments.luau:185](../systems/world_jelly/src/client/Moments.luau#L185) | note | `Sound:Play("wobble", { volume = 0.9 })` | wobble |
| [Moments.luau:195](../systems/world_jelly/src/client/Moments.luau#L195) | note | `Sound:Play("splash")` | splash |
| [Moments.luau:227](../systems/world_jelly/src/client/Moments.luau#L227) | note | `Sound:Play("wobble", { at = d.home.Position })` | wobble |
| [More.luau:72](../systems/world_jelly/src/client/More.luau#L72) | beside | `Sound:Play("bounce", { at = d.board.Position })` | bounce |
| [More.luau:75](../systems/world_jelly/src/client/More.luau#L75) | beside | `Sound:Play("whoosh", { at = at.cframe.Position })` | whoosh |
| [More.luau:81](../systems/world_jelly/src/client/More.luau#L81) | beside | `Sound:Play("splash", { volume = 0.8 })` | splash |
| [More.luau:152](../systems/world_jelly/src/client/More.luau#L152) | beside | `Sound:Note(TUNE[whole % count + 1], { volume = 0.6, grid = 0.25 })` |  |
| [More.luau:156](../systems/world_jelly/src/client/More.luau#L156) | beside | `Sound:Play("wobble", { at = at.cframe.Position })` | wobble |
| [More.luau:205](../systems/world_jelly/src/client/More.luau#L205) | beside | `Sound:Play("cheer", { at = at.cframe.Position })` | cheer |
| [Place.luau:260](../systems/world_jelly/src/client/Place.luau#L260) | far | `Sound:Note(step, { volume = 0.3 })` |  |

## world_kaiju

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:140](../systems/world_kaiju/src/client/Moments.luau#L140) | speed | `Sound:Play("pop", { at = one.home.Position, volume = 0.7, pitch = 0.8 * 2 ^ (inde...)` | pop |
| [Moments.luau:194](../systems/world_kaiju/src/client/Moments.luau#L194) | speed | `Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.7, pitch = 0.6 })` | whoosh |
| [Moments.luau:200](../systems/world_kaiju/src/client/Moments.luau#L200) | speed | `Band:Hit("tom", { pitch = 0.5, gain = 1.3 })` |  |
| [Moments.luau:201](../systems/world_kaiju/src/client/Moments.luau#L201) | speed | `Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })` | thud |
| [Moments.luau:338](../systems/world_kaiju/src/client/Moments.luau#L338) | speed | `Band:Hit("tom", { pitch = 0.4, gain = 1.4 })` |  |
| [Moments.luau:339](../systems/world_kaiju/src/client/Moments.luau#L339) | speed | `Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.5 })` | thud |
| [Moments.luau:434](../systems/world_kaiju/src/client/Moments.luau#L434) | speed | `Sound:Play("bell", { at = at.cframe.Position, volume = 0.8, pitch = 0.8 })` | bell |

## world_moon

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:28](../systems/world_moon/src/client/Moments.luau#L28) | outside | `place:Say(at, since, -1.7, "moo")` | moo |
| [Moments.luau:82](../systems/world_moon/src/client/Moments.luau#L82) | outside | `place:Say(at, since, -2.1, "ding")` | ding |
| [Moments.luau:83](../systems/world_moon/src/client/Moments.luau#L83) | outside | `place:Say(at, since, -0.3, "sizzle")` | sizzle |
| [Moments.luau:123](../systems/world_moon/src/client/Moments.luau#L123) | outside | `place:Say(at, since, -1.8, "creak", { pitch = 0.8 })` | creak |
| [Moments.luau:124](../systems/world_moon/src/client/Moments.luau#L124) | outside | `place:Say(at, since, -0.7, "surprised", { pitch = 0.8 })` | surprised |
| [Weather.luau:68](../systems/world_moon/src/client/Weather.luau#L68) | Weather:_flash | `Sound:Play("thunder", { volume = 0.35, pitch = 0.85 + self.turn * 0.17 % 0.3 })` | thunder |

## world_neon

| where | in | call | sound |
|---|---|---|---|
| [Idol.luau:153](../systems/world_neon/src/client/Idol.luau#L153) | Idol.Step | `Sound:Note(step % 8, { volume = 0.7, grid = 0.25 })` |  |
| [Moments.luau:77](../systems/world_neon/src/client/Moments.luau#L77) | title | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.7 })` | cheer |
| [Moments.luau:131](../systems/world_neon/src/client/Moments.luau#L131) | title | `Sound:Note(index, { volume = 0.6, grid = 0.25 })` |  |
| [Moments.luau:187](../systems/world_neon/src/client/Moments.luau#L187) | title | `Sound:Play("rocket", { at = at.cframe.Position, volume = 0.5 })` | rocket |
| [Moments.luau:242](../systems/world_neon/src/client/Moments.luau#L242) | heart | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.8 })` | cheer |
| [Moments.luau:246](../systems/world_neon/src/client/Moments.luau#L246) | heart | `Sound:Play("heart", { at = at.cframe.Position, volume = 0.7 })` | heart |
| [Moments.luau:292](../systems/world_neon/src/client/Moments.luau#L292) | roof | `Sound:Play("rocket", { at = at.cframe.Position, volume = 0.35 })` | rocket |
| [Place.luau:152](../systems/world_neon/src/client/Place.luau#L152) | step | `Sound:Note(answer.step, { volume = 0.35, grid = 0.5 })` |  |

## world_painted

| where | in | call | sound |
|---|---|---|---|
| [Ceiling.luau:83](../systems/world_painted/src/client/Ceiling.luau#L83) | Ceiling.Burst | `Sound:Play("rip", { at = cframe.Position, volume = 0.8 })` | rip |
| [Moments.luau:95](../systems/world_painted/src/client/Moments.luau#L95) | near | `Sound:Play("whoosh", { at = tip, pitch = 0.8 + index * 0.06, volume = 0.7 })` | whoosh |
| [Moments.luau:193](../systems/world_painted/src/client/Moments.luau#L193) | near | `Sound:Play("bell", { at = data.frame.Position, pitch = 1.5, volume = 0.7 })` | bell |
| [Moments.luau:198](../systems/world_painted/src/client/Moments.luau#L198) | near | `Sound:Play("purr", { at = data.frame.Position, volume = 0.8 })` | purr |
| [Moments.luau:260](../systems/world_painted/src/client/Moments.luau#L260) | near | `Sound:Play("rip", { at = at.cframe.Position, volume = 1 })` | rip |
| [Moments.luau:261](../systems/world_painted/src/client/Moments.luau#L261) | near | `Sound:Play("bell", { at = at.cframe.Position, pitch = 1.3, volume = 0.5 })` | bell |
| [Moments.luau:383](../systems/world_painted/src/client/Moments.luau#L383) | near | `Sound:Play("rustle", { at = data.joint, pitch = 0.8, volume = 1 })` | rustle |
| [Moments.luau:384](../systems/world_painted/src/client/Moments.luau#L384) | near | `Sound:Play("bell", { at = data.joint, pitch = 0.9, volume = 0.5 })` | bell |
| [Moments.luau:418](../systems/world_painted/src/client/Moments.luau#L418) | near | `Sound:Play("splash", { at = at.cframe.Position, pitch = 0.8, volume = 1 })` | splash |
| [Place.luau:346](../systems/world_painted/src/client/Place.luau#L346) | Pack.Bump | `Sound:Play("splat", { pitch = 0.6, volume = 0.9 })` | splat |
| [Season.luau:129](../systems/world_painted/src/client/Season.luau#L129) | Season.Step | `Sound:Play( "splat", { at = at, pitch = ({ 0.8, 0.9, 1, 1.2, 1.35 })[data.note], ...)` | splat |

## world_plush

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:17](../systems/world_plush/src/client/Moments.luau#L17) | noise | `Sound:Play(name)` |  |
| [Quilt.luau:162](../systems/world_plush/src/client/Quilt.luau#L162) | zip | `Sound:Play("rip")` | rip |
| [Quilt.luau:228](../systems/world_plush/src/client/Quilt.luau#L228) | Quilt.Burst | `Sound:Play("rip")` | rip |
| [Tangle.luau:23](../systems/world_plush/src/client/Tangle.luau#L23) | Tangle.Start | `Sound:Play(name)` |  |

## world_shrine

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:122](../systems/world_shrine/src/client/Moments.luau#L122) | idle | `Band:Hit("tom", { pitch = 2 ^ ((SCALE[index] - 7) / 12), gain = 1 })` |  |
| [Moments.luau:179](../systems/world_shrine/src/client/Moments.luau#L179) | idle | `Band:Hit("tom", { pitch = 0.62 + 0.05 * index, gain = 0.8 })` |  |
| [Moments.luau:185](../systems/world_shrine/src/client/Moments.luau#L185) | idle | `Band:Hit("tom", { pitch = 0.42, gain = 1.4 })` |  |
| [Moments.luau:186](../systems/world_shrine/src/client/Moments.luau#L186) | idle | `Sound:Play("thud", { at = at.cframe.Position, volume = 1.2, pitch = 0.6 })` | thud |
| [Moments.luau:279](../systems/world_shrine/src/client/Moments.luau#L279) | ahead | `Sound:Play("bell", { at = at.cframe.Position, volume = 0.8 })` | bell |
| [Moments.luau:375](../systems/world_shrine/src/client/Moments.luau#L375) | ahead | `Sound:Play("pop", { at = one.home.Position, volume = 0.6, pitch = 1.2 })` | pop |

## world_toon

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:32](../systems/world_toon/src/client/Moments.luau#L32) |  | `place:Say(at, since, -3, "honk", { volume = 0.6 })` | honk |
| [Moments.luau:33](../systems/world_toon/src/client/Moments.luau#L33) |  | `place:Say(at, since, -0.55, "honk", { pitch = 1.25 })` | honk |
| [Moments.luau:34](../systems/world_toon/src/client/Moments.luau#L34) |  | `place:Say(at, since, -0.35, "flap")` | flap |
| [Moments.luau:83](../systems/world_toon/src/client/Moments.luau#L83) |  | `place:Say(at, since, -3, "sweep")` | sweep |
| [Moments.luau:84](../systems/world_toon/src/client/Moments.luau#L84) |  | `place:Say(at, since, -1, "sweep")` | sweep |
| [Moments.luau:85](../systems/world_toon/src/client/Moments.luau#L85) |  | `place:Say(at, since, 1, "sweep")` | sweep |
| [Moments.luau:111](../systems/world_toon/src/client/Moments.luau#L111) |  | `place:Say(at, since, -1.4, "flap", { pitch = 0.7 })` | flap |
| [Moments.luau:112](../systems/world_toon/src/client/Moments.luau#L112) |  | `place:Say(at, since, 0, "bounce", { pitch = 0.7 })` | bounce |
| [More.luau:63](../systems/world_toon/src/client/More.luau#L63) | view | `Sound:Play("squeak", { at = at.cframe.Position })` | squeak |
| [More.luau:139](../systems/world_toon/src/client/More.luau#L139) | view | `Sound:Play("whoosh", { at = at.cframe.Position })` | whoosh |
| [More.luau:142](../systems/world_toon/src/client/More.luau#L142) | view | `Sound:Play("squeak", { at = at.cframe.Position })` | squeak |
| [More.luau:191](../systems/world_toon/src/client/More.luau#L191) | view | `Sound:Play("yawn", { at = at.cframe.Position })` | yawn |

## worlds

| where | in | call | sound |
|---|---|---|---|
| [Tower.luau:309](../systems/worlds/src/client/Screens/Tower.luau#L309) | build | `Sound:Note(place)` |  |
| [Tower.luau:537](../systems/worlds/src/client/Screens/Tower.luau#L537) | build | `Sound:Note(place)` |  |
| [init.luau:122](../systems/worlds/src/client/init.luau#L122) | through | `Sound:Play("blip", { pitch = math.min(2, 1 + 0.1 * (index - 1)) })` | blip |
| [init.luau:130](../systems/worlds/src/client/init.luau#L130) | through | `Sound:Play("floor", { volume = 0.6 })` | floor |
| [init.luau:133](../systems/worlds/src/client/init.luau#L133) | through | `Band:Bang()` |  |
| [init.luau:134](../systems/worlds/src/client/init.luau#L134) | through | `Moment("floor", at, { colour = Worlds:Look(to).colours.base, normal = Vector3...)` | ? |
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
| [init.luau:27](../core/client/Critters/init.luau#L27) |  | `Moment("land.light" | "land.heavy" | "land.giant")` | land, thud, step.giant |
| [init.luau:33](../core/client/Critters/init.luau#L33) |  | `Moment("evolve")` | charge, evolve |
| [init.luau:300](../core/client/Critters/init.luau#L300) | World:_cue | `Sound:Play("step." .. weight(h), sound)` | step. |
| [init.luau:307](../core/client/Critters/init.luau#L307) | World:_cue | `Moment("land." .. weight(h), at, { size = clamp(h / 12, 0.6, 3) })` |  |
| [init.luau:310](../core/client/Critters/init.luau#L310) | World:_cue | `Sound:Play(if h > 5 then "thud" else "land", sound)` | thud, land |
| [init.luau:319](../core/client/Critters/init.luau#L319) | World:_cue | `Moment("evolve", middle, options)` | charge, evolve |
| [init.luau:321](../core/client/Critters/init.luau#L321) | World:_cue | `Sound:Play("evolve", sound)` | evolve |
| [init.luau:328](../core/client/Critters/init.luau#L328) | World:_cue | `Sound:Play(cue[1], sound)` |  |

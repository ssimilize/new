# Every call that makes a sound

Written by `python audio/studio/actions.py`; what the player does and hears is in ACTIONS.md.

Asked for, but nobody has it: nothing.

There, but nobody asks for it by name yet: aim, alarm, back, birth, blip, chuff, clank, clunk, count, deflate, ding, fanfare, flap, flick, grow, moo, near, nope, plink, pour, release, rewind, roll, rule, sizzle, sniff, spin, step.heavy, step.light, sweep, tally, unwrap, weather.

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
| [fluff.luau:393](../systems/decor/src/client/Acts/fluff.luau#L393) |  | `:Sound("squeak", 0.7 + 0.1 * index)` | squeak |
| [fluff.luau:404](../systems/decor/src/client/Acts/fluff.luau#L404) |  | `:Sound("snore", 1, 0.5)` | snore |
| [fluff.luau:411](../systems/decor/src/client/Acts/fluff.luau#L411) |  | `:Sound("effort", 1.6)` | effort |
| [fluff.luau:423](../systems/decor/src/client/Acts/fluff.luau#L423) |  | `:Sound("breath", 1.1)` | breath |
| [fluff.luau:427](../systems/decor/src/client/Acts/fluff.luau#L427) |  | `:Sound("wind", 1.8, 0.5)` | wind |
| [fluff.luau:445](../systems/decor/src/client/Acts/fluff.luau#L445) |  | `:Sound("bubble", 1 + 0.05 * index, 0.25)` | bubble |
| [fluff.luau:521](../systems/decor/src/client/Acts/fluff.luau#L521) |  | `:Sound("slide", 0.9)` | slide |
| [fluff.luau:523](../systems/decor/src/client/Acts/fluff.luau#L523) |  | `:Sound("clink", 0.7)` | clink |
| [fluff.luau:524](../systems/decor/src/client/Acts/fluff.luau#L524) |  | `:Sound("squeak", 1.4)` | squeak |
| [fluff.luau:541](../systems/decor/src/client/Acts/fluff.luau#L541) |  | `:Sound(if fallen == 6 then "bullseye" else "ready")` | bullseye, ready |
| [fluff.luau:552](../systems/decor/src/client/Acts/fluff.luau#L552) |  | `:Sound("squeak", 1.2)` | squeak |
| [fluff.luau:582](../systems/decor/src/client/Acts/fluff.luau#L582) |  | `:Sound("bang", 0.7, 0.6)` | bang |
| [fluff.luau:601](../systems/decor/src/client/Acts/fluff.luau#L601) |  | `:Sound("crack", 1.2)` | crack |
| [fluff.luau:613](../systems/decor/src/client/Acts/fluff.luau#L613) |  | `:Sound("bump", 1.2 - 0.2 * index, 0.6)` | bump |
| [fluff.luau:629](../systems/decor/src/client/Acts/fluff.luau#L629) |  | `:Sound("land", 1 + 0.2 * step, 0.6)` | land |
| [fluff.luau:635](../systems/decor/src/client/Acts/fluff.luau#L635) |  | `:Sound(if n == 3 then "proud" else "giggle", 1.2)` | proud, giggle |
| [fluff.luau:652](../systems/decor/src/client/Acts/fluff.luau#L652) |  | `:Sound("breath", 0.6)` | breath |
| [fluff.luau:655](../systems/decor/src/client/Acts/fluff.luau#L655) |  | `:Sound("wind", 1, 0.7)` | wind |
| [fluff.luau:678](../systems/decor/src/client/Acts/fluff.luau#L678) |  | `:Sound("proud", 0.5)` | proud |
| [fluff.luau:684](../systems/decor/src/client/Acts/fluff.luau#L684) |  | `:Sound("cheer", 0.5)` | cheer |
| [fluff.luau:689](../systems/decor/src/client/Acts/fluff.luau#L689) |  | `:Sound("land", 0.6)` | land |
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
| [Piece.luau:18](../systems/decor/src/client/World/Piece.luau#L18) |  | `:Sound(name, pitch?, volume?)` |  |
| [Piece.luau:215](../systems/decor/src/client/World/Piece.luau#L215) | Piece:Sound | `Sound:Play(name, { at = place(self, nil), pitch = pitch, volume = volume })` |  |
| [Piece.luau:221](../systems/decor/src/client/World/Piece.luau#L221) | Piece:Note | `Sound:Note(step, { volume = 0.7 })` |  |
| [Piece.luau:293](../systems/decor/src/client/World/Piece.luau#L293) | Piece:Flat | `:Sound("bounce", 0.8)` | bounce |
| [Piece.luau:315](../systems/decor/src/client/World/Piece.luau#L315) | Piece:Touch | `:Sound("squeak", 0.7)` | squeak |

## eggs

| where | in | call | sound |
|---|---|---|---|
| [Born.luau:122](../systems/eggs/src/client/Born.luau#L122) | Born.new | `Sound:Play("sticker", { volume = 0.9 })` | sticker |
| [Born.luau:155](../systems/eggs/src/client/Born.luau#L155) | Born:Fly | `Sound:Play("sticker", { pitch = 1.2 })` | sticker |
| [Born.luau:156](../systems/eggs/src/client/Born.luau#L156) | Born:Fly | `Buzz("light")` |  |
| [Book.luau:76](../systems/eggs/src/client/Screens/Book.luau#L76) | exact | `Sound:Play("page", { pitch = 0.96 + 0.02 * to })` | page |
| [Book.luau:121](../systems/eggs/src/client/Screens/Book.luau#L121) | exact | `Sound:Play("sticker")` | sticker |
| [Book.luau:122](../systems/eggs/src/client/Screens/Book.luau#L122) | exact | `Buzz("medium")` |  |
| [Book.luau:128](../systems/eggs/src/client/Screens/Book.luau#L128) | exact | `Sound:Play("unlock")` | unlock |
| [Cell.luau:93](../systems/eggs/src/client/World/Cell.luau#L93) | Cell:Fill | `Sound:Play("tick", { pitch = 2 ^ (self._lit / 12), volume = 0.7 })` | tick |
| [Egg.luau:124](../systems/eggs/src/client/World/Egg.luau#L124) | Egg:Hiccup | `Sound:Play("pop", { at = self.Host, pitch = 1.7 - 0.2 * self.Size, volume = 0.5 })` | pop |
| [Egg.luau:149](../systems/eggs/src/client/World/Egg.luau#L149) | Egg:Touch | `Sound:Play("squeak", { at = self.Host, pitch = 1.5 - 0.15 * self.Size, volume = 0...)` | squeak |
| [Egg.luau:150](../systems/eggs/src/client/World/Egg.luau#L150) | Egg:Touch | `Buzz("light")` |  |
| [Egg.luau:158](../systems/eggs/src/client/World/Egg.luau#L158) | Egg:_whim | `Sound:Play( "wobble", { at = self.Host, pitch = 1.35 - 0.12 * self.Size, volume =...)` | wobble |
| [Egg.luau:170](../systems/eggs/src/client/World/Egg.luau#L170) | Egg:_whim | `Sound:Play("purr", { at = self.Host, pitch = 1.6, volume = 0.35 })` | purr |
| [Egg.luau:233](../systems/eggs/src/client/World/Egg.luau#L233) | Egg:Charge | `Sound:Play("charge", { at = self.Host })` | charge |
| [Hatch.luau:380](../systems/eggs/src/client/World/Hatch.luau#L380) | Hatch:_crack | `Moment( "crack", egg.Host, { size = egg.Scale * (0.7 + 0.25 * level), pitch =...)` | crack |
| [Hatch.luau:413](../systems/eggs/src/client/World/Hatch.luau#L413) | Hatch:_light | `Sound:Play("charge", { at = egg.Host, pitch = 0.9 + 0.12 * shell.rarity })` | charge |
| [Hatch.luau:425](../systems/eggs/src/client/World/Hatch.luau#L425) | Hatch:_light | `Moment("legendary", egg.Host.Position, { colour = rarity.colour, size = 1.3 })` | breath, legendary |
| [Hatch.luau:454](../systems/eggs/src/client/World/Hatch.luau#L454) | Hatch:_open | `Moment("hatch", middle, { size = 1.1 * scale + 0.3, colour = rarity.colour })` | hatch |
| [Hatch.luau:571](../systems/eggs/src/client/World/Hatch.luau#L571) | Endings.hat | `Sound:Play("pop", { at = lid.Host, pitch = 1.2 })` | pop |
| [Hatch.luau:617](../systems/eggs/src/client/World/Hatch.luau#L617) | Endings.back | `Sound:Play("sneeze", { at = body:Anchor("head"), pitch = 1.2 })` | sneeze |
| [Hatch.luau:738](../systems/eggs/src/client/World/Hatch.luau#L738) | States.roll | `Sound:Play( "bounce", { at = egg.Host, pitch = 1.2 - 0.1 * egg.Size + 0.1 * bounc...)` | bounce |
| [Hatch.luau:754](../systems/eggs/src/client/World/Hatch.luau#L754) | States.roll | `Sound:Play("rustle", { at = egg.Host })` | rustle |
| [Hatch.luau:804](../systems/eggs/src/client/World/Hatch.luau#L804) | States.glow | `Moment("rare", egg.Host.Position, { colour = Lines.Rarities[3].colour, size =...)` | breath, rare |
| [Toys.luau:80](../systems/eggs/src/client/World/Toys.luau#L80) | Toys:Add | `Sound:Play("bounce", { at = host, pitch = 1.3 })` | bounce |
| [Toys.luau:81](../systems/eggs/src/client/World/Toys.luau#L81) | Toys:Add | `Buzz("light")` |  |
| [Toys.luau:122](../systems/eggs/src/client/World/Toys.luau#L122) | Toy:_step | `Sound:Play("bounce", { at = self.Host, pitch = 1.25, volume = loud })` | bounce |

## flight

| where | in | call | sound |
|---|---|---|---|
| [Act.luau:37](../systems/flight/src/client/Tricks/Act.luau#L37) |  | `:Sound(name, pitch?, volume?)` |  |
| [Act.luau:375](../systems/flight/src/client/Tricks/Act.luau#L375) | Act:Sound | `Sound:Play(name, { pitch = (pitch or 1) * PITCH[self.k], volume = volume or 0.9 })` |  |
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
| [init.luau:228](../systems/flight/src/client/Tricks/init.luau#L228) | Tricks:Start | `:Sound(if self:_has(own) then own else "trick." .. row.trick)` | trick. |
| [init.luau:330](../systems/flight/src/client/Tricks/init.luau#L330) | Tricks:_play | `Sound:Play("tap", { pitch = 1.4 })` | tap |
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
| [init.luau:315](../systems/flight/src/client/init.luau#L315) | fever | `Moment("fever", flight.flyer.Middle().Position)` | fever |
| [init.luau:316](../systems/flight/src/client/init.luau#L316) | fever | `Band:Energy(1)` |  |
| [init.luau:323](../systems/flight/src/client/init.luau#L323) | fever | `Band:Energy(0.7)` |  |
| [init.luau:324](../systems/flight/src/client/init.luau#L324) | fever | `Sound:Play("feverEnd")` | feverEnd |
| [init.luau:338](../systems/flight/src/client/init.luau#L338) | event | `Sound:Note(min(tally.chain + flight.streak % 8, LOUDEST), { volume = 0.8, grid = ...)` |  |
| [init.luau:345](../systems/flight/src/client/init.luau#L345) | event | `Sound:Play("ring", { pitch = 1 + 0.045 * (tally.chain % 10) })` | ring |
| [init.luau:346](../systems/flight/src/client/init.luau#L346) | event | `Sound:Note(min(tally.chain + 2, LOUDEST), { volume = 1 })` |  |
| [init.luau:347](../systems/flight/src/client/init.luau#L347) | event | `Buzz("light")` |  |
| [init.luau:360](../systems/flight/src/client/init.luau#L360) | event | `Sound:Play("miss")` | miss |
| [init.luau:367](../systems/flight/src/client/init.luau#L367) | event | `Moment("hazard", at)` | bump |
| [init.luau:378](../systems/flight/src/client/init.luau#L378) | event | `Sound:Play(if what == "smash" then "shatter" else "pop")` | shatter, pop |
| [init.luau:380](../systems/flight/src/client/init.luau#L380) | event | `Buzz("medium")` |  |
| [init.luau:386](../systems/flight/src/client/init.luau#L386) | event | `Sound:Note(tally.glow + 3, { volume = 1 })` |  |
| [init.luau:387](../systems/flight/src/client/init.luau#L387) | event | `Buzz("light")` |  |
| [init.luau:395](../systems/flight/src/client/init.luau#L395) | event | `Sound:Play("charge")` | charge |
| [init.luau:396](../systems/flight/src/client/init.luau#L396) | event | `Moment("floor", flight.flyer.Middle().Position)` | floor |
| [init.luau:419](../systems/flight/src/client/init.luau#L419) | Flight._trick | `Buzz("medium")` |  |
| [init.luau:600](../systems/flight/src/client/init.luau#L600) | gauges | `Sound:Play("ready")` | ready |
| [init.luau:721](../systems/flight/src/client/init.luau#L721) | rocket | `Band:Hush({ roll = 0.5 })` |  |
| [init.luau:738](../systems/flight/src/client/init.luau#L738) | record | `Moment("record", at)` | record |
| [init.luau:752](../systems/flight/src/client/init.luau#L752) | ladder | `Band:Hush({ chord = true })` |  |
| [init.luau:753](../systems/flight/src/client/init.luau#L753) | ladder | `Sound:Play("breath")` | breath |
| [init.luau:787](../systems/flight/src/client/init.luau#L787) | topping | `Sound:Play("rocket", { pitch = 0.8 + 0.05 * rung })` | rocket |
| [init.luau:788](../systems/flight/src/client/init.luau#L788) | topping | `Sound:Note(rung + 1, { volume = 1 })` |  |
| [init.luau:789](../systems/flight/src/client/init.luau#L789) | topping | `Buzz("light")` |  |
| [init.luau:949](../systems/flight/src/client/init.luau#L949) | Flight._dive | `Sound:Play("whoosh")` | whoosh |
| [init.luau:950](../systems/flight/src/client/init.luau#L950) | Flight._dive | `Band:Bang()` |  |
| [init.luau:951](../systems/flight/src/client/init.luau#L951) | Flight._dive | `Band:Energy(0.7)` |  |
| [init.luau:952](../systems/flight/src/client/init.luau#L952) | Flight._dive | `Buzz("medium")` |  |
| [init.luau:990](../systems/flight/src/client/init.luau#L990) | canopy | `Sound:Play("parachute")` | parachute |
| [init.luau:993](../systems/flight/src/client/init.luau#L993) | canopy | `Buzz("medium")` |  |
| [init.luau:1080](../systems/flight/src/client/init.luau#L1080) | tapped | `Sound:Play("tap")` | tap |
| [init.luau:1092](../systems/flight/src/client/init.luau#L1092) | bullseye | `Moment("bullseye", at)` | bullseye |
| [init.luau:1110](../systems/flight/src/client/init.luau#L1110) | land | `Moment("land.light", spot.Position)` | land |
| [init.luau:1258](../systems/flight/src/client/init.luau#L1258) | home | `Band:Resume()` |  |
| [init.luau:1259](../systems/flight/src/client/init.luau#L1259) | home | `Band:Energy(0.1)` |  |
| [init.luau:1513](../systems/flight/src/client/init.luau#L1513) | Flight:Begin | `Band:Energy(0.7)` |  |

## opening

| where | in | call | sound |
|---|---|---|---|
| [Beats.luau:234](../systems/opening/src/client/Beats.luau#L234) | Beats:_sit | `Sound:Play("cheer", { at = body.place.Position })` | cheer |
| [Beats.luau:343](../systems/opening/src/client/Beats.luau#L343) | Beats:_proud | `Sound:Play("purr", { at = body.place.Position, pitch = 0.45 })` | purr |
| [First.luau:86](../systems/opening/src/client/First.luau#L86) | First:Step | `Buzz("light")` |  |
| [Guide.luau:48](../systems/opening/src/client/Guide.luau#L48) | Guide:_arrive | `Sound:Play("squeak", { at = body.place.Position, volume = 0.7 })` | squeak |
| [Rain.luau:65](../systems/opening/src/client/Rain.luau#L65) | Rain:_land | `Sound:Play("splat", { at = at, pitch = self.rng:Float(1.1, 1.7), volume = 0.35 })` | splat |
| [init.luau:210](../systems/opening/src/client/init.luau#L210) | throw | `Sound:Play("yawn", { pitch = 0.45 })` | yawn |

## pets

| where | in | call | sound |
|---|---|---|---|
| [Feeding.luau:272](../systems/pets/src/client/Feeding.luau#L272) | Feeding:_empty | `Sound:Play("bell", { at = jar.Middle, pitch = 0.8 })` | bell |
| [Feeding.luau:322](../systems/pets/src/client/Feeding.luau#L322) | Feeding:_mouthful | `Sound:Note(note)` |  |
| [Feeding.luau:348](../systems/pets/src/client/Feeding.luau#L348) | Feeding:_burp | `Sound:Play("gulp", { at = body.place.Position, pitch = deep, volume = 1.4 })` | gulp |
| [Feeding.luau:349](../systems/pets/src/client/Feeding.luau#L349) | Feeding:_burp | `Sound:Play("bubble", { at = body.place.Position, pitch = deep, delay = 0.08 })` | bubble |
| [Herd.luau:853](../systems/pets/src/client/Herd.luau#L853) | Herd:_twin | `Sound:Play("duet", { at = middle.Position })` | duet |
| [Jar.luau:151](../systems/pets/src/client/Jar.luau#L151) | Jar:_stream | `Sound:Play("jar", { at = top })` | jar |
| [Jar.luau:168](../systems/pets/src/client/Jar.luau#L168) | Jar:_stream | `Sound:Note(index // 2)` |  |
| [Team.luau:91](../systems/pets/src/client/Screens/Team.luau#L91) | climb | `Sound:Note(math.floor(climb(after) * 24))` |  |
| [Team.luau:93](../systems/pets/src/client/Screens/Team.luau#L93) | climb | `Sound:Play("wood", { pitch = 0.9 })` | wood |
| [Team.luau:169](../systems/pets/src/client/Screens/Team.luau#L169) | climb | `Sound:Play("pop")` | pop |
| [init.luau:420](../systems/pets/src/client/init.luau#L420) | touch | `Buzz("light")` |  |

## ranch

| where | in | call | sound |
|---|---|---|---|
| [Keepsakes.luau:142](../systems/ranch/src/client/World/Keepsakes.luau#L142) | Keepsakes:_gather | `Sound:Play("squeak", { at = show.middle, pitch = 0.62 * 2 ^ (({ 0, 2, 4, 7, 9 })[...)` | squeak |
| [Keepsakes.luau:189](../systems/ranch/src/client/World/Keepsakes.luau#L189) | Keepsakes:_gather | `Sound:Play("bounce", { at = show.middle, pitch = 0.8 })` | bounce |
| [Keepsakes.luau:190](../systems/ranch/src/client/World/Keepsakes.luau#L190) | Keepsakes:_gather | `Sound:Play("pop", { at = show.middle, pitch = 0.7 })` | pop |
| [Keepsakes.luau:211](../systems/ranch/src/client/World/Keepsakes.luau#L211) | Keepsakes:_gather | `Buzz("light")` |  |
| [Keepsakes.luau:247](../systems/ranch/src/client/World/Keepsakes.luau#L247) | Keepsakes:_gather | `Sound:Play("poof", { at = at })` | poof |
| [Keepsakes.luau:294](../systems/ranch/src/client/World/Keepsakes.luau#L294) | Keepsakes:_gather | `Sound:Play("shatter", { at = at, volume = 0.6 })` | shatter |
| [Keepsakes.luau:337](../systems/ranch/src/client/World/Keepsakes.luau#L337) | Keepsakes:_gather | `Sound:Play("sneeze", { at = mouth.Position, pitch = 0.7 })` | sneeze |
| [Keepsakes.luau:359](../systems/ranch/src/client/World/Keepsakes.luau#L359) | Keepsakes:_gather | `Sound:Play("giggle", { at = aim, volume = 0.6 })` | giggle |
| [Keepsakes.luau:520](../systems/ranch/src/client/World/Keepsakes.luau#L520) | Keepsakes:_gather | `Sound:Play( "bubble", { at = show.middle, pitch = 1.1 + (#show.tiles % 5) * 0.08,...)` | bubble |
| [Keepsakes.luau:526](../systems/ranch/src/client/World/Keepsakes.luau#L526) | Keepsakes:_gather | `Sound:Play("great", { at = show.middle })` | great |
| [Keepsakes.luau:561](../systems/ranch/src/client/World/Keepsakes.luau#L561) | Keepsakes:_gather | `Sound:Play("ratchet", { at = show.middle })` | ratchet |
| [Keepsakes.luau:587](../systems/ranch/src/client/World/Keepsakes.luau#L587) | Keepsakes:_gather | `Sound:Play(if show.number % 2 == 0 then "honk" else "bounce", { at = show.middle,...)` | honk, bounce |
| [Keepsakes.luau:608](../systems/ranch/src/client/World/Keepsakes.luau#L608) | Keepsakes:_gather | `Sound:Play("yawn", { at = show.middle, pitch = 0.8 })` | yawn |
| [Keepsakes.luau:627](../systems/ranch/src/client/World/Keepsakes.luau#L627) | Keepsakes:_gather | `Sound:Play("snore", { at = show.middle, volume = 0.7 })` | snore |
| [Keepsakes.luau:640](../systems/ranch/src/client/World/Keepsakes.luau#L640) | Keepsakes:_gather | `Sound:Play("sneeze", { at = show.middle, pitch = 0.9 })` | sneeze |
| [Keepsakes.luau:663](../systems/ranch/src/client/World/Keepsakes.luau#L663) | Keepsakes:_gather | `Sound:Play("whoosh", { at = show.middle, pitch = 0.5 })` | whoosh |
| [Keepsakes.luau:681](../systems/ranch/src/client/World/Keepsakes.luau#L681) | Keepsakes:_gather | `Sound:Play("bubble", { at = show.middle, pitch = 0.5 })` | bubble |
| [Keepsakes.luau:729](../systems/ranch/src/client/World/Keepsakes.luau#L729) | Keepsakes:Pages | `Sound:Play("great", { at = at })` | great |
| [Keepsakes.luau:745](../systems/ranch/src/client/World/Keepsakes.luau#L745) | Keepsakes:Touch | `Buzz("light")` |  |
| [Keepsakes.luau:746](../systems/ranch/src/client/World/Keepsakes.luau#L746) | Keepsakes:Touch | `Sound:Play("pop", { at = middle })` | pop |
| [Mama.luau:146](../systems/ranch/src/client/World/Mama.luau#L146) | Mama:_turnOver | `Buzz("light")` |  |
| [Mama.luau:150](../systems/ranch/src/client/World/Mama.luau#L150) | Mama:_turnOver | `Sound:Play("sneeze", { at = head, pitch = 0.45 })` | sneeze |
| [Mama.luau:157](../systems/ranch/src/client/World/Mama.luau#L157) | Mama:_turnOver | `Sound:Play(if self.pokes % 2 == 1 then "purr" else "yawn", { at = head, pitch = 0...)` | purr, yawn |
| [Mama.luau:172](../systems/ranch/src/client/World/Mama.luau#L172) | Mama:_scare | `Sound:Play( "squeak", { at = from.Position, pitch = 1.5 + index * 0.12, volume = ...)` | squeak |
| [Mama.luau:193](../systems/ranch/src/client/World/Mama.luau#L193) | Mama:_hats | `Sound:Play("yawn", { at = mouth.Position, pitch = 0.4, volume = 1 })` | yawn |
| [Mama.luau:194](../systems/ranch/src/client/World/Mama.luau#L194) | Mama:_hats | `Sound:Play("whoosh", { at = mouth.Position, pitch = 0.6 })` | whoosh |
| [Mama.luau:341](../systems/ranch/src/client/World/Mama.luau#L341) | Mama:_around | `Sound:Play("thud", { at = self.bed.Position, pitch = 0.7, volume = 0.6 })` | thud |
| [Morning.luau:64](../systems/ranch/src/client/World/Morning.luau#L64) | Morning:Step | `Sound:Play("gust", { at = (self.plot * CFrame.new(-50 + index * 17, 8, -56)).Posi...)` | gust |
| [Neighbours.luau:237](../systems/ranch/src/client/World/Neighbours.luau#L237) | Neighbours:_arrive | `Sound:Play("purr", { at = body.place.Position })` | purr |
| [Neighbours.luau:239](../systems/ranch/src/client/World/Neighbours.luau#L239) | Neighbours:_arrive | `Buzz("light")` |  |
| [Neighbours.luau:344](../systems/ranch/src/client/World/Neighbours.luau#L344) | Neighbours:_launch | `Sound:Play("whoosh", { at = to, volume = 0.5 })` | whoosh |
| [Neighbours.luau:426](../systems/ranch/src/client/World/Neighbours.luau#L426) | Neighbours:_greet | `Sound:Play("squeak", { at = home.plot.Position })` | squeak |
| [Pile.luau:133](../systems/ranch/src/client/World/Pile.luau#L133) | Pile:Burst | `Sound:Play(if index >= 5 then "great" else "good", { at = middle })` | great, good |
| [Pile.luau:134](../systems/ranch/src/client/World/Pile.luau#L134) | Pile:Burst | `Sound:Play("pop", { at = middle, pitch = 1.25 - index * 0.06 })` | pop |
| [Pile.luau:135](../systems/ranch/src/client/World/Pile.luau#L135) | Pile:Burst | `Buzz(if index >= 5 then "medium" else "light")` |  |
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
| [Wishes.luau:113](../systems/ranch/src/client/World/Wishes.luau#L113) | Wishes:_say | `Buzz("light")` |  |
| [Wishes.luau:195](../systems/ranch/src/client/World/Wishes.luau#L195) | Wishes:_celebrate | `Sound:Play("pop", { at = at })` | pop |
| [Wishes.luau:196](../systems/ranch/src/client/World/Wishes.luau#L196) | Wishes:_celebrate | `Sound:Play("heart", { at = at })` | heart |
| [Wishes.luau:199](../systems/ranch/src/client/World/Wishes.luau#L199) | Wishes:_celebrate | `Buzz("medium")` |  |
| [Wishes.luau:263](../systems/ranch/src/client/World/Wishes.luau#L263) | Wishes:Fly | `Sound:Play("whoosh", { volume = 0.5 })` | whoosh |

## seesaw

| where | in | call | sound |
|---|---|---|---|
| [Ruler.luau:181](../systems/seesaw/src/client/Ruler.luau#L181) | Ruler:_signs | `Sound:Play("squeak", { at = self.mark.Position })` | squeak |
| [Ruler.luau:320](../systems/seesaw/src/client/Ruler.luau#L320) | Ruler:Step | `Sound:Play("floor", { at = self.mark.Position, volume = 0.5, pitch = 1.3 })` | floor |
| [Show.luau:93](../systems/seesaw/src/client/Show.luau#L93) | Show.new | `Sound:Play("whoosh")` | whoosh |
| [Show.luau:94](../systems/seesaw/src/client/Show.luau#L94) | Show.new | `Band:Hush({ roll = 0.12 })` |  |
| [Show.luau:95](../systems/seesaw/src/client/Show.luau#L95) | Show.new | `Buzz("medium")` |  |
| [Show.luau:329](../systems/seesaw/src/client/Show.luau#L329) | Show:_leap | `Sound:Play("bend", { at = from, pitch = 0.5, volume = 1 })` | bend |
| [Show.luau:343](../systems/seesaw/src/client/Show.luau#L343) | Show:_away | `Sound:Play("jump", { at = jumper.origin, pitch = pitch })` | jump |
| [Show.luau:345](../systems/seesaw/src/client/Show.luau#L345) | Show:_away | `Sound:Play("whoosh", { pitch = pitch })` | whoosh |
| [Show.luau:400](../systems/seesaw/src/client/Show.luau#L400) | Show:_land | `Moment("land." .. jumper.weight, place, { size = math.clamp(jumper.studs / 12...)` |  |
| [Show.luau:409](../systems/seesaw/src/client/Show.luau#L409) | Show:_land | `Band:Hit("tom", { pitch = own * 2 ^ (step * 2 / 12) })` |  |
| [Show.luau:410](../systems/seesaw/src/client/Show.luau#L410) | Show:_land | `Sound:Play("creak", { at = place, pitch = 1.15 - 0.09 * step, volume = 0.7 })` | creak |
| [Show.luau:411](../systems/seesaw/src/client/Show.luau#L411) | Show:_land | `Sound:Play("bend", { at = place, pitch = 0.9 + 0.1 * step, volume = 0.6 })` | bend |
| [Show.luau:412](../systems/seesaw/src/client/Show.luau#L412) | Show:_land | `Band:Hush({ roll = 0.15 + 0.85 * jumper.index / self.count })` |  |
| [Show.luau:431](../systems/seesaw/src/client/Show.luau#L431) | Show:Down | `Sound:Play("wood", { pitch = 1.2, volume = 0.35 })` | wood |
| [Show.luau:442](../systems/seesaw/src/client/Show.luau#L442) | Show:Down | `Sound:Play(SOUNDS[grade], { pitch = 2 ^ ((index - 1) * 2 / 12) })` |  |
| [Show.luau:443](../systems/seesaw/src/client/Show.luau#L443) | Show:Down | `Buzz(if grade == 1 then "medium" else "light")` |  |
| [Show.luau:519](../systems/seesaw/src/client/Show.luau#L519) | Show:_bang | `Moment( "bang", place, { size = math.clamp(0.8 + self.biggest / 16, 0.9, 2.6)...)` | bang, launch |
| [Show.luau:575](../systems/seesaw/src/client/Show.luau#L575) | Show:_fullBeat | `Moment("fullbeat", self.plank:High().Position)` | fullbeat |
| [Show.luau:642](../systems/seesaw/src/client/Show.luau#L642) | Show:Answer | `Sound:Play("squeak")` | squeak |
| [Show.luau:681](../systems/seesaw/src/client/Show.luau#L681) | Show:_calm | `Band:Resume()` |  |
| [Show.luau:682](../systems/seesaw/src/client/Show.luau#L682) | Show:_calm | `Band:Energy(0.1)` |  |
| [Show.luau:811](../systems/seesaw/src/client/Show.luau#L811) | Show:_carry | `Sound:Play("wood", { at = spot, pitch = 1 })` | wood |
| [Show.luau:857](../systems/seesaw/src/client/Show.luau#L857) | Show:Step | `Band:Hush({})` |  |
| [Spots.luau:136](../systems/seesaw/src/client/Spots.luau#L136) | Spots:_want | `Sound:Play("squeak", { at = row.anchor.Position })` | squeak |
| [Spots.luau:148](../systems/seesaw/src/client/Spots.luau#L148) | Spots:Bang | `Sound:Play("unlock", { at = at })` | unlock |
| [Spots.luau:153](../systems/seesaw/src/client/Spots.luau#L153) | Spots:Bang | `Buzz("heavy")` |  |
| [Spots.luau:154](../systems/seesaw/src/client/Spots.luau#L154) | Spots:Bang | `Band:Hit("crash")` |  |

## together

| where | in | call | sound |
|---|---|---|---|
| [Bubble.luau:53](../systems/together/src/client/Bubble.luau#L53) | Bubble:Ride | `Sound:Play("whoosh", { pitch = 1.3 })` | whoosh |
| [Bubble.luau:54](../systems/together/src/client/Bubble.luau#L54) | Bubble:Ride | `Buzz("light")` |  |
| [Bubble.luau:71](../systems/together/src/client/Bubble.luau#L71) | Bubble:Finish | `Sound:Play("pop")` | pop |
| [Gather.luau:141](../systems/together/src/client/Gather.luau#L141) | Gather:_wait | `Moment( "land." .. weight, entry.spot.Position, { size = math.clamp(critter.h...)` |  |
| [Gather.luau:371](../systems/together/src/client/Gather.luau#L371) | Gather:_puppets | `Moment("land.heavy", row.to, { size = math.clamp(critter.height / 12, 0.5, 2....)` | thud |
| [Gather.luau:383](../systems/together/src/client/Gather.luau#L383) | Gather:_puppets | `Sound:Play("whoosh", { pitch = 0.6 })` | whoosh |
| [Hello.luau:77](../systems/together/src/client/Hello.luau#L77) | Hello:Waved | `Sound:Play("pop", { at = at, pitch = 1.2 })` | pop |
| [Hello.luau:146](../systems/together/src/client/Hello.luau#L146) | Hello:Hand | `Sound:Play("pop", { at = at })` | pop |
| [Hello.luau:241](../systems/together/src/client/Hello.luau#L241) | Hello:Step | `Sound:Play("perfect", { at = middle })` | perfect |
| [Hello.luau:242](../systems/together/src/client/Hello.luau#L242) | Hello:Step | `Sound:Play("wood", { at = middle, pitch = 1.6 })` | wood |
| [Hello.luau:243](../systems/together/src/client/Hello.luau#L243) | Hello:Step | `Buzz("medium")` |  |
| [Names.luau:96](../systems/together/src/client/Names.luau#L96) | Names:Step | `Sound:Play("cheer", { volume = 0.5 })` | cheer |
| [Plaza.luau:108](../systems/together/src/client/Plaza.luau#L108) | Plaza:Step | `Sound:Play("ready", { at = self.clockAt.Position, pitch = 0.7 })` | ready |
| [Plaza.luau:126](../systems/together/src/client/Plaza.luau#L126) | Plaza:Step | `Sound:Play("tick", { at = self.clockAt.Position, pitch = if left < 5 then 1.5 els...)` | tick |
| [Plaza.luau:292](../systems/together/src/client/Screens/Plaza.luau#L292) | build | `Sound:Play("heart")` | heart |
| [Visit.luau:113](../systems/together/src/client/Visit.luau#L113) | Visit:Stick | `Sound:Play("sticker", { at = at })` | sticker |
| [Visit.luau:115](../systems/together/src/client/Visit.luau#L115) | Visit:Stick | `Buzz("light")` |  |
| [Visit.luau:303](../systems/together/src/client/Visit.luau#L303) | Visit:Step | `Moment( if critter.height > 14 then "land.giant" else "land.heavy", entry.spo...)` | thud, step.giant |
| [Weekly.luau:77](../systems/together/src/client/Weekly.luau#L77) | Weekly:_crouch | `Sound:Play("bend", { at = self.plaza:Top().Position, pitch = 1.2 })` | bend |
| [Weekly.luau:78](../systems/together/src/client/Weekly.luau#L78) | Weekly:_crouch | `Band:Hush({ roll = 0.4 })` |  |
| [Weekly.luau:98](../systems/together/src/client/Weekly.luau#L98) | Weekly:_crouch | `Band:Resume()` |  |
| [Weekly.luau:99](../systems/together/src/client/Weekly.luau#L99) | Weekly:_crouch | `Band:Energy(0.1)` |  |
| [Weekly.luau:147](../systems/together/src/client/Weekly.luau#L147) | Weekly:_throw | `Moment("bang", top.Position, { size = 0.9 })` | bang, launch |
| [Weekly.luau:267](../systems/together/src/client/Weekly.luau#L267) | Weekly:Done | `Moment("record", self.world.feet())` | record |
| [init.luau:221](../systems/together/src/client/init.luau#L221) | news | `Sound:Play("cheer", { volume = if mine then 1 else 0.6 })` | cheer |
| [init.luau:224](../systems/together/src/client/init.luau#L224) | news | `Moment("record", world.feet())` | record |
| [init.luau:248](../systems/together/src/client/init.luau#L248) | news | `Sound:Play("heart")` | heart |

## world_clay

| where | in | call | sound |
|---|---|---|---|
| [Lens.luau:33](../systems/world_clay/src/client/Lens.luau#L33) | Lens.Start | `Sound:Play("splat")` | splat |
| [Moments.luau:45](../systems/world_clay/src/client/Moments.luau#L45) | noise | `Sound:Play(name)` |  |

## world_film

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:94](../systems/world_film/src/client/Moments.luau#L94) | room | `Sound:Play("fall", { at = at.cframe.Position, volume = 0.7 })` | fall |
| [Moments.luau:99](../systems/world_film/src/client/Moments.luau#L99) | room | `Sound:Note(step, { volume = 0.9, grid = 0.25 })` |  |
| [Moments.luau:101](../systems/world_film/src/client/Moments.luau#L101) | room | `Sound:Play("wood", { at = at.cframe.Position })` | wood |
| [Moments.luau:147](../systems/world_film/src/client/Moments.luau#L147) | room | `Sound:Play("wood", { at = at.cframe.Position, volume = 1.2, pitch = 0.7 })` | wood |
| [Moments.luau:211](../systems/world_film/src/client/Moments.luau#L211) | room | `Sound:Play("breath", { at = at.cframe.Position, volume = 0.8, pitch = 1.4 })` | breath |
| [Moments.luau:250](../systems/world_film/src/client/Moments.luau#L250) | room | `Sound:Play("cheer", { at = at.cframe.Position, volume = 0.5 + 0.2 * index })` | cheer |
| [Moments.luau:291](../systems/world_film/src/client/Moments.luau#L291) | room | `Sound:Play("whoosh", { at = at.cframe.Position, volume = 0.9 })` | whoosh |
| [Moments.luau:336](../systems/world_film/src/client/Moments.luau#L336) | room | `Sound:Play("toggle", { at = at.data.home.Position })` | toggle |
| [Place.luau:191](../systems/world_film/src/client/Place.luau#L191) | step | `Sound:Play("rip", { volume = 0.9 })` | rip |

## world_fluff

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:116](../systems/world_fluff/src/client/Moments.luau#L116) | idle | `Sound:Play("thud", { at = at.cframe.Position, volume = 0.5, pitch = 1.3 })` | thud |
| [Moments.luau:148](../systems/world_fluff/src/client/Moments.luau#L148) | idle | `Sound:Note(index * 2 - 2, { volume = 0.9, grid = 0.25 })` |  |
| [Moments.luau:149](../systems/world_fluff/src/client/Moments.luau#L149) | idle | `Sound:Play("bounce", { at = at.cframe.Position, volume = 0.5 })` | bounce |
| [Moments.luau:164](../systems/world_fluff/src/client/Moments.luau#L164) | idle | `Sound:Note(7, { volume = 1, grid = 0.25 })` |  |
| [Moments.luau:198](../systems/world_fluff/src/client/Moments.luau#L198) | idle | `Sound:Play("breath", { at = at.data.home.Position, volume = 1, pitch = 0.6 })` | breath |
| [Moments.luau:207](../systems/world_fluff/src/client/Moments.luau#L207) | idle | `Sound:Play("sneeze", { at = at.data.home.Position, volume = 1.3, pitch = 0.55 })` | sneeze |
| [Moments.luau:212](../systems/world_fluff/src/client/Moments.luau#L212) | idle | `Buzz("heavy")` |  |
| [Moments.luau:262](../systems/world_fluff/src/client/Moments.luau#L262) | idle | `Sound:Play("purr", { at = at.cframe.Position, volume = 1 })` | purr |
| [Moments.luau:266](../systems/world_fluff/src/client/Moments.luau#L266) | idle | `Sound:Play("squeak", { at = at.cframe.Position, volume = 0.7 })` | squeak |
| [Moments.luau:308](../systems/world_fluff/src/client/Moments.luau#L308) | idle | `Sound:Play("rustle", { at = at.cframe.Position, volume = 1 })` | rustle |
| [Moments.luau:312](../systems/world_fluff/src/client/Moments.luau#L312) | idle | `Sound:Note(step, { volume = 0.5, grid = 0.25 })` |  |
| [Moments.luau:356](../systems/world_fluff/src/client/Moments.luau#L356) | idle | `Sound:Note(({ 7, 4, 2, 4, 5, 2, 1, 0 })[index], { volume = 0.7, grid = 0.25 })` |  |
| [Place.luau:211](../systems/world_fluff/src/client/Place.luau#L211) | step | `Sound:Play("sneeze", { volume = 0.9 })` | sneeze |
| [Place.luau:215](../systems/world_fluff/src/client/Place.luau#L215) | step | `Sound:Play("sneeze", { at = camera * CFrame.new((index - 2) * 60, 0, -60), volume...)` | sneeze |

## world_foil

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:113](../systems/world_foil/src/client/Moments.luau#L113) | near | `Sound:Play("whoosh", { at = mouth.Position, pitch = 0.7, volume = 0.7 })` | whoosh |
| [Place.luau:230](../systems/world_foil/src/client/Place.luau#L230) | strike | `Sound:Play("bell", { at = V(0, place.Floor + BELL, 0), pitch = 0.6, volume = 0.9 ...)` | bell |
| [Place.luau:253](../systems/world_foil/src/client/Place.luau#L253) | flee | `Sound:Play( "squeak", { at = one.home.Position, pitch = 0.9 + one.seed % 0.5, vol...)` | squeak |

## world_jelly

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:23](../systems/world_jelly/src/client/Moments.luau#L23) | note | `Sound:Note(step, { volume = volume, grid = 0.25 })` |  |
| [Moments.luau:49](../systems/world_jelly/src/client/Moments.luau#L49) | note | `Sound:Play("wobble", { at = at.cframe.Position })` | wobble |
| [Moments.luau:182](../systems/world_jelly/src/client/Moments.luau#L182) | note | `Sound:Play("wobble", { volume = 0.9 })` | wobble |
| [Moments.luau:192](../systems/world_jelly/src/client/Moments.luau#L192) | note | `Sound:Play("splash")` | splash |
| [Moments.luau:224](../systems/world_jelly/src/client/Moments.luau#L224) | note | `Sound:Play("wobble", { at = d.home.Position })` | wobble |
| [Place.luau:259](../systems/world_jelly/src/client/Place.luau#L259) | far | `Sound:Note(step, { volume = 0.3 })` |  |

## world_painted

| where | in | call | sound |
|---|---|---|---|
| [Ceiling.luau:83](../systems/world_painted/src/client/Ceiling.luau#L83) | Ceiling.Burst | `Sound:Play("rip", { at = cframe.Position, volume = 0.8 })` | rip |
| [Moments.luau:92](../systems/world_painted/src/client/Moments.luau#L92) | near | `Sound:Play("whoosh", { at = tip, pitch = 0.8 + index * 0.06, volume = 0.5 })` | whoosh |
| [Moments.luau:214](../systems/world_painted/src/client/Moments.luau#L214) | near | `Sound:Play("rip", { at = at.cframe.Position, volume = 1 })` | rip |
| [Moments.luau:215](../systems/world_painted/src/client/Moments.luau#L215) | near | `Sound:Play("bell", { at = at.cframe.Position, pitch = 1.3, volume = 0.5 })` | bell |
| [Moments.luau:337](../systems/world_painted/src/client/Moments.luau#L337) | near | `Sound:Play("rustle", { at = data.joint, pitch = 0.8, volume = 1 })` | rustle |
| [Moments.luau:338](../systems/world_painted/src/client/Moments.luau#L338) | near | `Sound:Play("bell", { at = data.joint, pitch = 0.9, volume = 0.5 })` | bell |
| [Moments.luau:370](../systems/world_painted/src/client/Moments.luau#L370) | near | `Sound:Play("splash", { at = at.cframe.Position, pitch = 0.8, volume = 1 })` | splash |
| [Season.luau:127](../systems/world_painted/src/client/Season.luau#L127) | Season.Step | `Sound:Play( "splat", { at = at, pitch = ({ 0.8, 0.9, 1, 1.2, 1.35 })[data.note], ...)` | splat |

## world_plush

| where | in | call | sound |
|---|---|---|---|
| [Moments.luau:17](../systems/world_plush/src/client/Moments.luau#L17) | noise | `Sound:Play(name)` |  |
| [Quilt.luau:219](../systems/world_plush/src/client/Quilt.luau#L219) | Quilt.Burst | `Sound:Play("rip")` | rip |
| [Tangle.luau:23](../systems/world_plush/src/client/Tangle.luau#L23) | Tangle.Start | `Sound:Play(name)` |  |

## worlds

| where | in | call | sound |
|---|---|---|---|
| [Tower.luau:238](../systems/worlds/src/client/Screens/Tower.luau#L238) | build | `Sound:Note(place)` |  |
| [init.luau:103](../systems/worlds/src/client/init.luau#L103) | through | `Sound:Play("floor", { volume = 0.6 })` | floor |
| [init.luau:106](../systems/worlds/src/client/init.luau#L106) | through | `Band:Bang()` |  |
| [init.luau:107](../systems/worlds/src/client/init.luau#L107) | through | `Moment("floor", at, { colour = WorldList[Laws.art(to)].colours.base, normal =...)` | floor |
| [init.luau:170](../systems/worlds/src/client/init.luau#L170) | Worlds:Climb | `Band:Hush({ roll = HOLD })` |  |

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
| [init.luau:25](../core/client/Critters/init.luau#L25) |  | `Moment("land.light" | "land.heavy" | "land.giant")` | land, thud, step.giant |
| [init.luau:30](../core/client/Critters/init.luau#L30) |  | `Moment("evolve")` | charge, evolve |
| [init.luau:254](../core/client/Critters/init.luau#L254) | World:_cue | `Sound:Play("step." .. weight(h), sound)` | step. |
| [init.luau:261](../core/client/Critters/init.luau#L261) | World:_cue | `Moment("land." .. weight(h), at, { size = clamp(h / 12, 0.6, 3) })` |  |
| [init.luau:264](../core/client/Critters/init.luau#L264) | World:_cue | `Sound:Play(if h > 5 then "thud" else "land", sound)` | thud, land |
| [init.luau:273](../core/client/Critters/init.luau#L273) | World:_cue | `Moment("evolve", middle, options)` | charge, evolve |
| [init.luau:275](../core/client/Critters/init.luau#L275) | World:_cue | `Sound:Play("evolve", sound)` | evolve |
| [init.luau:282](../core/client/Critters/init.luau#L282) | World:_cue | `Sound:Play(cue[1], sound)` |  |

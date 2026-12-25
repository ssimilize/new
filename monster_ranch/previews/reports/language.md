# Spanish and Portuguese, read line by line

25 December 2026. Read by a language model, not by a native speaker. One child from Mexico, one from Spain and one from Brazil should still look at the ten worst and at the names on the map.

- **Read:** 2,170 English lines in 28 files, each in Spanish and Portuguese: 4,340 translated lines. Also the 7 of `core/client/Critters/Cards.luau` and `boot/first/Cover.client.luau`; those are fine.
- **Should change:** 135 lines (86 Spanish, 49 Portuguese), about 3 in 100. The list is `language.json`.
- **Clean:** every `%s` and `%d` is there and in order; no Spanish line lacks ¿ or ¡ where the English has ? or !; no wrong accents apart from "Bú".
- **Not read:** the texts of the old game (the systems that `content/Release.luau` lists under `sky`).
- **To apply:** `python build/lead/apply_language.py` looks, `--write` changes. A part of a path as argument takes only those files. Tried on a copy: 135 of 135 lines. Afterwards run the specs `Words` and `hero_studio` (`client_fit` measures whether names fit).

## Glossary

| English | Spanish | Portuguese | Note |
|---|---|---|---|
| Big, light, lights | luz, luces | luz, luzes | "Big" as a thing is always "light"; never "lo Grande" |
| Hill (a sleeping giant) | Colina | Colina | capital letter; a player's own hill is "colina" |
| kitten, horse, house, hill | gatito, caballo, casa, colina | gatinho, cavalo, casa, colina | the four sizes |
| Hollow | gruta | gruta | |
| land | tierra | terra | small letter |
| ranch | rancho | rancho | |
| patch (for the belt) | parche | emblema | Portuguese "remendo" mends a hole |
| heart | corazón | coração | |
| stitch | puntada | ponto de costura | "ponto" alone is a score point |
| cap (of an egg) | gorro | gorro | |
| dream | sueño | sonho | |
| to pocket, to put away | guardar | guardar | saving the game: guardar / salvar |
| bag | bolsa | bolsa | |
| basket | cesta | cesta | not "canasta" |
| sack (the Baron's) | saco | saco | never "meu saco" |
| stuff (what a body is made of) | material | material | |
| sleeper | quien duerme | quem dorme | |
| treat | bocado | petisco | not "premio", "dulce", "mimo", "guloseima" |
| crumb | miga | migalha | |
| ring | arena | arena | |
| lantern, lamp | farol, lámpara | lanterna, lâmpada | |
| zip | cremallera | zíper | not "cierre" |
| mold | molde | fôrma | with the accent |
| gate, door | puerta | portão, porta | Spanish has one word for both |
| cord, rope, thread | cordón, cuerda, hilo | cordão, corda, fio | |
| dinner bell, horn | campana de la cena, cuerno | sino do jantar, corneta | |
| memory, first time | recuerdo, primera vez | memória, primeira vez | |
| trick, power | truco, poder | truque, poder | |
| to ask (for a swap, a ride) | pedir, invitar | pedir, convidar | "preguntar" is only for questions |
| awakening | despertar | despertar | |
| Baron Most, Muchling | el barón, Muchito | o barão, Muitinho | |
| Mama Mountain | Mamá Montaña | Mamãe Montanha | |
| Toon Meadows, Jelly Lagoon, Clay Canyon | Praderas Toon, Laguna de Gelatina, Cañón de Plastilina | Campos Toon, Lagoa de Gelatina, Cânion de Massinha | |
| Plush Hills, Foil Fair, Painted Forest | Colinas de Peluche, Feria Brillante, Bosque Pintado | Colinas de Pelúcia, Feira Brilhante, Floresta Pintada | |
| Film City, Fluff Peaks, The Moon | Ciudad de Cine, Cimas de Pelusa, La Luna | Cidade do Cinema, Picos Fofos, A Lua | "Picos" is changed in Spanish |

Names of monsters stay as they are in English (`content/Lines.luau`).

## The ten worst

1. **"Not my sack!", Portuguese "Meu saco não!"** In Brazil "meu saco" is a vulgar word for a part of the body. The Baron's helper says it to every child. Now "Esse saco não!".
2. **"icing for a roof", Spanish "techo de betún".** Icing only in Mexico; everywhere else betún is shoe polish: a cake roofed with shoe polish. Now "glaseado".
3. **"Beanstalk", Spanish "Mata gigante".** It can be read "kills a giant", in a game about hugging giants. Now "Planta gigante".
4. **"Catcher of balls", Spanish "Cazapelotas".** In Spain "pelotas" are testicles as well, and compound words with it are insults. Now "Cazabalones". "La pelota" alone is harmless and stays.
5. **"Beetle shell", Spanish "Caparazón de bicho".** "Bicho" is a vulgar word in Puerto Rico. Now "escarabajo", which is also what the English says.
6. **"Zip Grin", Spanish "Sonrisa de cierre".** Reads as "closing smile". Three lines said "cierre", one said "cremallera"; now all say "cremallera".
7. **"Turned Out", Portuguese "Fora da forma".** Reads as "out of shape", unkind next to a picture of the player. The mold is "fôrma" with the accent.
8. **"Midnight Knot", Portuguese "Nó da meia-noche".** "Noche" is Spanish; it is "meia-noite".
9. **"A stitch costs %d stars", Portuguese "Um ponto custa %d estrelas".** Reads as "a point costs five stars". Now "Cada ponto de costura custa ...".
10. **"Who may ask" and "You have asked", Spanish "Quién pregunta", "Ya preguntaste".** That is asking a question. In the game it is inviting to a swap or a play fight. Now "Quién me invita", "Ya lo pediste".

Close behind: words of one country only (jalar, elote, charola, estambre, atorado, curita, audífonos, cachetes), and lines that made the player a boy ("¡Otro caballero!", "Sé más rápido", "Tranquilo").

## Good to know

- **Plural "you" in Spanish.** One line speaks to two players and uses the Latin American form ("Los dos pueden mover ..."). It is correct and polite in Spain, only a little formal. I left it.
- **"Huevo".** Also a rude word in Latin America, but there is no other word for an egg. Unavoidable, and every pet game has it.
- **Longer than 30 %.** Some new lines are longer than the English allows on a button: "Quién me invita" (label in the settings), "Tocar la campana" (button at night), and names of pieces such as "Sonrisa de cremallera" and "Com a corda toda". Somebody should look at these on a small phone.
- **Two translations of one thing.** Sixteen lines, most of them names of clothes and effects, stand in `hero_wear`, `hero_fx` or `hero_hair` with another text than in `content/Words.luau` ("Meltaway Tunic", "Drip Cuffs", "Crown Toes", "Wide Awake" ...). Words wins, so the player sees one only. The unused ones can be thrown away one day.

## Open questions about the English

| English now | What is unclear | Proposal |
|---|---|---|
| A puddle of Big in the evening; Take its Big out; give its Big back | "Big" as a thing is not explained in the line | A puddle of light in the evening; Take its lights out; give its lights back |
| Who may ask | ask what? | Who may invite me |
| You have asked. Wait a moment. | asked what? | You sent it. Wait for an answer. |
| It has to catch its breath. | an idiom | It needs a short rest. |
| This cord is wound up until tomorrow. | "wound up" is hard, and also means angry | This cord comes back tomorrow. |
| This week the body you bow with is the body you keep. | too much in one line | This week you cannot change size after the bow. |
| Bricks for the row in the yard | the thing is dominoes | Dominoes for the row in your yard |
| One lamp more in a hole or a den | nobody knows what it is for | One more light when you go into a hole |
| It takes two friends. | takes them where? | You need two friends for that. |
| Whoever wakes at night is out | "out" can mean "has lost" | The night animals are awake |
| Overdue Slips; Skirting Board; detention slips | words of adults | Late Notes; Wallpaper Skirt; notes from the teacher |
| Auto (in the settings) | Spanish "Auto" is a car; "Automática" is much longer | keep, or a gear picture beside it |
| Black Tie, White Lie; Knit Wit; Hairlift; Boo-mallow | puns that only work in English | keep; the translations found their own jokes |

**One spelling.** The English mixes American (color, mustache, practiced, canceled) with British (Two Colours, Moustache, practised, neighbour, pyjamas). Roblox players mostly read American: Two Colors, Mustache, practiced, neighbor, pajamas. The English is the key, so the code and both languages must change in the same step.

## Where the changes are

| File | Lines |
|---|---|
| `content/Words.luau` | 45 |
| `systems/hero_studio/src/shared/Text.luau` | 16 |
| `systems/folk/src/shared/Text.luau` | 14 |
| `systems/hero_fx/src/shared/Text.luau` | 11 |
| `systems/hero_hair/src/shared/Text.luau` | 9 |
| `systems/work/src/shared/Text.luau` | 7 |
| `systems/friends/src/shared/Text.luau` | 7 |
| `systems/hud/src/shared/Text.luau` | 7 |
| `systems/hero_wear/src/shared/Text.luau` | 5 |
| `systems/night/src/shared/Text.luau` | 4 |
| `systems/hero_wings/src/shared/Text.luau` | 3 |
| `systems/dreams/src/shared/Text.luau` | 2 |
| `systems/ring/src/shared/Text.luau` | 2 |
| `systems/home/src/shared/Text.luau` | 1 |
| `systems/chords/src/shared/Text.luau` | 1 |
| `systems/powers/src/shared/Text.luau` | 1 |

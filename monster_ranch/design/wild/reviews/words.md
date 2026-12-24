# Words review

**Keep:** short whole sentences that say what is in the world ("It would touch the moon.", "Nobody fits in there.").
**Keep:** refusals are kind and never blame the child ("Not just now.", "The sack waits for you.").
**Keep:** the folk have their own funny voices ("Sit down, sit down!", "Oh no. Oh dear. Hello.").
**Change first:** (1) make the book texts (Firsts, Ways, Works, Stuffs, Powers, cast) plain, American and translated; (2) one name per thing in ES/PT (lands, Hill, the Big); (3) replace the unfortunate or borrowed names (Cream pie, "judías", "Pegador de bolas", Octavio, Silkwing, Icewing).

Keys in quotes are the English text key in that file. "Text" = `systems/<name>/src/shared/Text.luau`.

## Decided (lead, 24 Dec 2026, 20:50Z)

All rows stand as written, except these. The English text is the key: who changes one also changes it in every `Text.luau`, spec and preview (grep it).

| what | decided |
|---|---|
| Big Mama | **Mama Mountain**, es Mamá Montaña, pt Mamãe Montanha (a minute later Mama Mountain sits in a hand). Only what a player reads; ids and comments stay |
| Octavio | **Pulpino** (id stays) |
| Jellow, Prismite, Lodebug | **Wibblet, Glintpip, Magbug** (ids stay). All other names of `names` are never shown any more (21.10): Silkwing, Icewing, Cragrump and the rest stay as they are |
| Gulp | stays: a common word, and he does what it says |
| Paw Corps | Fluff Scouts |
| Cream pie | Clown pie, es Tarta de payaso, pt Torta de palhaço |
| Bean counter | es Cuentalentejas, pt as it is |
| Catcher of balls | pt Craque da bola |
| Lands, es | Praderas Toon, Laguna de Gelatina, Cañón de Plastilina, Feria Brillante, Picos de Pelusa; the others as in `worlds` |
| Lands, pt | Campos Toon (Campinas is a city), Lagoa de Gelatina, Cânion de Massinha, Feira Brilhante, Picos Fofos; the others as in `worlds` |
| Hill, pt | Colina everywhere |
| SAY CHEESE! / Say Cheese, es | **¡SONRÍE!** / Sonríe. Not whisky: no drinks for grown-ups in this game |
| Ways 141 | Look after it until you find its mom |
| Names of content (materials, looks, powers, dreams, sizes, foods, sleepers, lands) | one place for es and pt: `content/Words.luau`, read by `Say.collect`; `core/tests/Words.spec` holds that every name is there and that no key is translated twice in two ways |

## A. Hard, wrong, long or out of voice

| where | now | better | why |
|---|---|---|---|
| content/Ways.luau:141 | Be its mother until you find her | Be its mom until you find hers | "her" reads as the baby |
| friends Text, content/Memories.luau:19 | First Big for a thing | First thing you grew | not understandable |
| hud Text | One white cloud batted into another | Bump two white clouds | "batted into" is hard |
| hud Text | Two weathers batted into each other | Bump two weathers together | same |
| hud Text | Kept in the air at night, three taps | Tap it up 3 times at night | a riddle, not a hint |
| content/Firsts.luau:333 | The snore one can ride | The snore you can ride | "one" is adult British |
| content/Firsts.luau:51 | The dog one races around | The dog you race around | same |
| content/Firsts.luau:323 | The stone where the paper boats capsize | The rock that flips paper boats | "capsize" is hard |
| content/Firsts.luau:175 | The picnic and its guests with six legs | Bugs at the picnic | long, roundabout |
| friends Text "Favourite snack" (Memories.luau:26) | Favourite snack | Favorite snack | source is American English |
| content/Works.luau:56,108,113,120 | colour, colours | color, colors | British spelling |
| content/Firsts.luau:491 | The mould that must stay level | The mold that must stay flat | British spelling |
| friends Text "Rolls in the mud...", "Jumps in a ring...", "Runs around nothing...", "Sings in a half circle...", "Walks in a ring...", "Winds through...", "Creeps apart..." | Rolls / Jumps / Runs / Sings / Walks / Winds / Creeps | Roll / Jump / Run / Sing / Walk / Wind / Creep | they are many; verbs disagree |
| friends Text "Sings in a half circle" | whoever is on steps forward | each takes a turn in front | "is on steps" misreads |
| friends Text "Two rings, one in the other..." | turning against each other around the noon | spinning opposite ways at noon | wrong English |
| friends Text "Draws a great eight..." | Draws a great eight into the land, ... never two in the middle. | Draw a big 8 on the ground and never bump. | long, hard to picture |
| friends Text "Run to their places..." | stand as a star picture | make a star shape | "star picture" is unclear |
| friends Text "Creep up behind you..." | when you turn round | when you turn around | British |
| friends Text "Lie on a heap..." | on a heap | in a heap | wrong English |
| work Text "Ride the one who shall wear it." | shall | will | old-fashioned |
| folk Text "Give away only what is there twice." | (as left) | Only give away doubles. | stiff, translated feel |
| dreams Text "Here that is of no use." | (as left) | No use here. | stiff word order |
| dreams Text "Choose friends of yours." | (as left) | Choose your friends. | shorter |
| hills Text "Too much of you for this door." | (as left) | You're too big for this door. | a puzzle to a child |
| hills Text "The land itself is about to do something." | (as left) | The land is up to something. | shorter, warmer |
| wild Text "You do not have so many lights." | (as left) | Not enough lights yet. | wrong-sounding English |
| folk Cast.luau:122 | Left, something, left! | Left, left, and... left? | sock joke does not land |
| folk Cast.luau:41 | Slippery, me! | So slippery! | British turn of phrase |
| content/Stuffs.luau:78 | Is not noticed. | Hard to spot. | cold, passive |
| content/Works.luau:182 | A second pair of eyes for others to look at | A twin for others to look at | idiom says the wrong thing |
| content/Works.luau:102 | One picture of her album, on her chest for ever | Wear one of her photos forever | stiff |
| content/Ways.luau:106 | Find out who is one too many | Find the fake one | idiom is hard |
| content/Ways.luau:124 | Meet it in a dream and wake up kindly | Meet it in a dream; wake it gently | "wake up kindly" is wrong |

## B. Names

| where | now | better | why |
|---|---|---|---|
| content/Foods.luau:43 | Cream pie | Clown pie | sexual slang in English |
| folk Text es "Bean counter" (Cast.luau:81) | Contador de judías | Cuentahabas | "judías" also reads as Jewish women |
| folk Text pt "Catcher of balls" (Cast.luau:186) | Pegador de bolas | Craque da bola | slang: flirt and testicles |
| pets Text vs worlds Text, es | Praderas Toon / Feria Brillante / Cañón de Arcilla / Laguna de Gelatina | Prados Toon / Feria Metalizada / Cañón de Plastilina / Laguna Gelatina | two names per land (keep worlds) |
| pets Text vs worlds Text, pt | Campinas Toon / Feira Brilhante / Cânion de Argila / Picos Fofos | Campos Toon / Feira Metalizada / Cânion de Massinha / Picos de Fofura | same |
| hud Text pt vs friends, nests, hero_studio | morro / Morro | colina / Colina | the Hills have two names |
| content/Lines.luau:87 | Cragrump | Cragbump | "rump" means bottom |
| content/Lines.luau:174 and :208 | Aurora Sage, Aurorawing (also coat Aurora, Aurelle, Aurowl) | Dawn Sage, Glowwing | five near-identical names |
| content/Lines.luau:66 and :174 | Glimmerjel, Glimmerowl | keep Glimmerjel; Skyowl | twin starts |
| content/Lines.luau:227 | Singulatoad | Swirltoad | cannot be said or read |
| content/Lines.luau:229 | Constellhare | Starhare | hard to read |
| hills Config.luau:295 | The Dowager | Granny Bun | adult word |
| content/Lines.luau:141 | Lodebug | Magbug | "lode" unknown, reads "load" |

## C. Names that belong to others (own knowledge, not searched)

| where | now | better | why |
|---|---|---|---|
| folk Cast.luau:178 | Octavio | Otto / Inkwell | Splatoon DJ Octavio, octopus; sure |
| content/Lines.luau:163 | Silkwing | Silkflit / Ribbonwing | Wings of Fire tribe; sure |
| content/Lines.luau:208 | Icewing | Frostflit / Chillwing | Wings of Fire tribe; sure |
| content/Lines.luau:66 | Jellow (teen Glimmerjel stays) | Jiggle / Wibblet | sounds like Jell-O brand; fairly sure |
| content/Lines.luau:172 | Prismite | Prismlet / Glintpip | Magic: The Gathering creature; fairly sure |
| hero_studio Text "Gulp", "Gulp's Toothbrush" | Gulp | Gobble / Nomnom | Spyro boss Gulp; sure name, low risk |
| content/Ways.luau:199, ranch texts | Big Mama | Mama Mountain / Mama Snooze | owl in Fox and the Hound; TMNT villain; sure, common phrase |
| hero_studio Text "Paw Corps" | Paw Corps | Fur Brigade / Fluff Scouts | close to PAW Patrol; unsure it matters |

## D. Spanish and Portuguese

| where | now | better | why |
|---|---|---|---|
| content Firsts, Ways, Works, Stuffs, Powers, Cast names | no translation found | add es and pt | book and signs stay English |
| hero_studio Text es "%s thanks for your weather" | %s gracias por tu clima | %s agradece tu clima | wrong meaning |
| hero_studio Text es "Next!" | ¡Ya casi! | ¡Siguiente! | means "almost" |
| hero_studio Text es "Top" | Arriba | Camisetas | means "up" |
| folk Text es "Splish and splash!" | ¡Chip y chop! | ¡Chof y chaf! | Spain's name for Chip 'n' Dale |
| friends Text es "Not met yet" | Aún no os conocéis | Sin conocer aún | "vosotros" breaks the tú voice |
| friends Text es "First mouse hole" | Primera ratonera | Primera madriguera | reads as mousetrap |
| friends Text es/pt "First Big for a thing" | Primer Big / Primeiro Big | Primera cosa agrandada / Primeira coisa aumentada | English left in |
| powers Text es "SAY CHEESE!" | ¡PATATA! | ¡WHISKY! | Latin American players |
| hero_studio Text es "Say Cheese" | Di patata | Di whisky | same, match the shout |
| hero_studio Text es "Far too cool" | Demasiado guay | Demasiado genial | Spain-only slang |
| folk Text es "What a present!" | ¡Menudo regalo! | ¡Qué regalo! | Spain-only, can sound sarcastic |
| hills Text pt "Too much of you for this door." | Tem você demais para esta porta. | Grande demais para a porta. | not Portuguese |
| powers Text pt "It has to catch its breath." | Ela precisa recuperar o fôlego. | Precisa recuperar o fôlego. | "Ela" clashes with "ele" elsewhere |
| work Text es "Ride it there first." | Primero llévalo montado hasta ahí. | Primero ve montado. | 70% longer |
| settings and hud Text es "Wild camera" | Cámara movida | Cámara loca | means a blurry shot |
| settings and hud Text pt "Wild camera" | Câmera agitada | Câmera maluca | stiff |
| hero_studio Text es "Wide Awake" | Bien despiertas | Sin sueño | odd feminine plural |

## E. Design talk instead of world talk

| where | now | better | why |
|---|---|---|---|
| content/Ways.luau:22 | Help while the server wakes a Hill | Help wake up a Hill | "server" breaks the world |
| content/Ways.luau:34 | Hatch their egg: the land decides its stuff | Hatch their egg. The land colors it in. | "stuff" as a term |
| content/Memories.luau:15, friends Text | First bath in another stuff | First magic bath | "stuff" as a term |
| content/Ways.luau:70 | Lose three beats to it, nicely | Let it win three times | "beats" is rules talk |
| content/Works.luau:147 | Her power is ready on the first beat | Her power is ready right away | "beats" is rules talk |
| home Text "A workplace stands on the ground." | (as left) | Put it on the ground. | "workplace" is a design word |
| home Text "A workplace stays. You can move it." | (as left) | It stays. You can move it. | same |
| friends Text "First problem put right" | (as left) | First thing you fixed | sounds like a report |
| friends Text "First far view as a hill" | (as left) | First look from up high | sounds like a checklist |

# Every word in the open world

Read on 25 December 2026: 2,113 English lines of the open world, each with its Spanish and Portuguese. English keys were not touched. "(waits)" in a table: another lane holds that system, so the line is only proposed.

## The voice, in ten rules

Good and bad are both from our own code.

| | Rule | Good | Bad |
|---|---|---|---|
| 1 | Say what happens, never what the rule is. | "It shakes its head." | "This one can only be found." |
| 2 | The world speaks, not the machine. | "The hat cannon" | "Every trick is one size larger" |
| 3 | One short sentence. The joke is the second one, and it is shorter. | "You flew through a garden. The garden noticed." | "You both can move, shrink and pocket what stands here. At the gate you can change your mind." |
| 4 | Only words a child of eight says. | "It would touch the moon." | "A scout of a corps that grooms giants, and the giants are our pets" |
| 5 | A no is friendly and says what is, not what you did wrong. | "He is still asleep." | "No use here." |
| 6 | Somebody small is always taken seriously. | "Three eggs follow you. One looks out, sees the world, and closes the lid again." | "Others laugh behind your back" |
| 7 | Nobody is left sad. After something is lost comes how it returns. | "The Baron has it all. In the morning it rolls home again." | "It has a banana in it, and no happy end." |
| 8 | Nobody is pulled back or held here. Tomorrow is a promise, not a duty. | "Look around for a week first. Watching is free!" | "Saving is slow right now. Stay a little!" |
| 9 | One thing has one name, in every system. | "Hill" with a capital is always somebody | "Big" in the refusals, "lights" everywhere else |
| 10 | Every language tells its own joke, and nobody knows whether the player is a boy or a girl. | "Finders Keepers" = "Achado não é roubado" | "Goose tamer" = "Domador de gansos" |

For es: Latin America, tú and ustedes, "se fue" and not "se ha ido". For pt: Brazil, você. Both: name the thing, the act or the face, never the player ("Con amor", not "Enamorado").

## The same thing with two names in English

| Names now | Where | Take |
|---|---|---|
| Big / lights | refusals of big and work ("You need more Big for that.") / wild, home ("Not enough lights yet.") | lights. es and pt already say luces and luzes |
| under the wool / under its cloud | walk / friends, hero_studio | cloud |
| Not now. / Not just now. / Just a moment. | clouds, leap, powers / twelve systems / tasks | Not just now. |
| Go closer. / Go nearer. / Go a little nearer. | mount / ring / tasks | Go a little closer. |
| Too far away. / It is too far away. | dreams, leap, odd / chain, clouds, home | Too far away. |
| Nobody is there. / Nobody is there just now. / Nobody is there any more. | five systems / work / night | Nobody is there. |
| Laundry Day / Washing Day | hero_fx, two pieces | Laundry Day / Out to Dry |
| Some Assembly Required / Some Assembly | hero_fx, two pieces | keep the first; the second: One More Head |
| Ready or Not | hero_fx and hero_studio, a set and a piece | on purpose, fine |
| color, mustache, neighbor / Colours, Moustache, neighbour, COLOURED, practise | effects / hair, village | American spelling everywhere, it is the spelling of Roblox |
| lift, pavement, plasters, rubber, queue, biscuits, trousers, pyjamas | hero_fx, hero_wear | elevator, sidewalk, bandages, eraser, line, cookies, pants, pajamas |

## Lines that had no Spanish and no Portuguese

Now in `content/Words.luau`, since their systems have no Text of their own: 14 lines that reach the screen from tasks, work, land, plush and jelly, for example "You need more Big for that.", "The rope is full." and "%s is on top of the three friends!".

Still English for everybody, and only code can change it:

- land, `Hem.luau`: "A stitch costs %d stars, and your home needs the ones you have." is filled in before it is translated, so no translation can ever be found. Hand the toast `{ text, C.price }` instead. Shorter: "A stitch costs %d stars."
- The letters on cards beside the monsters in `core/client/Critters` ("ALL ABOARD!", "TA DA!", "HEE HEE", "SORRY."). Most read as sounds; "ALL ABOARD!" and "SORRY." do not.
- `core/server/Data.luau` and `Kernel.luau`: the five messages when a save cannot be loaded. "Your data could not be loaded. Please rejoin." sounds like the machine: "We could not find your ranch just now. Please come in again."

## Names that look like something that exists

Listed, not decided. From memory, no search was made.

| Name | Where | Reminds of |
|---|---|---|
| Monster Ranch | the game | Monster Rancher (Koei Tecmo) |
| Icewing, Silkwing | monsters | two dragon tribes in the books Wings of Fire |
| Inklet, Inkraken | monsters | Inkling and Kraken in Splatoon |
| Cindlet | monster | Cyndaquil, a small fire animal |
| Tsunamander | monster | Charmander |
| Umbravolt | monster | Umbreon |
| Muchling | the Baron's helpers | Munchlax, Munchkin |
| Onceling | original pet | the Once-ler in The Lorax |
| Star Academy | dream world | the television show of that name |
| Block Meadow, Pixel Land | dream worlds | Minecraft, by the look more than by the name |
| Sugar Rush | hero set | the world in Wreck-It Ralph |
| Splinter | wooden sword | the rat in Teenage Mutant Ninja Turtles |
| Stitches | hero set | Stitch |
| Limit Breaker | hero set | Limit Break in Final Fantasy |
| King of Shadows | hero set | Shadow Monarch in Solo Leveling |
| STARSTORM | awakening | PSI Starstorm in EarthBound |
| Lost in Yellow, "endless yellow rooms" | hero set | the Backrooms |
| Lick of the Titans, "A scout of a corps" | hero pieces | Attack on Titan |
| Big Mama | the first monster, in design and old texts | the films; players read "Mama Mountain" |

Not a brand, but not for a child: "Nightreaper" (monster).

Changed because of this: the Portuguese "Chanel com trança" is now "Curtinho com trança".

# Line by line

## Names of the world (content/Words.luau)

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Warm Puffs | pt said "hot cuties" |  |  | Bombachas quentinhas |
| Lullaby shell | "concha" is a rude word in half of Latin America |  | Caracol arrullador |  |
| Others laugh behind your back | mean, a child may take it to heart; it is about the little one that rides there | There is something on your back | Algo en tu espalda da risa | Tem algo engraçado nas suas costas |
| First Hollow | "Vale" is a valley (or a voucher); the Hollow is a cave |  | Primera gruta | Primeira gruta |
| A ring of lanterns | "ruedo" is where bulls are fought | The lanterns on the square | Una arena con faroles |  |
| One color for hair, scarf, saddle or coat | "silla" is a chair |  | Un color para pelo, bufanda, montura o pelaje |  |
| The rock that flips paper boats | pt said the rock turns into boats |  |  | A pedra que derruba barquinhos |
| Bugs at the picnic | "bicho" is rude in Puerto Rico |  | Insectos en el pícnic |  |
| Somebody wears your clothes | read as if they were stolen |  | Alguien usa tu misma ropa | Alguém usa uma roupa igual à sua |
| Sly | a face, not a boy: gender |  | Picardía | Esperteza |
| Hold it right and give its Big back | Big had three names (size, "the big", big light); what one sees are lights | Hold it right and give its lights back | Sostenlo bien y devuélvele sus luces | Segure direito e devolva as luzes dele |
| Take its Big out and it stands there | Big had three names (size, "the big", big light); what one sees are lights | Take its lights out and there it stands | Sácale sus luces y ahí aparece | Tire as luzes e ele aparece |
| A puddle of Big in the evening | Big had three names (size, "the big", big light); what one sees are lights | A puddle of light in the evening | Un charco de luz al atardecer | Uma poça de luz à tardinha |
| First cup | "taça" is a wine glass; everywhere else it is "copa" |  |  | Primeira copa |
| A Muchling carries a bag that moves | an English name in the middle of the sentence; the joke needs its own word |  | Un Muchito lleva un saco que se mueve | Um Muitinho leva um saco que se mexe |
| Starts the fair | "arranca" also tears it out |  | Enciende la feria |  |
| Weather for the whole land | "tempo" reads as time |  |  | Clima para a terra toda |
| Weather on a string | "tempo" reads as time |  |  | Clima no barbante |
| A weather that is good for something | read "a time that is useful" | Weather that is good for something |  | Um clima que serve para algo |
| For ten minutes the shy ones of its color come to you | half a sentence | For ten minutes the shy ones of its color come | Por diez minutos vienen los tímidos de su color |  |
| Always one that somebody you met lately loves | nobody understands it at first reading | The favorite of somebody you met lately | Siempre la favorita de alguien que conociste | Sempre a favorita de alguém que você conheceu |
| The bath that changes her | clumsy |  |  | O banho que a transforma |
| Great hammock | "redona" is not a word |  |  | Grande rede |
| A kitten with a sash stamps on a molehill | "topera" is a word for gardeners |  | Un gatito con banda pisotea un montículo |  |
| Hatch their egg. The land colors it in. | "choque" also means shock |  |  | Cuide do ovo deles. A terra dá a cor. |
| Glides through the air. | clearer in English | Glides. |  |  |
| Gathers the land's lost things | clearer in English | Gathers what the land has lost |  |  |
| Jumps back to where it was five seconds ago. | clearer in English | Jumps back five seconds. |  |  |
| Foil | "papel plata" is said in Spain |  | Aluminio |  |
| Clown pie | "tarta" is said in Spain |  | Pastel de payaso |  |

## wild

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Not enough lights yet. | es said "you are not very bright" |  | Aún faltan luces. | Ainda faltam luzes. |
| Whoever wakes at night is out | es said "those who go out are out" | The night ones are up | Ya despertaron los que duermen de día | Quem dorme de dia já acordou |
| The bowl is still warm. Come back later. | "cuenco" is said in Spain |  | El tazón aún está caliente. Vuelve más tarde. |  |

## home

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| This lantern is still empty. Hold it to keep the ranch as it is. | "pulsado" is said in Spain | This lantern is empty. Hold it, and it keeps the ranch as it is. | Este farol está vacío. Mantenlo presionado y el rancho se guarda así. |  |
| First look under a Hill. | a Hill is somebody: capital letter |  | Primero busca bajo una Colina. | Primeiro olhe embaixo de uma Colina. |
| One step after the other. | every child knows this one | One step at a time. | Paso a paso. |  |
| This one can only be found. | a rule from a leaflet | Somebody has to find this one. | Este solo se encuentra por ahí. | Este só se acha por aí. |
| Not enough for that yet. | clearer in English | You need a little more for that. |  |  |
| Everything is back in its place. | "sitio" is said in Spain |  | Todo está otra vez en su lugar. |  |
| They want to stand in a row. Make some room. | "sitio" is said in Spain |  | Quieren estar en fila. Hazles un poco de lugar. (waits) |  |
| They are not here just now. | shorter |  | Ahora no está aquí. |  |
| You both can move, shrink and pocket what stands here. At the gate you can change your mind. | the longest line of the game | You both can move, shrink and pocket things here. Changed your mind? Go to the gate. |  |  |

## folk

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| This week two rings at once, one for each thumb. | "ruedo" is where bulls are fought |  | Esta semana, dos arenas a la vez, una para cada pulgar. |  |
| Bring three friends who have each won a ring. | "ruedo" is where bulls are fought | Bring three friends who have each won a fight. | Trae tres amigos que ya hayan ganado en la arena. |  |
| My chair thief is back! | the thief was a boy |  | ¡Otra vez a robar mi silla! | Voltou para roubar cadeira! |
| Goose tamer | the title goes to the player: gender | Goose whisperer | Doma gansos | Doma gansos |
| Bean counter | gender; beans are "frijoles" |  | Cuentafrijoles | Conta-feijões |
| Good to hold | gender; es had a wrong preposition | Good at hugs | Da buenos abrazos | Abraço nota dez |
| Finder of socks | gender, and too long | Sock finder | Buscacalcetines | Caça-meias |
| Knight of the pin | gender |  | Orden del alfiler | Ordem do alfinete |
| Good swimmer | gender |  | Nada como un pez | Nada como um peixe |
| Catcher of balls | gender | Ball catcher | Cazapelotas |  |
| I am not hiding. I sit. | "me siento" is also "I feel" | I am not hiding. I am sitting. | No me escondo. Estoy sentado. | Não me escondo. Estou sentado. |
| Back? How brave of you! | "¡qué valor!" means what a nerve |  | ¿Volviste? ¡Qué valiente! |  |
| Hoo! What a big sock! | the owl hooted in two ways |  | ¡Uuh! ¡Qué calcetín enorme! | Uuh! Que meia enorme! |
| Hoo! That makes a pair! | the owl hooted in two ways |  | ¡Uuh! ¡Ya hacen un par! | Uuh! Agora é um par! |
| Big slippers, big steps! | "zapatillas" are sneakers |  | ¡Grandes pantuflas, grandes pasos! |  |
| Now my toes are cold! | the toes are the joke |  | ¡Ahora tengo los dedos fríos! | Agora meus dedinhos estão frios! |
| Play the small cup on three evenings first. | evening, not afternoon |  | Juega primero la copa pequeña tres noches. |  |
| You have just asked. Wait a little. | clearer in English | You just asked. Wait a little. |  |  |
| Rinse, and again! | "aclarar" is said in Spain |  | ¡Enjuaga y otra vez! |  |
| Soft landing, wasn't it? | "¿a que...?" is said in Spain |  | ¿Verdad que fue suavecito? |  |
| Ha! Who squeaked there? | Spain's past tense | Ha! Who squeaked? | ¡Ja! ¿Quién chilló? | Ha! Quem guinchou? |
| Is it deep here? | "¿cubre?" is said in Spain |  | ¿Está hondo aquí? |  |
| Splish and splash! | "chof" is said in Spain |  | ¡Splish y splash! |  |
| Ho! Like my own three! | "¡jo!" is a mild curse in Spain, not a laugh |  | ¡Jojó! ¡Como mis tres! |  |
| Ho! My chair is gone! | "¡jo!" is a mild curse in Spain, not a laugh |  | ¡Jojó! ¡Mi silla no está! |  |
| I still hold your place! | "sitio" is said in Spain | I kept your place! | ¡Aún te guardo el lugar! |  |
| Only give away doubles. | as every child says it about stickers |  | Regala solo los repetidos. | Dê só os repetidos. |
| You have asked. Wait a moment. | Spain's past tense | You asked. Wait a moment. | Ya preguntaste. Espera un momento. |  |
| The prize has come after you! | Spain's past tense | The prize came after you! | ¡El premio vino detrás de ti! |  |
| A fellow knight! | long |  | ¡Otro caballero! | Outro cavaleiro! |
| That was too long ago. | too long |  | Eso fue hace mucho. | Isso faz muito tempo. |
| So slippery! | shorter |  | ¡Me resbalo! |  |
| Did I do that? | shorter |  |  | Fui eu? |

## friends

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| You are riding this one. | "montado" is a boy |  | Ya vas sobre este. | Você já está neste. |
| You ride it | "montado" is a boy |  | Ya lo montas |  |
| Weather | "tiempo" and "tempo" are also time |  | Clima | Clima |
| Sit in the grass like flowers, and pop out behind you. | one of them, where all the others are many |  | Se sientan en la hierba como flores y aparecen detrás de ti. | Sentam na grama como flores e aparecem atrás de você. |
| That name is not possible. Try another one. | clearer in English | That name does not work. Try another one. |  |  |
| Cap from the egg | clearer in English | Egg cap |  |  |
| %s more first times | clearer in English | %s more firsts |  |  |
| Creep up behind you in a row, and hide their faces when you turn around. | "te giras" is said in Spain |  | Se acercan en fila por detrás y se tapan la cara cuando volteas. |  |
| Not met yet | es stiff, pt three times as long |  | Aún no se conocen | Ainda por conhecer |
| Creep apart, and clack: a chain again. | 58 % too long |  | Se separan a rastras y, ¡clac!, otra vez cadena. | Se afastam e, claque: corrente de novo. |
| Your basket is empty. Treats grow by the roads. | long |  |  | Sua cesta está vazia. Há guloseimas à beira do caminho. |

## hero_studio

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Warm Puffs | pt said "hot cuties" |  |  | Bombachas quentinhas |
| I ate the old one. Oops. | es ate the old man, and in pt it was ruder than that |  | Me comí lo viejo. Ups. | Engoli a roupa velha. Ops. |
| In a mouse hole | "ratonera" is a mouse trap |  | En una madriguera |  |
| Rose Window | "rosácea" is an illness of the skin |  | Vitral de rosas | Vitral de rosas |
| Starfall Tail | "rabo" is a behind |  |  | Cauda estelar |
| Encore Tail | "rabo" is a behind |  |  | Cauda bis |
| Make friends with %s | "amigo" is a boy |  | Haz amistad con %s |  |
| In love | a face, not a boy: gender |  | Con amor | Com amor |
| Cheeky | a face, not a boy: gender |  | Travesura | Travessura |
| Sly | a face, not a boy: gender |  | Picardía | Esperteza |
| A scout of a corps that grooms giants, and the giants are our pets | gender, and a corps is an army | Somebody who gives giants a bath, and the giants are our pets | Del equipo que baña gigantes, y los gigantes son nuestras mascotas | Da equipe que dá banho em gigantes, e os gigantes são os nossos bichinhos |
| Lullaby | "nana" is a nanny |  | Canción de cuna |  |
| Amazed | the same; and "encantado" is enchanted |  |  | Uau |
| Calm | the same; and "encantado" is enchanted |  |  | Calma |
| A little shy | the same; and "encantado" is enchanted |  | Qué timidez | Que timidez |
| Far too cool | the same; and "encantado" is enchanted |  |  | Estilo demais |
| Just Woke Up | the same; and "encantado" is enchanted |  | Recién en pie |  |
| Lost in Yellow | the same; and "encantado" is enchanted |  | Todo amarillo | Tudo amarelo |
| Just Hatched | "just gone out", of what? |  | Del cascarón | Saído do ovo |
| On quiet feet | word for word |  | Sin hacer ruido | Pé ante pé |
| Here comes trouble | word for word |  | Aquí vienen problemas |  |
| Cartwheels | "voltereta" is a somersault |  | Vueltas de carro |  |
| Purr Phones | "cascos" are helmets |  | Audífonos ronrón |  |
| On Air Headset | "cascos" are helmets |  | Audífonos en vivo |  |
| The Vegetable of Destiny | "vegetal" is biology |  |  | O legume do destino |
| This is no code of a hero. | clearer in English | That is not a hero code. |  |  |
| Nobody knows this piece. | clearer in English | Nobody has ever seen this piece. |  |  |
| He needs more of it. | clearer in English | He needs more cloth. |  |  |
| Another one comes first. | clearer in English | First another one. |  |  |
| Hands on hips | "en jarras" is said in Spain |  | Manos en la cintura |  |
| Walking and running | "andar" is said in Spain |  | Caminar y correr |  |
| Sugar Rush | "subidón" is said in Spain |  | Locura de azúcar |  |
| Stream Cat | "en directo" is said in Spain |  | Gato en vivo |  |
| A sleepy streamer with a plug for a tail | "en directo" is said in Spain |  | Transmite con sueño y un enchufe por cola |  |
| An explorer of endless yellow rooms; wears the wallpaper, a ceiling lamp and two doors for wings | "papel pintado" is said in Spain |  | Explora salas amarillas sin fin; viste el papel tapiz, una lámpara de techo y dos puertas por alas |  |
| Somebody is hiding in the zip of a cuddly toy | "cremallera" is said in Spain |  | Alguien se esconde en el cierre de un peluche |  |
| For Dinner! | "ao jantar!" is said in Portugal |  |  | Vamos jantar! |
| Keep it on | Spain says "me lo dejo" |  | Me lo quedo |  |
| Cloud nine | "en la gloria" is said in Spain |  | En las nubes |  |
| Starry print | long |  | Estampado estelar | Estampa estelar |
| Beetle shell | long |  | Caparazón de bicho |  |
| You need more stars. | long |  | Te faltan estrellas. | Faltam estrelas. |
| Fluff Scouts | long |  | Exploradores Pelusa |  |

## hero_hair

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Chick Fluff | "penugem de pintinho" has a second meaning that parents will hear first |  |  | Penugem amarelinha |
| Shard | no child knows "esquirla"; "estilhaço" is shrapnel |  | Trocito | Caquinho |
| Sunkissed | a face, not a boy: gender |  | Un beso del sol | Um beijo do sol |
| Not Impressed | word for word; pt was a boy |  | No me impresiona | Não me impressiona |
| Half Asleep | a face, not a boy: gender |  | Casi durmiendo (waits) |  |
| Sly | a face, not a boy: gender |  | Picardía | Esperteza |
| Braided Bob | "Chanel" is a brand |  |  | Curtinho com trança |
| Tailwind Goggles | word for word |  | Gafas de viento | Óculos de vento |
| Cat Slit | a "rendija" is a crack in a wall |  | Pupila de gato | Pupila de gato |
| Royal Purple | everybody says "morado" |  | Morado real |  |
| Laughing | one word, one translation |  | Risa |  |
| Night Owl | this is how one says it |  | Ave nocturna |  |
| Two Colours | "colour" here, "color" everywhere else | Two Colors |  |  |
| Moustache | "mustache" in the effects | Mustache |  |  |
| Toadstool | "seta" is said in Spain |  | Hongo rojo |  |
| Tin Toy Cheeks | "mofletes" is said in Spain |  | Cachetes de lata |  |
| Cheeks Full | "mofletes" is said in Spain |  | Cachetes llenos |  |
| Rosy Circles | "mofletes" is said in Spain |  | Cachetes rosados |  |
| Whipped Cream Cat | "nata" is said in Spain |  | Gato de crema batida |  |
| Plaster | "tirita" is said in Spain | Bandage | Curita |  |
| Moon Tails | as above |  |  | Chiquinhas de lua |
| Sharp Wings | "rabillo" is said in Spain |  | Delineado afilado |  |
| Tin Drummer's Cap | twice as long as the English |  | Gorro de tamborcito | Quepe de tamborzinho |
| Hallway Pigtails | 80 % too long |  |  | Chiquinhas do corredor |
| Held by a Peg | long |  | Con una pinza | Com um pregador |

## hero_wings

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Throws Some Shade | "everything is shadows" is sad; now it is a joke |  | Da un poco de sombra | Faz uma sombrinha |
| Late Again | "atrasada" is a girl |  |  | Tarde de novo |
| Nothing to Draw | no child knows "desembainhar" |  |  | Nada na bainha |
| Finders Keepers | twice as long as the English |  | Lo hallé, es mío |  |
| Butter Side Out | long |  | Mantequilla por fuera | Manteiga por fora |
| Tied by Two Kittens | long |  | Lo ataron dos gatitos | Laço de dois gatinhos |

## hero_fx

Lane wear holds this system. Every es and pt below still waits for that lane; nothing was written.

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Hold on to the rope, everybody. Everybody! Who has the wrong side in front? | "agarrad" is only said in Spain |  | Agárrense todos de la cuerda. ¡Todos! ¿Quién trae la sábana al revés? (waits) |  |
| Breakfast Is Up | es also said "skip breakfast" |  | ¡Saltó el desayuno! (waits) | Café da manhã no ar (waits) |
| Two speech bubbles argue until they blush and turn into hearts. | "bocadillo" is a sandwich |  | Dos globos de diálogo discuten hasta que se sonrojan y se vuelven corazones. (waits) |  |
| It has practised all week. Nobody has said yes so far. | Spain's past tense; and it is a little sad | It practiced all week. You are the first. | Practicó toda la semana. Hasta ahora nadie dijo que sí. (waits) |  |
| A film about a cat. It has a banana in it, and no happy end. | the only sad joke | A film about a cat. It has a banana in it, and a very artistic ending. | Una película sobre un gato. Sale un plátano, y el final es muy artístico. (waits) | Um filme sobre um gato. Tem uma banana, e o final é muito artístico. (waits) |
| You ask the mirror who is the fairest. It has to look it up. | "la más bella" is a girl; and the line everybody knows was missing |  | Espejito, espejito, ¿quién brilla más? Tiene que buscarlo. (waits) | Espelho, espelho meu, quem brilha mais? Ele vai ter que pesquisar. (waits) |
| Pencil and Rubber | "goma" is also a tyre; and "rubber" is something else in America | Pencil and Eraser | Lápiz y borrador (waits) |  |
| Washing Day | the same name as Laundry Day |  | Día de tender (waits) | Dia de varal (waits) |
| For you. The duck has not been told. | the same, and stiff |  | Para ti. Al pato nadie le avisó. (waits) | Para você. Ninguém avisou o pato. (waits) |
| Somebody learned to twist balloons this morning. The last one is a snake. | the same, and stiff |  | Alguien aprendió esta mañana a hacer figuras con globos. La última es una serpiente. (waits) |  |
| Every sock you ever lost. They are fine. They have wings now. | the same, and stiff |  | Todos los calcetines que perdiste. Están bien. Ahora tienen alas. (waits) |  |
| Small Camp Fire | the land says "fogata" |  | Fogatita (waits) | Fogueirinha (waits) |
| You drop the anchor. The one it fell on brings it back. | knotted |  | Sueltas el ancla. Te la devuelve quien la recibió en la cabeza. (waits) |  |
| Lost balloons drift by, get a shock and stick to you until you shake them off. | a "calambre" is a cramp |  | Pasan globos perdidos, les da un chispazo y se te pegan hasta que te los sacudes. (waits) |  |
| Four balls of lint get a shock from you, cling together, and sneeze apart. | a "calambre" is a cramp |  | Les das un chispazo a cuatro pelusas: se pegan y se separan de un estornudo. (waits) |  |
| An empty page folds itself into a whole land, and a crane as big as a house. | "país" is a state |  | Una página vacía se pliega en una tierra entera y en una grulla grande como una casa. (waits) |  |
| Tiny City | the same name as Small Town |  |  | Minicidade (waits) |
| Upstairs Neighbor | "neighbour" in Village |  |  |  |
| COLOURED IN | the title beside it says "Colored In" | COLORED IN |  |  |
| It Was Not Me | "no he sido" is said in Spain |  | Yo no fui (waits) | Não fui eu (waits) |
| A golden lift comes down on a cloud. Ding. Your floor. | "ascensor" and "planta" are said in Spain | A golden elevator comes down on a cloud. Ding. Your floor. | Un elevador dorado baja en una nube. Ding. Tu piso. (waits) |  |
| Pit Crew | "boxes" is said in Spain |  | Equipo de pits (waits) |  |
| Four lamps are green, one is cross. Knock on it, and something enormous wakes up. | "enfadada" is said in Spain |  | Cuatro lámparas están verdes, una está enojada. Dale un golpecito y algo enorme se despierta. (waits) |  |
| You fish on a roof. What bites is the moon, and it sulks. | "enfurruñada" is said in Spain |  | Pescas en un tejado. Pica la luna, y hace pucheros. (waits) | Você pesca num telhado. Quem morde é a lua, e ela faz bico. (waits) |
| One bean, one second, and no gardener. | "alubia" is said in Spain |  | Un frijol, un segundo y ningún jardinero. (waits) |  |
| The sky had a tear. You had a needle. | "un roto" is said in Spain |  | El cielo tenía un hoyito. Tú tenías una aguja. (waits) |  |
| They have the cake, and they are leaving by air. | "tarta" is said in Spain |  | Tienen el pastel y se van volando. (waits) | Elas têm o bolo e estão indo pelo ar. (waits) |
| Mushrooms, freshly sprung. | "setas" and "muelle" are said in Spain |  | Hongos con resorte, recién salidos. (waits) |  |
| You knocked over the cup. The sugar has been waiting for this all week. | Spain's past tense |  | Volcaste la taza. El azúcar lo esperó toda la semana. (waits) |  |
| Bubble wrap, a mile of it. Two friends have cancelled everything else. | Spain's past tense |  | Plástico de burbujas, un kilómetro entero. Dos amigos cancelaron todo lo demás. (waits) |  |
| You dropped one crumb. They have told the others. | Spain's past tense |  | Se te cayó una miga. Ya les avisaron a las demás. (waits) |  |
| Somebody has walked through the paint. Nobody has seen anything, says the cat. | Spain's past tense |  | Alguien pisó la pintura. Nadie vio nada, dice el gato. (waits) |  |
| Angry, angry, angry, pop, happy. | "enfadado" is said in Spain |  | Enojado, enojado, enojado, pop, feliz. (waits) |  |
| You blew out the candle. The candle disagrees. | Spain's past tense |  | Apagaste la vela. La vela no está de acuerdo. (waits) |  |
| One knee, one fist, one crater. Bad for the knee, worse for the pavement. A mouse has plasters. | "tiritas" is said in Spain | One knee, one fist, one crater. Bad for the knee, worse for the street. A mouse has bandages. | Una rodilla, un puño, un cráter. Malo para la rodilla, peor para la acera. Un ratón trae curitas. (waits) |  |
| Every step is a door, and somebody lives behind it. They were in the bath. | "bañera" is said in Spain |  | Cada paso es una puerta y detrás vive alguien. Se estaba bañando. (waits) |  |
| Somebody has sat on you for three weeks. They would like to meet you now. | Spain's past tense |  | Alguien pasó tres semanas sentado encima de ti. Ahora quiere conocerte. (waits) |  |
| Somebody Has To | es 67 % too long |  | A alguien le toca (waits) | Sobrou para alguém (waits) |
| All Systems Purr | too long |  | Todo ronronea (waits) | Tudo ronronando (waits) |
| Yes, Still You | long |  | Sí, todavía tú (waits) |  |
| Look Out | capitals as in English titles |  |  | Cuidado aí (waits) |
| Lost Property | capitals as in English titles |  |  | Achados e perdidos (waits) |
| Dramatic Pause | capitals as in English titles |  |  | Pausa dramática (waits) |
| Special Delivery | capitals as in English titles |  |  | Entrega especial (waits) |
| Director's Cut | capitals as in English titles |  |  | Versão do diretor (waits) |
| Tea Time | capitals as in English titles |  |  | Hora do chá (waits) |
| Just One More | capitals as in English titles |  |  | Só mais uma (waits) |
| No Bread | capitals as in English titles |  |  | Sem pão (waits) |
| Garden Party | capitals as in English titles |  |  | Festa no jardim (waits) |
| Red Carpet | capitals as in English titles |  |  | Tapete vermelho (waits) |
| Handle With Care | capitals as in English titles |  |  | Manuseie com cuidado (waits) |
| Say Aah | capitals as in English titles |  |  | Diga aah (waits) |
| Nearly a Giraffe | capitals as in English titles |  |  | Quase uma girafa (waits) |
| Chain Reaction | capitals as in English titles |  |  | Reação em cadeia (waits) |
| Going South | capitals as in English titles |  |  | Rumo ao sul (waits) |
| Made-Up Constellations | capitals as in English titles |  |  | Constelações inventadas (waits) |
| Lost And Found | capitals as in English titles |  |  | Achei, é seu? (waits) |
| Stepping Stones | capitals as in English titles |  |  | De folha em folha (waits) |
| Hot Pan | capitals as in English titles |  |  | Panela quente (waits) |
| Free Hugs | capitals as in English titles |  |  | Abraços grátis (waits) |
| Deep Puddle | capitals as in English titles |  |  | Poça funda (waits) |
| Do Not Shake | capitals as in English titles |  |  | Não balance (waits) |
| Once Upon A Step | capitals as in English titles |  |  | Era uma vez um passo (waits) |
| Some Assembly | capitals as in English titles |  |  | Requer montagem (waits) |
| Make A Wish | capitals as in English titles |  |  | Faça um pedido (waits) |

## hero_wear

Lane wear holds this system. Every es and pt below still waits for that lane; nothing was written.

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Deck Breeches | "calzones" are underpants |  | Pantalón de cubierta (waits) |  |
| Black Tie, White Lie | the joke was turned round; "pajarita" is said in Spain |  | Moño negro, mentira blanca (waits) | Gravata preta, mentirinha (waits) |
| Half Asleep | gender |  | Casi durmiendo (waits) |  |
| Short Notice | the saying was translated word for word |  | Sin previo aviso (waits) | Em cima da hora (waits) |
| Tall Order | the same; and now the joke works again |  | Altas expectativas (waits) | Altas expectativas (waits) |
| Twirl Beat Skirt | word for word |  | Falda giratoria (waits) | Saia rodopiante (waits) |
| Drum Roll Cuffs | "de rufar" is no Portuguese |  |  | Punhos de tambor (waits) |
| Thud Boots | two nouns in a row |  | Botas retumbantes (waits) | Botas estrondosas (waits) |
| Wallflower Coat | "papel pintado" is said in Spain |  | Abrigo de papel tapiz (waits) |  |
| Zip Grin | "cremallera" is said in Spain |  | Sonrisa de cierre (waits) |  |
| Knob Turners | "pomo" is said in Spain |  | Giraperillas (waits) |  |
| Catch Me | "pillar" is said in Spain |  | A que no me atrapas (waits) |  |
| Squelch | "chof" is said in Spain |  | Chap chap (waits) |  |
| Overblown | twice as long as the English |  | Inflado de más (waits) |  |
| Scout Jacket | long |  | Chaqueta exploradora (waits) |  |
| Soundcheck Jacket | word for word, and too long |  | Chaqueta probando, probando (waits) | Jaqueta som, testando (waits) |

## work

Lane games holds this system. Every es and pt below still waits for that lane; nothing was written.

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Ride it there first. | "go mounted first" |  | Primero móntalo hasta allá. (waits) |  |
| Ride the one who shall pull it. | everywhere else it is "jalar" | Ride the one who will pull it. | Monta al que lo va a jalar. (waits) |  |
| They want to stand in a row. Make some room. | as in Home |  | Quieren estar en fila. Hazles un poco de lugar. (waits) |  |
| Nobody is here to smell it. | 52 % too long |  |  | Ninguém aqui para sentir o cheiro. (waits) |
| It has no picture yet. | long |  | Todavía no tiene foto. (waits) | Ainda não tem foto. (waits) |

## ring

Lane ring holds this system. Every es and pt below still waits for that lane; nothing was written.

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Wait until you are called. | "chamado" is a boy | Wait for your turn. |  | Espere chamarem você. (waits) |
| It has only just sat down. | clearer in English | It just sat down. |  |  |
| Not just now. | one sentence, one translation |  | Ahora no. (waits) |  |
| This fight is over. | "combate" is war; elsewhere it is "pelea" |  | Esta pelea ya terminó. (waits) |  |
| It has been seen. | Spain's past tense | Somebody saw it. | Ya lo vieron. (waits) |  |
| It has gone. | Spain's past tense | It is gone. | Ya se fue. (waits) |  |
| Your friend has gone. | Spain's past tense | Your friend is gone. | Tu amigo se fue. (waits) |  |
| Four against one is enough. | long |  | Cuatro contra uno ya basta. (waits) |  |
| It cannot become that now. | long | It cannot be that now. | Ahora no puede ser eso. (waits) |  |

## chords

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| It has never seen anything. Show it three new things! | "enséñale" is also teach |  | Nunca ha visto nada. ¡Muéstrale tres cosas nuevas! |  |
| It sulks. Let it win! | "enfurruñado" is said in Spain; too long | It is sulking. Let it win! | Hace berrinche. ¡Déjalo ganar! | Ficou emburrado. Deixe ganhar! |
| It wants a real try! | stiff and 70 % too long | Play for real! | ¡Juega en serio! | Jogue para valer! |

## chain

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Not while something is being built. | an instruction leaflet | When the building is done. | Cuando termine la obra. | Quando a obra acabar. |

## clouds

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Every water is a bath of another stuff | "material" is a word from a form | Every puddle is a magic bath | Cada agua te baña de algo distinto | Cada água dá um banho diferente |
| The last weather still hangs in the air here. | "paira" is a word for poems |  |  | O último clima ainda está no ar aqui. |

## dreams

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Choose your friends. | "amigos tuyos" is no Spanish |  | Elige a tus amigos. | Escolha seus amigos. |
| Everybody is dreaming just now. Try again in a minute. | stiff |  | Todos están soñando ahora. Intenta en un minuto. |  |
| You cannot get in there. | clearer in English | You do not fit in there. |  |  |
| There is still something in the way. | shorter to understand |  | Todavía hay algo en el camino. |  |
| %d floors deep | geology, and too long |  | %d pisos abajo | %d andares abaixo |
| No use here. | too long | Not here. | Aquí no sirve. |  |

## hills

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| You're too big for this door. | long, and "grande" about a child | You do not fit through this door. | ¡No cabes por esta puerta! |  |

## hold

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Not just now. | one sentence, one translation |  | Ahora no. |  |
| Your basket has none of these. | clearer in English | None of these in your basket. |  |  |

## hud

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Saving is slow right now. Stay a little! | sounds like a trick to keep a child here | Saving is slow right now. One moment! |  |  |
| Hidden | a girl was "oculto" |  | Ya no se ve | Não aparece mais |
| Held into the smoke of a camp | "segurada na" is no Portuguese |  |  | Parada na fumaça de um acampamento |
| Who may ask | clearer in English | Who may ask me |  |  |
| Every trick is one size larger | clearer in English | Every trick is one size bigger |  |  |

## nests

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Make friends with your first Hill, then they will nest. | "amigo" is a boy |  | Haz amistad con tu primera Colina y harán un nido. |  |
| There is no such egg. | clearer in English | That egg is not here. |  |  |

## night

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| The Baron has it all. In the morning it rolls home again. | es: the Baron rolled home |  | El barón lo tiene todo. En la mañana todo vuelve rodando a casa. |  |
| They left something in the hedge. | "cerca" is a fence; no child knows "seto" | They left something in the bushes. | Dejaron algo en el arbusto. | Deixaram algo no arbusto. |
| %s rings the bell. Help is welcome! | stiff |  | %s toca la campana. ¡Toda ayuda sirve! |  |
| The Baron is somewhere else tonight. Try again in a minute. | "sitio" is said in Spain |  | El barón está en otro lado esta noche. Intenta en un minuto. |  |
| Only friends open the door to you yet. | "de momento" is said in Spain | For now, only friends open the door to you. | Por ahora solo te abren tus amigos. |  |

## powers

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| It has to catch its breath. | a duty | It is catching its breath. | Está recuperando el aliento. | Está recuperando o fôlego. |
| STRIKE! | "pleno" is said in Spain |  | ¡STRIKE! |  |
| Jump at a lamp: warm air carries kittens | 55 % too long |  | Salta junto a una lámpara: el aire tibio alza gatitos | Pule perto da lâmpada: o ar quente leva gatinhos |

## village

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| Your light made it fit! | clumsy |  |  | Com a sua luz, serviu! |
| It fits! Thank you! | too long |  | ¡Quedó perfecto! ¡Gracias! | Serviu certinho! Valeu! |
| A neighbour lends you the light. | "from the neighbourhood" is a form; 44 % too long | A neighbor lends you the light. | Alguien de al lado te presta la luz. | Alguém aqui do lado empresta a luz. |

## walk

| English | what is wrong | better English | better es | better pt |
|---|---|---|---|---|
| That land is still under the wool. | wool here, a cloud in the book and in the wardrobe | That land is still under its cloud. |  |  |
| He is lying there already. | "tumbado" is said in Spain |  | Ya está acostado allí. |  |
| All beds are taken there. | too long | All the beds there are taken. | Allí no queda ninguna cama. |  |

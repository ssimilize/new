# The eight anime sets in the hero studio: rows to paste

Written by lane hero-wings for the lane that owns `systems/hero_studio`. The pieces carry `set = "<id>"` and are found by themselves; until `Sets.luau` knows the id they
stand in the studio as single things for hearts, not as a set. `world` and `spark` are proposals. Names and ideas are those of `design/hero/anime-sets.json`; `tests/sets.spec`
reads only `design/hero/sets.json`, so it has to read this second file too. Done and committed: the first four. The others come one after the other today.

## `src/shared/Sets.luau`

```lua
set("nightschool", "Night School", "film", 0x2C3A66, "embers", "Pupils who learn to send ghosts to bed; the seals that circle them are detention slips"),
set("moonpatrol", "Moonlit Patrol", "moon", 0x26356F, "stars", "A sword bearer of old times who only guards the moon; the coat shows the moon as it stands tonight"),
set("grandvoyage", "Grand Voyage", "jelly", 0x5A2A55, "splash", "A captain without a ship: the coat is the sail, and its lining is the map"),
set("ribbonvow", "Ribbon Vow", "toon", 0xD6336C, "hearts", "A magical heroine whose bow is as large as she is, tied by two star kittens"),
set("limitbreaker", "Limit Breaker", "comic", 0x7A2338, "sparks", "Somebody who trains with real weights and is about to take them off"),
set("setpoint", "Last Set Point", "foil", 0x4FB3E8, "stars", "The last ball of the last match; the number on her back is her best height"),
set("pawcorps", "Paw Corps", "fluff", 0x2B7F86, "feathers", "A scout of a corps that grooms giants, and the giants are our pets"),
set("pilotzero", "Pilot Zero", "foil", 0xBCA9DE, "sparks", "A pilot whose robot has gone on holiday and left only its hands"),
```

## `src/shared/Text.luau`, es

```lua
["Night School"] = "Escuela nocturna",
["Pupils who learn to send ghosts to bed; the seals that circle them are detention slips"] = "Alumnos que aprenden a mandar a dormir a los fantasmas; los sellos que los rodean son avisos de castigo",
["Moonlit Patrol"] = "Patrulla lunar",
["A sword bearer of old times who only guards the moon; the coat shows the moon as it stands tonight"] = "Un espadachín de otros tiempos que solo guarda la luna; el abrigo muestra la luna tal como está esta noche",
["Grand Voyage"] = "Gran travesía",
["A captain without a ship: the coat is the sail, and its lining is the map"] = "Un capitán sin barco: el abrigo es la vela y su forro es el mapa",
["Ribbon Vow"] = "Promesa de lazo",
["A magical heroine whose bow is as large as she is, tied by two star kittens"] = "Una heroína mágica con un lazo tan grande como ella, atado por dos gatitos estrella",
["Limit Breaker"] = "Rompelímites",
["Somebody who trains with real weights and is about to take them off"] = "Alguien que entrena con pesas de verdad y está a punto de quitárselas",
["Last Set Point"] = "Último punto",
["The last ball of the last match; the number on her back is her best height"] = "La última pelota del último partido; el número de la espalda es su mejor altura",
["Paw Corps"] = "Cuerpo de Patas",
["A scout of a corps that grooms giants, and the giants are our pets"] = "Exploradora de un cuerpo que asea a gigantes, y los gigantes son nuestras mascotas",
["Pilot Zero"] = "Piloto Cero",
["A pilot whose robot has gone on holiday and left only its hands"] = "Un piloto cuyo robot se fue de vacaciones y solo dejó las manos",
```

## `src/shared/Text.luau`, pt

```lua
["Night School"] = "Escola noturna",
["Pupils who learn to send ghosts to bed; the seals that circle them are detention slips"] = "Alunos que aprendem a mandar fantasmas para a cama; os selos que os rodeiam são avisos de detenção",
["Moonlit Patrol"] = "Patrulha ao luar",
["A sword bearer of old times who only guards the moon; the coat shows the moon as it stands tonight"] = "Um espadachim de outros tempos que só guarda a lua; o casaco mostra a lua como ela está esta noite",
["Grand Voyage"] = "Grande travessia",
["A captain without a ship: the coat is the sail, and its lining is the map"] = "Um capitão sem navio: o casaco é a vela e o forro é o mapa",
["Ribbon Vow"] = "Promessa de laço",
["A magical heroine whose bow is as large as she is, tied by two star kittens"] = "Uma heroína mágica com um laço do tamanho dela, amarrado por dois gatinhos estrela",
["Limit Breaker"] = "Quebra-limites",
["Somebody who trains with real weights and is about to take them off"] = "Alguém que treina com pesos de verdade e está prestes a tirá-los",
["Last Set Point"] = "Último ponto",
["The last ball of the last match; the number on her back is her best height"] = "A última bola do último jogo; o número nas costas é a melhor altura dela",
["Paw Corps"] = "Corpo das Patas",
["A scout of a corps that grooms giants, and the giants are our pets"] = "Batedora de um corpo que cuida de gigantes, e os gigantes são os nossos bichinhos",
["Pilot Zero"] = "Piloto Zero",
["A pilot whose robot has gone on holiday and left only its hands"] = "Um piloto cujo robô saiu de férias e deixou só as mãos",
```

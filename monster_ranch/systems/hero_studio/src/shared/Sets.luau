--!strict
--[[
	Sets: themes over several slots, from design/hero/sets.json and anime-sets.json, which have the last word on names and ideas
	(tests/sets.spec compares them; a new wording there needs its es and pt in Text.luau). A piece belongs to one by its own `set`. A set nobody has
	built a piece for yet is not shown. `world` is where its parcels hang: a floor of the tower, or a dream.
	Three pieces give its spark, all of them its entrance, aura and awakening (whatever of the set lies in those slots).

		{ id, name, idea, world, colour = 0xRRGGBB of its card, spark = the sprite that glitters around who wears three }
]]

export type Set = { id: string, name: string, idea: string, world: string, colour: number, spark: string }

local function set(id: string, name: string, world: string, colour: number, spark: string, idea: string): Set
	return { id = id, name = name, idea = idea, world = world, colour = colour, spark = spark }
end

local Sets = {
	List = {
		-- Made of a land itself (design/hero/lands); the tailor there sews them first. Those of the three lands of the first release lead.
		set(
			"stillwet",
			"Still Wet",
			"toon",
			0xFFF8E6,
			"stars",
			"A drawing that got up before the ink was dry"
		),
		set(
			"readyornot",
			"Ready or Not",
			"plush",
			0x35B6A6,
			"stars",
			"Somebody is hiding in the zip of a cuddly toy"
		),
		set(
			"wobble",
			"One Wobble Behind",
			"jelly",
			0xFF4F93,
			"stars",
			"A dessert that got out of the mold too early"
		),
		set("byhand", "By Hand", "clay", 0xDD6B3C, "stars", "A knight kneaded by somebody with big thumbs"),
		set(
			"dontletgo",
			"Don't Let Go",
			"foil",
			0xE8274B,
			"sparks",
			"A balloon, and only the weights on her shoes keep her on the ground"
		),
		set(
			"nearlydone",
			"Nearly Done",
			"painted",
			0x2B50D6,
			"stars",
			"A picture somebody went to lunch from"
		),
		set("taketwo", "Take Two", "film", 0x1B1B21, "stars", "The star of a very old film walked out of it"),
		set(
			"tumbledry",
			"Tumble Dry Low",
			"fluff",
			0xFF8A66,
			"sparks",
			"Straight out of the dryer, with every lost sock"
		),
		set("fallsup", "Falls Up", "moon", 0x1D1A4C, "stars", "Half day, half night, and her crumbs fall up"),
		-- The others.
		set(
			"stormstar",
			"Star Storm",
			"toon",
			0x5B46B8,
			"stars",
			"A runner whose scarf is the tail of a comet"
		),
		set(
			"surge",
			"Candlelight",
			"comic",
			0xFFC93C,
			"sparks",
			"A living candle that is not afraid of the dark; the hair is its flame"
		),
		set(
			"shadowking",
			"King of Shadows",
			"film",
			0x3A2F6B,
			"smoke",
			"The king of shadows is a sleepy cat, and it naps on your back"
		),
		set(
			"paperwind",
			"Paper Wind",
			"toon",
			0xB6F5D8,
			"feathers",
			"A wind ninja with two pinwheels for wings"
		),
		set("encore", "Neon Encore", "neon", 0xFF7A1A, "sparks", "A pop star with wings of sound"),
		set(
			"foxlantern",
			"Fox of the Lanterns",
			"shrine",
			0xE02F4B,
			"embers",
			"A shrine fox with a fan of seven tails"
		),
		set(
			"dragonlord",
			"Lord of Lost Socks",
			"clay",
			0x9C1F4A,
			"embers",
			"A proud dragon lord whose treasure is one odd sock"
		),
		set(
			"sixwings",
			"Six Wings",
			"fluff",
			0x6CC5FF,
			"feathers",
			"An angel with six wings and one halo too many"
		),
		set("cometunit", "Comet Unit", "foil", 0x5E1A44, "sparks", "A small cat-eared robot knight"),
		set(
			"streamcat",
			"Stream Cat",
			"jelly",
			0xB79BFF,
			"hearts",
			"A sleepy streamer with a plug for a tail"
		),
		set("tinyterror", "Tiny Terror", "kaiju", 0x7BE05A, "smoke", "A giant monster, but as pyjamas"),
		set(
			"lanternmoth",
			"Lantern Moth",
			"painted",
			0x222A66,
			"fireflies",
			"A calm swordsman with wings of paper light"
		),
		set("moonwitch", "Moon Witch", "moon", 0x5B46B8, "stars", "A witch whose book flies by itself"),
		set(
			"crosswind",
			"Captain Crosswind",
			"jelly",
			0xC4472A,
			"splash",
			"A sky pirate who flies with his own sails"
		),
		set(
			"gemqueen",
			"Queen of Sparkle",
			"film",
			0xFF4FA0,
			"stars",
			"A diva with a peacock fan of crystal"
		),
		set("hatched", "Just Hatched", "toon", 0xFFE27A, "feathers", "A child that never quite left its egg"),
		set("windup", "Wind-Up", "foil", 0x35D0B5, "sparks", "A tin toy with a key in its back"),
		set(
			"toasted",
			"Fully Toasted",
			"plush",
			0xC98A4B,
			"crumbs",
			"A toaster as a onesie; the wings are toast"
		),
		set(
			"firstcheese",
			"First on the Cheese",
			"moon",
			0xF2673A,
			"stars",
			"An astronaut who planted the flag on a cheese moon"
		),
		set(
			"yellowrooms",
			"Lost in Yellow",
			"clay",
			0xFFD257,
			"dust",
			"An explorer of endless yellow rooms; wears the wallpaper, a ceiling lamp and two doors for wings"
		),
		set("comet", "The Comet", "comic", 0x2C6E8F, "embers", "A masked comic hero with a burning cape"),
		set(
			"laurel",
			"Off the Pedestal",
			"fluff",
			0xE8CE86,
			"petals",
			"A marble statue that got bored and left its temple; a piece of the pedestal still sticks to each foot"
		),
		set("stitches", "Stitches", "plush", 0xFF86B2, "hearts", "A cuddly mascot with one thing wrong"),
		-- The eight anime sets (design/hero/anime-sets.json): real kinds of clothes, ideas of our own.
		set(
			"nightschool",
			"Night School",
			"film",
			0x2C3A66,
			"embers",
			"Pupils who learn to send ghosts to bed; the seals that circle them are detention slips"
		),
		set(
			"moonpatrol",
			"Moonlit Patrol",
			"moon",
			0x26356F,
			"stars",
			"A sword bearer of old times who only guards the moon; the coat shows the moon as it stands tonight"
		),
		set(
			"grandvoyage",
			"Grand Voyage",
			"jelly",
			0x5A2A55,
			"splash",
			"A captain without a ship: the coat is the sail, and its lining is the map"
		),
		set(
			"ribbonvow",
			"Ribbon Vow",
			"toon",
			0xD6336C,
			"hearts",
			"A magical heroine whose bow is as large as she is, tied by two star kittens"
		),
		set(
			"limitbreaker",
			"Limit Breaker",
			"comic",
			0x7A2338,
			"sparks",
			"Somebody who trains with real weights and is about to take them off"
		),
		set(
			"setpoint",
			"Last Set Point",
			"foil",
			0x4FB3E8,
			"stars",
			"The last ball of the last match, and nobody has let it touch the floor yet"
		),
		set(
			"pawcorps",
			"Fluff Scouts",
			"fluff",
			0x2B7F86,
			"feathers",
			"A scout of a corps that grooms giants, and the giants are our pets"
		),
		set(
			"pilotzero",
			"Pilot Zero",
			"foil",
			0xBCA9DE,
			"sparks",
			"A pilot whose robot has gone on holiday and left only its hands"
		),
	} :: { Set },
	ById = {} :: { [string]: Set },
}
for _, row in Sets.List do
	Sets.ById[row.id] = row
end

return Sets

--[[
	Lines: the 36 pets, four for each world, one of each rarity. A line grows through four forms (Laws.FORMS);
	`name` is what everybody sees, at all four sizes (design/wild/NUMBERS.md 21.10). `names` are baby, teen and adult of the first game;
	the wild lands never show the other two.

	  id       the line; also the name of its body in core/client/Critters
	  world    the nest she hatches from             rarity  1 common, 2 uncommon, 3 rare, 4 legendary
	  trick    what she does on a flight (Tricks)    fall    seconds from the ramp to the plank
	  colour   her main colour; glow = the colour of her trail, scarf and trick
]]

export type Line = {
	id: string,
	name: string,
	names: { string },
	world: string,
	rarity: number,
	trick: string,
	fall: number,
	colour: Color3,
	glow: Color3,
}

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function line(
	id: string,
	world: string,
	rarity: number,
	trick: string,
	fall: number,
	colour: number,
	glow: number,
	names: { string }
): Line
	return {
		id = id,
		name = names[1],
		names = names,
		world = world,
		rarity = rarity,
		trick = trick,
		fall = fall,
		colour = rgb(colour),
		glow = rgb(glow),
	}
end

local List: { Line } = {
	line("staticat", "toon", 1, "bolt", 0.55, 0xFFD93B, 0x7DF3FF, { "Staticat", "Sparkitty", "Voltpanther" }),
	line("budling", "toon", 2, "updraft", 0.6, 0x7ED957, 0xFF9EC4, { "Tulibun", "Petalhop", "Bloomhare" }),
	line("inklet", "toon", 3, "copy", 0.7, 0x5B3FA8, 0x3FE0C5, { "Inklet", "Murkling", "Inkraken" }),
	line("cometkit", "toon", 4, "comet", 0.55, 0x4F7BFF, 0xFFB347, { "Cometkit", "Meteorlynx", "Supernova" }),
	line(
		"bubblin",
		"jelly",
		1,
		"bubble",
		0.65,
		0x4FC3F7,
		0xE6FBFF,
		{ "Bubblin", "Brinelotl", "Tsunamander" }
	),
	line("jellow", "jelly", 2, "float", 0.75, 0xB6F24A, 0xFFF27A, { "Wibblet", "Glimmerjel", "Voltmedusa" }),
	line(
		"tempestray",
		"jelly",
		3,
		"bolt",
		0.8,
		0x3C6FD1,
		0xFFE45C,
		{ "Tempestray", "Squallwing", "Maelstrom Ray" }
	),
	line(
		"gulperling",
		"jelly",
		4,
		"blackhole",
		0.75,
		0x2B2F77,
		0x7CFFB2,
		{ "Gulperling", "Lurefang", "Trenchmaw" }
	),
	line("pebblet", "clay", 1, "slam", 0.85, 0xA08A74, 0x9CCB5A, { "Pebblet", "Cragrump", "Boulderback" }),
	line("mudpuff", "clay", 2, "lasso", 0.65, 0x8B5E3C, 0xB7D66B, { "Mudpuff", "Bogtoad", "Mireback" }),
	line(
		"castlet",
		"clay",
		3,
		"bubble",
		0.85,
		0xE9CF9A,
		0x63C7C0,
		{ "Castlet", "Turretsnail", "Citadelsnail" }
	),
	line(
		"scarabit",
		"clay",
		4,
		"comet",
		0.7,
		0xE9A825,
		0x2FC9BE,
		{ "Scarabit", "Sunscarab", "Pharaoh Beetle" }
	),
	line("mochibun", "plush", 1, "cloud", 0.6, 0xFFE9E4, 0xFFB3C7, { "Mochibun", "Mooncrest", "Jadehare" }),
	line(
		"pengling",
		"plush",
		2,
		"updraft",
		0.7,
		0x35508F,
		0xBDEBFF,
		{ "Flippolo", "Floeglider", "Emperor Floe" }
	),
	line("drizzlet", "plush", 3, "bloom", 0.8, 0x9DB7D5, 0x6FB7FF, { "Pitterpat", "Rainpuff", "Nimbuff" }),
	line(
		"tinselkit",
		"plush",
		4,
		"echo",
		0.55,
		0xD8433B,
		0xFFE08A,
		{ "Tinselkit", "Garlandfox", "Yuletail" }
	),
	line(
		"nullkit",
		"foil",
		1,
		"blackhole",
		0.55,
		0x2E1F4F,
		0xB36BFF,
		{ "Nullkit", "Voidlynx", "Eventide Lynx" }
	),
	line("lodebug", "foil", 2, "lasso", 0.7, 0x8892A6, 0xFF5D5D, { "Magbug", "Ferrobeetle", "Magnetitan" }),
	line(
		"brassling",
		"foil",
		3,
		"cloud",
		0.6,
		0xC98F3A,
		0x8FE8C8,
		{ "Brassling", "Clockfox", "Brassrunner" }
	),
	line(
		"lanternling",
		"foil",
		4,
		"comet",
		0.65,
		0xFF8A3D,
		0xFFE08A,
		{ "Lanternling", "Lanternwyrm", "Lantern Dragon" }
	),
	line(
		"mossbun",
		"painted",
		1,
		"bloom",
		0.6,
		0x6FA14A,
		0xFFF3B5,
		{ "Mossbun", "Clovermane", "Cloverbuck" }
	),
	line("silklet", "painted", 2, "float", 0.9, 0xF3EAD7, 0x76D6B0, { "Silklet", "Silkaboo", "Jadelumen" }),
	line(
		"prismite",
		"painted",
		3,
		"echo",
		0.85,
		0xAEE6FF,
		0xFF7BE5,
		{ "Glintpip", "Crystallum", "Radiolith" }
	),
	line("aurowl", "painted", 4, "copy", 0.8, 0x3FB6A8, 0xB695FF, { "Aurowl", "Glimmerowl", "Aurora Sage" }),
	line("batterfly", "film", 1, "echo", 0.75, 0x5A4B8A, 0xFF5C7A, { "Batuki", "Duskflutter", "Maestrobat" }),
	line("boolet", "film", 2, "bubble", 0.9, 0xF1F0FF, 0xA8FFE0, { "Hushling", "Hauntlet", "Moonhaunt" }),
	line("wyrmlet", "film", 3, "slam", 0.65, 0x6C6470, 0xFF7A45, { "Wyrmlet", "Ashwyrm", "Umbral Wyrm" }),
	line(
		"eclipsette",
		"film",
		4,
		"bolt",
		0.8,
		0x2A2746,
		0xFFC94D,
		{ "Eclipsette", "Umbravolt", "Eclipsior" }
	),
	line(
		"cindlet",
		"fluff",
		1,
		"updraft",
		0.55,
		0xFF7A3D,
		0xFFD566,
		{ "Sizzlino", "Kindlefox", "Blazefang" }
	),
	line(
		"yetikit",
		"fluff",
		2,
		"slam",
		0.85,
		0xF4FAFF,
		0x84C5FF,
		{ "Yetikit", "Snowbrute", "Avalanche Yeti" }
	),
	line("frostfly", "fluff", 3, "cloud", 0.8, 0xA8E4FF, 0xD4B8FF, { "Frostfly", "Chillflap", "Aurorawing" }),
	line(
		"floelet",
		"fluff",
		4,
		"float",
		0.75,
		0x6FB8E8,
		0xB8FFF0,
		{ "Floelet", "Rimecoil", "Frost Leviathan" }
	),
	line(
		"gravitoad",
		"moon",
		1,
		"blackhole",
		0.65,
		0x6A4FC8,
		0xFF8AE2,
		{ "Gravitoad", "Singulatoad", "Event Horizon" }
	),
	line("twinklet", "moon", 2, "bloom", 0.6, 0xFFF2C4, 0xFFE05C, { "Twinklet", "Starlop", "Constellhare" }),
	line("orbiton", "moon", 3, "lasso", 0.85, 0xC9714B, 0x7FE3FF, { "Orbiton", "Asterock", "Planetitan" }),
	line(
		"dawnling",
		"moon",
		4,
		"copy",
		0.8,
		0xFFC7A1,
		0xFFF0A8,
		{ "Dawnling", "Aurelle", "Daybreak Seraph" }
	),
}

-- share = percent of all stars a pet of this rarity adds while she is on board, once more for each family rank
local Rarities = {
	{ id = "common", name = "Common", share = 2, colour = rgb(0xAEB6C2) },
	{ id = "uncommon", name = "Uncommon", share = 5, colour = rgb(0x5BD06A) },
	{ id = "rare", name = "Rare", share = 12, colour = rgb(0x4FA3FF) },
	{ id = "legendary", name = "Legendary", share = 30, colour = rgb(0xFFB52E) },
}

local ById: { [string]: Line } = {}
local ByWorld: { [string]: { Line } } = {}
for _, row in List do
	ById[row.id] = row
	ByWorld[row.world] = ByWorld[row.world] or {}
	table.insert(ByWorld[row.world], row)
end

return { List = List, ById = ById, ByWorld = ByWorld, Rarities = Rarities }

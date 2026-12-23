--[[
	Worlds: the nine worlds, bottom to top, and the look every layer takes from them. The Deep Sky above the
	Moon has no rows of its own: Laws.art(place) names the world whose art a zone borrows.
	List is the nine floors. ById also knows the costumes they can wear for a day (content/Dreams): those have no floor, star
	or hazard of their own. What stands at a place today: Laws.look.

	  floor    metres where the world begins          star   what one star caught there is worth
	  hazard   the one thing that gets in the way
	  sky      top, horizon and haze of its sky; sun = colour of the light; night = how dark (0 to 1)
	  colours  what everything in it is made of: base, second, third, accent, and ink for lines and text
	  skin     the interface while the player is there: paper = panels, main = the big button
]]

local Dreams = require(script.Parent.Dreams)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

export type World = {
	id: string,
	name: string,
	floor: number,
	star: number,
	hazard: string,
	sky: { top: Color3, horizon: Color3, haze: Color3, sun: Color3, night: number },
	colours: { base: Color3, second: Color3, third: Color3, accent: Color3, ink: Color3 },
	skin: { paper: Color3, main: Color3, text: Color3 },
}

local List: { World } = {
	{
		id = "toon",
		name = "Toon Meadows",
		floor = 0,
		star = 1,
		hazard = "cloud",
		sky = {
			top = rgb(0x2F9BFF),
			horizon = rgb(0xC4F0FF),
			haze = rgb(0xE9FAFF),
			sun = rgb(0xFFF4C9),
			night = 0,
		},
		colours = {
			base = rgb(0x74DB4C),
			second = rgb(0x3FB4FF),
			third = rgb(0xFFFDF5),
			accent = rgb(0xFF5A5F),
			ink = rgb(0x1B1B2F),
		},
		skin = { paper = rgb(0xFFFDF5), main = rgb(0xFFD23F), text = rgb(0x1B1B2F) },
	},
	{
		id = "jelly",
		name = "Jelly Lagoon",
		floor = 100,
		star = 2,
		hazard = "wall",
		sky = {
			top = rgb(0x7F72FF),
			horizon = rgb(0xFF9ECF),
			haze = rgb(0xFFE6A7),
			sun = rgb(0xFFE1F2),
			night = 0.05,
		},
		colours = {
			base = rgb(0x25E0D0),
			second = rgb(0xFF4FA0),
			third = rgb(0x9CFF5E),
			accent = rgb(0xFFB52E),
			ink = rgb(0x5B1E66),
		},
		skin = { paper = rgb(0xFFE9F6), main = rgb(0xFF4FA0), text = rgb(0x5B1E66) },
	},
	{
		id = "clay",
		name = "Clay Canyon",
		floor = 330,
		star = 4,
		hazard = "lump",
		sky = {
			top = rgb(0xF2A871),
			horizon = rgb(0xFFE3C2),
			haze = rgb(0xFFEBD6),
			sun = rgb(0xFFE0B5),
			night = 0,
		},
		colours = {
			base = rgb(0xD9694A),
			second = rgb(0xE8A33D),
			third = rgb(0xF4E1C6),
			accent = rgb(0x2F8F8B),
			ink = rgb(0x5A2A1E),
		},
		skin = { paper = rgb(0xF7E6CE), main = rgb(0xE07A4B), text = rgb(0x5A2A1E) },
	},
	{
		id = "plush",
		name = "Plush Hills",
		floor = 1000,
		star = 8,
		hazard = "yarn",
		sky = {
			top = rgb(0x8CCBF2),
			horizon = rgb(0xFDE8F4),
			haze = rgb(0xFFF6EC),
			sun = rgb(0xFFF1DC),
			night = 0,
		},
		colours = {
			base = rgb(0xF59BBB),
			second = rgb(0xA5D6A0),
			third = rgb(0xFBD46D),
			accent = rgb(0xB39DE6),
			ink = rgb(0x6B4A7A),
		},
		skin = { paper = rgb(0xFFF4EA), main = rgb(0xF59BBB), text = rgb(0x6B4A7A) },
	},
	{
		id = "foil",
		name = "Foil Fair",
		floor = 3000,
		star = 19,
		hazard = "balloon",
		sky = {
			top = rgb(0x170F4A),
			horizon = rgb(0xC22F92),
			haze = rgb(0xFF8A5C),
			sun = rgb(0xFFD6F0),
			night = 0.7,
		},
		colours = {
			base = rgb(0xFFD35A),
			second = rgb(0xFF3FA4),
			third = rgb(0xE6EEF9),
			accent = rgb(0x35E0FF),
			ink = rgb(0x140B3A),
		},
		skin = { paper = rgb(0x2A1C6B), main = rgb(0xFFD35A), text = rgb(0xFFFFFF) },
	},
	{
		id = "painted",
		name = "Painted Forest",
		floor = 9000,
		star = 45,
		hazard = "blot",
		sky = {
			top = rgb(0x5FA79C),
			horizon = rgb(0xF6E3A8),
			haze = rgb(0xF7F1E3),
			sun = rgb(0xFFE9A8),
			night = 0.05,
		},
		colours = {
			base = rgb(0x2F7D5B),
			second = rgb(0x6FB36B),
			third = rgb(0xE4572E),
			accent = rgb(0x2E4FA5),
			ink = rgb(0x243B35),
		},
		skin = { paper = rgb(0xF7F1E3), main = rgb(0xE4572E), text = rgb(0x243B35) },
	},
	{
		id = "film",
		name = "Film City",
		floor = 30000,
		star = 110,
		hazard = "skip",
		sky = {
			top = rgb(0x101012),
			horizon = rgb(0x8E8A82),
			haze = rgb(0xCFCAC0),
			sun = rgb(0xF5F0E4),
			night = 0.55,
		},
		colours = {
			base = rgb(0x3A3A3E),
			second = rgb(0x8C8982),
			third = rgb(0xEFEBE0),
			accent = rgb(0xE0B84C),
			ink = rgb(0x0B0B0C),
		},
		skin = { paper = rgb(0xEFEBE0), main = rgb(0xE0B84C), text = rgb(0x0B0B0C) },
	},
	{
		id = "fluff",
		name = "Fluff Peaks",
		floor = 100000,
		star = 270,
		hazard = "puff",
		sky = {
			top = rgb(0x9DB2FF),
			horizon = rgb(0xFFDCC4),
			haze = rgb(0xFFF3EC),
			sun = rgb(0xFFE6D2),
			night = 0,
		},
		colours = {
			base = rgb(0xFFFFFF),
			second = rgb(0xC9C3F0),
			third = rgb(0xFFC9B0),
			accent = rgb(0x8FE3C9),
			ink = rgb(0x4F4B7D),
		},
		skin = { paper = rgb(0xFFFFFF), main = rgb(0xA79BEF), text = rgb(0x4F4B7D) },
	},
	{
		id = "moon",
		name = "The Moon",
		floor = 400000,
		star = 750,
		hazard = "meteor",
		sky = {
			top = rgb(0x05060F),
			horizon = rgb(0x1B2148),
			haze = rgb(0x2B3566),
			sun = rgb(0xEAF1FF),
			night = 1,
		},
		colours = {
			base = rgb(0xB9BCC9),
			second = rgb(0x7C8095),
			third = rgb(0x4DA3FF),
			accent = rgb(0xFFF3B0),
			ink = rgb(0x0A0B1A),
		},
		skin = { paper = rgb(0x171B3A), main = rgb(0xFFF3B0), text = rgb(0xFFFFFF) },
	},
}

local ById: { [string]: World } = {}
for _, world in List do
	ById[world.id] = world
end
for _, dream in Dreams.All do
	ById[dream.id] = dream :: any
end

return { List = List, ById = ById }

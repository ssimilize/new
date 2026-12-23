--[[
	Coats: the ten charges an egg can take from the weather. Every line can wear every coat; each one found adds
	one percent to all stars for good. `look` tells the bodies how to wear it.
]]

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

export type Coat = { id: string, name: string, weather: string, colour: Color3, glow: Color3, look: string }

local List: { Coat } = {
	{
		id = "thunder",
		name = "Thunder",
		weather = "Thunderstorm",
		colour = rgb(0xFFE14D),
		glow = rgb(0xA8F1FF),
		look = "sparks",
	},
	{
		id = "frost",
		name = "Frost",
		weather = "Snowfall",
		colour = rgb(0xBFEBFF),
		glow = rgb(0xFFFFFF),
		look = "snow",
	},
	{
		id = "rainbow",
		name = "Rainbow",
		weather = "Sun after rain",
		colour = rgb(0xFF7BC8),
		glow = rgb(0x7BE8FF),
		look = "hue",
	},
	{
		id = "golden",
		name = "Golden",
		weather = "Golden hour",
		colour = rgb(0xFFC93C),
		glow = rgb(0xFFF3B0),
		look = "metal",
	},
	{
		id = "shadow",
		name = "Shadow",
		weather = "Eclipse",
		colour = rgb(0x2B2340),
		glow = rgb(0xB36BFF),
		look = "smoke",
	},
	{
		id = "candy",
		name = "Candy",
		weather = "Sugar drizzle",
		colour = rgb(0xFF9FD0),
		glow = rgb(0xA8FFDC),
		look = "sugar",
	},
	{
		id = "comet",
		name = "Comet",
		weather = "Meteor shower",
		colour = rgb(0x3D5BFF),
		glow = rgb(0xFFB347),
		look = "trail",
	},
	{
		id = "aurora",
		name = "Aurora",
		weather = "Northern lights",
		colour = rgb(0x4FE8B5),
		glow = rgb(0xB18CFF),
		look = "ribbons",
	},
	{
		id = "ember",
		name = "Ember",
		weather = "Ash wind",
		colour = rgb(0xE8452C),
		glow = rgb(0xFFB84D),
		look = "embers",
	},
	{
		id = "prism",
		name = "Prism",
		weather = "Last light",
		colour = rgb(0xE9F4FF),
		glow = rgb(0xFF9DF0),
		look = "glass",
	},
}

local ById: { [string]: Coat } = {}
for _, row in List do
	ById[row.id] = row
end

return { List = List, ById = ById, EACH = 0.01, SECONDS_IN_CELL = 1.5 }

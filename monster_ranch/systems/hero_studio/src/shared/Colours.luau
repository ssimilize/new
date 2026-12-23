--!strict
--[[
	Colours: the paint box of the hero. A look holds places in these lists, never free numbers: whatever a child mixes goes
	together, a look fits into a short code, and nobody can send a colour that is not here. Lists only grow at their end.

		Colours.BOX[n]       { id, 0xRRGGBB }: 64 pots, eight rows of eight from light to dark
		Colours.SKINS[n]     0xRRGGBB
		Colours.CLOTHES[n]   { id, name, main, second, accent, metal, glow }   places in the box
		Colours.HAIR[n]      { hair, tip, brow }        Colours.EYES[n]  { eye, eye2 }
		Colours.at("snow")   the place of a pot
]]

export type Pot = { id: string, hex: number }

local ROWS: { { any } } = {
	-- whites, greys, black
	{
		"snow",
		0xFFF8EE,
		"cream",
		0xFFE9C4,
		"pearl",
		0xF6F3FF,
		"silver",
		0xC6CBDC,
		"steel",
		0x8A90AC,
		"slate",
		0x525874,
		"night",
		0x2A2C46,
		"ink",
		0x1C1730,
	},
	-- reds and pinks
	{
		"blush",
		0xFFC9D6,
		"rose",
		0xFF86B2,
		"bubblegum",
		0xFF8AE0,
		"candy",
		0xFF4FA0,
		"coral",
		0xFF5F6B,
		"cherry",
		0xE02F4B,
		"wine",
		0x9C1F4A,
		"plum",
		0x5E1A44,
	},
	-- oranges and browns
	{
		"peach",
		0xFFC79A,
		"apricot",
		0xFFA55C,
		"tiger",
		0xF2673A,
		"rust",
		0xC4472A,
		"caramel",
		0xC98A4B,
		"chestnut",
		0x8C4F2B,
		"cocoa",
		0x5E3421,
		"coffee",
		0x3B2219,
	},
	-- yellows and golds
	{
		"lemon",
		0xFFF3A0,
		"butter",
		0xFFE27A,
		"sun",
		0xFFD257,
		"gold",
		0xFFC93C,
		"honey",
		0xF0A21E,
		"straw",
		0xE8CE86,
		"sand",
		0xBF9D63,
		"moss",
		0x7C7A3A,
	},
	-- greens
	{
		"lime",
		0xB9FF8A,
		"apple",
		0x7BE05A,
		"mint",
		0xB6F5D8,
		"jade",
		0x35D0B5,
		"clover",
		0x3BAF5C,
		"emerald",
		0x2FA88F,
		"forest",
		0x1F6B4F,
		"pine",
		0x14423C,
	},
	-- blues
	{
		"ice",
		0xC9F2FF,
		"glow",
		0x59F3FF,
		"sky",
		0x6CC5FF,
		"azure",
		0x3FA0FF,
		"ocean",
		0x2C6E8F,
		"royal",
		0x2F55D4,
		"navy",
		0x3D3F96,
		"midnight",
		0x222A66,
	},
	-- violets
	{
		"lilac",
		0xDCCBFF,
		"lavender",
		0xB79BFF,
		"violet",
		0x8E6BFF,
		"grape",
		0x5B46B8,
		"orchid",
		0xC26BE8,
		"purple",
		0x7A2FB0,
		"aubergine",
		0x3A2F6B,
		"shadow",
		0x2B1B4D,
	},
	-- loud ones
	{
		"laser",
		0x39FF88,
		"acid",
		0xE6FF3C,
		"lava",
		0xFF7A1A,
		"neonpink",
		0xFF3CC8,
		"electric",
		0x7A5CFF,
		"aqua",
		0x25E0D0,
		"ruby",
		0xFF2447,
		"ghost",
		0xE8F7F2,
	},
}

local Colours = { BOX = {} :: { Pot }, ROW = 8 }
local place: { [string]: number } = {}
for _, row in ROWS do
	for i = 1, #row, 2 do
		table.insert(Colours.BOX, { id = row[i], hex = row[i + 1] })
		place[row[i]] = #Colours.BOX
	end
end

function Colours.at(id: string): number
	return place[id] or error("there is no colour " .. id, 2)
end

local function at(...: string): ...number
	local out = {}
	for i, id in { ... } do
		out[i] = Colours.at(id)
	end
	return table.unpack(out)
end

Colours.SKINS = {
	0xFFE9DA,
	0xFFE0C8,
	0xFFD3B0,
	0xF3C6A0,
	0xE3AC80,
	0xCF9264,
	0xB3754A,
	0x935A38,
	0x74432A,
	0x563022,
	-- Somebody from another world.
	0xCDEBC0,
	0xBFE3FF,
	0xD9CCFF,
	0xFFC7DD,
	0xAFA8C9,
	0xFFE58F,
}

local function clothes(id: string, name: string, ...: string)
	local main, second, accent, metal, glow = at(...)
	return { id = id, name = name, main = main, second = second, accent = accent, metal = metal, glow = glow }
end

Colours.CLOTHES = {
	clothes("storm", "Storm", "snow", "navy", "coral", "gold", "glow"),
	clothes("lagoon", "Lagoon", "pearl", "ocean", "jade", "gold", "bubblegum"),
	clothes("bakery", "Bakery", "cream", "chestnut", "apricot", "butter", "sun"),
	clothes("bubble", "Bubblegum", "blush", "candy", "ice", "silver", "neonpink"),
	clothes("midnight", "Midnight", "night", "ink", "violet", "silver", "electric"),
	clothes("temple", "Temple", "snow", "straw", "sky", "gold", "lemon"),
	clothes("frog", "Frog", "apple", "forest", "lemon", "butter", "lime"),
	clothes("ember", "Ember", "ink", "wine", "tiger", "honey", "lava"),
	clothes("sherbet", "Sherbet", "peach", "rose", "butter", "snow", "bubblegum"),
	clothes("arcade", "Arcade", "midnight", "purple", "laser", "steel", "neonpink"),
	clothes("moon", "Moonlight", "lilac", "aubergine", "lemon", "silver", "ice"),
	clothes("captain", "Captain", "cherry", "midnight", "cream", "gold", "sun"),
	clothes("glacier", "Glacier", "ice", "azure", "snow", "silver", "glow"),
	clothes("garden", "Garden", "mint", "clover", "rose", "straw", "lime"),
	clothes("toast", "Toast", "silver", "slate", "caramel", "butter", "apricot"),
	clothes("wasp", "Wasp", "sun", "ink", "snow", "steel", "acid"),
	clothes("berry", "Berry", "plum", "purple", "candy", "blush", "orchid"),
	clothes("ghost", "Ghost", "ghost", "steel", "lavender", "pearl", "aqua"),
}

local function hair(...: string)
	local one, tip, brow = at(...)
	return { hair = one, tip = tip, brow = brow }
end
Colours.HAIR = {
	hair("grape", "rose", "aubergine"),
	hair("rose", "violet", "plum"),
	hair("chestnut", "caramel", "coffee"),
	hair("ink", "violet", "ink"),
	hair("straw", "lemon", "sand"),
	hair("tiger", "sun", "cocoa"),
	hair("ice", "azure", "navy"),
	hair("mint", "jade", "pine"),
	hair("snow", "cherry", "slate"),
	hair("coffee", "coffee", "ink"),
	hair("lavender", "bubblegum", "aubergine"),
	hair("coral", "apricot", "wine"),
	hair("laser", "electric", "midnight"),
	hair("silver", "sky", "slate"),
	hair("cocoa", "rust", "coffee"),
	hair("candy", "glow", "plum"),
}

local function eyes(...: string)
	local one, low = at(...)
	return { eye = one, eye2 = low }
end
Colours.EYES = {
	eyes("tiger", "sun"),
	eyes("emerald", "lime"),
	eyes("azure", "ice"),
	eyes("violet", "bubblegum"),
	eyes("chestnut", "apricot"),
	eyes("candy", "blush"),
	eyes("aqua", "mint"),
	eyes("gold", "lemon"),
	eyes("ruby", "tiger"),
	eyes("slate", "silver"),
	eyes("coffee", "caramel"),
	eyes("orchid", "glow"),
}

return Colours

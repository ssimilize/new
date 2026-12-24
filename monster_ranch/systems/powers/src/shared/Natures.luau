--!strict
--[[
	Natures: what a thing is to a power, read from its recipe name ("toon/decor_gong" -> "bell"). A power on a nature may make the
	thing cast a power itself, as large as the thing is: GIVES. That is the whole secret of the chains.

		Natures.of(recipe) -> nature        "thing" when nothing fits
		Natures.gives(nature, power) -> power | nil
]]

local Natures = {}

-- The first word that is found decides; longer and special ones first.
local WORDS: { { string } } = {
	{ "beanstalk", "tree" },
	{ "tentacle", "thing" }, -- not a tent
	{ "sunflower", "flower" },
	{ "airballoon", "balloon" },
	{ "lantern", "lamp" },
	{ "lamp", "lamp" },
	{ "candle", "lamp" },
	{ "bulb", "lamp" },
	{ "gong", "bell" },
	{ "bell", "bell" },
	{ "mill", "mill" },
	{ "wheel", "mill" },
	{ "blades", "mill" },
	{ "fan", "mill" },
	{ "mobile", "mill" },
	{ "fountain", "water" },
	{ "pond", "water" },
	{ "brook", "water" },
	{ "oven", "oven" },
	{ "baker", "oven" },
	{ "chimney", "oven" },
	{ "balloon", "balloon" },
	{ "tree", "tree" },
	{ "grove", "tree" },
	{ "cactus", "tree" },
	{ "flower", "flower" },
	{ "dais", "flower" },
	{ "field", "flower" },
	{ "lolly", "flower" },
	{ "engine", "machine" },
	{ "train", "machine" },
	{ "wagon", "machine" },
	{ "carousel", "machine" },
	{ "cannon", "machine" },
	{ "clock", "machine" },
	{ "piano", "machine" },
	{ "rocket", "machine" },
	{ "station", "machine" },
	{ "reel", "machine" },
	{ "phone", "machine" },
	{ "gate", "gate" },
	{ "fence", "gate" },
	{ "cottage", "house" },
	{ "house", "house" },
	{ "tent", "house" },
}

local cache: { [string]: string } = {}

function Natures.of(recipe: string): string
	local known = cache[recipe]
	if known then
		return known
	end
	local name = string.match(recipe, "/(.+)$") or recipe
	local nature = "thing"
	for _, row in WORDS do
		if string.find(name, row[1], 1, true) then
			nature = row[2]
			break
		end
	end
	cache[recipe] = nature
	return nature
end

-- [nature][power] = the power the thing gives. A lamp hands the bolt on to one more lamp: Rules.
Natures.GIVES = {
	mill = { bolt = "updraft", updraft = "bolt" },
	lamp = { bolt = "bolt" },
	bell = { slam = "echo", lasso = "echo" },
	water = { comet = "cloud", bolt = "bubble" },
	flower = { cloud = "bloom" },
	tree = { slam = "blackhole" },
	oven = { comet = "updraft" },
	balloon = { comet = "float" },
} :: { [string]: { [string]: string } }

function Natures.gives(nature: string, power: string): string?
	local row = Natures.GIVES[nature]
	return row and row[power]
end

return Natures

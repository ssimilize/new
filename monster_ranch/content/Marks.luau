--!strict
--[[
	Marks: what a family leaves on everything it makes (design/wild/home/WORK.md 7): one small part and one movement, never a strength.
	So the ghost at the oven is not the wrong one but another one, and visitors wish for marks.

	  part   which small part is put on it      move   how it moves (none: it lies still)
]]

export type Mark = { line: string, part: string, move: string, what: string }

local List: { Mark } = {
	{ line = "staticat", part = "spark", move = "crackle", what = "Crackles when one touches it" },
	{ line = "tempestray", part = "cloudlet", move = "rain", what = "A tiny thunderstorm hangs above it" },
	{ line = "eclipsette", part = "ring", move = "glow", what = "Dark, with a ring of light" },
	{ line = "budling", part = "petals", move = "sway", what = "Petals round the edge" },
	{ line = "pengling", part = "ice", move = "slide", what = "Served on ice, it slides a little" },
	{ line = "cindlet", part = "ember", move = "glow", what = "Stays warm and glows at the rim" },
	{ line = "inklet", part = "prints", move = "wink", what = "Eight prints, and one winks" },
	{
		line = "aurowl",
		part = "feathers",
		move = "wink",
		what = "A pattern of feathers that opens an eye at night",
	},
	{ line = "dawnling", part = "sun", move = "rise", what = "A small sun rises on it each morning" },
	{ line = "cometkit", part = "star", move = "trail", what = "Star glaze with a tail of sparks" },
	{
		line = "scarabit",
		part = "gold",
		move = "roll",
		what = "Perfectly round and golden, it rolls after you",
	},
	{ line = "lanternling", part = "paper", move = "glow", what = "Thin as paper, lit from inside" },
	{ line = "bubblin", part = "dome", move = "wobble", what = "Under a dome of bubble" },
	{ line = "castlet", part = "flag", move = "flutter", what = "Little battlements and a flag" },
	{
		line = "boolet",
		part = "veil",
		move = "float",
		what = "Floats a hand high, and one can see through it",
	},
	{ line = "jellow", part = "jelly", move = "wobble", what = "Wobbles for a minute" },
	{ line = "silklet", part = "bow", move = "flutter", what = "Wrapped in silk, with a bow" },
	{ line = "floelet", part = "iceflower", move = "turn", what = "An ice flower that never melts" },
	{ line = "gulperling", part = "lure", move = "sway", what = "A small lure lamp hangs over it" },
	{ line = "nullkit", part = "bite", move = "none", what = "One bite is missing, always" },
	{ line = "gravitoad", part = "crumbs", move = "circle", what = "Crumbs circle it" },
	{ line = "pebblet", part = "moss", move = "crawl", what = "Moss on top, and a snail lives there" },
	{ line = "wyrmlet", part = "scorch", move = "puff", what = "Scorched at one edge, it puffs smoke" },
	{ line = "yetikit", part = "thumb", move = "none", what = "A huge thumbprint" },
	{ line = "mudpuff", part = "hoof", move = "peek", what = "A muddy hoof print, and a frog looks out" },
	{ line = "lodebug", part = "spoons", move = "cling", what = "Spoons stick to it" },
	{ line = "orbiton", part = "moonlet", move = "circle", what = "A moonlet flies round it" },
	{ line = "mochibun", part = "cushion", move = "wobble", what = "Soft, it springs back when pressed" },
	{ line = "brassling", part = "clockwork", move = "tick", what = "Ticks, and opens like a clock at noon" },
	{ line = "frostfly", part = "frost", move = "grow", what = "Frost flowers that grow" },
	{ line = "drizzlet", part = "drops", move = "rain", what = "Rains on itself a little" },
	{ line = "mossbun", part = "clover", move = "sway", what = "Clover, and one leaf has four" },
	{ line = "twinklet", part = "stars", move = "glow", what = "Constellations that change every day" },
	{ line = "tinselkit", part = "bell", move = "ring", what = "A bell and tinsel" },
	{ line = "prismite", part = "prism", move = "glow", what = "Throws rainbows on the wall" },
	{ line = "batterfly", part = "wings", move = "hang", what = "Hangs upside down" },
}

local ByLine: { [string]: Mark } = {}
for _, row in List do
	ByLine[row.line] = row
end

return { List = List, ByLine = ByLine }

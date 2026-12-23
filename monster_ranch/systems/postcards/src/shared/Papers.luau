--[[
	Papers: the postcard of each world, by its id. Colours come from content/Worlds.

	  icon    on the stamp          corner  a second one, in the lower corner
	  shape   what the edge is made of: bar, dot, block, hole (film)
	  many    pieces along the long side          size  of a piece, as a share of the edge
	  tints   names of world colours, one after the other; paper = the ground under them
]]
export type Paper = {
	icon: string,
	corner: string,
	shape: string,
	many: number,
	size: number,
	paper: string,
	tints: { string },
}

return {
	toon = {
		icon = "leaf",
		corner = "paw",
		shape = "bar",
		many = 27,
		size = 1,
		paper = "third",
		tints = { "accent", "third", "second", "third" },
	},
	jelly = {
		icon = "bubble",
		corner = "drop",
		shape = "dot",
		many = 26,
		size = 0.8,
		paper = "second",
		tints = { "third", "base", "accent" },
	},
	clay = {
		icon = "hammer",
		corner = "scale",
		shape = "block",
		many = 17,
		size = 0.86,
		paper = "third",
		tints = { "base", "second", "accent" },
	},
	plush = {
		icon = "heart",
		corner = "gift",
		shape = "bar",
		many = 41,
		size = 0.18,
		paper = "base",
		tints = { "third", "base" },
	},
	foil = {
		icon = "rocket",
		corner = "star",
		shape = "bar",
		many = 21,
		size = 1,
		paper = "second",
		tints = { "accent", "second", "base", "second" },
	},
	painted = {
		icon = "rainbow",
		corner = "leaf",
		shape = "dot",
		many = 19,
		size = 1.05,
		paper = "base",
		tints = { "third", "second", "accent" },
	},
	film = {
		icon = "music",
		corner = "star",
		shape = "hole",
		many = 25,
		size = 0.5,
		paper = "ink",
		tints = { "third" },
	},
	fluff = {
		icon = "snow",
		corner = "cloud",
		shape = "dot",
		many = 21,
		size = 1.15,
		paper = "second",
		tints = { "third", "base" },
	},
	moon = {
		icon = "moon",
		corner = "comet",
		shape = "dot",
		many = 23,
		size = 0.6,
		paper = "base",
		tints = { "second", "accent", "third" },
	},
} :: { [string]: Paper }

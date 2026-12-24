--[[
	Land: what stands in each land, by its natural size: { kitten, horse, house, hill }. Names are recipes of the world kits.
	COUNT things for each land; SHARE says how many of them are of which size.
]]
return {
	COUNT = 40,
	SHARE = { 14, 14, 9, 3 },
	MARGIN = 60, -- nothing this near to a seam
	WEATHER = 300, -- seconds
	REGROW = 60,
	AWAKE = 60, -- seconds a power keeps a thing awake
	NEAR = 900, -- studs from a land's border at which a client builds it
	THINGS = {
		toon = {
			{ "toon/flowers", "toon/molehill" },
			{ "toon/sunflower", "toon/bale" },
			{ "toon/cottage", "toon/grove" },
			{ "toon/mill" },
		},
		jelly = {
			{ "jelly/gum", "jelly/duck" },
			{ "jelly/lolly", "jelly/cherry" },
			{ "jelly/pudding", "jelly/mould" },
			{ "jelly/isle_cake" },
		},
		clay = {
			{ "clay/pots", "clay/lump" },
			{ "clay/cactus", "clay/tree" },
			{ "clay/hoodoo", "clay/hand" },
			{ "clay/mesa" },
		},
		plush = {
			{ "plush/yarn", "plush/spool" },
			{ "plush/lamp", "plush/pincushion" },
			{ "plush/tree", "plush/drum" },
			{ "plush/hill" },
		},
		foil = {
			{ "foil/puck", "foil/bell" },
			{ "foil/balloon", "foil/heart" },
			{ "foil/isle_tent", "foil/canopy" },
			{ "foil/wheel" },
		},
		painted = {
			{ "painted/leaf", "painted/palette" },
			{ "painted/hat", "painted/picture" },
			{ "painted/tree", "painted/glass" },
			{ "painted/isle" },
		},
		film = {
			{ "film/reel", "film/phone" },
			{ "film/hydrant", "film/lamp" },
			{ "film/house_baker", "film/house_cinema" },
			{ "film/house_clock" },
		},
		fluff = {
			{ "fluff/cushion", "fluff/feather" },
			{ "fluff/comb", "fluff/mobile" },
			{ "fluff/tree", "fluff/knoll" },
			{ "fluff/bank" },
		},
		moon = {
			{ "moon/biscuit", "moon/rock" },
			{ "moon/crystals", "moon/lamp" },
			{ "moon/rocket", "moon/oven" },
			{ "moon/station" },
		},
	},
}

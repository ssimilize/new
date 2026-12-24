-- Never too much of this world in one picture: systems/worlds/tests/Crowd.luau.
return require("../../worlds/tests/Crowd")({
	pack = "world_foil",
	place = 5,
	folder = "WorldFoil",
	behind = { 60, 320 },
	always = "foil/wheel",
	-- Made of several recipes, but one thing to whoever looks.
	one = {
		["foil/rail"] = "foil/train",
		["foil/car"] = "foil/train",
		["foil/head_cat"] = "foil/wheel",
		["foil/head_bear"] = "foil/wheel",
		["foil/head_bunny"] = "foil/wheel",
		["foil/wheel"] = "foil/wheel",
		["foil/ball"] = "foil/ball",
		["foil/diva"] = "foil/diva",
		["foil/diva_jaw"] = "foil/diva",
		["foil/mast"] = "foil/mast",
		["foil/claw"] = "foil/claw",
		["foil/lost"] = "foil/floor",
		["foil/lost_hole"] = "foil/floor",
		["foil/canopy"] = "foil/floor",
	},
})

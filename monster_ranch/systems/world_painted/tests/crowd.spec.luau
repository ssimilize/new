-- Never too much of this world in one picture: systems/worlds/tests/Crowd.luau.
return require("../../worlds/tests/Crowd")({
	pack = "world_painted",
	place = 6,
	folder = "WorldPainted",
	-- From above the whole wood lies below, its islands and animals between the seasons.
	things = 15,
	-- Made of several recipes, but one thing to whoever looks.
	one = {
		["painted/fox_head"] = "painted/fox",
		["painted/fox_body"] = "painted/fox",
		["painted/fox_paw"] = "painted/fox",
		["painted/palette"] = "painted/palette",
		["painted/film"] = "painted/palette",
		["painted/heap"] = "painted/palette",
		["painted/heap_face"] = "painted/palette",
		["painted/trunk"] = "painted/tree",
		["painted/glass"] = "painted/tree",
		["painted/tip"] = "painted/tree",
		["painted/stroke"] = "painted/stroke",
		["painted/tree"] = "painted/wood",
		["painted/cloud"] = "painted/sky",
		["painted/firefly"] = "painted/swarm",
		["painted/crane"] = "painted/flock",
		["painted/crane_wing"] = "painted/flock",
		["painted/deer"] = "painted/deer",
		["painted/deer_head"] = "painted/deer",
		["painted/antlers"] = "painted/deer",
		["painted/antlers_bloom"] = "painted/deer",
	},
})

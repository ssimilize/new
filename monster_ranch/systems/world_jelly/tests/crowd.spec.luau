-- Never too much of this world in one picture: systems/worlds/tests/Crowd.luau.
return require("../../worlds/tests/Crowd")({
	pack = "world_jelly",
	place = 2,
	folder = "WorldJelly",
	-- Made of several recipes, but one thing to whoever looks.
	one = {
		["jelly/bell"] = "jelly/medusa",
		["jelly/bell_light"] = "jelly/medusa",
		["jelly/bell_lids"] = "jelly/medusa",
		["jelly/gum"] = "jelly/medusa",
		["jelly/tentacle"] = "jelly/medusa",
		["jelly/ribbon"] = "jelly/medusa",
		["jelly/plate"] = "jelly/tower",
		["jelly/mould"] = "jelly/tower",
		["jelly/frog"] = "jelly/tower",
		["jelly/axolotl"] = "jelly/tower",
		["jelly/hippo"] = "jelly/tower",
		["jelly/puffer"] = "jelly/tower",
		["jelly/piano"] = "jelly/tower", -- what the four have swallowed
		["jelly/keys"] = "jelly/tower",
		["jelly/fish"] = "jelly/tower",
		["jelly/sock"] = "jelly/tower",
		["jelly/duck"] = "jelly/tower",
		["jelly/lolly"] = "jelly/garden", -- what grows on the slices of cake; each slice counts
		["jelly/cane"] = "jelly/garden",
		["jelly/cherry"] = "jelly/garden",
		["jelly/arms"] = "jelly/small",
		["jelly/medusa"] = "jelly/small",
		["jelly/calf"] = "jelly/calf", -- a pod
		["jelly/bubble"] = "jelly/bubble",
		["jelly/tub"] = "jelly/bubble",
		["jelly/gummy"] = "jelly/bears",
		["jelly/gummy_glad"] = "jelly/bears",
		["jelly/bear"] = "jelly/bears",
		["jelly/bear_glad"] = "jelly/bears",
		["jelly/whale"] = "jelly/whale",
		["jelly/whale_lid"] = "jelly/whale",
		["jelly/whale_fin"] = "jelly/whale",
		["jelly/whale_heart"] = "jelly/whale",
		["jelly/rib"] = "jelly/whale",
		["jelly/rib_lit"] = "jelly/whale",
	},
})

-- Never too much of this world in one picture: systems/worlds/tests/Crowd.luau.
return require("../../worlds/tests/Crowd")({
	pack = "world_clay",
	place = 3,
	folder = "WorldClay",
	behind = { 60, 320 },
	always = "clay/wheel",
	-- Passed by the lead as it stands; until 24 December the camera of this count looked the wrong way and found fewer.
	things = 14,
	-- Made of several recipes, but one thing to whoever looks.
	one = {
		["clay/wheel_face"] = "clay/wheel",
		["clay/wheel_hole"] = "clay/wheel",
		["clay/wheel_in"] = "clay/wheel",
		["clay/wheel"] = "clay/wheel",
		["clay/hop_1"] = "clay/zoetrope",
		["clay/hop_2"] = "clay/zoetrope",
		["clay/hop_3"] = "clay/zoetrope",
		["clay/hop_4"] = "clay/zoetrope",
		["clay/zoetrope"] = "clay/zoetrope",
		["clay/bird_up"] = "clay/bird",
		["clay/bird_down"] = "clay/bird",
		["clay/pin"] = "clay/pin",
		["clay/hand"] = "clay/hand",
		["clay/thumb"] = "clay/hand",
		["clay/mound_1"] = "clay/mountain", -- what the hands make
		["clay/mound_2"] = "clay/mountain",
		["clay/mound_3"] = "clay/mountain",
		["clay/face_1"] = "clay/mountain",
		["clay/face_2"] = "clay/mountain",
		["clay/face_3"] = "clay/mountain",
	},
})

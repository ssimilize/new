--!strict
--[[
	Eared: the cloud with two ears (way 30). The cloud itself, its ears, how it is caught, pushed and wrung out belong to systems/clouds
	(Ear, Eared, Soaked). Here is who was asleep in it.

	A row of global.Chords.soaked: [n] = { land, key, x, z, coat = string | false, at }     it sits in its puddle until at + SITS
]]
return {
	WAY = "earedCloud",
	LINES = { "dawnling", "frostfly", "orbiton" },
	SITS = 5.4, -- seconds from the rain to the friend
	-- What it does meanwhile: from this second on
	ACTS = { { 0, "shiver" }, { 1.5, "shake" }, { 3, "sneeze" }, { 4.4, "wow" } } :: { { any } },
	KEEPS = 600, -- seconds a cloud keeps its ears for a cap that may rise, though nobody is there who wants it
}

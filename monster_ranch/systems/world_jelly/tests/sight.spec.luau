-- Nothing stands before the lens of a flight in this world: systems/worlds/tests/Sight.luau.
-- The lid that gives way fills the picture for one second, with a face in it; but it never comes between the lens and the
-- flyer, who is 14.5 studs away. The flight stops its course there.
return require("../../worlds/tests/Sight")({
	pack = "world_jelly",
	place = 2,
	folder = "WorldJelly",
	still = 0,
	lid = { ["jelly/dough"] = 16, ["jelly/dough_wide"] = 16 },
})

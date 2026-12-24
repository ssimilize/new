-- The first minute from the thief on: the mill, the washing, her Big, and what is left in his arms (then: story/lap).
-- python tools/shot.py story/thief --strip 4 --size 800x450
return function(s)
	require("../tests/Pictures")(s, {
		{ "thief", 0.5, "who is that" },
		{ "thief", 1.6, "a nose" },
		{ "thief", 2.6, "shloop: the mill" },
		{ "thief", 3.4, "full" },
		{ "thief", 4.2, "the washing" },
		{ "thief", 5, "and now you" },
		{ "pull", 0.95, "a house" },
		{ "pull", 1.65, "a horse" },
		{ "catch", 0.7, "a kitten, and lights" },
	})
end

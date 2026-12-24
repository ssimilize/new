-- The first minute up to the lake: she sleeps, she wakes, she is yours. python tools/shot.py story/first --strip 4 --size 800x450
return function(s)
	require("../tests/Pictures")(s, {
		{ "wake", 0.3, "she sleeps, and he waves" },
		{ "wake", 1.25, "one eye opens" },
		{ "wake", 2.3, "and up he hops" },
		{ "wake", 2.9, "round him" },
		{ "ride", 1.5, "yours" },
		{ "ride", 6, "a kitten", 0 },
		{ "ride", 8, "a house", 2 },
		{ "ride", 12, "a hill again", 3 },
		{ "lake", 1.5, "through the lake" },
		{ "lake", 3.2, "and he" },
	})
end

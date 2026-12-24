-- What is left in his arms: the kitten, the lights, the sneeze, and the thief flies off.
-- python tools/shot.py story/lap --strip 4 --size 800x450
return function(s)
	require("../tests/Pictures")(s, {
		{ "catch", 0.7, "a kitten, and lights" },
		{ "catch", 1.5, "one flies away" },
		{ "catch", 2.4, "help" },
		{ "sneeze", 0.5, "one is yours" },
		{ "sneeze", 1.3, "atchoo" },
		{ "flight", 0.6, "a good one" },
		{ "flight", 1.7, "off he goes" },
	})
end

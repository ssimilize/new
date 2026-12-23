--# selene: allow(mixed_table)
-- The things for the ranch from the season Lantern Nights: warm light in the dark, and everybody is a little sleepy.
-- row(id, name, hearts, size, parts) as in content/Decor.luau; hearts is 0: they are found, not bought.
return function(row: (string, string, number, number, { any }) -> ())
	row("tree", "Lantern tree", 0, 5, {
		{ "tree" },
		{ "tree_crown", as = "crown" },
		{ "paper", -4.2, 5.6, 0.9, 14, as = "lamp1" },
		{ "paper", -1.7, 7.1, 1.7, -8, as = "lamp2", colour = 0xFFB0D8 },
		{ "paper_long", 1.9, 7.5, 1.7, 6, as = "lamp3" },
		{ "paper", 4.3, 5.3, 1.5, -14, as = "lamp4", colour = 0xB8E8FF },
		{ "paper_shy", 3.6, 7.5, -0.9, -10, as = "lamp5" },
	})
	row("stove", "Marshmallow fire", 0, 6, {
		{ "stove" },
		{ "flame", 0, 0.7, 0 },
		{ "mallow", 3.2, 1.7, 2.8, -152, -6 },
	})
	row("boats", "Paper boat pond", 0, 6, {
		{ "boats" },
		{ "boat", -2.6, 0.62, 1.3, 40, as = "boat1", colour = 0xFFC7DC },
		{ "boat", 2.7, 0.62, 0.7, -60, as = "boat2", colour = 0xCFE9FF },
		{ "boat_captain", 0.2, 0.62, 2.4, 28, as = "boat3" },
	})
	row("hammock", "Moon in a hammock", 0, 7, {
		{ "hammock" },
		{ "hammock_moon", 0, 6.6, 0, as = "moon" },
	})
	row("parade", "Dragon dance", 0, 8, {
		{ "parade_head", 4.9, 0, 2.4, 20, as = "head" },
		{ "parade", 3.4, 0, 0.3, 48, as = "seg1" },
		{ "parade", 0.8, 0, -0.5, 76, as = "seg2", colour = 0xFFC46B },
		{ "parade", -1.8, 0, -0.7, 94, as = "seg3" },
		{ "parade_tail", -4.4, 0, -0.1, 108, as = "tail" },
	})
	row("lighthouse", "Snail lighthouse", 0, 6, {
		{ "lighthouse" },
		{ "lighthouse_eye", 3.06, 3.9, 1.31, 26, as = "eye1" },
		{ "lighthouse_eye", 4.04, 3.9, 0.79, 26, as = "eye2" },
		{ "lighthouse_beam", -1.1, 10.3, 0, as = "beam" },
	})
end

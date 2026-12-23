--# selene: allow(mixed_table)
-- The things for the ranch from the season Sneezy Spring: everything wakes up, sprouts and sneezes.
-- row(id, name, hearts, size, parts) as in content/Decor.luau; hearts is 0: they are found, not bought.
return function(row: (string, string, number, number, { any }) -> ())
	row("pond", "Leapfrog pond", 0, 6, {
		{ "pond" },
		{ "pond_pad", -2.2, 0.42, -0.8, 20, 0, 0, 1.5, as = "pad1" },
		{ "pond_pad", 3, 0.42, -0.6, -35, 0, 0, 1.15, as = "pad2" },
		{ "pond_pad", 0.5, 0.42, 2.5, 10, 0, 0, 0.95, as = "pad3" },
		{ "pond_pad", 0.7, 0.42, -2.6, 150, 0, 0, 1, as = "pad4" },
		{ "pond_lily", 2.9, 0.4, 2.1, as = "lily" },
		{ "pond_frog_big", -2.2, 0.62, -0.8, 4, as = "frog1" },
		{ "pond_frog_mid", 3, 0.58, -0.6, -14, as = "frog2" },
		{ "pond_frog_small", 0.5, 0.54, 2.5, 0, as = "frog3" },
	})
	row("snail", "Snail with a garden", 0, 6, {
		{ "snail_ground", as = "ground" },
		{ "snail" },
		{ "snail_carrot", -1.95, 4.68, 0.8, 4, 0, 0, 1.2, as = "carrot1" },
		{ "snail_carrot_calm", -0.65, 4.72, 1, 8, 0, 0, 1.2, as = "carrot2" },
		{ "snail_carrot", 0.65, 4.68, 0.8, 14, 0, 0, 1.05, as = "carrot3" },
		{ "snail_scare", -0.75, 5.2, -0.5, 10, as = "scare" },
	})
	row("cloud", "Rain cloud on a string", 0, 6, {
		{ "cloud_post", as = "post" },
		{ "cloud_rainbow", 0.7, 0, -1.9, as = "rainbow" },
		{ "cloud", 0.7, 7.1, 0 },
		{ "cloud_bolt", 0.7, 7.1, -0.2, 0, 0, 0, 0.8, as = "bolt" },
		{ "cloud_string", -3.35, 1.98, 0.9, as = "string" },
		{ "cloud_drops", 0.7, 5.1, 0.2, as = "drops" },
		{ "cloud_daisy", 1.9, 0, 0.9, -8, as = "daisy" },
	})
	row("bee", "Bee post office", 0, 7, {
		{ "bee_post", as = "post" },
		{ "bee_flap", -3.3, 2.86, 2.1, 0, -48, as = "flap" },
		{ "bee_letter", -3.3, 2.5, 2.25, 0, 14, 4, as = "letter" },
		{ "bee_bee", 0.35, 1.75, -0.35, 4, as = "bee" },
		{ "bee_beetle_parcel", 3.8, 0, 2.4, -24, as = "beetle1" },
		{ "bee_beetle_sleepy", 6.2, 0, 1, -30, as = "beetle2" },
	})
	row("cherry", "Cherry tree that blushes", 0, 6, {
		{ "cherry_trunk", as = "trunk" },
		{ "cherry_blossom", 0, 4.9, 0, as = "blossom" },
		{ "cherry_bird", 4.2, 0, 1.9, -22, as = "bird" },
	})
	row("mole", "Mole who says hello", 0, 6, {
		{ "mole_hills", as = "hills" },
		{ "mole", 0.3, 1.3, 1.4, 6 },
	})
end

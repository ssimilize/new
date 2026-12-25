-- What stands on a home site of Toon Meadows as long as nobody lives there: an empty site is a present, not a gap (lands/toon.md 2).
-- Six in turn from s1 to s24, each side of the land has every one. Studs from the middle of the site, +z = the gate, towards the dog;
-- the ground is level for 50 studs around. The words: shared/Things.luau (at and on). A line starting with "or" takes turns with the
-- one before it from side to side.
return {
	-- A pond with a king in it, and a slide that ends in his water.
	[[
at pond 0,-6 x1.7
on frog_king -2.6,0.7,2.4 x0.9 turn20 breathe0.05
at decor_slide 0,-33 x1.6
at lily 19,14 x1.6
at lily 9,23 x1.9
at lily -6,25 x1.5
at daisies -26,8 x1.6
at daisies_blue 27,-14 x1.4
]],
	-- A carpet of flowers to roll in; the tree beside it has hay fever, and apples.
	[[
at carpet_heart 0,0 x0.8 y0.35 flat
or carpet_paw
or carpet_rainbow
or carpet_daisy
at decor_tree 24,-26 x2
]],
	-- Two swings that look over the seam.
	[[
at decor_swing -14,-24 x2.4 turn180 sway2
at decor_swing 14,-24 x2.4 turn180 sway2
at lantern -30,18 x1.3
at lantern 30,18 x1.3
at flowers 0,20 x0.5
]],
	-- A tree with a house in it: somebody left tea.
	[[
at treehouse 0,-8 x2.4 turn-12
at decor_bowl 17,10 x1.3
at lolly -24,6 x0.7 turn30 sway3
at daisies_pink 10,24 x1.7
at daisies -14,20 x1.4
]],
	-- A picnic; the gnome moves when nobody looks.
	[[
at quilt_heap -4,2 x1.4 turn20
at decor_bowl 17,6 x2.6
at gnome -20,16 x1.6 turn40
at food_apple 8,20 x1.7
at food_apple 13,22 x1.5 turn80
at food_carrot 2,22 x1.8 turn200
]],
	-- Seven keys, seven monsters.
	[[
at decor_piano 0,-6 x4 breathe0.01
at flowers -24,22 x0.45
at flowers 24,24 x0.4
]],
}

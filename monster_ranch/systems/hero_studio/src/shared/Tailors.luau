--!strict
--[[
	Tailors: who sews where. One of the folk in each land, with a shop one walks into (client/Shop). What he sells stands in
	content/Wardrobe ("tailor/<land>"). A land without a row here has no shop yet.

		Tailors.ById[land] = { x, z, turn, things = { shop, roof, spool }, look }
	x, z     studs of the world; turn = degrees, where the open side looks (0 = +z)
	look     the rig of the folk (systems/folk, shared/Looks)
]]

export type Tailor = {
	x: number,
	z: number,
	turn: number,
	things: { shop: string, roof: string, spool: string },
	look: { [string]: any },
}

return {
	ById = {
		-- Washing Street: the west side of the square, open to the fountain.
		toon = {
			x = -361,
			z = -321,
			turn = 56,
			things = { shop = "toon/snip_shop", roof = "toon/snip_roof", spool = "toon/snip_spool" },
			look = {
				recipe = "toon/snip",
				tall = 7.2,
				hips = 1.6,
				neck = 2.75,
				eyes = 1.6,
				arm = { 1.45, 1.9 },
				reach = 1.7,
				foot = { 0.62, 0.2 },
				seed = 31,
			},
		},
		-- Where the spools stand in a ring with washing between them: at the way in, open to the road that ends there.
		plush = {
			x = -1734,
			z = 324,
			turn = 150,
			things = { shop = "plush/tack_shop", roof = "plush/tack_roof", spool = "plush/tack_spool" },
			look = {
				recipe = "plush/tack",
				tall = 7.6,
				hips = 1.25,
				neck = 2.75,
				eyes = 1.5,
				arm = { 1.6, 2.0 },
				reach = 1.7,
				foot = { 0.8, 0.35 },
				seed = 32,
			},
		},
		-- Between the gate and the way to the tubs: the first roof one sees when one comes from Toon.
		jelly = {
			x = 34,
			z = 725,
			turn = -112,
			things = { shop = "jelly/pinch_shop", roof = "jelly/pinch_roof", spool = "jelly/pinch_spool" },
			look = {
				recipe = "jelly/pinch",
				tall = 7.0,
				hips = 1.5,
				neck = 2.0,
				eyes = 1.28,
				arm = { 2.1, 1.35 },
				reach = 2.2,
				foot = { 0.85, 0.2 },
				seed = 33,
			},
		},
	} :: { [string]: Tailor },
}

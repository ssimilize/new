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
	} :: { [string]: Tailor },
}

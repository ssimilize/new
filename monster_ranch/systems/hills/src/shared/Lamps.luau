--[[
	Lamps: Lamplight's Hollow as numbers, in the frame of shared/Hollow (+z is the way out). What he has collected against the dark: nine large night
	lights, one from each land, ninety small ones on the walls, and a cord in the middle that nobody has ever dared to pull. Pure.

		Lamps.List               nine: { land, x, z, turn, lamp = height of its light }; REACH = so near, and it goes on
		Lamps.CORD               { x, z, r, y }: where the star on the cord hangs
		Lamps.BED                { x, z, r }: something is under it
		Lamps.height, Throws, Shy, Crumbs, ROOF, KINDS     as in shared/Covers
]]

type Any = any

local Lamps = {
	WALL = 57.4,
	ROOF = 42,
	REACH = 7,
	CORD = { x = 0, z = 0, r = 4.5, y = 6 },
	BED = { x = 0, z = -38, r = 12.5 },
	List = {
		{ land = "toon", x = 0, z = 27, turn = 0, lamp = 7 },
		{ land = "plush", x = -18, z = 11, turn = 40, lamp = 6 },
		{ land = "jelly", x = 18, z = 11, turn = -40, lamp = 7 },
		{ land = "clay", x = -37, z = 27, turn = 125, lamp = 5 },
		{ land = "film", x = 37, z = 27, turn = -125, lamp = 8 },
		{ land = "painted", x = -45, z = 3, turn = 90, lamp = 8 },
		{ land = "foil", x = 45, z = 3, turn = -90, lamp = 10 },
		{ land = "fluff", x = -40, z = -21, turn = 60, lamp = 8 },
		{ land = "moon", x = 40, z = -21, turn = -60, lamp = 7 },
	},
	KINDS = { "shade" },
}

function Lamps.height(): number
	return 0
end

function Lamps.over(): boolean
	return false
end

-- His bed, and cushions: they throw one up. In the form of Hollow.things.
Lamps.Throws = {
	{
		x = Lamps.BED.x,
		z = Lamps.BED.z,
		r = Lamps.BED.r,
		high = 9.4,
		throw = 72,
		turn = 0,
		thing = "lamps/bed",
	},
	{ x = -23, z = -25, r = 7, high = 4.6, throw = 60, turn = 20 },
	{ x = 23, z = -25, r = 7, high = 4.6, throw = 60, turn = 200 },
	{ x = -20, z = 38, r = 7, high = 4.6, throw = 58, turn = 100 },
	{ x = 20, z = 38, r = 7, high = 4.6, throw = 58, turn = 290 },
}
Lamps.Shy = { { x = -22, z = -43 }, { x = 22, z = -43 } }
Lamps.Crumbs = {
	{ "lamps/bulbs", -50, 17, 70, 1 },
	{ "lamps/bulbs", 49, -10, -80, 0.9 },
	{ "lamps/book", 12, -22, -25, 1 },
	{ "lamps/slippers", -12, -22, 15, 1 },
	{ "covers/cup", 50, 16, -100, 0.8 },
} :: { Any }

function Lamps.names(): { string }
	local out, seen = {}, {}
	local function want(name: string)
		if not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	for _, name in { "walls", "floor", "hundred", "stars", "cord", "eyes", "shade", "bed", "drift" } do
		want("lamps/" .. name)
	end
	for _, row in Lamps.List do
		want("lamps/" .. row.land)
	end
	for _, row in Lamps.Crumbs do
		want(row[1])
	end
	return out
end

return Lamps

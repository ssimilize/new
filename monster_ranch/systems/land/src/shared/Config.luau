--[[
	Land: numbers of what changes. What stands where: Rows/<land>; what the ground is made of: Palette, Pages.
]]
return {
	WEATHER = 5, -- seconds between two looks at the sky's own weather (shared/Air: a new one every four minutes at most)
	REGROW = 60,
	AWAKE = 60, -- seconds a power keeps a thing awake
	-- The client shows a thing as far away as it is large: so many times its longer side, by Prefs.Quality.
	REACH = { 26, 44, 58 },
	WITHIN = { 0.55, 1, 1.4 }, -- the same for what only close eyes see (Things: within110)
	LEAST = 90, -- studs, even for the smallest
	FAR = 6, -- times as far for what must be seen from everywhere
	NEAR = 260, -- studs from its border at which a land counts as near
	DRAWN = { 130, 150, 230 }, -- studs around the eye in which the ground has drawn edges (shared/Drawn), by Prefs.Quality
	-- Beyond, up to here, it is drawn coarser and coarser (Drawn.around: middle, far); 0: not at all.
	COARSE = { { 0, 0 }, { 380, 900 }, { 560, 1700 } },
	-- The ground she rides over is drawn a square at a time, and each is a jerk of 20 ms that no slice can cut: so many seconds between two
	-- while she runs faster than HASTE studs a second (by quality; false: none but the one under her until she is slow again), so much farther they stay.
	HASTE = 34,
	PACE = { false, 0.9, 0.4 },
	UNDER = 1.2, -- the same for the square under her feet where the others wait
	KEEP = 1.7, -- times the reach, and STAYS seconds after it was last wanted, a tile is kept
	STAYS = 20,
	RISE = { 0, 80, 160 }, -- studs that are added to DRAWN from high up
	SHELL = 5, -- seconds after the start: first what is near, then the far shape of the map
	CLOUD = { 105, 150 }, -- studs a second, up and back, for whoever comes down on the cloud over a folded land
	EDGE = 40, -- studs past the outer edge of the map where she is thrown back too
	EBB = 4, -- squares of 128 studs whose water is written at most in a tenth of a second (server/Ebb)
	-- Where somebody else's eye stands low over the grass: nothing higher than LOW studs grows there, for no size, and nothing small lies in
	-- it. { x, z from the middle of the land, studs to each side in x, in z }
	LOW = 2.2,
	SHORT = {
		toon = { { -200, -440, 62, 25 } }, -- the kite hills (kites)
		plush = { { -80, 0, 25, 62 } },
	},
	-- The cloth of the land that opens next (shared/Hem): stars for a stitch, so many a real day, from this step of her home on, studs from
	-- its pictures; at most so many at once; seconds until the shelf has them, and until one looks what the others have sewn.
	HEM = {
		price = 500,
		day = 40,
		step = 6,
		reach = 150,
		most = 60,
		trade = 45,
		look = 150,
		-- on the phone, by quality: from how far one sees a picture, and from where on its threads are thick
		sight = { 420, 700, 1100 },
		thick = { 0, 120, 210 },
	},
	-- The server makes the terrain.
	BUDGET = 0.008, -- seconds a frame
	THICK = 32, -- studs of ground under the lowest point of each piece
	STAND = 300, -- studs around the start that must be there before anybody stands
}

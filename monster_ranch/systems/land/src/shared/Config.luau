--[[
	Land: numbers of what changes. What stands where: Rows/<land>; what the ground is made of: Palette, Pages.
]]
return {
	WEATHER = 5, -- seconds between two looks at the sky's own weather (shared/Air: a new one every four minutes at most)
	REGROW = 60,
	AWAKE = 60, -- seconds a power keeps a thing awake
	-- The client shows a thing as far away as it is large: so many times its longer side, by Prefs.Quality.
	REACH = { 26, 44, 58 },
	LEAST = 90, -- studs, even for the smallest
	FAR = 6, -- times as far for what must be seen from everywhere
	NEAR = 260, -- studs from its border at which a land counts as near
	SLICE = 0.001, -- seconds a frame for putting things down, FIRST while one arrives
	FIRST = 0.006,
	DRAWN = { 130, 230, 330 }, -- studs around the eye in which the ground has drawn edges (shared/Drawn), by Prefs.Quality
	-- The ground she rides over is drawn a square at a time, and each is a jerk of 20 ms that no slice can cut: so many seconds between two
	-- while she runs faster than HASTE studs a second (by quality; false: none until she is slow again), so much farther they stay.
	HASTE = 34,
	PACE = { false, 0.9, 0.4 },
	KEEP = 1.7,
	RISE = { 0, 80, 160 }, -- studs that are added to DRAWN from high up
	SHELL = 5, -- seconds after the start: first what is near, then the far shape of the map
	CLOUD = { 105, 150 }, -- studs a second, up and back, for whoever comes down on the cloud over a folded land
	EDGE = 40, -- studs past the outer edge of the map where she is thrown back too
	EBB = 4, -- squares of 128 studs whose water is written at most in a tenth of a second (server/Ebb)
	-- The server makes the terrain.
	BUDGET = 0.008, -- seconds a frame
	THICK = 32, -- studs of ground under the lowest point of each piece
	STAND = 300, -- studs around the start that must be there before anybody stands
}

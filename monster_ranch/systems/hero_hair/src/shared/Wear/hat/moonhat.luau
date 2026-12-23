--!native
-- A huge soft witch's hat: the tip bends over, a silver crescent holds the band, stars shine on the underside of the brim.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

return {
	id = "moonhat",
	slot = "hat",
	name = "Crescent Hat",
	set = "moonwitch",
	tier = 3,
	channels = { "main", "accent", "metal", "glow" },
	make = function(w)
		Painted(w)
		local c = w.colours
		local set = CFrame.new(0, 0.7, 0.08)
			* CFrame.Angles(math.rad(15), 0, 0)
			* CFrame.Angles(0, 0, math.rad(4))
		local back = set:Inverse()
		local WIDE = { 1.12, 1.02, 0.84, 0.6, 0.4, 0.25, 0.13, 0.03 }
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			if p.Y < -0.06 then
				return -1
			end
			return math.sqrt(p.X * p.X + p.Z * p.Z) - math.max(1.04 - 0.36 * math.max(p.Y, 0) ^ 1.5, 0.1)
		end)
		local place = Small.at(w, V(0, 0, 0), set)
		local function put(name: string, shape: any, o: any)
			local own = table.clone(place)
			own.name, own.finish, own.line, own.far = name, "matt", 0.03, true
			for k, v in o do
				own[k] = v
			end
			w:Put(shape, own)
		end
		-- The brim: soft, a little lower at the sides and behind.
		local under = w.Colour.mix(c.main, 0x1A0C3A, 0.34)
		local brim = w.Loft.make({
			{ 0.02, 1, 1 },
			{ -0.02, 1.5, 1.52 },
			{ -0.05, 1.92, 1.96 },
			{ -0.01, 2.06, 2.1 },
			{ 0.05, 2.02, 2.06 },
			{ 0.08, 1.6, 1.62 },
			{ 0.16, 1.04, 1.04 },
		}, {
			sides = if w.far then 12 else 30,
			colour = { under, under, c.accent, c.accent, c.main, c.main },
			crisp = 60,
			bottom = false,
			top = false,
			lift = function(degrees, row)
				local far = math.clamp((if row < 5 then row - 1 else 7 - row) / 3, 0, 1)
				local a = math.rad(degrees)
				return far
					* (
						0.1 * math.cos(2 * a)
						- 0.04
						+ 0.04 * math.sin(3 * a + 1)
						- 0.24 * math.max(math.cos(a), 0) ^ 3
					)
			end,
		})
		if not w.far then
			-- Five-pointed stars, painted.
			local stars = {
				{ 1.22, -0.98, 0.24, 0.2 },
				{ 1.5, -0.42, 0.2, 0.6 },
				{ -1.36, -0.8, 0.23, 0.1 },
				{ 1.2, 0.95, 0.2, 0 },
				{ -1.1, 1.16, 0.23, 0.5 },
				{ -1.62, 0.2, 0.19, 0.9 },
				{ 0.1, 1.62, 0.2, 0.3 },
			}
			local function star(x: number, z: number): number
				local best = -1
				for _, s in stars do
					local a, b = x - s[1], z - s[2]
					local size = s[3] * 1.25
					local r = math.sqrt(a * a + b * b)
					if r < size * 1.4 then
						local t = ((math.atan2(a, -b) + s[4]) / (math.pi * 2) * 5) % 1
						local edge = size * (0.52 + 0.48 * math.abs(t * 2 - 1) ^ 1.25)
						best = math.max(best, (edge - r) * 0.8)
					end
				end
				return best
			end
			w.Cut.split(brim, function(x, _, z, _, ny)
				return if ny < 0 then star(x, z) + 0.032 else -0.2
			end, 0x1E0F38)
			w.Cut.split(brim, function(x, _, z, _, ny)
				return if ny < 0 then star(x, z) else -0.2
			end, w.Colour.mix(c.glow, 0xFFD23C, 0.6))
		end
		put("brim", brim, { tones = false })
		-- The cone, with folds where it bends.
		local cone = Tube.make(w, {
			path = {
				V(0, 0.02, 0),
				V(0, 0.42, 0.01),
				V(0.04, 0.92, 0.06),
				V(0.24, 1.36, 0.16),
				V(0.66, 1.58, 0.28),
				V(1.12, 1.44, 0.38),
				V(1.42, 1.08, 0.42),
				V(1.72, 0.92, 0.4),
			},
			wide = WIDE,
			sides = 16,
			rings = 15,
			colour = c.main,
			up = V(0, 0, 1),
		})
		local dusk = w.Colour.mix(c.main, 0x1A0C3A, 0.4)
		w.Cut.split(cone, function(x, y, z, nx, ny, nz)
			-- Shade below and on the side away from the light, and two folds in the bend.
			local fold = math.max(
				0.03 - math.abs(y - 1.02 - 0.32 * x - 0.1 * math.sin(z * 4)) - math.max(x - 0.42, 0),
				0.024 - math.abs(y - 0.72 + 0.24 * x) - math.max(0.02 - x, 0)
			)
			return math.max(fold, (-0.5 * nx * 0.4 - ny * 0.7 - nz * 0.12 - 0.42) * 0.3)
		end, dusk)
		put("cone", cone, {})
		-- The band and its buckle.
		local band = w.Loft.make({
			{ 0.12, 1.12 },
			{ 0.17, 1.16 },
			{ 0.5, 1.05 },
			{ 0.54, 0.98 },
		}, { sides = if w.far then 10 else 24, colour = c.accent, crisp = 60, bottom = false, top = false })
		w.Cut.split(band, function(_, y, _, nx, _, nz)
			return 0.012 - math.abs(y - 0.33 - 0.05 * math.sin(math.atan2(nx, nz) * 3))
		end, w.Colour.mix(c.accent, c.main, 0.6))
		put("band", band, {})
		local arc = {}
		for i = 0, 8 do
			local a = math.rad(-124 + 248 * i / 8)
			arc[i + 1] = V(0.24 * math.cos(a) - 0.05, 0.24 * math.sin(a), 0)
		end
		local buckle = Tube.make(w, {
			path = arc,
			wide = { 0.012, 0.06, 0.1, 0.115, 0.1, 0.06, 0.012 },
			sides = 8,
			rings = 12,
			colour = c.metal,
			up = V(0, 0, 1),
		})
		put("buckle", buckle, {
			at = place.at * CFrame.new(-0.06, 0.42, -1.14) * CFrame.Angles(math.rad(-10), 0, math.rad(-32)),
			finish = "shine",
			line = 0.024,
			far = false,
		})
	end,
}

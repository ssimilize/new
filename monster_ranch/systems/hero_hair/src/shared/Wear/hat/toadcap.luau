--!native
-- A toadstool as wide as her shoulders. A small snail lives on it and does not mind.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

-- From the gills around the edge and up to the top: height, radius.
local ROWS = {
	{ 0.98, 1.12 },
	{ 0.78, 1.55 },
	{ 0.66, 1.9 },
	{ 0.67, 2.08 },
	{ 0.8, 2.18 },
	{ 1.02, 2.15 },
	{ 1.36, 1.94 },
	{ 1.7, 1.56 },
	{ 1.98, 1.05 },
	{ 2.13, 0.52 },
	{ 2.17, 0.01 },
}
-- Spots: around, up (degrees from the middle of the cap), size.
local SPOTS = {
	{ 12, 40, 0.34 },
	{ -34, 14, 0.27 },
	{ 52, 17, 0.3 },
	{ -72, 36, 0.36 },
	{ 96, 40, 0.27 },
	{ 108, 10, 0.22 },
	{ -110, 11, 0.26 },
	{ 150, 28, 0.36 },
	{ -152, 34, 0.29 },
	{ -178, 8, 0.23 },
	{ -4, 9, 0.2 },
	{ 24, 6, 0.15 },
	{ -58, 5, 0.17 },
	{ -20, 72, 0.25 },
}

return {
	id = "toadcap",
	slot = "hat",
	name = "Toadstool",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local mix = w.Colour.mix
		local red, cream = 0xF2553A, 0xFFF3DC
		local deep = 0xB8303E
		local gill = 0xE2B98E
		local cut = w.Cut.split
		-- It sits a little askew, higher in front, so that one sees under it.
		local lie = CFrame.Angles(math.rad(12), 0, math.rad(-5))
		local back = lie:Inverse()
		local form = w.Field.egg(0, 0.86, 0, 2.02, 1.22, 2.02)
		Press(w, function(a, b, c)
			local p = back * V(a, b, c)
			if p.Y < 0.6 then
				return -1
			end
			return math.max(form(p.X, p.Y, p.Z) + 0.12, math.sqrt(p.X * p.X + p.Z * p.Z) - 1.5)
				- (if p.Y < 0.9 then 0.2 else 0)
		end)
		local cap = w.Loft.make(ROWS, {
			sides = if w.far then 12 else 30,
			colour = function(row)
				return if row <= 3 then cream else red
			end,
			crisp = 100,
			bottom = false,
			top = false,
		})
		-- Gills, drawn.
		cut(cap, function(x, y, z, _, ny)
			if ny > 0.1 or y > 1 then
				return -1
			end
			local r = math.sqrt(x * x + z * z)
			local t = math.deg(math.atan2(x, -z)) / 360 * 44
			local long = if math.floor(t + 0.5) % 2 == 0 then 1.2 else 1.62
			return math.min((0.17 - math.abs((t + 0.5) % 1 - 0.5)) * r * 0.14, r - long, 1.98 - r)
		end, gill)
		cut(cap, function(x, y, z, _, ny)
			-- Dark where the head is.
			return if ny > 0.1 or y > 1.2 then -1 else 1.3 - math.sqrt(x * x + z * z)
		end, mix(gill, 0x7A4A4A, 0.6))
		-- Shade first, the spots on top of it with a shade of their own.
		local function dusk(x: number, y: number, z: number): number
			return if y < 0.7 then -1 else (0.62 * x - 0.52 * (y - 0.9) + 0.3 * z - 1.16) * 0.8
		end
		cut(cap, function(x, y, z, _, ny)
			return if ny < -0.4 then -1 else dusk(x, y, z)
		end, deep)
		local places = {}
		for i, one in SPOTS do
			local a, e = math.rad(one[1]), math.rad(one[2])
			local way = V(math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e))
			local r = 2
			for _ = 1, 30 do
				local p = way * r
				r -= form(p.X, p.Y + 0.86, p.Z) * 0.8
			end
			places[i] = { way * (r + 0.06) + V(0, 0.86, 0), one[3] }
		end
		local function spot(x: number, y: number, z: number, less: number): number
			local best = -1
			for _, one in places do
				local p = one[1]
				best =
					math.max(best, one[2] - less - math.sqrt((p.X - x) ^ 2 + (p.Y - y) ^ 2 + (p.Z - z) ^ 2))
			end
			return best
		end
		local function top(ny: number): boolean
			return ny > -0.35
		end
		cut(cap, function(x, y, z, _, ny)
			return if top(ny) then spot(x, y, z, 0) else -1
		end, mix(cream, 0xE79A78, 0.5))
		cut(cap, function(x, y, z, _, ny)
			return if top(ny) then spot(x + 0.03, y - 0.035, z, 0.035) else -1
		end, cream)
		cut(cap, function(x, y, z, _, ny)
			return if top(ny) then math.min(spot(x, y, z, 0.02), dusk(x, y, z)) else -1
		end, mix(cream, 0xD98A86, 0.42))
		cut(cap, function(x, y, z)
			-- One long light on the high side.
			local a = math.deg(math.atan2(x, -z))
			local r = math.sqrt(x * x + z * z)
			return if y < 1
				then -1
				else math.min(
					0.075 * math.sqrt(math.max(1 - ((a + 36) / 27) ^ 2, 0)) - 0.012 - math.abs(r - 1.74),
					-spot(x, y, z, -0.05)
				)
		end, mix(red, 0xFFD9A8, 0.62))
		local own = Small.at(w, V(0, 0, 0), lie)
		own.name, own.finish, own.tones, own.line, own.far = "cap", "matt", false, 0.036, true
		w:Put(cap, own)
		if w.far then
			return
		end
		-- The snail.
		local sit = lie
			* CFrame.new(-0.86, 1.84, -0.62)
			* CFrame.Angles(math.rad(-14), math.rad(128), math.rad(-14))
		local function put(name: string, shape: any, turn: CFrame, ink: number)
			local place = Small.at(w, V(0, 0, 0), sit * turn)
			place.name, place.finish, place.tones, place.line, place.far = name, "matt", false, ink, false
			w:Put(shape, place)
		end
		local skin, shell = 0x9ADCF4, 0x3E7BE0
		put("snail", (Tube.make(w, {
			path = { V(0, -0.02, 0.36), V(0, -0.02, 0.1), V(0, 0, -0.2), V(0, 0.16, -0.36), V(0, 0.3, -0.38) },
			wide = { 0.02, 0.09, 0.11, 0.1, 0.09 },
			sides = 7,
			rings = 8,
			colour = skin,
			blunt = true,
		})), CFrame.identity, 0.02)
		local house = Small.ball(w, 0.25, shell, { sides = 12, rows = 8 })
		local squeezed = w.Shape.new():Add(house, CFrame.identity):Scale(0.7, 1, 1)
		cut(squeezed, function(x, y, z)
			-- A spiral on both sides.
			local r, a = math.sqrt(y * y + z * z), math.atan2(y, z) / (2 * math.pi)
			local turn = (r / 0.095 - a) % 1
			return if math.abs(x) < 0.05 then -1 else 0.016 - math.abs(turn - 0.5) * 0.095
		end, 0xBFE0FF)
		put("house", squeezed, CFrame.new(0, 0.2, 0.06), 0.022)
		for hand = 1, -1, -2 do
			put("feeler", (Tube.make(w, {
				path = { V(0.04 * hand, 0.34, -0.4), V(0.07 * hand, 0.46, -0.44), V(0.1 * hand, 0.56, -0.44) },
				wide = { 0.02, 0.018 },
				sides = 4,
				rings = 3,
				colour = skin,
			})), CFrame.identity, 0.012)
			put(
				"eye",
				Small.bead(w, 0.042, 0x1E2A4A, { sides = 6, rows = 4 }),
				CFrame.new(0.1 * hand, 0.59, -0.44),
				0
			)
		end
	end,
}

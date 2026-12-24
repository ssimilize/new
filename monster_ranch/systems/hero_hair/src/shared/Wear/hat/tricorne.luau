--!native
-- A captain's three-cornered hat: the brim turned up on three sides with a golden edge, a star, a plume as long as an arm.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)

-- The three corners (degrees around, 90 = her right), how far each reaches and how high its point lies: two low beside her
-- ears, one behind.
local CORNERS = { { -97.5, 1.9, 0.8 }, { 97.5, 1.92, 0.74 }, { 180, 1.82, 0.6 } }
-- How high the brim stands between them, how far from the middle, and where along the way its peak lies.
local SIDES = { { 2, 1.2, 0.56 }, { 1.4, 1.22, 0.5 }, { 1.46, 1.22, 0.5 } }

-- Where the brim leaves the head: over the brow, low beside the ears.
local function foot(turn: number): number
	return 0.8
		- 0.4 * math.abs(math.sin(math.rad(turn))) ^ 1.6
		- 0.12 * math.max(-math.cos(math.rad(turn)), 0)
end

local ACTS = { { "hat", Vector3.new(0, 0.7, 0.02), Act.loose({ much = 1.1 }) } }

return {
	id = "tricorne",
	slot = "hat",
	name = "Captain's Three Corners",
	set = "crosswind",
	tier = 3,
	channels = { "accent", "second", "metal" },
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		local c = w.colours
		local mix = w.Colour.mix
		local set = CFrame.new(0, 0, 0.02)
			* CFrame.Angles(math.rad(5), 0, 0)
			* CFrame.Angles(0, 0, math.rad(-3))
		local back = set:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			local low = foot(math.deg(math.atan2(p.X, -p.Z)))
			-- What stands out just below the brim is drawn in with it.
			local free = math.max(low + 0.1 - p.Y, 0)
			return if free > 0.3
				then -1
				else math.max(
					math.sqrt(p.X * p.X + p.Z * p.Z) - (1.12 - 0.3 * math.max(p.Y - 1, 0)) - free * 0.9,
					(p.X * p.X + p.Z * p.Z) * 0.55 + p.Y - 1.55 -- the crown is closed
				)
		end)
		-- How much a direction is a corner (1) or the middle of a side (0), and what lies there.
		local function brim(turn: number): (number, number, number)
			for i, one in CORNERS do
				local two, side = CORNERS[i % 3 + 1], SIDES[i]
				local from, to = one[1], two[1] + (if i == 3 then 360 else 0)
				local t = turn
				if t < from then
					t += 360
				end
				if t <= to then
					local s = (t - from) / (to - from)
					local near = if s < side[3] then one else two
					-- 0 at the corner .. 1 at the peak
					local d = if s < side[3] then s / side[3] else (1 - s) / (1 - side[3])
					local k = (1 - d) ^ 2.1
					local rise = math.min(d / 0.94, 1)
					rise = rise * rise * (3 - 2 * rise)
					return k, side[2] + (near[2] - side[2]) * k, near[3] + (side[1] - near[3]) * rise
				end
			end
			return 0, 1.2, 1.5
		end
		local felt = mix(c.accent, 0x17131F, 0.72)
		local place = Small.at(w, V(0, 0, 0), set)
		local function put(name: string, shape: any, o: any)
			local own = table.clone(place)
			own.name, own.finish, own.line, own.far = name, "matt", 0.032, true
			for k, v in o do
				own[k] = v
			end
			w:Put(shape, own)
		end
		-- Rows from the head outwards under the brim, up its outside, over the edge and down to the crown.
		local ROWS = 9
		local function at(turn: number, r: number): (number, number)
			local k, reach, high = brim(turn)
			local low = foot(turn)
			local fold = 1.17 + (reach - 1.17) * 0.42 * k
			local ground = low - 0.04
			if r == 1 then
				return 1.0, low + 0.06
			elseif r == 2 then
				return fold - 0.02, ground
			elseif r == 3 then
				return fold + 0.13, ground + 0.12
			elseif r == 4 then
				return (fold + reach) / 2 + 0.16, ground + (high - ground) * 0.5
			elseif r == 5 then
				-- The braid: outside, over the edge, inside.
				return reach + 0.05, high - 0.19
			elseif r == 6 then
				return reach + 0.04, high - 0.04
			elseif r == 7 then
				return reach - 0.03, high + 0.03
			elseif r == 8 then
				return reach - 0.12, high - 0.17
			end
			return 0.98, 1.0 + 0.1 * k
		end
		local rows = {}
		for r = 1, ROWS do
			rows[r] = { 0, 1 }
		end
		local shape = w.Loft.make(rows, {
			sides = if w.far then 18 else 48,
			crisp = 70,
			bottom = false,
			top = false,
			colour = function(r)
				return if r <= 1 then mix(felt, 0x000000, 0.35) elseif r >= 5 and r <= 7 then c.metal else felt
			end,
			wave = function(degrees, r)
				return (at((degrees + 180) % 360 - 180, r))
			end,
			lift = function(degrees, r)
				return (select(2, at((degrees + 180) % 360 - 180, r)))
			end,
		})
		-- Painted: light on the cloth where it bulges, then the golden braid along the edge.
		w.Cut.split(shape, function(x, y, z, nx, ny)
			local _, _, high = brim(math.deg(math.atan2(x, -z)))
			return math.min((nx * 0.55 + ny * 0.75 - 0.42) * 0.3, high - 0.21 - y)
		end, mix(felt, 0x6A6488, 0.34))
		w.Cut.split(shape, function(x, y, z)
			local turn = math.deg(math.atan2(x, -z))
			local _, reach, high = brim(turn)
			local r = math.sqrt(x * x + z * z)
			return if r < reach - 0.34 then -0.1 else 0.022 - math.abs(y - (high - 0.13))
		end, mix(c.metal, 0x9A5A10, 0.55))
		put("brim", shape, { tones = false })
		-- The crown, seen from above and behind the brim.
		put(
			"crown",
			w.Loft.make({ { 0.8, 1.02 }, { 1.2, 0.98 }, { 1.48, 0.8 }, { 1.62, 0.5 }, { 1.67, 0.01 } }, {
				sides = if w.far then 8 else 18,
				colour = felt,
				crisp = 80,
				bottom = false,
				top = false,
			}),
			{}
		)
		-- The star on the side of her heart.
		local outline = {}
		for i = 0, 9 do
			local a = math.rad(i * 36)
			local r = if i % 2 == 0 then 0.42 else 0.21
			outline[i + 1] = { math.sin(a) * r, math.cos(a) * r }
		end
		local star = Small.plate(
			w,
			outline,
			{ rings = 2, middle = { 0, 0 }, colour = mix(c.metal, 0xFFE27A, 0.4), thick = 0.16, back = false }
		)
		w.Cut.split(star, function(x, y)
			return -0.05 - x * 0.6 - y * 0.75
		end, mix(c.metal, 0xE08C1C, 0.4))
		do
			local turn = math.rad(-38)
			put("star", star, {
				at = place.at
					* CFrame.Angles(0, -turn, 0)
					* CFrame.new(0, 0.98, -1.5)
					* CFrame.Angles(math.rad(10), 0, math.rad(8)),
				finish = "gold",
				tones = false,
				line = 0.026,
			})
		end
		-- The plume: one long soft leaf, its lower edge in tongues.
		local cream, dusk = mix(c.second, 0xFFFFFF, 0.3), mix(c.second, 0xB98F62, 0.4)
		local path = {
			V(-0.26, 1.2, 0.1),
			V(-0.42, 1.76, 0.28),
			V(-0.86, 2.08, 0.72),
			V(-1.4, 2.04, 1.2),
			V(-1.86, 1.72, 1.56),
			V(-2.12, 1.2, 1.76),
		}
		local curve = w.Lock.along(w.Lock.soft(path, 8), 21)
		local out = V(-0.6, 0.1, -0.78).Unit
		local real = {}
		for i, p in path do
			real[i] = w.M.head + set * p
		end
		local stream = Act.swing(w, {
			path = real,
			name = "plume",
			bones = 4,
			from = 0.1,
			stiff = 0.42,
			damp = 0.28,
			heavy = 0.3,
			wind = 1.5,
			dance = { 7, 2.4 },
		})
		local function leaf(name: string, points: any, wide: any, colour: any, o: any?)
			local own = {
				path = points,
				wide = wide,
				thick = 0.26,
				flat = true,
				out = out,
				rings = 8,
				colour = function()
					return colour
				end,
			}
			for k, v in o or {} do
				own[k] = v
			end
			put(name, (w.Lock.make(own)), { line = 0.026, bind = stream })
		end
		if not w.far then
			-- Tongues along both edges: longer below, where the barbs hang.
			for i, one in
				{
					{ 6, -1, 0.42 },
					{ 8, -1, 0.56 },
					{ 10, -1, 0.66 },
					{ 12, -1, 0.72 },
					{ 14, -1, 0.72 },
					{ 16, -1, 0.62 },
					{ 7, 1, 0.42 },
					{ 10, 1, 0.52 },
					{ 13, 1, 0.52 },
					{ 16, 1, 0.42 },
				}
			do
				local p = curve[one[1]]
				local way = (curve[one[1] + 1] - curve[one[1] - 1]).Unit
				local side = way:Cross(out).Unit * one[2]
				local long = one[3]
				leaf(
					"barb",
					{
						p - way * 0.1 + side * long * 0.1,
						p + side * long * 0.38 + way * long * 0.4,
						p + side * long * 0.52 + way * long * 1.05,
					},
					{ 0.22, 0.32, 0.24, 0 },
					if one[2] < 0 and i % 2 == 0 then dusk else cream,
					{ rings = 5, lines = {} }
				)
			end
		end
		leaf("plume", path, { 0.1, 0.36, 0.54, 0.6, 0.54, 0.36, 0 }, cream, {
			thick = 0.34,
			rings = 14,
			lines = { 0 },
			lineWide = 0.07,
			lineTo = 0.86,
			line = function()
				return dusk
			end,
		})
	end,
}

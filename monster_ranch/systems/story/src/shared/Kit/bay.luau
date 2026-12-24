--[[
	Whale Bay without its sea, and what she has become since (client/Bay). Origin = the middle of the bed, y 0 = what one stands on.

	  jelly/bay_bed      the floor of a sea made of sugar: 284 across, mounds (shared/Sand), ripples, two lines the tide has drawn, pools with a
	                     soft rim, and the shoes of the thief from the hole to his tub
	  jelly/bay_finds    what the sea has left behind, as one thing in the same place: scallops, whelks, starfish that are fat
	  jelly/bay_hole     what the sea has run into: a plug hole with a silver ring, 24 across, opening 16, and a chain without its plug
	  jelly/bay_water    a round of sea, 40 across, arms of light turn in it: a puddle, a pool, or the whole bay (x7)
	  jelly/foam_puff    a heap of foam, 11 across; many of them are the edge of that sea, however large it is
	  jelly/sea_tub      a bathtub with a rolled rim, golden feet, a tap, a chain with its plug, and a sea in it: 24 long, stands on 0
	  jelly/whale_path   her tongue as a carpet through her whole belly, 198 long; origin = the whale's (shared/Belly)
]]
local replicated = game:GetService("ReplicatedStorage")
local Goo = require(replicated.Systems.WorldJelly.Goo)
local Belly = require(script.Parent.Parent.Belly) :: any
local Sand = require(script.Parent.Parent.Sand) :: any

local sin, cos, pi, sqrt = math.sin, math.cos, math.pi, math.sqrt
local DRY, WET, CREST, TIDE = 0xFFC775, 0xE58E5E, 0xFFDFA0, 0xFFF1CF
local SEA, DEEP, LIGHT, FOAM = 0x24CFE0, 0x1597CF, 0x9BF6F0, 0xFFFFFF
local V = Vector3.new

-- A round of rings, face up: at(angle, 0..1) -> x, y, z.
local function disc(Shape: any, rings: number, count: number, colour: number, at: any): any
	local out = Shape.new()
	local owner = out:Part("box")
	local middle = out:Vertex(at(0, 0))
	local rows = {}
	for i = 1, rings do
		rows[i] = {}
		for j = 0, count - 1 do
			rows[i][j] = out:Vertex(at(j / count * 2 * pi, i / rings))
		end
	end
	for j = 0, count - 1 do
		local k = (j + 1) % count
		out:Triangle(middle, rows[1][k], rows[1][j], colour, -1, owner)
		for i = 1, rings - 1 do
			out:Quad(rows[i][j], rows[i][k], rows[i + 1][k], rows[i + 1][j], colour, -1, owner)
		end
	end
	return out:Soft(180)
end

local function ripple(x: number, z: number): number
	local dx, dz = x - Sand.HOLE.x, z - Sand.HOLE.z
	local r = sqrt(dx * dx + dz * dz)
	return sin(r * 0.4 + 1.5 * sin(math.atan2(dz, dx) * 3)) * math.clamp((r - 26) / 20, 0, 1)
end

local function sand(x: number, z: number): number
	return Sand.height(x, z) + 0.42 * ripple(x, z)
end

-- Something flat pressed into the sand: it lies along the ground.
local function pressed(
	Shape: any,
	x: number,
	z: number,
	turn: number,
	wide: number,
	long: number,
	colour: number
): any
	return disc(Shape, 1, 10, colour, function(a, k)
		local u, v = cos(a) * wide / 2 * k, sin(a) * long / 2 * k
		local px, pz = x + u * cos(turn) + v * sin(turn), z - u * sin(turn) + v * cos(turn)
		return px, sand(px, pz), pz
	end)
end

local function scallop(Shape: any, wide: number, colour: number): any
	local out = Shape.sheet(1, 1, {
		cells = { 16, 5 },
		thick = wide * 0.05,
		soft = 70,
		colour = colour,
		at = function(u, v)
			local a = (u - 0.5) * 2.5
			local r = wide * (0.1 + 0.62 * v) * (1 - 0.1 * (u * 2 - 1) ^ 2)
			local rib = wide * 0.035 * cos(u * 8 * 2 * pi) * v
			return sin(a) * r, cos(a) * r, wide * 0.24 * sin(v * pi * 0.62) + rib
		end,
	})
	out:Paint(function(_, y, _, _, _, _, tone)
		local band = 0.5 + 0.5 * sin(y / wide * 26)
		return Shape.Colour.mix(tone, 0xFFFFFF, 0.5 * band)
	end)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(V(wide * 0.2, wide * 0.13, wide * 0.1), 2):Paint(colour),
			side * wide * 0.1,
			wide * 0.05,
			0
		)
	end
	return out:Turn(-24, 0, 0)
end

local function whelk(Shape: any, long: number, colour: number): any
	local points = {}
	for i = 0, 22 do
		local k = i / 22
		local a, r = k * 3.2 * 2 * pi, long * 0.27 * (1 - k) ^ 1.1
		points[i + 1] = { cos(a) * r, sin(a) * r, k * long * 0.86 }
	end
	local out = Shape.tube(points, function(k)
		return long * (0.045 + 0.22 * (1 - k) ^ 1.15)
	end, { sides = 8, smooth = 1, colour = colour, soft = 180 })
	out:Paint(function(_, _, z, _, _, _, tone)
		return Shape.Colour.mix(tone, 0xFFF3DC, 0.55 * (0.5 + 0.5 * sin(z / long * 34)))
	end)
	-- Its mouth, pink inside.
	out:Add(
		Shape.ball(V(long * 0.3, long * 0.44, long * 0.16), 2):Paint(0xFF8FB4),
		long * 0.3,
		-long * 0.02,
		-long * 0.04
	)
	return out:Turn(0, 0, 18)
end

local function star(Shape: any, wide: number, colour: number): any
	local out = Shape.slab(
		Shape.Outline.smooth(Shape.Outline.star(5, wide / 2, wide / 4.2), 2),
		wide * 0.1,
		{ puff = wide * 0.13, rings = 2, colour = colour, soft = 180 }
	)
	for i = 0, 9 do
		local a, r = pi / 2 + (i // 2) / 5 * 2 * pi, wide * (0.17 + 0.12 * (i % 2))
		out:Add(
			Shape.ball(wide * (0.085 - 0.02 * (i % 2)), 1):Paint(0xFFF6E0):Soft(180),
			cos(a) * r,
			sin(a) * r,
			wide * 0.15
		)
	end
	return out:Turn(-90, 0, 0)
end

return {
	["jelly/bay_bed"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local bed = disc(Shape, 17, 42, DRY, function(a, k)
				local r = Sand.WIDE * k * (1 + 0.012 * sin(a * 7) * k)
				local x, z = cos(a) * r, sin(a) * r
				return x, sand(x, z), z
			end)
			bed:Paint(function(x, _, z)
				local high = Sand.height(x, z)
				local out = sqrt(x * x + z * z) / Sand.WIDE
				local dry = math.clamp(high / 3.2 + math.max(0, out - 0.62) * 2, 0, 1)
				return mix(mix(WET, DRY, dry), CREST, 0.42 * math.max(0, ripple(x, z)))
			end)
			-- Where the sea has stood for a while on its way out.
			for i, far in { 58, 99 } do
				bed:Split(function(x, _, z)
					local dx, dz = x - Sand.HOLE.x, z - Sand.HOLE.z
					local r = sqrt(dx * dx + dz * dz) + 6 * sin(math.atan2(dz, dx) * (2 + i) + i)
					return 1.25 - math.abs(r - far)
				end, TIDE)
			end
			for n, at in Sand.TRACK do
				local x, z, turn = at[1], at[2], at[3]
				local s, c = sin(turn), cos(turn)
				for part, row in { { 1.7, 4.6, 6 }, { -3, 3.6, 3.7 } } do
					local px, pz = x + s * row[1], z + c * row[1]
					bed:Add(pressed(Shape, px, pz, turn, row[2] + 1.5, row[3] + 1.5, CREST), 0, 0.12, 0)
					bed:Add(
						pressed(Shape, px, pz, turn, row[2], row[3], if part == 1 then 0xA9583F else 0x9A4C38),
						0,
						0.22,
						0
					)
				end
				-- The two wheels of his vacuum cleaner.
				local to = Sand.TRACK[n + 1]
				if to then
					for _, side in { -1, 1 } do
						local list = {}
						for i = 0, 2 do
							local wx = x + (to[1] - x) * i / 2 + side * 9 * c
							local wz = z + (to[2] - z) * i / 2 - side * 9 * s
							list[i + 1] = { wx, sand(wx, wz) + 0.1, wz }
						end
						bed:Add(
							Shape.tube(list, 0.55, { sides = 3, cap = "flat", colour = 0xB9654A, soft = 180 })
						)
					end
				end
			end
			local water = Shape.new()
			for _, p in { { -44, -8, 20 }, { 70, -6, 15 }, { 34, -104, 12 }, { -104, 30, 15 } } do
				local x, z, wide = p[1], p[2], p[3]
				local up = Sand.height(x, z) + 0.75
				local function edge(a: number): number
					return wide * (1 + 0.1 * sin(a * 3 + x) + 0.05 * sin(a * 5))
				end
				water:Add(disc(Shape, 3, 26, SEA, function(a, k)
					local r = edge(a) * k
					return x + cos(a) * r, up, z + sin(a) * r
				end):Paint(function(px, _, pz)
					return mix(DEEP, LIGHT, math.clamp(sqrt((px - x) ^ 2 + (pz - z) ^ 2) / wide, 0, 1) ^ 1.6)
				end))
				-- A lip of wet sand, so that it is a pool and no sticker.
				local lip = {}
				for i = 0, 15 do
					local a = i / 16 * 2 * pi
					lip[i + 1] = { x + cos(a) * (edge(a) + 0.7), up - 0.1, z + sin(a) * (edge(a) + 0.7) }
				end
				bed:Add(
					Shape.tube(
						lip,
						1.5,
						{ closed = true, sides = 5, smooth = 1, colour = 0xF2A56B, soft = 180 }
					)
				)
			end
			return {
				make.Craft.piece(bed, "SmoothPlastic"),
				make.Craft.piece(water, "SmoothPlastic", { reflectance = 0.16 }),
			}
		end,
	},
	["jelly/bay_finds"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local all = Shape.new()
			local kinds = { scallop, star, whelk }
			local tones = { 0xFF6FA5, Goo.GOLD, Goo.GRAPE, 0x2FD6C6, 0xFF7A59 }
			for i, p in
				{
					{ -98, -30, 19 },
					{ -78, -52, 13 },
					{ -58, -84, 14 },
					{ 100, -34, 21 },
					{ 78, -44, 13 },
					{ 62, -86, 15 },
					{ 36, -72, 11 },
					{ -30, -78, 12 },
					{ 44, -28, 10 },
					{ -66, -2, 12 },
					{ 118, 4, 15 },
					{ -120, 4, 14 },
				}
			do
				local one = kinds[(i - 1) % 3 + 1](Shape, p[3], tones[i % 5 + 1])
				all:Add(
					one:Turn(0, i * 77 - 160, 0),
					p[1],
					sand(p[1], p[2]) + (if i % 3 == 0 then p[3] * 0.16 else 0.5),
					p[2]
				)
			end
			return { make.Craft.piece(all:Shade(), "SmoothPlastic", { reflectance = 0.07 }) }
		end,
	},
	["jelly/bay_hole"] = function(make)
		local Shape = make.Shape
		local dark = disc(Shape, 3, 24, 0x1B0B2A, function(a, k)
			return cos(a) * 9.6 * k, 0, sin(a) * 9.6 * k
		end)
		dark:Paint(function(x, _, z)
			return Shape.Colour.mix(0x0D0416, 0x53307A, (x * x + z * z) / 92)
		end)
		local ring = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * pi
			ring[i + 1] = { cos(a) * 10.4, 0.8, sin(a) * 10.4 }
		end
		local out =
			Shape.tube(ring, 2, { closed = true, sides = 9, smooth = 1, colour = 0xE4EEFF, soft = 180 })
				:Scale(1, 0.8, 1)
		for i = 0, 2 do -- a cross one can slip between
			out:Add(
				Shape.tube(
					{ { -9.5, 0, 0 }, { 0, 0.5, 0 }, { 9.5, 0, 0 } },
					0.75,
					{ sides = 7, smooth = 2, colour = 0xC4D2EE, soft = 180 }
				):Turn(0, i * 60, 0),
				0,
				0.7,
				0
			)
		end
		out:Add(Shape.ball(3.6, 2):Paint(0xE4EEFF), 0, 1, 0)
		-- A chain that has lost its plug.
		for i = 0, 10 do
			local a, r = 0.35 + i * 0.1, 11.5 + i * 1.5
			out:Add(
				Shape.ball(if i % 2 == 0 then 1.9 else 1.3, 2):Paint(0xFFCF4D):Soft(180),
				cos(a) * r,
				0.9 + 0.7 * math.max(0, 1 - i / 3),
				sin(a) * r
			)
		end
		return {
			make.Craft.piece(dark, "SmoothPlastic"),
			make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.18 }),
		}
	end,
	["jelly/bay_water"] = function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local sea = disc(Shape, 9, 56, SEA, function(a, k)
			local r = 20 * k * (1 + 0.008 * sin(a * 9))
			return cos(a) * r, 0.16 * sin(a * 4 + k * 11) * k, sin(a) * r
		end)
		sea:Paint(function(x, _, z)
			local r = sqrt(x * x + z * z) / 20
			local arm = 0.5 + 0.5 * sin(math.atan2(z, x) * 4 + r * 9)
			return mix(mix(DEEP, SEA, math.min(1, r * 1.3)), LIGHT, 0.7 * arm ^ 3 + 0.25 * r ^ 4)
		end)
		return { make.Craft.piece(sea, "SmoothPlastic", { reflectance = 0.14 }) }
	end,
	["jelly/foam_puff"] = function(make)
		local Shape = make.Shape
		local foam = Shape.puff({
			{ 0, 1.6, 0, 3 },
			{ 3.6, 1, 0.8, 2.2 },
			{ -3.4, 1.1, -0.6, 2.3 },
			{ 1.2, 0.9, 2.8, 2 },
			{ -1.4, 0.9, -2.7, 2 },
			{ 0.6, 3.2, 0.3, 1.9 },
		}, { detail = 5, blend = 0.5, colour = FOAM })
		foam:Paint(function(_, y)
			return Shape.Colour.mix(0xA9E6FA, FOAM, math.clamp((y + 0.6) / 2.6, 0, 1))
		end)
		return { make.Craft.piece(foam:Soft(180), "SmoothPlastic") }
	end,
	["jelly/sea_tub"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			-- Enamel, coral outside and white within, longer than wide, and higher at the back where one leans.
			local tub = Shape.lathe({
				{ 0, 1.5 },
				{ 3.6, 1.6 },
				{ 6.2, 3.4 },
				{ 7.4, 6.4 },
				{ 7.7, 9.4 },
				{ 7, 9.4 },
				{ 6.6, 7.2 },
			}, { sides = 20, smooth = 2, colour = 0xFF6F91, soft = 180, open = true })
			tub:Paint(function(x, y, z, _, _, _, tone)
				return if y > 9.1 or sqrt(x * x + z * z) < 7.1 and y > 7
					then FOAM
					else mix(0xE9447A, tone, y / 7)
			end)
			tub:Scale(1.5, 1, 1)
			local rim = {}
			for i = 0, 25 do
				local a = i / 26 * 2 * pi
				rim[i + 1] = { cos(a) * 11.5, 9.7, sin(a) * 7.7 }
			end
			tub:Add(
				Shape.tube(rim, 0.95, { closed = true, sides = 8, smooth = 1, colour = FOAM, soft = 180 })
			)
			tub:Warp(function(x, y, z)
				return x, y + 1.7 * math.max(0, -x / 12) ^ 2 * math.max(0, y / 10), z
			end)
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local foot = Shape.tube(
						{ { 0, 4, 0 }, { 1.5, 2.6, 0 }, { 1.1, 1, 0 } },
						{ 1.1, 0.85, 0.9 },
						{ sides = 7, smooth = 2, colour = 0xFFC23D, soft = 180 }
					)
					for toe = -1, 1 do
						foot:Add(Shape.ball(V(1.5, 1.2, 1.1), 2):Paint(0xFFD766), 1.7, 0.6, toe * 0.9)
					end
					tub:Add(
						foot:Turn(0, if sx > 0 then -sz * 32 else 180 + sz * 32, 0),
						sx * 6.6,
						0,
						sz * 3.7
					)
				end
			end
			-- The tap at the low end, with a cross to turn; a drop hangs from it.
			tub:Add(Shape.tube({
				{ 13.6, 6, 0 },
				{ 13.8, 12.4, 0 },
				{ 12.6, 14.6, 0 },
				{ 10, 14.4, 0 },
				{ 9.4, 12.6, 0 },
			}, 0.75, { sides = 8, smooth = 3, colour = 0xFFC23D, soft = 180 }))
			tub:Add(Shape.ball(V(2.4, 1.3, 2.4), 2):Paint(0xFFD766), 13.8, 15.2, 0)
			for i = 0, 1 do
				tub:Add(
					Shape.tube(
						{ { -1.7, 0, 0 }, { 1.7, 0, 0 } },
						0.42,
						{ sides = 6, colour = 0xFFD766, soft = 180 }
					)
						:Turn(0, 45 + i * 90, 0),
					13.8,
					16.1,
					0
				)
			end
			tub:Add(Shape.ball(V(0.9, 1.4, 0.9), 2):Paint(LIGHT), 9.4, 11.2, 0)
			-- The chain hangs over the rim, and at its end what the hole is missing.
			for i = 0, 8 do
				local k = i / 8
				tub:Add(
					Shape.ball(if i % 2 == 0 then 0.85 else 0.6, 1):Paint(0xFFD766):Soft(180),
					3 + 1.2 * k,
					10.6 - 6.4 * k ^ 1.6,
					8.3 + 1 * sin(k * pi)
				)
			end
			tub:Add(
				Shape.lathe(
					{ { 0, 0.9 }, { 1.5, 0.8 }, { 1.9, 0 }, { 1.4, -0.9 }, { 0, -0.9 } },
					{ sides = 12, smooth = 1, colour = Goo.RED }
				):Turn(90, 0, 0),
				4.3,
				3,
				8.4
			)
			-- And a sea: it stands higher than the rim, with waves, and foam where it goes over.
			local sea = disc(Shape, 5, 22, SEA, function(a, k)
				local x, z = cos(a) * 10.8 * k, sin(a) * 7 * k
				return x, 9.7 + 0.9 * sin(x * 0.75 + z * 0.4) * (1 - k * k), z
			end)
			sea:Paint(function(x, y)
				return mix(DEEP, LIGHT, math.clamp((y - 9) / 1.6 + 0.12 * sin(x * 2), 0, 1))
			end)
			tub:Add(sea)
			for i = 0, 10 do
				local a = 0.5 + i * 0.52 + 0.2 * sin(i * 2.3)
				tub:Add(
					Shape.ball(V(2, 1.5, 2) * (1 + 0.45 * sin(i * 1.7)), 2):Paint(FOAM):Soft(180),
					cos(a) * 10.4,
					10.2,
					sin(a) * 6.8
				)
			end
			return { make.Craft.piece(tub:Shade(), "SmoothPlastic", { reflectance = 0.08 }) }
		end,
	},
	["jelly/whale_path"] = function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local path = Shape.sheet(1, 1, {
			cells = { 12, 42 },
			soft = 180,
			colour = 0xFF6A9A,
			at = function(u, v)
				local z = 102 - 198 * v
				local side = u * 2 - 1
				local half = Belly.half(z) :: number
				-- Plump, with a furrow along the middle, and it bends down over her lip.
				local up = 0.9 * (1 - side ^ 6) - 0.9 * math.max(0, 1 - math.abs(side) * 5)
				local lip = math.max(0, (z - 88) / 14)
				return side * half, Belly.DECK - 0.7 + up - 2 * lip * lip, z
			end,
		})
		path:Paint(function(x, _, z)
			local band = 0.5 + 0.5 * sin(z * 2 * pi / 14 + math.abs(x) * 0.05)
			return mix(mix(0xE8437F, 0xFF86AE, band), 0xFFC4D6, 0.5 * math.max(0, 1 - math.abs(x) / 9))
		end)
		return { make.Craft.piece(path, "SmoothPlastic", { reflectance = 0.05 }) }
	end,
}

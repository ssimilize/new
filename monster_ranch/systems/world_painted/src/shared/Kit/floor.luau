--[[
	What lies under the Painted Forest: the palette of the one who paints it, two hundred and fifty across as drawn, and she herself
	behind it. The way goes through the thumb hole. From below one sees wood and the paint that runs through; from above every
	colour of the world, each in one fat heap, and all of them are awake.
]]
local Beast = require(script.Parent.Parent.Beast)

local TAU = 2 * math.pi
local WOOD, DARK, LIGHT = 0xD9955A, 0x9C5A3C, 0xF2C48A
local HOLE = { z = 91, radius = 17 } -- also in client/Palette
local RIM = 124

-- How far the palette goes at an angle from the hole: a kidney, bitten where the fingers go.
local function edge(a: number): number
	local bite = math.exp(-((a - 0.62) / 0.24) ^ 2)
	return RIM * (1 + 0.05 * math.sin(a * 2 + 0.6) - 0.03 * math.cos(a * 3)) - 33 * bite
end

-- From the middle of the hole in the direction `turn` to the rim.
local function reach(turn: number): number
	local dx, dz = math.sin(turn), math.cos(turn)
	local r = HOLE.radius
	while r < 260 do
		local x, z = dx * r, HOLE.z + dz * r
		if math.sqrt(x * x + z * z) > edge(math.atan2(x, z)) then
			break
		end
		r += 1
	end
	return r
end

local function palette(make: any): any
	local Shape = make.Shape
	return Shape.sheet(1, 1, {
		cells = { 40, 7 },
		thick = 7,
		colour = WOOD,
		at = function(u, v)
			local turn = -u * TAU
			local far = HOLE.radius + (reach(turn) - HOLE.radius) * v ^ 1.35
			return math.sin(turn) * far, -3.5, HOLE.z + math.cos(turn) * far -- the lower side; its thickness goes up
		end,
	})
end

return {
	["painted/palette"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local out = palette(make)
			-- Wood: long lines that bend around a knot; worn and stained where paint was mixed.
			out:Paint(function(x, _, z, _, ny)
				local grain = math.sin(
					(x + 16 * math.sin(z * 0.016 + 1)) * 0.21 + 2 * math.noise(x * 0.02, z * 0.008, 3)
				)
				local tone = mix(WOOD, if grain > 0 then LIGHT else DARK, 0.42 * math.abs(grain) ^ 1.5)
				return if ny < -0.5
					then mix(tone, 0xFFCF96, 0.3)
					elseif math.abs(ny) <= 0.5 then mix(tone, DARK, 0.35)
					else tone
			end)
			local late = Shape.new()
			-- Smears between the heaps, wide and flat, where two colours met.
			local list = {
				{ -30, 44, 58, 24, 0xFFD23E, 0xE4304A, 30 },
				{ 42, 8, 62, 26, 0x3E9BEA, 0xF7F3FF, -40 },
				{ -12, -48, 66, 26, 0x8A5BE0, 0xFF7FB6, 12 },
				{ 62, -40, 44, 22, 0x4CC86A, 0xFFE24A, 70 },
				{ -74, 30, 44, 20, 0xFF7A3C, 0xFFB6C8, -60 },
			}
			for n, row in list do
				-- A puddle, the second colour stirred into it, and what the brush has pulled out of both.
				for k, share in { 1, 0.62, 0.3 } do
					local points = {}
					for i = 0, 10 do
						local a = i / 11 * TAU
						local r = share * (1 + 0.16 * math.sin(a * 3 + n * 2 + k) + 0.1 * math.sin(a * 5 + n))
						points[i + 1] = { math.cos(a) * row[3] * 0.44 * r, math.sin(a) * row[4] * 0.72 * r }
					end
					late:Add(
						Shape.slab(
							points,
							0.9,
							{ puff = 0.5, rings = 1, colour = if k == 2 then row[6] else row[5] }
						)
							:Turn(90, 0, 0)
							:Turn(0, row[7] + 16 * (k - 1), 0),
						row[1] + 2 * (k - 1),
						3.6 + 0.45 * (k - 1),
						row[2] + 1.6 * (k - 1)
					)
				end
			end
			-- A rim of wet paint around the hole, that runs down through it.
			for i = 0, 8 do
				local a = i / 9 * TAU
				local tone = ({ 0xFF5A3C, 0xFF9A2E, 0xFFD23E, 0x62C95A, 0x3E9BEA, 0x8A6BE0 })[i % 6 + 1]
				late:Add(Shape.tube({
					{ math.sin(a) * (HOLE.radius + 5), 4, HOLE.z + math.cos(a) * (HOLE.radius + 5) },
					{ math.sin(a) * (HOLE.radius - 0.4), 3.4, HOLE.z + math.cos(a) * (HOLE.radius - 0.4) },
					{ math.sin(a) * (HOLE.radius - 1.6), -4, HOLE.z + math.cos(a) * (HOLE.radius - 1.6) },
					{
						math.sin(a) * (HOLE.radius - 1),
						-11 - 5 * (i % 3),
						HOLE.z + math.cos(a) * (HOLE.radius - 1),
					},
				}, function(t)
					return if t < 0.5 then 4.6 - 1.6 * t else 2.6 + 2.2 * (t - 0.5)
				end, { sides = 6, smooth = 1, cap = "round", colour = tone, soft = 180 }))
			end
			out:Shade({ top = 0.06, bottom = 0, hollow = 0.3, contact = 0.25, fall = 0, under = 0.3 })
			late:Soft(180)
			return {
				make.Craft.piece(out, "SmoothPlastic", { tile = "painted", unit = 60 }),
				make.Craft.piece(late, "SmoothPlastic", { tile = "painted", unit = 40, reflectance = 0.06 }),
			}
		end,
	},

	-- A heap of paint, straight from the tube: a turn and a half and a tip that falls over. Pale; the place gives it a colour. 40 wide.
	["painted/heap"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, -1 },
			{ 21, -1 },
			{ 23, 3 },
			{ 21, 8 },
			{ 17, 11 },
			{ 17.6, 14 },
			{ 15, 19 },
			{ 10.4, 22 },
			{ 10, 25 },
			{ 7, 30 },
			{ 2.6, 36 },
			{ 0, 38 },
		}, {
			sides = 20,
			smooth = 1,
			colour = 0xFFFFFF,
			soft = 180,
			wave = function(a, t)
				return 1 + 0.07 * math.sin(a * 6 + t * 9) * (1 - t)
			end,
			shift = function(t)
				local k = math.max(0, t - 0.7) / 0.3
				return 5 * k * k, 0
			end,
		})
		out:Paint(function(x, y, z, _, ny)
			local turn = math.sin(math.atan2(z, x) * 6 + y * 0.24)
			return Shape.Colour.mix(0xFFFFFF, 0xB9A6CC, math.clamp(0.34 - 0.3 * ny - 0.22 * turn, 0, 0.7))
		end)
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.14 }) }
	end,
	-- What a heap (or a drop, upside down) sees with. Lies on its front at +z.
	["painted/heap_face"] = function(make)
		local Shape, Faces = make.Shape, make.Craft.Faces
		local out = Shape.new()
		for _, side in { -1, 1 } do
			out:Add(
				Faces.eye(9.4, {
					side = side,
					sides = 12,
					iris = 0x3A2A5E,
					pupil = 0.8,
					lid = 0,
					skin = 0xFFFFFF,
					look = { 0, 0.3 },
				}):Turn(-14, side * 20, 0),
				side * 6.4,
				13.4,
				16.4
			)
		end
		out:Add(Faces.mouth(7, { kind = "laugh", tongue = 0xF2707C }):Turn(-10, 0, 0), 0, 6.6, 20.6)
		-- Inside the heap, so that a weak device has something to put there.
		out:Add(Shape.ball(6, 1):Paint(0xFFFFFF), 0, 12, 8)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- She who paints: her head looks over the edge. Eighty wide, faces +z, a beret.
	["painted/fox_head"] = {
		landmark = true,
		make = function(make)
			return Beast.painted(make, "fox", { strokes = 90 })
		end,
	},
	-- A paw in a dark sock, its toes at +z, the arm goes back and down. 34 wide.
	["painted/fox_paw"] = function(make)
		local Shape = make.Shape
		local sock = 0x7A4038
		local out = Shape.puff({
			{ 0, 0, 0, 12.4 },
			{ -11, -1.4, 10.5, 7.2 },
			{ 0, -0.6, 15, 7.8 },
			{ 11, -1.4, 10.5, 7.2 },
			{ 0, -4, -16, 10 },
			{ 0, -13, -32, 10.6 },
		}, { detail = 4, blend = 0.14, colour = sock })
		-- Her palm: whoever is waved at sees four pink cushions.
		for i = -1, 1 do
			out:Add(
				Shape.ball(Vector3.new(8, 4, 9), 2):Paint(0xFF9DB0):Soft(180),
				i * 11,
				if i == 0 then -6.8 else -7,
				if i == 0 then 16 else 11.5
			)
		end
		out:Add(Shape.ball(Vector3.new(15, 5, 12), 2):Paint(0xFF9DB0):Soft(180), 0, -10.6, 1)
		return make.Craft.painted(out, {
			unit = 34,
			strokes = 24,
			size = 0.3,
			thin = 0.7,
			cells = { 2, 4 },
			drips = 0,
			base = sock,
			tones = { 0x4E2836, 0x743C3C, 0x9C5A48, 0xD08A62 },
			accents = { 0xF47A2C },
			flow = function(_, y)
				return 0, 0.3, if y < -8 then 0.6 else 1
			end,
		})
	end,

	-- The skin of paint in the hole, before somebody goes through it: all colours in one turn. 35 across, lies flat.
	["painted/film"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, 0.4 },
			{ 4, 0.4 },
			{ 8, 0.4 },
			{ 12, 0.3 },
			{ 16.8, 0 },
			{ 12, -0.4 },
			{ 6, -0.5 },
			{ 0, -0.5 },
		}, { sides = 24, colour = 0xFFFFFF, soft = 180 })
		local tones = { 0xFF5A3C, 0xFFB02E, 0xFFE24A, 0x62C95A, 0x3E9BEA, 0x9A6BE0 }
		local c, f, x, z = out.c, out.f, out.x, out.z
		for i = 1, #c, 3 do
			local px = (x[f[i]] + x[f[i + 1]] + x[f[i + 2]]) / 3
			local pz = (z[f[i]] + z[f[i + 1]] + z[f[i + 2]]) / 3
			local turn = math.atan2(pz, px) / TAU + math.sqrt(px * px + pz * pz) * 0.034
			local tone = Shape.Colour.of(tones[math.floor(turn * 6) % 6 + 1])
			c[i], c[i + 1], c[i + 2] = tone, tone, tone
		end
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.14, transparency = 0.12 }) }
	end,
}

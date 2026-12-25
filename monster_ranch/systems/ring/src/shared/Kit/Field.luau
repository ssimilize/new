--[[
	The field of a fight: what flies out of the ground when somebody comes down on it, about 1 across, its middle at the origin; and
	what lies pressed around the two, `ring_lay`: one sheaf, 1 long along x, on the ground, bent like the circle it is a piece of.
	All of it in the colours of that ground. Eight fly at once and thirty sheaves lie there, so few triangles.
]]

local TAU = 2 * math.pi
local sin, cos, abs, max = math.sin, math.cos, math.abs, math.max

-- Eight to sixteen of them make a round: each is bent like the middle one of these circles, its hollow side (z) to the middle.
local function round(shape: any): any
	return shape:Warp(function(x, y, z)
		return x, y, z + 0.27 * x * x
	end)
end

-- One blade that lies on the ground along x and lifts its tip a little.
local function lying(Shape, long: number, thick: number, high: number, low: number, tip: number): any
	local blade = Shape.tube({
		{ 0, 0.01, 0 },
		{ long * 0.35, high, long * 0.05 },
		{ long * 0.72, high * 0.8, long * 0.14 },
		{ long, high * 0.35, long * 0.3 },
	}, function(t)
		return thick * (0.55 + 0.6 * sin(math.min(t * 1.5, 1) * math.pi)) * (1 - t * t * 0.95)
	end, { sides = 4, smooth = 1, soft = 180, flat = 0.4, colour = tip })
	return blade:Paint(function(x)
		return Shape.Colour.mix(low, tip, math.clamp(x / long, 0, 1))
	end)
end

-- A clod: earth below, a cap of grass on it, a few blades and a root that hangs out.
local function clod(flower: boolean): any
	return function(make)
		local Shape = make.Shape
		local earth = Shape.ball(Vector3.new(0.92, 0.72, 0.84), 2, 2.4)
			:Paint(0x9A6236)
			:Lumps(0.1, 0.42, if flower then 5 else 2)
		earth:Paint(0x7C4A2A, function(x, y, z)
			return sin(x * 13 + 1) * cos(z * 11) + y * 1.5 > 0.62
		end)
		local cap = Shape.ball(Vector3.new(1.02, 0.4, 0.94), 2, 2.4):Paint(0x57BF45):Lumps(0.08, 0.3, 4)
		earth:Add(cap, 0, 0.24, 0)
		for i = 1, 5 do
			local a = i / 5 * TAU + 0.4
			local long = 0.42 + 0.16 * (i % 3)
			local blade = Shape.tube(
				{ { 0, -0.05, 0 }, { 0.05, long * 0.6, 0 }, { 0.2, long, 0 } },
				function(t)
					return 0.075 * (1 - t * t * 0.95)
				end,
				{
					sides = 4,
					smooth = 1,
					soft = 180,
					flat = 0.5,
					colour = if i % 2 == 0 then 0x8CE056 else 0x3FA83C,
				}
			)
			earth:Add(blade:Turn(0, -math.deg(a), 0), cos(a) * 0.24, 0.38, sin(a) * 0.22)
		end
		earth:Add(Shape.tube({ { 0.1, -0.3, 0.1 }, { 0.2, -0.5, 0.16 }, { 0.14, -0.66, 0.24 } }, function(t)
			return 0.04 * (1 - 0.8 * t)
		end, { sides = 4, smooth = 1, colour = 0xE8C79A }))
		if flower then
			earth:Add(
				Shape.tube(
					{ { 0, 0.3, 0 }, { -0.06, 0.62, 0 }, { 0, 0.86, 0.04 } },
					0.035,
					{ sides = 4, smooth = 1, colour = 0x3FA83C }
				)
			)
			local head = Shape.new()
			for i = 1, 8 do
				local a = i / 8 * TAU
				head:Add(
					Shape.ball(Vector3.new(0.24, 0.13, 0.06), 1):Paint(0xFFFFFF):Turn(0, 0, math.deg(a)),
					cos(a) * 0.17,
					sin(a) * 0.17,
					0
				)
			end
			head:Add(Shape.ball(Vector3.new(0.17, 0.17, 0.12), 1):Paint(0xFF9E3D), 0, 0, 0.03)
			earth:Add(head:Turn(-28, 0, 0), 0, 0.9, 0.08)
		end
		return make.Craft.toon(
			earth,
			{ unit = 1, line = 0.045, strokes = 0, shine = false, seed = if flower then 4 else 2 }
		)
	end
end

local function trampled(chalk: boolean): any
	return function(make)
		local Shape = make.Shape
		local sheaf = Shape.new()
		for i = 1, if chalk then 9 else 11 do
			local side = (i - 6) / 5
			local tone = i % 4
			sheaf:Add(
				lying(
					Shape,
					0.72 + 0.14 * ((i * 5) % 4) / 3,
					0.04, -- flat: the lens looks along the ground, and whatever stands up there is a hedge
					0.022 + 0.012 * (i % 2),
					if tone == 0 then 0x3E9E3A else 0x2B7D3A,
					if tone == 0 then 0x9BE465 elseif tone == 1 then 0x3C9C41 else 0x348D3F
				),
				-0.5 + 0.1 * ((i * 3) % 4) / 3,
				0,
				side * 0.17 + (if chalk then 0.06 else 0)
			)
		end
		if chalk then -- crumbly: three strokes, none as long or as wide as the next
			for i, stroke in { { -0.5, -0.17, 0.03 }, { -0.13, 0.2, 0.038 }, { 0.235, 0.5, 0.027 } } do
				local from, to, wide = stroke[1], stroke[2], stroke[3]
				sheaf:Add(Shape.tube({
					{ from, 0.012, -0.21 },
					{ from + (to - from) * 0.4, 0.016, -0.215 - 0.012 * (i % 2) },
					{ to, 0.012, -0.21 },
				}, function(t)
					return wide * (0.75 + 0.35 * sin(t * 9 + i * 2))
				end, { sides = 5, smooth = 2, soft = 180, flat = 0.3, colour = 0xFFF8E4 }))
			end
		end
		return { make.Craft.piece(round(sheaf), "SmoothPlastic") }
	end
end

return {
	["toon/ring_clod"] = clod(false),
	["toon/ring_clod_daisy"] = clod(true),

	["toon/ring_petal"] = function(make)
		local Shape = make.Shape
		local petal = Shape.slab(
			Shape.Outline.smooth({
				{ 0, -0.5 },
				{ 0.3, -0.12 },
				{ 0.36, 0.26 },
				{ 0.12, 0.48 },
				{ 0, 0.4 },
				{ -0.12, 0.48 },
				{ -0.36, 0.26 },
				{ -0.3, -0.12 },
			}, 2),
			0.09,
			{ puff = 0.05, colour = 0xFF8CC0 }
		)
		petal:Paint(0xFFC4DF, function(_, y)
			return y > 0.12
		end)
		return make.Craft.toon(petal, { unit = 1, line = 0.045, strokes = 0, shine = false })
	end,

	["toon/ring_blade"] = function(make)
		local Shape = make.Shape
		return make.Craft.toon(
			lying(Shape, 1, 0.13, 0.22, 0x2FA338, 0x8CE056):Move(-0.5, -0.1, 0),
			{ unit = 1, line = 0.035, strokes = 0, shine = false }
		)
	end,

	["toon/ring_pebble"] = function(make)
		local Shape = make.Shape
		local stone = Shape.ball(Vector3.new(0.78, 0.56, 0.66), 2, 2.5):Paint(0xB9B2D0):Lumps(0.09, 0.5, 7)
		return make.Craft.toon(stone, { unit = 1, line = 0.05, strokes = 1, seed = 3 })
	end,

	-- A drop of jelly, still round from flying.
	["jelly/ring_drop"] = function(make)
		local Shape = make.Shape
		local drop = Shape.lathe(
			{ { 0, 0.66 }, { 0.09, 0.44 }, { 0.3, 0.12 }, { 0.42, -0.14 }, { 0.3, -0.38 }, { 0, -0.47 } },
			{ sides = 10, soft = 180, colour = 0xFF7AC2 }
		)
		drop:Paint(0xFFB1DC, function(_, y)
			return y < -0.18
		end)
		drop:Add(Shape.ball(Vector3.new(0.1, 0.2, 0.06), 1):Paint(0xFFFFFF):Turn(0, 0, 18), -0.17, 0.06, 0.29)
		return { make.Craft.piece(drop, "SmoothPlastic", { shine = 0.35 }) }
	end,

	["jelly/ring_gum"] = function(make)
		local Shape = make.Shape
		local gum = Shape.ball(Vector3.new(0.8, 0.58, 0.8), 2, 3):Paint(0x7FE0C8)
		gum:Paint(0xB9F3E4, function(_, y)
			return y < -0.12
		end)
		gum:Add(
			Shape.ball(Vector3.new(0.22, 0.1, 0.06), 1):Paint(0xFFFFFF):Turn(-40, 0, 14),
			-0.14,
			0.2,
			0.24
		)
		return { make.Craft.piece(gum, "SmoothPlastic", { shine = 0.35 }) }
	end,

	-- A flock of stuffing.
	["plush/ring_fluff"] = function(make)
		local Shape = make.Shape
		local fluff = Shape.new()
		for i, b in
			{
				{ 0, 0, 0, 0.62 },
				{ 0.3, 0.1, 0.05, 0.42 },
				{ -0.28, 0.06, 0.1, 0.46 },
				{ 0.02, 0.27, -0.06, 0.42 },
				{ 0.06, -0.2, 0.18, 0.4 },
			}
		do
			fluff:Add(Shape.ball(b[4], 2):Paint(if i % 2 == 0 then 0xFFFFFF else 0xFFF1E0), b[1], b[2], b[3])
		end
		return { make.Craft.piece(fluff:Lumps(0.05, 0.2, 3), "Snow") }
	end,

	["plush/ring_button"] = function(make)
		local Shape = make.Shape
		local button = Shape.lathe({
			{ 0, 0.05 },
			{ 0.3, 0.05 },
			{ 0.36, 0.13 },
			{ 0.46, 0.12 },
			{ 0.5, 0 },
			{ 0.44, -0.1 },
			{ 0, -0.1 },
		}, { sides = 14, soft = 40, colour = 0x5BB8F0 })
		for _, side in { -1, 1 } do
			button:Add(
				Shape.tube(
					{ { side * 0.13, 0.06, -0.13 }, { 0, 0.13, 0 }, { -side * 0.13, 0.06, 0.13 } },
					0.035,
					{ sides = 4, smooth = 1, colour = 0xFFF6E0 }
				)
			)
		end
		return { make.Craft.piece(button:Turn(62, 0, 0), "SmoothPlastic", { shine = 0.1 }) }
	end,

	-- Grass laid down by somebody who has turned on the spot: trampled, so darker than the meadow, a light blade here and there, all the
	-- same way round. At the edge somebody has drawn a line of chalk on it.
	["toon/ring_lay"] = trampled(false),
	["toon/ring_edge"] = trampled(true),

	-- Jelly that has been pushed outwards: a soft wave with light on its back.
	["jelly/ring_lay"] = function(make)
		local Shape = make.Shape
		local wave = Shape.new()
		for row = 0, 2 do
			local long = 1 - row * 0.14
			wave:Add(
				Shape.tube({
					{ -long / 2, 0, 0 },
					{ -long / 5, 0.012, -0.03 },
					{ long / 5, 0.012, -0.03 },
					{ long / 2, 0, 0 },
				}, function(t)
					return 0.026 * sin((0.08 + 0.84 * t) * math.pi)
				end, {
					sides = 6,
					smooth = 2,
					soft = 180,
					flat = 0.55,
					colour = if row == 1 then 0xD9FFF4 else 0x8FE6D2,
				}),
				0,
				0,
				(row - 1) * 0.1
			)
		end
		return { make.Craft.piece(round(wave), "SmoothPlastic", { shine = 0.3 }) }
	end,

	-- A round braided rug, rolled out circle by circle: three cords of felt over and under each other. Rose, cream and blue, because the
	-- ground here is of any colour: two pale threads on a cream patch were not to be seen in Studio (24 December 2026).
	["plush/ring_lay"] = function(make)
		local Shape = make.Shape
		local braid = Shape.new()
		for i, colour in { 0xE2568C, 0xFFF3DA, 0x5FB4E6 } do
			local points = {}
			for n = 0, 8 do
				local u = n / 8
				local a = (u + i / 3) * TAU
				-- Its ends dive, so that the next piece begins on top of them.
				local dive = 0.05 * max(0, abs(u - 0.5) * 2 - 0.86) / 0.14
				points[n + 1] = { u - 0.5, 0.016 + 0.018 * sin(2 * a) - dive, 0.075 * sin(a) }
			end
			braid:Add(
				Shape.tube(points, 0.046, { sides = 5, smooth = 1, soft = 180, flat = 0.6, colour = colour })
			)
		end
		return { make.Craft.piece(round(braid), "Fabric") }
	end,
}

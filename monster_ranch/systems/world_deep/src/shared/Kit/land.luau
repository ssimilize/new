--[[
	The bottom of the Midnight Sea, and what lies on it.
		ray          a piece of the floor: a ray as wide as a room. From below every ray smiles; this one really does. 40 across, lies flat
		ray_gone     what stays when somebody has flown through it: a ring of bubbles
		coral        a bush of coral whose tips glow, 26 high
		vent         a chimney of the sea floor that breathes bubbles and enjoys it, 34 high
		reef         a rock with a small town of shells in it, lit windows; 60 wide, for near and far
		kelp         three ribbons of kelp, 60 high, that hold small lights
		clam         a clam that shows its pearl, 20 wide
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Glow = require(script.Parent.Parent.Glow)

local TAU = 2 * math.pi

local function ray(make)
	local Shape = make.Shape
	local line = Shape.Outline.smooth({
		{ 0, 15 },
		{ 5, 14.4 },
		{ 9, 10 },
		{ 16, 5 },
		{ 21, -1.6 },
		{ 14, -4 },
		{ 7, -10 },
		{ 2.4, -13.4 },
		{ 0, -14 },
		{ -2.4, -13.4 },
		{ -7, -10 },
		{ -14, -4 },
		{ -21, -1.6 },
		{ -16, 5 },
		{ -9, 10 },
		{ -5, 14.4 },
	}, 3)
	local out = Shape.slab(line, 3, { puff = 1.7, rings = 3, colour = Glow.CREAM })
	out:Paint(function(x, y, z)
		if z > -0.4 then
			-- The belly: cream, a rosy rim.
			local far = math.sqrt((x / 19) ^ 2 + (y / 14) ^ 2)
			return Shape.Colour.mix(0xFFF9EE, 0xF7A8C0, math.clamp(far * 1.5 - 0.75, 0, 0.8))
		end
		return Shape.Colour.mix(0x2A5AA8, 0x1B3C78, math.clamp(math.abs(x) / 18, 0, 1))
	end)
	-- The tips of its wings are bent down, as if it waved.
	out:Warp(function(x, y, z)
		return x, y, z - math.max(0, math.abs(x) - 8) ^ 1.6 * 0.09
	end)
	Glow.lit(out, { deep = 0.45 })
	local body = out:Clone()
	local more = Shape.new()
	Glow.face(Shape, body, more, {
		size = 2.7,
		apart = 3.4,
		y = 9,
		mouth = "sing",
		wide = 4.6,
		low = 2.6,
		iris = 0x2A8CD8,
		points = 20,
		lift = 0.16,
	})
	-- Gills, five on each side.
	for side = -1, 1, 2 do
		for i = 0, 3 do
			Glow.on(
				body,
				Glow.line(Shape, { { -0.9, 0.2 }, { 0.9, -0.2 } }, 0.4, 0xE8A0B4):Turn(0, 0, side * -18),
				side * (4.4 - i * 0.3),
				0.4 - i * 1.7,
				more,
				0.12
			)
		end
	end
	more:Add(Glow.lit(
		Shape.tube({ { 0, -13, -0.4 }, { 1, -19, -0.8 }, { -1, -26, -0.4 } }, function(t)
			return 0.9 - 0.7 * t
		end, { sides = 7, smooth = 3, colour = 0x2A5AA8 }),
		{ deep = 0.4 }
	))
	-- Lights on its back, for the world above.
	for i = 0, 11 do
		local a = i / 12 * TAU
		local x, y = math.cos(a) * 9, 1 + math.sin(a) * 6.4
		more:Add(
			Glow.disc(Shape, 1.3, 1.3, Glow.AQUA, 8):Turn(0, 180, 0),
			x,
			y,
			-2.6 - math.max(0, math.abs(x) - 8) ^ 1.6 * 0.09
		)
	end
	-- Lies flat, its face down, its head the way one flies.
	return Glow.with(make, out:Add(more):Turn(90, 0, 0))
end

local function gone(make)
	local Shape = make.Shape
	local out = Shape.new()
	for i = 0, 17 do
		local a = i / 18 * TAU
		local r = 17 + (i * 7 % 5) * 0.9
		local size = 2.2 + (i * 5 % 4) * 1.1
		local bubble = Shape.ball(size, 2):Soft(180)
		bubble:Paint(function(_, _, _, nx, ny)
			return Shape.Colour.mix(0x7FD8EC, 0xF2FFFF, math.clamp(0.5 - nx * 0.4 + ny * 0.5, 0, 1))
		end)
		out:Add(bubble, math.cos(a) * r, math.sin(a) * r, (i * 3 % 4) - 1.5)
	end
	return Glow.with(make, out:Calm(0.95):Turn(90, 0, 0))
end

local function coral(make)
	local Shape = make.Shape
	local out, light = Shape.new(), Shape.new()
	local function branch(
		x: number,
		y: number,
		z: number,
		lean: number,
		turn: number,
		long: number,
		thick: number,
		depth: number
	)
		local dx, dz = math.cos(turn) * math.sin(lean), math.sin(turn) * math.sin(lean)
		local ex, ey, ez = x + dx * long, y + math.cos(lean) * long, z + dz * long
		out:Add(
			Shape.tube(
				{ { x, y, z }, { (x + ex) / 2 + dz, (y + ey) / 2, (z + ez) / 2 - dx }, { ex, ey, ez } },
				function(t)
					return thick * (1 - 0.35 * t)
				end,
				{ sides = 5, smooth = 2, colour = Shape.Colour.mix(0xE0508C, 0xFF9AB8, 1 - depth / 3) }
			)
		)
		if depth == 0 then
			light:Add(
				Shape.ball(thick * 2.5, 1)
					:Soft(180)
					:Paint(if (x * 3 + z) % 2 < 1 then Glow.AQUA else Glow.LIME),
				ex,
				ey,
				ez
			)
			return
		end
		for i = 0, 1 do
			branch(
				ex,
				ey,
				ez,
				lean * 0.6 + 0.42 + 0.12 * i,
				turn + (i * 2 - 1) * 1.1 + depth,
				long * 0.74,
				thick * 0.66,
				depth - 1
			)
		end
	end
	for i = 0, 3 do
		branch(0, 0, 0, 0.16 + 0.2 * (i % 2), i / 4 * TAU + 0.4, 9 - i, 1.7, 2)
	end
	Glow.lit(out, { deep = 0.5 })
	-- A small face at its foot, where a snail lives.
	local stone = Shape.ball(Vector3.new(11, 6, 9), 4):Paint(Glow.ROCK):Soft(180)
	Glow.lit(stone, { deep = 0.5 })
	local skin = stone:Clone()
	Glow.face(Shape, skin, stone, {
		size = 1.4,
		apart = 1.8,
		y = 0.6,
		mouth = "cat",
		wide = 1.6,
		low = 1.1,
		points = 12,
		iris = 0x6C4AD0,
	})
	out:Add(stone, 0, 0.6, 1)
	return Glow.pieces(make, out, light)
end

local function vent(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -2 },
		{ 9.4, -2 },
		{ 8.4, 3 },
		{ 6, 12 },
		{ 5, 22 },
		{ 5.8, 27, true },
		{ 4.2, 27.4, true },
		{ 3, 23 },
		{ 0, 22 },
	}, {
		sides = 16,
		smooth = 2,
		colour = Glow.ROCK,
		wave = function(angle: number, share: number)
			return 1 + 0.1 * math.sin(angle * 3 + share * 9) * (1 - share)
		end,
		shift = function(share: number)
			return 1.6 * math.sin(share * 4), 0
		end,
	})
	out:Paint(function(x, y, z)
		if y > 22.6 and x * x + z * z < 17 then
			return Glow.LAMP
		end
		return if math.floor(y / 3.4 + 0.6 * math.sin(math.atan2(z, x) * 2)) % 2 == 0
			then 0x4A6E94
			else 0x5E86A8
	end)
	Glow.lit(out, { deep = 0.55 })
	local body = out:Clone()
	Glow.face(
		Shape,
		body,
		out,
		{ size = 2.4, apart = 2.4, y = 15, eyes = "happy", mouth = "oh", wide = 2.4, low = 3, points = 14 }
	)
	for i, b in { { 1, 31, 0, 4 }, { -1.6, 36, 1, 3 }, { 1.4, 40, -0.6, 2.2 } } do
		local bubble = Shape.ball(b[4], 3):Soft(180)
		bubble:Paint(function(_, _, _, nx, ny)
			return Shape.Colour.mix(0x7FD8EC, 0xF2FFFF, math.clamp(0.5 - nx * 0.4 + ny * 0.5, 0, 1))
		end)
		out:Add(bubble:Calm(0.95), b[1] + i * 0.2, b[2], b[3])
	end
	return Glow.with(make, out)
end

local function snail(Shape: any, size: number, colour: any): any
	-- A shell like a tower, wound three times.
	local line = {}
	for i = 0, 22 do
		local t = i / 22
		local a = t * TAU * 2.6
		local r = (1 - t) * 0.62
		line[i + 1] = { math.cos(a) * r * size, t * size * 1.7, math.sin(a) * r * size }
	end
	local out = Shape.tube(line, function(t)
		return size * (0.52 * (1 - t) + 0.06)
	end, { sides = 8, smooth = 1, colour = colour })
	return Glow.lit(out, { deep = 0.5 })
end

local function reef(make)
	local Shape = make.Shape
	local out = Glow.lit(
		Shape.isle(29, 30, { top = Glow.SAND, side = Glow.ROCK, seed = 7, sides = 18 }),
		{ deep = 0.55 }
	)
	local light = Shape.new()
	for i, h in
		{
			{ -14, 4, 12, 0xF08AA8 },
			{ 2, -6, 17, 0x8E7AE8 },
			{ 15, 5, 11, 0xFFB45E },
			{ -3, 13, 7, 0x5FCBC0 },
		}
	do
		out:Add(snail(Shape, h[3], h[4]), h[1], 3, h[2])
		-- A round door and a window, both lit: somebody is at home.
		light:Add(
			Glow.disc(Shape, h[3] * 0.5, h[3] * 0.62, Glow.LAMP, 14),
			h[1],
			3 + h[3] * 0.36,
			h[2] + h[3] * 1.13
		)
		light:Add(
			Glow.disc(Shape, h[3] * 0.26, h[3] * 0.26, 0xFFF2B4, 10),
			h[1] + h[3] * 0.24 * (i % 2 * 2 - 1),
			3 + h[3] * 1.05,
			h[2] + h[3] * 0.78
		)
	end
	-- Weed at the edge, and a stair of small shells.
	for i = 0, 6 do
		local a = i * 0.9 + 0.3
		local x, z = math.cos(a) * 23, math.sin(a) * 23
		local ribbon = Shape.tube(
			{ { x, 0, z }, { x + 2, 7, z }, { x - 1, 13, z + 1 }, { x + 1.6, 18 + i % 3 * 3, z } },
			function(t)
				return 1.2 * (1 - 0.7 * t)
			end,
			{ sides = 5, smooth = 2, colour = Glow.KELP }
		)
		out:Add(Glow.lit(ribbon, { deep = 0.5 }))
	end
	return Glow.pieces(make, out, light)
end

local function kelp(make)
	local Shape = make.Shape
	local out, light = Shape.new(), Shape.new()
	for k = 0, 2 do
		local bx, bz = (k - 1) * 6, (k % 2) * 5
		local high = 58 - k * 9
		local function at(t: number): (number, number, number)
			return bx + 4 * math.sin(t * 6 + k * 2) * t, t * high, bz + 2.6 * math.cos(t * 5 + k)
		end
		local line = {}
		for i = 0, 10 do
			local x, y, z = at(i / 10)
			line[i + 1] = { x, y, z }
		end
		out:Add(Shape.tube(line, function(t)
			return 0.8 * (1 - 0.6 * t)
		end, { sides = 5, smooth = 1, colour = 0x2A8A70 }))
		for i = 1, 11 do
			local x, y, z = at(i / 11.5)
			local side = if i % 2 == 0 then 1 else -1
			local leaf = Shape.slab(
				Shape.Outline.smooth({ { 0, 0.9 }, { 5, 2.2 }, { 10, 0.4 }, { 5, -1.4 }, { 0, -0.7 } }, 2),
				0.5,
				{ colour = if i % 3 == 0 then 0x5CC79A else Glow.KELP }
			)
			leaf:Turn(i * 17, 0, 24)
			if side < 0 then
				leaf:Mirror("x")
			end
			out:Add(leaf, x, y, z)
			if i % 3 == 1 then
				light:Add(
					Shape.ball(1.7, 2):Paint(if k == 1 then Glow.PINK else Glow.AQUA),
					x - side * 1.2,
					y + 0.6,
					z
				)
			end
		end
	end
	return Glow.pieces(make, Glow.lit(out, { deep = 0.5 }), light)
end

local function clam(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function half(tint: any, inner: any): any
		local lines = 16
		local one = Shape.lathe(
			{ { 0, 0 }, { 6, 0.7 }, { 9.6, 3.6, true }, { 9, 3.8, true }, { 5.6, 1.8 }, { 0, 1.2 } },
			{
				sides = 32,
				smooth = 1,
				colour = tint,
				wave = function(angle: number, share: number)
					return 1
						+ 0.05 * math.cos(angle * lines) * math.clamp(1 - math.abs(share - 0.5) * 2, 0, 1)
				end,
			}
		)
		one:Paint(function(x, y, z, _, ny)
			return if ny > 0.2 and y > 1 and x * x + z * z < 84 then inner else tint
		end)
		return one
	end
	out:Add(Glow.lit(half(0x8E7AE8, 0xFFC4D8), { deep = 0.5 }))
	out:Add(Glow.lit(half(0xA08CF4, 0xFFC4D8):Turn(180, 0, 0):Turn(-62, 0, 0), { deep = 0.5 }), 0, 12.4, -5.4)
	-- Eyes on the upper shell, the pearl on its tongue: it shines, and she is proud of it.
	for side = -1, 1, 2 do
		out:Add(Glow.eye(Shape, 2.6, { iris = 0xE8607A, points = 14 }):Turn(-10, 0, 0), side * 3.2, 14, 1)
	end
	local tongue = Shape.ball(Vector3.new(11, 2.6, 10), 4):Paint(Glow.TONGUE):Soft(180)
	out:Add(Glow.lit(tongue, { deep = 0.4 }), 0, 2.4, 1)
	return Glow.pieces(make, out, Shape.ball(6, 5):Paint(0xFFF6EC):Soft(180):Move(0, 6, 1.6))
end

return Far.Recipes({
	["deep/ray"] = { landmark = true, make = ray },
	["deep/ray_gone"] = { landmark = true, make = gone },
	["deep/coral"] = { landmark = true, make = coral },
	["deep/vent"] = vent,
	["deep/reef"] = { landmark = true, make = reef },
	["deep/kelp"] = { landmark = true, make = kelp },
	["deep/clam"] = clam,
}, { "deep/ray", { "deep/coral", 0.018 }, { "deep/reef", 0.018 }, { "deep/kelp", 0.014 }, "deep/clam" }, {
	["deep/vent"] = 0.005,
	["deep/coral"] = 0.004,
	["deep/reef"] = 0.004,
	["deep/kelp"] = 0.004,
	["deep/ray"] = 0.003,
})

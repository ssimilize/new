--[[
	The giant of the Midnight Sea: an anglerfish, all mouth and teeth, who is afraid of the dark. Pieces for client/Angler.luau, front +z,
	0 = the middle of his body:
		angler                   head, back and tail, 29 wide, reaching from z = -31 to 13; below it is flat: the roof of his mouth, with teeth
		angler_jaw               the lower jaw with its large teeth and the tongue. It turns around (0, -4, -8), which is its own 0
		angler_scared, _glad     his eyes: as large as plates with tiny pupils and brows of worry; or large and dark and wet
		angler_fin               the left fin (+x), its root at 0; the right one is the same turned by half a circle
		lamp, lamp_off           what other anglerfish have a lure for: a bedside lamp with a shade and a cord to pull; 0 = where it grows
		nightcap                 striped, its tassel hanging down at the right; 0 = where it sits
		plush                    the whale he sleeps with, 9 long
		bed                      his bed: an open shell, 54 wide, with a cushion; he lies with his middle at y = 21
		quilt                    his blanket, sewn from pieces, over his chin; same 0 as the bed
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Glow = require(script.Parent.Parent.Glow)
local Skin = require(script.Parent.Parent.Skin)

local TAU = 2 * math.pi

local HEAD = Skin.field({
	{ 0, 2, -2, 13 },
	{ 0, 6, 2, 10.6 },
	-- Cheeks, and the sockets of his eyes.
	{ -8, -1, 4, 6.4 },
	{ 8, -1, 4, 6.4 },
	{ -6.6, 7.6, 7, 5 },
	{ 6.6, 7.6, 7, 5 },
	-- The lip above.
	{ -6, -2.4, 9, 3.4, 6, -2.4, 9, 3.4 },
	-- He gets thin towards the tail.
	{ 0, 1, -12, 8, 0, 1.6, -25, 2 },
}, 1.4)

local JAW = Skin.field({
	{ 0, -5, 0, 11.4 },
	{ 0, -5.6, 6, 9.6 },
	{ -6.4, -4.6, 5, 6.8 },
	{ 6.4, -4.6, 5, 6.8 },
	-- The lip below, further forward than the one above.
	{ -7, -5, 11.4, 3.2, 7, -5, 11.4, 3.2 },
}, 1.3)

-- Plum on the back, coral on the face, peach where it is soft; and a pattern of large spots.
local function coat(Shape: any, x: number, y: number, z: number): number
	local mix = Shape.Colour.mix
	local front = math.clamp(0.5 + z * 0.05 - y * 0.035, 0, 1)
	local base = mix(Glow.PLUM, Glow.CORAL, front)
	base = mix(base, Glow.PEACH, math.clamp((-y - 1) * 0.07 + (z - 8) * 0.06, 0, 0.75))
	local spot = math.sin(x * 0.52 + 0.8) * math.cos(y * 0.5 - z * 0.2) + 0.5 * math.sin(z * 0.45 + 1)
	return if spot > 0.86 and y > -2 then mix(base, Glow.PLUM, 0.55) else base
end

-- A tooth: a cone with a round tip, a little bent. Its root at 0, upwards.
local function tooth(Shape: any, high: number, wide: number): any
	return Shape.lathe(
		{ { wide, -0.8 }, { wide * 0.86, high * 0.4 }, { wide * 0.42, high * 0.86 }, { 0, high } },
		{
			sides = 7,
			smooth = 1,
			colour = 0xFFFBEA,
			shift = function(share: number)
				return 0, -0.5 * share * share
			end,
		}
	)
end

local function angler(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, HEAD, { detail = 11, centre = { 0, 2, 0 }, reach = 36, colour = Glow.CORAL })
	out:Paint(function(x, y, z)
		return coat(Shape, x, y, z)
	end)
	-- Below it is cut off: the roof of the mouth.
	out:Warp(function(x, y, z)
		local edge = -3.6 + math.max(0, -z - 9) * 0.5
		return x, if y < edge and z > -16 then edge + (y - edge) * 0.06 else y, z
	end)
	out:Paint(function(_, y, z, _, ny, _, old)
		return if z > -8 and y < -3.5 and ny < -0.55 then Shape.Colour.of(Glow.MOUTH) else old
	end)
	Glow.lit(out, { deep = 0.5, calm = 0.6 })
	local body = out:Clone()
	local more = Shape.new()
	-- Teeth above: eight, none like the other.
	for i, high in { 3.4, 4.6, 3, 3.8, 3.4, 5, 3, 3.6 } do
		local x = (i - 4.5) * 2.7
		local z = 11.2 - x * x * 0.045
		more:Add(
			Glow.lit(tooth(Shape, high, 1.05):Turn(180, 0, (i % 3 - 1) * 7), { deep = 0.35 }),
			x,
			-3.2,
			z
		)
	end
	-- Two nostrils, a fin along the back like the comb of a cock, a tail like a fan.
	for side = -1, 1, 2 do
		Glow.on(body, Glow.disc(Shape, 1.1, 1.7, Glow.PLUM, 10), side * 1.7, 2.6, more, 0.12)
	end
	local comb = Shape.slab(
		Shape.Outline.smooth({
			{ -14, -1 },
			{ 3, -1 },
			{ 3.6, 3 },
			{ 0.6, 2.6 },
			{ -1.4, 6 },
			{ -4.4, 4 },
			{ -7, 7 },
			{ -9.4, 3.8 },
			{ -13, 4.4 },
		}, 2),
		1.4,
		{ puff = 0.7, colour = Glow.AQUA }
	)
	more:Add(Glow.lit(comb, { deep = 0.5 }):Turn(0, -90, 0):Turn(14, 0, 0), 0, 11.6, -7.6)
	local fan = Shape.slab(
		Shape.Outline.smooth({
			{ 0, 1.6 },
			{ -4, 5 },
			{ -9, 8 },
			{ -7.4, 3.4 },
			{ -9.6, 0 },
			{ -7.4, -3.4 },
			{ -9, -8 },
			{ -4, -5 },
			{ 0, -1.6 },
		}, 3),
		1.5,
		{ puff = 0.8, colour = Glow.CORAL }
	)
	fan:Paint(function(x)
		return Shape.Colour.mix(Glow.PLUM, Glow.AQUA, math.clamp(-x * 0.12 - 0.1, 0, 1))
	end)
	more:Add(Glow.lit(fan, { deep = 0.5 }):Turn(0, -90, 0), 0, 1.6, -24)
	-- Small lights in two rows along his sides: he shines a little himself, and does not know it.
	for side = -1, 1, 2 do
		for i = 0, 4 do
			local a = 40 + i * 17
			local dot = Shape.ball(1.5 - i * 0.16, 2):Paint(Glow.AQUA)
			local r = 13.6 - i * 0.7
			more:Add(
				dot,
				side * math.sin(math.rad(a)) * r * 1.02,
				0.6 + i * 0.6,
				math.cos(math.rad(a)) * r - 1
			)
		end
	end
	return Glow.with(make, out, more)
end

local function jaw(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, JAW, { detail = 9, centre = { 0, -6, 2 }, reach = 24, colour = Glow.CORAL })
	out:Paint(function(x, y, z)
		return coat(Shape, x, y, z)
	end)
	out:Warp(function(x, y, z)
		return x, if y > -4.4 then -4.4 + (y + 4.4) * 0.06 else y, z
	end)
	out:Paint(function(x, y, z, _, ny, _, old)
		if y < -4.5 or ny < 0.55 then
			return old
		end
		local far = math.sqrt((x / 12.4) ^ 2 + ((z - 2.4) / 12.6) ^ 2)
		return if far < 0.92 then Shape.Colour.of(Glow.MOUTH) else old
	end)
	Glow.lit(out, { deep = 0.5, calm = 0.6 })
	local more = Shape.new()
	-- The tongue, with a groove.
	local tongue = Shape.ball(Vector3.new(11, 3.4, 13), 5):Paint(Glow.TONGUE):Soft(180)
	tongue:Paint(function(x)
		return Shape.Colour.mix(Glow.TONGUE, 0xD85A78, math.clamp(1 - math.abs(x) * 0.8, 0, 1))
	end)
	more:Add(Glow.lit(tongue, { deep = 0.35 }), 0, -4.2, 4.4)
	-- Large teeth, outside those above.
	for i, high in { 5.4, 7.4, 4, 6, 4.4, 8, 4.4, 6.4 } do
		local x = (i - 4.5) * 3.3
		local z = 13.6 - x * x * 0.052
		more:Add(
			Glow.lit(tooth(Shape, high, 1.35):Turn(4, 0, (i % 3 - 1) * 6 - x * 0.7), { deep = 0.35 }),
			x,
			-4.4,
			z
		)
	end
	out:Add(more)
	return Glow.with(make, out:Move(0, 4, 8))
end

local function eyes(glad: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for side = -1, 1, 2 do
			local ball = Shape.ball(9.4, 6):Paint(0xFFFDF2):Soft(180)
			Glow.lit(ball, { deep = 0.3 })
			local eye = ball:Clone()
			-- What sits in his head nobody sees.
			Glow.cull(eye, function(_, _, z)
				return z < -1.6
			end)
			if glad then
				Glow.on(
					ball,
					Glow.eye(Shape, 5.8, { iris = 0x1FA8C4, points = 24 }),
					-side * 0.7,
					-0.1,
					eye,
					0.1
				)
			else
				-- A ring of colour and a point in it.
				local iris = Glow.disc(Shape, 3.4, 3.6, 0x1FA8C4, 18)
				iris:Add(Glow.disc(Shape, 1.6, 1.8, Glow.INK, 14), 0, 0, 0.06)
				iris:Add(Glow.disc(Shape, 0.7, 0.7, 0xFFFFFF, 8), -0.5, 0.6, 0.12)
				Glow.on(ball, iris, -side * 1, 0.2, eye, 0.12)
			end
			-- The lid: a cap over the upper back of the ball.
			local lid = Shape.ball(10.3, 6):Paint(Glow.CORAL):Soft(180)
			Glow.cull(lid, function(_, y, z)
				return z > (if glad then 3.4 else 1.4) - y * 0.5 or z < -2.4 or y < -3.4
			end)
			eye:Add(Glow.lit(lid, { deep = 0.45 }):Turn(if glad then -8 else -20, 0, 0))
			out:Add(eye:Turn(0, side * 12, 0), side * 6.8, 7.8, 8.6)
			-- Brows: two thick strokes, raised in the middle when he worries.
			local brow = Shape.tube(
				{ { -3.4, -0.6, 0 }, { 0, 0.7, 0.5 }, { 3.4, -0.2, 0 } },
				0.85,
				{ sides = 6, smooth = 3, colour = Glow.PLUM }
			)
			out:Add(
				Glow.lit(brow, { deep = 0.35 }):Turn(0, side * 12, side * (if glad then 10 else -20)),
				side * 6.6,
				if glad then 13.4 else 14.6,
				11.2
			)
		end
		return Glow.with(make, out)
	end
end

local function fin(make)
	local Shape = make.Shape
	local out = Shape.slab(
		Shape.Outline.smooth({
			{ 0, 2.6 },
			{ 4, 4.6 },
			{ 9.4, 5.4 },
			{ 8.4, 2.6 },
			{ 10.8, 0.6 },
			{ 8.6, -1.6 },
			{ 9.4, -4.4 },
			{ 4.6, -4 },
			{ 0, -2.6 },
		}, 3),
		1.7,
		{ puff = 1, colour = Glow.CORAL }
	)
	out:Paint(function(x, y)
		local ray = math.abs(((math.atan2(y, x + 3) * 6) % 1) - 0.5) * 2
		local c = Shape.Colour.mix(Glow.CORAL, Glow.AQUA, math.clamp(x * 0.12 - 0.35, 0, 1))
		return if ray > 0.75 and x > 2 then Shape.Colour.mix(c, Glow.PLUM, 0.4) else c
	end)
	return Glow.with(make, Glow.lit(out, { deep = 0.5 }))
end

local function lamp(lit: boolean)
	return function(make)
		local Shape = make.Shape
		-- The stalk, like the neck of a swan.
		local out = Shape.tube(
			{ { 0, -2, 0 }, { 0, 7, 0.6 }, { 0, 13, 6 }, { 0, 12.4, 12.6 }, { 0, 9.6, 14 } },
			function(t)
				return 1.25 - 0.5 * t
			end,
			{ sides = 9, smooth = 4, colour = Glow.PLUM }
		)
		Glow.lit(out, { deep = 0.45 })
		-- The shade: cloth with a pattern of small fish, a fringe below.
		local shade = Shape.lathe(
			{ { 2.3, 4.4, true }, { 5.8, -2.4, true }, { 5.5, -2.4, true }, { 2, 4.2 } },
			{ sides = 22, colour = Glow.LAMP, open = true }
		):Outward()
		shade:Paint(function(x, y, z)
			local a = math.atan2(z, x)
			local hem = y < -1.5 or y > 3.7
			local bright =
				Shape.Colour.mix(0xFFB24A, 0xFFF0B0, math.clamp(0.75 - math.abs(y + 0.4) * 0.16, 0, 1))
			local dull = 0x6E6A94
			local dot = (math.floor(a / TAU * 14) + math.floor(y * 0.7)) % 3 == 0
			if lit then
				return if hem then 0xE8607A elseif dot then 0xFF9E54 else bright
			end
			return if hem then 0x5C3464 elseif dot then 0x5A5684 else dull
		end)
		if not lit then
			Glow.lit(shade, { deep = 0.5 })
		end
		local at = { 0, 5.4, 14.2 }
		for i = 0, 17 do
			local a = i / 18 * TAU
			out:Add(
				Shape.ball(Vector3.new(0.9, 1.5, 0.9), 1):Paint(if lit then 0xFFE9A0 else 0x5A5684),
				at[1] + math.cos(a) * 5.6,
				at[2] - 3,
				at[3] + math.sin(a) * 5.6
			)
		end
		-- The cord with a wooden bead: whoever pulls it decides about night and day.
		out:Add(Shape.tube({ { 2.4, 3, 15 }, { 2.7, -2.6, 15.4 } }, 0.17, { sides = 5, colour = Glow.CREAM }))
		out:Add(Glow.lit(Shape.ball(1.3, 3):Paint(0xE8607A), { deep = 0.3 }), 2.7, -3.2, 15.4)
		local bulb =
			Shape.ball(Vector3.new(4.4, 5, 4.4), 4):Paint(if lit then 0xFFF9DA else 0x56608E):Soft(180)
		if not lit then
			out:Add(Glow.lit(shade:Calm(0.8)), at[1], at[2], at[3])
			out:Add(bulb, at[1], at[2] - 0.8, at[3])
			return Glow.with(make, out)
		end
		-- The light shines through the cloth.
		local light = Shape.new()
		light:Add(shade, at[1], at[2], at[3])
		light:Add(bulb, at[1], at[2] - 0.8, at[3])
		return Glow.pieces(make, out, light)
	end
end

local function nightcap(make)
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, -1, 0 }, { 0, 5, -1 }, { 4, 10.4, -2.4 }, { 11, 9.6, -3 }, { 15, 3, -2.6 } },
		function(t)
			return 7.6 * (1 - t) ^ 0.8 + 0.7
		end,
		{ sides = 18, smooth = 4, colour = 0x3FA8D8 }
	)
	-- Stripes that run around it.
	out:Paint(function(x, y)
		local along = math.sqrt(x * x + (y + 1) ^ 2) + math.max(0, x - 6) * 0.9
		return if math.floor(along / 2.3) % 2 == 0 then 0x3FA8D8 else Glow.CREAM
	end)
	Glow.lit(out, { deep = 0.5 })
	local rim = {}
	for i = 0, 19 do
		local a = i / 20 * TAU
		rim[i + 1] = { math.cos(a) * 8.1, 0, math.sin(a) * 8.1 }
	end
	out:Add(
		Glow.lit(
			Shape.tube(rim, 1.6, { sides = 8, smooth = 1, closed = true, colour = Glow.CREAM }),
			{ deep = 0.4 }
		)
	)
	out:Add(Glow.lit(Shape.ball(4.4, 4):Paint(Glow.LAMP):Soft(180), { deep = 0.35 }), 15.2, 0.6, -2.6)
	return Glow.with(make, out)
end

local function plush(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 0, 0, 3 },
		{ 0, 0, -2, 2.4, 0, 1.2, -5.4, 0.8 },
		{ -1.2, 2.6, -6.4, 0.9 },
		{ 1.2, 2.6, -6.4, 0.9 },
		{ -2.6, -1.2, 0.6, 0.7, -4.2, -2, 0.2, 0.6 },
		{ 2.6, -1.2, 0.6, 0.7, 4.2, -2, 0.2, 0.6 },
	}, 0.5)
	local out = Skin.make(Shape, field, { detail = 6, centre = { 0, 0, -1 }, reach = 11, colour = 0x5FB4E8 })
	out:Paint(function(_, y, z)
		return if y < -0.5 + z * 0.12 then 0xF4FBFF else 0x5FB4E8
	end)
	Glow.lit(out, { deep = 0.45 })
	local body = out:Clone()
	local more = Shape.new()
	Glow.face(Shape, body, more, {
		size = 1,
		apart = 1.5,
		y = 0.7,
		mouth = "smile",
		wide = 1.2,
		low = 0.9,
		iris = 0x3A6AC8,
		points = 12,
		lift = 0.1,
	})
	-- A patch: he has been loved for a long time.
	Glow.on(body, Glow.fill(Shape, Shape.Outline.rect(1.3, 1.2, 0.2), 0xFF9AB0), -1.5, 2, more, 0.12)
	return Glow.with(make, out, more)
end

-- Half a shell: ribs like a fan, its hinge at 0, opening to +y.
local function shell(Shape: any, wide: number, high: number, deep: number): any
	local out = Shape.new()
	local N, M = 22, 5
	local rows: any = { {}, {} }
	local owner = out:Part("ball")
	for layer = 1, 2 do
		for m = 0, M do
			rows[layer][m] = {}
			local r = m / M
			for n = 0, N do
				local u = n / N * 2 - 1
				local a = u * 1.36
				local rib = math.cos(n * math.pi) * 0.02 * r
				local edge = r * (1 + rib)
				local x, y = math.sin(a) * edge * wide / 2, (0.1 + 0.9 * math.cos(a * 0.92)) * edge * high
				-- A bowl: deepest in the middle.
				local z = -deep
						* math.sin(math.pi * math.clamp(r * 0.62 + 0.16, 0, 1))
						* (1 - 0.5 * u * u * r)
					+ deep * 0.5 * r * r
				rows[layer][m][n] =
					out:Vertex(x, y, z + (if layer == 1 then 0 else -1.5) + math.cos(n * math.pi) * 0.5 * r)
			end
		end
	end
	local Colour = Shape.Colour
	for layer = 1, 2 do
		for m = 1, M do
			for n = 1, N do
				local a, b = rows[layer][m - 1], rows[layer][m]
				local colour = if layer == 1
					then Colour.mix(0xFFF3EC, 0xFFA8C4, m / M * 0.8)
					elseif n % 2 == 0 then Colour.mix(0x8E6CD8, 0x5C48B0, m / M)
					else Colour.mix(0xA98AE8, 0x7258C4, m / M)
				-- All ribs meet in the hinge.
				if m == 1 and layer == 1 then
					out:Triangle(a[0], b[n - 1], b[n], colour, 0.7, owner)
				elseif m == 1 then
					out:Triangle(a[0], b[n], b[n - 1], colour, 0.7, owner)
				elseif layer == 1 then
					out:Quad(a[n - 1], b[n - 1], b[n], a[n], colour, 0.7, owner)
				else
					out:Quad(a[n], b[n], b[n - 1], a[n - 1], colour, 0.7, owner)
				end
			end
		end
	end
	-- The rim between both sides.
	for n = 1, N do
		out:Quad(
			rows[1][M][n - 1],
			rows[2][M][n - 1],
			rows[2][M][n],
			rows[1][M][n],
			Colour.of(0xFFE3F0),
			0.7,
			owner
		)
	end
	return out:Outward()
end

local function bed(make)
	local Shape = make.Shape
	local out = Shape.new()
	-- One half lies, the other one stands behind him.
	out:Add(Glow.lit(shell(Shape, 56, 44, 9):Turn(88, 0, 0), { deep = 0.5 }), 0, 6, -18)
	out:Add(Glow.lit(shell(Shape, 60, 50, 11):Turn(-14, 0, 0), { deep = 0.5 }), 0, 6, -20)
	-- Two cushions, and pearls like knobs on a bed.
	for i, p in { { -11, 13, -8, 25, 9 }, { 12, 12, -7, 24, -8 } } do
		local cushion = Shape.ball(Vector3.new(p[4], 12, 15), 5, 0.4)
			:Paint(if i == 1 then Glow.CREAM else 0xBFEFF2)
			:Soft(180)
		out:Add(Glow.lit(cushion, { deep = 0.45 }):Turn(20, 0, p[5]), p[1], p[2], p[3])
	end
	for side = -1, 1, 2 do
		out:Add(Glow.lit(Shape.ball(7, 5):Paint(0xFFF6FA):Soft(180), { deep = 0.4 }), side * 23, 9, 8)
	end
	-- A foot of rock with small lights.
	local foot = Shape.isle(27, 22, { top = Glow.SAND, side = Glow.ROCK, seed = 11, sides = 16 })
	out:Add(Glow.lit(foot, { deep = 0.55 }), 0, -1, 0)
	return Glow.with(make, out)
end

local function quilt(make)
	local Shape = make.Shape
	local tones = { 0x3FA8D8, 0xFFD66E, 0xF0657C, 0x7FDCC0, 0x9A7AE0 }
	local N, M = 10, 6
	local out = Shape.sheet(47, 25, {
		cells = { N * 2, M * 2 },
		thick = 1.8,
		colour = tones[1],
		height = function(u, v)
			-- Highest at his chin, down over the edge of the shell; every patch is a small cushion.
			local x = u * 2 - 1
			local soft = 0.7 * math.abs(math.sin(u * N * math.pi) * math.sin(v * M * math.pi)) ^ 0.5
			local fall = math.max(0, (v - 0.68) / 0.32)
			return 12 * (1 - math.abs(x) ^ 2.8) * (1 - 0.5 * v * v) - 9 * fall * fall + soft
		end,
	})
	out:Paint(function(x, _, z)
		local i, j = math.floor((x / 47 + 0.5) * N), math.floor((z / 25 + 0.5) * M)
		return tones[(i * 2 + j * 3) % 5 + 1]
	end)
	Glow.lit(out, { deep = 0.45, calm = 0.65 })
	return Glow.with(make, out:Move(0, 3, 26.4))
end

return Far.Recipes({
	["deep/angler"] = { landmark = true, make = angler },
	["deep/angler_jaw"] = { landmark = true, make = jaw },
	["deep/angler_scared"] = eyes(false),
	["deep/angler_glad"] = eyes(true),
	["deep/angler_fin"] = fin,
	["deep/lamp"] = lamp(true),
	["deep/lamp_off"] = lamp(false),
	["deep/nightcap"] = nightcap,
	["deep/plush"] = plush,
	["deep/bed"] = { landmark = true, make = bed },
	["deep/quilt"] = { landmark = true, make = quilt },
}, {}, { ["deep/angler"] = 0.002, ["deep/bed"] = 0.003, ["deep/angler_jaw"] = 0.002, ["deep/quilt"] = 0.003 })

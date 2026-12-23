-- Lantern Nights: paper light in the dark, everybody a little sleepy. In the ink of the ranch, with paper that glows from within.
local Bits = require(script.Parent.Parent.Bits)

local GOLD, INK, WHITE, CREAM = Bits.GOLD, Bits.INK, Bits.WHITE, Bits.CREAM
local NIGHT, PLUM, PAPER, WARM, CORAL, BARK = 0x3546A8, 0x7B55C7, 0xFF8F3A, 0xFFD66B, 0xFF6F61, 0xA06C50
local TEAL, GRASS, STONE, RED = 0x2CB7B0, 0x3F9E5A, 0x8E93C4, 0xF0484F
local SIDES = { -1, 1 }
local V = Vector3.new

local function cel(make, shape, shade)
	local Shape = make.Shape
	local L = Shape.LIGHT
	shape:Paint(function(_, _, _, nx, ny, nz, colour)
		local light = nx * L[1] + ny * L[2] + nz * L[3]
		return if light > 0.1 then colour else Shape.Colour.dark(colour, shade or 0.2)
	end)
	return shape:Calm(0.7):Minor()
end

-- Two tones with one clean edge, and ink around it. What is drawn on comes after. lit: shines by itself, no second tone.
local function toon(make, shape, face, options)
	local o = options or {}
	local Shape = make.Shape
	local L, Colour = Shape.LIGHT, Shape.Colour
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	local plain = shape:Clone()
	if o.lit then
		plain:Add(o.lit)
	end
	shape:Split(
		function(_, _, _, nx, ny, nz)
			return nx * L[1] + ny * L[2] + nz * L[3] - 0.03
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			local r, _, b = Colour.split(colour)
			local amount = (o.shade or 0.3) * (1.2 - 0.55 * Colour.bright(colour))
			return Colour.dark(colour, amount, math.clamp((r - b) / 170, 0, 0.9))
		end
	)
	if o.lit then
		shape:Add(o.lit)
	end
	shape:Calm(0.8):Hull(o.line or 0.13, INK, { of = plain, uneven = 0.3, below = 0.45 })
	if face then
		shape:Add(face)
	end
	return { make.Craft.piece(shape, "SmoothPlastic") }
end

-- Paper with a candle inside: bright in the middle, deeper to the rim, with ribs of wire. Its middle at the origin.
local function paper(make, profile, colour, ribs)
	local Shape = make.Shape
	local Colour = Shape.Colour
	local body = Bits.open(Shape, profile, colour, 18, 1, { soft = 180 })
	local low, high, wide = profile[1][2], profile[#profile][2], 0
	for _, point in profile do
		low, high, wide = math.min(low, point[2]), math.max(high, point[2]), math.max(wide, point[1])
	end
	local middle, half = (low + high) / 2, (high - low) / 2
	body:Paint(function(_, y, _, nx, _, nz)
		local away = math.clamp(1 - math.sqrt(nx * nx + nz * nz) * 0.3 - math.abs(nz) * 0.7, 0, 1)
		local up = math.abs(y - middle) / half
		local hot = math.clamp(1 - up * 0.75 - away * 0.35, 0, 1)
		local tone =
			Colour.mix(Colour.dark(Colour.of(colour), 0.24, 0.6), Colour.of(0xFFF0B0), hot ^ 1.5 * 0.85)
		if ribs and math.abs((y - low) / (high - low) * ribs % 1 - 0.5) > 0.42 then
			tone = Colour.dark(tone, 0.13, 0.7)
		end
		return tone
	end)
	return body:Calm(0.9), wide
end

local function rim(Shape, radius, y, colour, thick)
	return Shape.tube(
		Bits.ring(16, radius, true, y),
		thick or 0.14,
		{ sides = 6, smooth = 1, closed = true, colour = colour, soft = 180 }
	)
end

-- A tassel hanging from the origin.
local function tassel(Shape, size, colour)
	local out = Shape.tube({ { 0, 0.1, 0 }, { 0, -0.35, 0 } }, 0.05, { sides = 4, colour = INK })
	out:Add(Shape.ball(0.34, 1):Soft(180):Paint(GOLD), 0, -0.45, 0)
	out:Add(
		Bits.open(Shape, { { 0.26, -1.35 }, { 0.2, -0.9 }, { 0.12, -0.5 } }, colour, 8, 1, { soft = 180 })
	)
	return out:Scale(size)
end

-- A paper lantern whose string begins at the origin.
local function lamp(make, long, colour, mood)
	local Shape = make.Shape
	local tall = if long then 2.9 else 2.1
	local wide = if long then 0.92 else 1.3
	local profile = {}
	for i = 0, 8 do
		local a = i / 8 * math.pi
		profile[i + 1] = { wide * (0.45 + 0.55 * math.sin(a) ^ 0.7), -math.cos(a) * tall / 2 }
	end
	local body = paper(make, profile, colour, if long then 7 else 5)
	local out = Shape.new()
	out:Add(body, 0, -0.95 - tall / 2, 0)
	for _, y in { -0.95, -0.95 - tall } do
		out:Add(rim(Shape, wide * 0.47, y, PLUM, 0.17))
	end
	out:Add(Shape.tube({ { 0, 0, 0 }, { 0, -0.95, 0 } }, 0.06, { sides = 4, colour = INK }))
	local small = Shape.new()
	Bits.on(out, Bits.face(Shape, if long then 1.25 else 1.65, mood), 0, -0.95 - tall * 0.55, small, 0.05)
	small:Add(cel(make, tassel(Shape, 0.8, RED)), 0, -1.05 - tall, 0)
	local plain = out:Clone()
	out:Hull(0.1, INK, { of = plain, uneven = 0.3, below = 0.4 })
	out:Add(small)
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- Leaves like night clouds: one skin of balls.
local function crown(Shape, at, size, colour, detail)
	return Shape.puff({
		{ -0.62 * size, 0, 0, 0.62 * size },
		{ 0.62 * size, 0.05 * size, 0.05, 0.6 * size },
		{ 0, 0.5 * size, -0.05, 0.72 * size },
		{ 0.1, 0.02 * size, 0.42 * size, 0.55 * size },
	}, { detail = detail or 3, blend = 0.22, centre = { 0, 0.2 * size, 0 }, colour = colour })
		:Soft(180)
		:Move(at[1], at[2], at[3])
end

-- One paper boat, its water line at the origin, its bow to +z.
local function boat(make, colour)
	local Shape = make.Shape
	local out = Shape.new()
	local function side(points, tone)
		out:Add(Shape.slab(points, 0.12, { colour = tone }))
	end
	-- The hull: a trough that is pointed at both ends, and the paper hat in its middle.
	out:Add(Shape.sheet(3.1, 1, {
		cells = { 12, 6 },
		thick = 0.1,
		at = function(u, v)
			local along, across = (u - 0.5) * 2, (v - 0.5) * 2
			local wide = 0.95 * (1 - math.abs(along) ^ 2.2)
			local lift = 0.62 * math.abs(across) ^ 1.3 + 0.75 * math.abs(along) ^ 3
			return across * wide, -0.28 + lift, along * 1.65
		end,
	}):Paint(colour))
	side({ { -0.95, 0.1 }, { 0, 1.45 }, { 0.95, 0.1 } }, colour)
	out:Turn(0, 0, 0)
	return out
end

local function leg(Shape, x, z, shoe, open)
	local out = Shape.tube(
		{ { x, 1.7, z }, { x * 1.02, 0.9, z + 0.05 }, { x * 1.04, 0.35, z } },
		0.24,
		{ sides = 7, smooth = 1, colour = CREAM, soft = 180 }
	)
	local foot = Shape.ball(V(0.72, 0.52, 1.12), 2):Soft(180):Paint(shoe)
	out:Add(foot, x * 1.05, 0.27, z + 0.24)
	if open then
		for _, side in SIDES do
			out:Add(Shape.tube({
				{ x * 1.05, 0.5, z + 0.35 },
				{ x * 1.05 + side * 0.4, 0.62, z + 0.6 },
				{ x * 1.05 + side * 0.55, 0.08, z + 0.95 },
			}, 0.055, { sides = 4, smooth = 2, colour = WHITE, soft = 180 }))
		end
	end
	return out
end

-- A piece of the dragon: a drum of paper on four small legs in shoes, looking to +z.
local function segment(make, options)
	local Shape = make.Shape
	local out = Shape.new()
	local drum = paper(
		make,
		{ { 0.9, -1.45 }, { 1.35, -1.15 }, { 1.55, -0.4 }, { 1.55, 0.4 }, { 1.35, 1.15 }, { 0.9, 1.45 } },
		options.colour,
		6
	)
	drum:Turn(90, 0, 0)
	out:Add(drum, 0, 3, 0)
	for _, z in { -1.4, 1.4 } do
		out:Add(rim(Shape, 1, 0, GOLD, 0.2):Turn(90, 0, 0), 0, 3, z)
	end
	for i, side in SIDES do
		out:Add(leg(Shape, side * 0.62, 0, options.shoes[i], options.open == i))
	end
	-- The comb on its back.
	for i = -1, 1 do
		out:Add(
			Shape.slab({ { -0.42, 0 }, { -0.1, 0.95 }, { 0.42, 0 } }, 0.26, { colour = TEAL, bevel = 0.06 })
				:Turn(0, 90, 0),
			0,
			4.42,
			i * 0.86
		)
	end
	return out
end

return {
	-- ─── The lantern tree ────────────────────────────────────────────────────────────
	["lantern/decor_tree"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.tube({
				{ 0.25, -0.2, 0 },
				{ -0.1, 1.6, 0.1 },
				{ 0.1, 3.4, 0 },
				{ -0.4, 5.4, -0.1 },
				{ 0.3, 7.6, -0.2 },
			}, function(t)
				return 1.55 - 1.05 * t ^ 0.8
			end, { sides = 12, smooth = 3, colour = BARK, soft = 180 })
			-- Five roots like toes, four arms.
			Bits.around(5, function(a)
				out:Add(Shape.tube({
					{ math.cos(a) * 0.7, 0.95, math.sin(a) * 0.7 },
					{ math.cos(a) * 1.7, 0.42, math.sin(a) * 1.7 },
					{ math.cos(a) * 2.5, -0.1, math.sin(a) * 2.5 },
				}, function(t)
					return 0.62 - 0.36 * t
				end, { sides = 7, smooth = 2, cap = "round", colour = BARK, soft = 180 }))
			end, 0.5)
			for _, arm in
				{
					{ { -0.1, 4.2, 0 }, { -2.2, 5.3, 0.4 }, { -4.2, 5.7, 0.9 } },
					{ { -0.2, 5, 0 }, { 2, 5.2, 0.8 }, { 4.3, 5.4, 1.5 } },
					{ { 0, 6.4, -0.1 }, { 1.8, 7.5, -0.6 }, { 3.6, 7.6, -0.9 } },
					{ { 0.1, 6, 0 }, { 0.8, 7.1, 1 }, { 1.9, 7.6, 1.7 } },
					{ { 0, 5, 0.3 }, { -0.8, 6.6, 1.2 }, { -1.7, 7.2, 1.7 } },
				}
			do
				out:Add(Shape.tube(arm, function(t)
					return 0.42 - 0.22 * t
				end, { sides = 7, smooth = 2, cap = "round", colour = BARK, soft = 180 }))
			end
			local small = Shape.new()
			-- Its cheeks swell where the face is, or the eyes would wrap round the trunk.
			out:Add(Shape.ball(V(3, 2.7, 2.2), 4):Soft(180):Paint(BARK), 0, 2.6, 0.55)
			-- A sleepy face in the bark, one eye more awake than the other.
			Bits.on(
				out,
				Bits.face(Shape, 2, { mood = "smirk", look = { 0.5, 0.5 }, iris = 0xE08A2E }),
				0,
				2.55,
				small,
				0.06
			)
			for i, at in { { -1.9, 1.5 }, { 1.8, 1.9 }, { 2.6, 0.6 }, { -2.7, 0.2 } } do
				small:Add(cel(make, Bits.tuft(Shape, 0.9, GRASS, 4, i)), at[1], 0, at[2])
			end
			for i, at in { { 2.3, 1.7, 0.6 }, { -2.4, 1.3, 0.5 } } do
				small:Add(cel(make, Bits.pebble(Shape, at[3], STONE, i)), at[1], 0, at[2])
			end
			return toon(make, out, small, { floor = 0, line = 0.15 })
		end,
	},
	-- Its hair: three night clouds with stars in them. Stands where the tree stands.
	["lantern/decor_tree_crown"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = crown(Shape, { 0.1, 8.7, -0.5 }, 2.4, NIGHT, 6)
			out:Add(crown(Shape, { -3.4, 7.2, -0.4 }, 1.55, PLUM, 4))
			out:Add(crown(Shape, { 3.9, 8.4, -1.1 }, 1.45, PLUM, 4))
			local small = Shape.new()
			for _, at in
				{
					{ -1, 9.5, 1.1 },
					{ 1.3, 9, 0.9 },
					{ -3.8, 7.6, 0.8 },
					{ 4.3, 8.8, 0.7 },
					{ 0.4, 10.4, 0.7 },
					{ 0.2, 8.2, 0.6 },
				}
			do
				Bits.on(
					out,
					cel(make, Bits.badge(Shape, "star", at[3], GOLD, 0.2)),
					at[1],
					at[2],
					small,
					0.08,
					true
				)
			end
			return toon(make, out, small, { line = 0.15, trim = false })
		end,
	},
	["lantern/decor_paper"] = function(make)
		return lamp(make, false, WHITE, { mood = "smile", iris = 0xC24A1E })
	end,
	["lantern/decor_paper_long"] = function(make)
		return lamp(make, true, CORAL, { mood = "grump", iris = 0x7A2F9E })
	end,
	["lantern/decor_paper_shy"] = function(make)
		return lamp(make, false, PAPER, { mood = "sleep" })
	end,

	-- ─── The marshmallow fire ────────────────────────────────────────────────────────
	["lantern/decor_stove"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			Bits.around(9, function(a, i)
				out:Add(
					Shape.ball(V(1.25, 0.95 + 0.2 * (i % 2), 1.1), 2)
						:Soft(180)
						:Paint(if i % 3 == 0 then 0x7A80B8 else STONE)
						:Turn(0, -math.deg(a), 0),
					math.cos(a) * 1.95,
					0.35,
					math.sin(a) * 1.95
				)
			end)
			for i = 0, 2 do
				out:Add(Shape.tube({ { -1.45, 0.2, 0 }, { 1.45, 0.62, 0 } }, 0.32, {
					sides = 9,
					colour = BARK,
					soft = 40,
				}):Turn(0, i * 60 + 12, 0))
			end
			-- Three logs to sit on, each with a cushion, each cut so that the rings show.
			local small = Shape.new()
			for i, turn in { 38, 158, 278 } do
				local seat = Shape.tube(
					{ { -1.45, 0.62, 0 }, { 1.45, 0.62, 0 } },
					0.66,
					{ sides = 11, colour = BARK, soft = 40 }
				)
				for _, side in SIDES do
					local ring = Bits.disc(Shape, 1.24, 1.24, 0xF2C79A, 14)
					ring:Add(Bits.disc(Shape, 0.78, 0.78, 0xD99C68, 12), 0, 0, 0.02)
					ring:Add(Bits.disc(Shape, 0.42, 0.42, 0xF2C79A, 10), 0, 0, 0.04)
					small:Add(
						ring,
						CFrame.Angles(0, math.rad(turn), 0)
							* CFrame.new(0, 0, 4.4)
							* CFrame.new(side * 1.47, 0.62, 0)
							* CFrame.Angles(0, side * math.pi / 2, 0)
					)
				end
				seat:Add(
					Shape.box(V(1.7, 0.42, 1.25), { round = 0.2, steps = 1 })
						:Soft(180)
						:Paint(({ CORAL, TEAL, PLUM })[i]),
					0,
					1.35,
					0
				)
				out:Add(seat, CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, 0, 4.4))
			end
			-- The bag it all came from, not quite empty.
			local bag = Bits.open(
				Shape,
				{ { 0.75, 0 }, { 0.86, 0.5 }, { 0.72, 1.2 }, { 0.8, 1.5 } },
				0x8FD8FF,
				12,
				1,
				{ soft = 180 }
			)
			out:Add(bag, -4.4, 0, 2.3)
			out:Add(
				Shape.box(V(0.6, 0.5, 0.6), { round = 0.2, steps = 1 }):Soft(180):Paint(WHITE):Turn(20, 30, 0),
				-4.4,
				1.5,
				2.3
			)
			out:Add(
				Shape.box(V(0.6, 0.5, 0.6), { round = 0.2, steps = 1 }):Soft(180):Paint(WHITE):Turn(0, 50, 0),
				-3.3,
				0.25,
				3.1
			)
			small:Add(cel(make, Bits.badge(Shape, "heart", 0.7, CORAL, 0.12)), -4.4, 0.75, 3.16)
			for i, at in { { -1.2, 3.9 }, { 4.6, -0.6 }, { -3.6, -2 } } do
				small:Add(cel(make, Bits.tuft(Shape, 0.8, GRASS, 4, i)), at[1], 0, at[2])
			end
			return toon(make, out, small, { floor = 0, line = 0.13 })
		end,
	},
	-- The fire itself: a drop with licks, warm from below. Its foot at the origin.
	["lantern/decor_flame"] = function(make)
		local Shape = make.Shape
		local Colour = Shape.Colour
		local out = Shape.puff({
			{ 0, 1.1, 0, 1.2 },
			{ 0.12, 2, 0, 0.86 },
			{ 0.34, 2.75, 0, 0.5 },
			{ 0.2, 3.35, 0, 0.24 },
			{ -0.95, 1.55, 0, 0.5 },
			{ -1.22, 2.15, 0, 0.24 },
			{ 1.02, 1.4, 0.05, 0.42 },
			{ 1.3, 1.95, 0.05, 0.2 },
		}, { detail = 5, blend = 0.3, centre = { 0, 1.3, 0 }, colour = PAPER }):Soft(180)
		out:Paint(function(_, y)
			local s = math.clamp(y / 3.2, 0, 1)
			return if s < 0.5
				then Colour.mix(Colour.of(0xFFE36B), Colour.of(0xFF9A2E), s * 2)
				else Colour.mix(Colour.of(0xFF9A2E), Colour.of(0xFF5533), s * 2 - 1)
		end)
		local small = Shape.new()
		Bits.on(
			out,
			Bits.face(Shape, 1.75, { mood = "laugh", open = true, iris = 0xB03A10, look = { 0.6, 0.2 } }),
			0,
			1.15,
			small,
			0.05
		)
		local plain = out:Clone()
		out:Calm(0.9):Hull(0.12, 0x8C2410, { of = plain, uneven = 0.3, below = 0.4 })
		out:Add(small)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- A stick from the origin along +z, and at its end somebody who has always dreamt of being toasted.
	["lantern/decor_mallow"] = function(make)
		local Shape = make.Shape
		local out = Shape.tube(
			{ { 0, 0, 0 }, { 0.06, 0.1, 1.4 }, { 0, 0.2, 2.9 } },
			0.1,
			{ sides = 6, smooth = 2, colour = BARK, soft = 180 }
		)
		local body = Bits.pot(
			Shape,
			{ { 0.4, 0 }, { 0.62, 0.12 }, { 0.68, 0.55 }, { 0.62, 0.98 }, { 0.4, 1.1 } },
			0xFFF6EA,
			16,
			{ soft = 180 }
		)
		out:Add(body, 0, -0.35, 2.75)
		return toon(make, out, nil, { line = 0.08, trim = false })
	end,

	-- ─── The paper boats ─────────────────────────────────────────────────────────────
	["lantern/decor_boats"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local Colour = Shape.Colour
			local water = Bits.disc(Shape, 8.6, 8.6, NIGHT, 28):Turn(-90, 0, 0)
			water:Paint(function(x, _, z)
				local far = math.sqrt(x * x + z * z) / 4.3
				return Colour.mix(Colour.of(0x5A6BE0), Colour.of(0x1F2A78), far)
			end)
			local out = Shape.new()
			Bits.around(16, function(a, i)
				local size = 1.5 + 0.35 * ((i * 7) % 3) / 2
				out:Add(
					Shape.ball(V(size, 0.95 + 0.22 * (i % 2), 1.25), 2)
						:Soft(180)
						:Paint(({ STONE, 0x7A80B8, 0xA9ADD8 })[i % 3 + 1])
						:Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 4.65,
					0.3,
					math.sin(a) * 4.65
				)
			end)
			-- One of the stones is a toad with a lantern who has seen it all.
			out:Add(
				Shape.puff({
					{ 0, 0.75, 0, 0.92 },
					{ -0.42, 1.55, 0.2, 0.4 },
					{ 0.42, 1.55, 0.2, 0.4 },
					{ -0.7, 0.2, 0.55, 0.36 },
					{ 0.7, 0.2, 0.55, 0.36 },
				}, { detail = 4, blend = 0.2, centre = { 0, 0.8, 0 }, colour = 0x6CBF6A }):Soft(180),
				-3.3,
				0.75,
				-3.3
			)
			local toad = Shape.new()
			for _, side in SIDES do
				toad:Add(
					Bits.eye(Shape, 0.6, { iris = 0xE08A2E, look = { 0.6, -0.3 } }),
					side * 0.42,
					1.6,
					0.58
				)
			end
			toad:Add(Bits.arc(Shape, 1, -0.22, 0.1), 0, 0.98, 0.95)
			for _, side in SIDES do
				toad:Add(Bits.disc(Shape, 0.34, 0.24, Bits.CHEEK, 10), side * 0.68, 0.9, 0.72)
			end
			local small = Shape.new()
			small:Add(toad, -3.3, 0.75, -3.3)
			-- Reeds, two lily pads with a light on one, the reflection of the moon.
			for i, at in { { 3.4, -3.2 }, { 4.1, -2.4 }, { 2.7, -3.8 } } do
				local reed = Shape.tube(
					{ { 0, 0, 0 }, { 0.1, 1.8, 0 }, { 0.3, 3 + 0.4 * i, 0 } },
					0.09,
					{ sides = 5, smooth = 1, colour = GRASS, soft = 180 }
				)
				reed:Add(
					Shape.tube(
						{ { 0.2, 2.1 + 0.4 * i, 0 }, { 0.28, 3 + 0.4 * i, 0 } },
						0.24,
						{ sides = 8, cap = "round", colour = 0x8A4B35, soft = 180 }
					)
				)
				out:Add(reed, at[1], 0.4, at[2])
			end
			local glow = Bits.disc(Shape, 2.1, 1.7, 0xFFF2B8, 20):Turn(-90, 0, 0)
			glow:Add(Bits.disc(Shape, 1.5, 0.16, 0xFFF2B8, 12):Turn(-90, 0, 0), 0.2, 0.01, 1.15)
			glow:Add(Bits.disc(Shape, 0.9, 0.13, 0xFFF2B8, 10):Turn(-90, 0, 0), -0.2, 0.01, 1.5)
			small:Add(water, 0, 0.5, 0)
			small:Add(glow, 0.7, 0.53, -1.6)
			for _, at in { { -2.5, -1.2, 1.5 }, { 3, -1.4, 1.2 } } do
				local pad = Bits.disc(Shape, at[3], at[3], 0x57B86A, 16):Turn(-90, 0, 0)
				small:Add(pad, at[1], 0.55, at[2])
			end
			small:Add(cel(make, Bits.flower(Shape, 0.9, 0xFFB0D8)), -2.5, 0.58, -1.2)
			for i, at in { { -4.9, 2 }, { 4.7, 2.7 }, { 0.9, 5.2 } } do
				small:Add(cel(make, Bits.tuft(Shape, 0.9, GRASS, 4, i)), at[1], 0, at[2])
			end
			return toon(make, out, small, { floor = 0, line = 0.13 })
		end,
	},
	["lantern/decor_boat"] = function(make)
		local Shape = make.Shape
		local out = boat(make, WHITE)
		local small = Shape.new()
		-- Its candle, and the light on the paper.
		small:Add(
			cel(
				make,
				Shape.tube(
					{ { 0, 0.1, 0.6 }, { 0, 0.75, 0.6 } },
					0.16,
					{ sides = 8, colour = CREAM, soft = 40 }
				)
			)
		)
		small:Add(Shape.ball(V(0.3, 0.55, 0.3), 2):Soft(180):Paint(0xFFC93A), 0, 1.02, 0.6)
		small:Add(Bits.face(Shape, 0.72, { mood = "smile" }), 0, 0.55, 0.12)
		return toon(make, out, small, { line = 0.08, trim = false })
	end,
	["lantern/decor_boat_captain"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = boat(make, 0xFFF0B8)
			-- The captain: buttons, a chin held high, and a hat of the same paper as the ship.
			out:Add(Shape.ball(V(1, 1.05, 0.9), 2):Soft(180):Paint(NIGHT), 0, 0.75, 0.62)
			local head = Shape.ball(V(1.22, 1.08, 1.05), 3):Soft(180):Paint(0xFFD9B8)
			out:Add(head, 0, 1.62, 0.66)
			local hat = Bits.open(
				Shape,
				{ { 0.74, 0 }, { 0.82, 0.3 }, { 0.62, 0.34 }, { 0.36, 0.72 }, { 0, 1.02 } },
				RED,
				14,
				0,
				{ soft = 50 }
			)
			hat:Split(function(_, py)
				return 0.32 - py
			end, CREAM)
			out:Add(hat:Scale(V(1, 1, 0.62)):Turn(-6, 0, 7), 0.02, 1.96, 0.64)
			local small = Shape.new()
			Bits.on(
				out,
				Bits.face(Shape, 0.86, { mood = "smirk", look = { 0.8, 0 }, iris = 0x2E7FC2 }),
				0,
				1.56,
				small,
				0.03
			)
			Bits.on(out, Bits.badge(Shape, "star", 0.36, GOLD, 0.08), 0, 2.44, small, 0.05, true)
			for _, y in { 0.86 } do
				Bits.on(out, Bits.disc(Shape, 0.15, 0.15, GOLD, 8), 0, y, small, 0.03)
			end
			-- A spoon is a fine oar.
			out:Add(
				Shape.tube(
					{ { 0.42, 0.95, 0.85 }, { 1.2, 0.4, 0.98 }, { 1.75, -0.1, 1 } },
					0.07,
					{ sides = 4, colour = STONE, soft = 180 }
				)
			)
			out:Add(Shape.ball(0.34, 1):Soft(180):Paint(0xFFD9B8), 0.6, 0.86, 0.9)
			out:Add(Shape.ball(V(0.5, 0.16, 0.36), 1):Soft(180):Paint(STONE):Turn(0, 0, -40), 1.88, -0.2, 1)
			return toon(make, out, small, { line = 0.08 })
		end,
	},

	-- ─── The moon in its hammock ─────────────────────────────────────────────────────
	["lantern/decor_hammock"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			local small, tops = Shape.new(), Shape.new()
			for _, side in SIDES do
				out:Add(Shape.tube({
					{ side * 5.2, -0.2, 0 },
					{ side * 5.5, 3, 0 },
					{ side * 5.3, 5.6, 0 },
					{ side * 5.7, 8.3, 0 },
				}, function(t)
					return 0.6 - 0.2 * t
				end, { sides = 11, smooth = 2, cap = "round", colour = BARK, soft = 180 }))
				-- Hands that hold the ropes: the posts are fond of their work.
				out:Add(rim(Shape, 0.55, 6.6, PLUM, 0.17):Move(side * 5.45, 0, 0))
				tops:Add(crown(Shape, { side * 5.8, 8.6, 0 }, 1.6, if side < 0 then NIGHT else PLUM, 3))
				Bits.on(
					tops,
					cel(make, Bits.badge(Shape, "star", 0.6, GOLD, 0.15)),
					side * 5.8 - 0.5,
					9.1,
					small,
					0.08,
					true
				)
				Bits.on(
					tops,
					cel(make, Bits.badge(Shape, "star", 0.4, GOLD, 0.12)),
					side * 5.8 + 0.6,
					8.6,
					small,
					0.08,
					true
				)
				for i, at in { { 4.9, 0.9 }, { 6.2, 0.4 } } do
					small:Add(cel(make, Bits.tuft(Shape, 0.8 + 0.1 * i, GRASS, 4, i)), side * at[1], 0, at[2])
				end
				Bits.on(
					out,
					Bits.face(
						Shape,
						0.95,
						{ mood = if side < 0 then "smile" else "wow", look = { -side, 0.2 }, iris = 0xE08A2E }
					),
					side * 5.42,
					4.2,
					small,
					0.05
				)
			end
			-- Slippers, and the glass of water every moon has by its bed.
			for i, side in SIDES do
				out:Add(
					Shape.ball(V(0.8, 0.5, 1.3), 3):Soft(180):Paint(CORAL):Turn(0, side * 14, 0),
					-1.4 + i * 0.95,
					0.25,
					3
				)
				small:Add(cel(make, Shape.ball(0.36, 1):Soft(180):Paint(WHITE)), -1.4 + i * 0.95, 0.58, 3.35)
			end
			out:Add(
				Shape.tube(
					{ { 2.6, 0, 2.7 }, { 2.6, 1, 2.7 } },
					0.62,
					{ sides = 11, colour = BARK, soft = 40 }
				)
			)
			small:Add(Bits.disc(Shape, 1.1, 1.1, 0xF2C79A, 14):Turn(-90, 0, 0), 2.6, 1.03, 2.7)
			small:Add(
				cel(make, Bits.open(Shape, { { 0.24, 0 }, { 0.32, 0.8 } }, 0xBFE8FF, 10, 1, { soft = 180 })),
				2.6,
				1.05,
				2.7
			)
			Bits.trim(out, 0)
			return toon(make, out:Add(tops), small, { trim = false, line = 0.14 })
		end,
	},
	-- Hangs from its ropes at the height of the origin.
	["lantern/decor_hammock_moon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local Colour = Shape.Colour
			local glow, dusk = Colour.of(0xFFF6D2), Colour.of(0xF3D594)
			local moon = Shape.new():Add(
				Shape.ball(5.4, 4):Soft(180):Paint(function(_, _, _, nx, ny, nz)
					return Colour.mix(glow, dusk, math.clamp(0.45 - 0.3 * nx - 0.35 * ny - 0.35 * nz, 0, 1))
				end),
				0,
				-1.55,
				0
			)
			local out = Shape.new()
			-- The cloth: a bowl from post to post, striped.
			local cloth = Shape.sheet(11, 5, {
				cells = { 18, 3 },
				thick = 0.16,
				at = function(u, v)
					local a, b = (u - 0.5) * 2, (v - 0.5) * 2
					local deep = (1 - math.abs(a) ^ 1.7)
					local wide = 0.3 + 2.5 * deep ^ 0.8
					return a * 4.9, -0.1 - 4.35 * deep + 1.5 * deep * b * b, b * wide
				end,
			})
			local f, x = cloth.f, cloth.x
			for t = 1, #f, 3 do
				-- Two cells a stripe, so its edges are edges of the cloth.
				local stripe = math.floor(((x[f[t]] + x[f[t + 1]] + x[f[t + 2]]) / 3 + 4.9) / (9.8 / 9))
				local tone = Colour.of(if stripe % 2 == 0 then CORAL else CREAM)
				cloth.c[t], cloth.c[t + 1], cloth.c[t + 2] = tone, tone, tone
			end
			out:Add(cloth:Soft(180))
			for _, side in SIDES do
				for _, z in { -0.28, 0.28 } do
					out:Add(
						Shape.tube(
							{ { side * 5.45, 0, 0 }, { side * 4.8, -0.15, z } },
							0.1,
							{ sides = 5, colour = CREAM }
						)
					)
				end
			end
			-- A blanket tucked in under the chin, its hem folded back, hanging out over the edge of the cloth.
			local function skin(u, v, more)
				local round, down = (u - 0.5) * 2.7, 0.3 + 0.62 * v + 0.1 * (2 * u - 1) ^ 2
				local r = 2.88 + (more or 0) + 0.85 * math.max(0, v - 0.45) ^ 1.3
				return math.sin(round) * math.cos(down) * r,
					-1.55 - math.sin(down) * r + 0.08 * math.sin(u * 22) * v,
					math.cos(round) * math.cos(down) * r
			end
			local blanket = Shape.sheet(5, 3, {
				cells = { 12, 3 },
				thick = 0.18,
				at = function(u, v)
					return skin(u, v)
				end,
			})
				:Soft(180)
				:Paint(PLUM)
			out:Add(blanket)
			local hem = {}
			for i = 0, 10 do
				hem[i + 1] = { skin(0.02 + 0.096 * i, 0, 0.05) }
			end
			out:Add(
				Shape.tube(hem, 0.24, { sides = 7, smooth = 1, cap = "round", colour = 0xCDB8F5, soft = 180 })
			)
			out:Add(Shape.tube({
				{ 0, 0.5, -0.1 },
				{ 0.35, 1.7, -0.1 },
				{ 1.5, 2.35, 0 },
				{ 2.55, 1.7, 0.2 },
				{ 2.8, 0.9, 0.3 },
			}, function(t)
				return 1.75 - 1.55 * t ^ 0.7
			end, { sides = 14, smooth = 3, cap = "round", colour = NIGHT, soft = 180 }))
			out:Add(rim(Shape, 1.75, 0.62, CREAM, 0.34))
			out:Add(Shape.ball(0.85, 2):Soft(180):Paint(CREAM), 2.85, 0.6, 0.32)
			local small = Shape.new()
			Bits.on(moon, Bits.face(Shape, 2.7, { mood = "sleep" }), 0, -0.72, small, 0.07)
			for _, at in
				{ { -2.02, -0.3, 0.62 }, { -2.28, -0.95, 0.32 }, { 2.12, -0.2, 0.42 }, { 1.7, -1.85, 0.5 } }
			do
				Bits.on(
					moon,
					Bits.disc(Shape, at[3], at[3] * 0.9, 0xEBCB8C, 14, 0xF6DDA6),
					at[1],
					at[2],
					small,
					0.03
				)
			end
			for _, at in { { 0.9, 1.35 }, { 1.7, 1.9 } } do
				local depth = out:Front(at[1], at[2])
				if depth then
					small:Add(
						cel(make, Bits.badge(Shape, "star", 0.5, GOLD, 0.12)),
						at[1],
						at[2],
						depth + 0.05
					)
				end
			end
			return toon(make, out, small, { line = 0.14, trim = false, lit = moon })
		end,
	},

	-- ─── The dragon dance ────────────────────────────────────────────────────────────
	["lantern/decor_parade_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = segment(make, { colour = CORAL, shoes = { RED, 0x3FA9FF } })
			local head = Shape.puff({
				{ 0, 4.3, 1.3, 1.65 },
				{ 0, 3.6, 2.7, 1.1 },
				{ -0.55, 3.9, 3.4, 0.5 },
				{ 0.55, 3.9, 3.4, 0.5 },
				{ -0.95, 5.35, 1.8, 0.62 },
				{ 0.95, 5.35, 1.8, 0.62 },
			}, { detail = 5, blend = 0.26, centre = { 0, 4.1, 1.8 }, colour = CORAL }):Soft(180)
			head:Split(function(_, py, pz)
				return 3.25 + 0.12 * pz - py
			end, WARM)
			out:Add(head)
			-- Horns, ears like fans, a mane of folded paper.
			for _, side in SIDES do
				out:Add(Shape.tube({
					{ side * 0.6, 5.6, 0.9 },
					{ side * 1, 6.7, 0.5 },
					{ side * 0.8, 7.5, 0.7 },
				}, function(t)
					return 0.32 - 0.16 * t
				end, { sides = 8, smooth = 2, cap = "round", colour = GOLD, soft = 180 }))
			end
			Bits.around(9, function(a, i)
				if math.sin(a) > -0.75 then
					out:Add(
						Shape.slab(
							{ { -0.42, 0 }, { -0.5, 1 }, { 0, 1.5 }, { 0.5, 1 }, { 0.42, 0 } },
							0.22,
							{ colour = if i % 2 == 0 then GOLD else TEAL, bevel = 0.06 }
						),
						CFrame.new(0, 4.2, 0.35)
							* CFrame.Angles(0, 0, a - math.pi / 2)
							* CFrame.new(0, 1.45, 0)
							* CFrame.Angles(-0.35, 0, 0)
					)
				end
			end)
			local small = Shape.new()
			for _, side in SIDES do
				Bits.on(
					out,
					Bits.eye(Shape, 1.15, { iris = 0x2E9E8E, look = { -side * 0.3, 0.2 }, lash = side }),
					side * 0.92,
					5.2,
					small,
					0.06
				)
				Bits.on(out, Bits.disc(Shape, 0.2, 0.26, INK, 8), side * 0.45, 3.95, small, 0.05)
				Bits.on(out, Bits.disc(Shape, 0.62, 0.42, Bits.CHEEK, 14), side * 1.2, 4.2, small, 0.05)
				small:Add(cel(
					make,
					Shape.tube({
						{ side * 0.75, 3.75, 3.7 },
						{ side * 1.7, 3.9, 4 },
						{ side * 2.2, 3.2, 3.9 },
					}, 0.09, { sides = 5, smooth = 3, cap = "point", colour = GOLD, soft = 180 })
				))
			end
			Bits.on(out, Bits.mouth(Shape, 1.35, 0.62), 0, 3.42, small, 0.08)
			return toon(make, out, small, { floor = 0, line = 0.13 })
		end,
	},
	["lantern/decor_parade"] = function(make)
		return toon(make, segment(make, { colour = WHITE, shoes = { 0x57B86A, PLUM }, open = 2 }), nil, {
			floor = 0,
			line = 0.12,
		})
	end,
	["lantern/decor_parade_tail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = segment(make, { colour = CORAL, shoes = { GOLD, 0xFF9FD0 } })
			out:Add(Shape.tube({
				{ 0, 3.1, -1.2 },
				{ 0, 3.4, -2.3 },
				{ 0.2, 4.6, -3 },
				{ 0, 5.4, -2.7 },
			}, function(t)
				return 0.75 - 0.5 * t
			end, { sides = 8, smooth = 2, cap = "round", colour = CORAL, soft = 180 }))
			for i = -1, 1 do
				out:Add(
					Shape.tube({ { 0, 0, 0 }, { i * 0.5, 0.8, 0 }, { i * 0.75, 1.6, 0.2 } }, function(t)
						return 0.34 * math.sin((0.25 + 0.75 * t) * math.pi) + 0.06
					end, {
						sides = 5,
						smooth = 1,
						cap = "point",
						colour = if i == 0 then GOLD else TEAL,
						soft = 180,
					}),
					0,
					5.2,
					-2.7
				)
			end
			return toon(make, out, nil, { floor = 0, line = 0.12 })
		end,
	},

	-- ─── The snail lighthouse ────────────────────────────────────────────────────────
	["lantern/decor_lighthouse"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local skin = 0x7FD6C2
			local out = Shape.tube({
				{ -4.8, 0.1, 0.2 },
				{ -3.4, 0.4, 0 },
				{ -1, 0.62, 0 },
				{ 1.4, 0.68, 0 },
				{ 2.7, 1.05, 0.3 },
				{ 3.35, 2, 0.8 },
				{ 3.45, 2.7, 0.95 },
			}, function(t)
				return 0.2
					+ 1.05 * math.sin(math.min(1, t * 1.9) * math.pi / 2)
					- 0.35 * math.max(0, t - 0.6) / 0.4
			end, { sides = 12, smooth = 2, cap = "round", colour = skin, soft = 180 })
			out:Add(Shape.ball(V(2.7, 2.3, 2.4), 4):Soft(180):Paint(skin):Turn(0, 26, 0), 3.55, 3, 1.05)
			out:Split(function(_, py)
				return 0.5 - py
			end, 0xD8F3E4)
			-- The tower grows out of a round shell.
			local shell = Shape.ball(V(4.4, 3.6, 3.5), 4):Soft(180):Paint(CORAL)
			shell:Split(function(px, py)
				local a, r = math.atan2(py, px), math.sqrt(px * px + py * py)
				return math.sin(r * 4.2 - a) - 0.25
			end, CREAM)
			out:Add(shell, -1.1, 2.7, 0)
			local tower = Bits.open(
				Shape,
				{ { 1.75, 3.4 }, { 1.5, 5 }, { 1.25, 7 }, { 1.12, 8.9 } },
				CREAM,
				18,
				1,
				{ soft = 180 }
			)
			tower:Split(function(_, py)
				return math.sin((py - 3.6) * 2 * math.pi / 2.2)
			end, RED)
			out:Add(tower, -1.1, 0, 0)
			out:Add(
				Bits.open(Shape, { { 1.2, 8.7 }, { 1.62, 8.95 }, { 1.62, 9.25 }, { 1, 9.25 } }, NIGHT, 18, 0),
				-1.1,
				0,
				0
			)
			out:Add(rim(Shape, 1.55, 9.95, NIGHT, 0.09), -1.1, 0, 0)
			Bits.around(8, function(a)
				out:Add(
					Shape.tube({ { 0, 9.2, 0 }, { 0, 9.95, 0 } }, 0.08, { sides = 4, colour = NIGHT }),
					-1.1 + math.cos(a) * 1.55,
					0,
					math.sin(a) * 1.55
				)
			end)
			out:Add(
				Bits.open(Shape, { { 0.78, 9.2 }, { 0.78, 11.2 } }, 0xFFE58A, 14, 1, { soft = 180 }),
				-1.1,
				0,
				0
			)
			out:Add(
				Bits.open(
					Shape,
					{ { 1.3, 11.1 }, { 1.15, 11.5 }, { 0.55, 12.2 }, { 0, 12.55 } },
					RED,
					16,
					1,
					{ soft = 180 }
				),
				-1.1,
				0,
				0
			)
			out:Add(Shape.ball(0.5, 2):Soft(180):Paint(GOLD), -1.1, 12.75, 0)
			local small = Shape.new()
			-- Half turned to whoever stands before it; the eyes are parts of their own.
			local ball, head = Shape.ball(V(2.7, 2.3, 2.4), 5), Shape.new()
			Bits.on(ball, Bits.mouth(Shape, 1.05, 0.52), 0, -0.02, head, 0.05)
			for _, side in SIDES do
				Bits.on(ball, Bits.disc(Shape, 0.52, 0.36, Bits.CHEEK, 14), side * 0.84, 0.08, head, 0.05)
			end
			small:Add(head:Turn(0, 26, 0), 3.55, 3, 1.05)
			-- A round window with a light, a door, a rope of flags down to the ground.
			for _, at in { { 5.6, 0.95 }, { 7.6, 0.75 } } do
				local depth = out:Front(-1.1, at[1])
				local pane = Bits.disc(Shape, at[2] + 0.34, at[2] + 0.34, NIGHT, 16)
				pane:Add(Bits.disc(Shape, at[2], at[2], 0xFFE58A, 16, PAPER), 0, 0, 0.05)
				pane:Add(Shape.box(V(at[2], 0.1, 0.06)):Paint(NIGHT), 0, 0, 0.08)
				pane:Add(Shape.box(V(0.1, at[2], 0.06)):Paint(NIGHT), 0, 0, 0.08)
				small:Add(pane, -1.1, at[1], depth + 0.05)
			end
			for i, at in { { 1, 2 }, { -3.6, 1.2 }, { 4.6, 0.9 } } do
				small:Add(cel(make, Bits.tuft(Shape, 0.8, GRASS, 4, i)), at[1], 0, at[2])
			end
			return toon(make, out, small, { floor = 0, line = 0.14 })
		end,
	},
	-- An eye on its stalk, looking to +z; the foot of the stalk at the origin. A sailor's cap on it.
	["lantern/decor_lighthouse_eye"] = function(make)
		local Shape = make.Shape
		local out = Shape.tube({ { 0, -0.3, 0 }, { 0.1, 0.6, 0.1 }, { 0, 1.35, 0.1 } }, function(t)
			return 0.3 - 0.08 * t
		end, { sides = 9, smooth = 2, colour = 0x7FD6C2, soft = 180 })
		local ball = Shape.ball(1.4, 4):Soft(180):Paint(WHITE)
		ball:Split(function(_, py, pz)
			return py * 0.9 - pz * 0.5 - 0.3
		end, 0x7FD6C2)
		out:Add(ball, 0, 1.75, 0.1)
		-- The cap: a ribbon, a flat top, a red bobble.
		local cap = Bits.open(
			Shape,
			{ { 0.5, 0 }, { 0.52, 0.24 }, { 0.8, 0.32 }, { 0.8, 0.46 }, { 0.5, 0.6 }, { 0, 0.64 } },
			WHITE,
			14,
			0,
			{ soft = 60 }
		)
		cap:Split(function(_, py)
			return 0.25 - py
		end, NIGHT)
		cap:Add(Shape.ball(0.3, 2):Soft(180):Paint(RED), 0, 0.68, 0)
		out:Add(cap:Turn(-8, 0, 9), 0, 2.26, -0.04)
		local small = Shape.new()
		local iris = Bits.disc(Shape, 0.9, 1.02, INK, 18)
		iris:Add(Bits.disc(Shape, 0.74, 0.86, 0x1D5A8A, 18, 0x58C4F0), 0, 0, 0.03)
		iris:Add(Bits.disc(Shape, 0.42, 0.52, INK, 14), 0, 0.02, 0.06)
		iris:Add(Bits.disc(Shape, 0.26, 0.3, WHITE, 10), -0.14, 0.21, 0.09)
		Bits.on(out, iris, 0, 1.68, small, 0.05)
		return toon(make, out, small, { line = 0.1, trim = false })
	end,
	-- Two beams of light from the lamp at the origin.
	["lantern/decor_lighthouse_beam"] = function(make)
		local Shape = make.Shape
		-- Two cones in each other, short and faint: light, not a board.
		local out, core = Shape.new(), Shape.new()
		for _, side in SIDES do
			for i, cone in { out, core } do
				local far = if i == 1 then 5.6 else 3.6
				cone:Add(Shape.tube({ { side * 0.6, 0, 0 }, { side * far, -0.3, 0 } }, function(t)
					return 0.4 + (if i == 1 then 0.85 else 0.35) * t
				end, { sides = 12, smooth = 0, cap = "none", colour = 0xFFF0B8, soft = 180 }))
			end
		end
		return {
			make.Craft.piece(out, "Neon", { transparency = 0.88 }),
			make.Craft.piece(core, "Neon", { transparency = 0.8 }),
		}
	end,
}

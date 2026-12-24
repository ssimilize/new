--[[
	The school: what floats in it and what it is built of.
		books        what the professor sits on: seven books as large as beds, one on the other, 92 high, from y = 0
		stairs       a flight of stairs with a carpet that leads nowhere, 46 high; its foot at 0, it climbs towards +x
		candle       a candle that floats, 13 high, with a face that fights against sleep
		school       for the horizon: towers with lit windows, a bridge, a dome with a telescope, on a rock, 120 wide
		globe        rings of gold round a small planet, 30 across; its middle is 0
		cloud        a cloud, 42 wide, green white
		shelf        a bookcase, bent by its books, 30 high; it drifts about, a lamp on it
		window       a piece of the floor: a round window of coloured glass, 40 across, a star that sleeps in it
		window_open  its frame, a few pieces of glass left
		ball         a crystal ball on its cushion, 24 across, a pupil's face pressed against it from inside, looking down
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Spell = require(script.Parent.Parent.Spell)

local TAU = 2 * math.pi

local function books(make)
	local Shape = make.Shape
	local out = Shape.new()
	local y = 0
	for _, b in
		{
			{ 62, 13, 48, 0x2F7F8E, 8 },
			{ 56, 11, 44, 0xB83A68, -16 },
			{ 52, 15, 42, 0x4A2E86, 24 },
			{ 50, 10, 40, 0xD98A2E, 4 },
			{ 46, 14, 38, 0x3F8F5C, -28 },
			{ 44, 11, 36, 0x7A4FC0, 12 },
			{ 40, 12, 34, 0xC24A3A, -8 },
		} :: { any }
	do
		local one = Spell.book(Shape, b[1], b[2], b[3], b[4])
		-- On its back: two bands of gold and a sign.
		for side = -1, 1, 2 do
			one:Add(
				Shape.box(Vector3.new(0.8, b[2] * 0.9, 1.6), { colour = Spell.GOLD }),
				-b[1] / 2 - b[2] * 0.05,
				0,
				side * b[3] * 0.32
			)
		end
		one:Add(
			Spell.star(Shape, b[2] * 0.3, 0.8, Spell.LIGHT):Turn(0, -90, 0),
			-b[1] / 2 - b[2] * 0.06,
			0,
			0
		)
		-- A bookmark hangs out.
		one:Add(
			Shape.box(Vector3.new(4.4, 0.5, 5), { colour = Spell.GOLD }):Turn(0, 0, -30),
			b[1] / 2 + 1,
			-0.6,
			b[3] * 0.2
		)
		out:Add(one:Turn(0, b[5] - 90, 0), 0, y + b[2] / 2, 0)
		y += b[2]
	end
	return Spell.with(make, out)
end

local function stairs(make)
	local Shape = make.Shape
	local out = Shape.new()
	local N = 10
	for i = 0, N - 1 do
		local x, y = -22 + i * 4.8, i * 3.9
		out:Add(
			Shape.box(
				Vector3.new(6, 2.4, 20),
				{ round = 0.4, colour = if i % 2 == 0 then 0xA9BCC8 else 0x98ADBC }
			),
			x,
			y + 1.2,
			0
		)
		out:Add(Shape.box(Vector3.new(6.3, 0.7, 9), { colour = Spell.WINE }), x, y + 2.5, 0)
		out:Add(Shape.box(Vector3.new(0.6, 3.4, 9), { colour = Spell.WINE }), x - 3, y + 1, 0)
	end
	for side = -1, 1, 2 do
		out:Add(Shape.tube({
			{ -25, 10, side * 9.4 },
			{ -21, 10.6, side * 9.4 },
			{ 21, 44.6, side * 9.4 },
			{ 26, 46, side * 9.4 },
		}, 0.9, { sides = 7, smooth = 2, colour = Spell.GOLD }))
		for i = 0, N - 1, 3 do
			out:Add(Shape.tube({
				{ -22 + i * 4.8, i * 3.9 + 2, side * 9.4 },
				{ -22 + i * 4.8, i * 3.9 + 10.6, side * 9.4 },
			}, 0.7, { sides = 6, colour = Spell.GOLD }))
		end
	end
	-- Below, stone that has come along.
	for i = 0, 4 do
		out:Add(
			Shape.box(Vector3.new(9.4, 5, 15 - i % 2 * 3), { round = 0.8, colour = 0x7F95A6 }),
			-18 + i * 9.6,
			i * 7.8 - 1.6,
			0
		)
	end
	-- One gets off here, or falls: a small door at the top.
	local door = Shape.slab(
		Shape.Outline.smooth({ { -4.6, 0 }, { 4.6, 0 }, { 4.6, 9 }, { 0, 14 }, { -4.6, 9 } }, 3),
		1.4,
		{ round = 0.3, colour = Spell.WOOD }
	)
	door:Add(Spell.star(Shape, 1.8, 0.6, Spell.GOLD), 0, 8.4, 0.9)
	door:Add(Spell.star(Shape, 1.8, 0.6, Spell.GOLD), 0, 8.4, -0.9)
	out:Add(door:Turn(0, 90, 0), 24.6, 39.6, 0)
	return Spell.with(make, Spell.lit(out, { deep = 0.6 }))
end

local function candle(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0 }, { 2.4, 0.2, true }, { 2.3, 6 }, { 2.4, 9, true }, { 1.8, 9.3 }, { 0, 8.6 } },
		{
			sides = 16,
			colour = Spell.WAX,
		}
	)
	for _, d in { { 0.4, 4 }, { 1.6, 2.6 }, { 2.9, 5 }, { 4.2, 3 }, { 5.4, 4.4 } } do
		out:Add(
			Shape.ball(Vector3.new(1.5, d[2], 1.2), 3):Paint(0xFFE4B8):Soft(180),
			math.sin(d[1]) * 2.2,
			9 - d[2] * 0.45,
			math.cos(d[1]) * 2.2
		)
	end
	Spell.lit(out, { deep = 0.42 })
	local body = out:Clone()
	local more = Shape.new()
	Spell.face(Shape, body, more, {
		size = 1.05,
		apart = 0.95,
		y = 5,
		eyes = "sleep",
		mouth = "oh",
		wide = 0.8,
		low = 1.3,
		points = 12,
		lift = 0.12,
	})
	more:Add(Shape.tube({ { 0, 8.6, 0 }, { 0.1, 10, 0 } }, 0.2, { sides = 5, colour = Spell.INK }))
	local plate = Shape.lathe(
		{ { 0, -0.6 }, { 3, -0.6 }, { 4.6, 0.3, true }, { 4.2, 0.5, true }, { 0, 0.1 } },
		{ sides = 20, colour = Spell.GOLD }
	)
	more:Add(Spell.lit(plate, { deep = 0.45 }))
	local flame = Shape.lathe(
		{ { 0, 0 }, { 1.1, 0.9 }, { 1.2, 1.8 }, { 0.5, 3.4 }, { 0, 4.6 } },
		{ sides = 12, smooth = 2, colour = 0xFFE27A }
	)
	flame:Paint(function(_, y)
		return Shape.Colour.mix(0xFFFBE0, 0xFFA62E, math.clamp(y / 4.4, 0, 1))
	end)
	out:Add(more)
	return {
		make.Craft.piece(out, "Plaster", { tile = false }),
		make.Craft.piece(flame:Move(0, 9.7, 0), "Neon", { light = true }),
	}
end

-- A round tower: walls, a crown of stone, a pointed roof that leans a little, windows with light.
local function turret(
	Shape: any,
	into: any,
	x: number,
	z: number,
	wide: number,
	high: number,
	roof: number,
	colour: any,
	lean: number
)
	local wall = Shape.lathe({
		{ wide * 1.1, -6 },
		{ wide, 0 },
		{ wide * 0.94, high * 0.86 },
		{ wide * 1.2, high * 0.92 },
		{ wide * 1.2, high, true },
		{ 0, high },
	}, { sides = 14, colour = 0x9DB4BE, open = true }):Outward()
	wall:Paint(function(px, y, pz)
		local a = math.floor(math.atan2(pz, px) * 3 + math.floor(y / 5) * 0.5)
		return if y > high * 0.88
			then 0xC4D6D4
			elseif (a + math.floor(y / 5)) % 3 == 0 then 0x8BA4B2
			else 0x9DB4BE
	end)
	into:Add(Spell.lit(wall, { deep = 0.6 }), x, 0, z)
	local cone = Shape.lathe({
		{ 0, 0 },
		{ wide * 1.5, -1.4, true },
		{ wide * 0.9, roof * 0.35 },
		{ wide * 0.36, roof * 0.74 },
		{ 0, roof },
	}, {
		sides = 14,
		smooth = 2,
		colour = colour,
		shift = function(share: number)
			return lean * share * share, 0
		end,
	})
	into:Add(Spell.lit(cone, { deep = 0.55 }), x, high, z)
	into:Add(
		Spell.lit(Spell.star(Shape, wide * 0.42, 1, Spell.GOLD), { deep = 0.2 }),
		x + lean,
		high + roof + wide * 0.3,
		z
	)
	for i = 0, 2 do
		local y = high * (0.3 + i * 0.22)
		local pane = Spell.fill(
			Shape,
			Shape.Outline.smooth(
				{ { -1.7, -2.6 }, { 1.7, -2.6 }, { 1.7, 1.4 }, { 0, 3.4 }, { -1.7, 1.4 } },
				2
			),
			if i == 1 then 0xFFE9A0 else 0xFFC85A
		)
		local a = (i - 1) * 0.6
		into:Add(
			pane:Turn(0, math.deg(a), 0),
			x + math.sin(a) * wide * 1.02,
			y,
			z + math.cos(a) * wide * 1.02
		)
	end
end

local function school(make)
	local Shape = make.Shape
	local out = Spell.lit(
		Shape.isle(56, 46, { top = Spell.MOSS, side = 0x5B7F8C, seed = 5, sides = 20 }),
		{ deep = 0.55 }
	)
	turret(Shape, out, -34, -4, 9, 48, 30, Spell.DEEP, 4)
	turret(Shape, out, 0, -12, 13, 74, 42, Spell.WINE, -5)
	turret(Shape, out, 33, 2, 8, 40, 26, Spell.DEEP, 5)
	turret(Shape, out, 17, 12, 6, 28, 20, 0x1F8F92, -3)
	-- The hall between them, with tall windows.
	out:Add(
		Spell.lit(Shape.box(Vector3.new(44, 26, 18), { round = 0.8, colour = 0xA9BEC4 }), { deep = 0.6 }),
		-15,
		13,
		0
	)
	local roof = Shape.slab({ { -11, 0 }, { 11, 0 }, { 0, 14 } }, 46, { colour = Spell.VELVET })
	out:Add(Spell.lit(roof:Turn(0, 90, 0), { deep = 0.55 }), -15, 26, 0)
	for i = 0, 3 do
		out:Add(
			Spell.fill(
				Shape,
				Shape.Outline.smooth({ { -2.4, -7 }, { 2.4, -7 }, { 2.4, 4 }, { 0, 8 }, { -2.4, 4 } }, 2),
				0xFFDF8A
			),
			-28 + i * 8.6,
			13,
			9.2
		)
	end
	-- A dome with a telescope that looks at whoever flies past.
	local dome = Shape.ball(Vector3.new(24, 24, 24), 5):Paint(0x6FC7A4):Soft(180)
	Spell.cull(dome, function(_, y)
		return y < 0
	end)
	out:Add(Spell.lit(dome, { deep = 0.55 }), 38, 6, 18)
	out:Add(
		Spell.lit(
			Shape.lathe(
				{ { 12.4, -2 }, { 12.6, 6 }, { 11, 6.4 } },
				{ sides = 20, colour = 0xC4D6D4, open = true }
			)
				:Outward(),
			{ deep = 0.5 }
		),
		38,
		0,
		18
	)
	local tube = Shape.lathe({
		{ 0, -4 },
		{ 2, -4, true },
		{ 2.4, 6 },
		{ 3.4, 8, true },
		{ 3.4, 14, true },
		{ 2.8, 14, true },
		{ 0, 13 },
	}, { sides = 14, colour = Spell.GOLD })
	out:Add(Spell.lit(tube:Turn(48, 0, 0), { deep = 0.45 }), 38, 14, 24)
	-- Round trees.
	for _, t in { { -46, 14, 6 }, { -26, 22, 5 }, { 4, 26, 6 }, { 48, -8, 5 } } do
		out:Add(
			Spell.lit(Shape.ball(t[3] * 2, 3):Paint(0x2E8F66):Soft(180), { deep = 0.55 }),
			t[1],
			t[3] + 1,
			t[2]
		)
	end
	return Spell.with(make, out)
end

local function globe(make)
	local Shape = make.Shape
	local out = Shape.ball(11, 7):Paint(0x3FA8B8):Soft(180)
	out:Paint(function(x, y, z)
		local land = math.sin(x * 0.7 + 1) * math.cos(y * 0.62) + math.sin(z * 0.66 - y * 0.3)
		return if y > 4.6 then 0xFFFFFF elseif land > 0.5 then 0x86CF6A else 0x3FA8B8
	end)
	Spell.lit(out, { deep = 0.5 })
	local body = out:Clone()
	Spell.face(Shape, body, out, {
		size = 1.9,
		apart = 1.9,
		y = 0.6,
		iris = 0x7A4FC0,
		mouth = "smile",
		wide = 1.8,
		low = 1.9,
		points = 14,
	})
	for i, r in { 14.4, 11.4, 8.6 } do
		local line = {}
		for k = 0, 27 do
			local a = k / 28 * TAU
			line[k + 1] = { math.cos(a) * r, math.sin(a) * r, 0 }
		end
		local ring =
			Shape.tube(line, 0.66 - i * 0.08, { sides = 6, smooth = 1, closed = true, colour = Spell.GOLD })
		ring:Add(
			Shape.ball(({ 3, 2.4, 2 })[i], 3):Paint(({ 0xFF9AA8, 0xFFE27A, 0xC79CFF })[i]):Soft(180),
			r * math.cos(i * 1.3),
			r * math.sin(i * 1.3),
			0
		)
		out:Add(Spell.lit(ring:Turn(20 + i * 34, i * 40, 0), { deep = 0.4 }))
	end
	return Spell.with(make, out)
end

local function cloud(make)
	local Shape = make.Shape
	local out = Shape.puff({
		{ -12, 5, 0, 7 },
		{ 0, 8.6, -1, 9.6 },
		{ 11, 6, 0.6, 7.6 },
		{ -5, 4, 4, 6 },
		{ 6, 4, 4.4, 6 },
		{ -18, 3, 0.4, 4 },
		{ 17.4, 3.4, 0, 4.4 },
	}, { detail = 8, blend = 1.4, colour = 0xE9FFF0 })
	return Spell.with(make, Spell.lit(out, { deep = 0.5, calm = 0.6 }))
end

local function shelf(make)
	local Shape = make.Shape
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Shape.box(Vector3.new(1.6, 30, 8), { round = 0.4, colour = Spell.WOOD }), side * 10.6, 15, 0)
	end
	out:Add(Shape.box(Vector3.new(20, 29, 0.8), { colour = 0x74442E }), 0, 15, -3.4)
	out:Add(Shape.box(Vector3.new(24.6, 2, 9.4), { round = 0.6, colour = Spell.WOOD }), 0, 31, 0)
	local colours = { 0xB83A68, 0x2F7F8E, 0xD98A2E, 0x7A4FC0, 0x3F8F5C, 0xFFE3A6, 0xC24A3A }
	for row = 0, 2 do
		out:Add(Shape.box(Vector3.new(21, 1.2, 8), { colour = Spell.WOOD }), 0, 1 + row * 10, 0)
		local x = -9.4
		local k = row * 3
		while x < 7.6 do
			local wide = 1.6 + (k * 7 % 4) * 0.5
			local high = 6 + (k * 5 % 4) * 0.7
			local one = Shape.box(Vector3.new(wide * 0.94, high, 6), { colour = colours[k % 7 + 1] })
			one:Add(Shape.box(Vector3.new(wide, 0.5, 6.2), { colour = Spell.GOLD }), 0, high * 0.28, 0)
			out:Add(
				one:Turn(0, 0, if k % 5 == 3 then -9 else 0),
				x + wide / 2,
				1.6 + row * 10 + high / 2,
				0.4
			)
			x += wide + (if k % 5 == 3 then 0.9 else 0.06)
			k += 1
		end
	end
	Spell.lit(out, { deep = 0.55 })
	-- It has eyes too, on its cornice, and they are shut: it is late.
	for side = -1, 1, 2 do
		out:Add(
			Spell.line(Shape, { { -1.2, 0.3 }, { 0, -0.4 }, { 1.2, 0.3 } }, 0.4, Spell.INK),
			side * 3,
			31,
			4.8
		)
	end
	return Spell.with(make, out)
end

-- ─── The floor ──────────────────────────────────────────────────────────────────────

local GLASS = { 0x7A4FC0, 0x2E9CA8, 0xE0588A, 0x3FA87C, 0xF09A3A }

local function pane(open: boolean)
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local N = 15
		-- Panes between lead: two circles of them, and a star in the middle.
		for ring = 1, 2 do
			local r0, r1 = ({ 8.4, 13.4 })[ring], ({ 13, 18 })[ring]
			for i = 0, N - 1 do
				if not open or (ring == 2 and i % 4 == 1) then
					local a0, a1 = (i + 0.06) / N * TAU, (i + 0.94) / N * TAU
					local am = (a0 + a1) / 2
					local line = {
						{ math.cos(a0) * r0, math.sin(a0) * r0 },
						{ math.cos(a0) * r1, math.sin(a0) * r1 },
						{ math.cos(am) * r1 * 1.01, math.sin(am) * r1 * 1.01 },
						{ math.cos(a1) * r1, math.sin(a1) * r1 },
						{ math.cos(a1) * r0, math.sin(a1) * r0 },
					}
					if open then
						-- What is left ends in a point.
						line[1] = { math.cos(am) * (r0 + 0.8), math.sin(am) * (r0 + 0.8) }
						table.remove(line, 5)
					end
					local colour = Shape.Colour.mix(GLASS[(i * 2 + ring) % 5 + 1], 0xFFFFFF, 0.12 * (i % 3))
					out:Add(Shape.slab(line, 1, { colour = colour }))
				end
			end
		end
		local body
		if not open then
			out:Add(
				Shape.lathe(
					{ { 0, -0.4 }, { 8.2, -0.4, true }, { 8.2, 0.4, true }, { 0, 0.4 } },
					{ sides = 24, colour = 0x123F5A }
				):Turn(90, 0, 0)
			)
			for side = -1, 1, 2 do
				local star = Shape.slab(
					Shape.Outline.star(5, 7.8, 4.7, 0.6),
					1.2,
					{ puff = 1, rings = 1, colour = 0xFFD25A }
				)
				body = star:Clone()
				Spell.face(Shape, body, star, {
					size = 1.7,
					apart = 1.5,
					y = 0.2,
					eyes = "sleep",
					mouth = "oh",
					wide = 1.1,
					low = 1.9,
					points = 14,
					lift = 0.1,
				})
				-- The one below looks down, the one above looks up.
				out:Add(star:Turn(0, if side > 0 then 0 else 180, 0), 0, 0, side * 0.5)
			end
		end
		Spell.lit(out, { deep = 0.35 })
		-- The frame: stone, with gold studs.
		local frame = Shape.lathe({
			{ 17.8, -1.6, true },
			{ 20.6, -1.8, true },
			{ 21.4, 0 },
			{ 20.6, 1.8, true },
			{ 17.8, 1.6, true },
			{ 17.8, -1.6, true },
		}, {
			sides = 36,
			colour = 0x9DB4BE,
			open = true,
		}):Outward()
		frame:Paint(function(x, _, z)
			return if math.floor(math.atan2(z, x) / TAU * 18) % 2 == 0 then 0xA9BEC8 else 0x8BA2B2
		end)
		frame:Turn(90, 0, 0)
		for i = 0, 8 do
			local a = i / 9 * TAU
			for side = -1, 1, 2 do
				frame:Add(
					Shape.ball(Vector3.new(2, 2, 1.4), 2):Paint(Spell.GOLD),
					math.cos(a) * 19.4,
					math.sin(a) * 19.4,
					side * 1.8
				)
			end
		end
		out:Add(Spell.lit(frame, { deep = 0.5 }))
		-- Lies flat, its face down, its head the way one flies.
		return Spell.with(make, out:Turn(90, 0, 0))
	end
end

local function ball(make)
	local Shape = make.Shape
	local out = Shape.ball(24, 7):Paint(0x9FE6E4):Soft(180)
	out:Paint(function(x, y, z)
		local far = math.sqrt(x * x + y * y) / 12
		return if z > 0
			then Shape.Colour.mix(0xE8FFF6, 0x6FCBD4, math.clamp(far * 1.2 - 0.2, 0, 1))
			else 0x5DB8C8
	end)
	Spell.lit(out, { deep = 0.3 })
	local more = Shape.new()
	-- A kitten's face against the glass: flat cheeks, a flat nose.
	local face = Skin.make(
		Shape,
		Skin.field({
			{ 0, 0, 0, 7 },
			{ -3.4, -2, 2, 4.4 },
			{ 3.4, -2, 2, 4.4 },
			{ -4.4, 4.4, 0, 2.6, -6.6, 9, -0.4, 0.8 },
			{ 4.4, 4.4, 0, 2.6, 6.6, 9, -0.4, 0.8 },
		}, 0.7),
		{ detail = 7, centre = { 0, 0, 0.6 }, reach = 14, colour = 0xF2A85A }
	)
	face:Warp(function(x, y, z)
		return x, y, math.min(z, 4.6 + (z - 4.6) * 0.15)
	end)
	Spell.lit(face, { deep = 0.35 })
	local skin = face:Clone()
	Spell.face(Shape, skin, face, {
		size = 3.6,
		apart = 3,
		y = 1.4,
		iris = 0x2FA88A,
		mouth = "oh",
		wide = 2,
		low = 5,
		points = 18,
		lift = 0.15,
	})
	Spell.on(skin, Spell.disc(Shape, 2, 1.3, 0xF0808E, 10), 0, -1.4, face, 0.2)
	more:Add(face:Scale(1, 1, 0.5), 0, -0.4, 10.2)
	for side = -1, 1, 2 do
		local paw = Spell.disc(Shape, 4.4, 4.4, 0xFFE4C4, 14)
		paw:Add(Spell.disc(Shape, 2, 1.7, 0xF0808E, 10), 0, -0.5, 0.1)
		for i = -1, 1 do
			paw:Add(Spell.disc(Shape, 0.9, 1.1, 0xF0808E, 8), i * 1.2, 1.1, 0.1)
		end
		more:Add(paw:Turn(14, side * 34, 0), side * 7.6, -5.4, 9.2)
	end
	more:Add(Spell.disc(Shape, 3.4, 5, 0xFFFFFF, 14):Turn(-30, -34, 24), -6.4, 7.4, 8)
	-- The cushion.
	local base = Shape.lathe(
		{ { 0, -13.6 }, { 8, -13.6 }, { 9.8, -11.4 }, { 8, -8.6 }, { 0, -8 } },
		{ sides = 20, smooth = 2, colour = Spell.WINE }
	)
	more:Add(Spell.lit(base, { deep = 0.5 }))
	return Spell.with(make, out, more)
end

return Far.Recipes({
	["academy/books"] = { landmark = true, make = books },
	["academy/stairs"] = { landmark = true, make = stairs },
	["academy/candle"] = candle,
	["academy/school"] = { landmark = true, make = school },
	["academy/globe"] = { landmark = true, make = globe },
	["academy/cloud"] = cloud,
	["academy/shelf"] = { landmark = true, make = shelf },
	["academy/window"] = { landmark = true, make = pane(false) },
	["academy/window_open"] = { landmark = true, make = pane(true) },
	["academy/ball"] = { landmark = true, make = ball },
}, {
	"academy/stairs",
	"academy/candle",
	"academy/globe",
	"academy/cloud",
	"academy/shelf",
	"academy/window",
	"academy/ball",
}, { ["academy/books"] = 0.003, ["academy/school"] = 0.004 })

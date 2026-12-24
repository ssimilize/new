--[[
	The room, in pieces: the drums of the floor, the kitten's cushion, block towers, balloons with a basket, a mobile, and far away a
	doll's house, a rocking horse, a lamp in the shape of a mushroom. Drums, balloons and mobile hang about their middle, the rest stands
	on 0; fronts are +z.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi

-- ─── The floor: toy drums, 44 across, their skins up and down (y) ───────────────────

local DRUMS = {
	red = { body = Wood.RED, rim = Wood.YELLOW, rope = Wood.CREAM },
	blue = { body = Wood.BLUE, rim = Wood.CREAM, rope = Wood.YELLOW },
}

local function shell(Shape: any, own: any, open: boolean): any
	local out = Shape.lathe(
		if open
			then { { 18.6, -8 }, { 21, -8, true }, { 21, 8, true }, { 18.6, 8, true }, { 18.6, -8, true } }
			else { { 0, -7.6 }, { 21, -7.6, true }, { 21, 7.6, true }, { 0, 7.6 } },
		{ sides = 28, colour = own.body, open = open }
	)
	if open then
		out:Outward()
	end
	Wood.lit(out, { deep = 0.5 })
	for side = -1, 1, 2 do
		local rim = {}
		for i = 0, 23 do
			local a = i / 24 * TAU
			rim[i + 1] = { math.cos(a) * 21.4, side * 7.4, math.sin(a) * 21.4 }
		end
		out:Add(
			Wood.lit(
				Shape.tube(rim, 1.7, { sides = 6, closed = true, smooth = 1, colour = own.rim }),
				{ deep = 0.45 }
			)
		)
	end
	-- The rope that goes up and down around it.
	local rope = {}
	for i = 0, 17 do
		local a = i / 18 * TAU
		rope[i + 1] = { math.cos(a) * 21.6, if i % 2 == 0 then 6 else -6, math.sin(a) * 21.6 }
	end
	out:Add(Wood.lit(Shape.tube(rope, 0.55, { sides = 5, closed = true, colour = own.rope }), { deep = 0.3 }))
	return out
end

local function drum(kind: string)
	return function(make)
		local Shape = make.Shape
		local out = shell(Shape, DRUMS[kind], false)
		-- The skins: warm paper, brighter in the middle, a moon that sleeps or a paw on them.
		for turn = 0, 180, 180 do
			local skin = Wood.disc(Shape, 40, 40, 0xFFF0D0, 28)
			skin:Paint(function(x, y)
				return Shape.Colour.mix(
					0xFFF7E2,
					0xE8C48E,
					math.clamp(math.sqrt(x * x + y * y) / 20 - 0.45, 0, 1)
				)
			end)
			if kind == "red" then
				skin:Add(Wood.disc(Shape, 9, 8, Wood.RED, 20), 0, -3, 0.2)
				for i = 0, 3 do
					local a = math.rad(30 + i * 40)
					skin:Add(
						Wood.disc(Shape, 4.6, 5.6, Wood.RED, 14):Turn(0, 0, math.deg(a) - 90),
						math.cos(a) * 9.4,
						math.sin(a) * 8 - 1.4,
						0.2
					)
				end
			else
				skin:Add(Wood.flat(Shape, Shape.Outline.star(5, 13, 7, 2), Wood.YELLOW), 0, 0, 0.2)
				for side = -1, 1, 2 do
					skin:Add(Wood.disc(Shape, 2.2, 3, Wood.INK, 12), side * 3.2, 1.6, 0.5)
					skin:Add(Wood.disc(Shape, 2.4, 1.5, Wood.CHEEK, 10), side * 5.6, -1.4, 0.5)
				end
				skin:Add(Wood.bowl(Shape, 3.6, 2.4, Wood.MOUTH, 12), 0, -1.2, 0.5)
			end
			out:Add(skin:Turn(-90 + turn, 0, 0):Move(0, if turn == 0 then 7.9 else -7.9, 0))
		end
		return Wood.with(make, out)
	end
end

-- What is left when somebody flew through: the shell, and rags of the skin that hang into it.
local function drum_open(make)
	local Shape = make.Shape
	local out = shell(Shape, DRUMS.red, true)
	for i = 0, 10 do
		local a = i / 11 * TAU
		local long = 3.5 + 2.5 * ((i * 7) % 5) / 5
		for _, y in { -7.6, 7.6 } do
			local rag = Wood.flat(Shape, { { -4.6, 0 }, { 4.6, 0 }, { 0.8, long } }, 0xFFF0D0)
			rag:Add(
				Wood.flat(Shape, { { 4.6, 0 }, { -4.6, 0 }, { 0.8, long } }, 0xE8C48E)
					:Move(0, 0, -0.05)
					:Mirror("z")
			)
			-- Its foot on the rim, its tip to the middle.
			out:Add(
				rag,
				CFrame.new(math.cos(a) * 18.8, y, math.sin(a) * 18.8)
					* CFrame.Angles(0, -a - math.pi / 2, 0)
					* CFrame.Angles(math.rad(if y > 0 then -70 else -110), 0, 0)
			)
		end
	end
	return Wood.with(make, out)
end

-- ─── Where the kitten sits ──────────────────────────────────────────────────────────

local function cushion(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -13 }, { 24, -12 }, { 36, -7 }, { 38, -4.5 }, { 36, -2 }, { 25, 0.6 }, { 0, 0 } },
		{
			sides = 40,
			smooth = 1,
			colour = Wood.TEAL,
			wave = function(angle, share)
				return 1 + 0.025 * math.cos(angle * 10) * math.sin(share * math.pi)
			end,
		}
	)
	Wood.lit(out, { deep = 0.55 })
	local rim = {}
	for i = 0, 29 do
		local a = i / 30 * TAU
		local r = 38 * (1 + 0.025 * math.cos(a * 10))
		rim[i + 1] = { math.cos(a) * r, -4.5, math.sin(a) * r }
	end
	out:Add(
		Wood.lit(
			Shape.tube(rim, 1.1, { sides = 6, closed = true, smooth = 1, colour = Wood.YELLOW }),
			{ deep = 0.4 }
		)
	)
	-- From below one sees what it is, too.
	local under = Wood.flat(Shape, Shape.Outline.star(5, 14, 7.5, 2), Wood.YELLOW)
	out:Add(under:Turn(90, 0, 0):Move(0, -13.2, 0))
	return Wood.with(make, out)
end

-- ─── Towers ─────────────────────────────────────────────────────────────────────────

-- Five blocks a child has put on top of each other, 62 high, none of them straight.
local function stack(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function star()
		return Wood.flat(Shape, Shape.Outline.star(5, 4.2, 2, 0.6), Wood.CREAM)
	end
	local function heart()
		return Wood.fill(Shape, Shape.Outline.heart(4.4, 16), Wood.CREAM)
	end
	local function moon()
		return Wood.fill(Shape, Shape.Outline.crescent(4.2, 0.6, 14), Wood.CREAM)
	end
	local y = 0
	for i, b in
		{
			{ 15, 14, 14, Wood.RED, star, 6, 0 },
			{ 13, 12, 13, Wood.TEAL, heart, -14, 0.9 },
			{ 11.4, 11, 11.4, Wood.YELLOW, nil, 18, -0.8 },
			{ 10.4, 10, 10.4, Wood.BLUE, moon, -8, 0.6 },
		}
	do
		out:Add(
			Wood.block(Shape, b[1], b[2], b[3], b[4], { picture = b[5] })
				:Turn(0, b[6], if i % 2 == 0 then 1.5 else -1.5)
				:Move(b[7], y + b[2] / 2, 0)
		)
		y += b[2]
	end
	-- An arch lies across, and a red cone, the only roof that was left.
	local arch = Shape.slab({
		{ -9, 0 },
		{ -4.4, 0 },
		{ -3.9, 2.6 },
		{ -2.2, 4.4 },
		{ 0, 5 },
		{ 2.2, 4.4 },
		{ 3.9, 2.6 },
		{ 4.4, 0 },
		{ 9, 0 },
		{ 9, 8 },
		{ -9, 8 },
	}, 7, { round = 0.5, colour = Wood.GREEN })
	out:Add(Wood.lit(arch, { deep = 0.5 }), 0.4, y, 0)
	out:Add(
		Wood.lit(
			Shape.lathe(
				{ { 0, 0 }, { 5, 0, true }, { 4.6, 1 }, { 0.6, 9.4 }, { 0, 9.6 } },
				{ sides = 18, colour = Wood.RED }
			),
			{ deep = 0.5 }
		),
		0.4,
		y + 8,
		0
	)
	return Wood.with(make, out)
end

-- Three balloons and a basket, 50 high, 0 in the middle of the balloons, the floor of the basket at y = -31.
local function balloons(make)
	local Shape = make.Shape
	local out = Shape.new()
	for _, b in { { -7, 3, 0, Wood.RED }, { 7, 2, 1.5, Wood.BLUE }, { 0, 9.5, -2, Wood.YELLOW } } do
		local one = Shape.lathe(
			{ { 0, -8.8 }, { 1.1, -8.4 }, { 0.5, -7.4 }, { 4.4, -4 }, { 6.8, 1.4 }, { 5.2, 6.2 }, { 0, 8.4 } },
			{
				sides = 16,
				smooth = 2,
				colour = b[4],
			}
		)
		Wood.lit(one, { deep = 0.45 })
		one:Add(Wood.disc(Shape, 2, 3.4, 0xFFFFFF, 10):Turn(-26, -34, 0), -3.4, 4.2, 4.5)
		out:Add(one, b[1], b[2], b[3])
		out:Add(
			Shape.tube(
				{ { b[1], b[2] - 8, b[3] }, { b[1] * 0.5, -18, b[3] }, { b[1] * 0.55, -25, 0 } },
				0.22,
				{ sides = 4, smooth = 2, colour = Wood.CREAM }
			)
		)
	end
	local basket = Shape.lathe({
		{ 0, -32 },
		{ 5.4, -32, true },
		{ 6.6, -25.6 },
		{ 7.2, -25, true },
		{ 7.2, -24.2, true },
		{ 6, -24.2, true },
		{ 5, -31 },
		{ 0, -31 },
	}, {
		sides = 20,
		colour = Wood.WOOD,
	})
	basket:Paint(function(x, y, z, _, _, _, old)
		-- Woven: one light, one dark, in every row the other way.
		local a = math.floor(math.atan2(z, x) / TAU * 20)
		return Shape.Colour.mix(old, Wood.DARK, if (a + math.floor(y / 2.2)) % 2 == 0 then 0.5 else 0)
	end)
	return Wood.with(make, out:Add(Wood.lit(basket, { deep = 0.5 })))
end

-- What turns over every cradle: a cross of wood, and on strings a moon, a star, a cloud, a planet with a ring. 60 across.
local function mobile(make)
	local Shape = make.Shape
	local out = Shape.new()
	out:Add(Shape.tube({ { 0, 6, 0 }, { 0, 60, 0 } }, 0.35, { sides = 5, colour = Wood.CREAM }))
	out:Add(Wood.lit(Shape.ball(5, 4):Paint(Wood.RED), { deep = 0.45 }), 0, 5, 0)
	for i = 0, 3 do
		local a = i / 4 * TAU + 0.3
		local x, z, low = math.cos(a) * 26, math.sin(a) * 26, -14 - (i * 5) % 9
		out:Add(
			Wood.lit(
				Shape.tube(
					{ { 0, 3.4, 0 }, { x * 0.6, 4.4, z * 0.6 }, { x, 2, z } },
					0.9,
					{ sides = 7, smooth = 2, colour = Wood.WOOD }
				),
				{ deep = 0.5 }
			)
		)
		out:Add(Shape.tube({ { x, 2, z }, { x, low, z } }, 0.2, { sides = 4, colour = Wood.CREAM }))
		local thing
		if i == 0 then
			thing = Shape.slab(
				Shape.Outline.crescent(8, 0.55, 16),
				2.6,
				{ puff = 1, rings = 2, colour = Wood.YELLOW }
			)
		elseif i == 1 then
			thing = Shape.slab(
				Shape.Outline.star(5, 8.4, 4.4, 1.4),
				2.6,
				{ puff = 1, rings = 2, colour = Wood.ORANGE }
			)
		elseif i == 2 then
			thing = Shape.puff(
				{ { 0, 0, 0, 5 }, { -5, -1, 0, 3.6 }, { 5, -1, 0, 3.9 } },
				{ detail = 4, blend = 0.12, colour = 0xF4FBFF }
			)
		else
			thing = Shape.ball(11, 5):Paint(Wood.TEAL)
			local ring = {}
			for k = 0, 17 do
				local b = k / 18 * TAU
				ring[k + 1] = { math.cos(b) * 9, math.sin(b) * 2.4, math.sin(b) * 9 }
			end
			thing:Add(
				Shape.tube(
					ring,
					0.8,
					{ sides = 5, closed = true, smooth = 1, flat = 0.4, colour = Wood.YELLOW }
				)
			)
		end
		Wood.lit(thing, { deep = 0.45 })
		out:Add(thing, x, low - 6, z)
	end
	return Wood.with(make, out)
end

-- ─── Far away, larger than houses ───────────────────────────────────────────────────

-- A shelf that two balloons carry, 110 wide; what stands on it stands on 0.
local function shelf(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(110, 5, 52), { round = 1.4, colour = Wood.WOOD }):Move(0, -2.5, 0)
	local more = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Shape.box(Vector3.new(6, 7, 46), { round = 1, colour = Wood.DARK }), side * 40, -8, 0)
		for _, z in { -22, 22 } do
			out:Add(
				Shape.tube({ { side * 51, -4, z }, { side * 52, 40, z * 0.8 }, { side * 54, 74, 0 } }, 0.8, {
					sides = 5,
					smooth = 1,
					colour = Wood.CREAM,
				})
			)
		end
		local one = Shape.lathe({
			{ 0, -21 },
			{ 2.6, -20 },
			{ 1.2, -17.6 },
			{ 10.4, -9.6 },
			{ 16.2, 3.2 },
			{ 12.4, 14.6 },
			{ 0, 20 },
		}, {
			sides = 18,
			smooth = 2,
			colour = if side < 0 then Wood.RED else Wood.BLUE,
		})
		Wood.lit(one, { deep = 0.45 })
		one:Add(Wood.disc(Shape, 4.6, 8, 0xFFFFFF, 10):Turn(-26, -34, 0), -8, 10, 10.8)
		more:Add(one, side * 54, 94, 0)
	end
	Wood.lit(out, { deep = 0.55 })
	return Wood.with(make, out:Add(more))
end

-- A mushroom that is a night-light: 80 high. Its cap glows and sleeps.
local function lamp(make)
	local Shape = make.Shape
	local stem = Shape.lathe(
		{ { 0, 0 }, { 15, 0, true }, { 15, 3 }, { 10, 6 }, { 9, 20 }, { 11, 38 }, { 0, 40 } },
		{ sides = 20, smooth = 1, colour = Wood.CREAM }
	)
	Wood.lit(stem, { deep = 0.5 })
	local cap = Shape.lathe(
		{ { 0, 36 }, { 26, 34, true }, { 31, 38 }, { 29, 50 }, { 20, 64 }, { 8, 71 }, { 0, 72 } },
		{ sides = 30, smooth = 2, colour = 0xFF6A4E }
	)
	cap:Paint(function(_, y, _, _, _, nz)
		return Shape.Colour.mix(0xFFB066, 0xF2503E, math.clamp((y - 36) / 34 + nz * 0.1, 0, 1))
	end)
	local dots = Shape.new()
	for _, d in { { -17, 57, 7 }, { 1, 64, 8 }, { 18, 54, 6 }, { -24, 43, 5 }, { 25, 42, 6 } } do
		Wood.on(cap, Wood.disc(Shape, d[3] * 1.3, d[3], 0xFFF3C8, 14), d[1], d[2], dots, 0.4)
	end
	for side = -1, 1, 2 do
		Wood.on(
			cap,
			Wood.line(Shape, { { -4, 0.8 }, { -2, -1.6 }, { 2, -1.6 }, { 4, 0.8 } }, 1.5, Wood.INK),
			side * 9,
			46,
			dots,
			0.5
		)
		Wood.on(cap, Wood.disc(Shape, 5, 3, 0xFF9A8A, 12), side * 15, 41.6, dots, 0.4)
	end
	Wood.on(cap, Wood.disc(Shape, 3, 3.6, Wood.MOUTH, 12), 0, 41.4, dots, 0.5)
	return Wood.with(make, stem:Add(cap:Calm(1)), dots)
end

-- A doll's house, open in front: 66 wide, 88 high, two floors and an attic, somebody has left the light on.
local function house(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function wall(x: number, y: number, z: number, w: number, h: number, d: number, colour: any)
		out:Add(Shape.box(Vector3.new(w, h, d), { colour = colour }), x, y, z)
	end
	wall(0, 1.5, 0, 72, 3, 36, Wood.GREEN)
	wall(0, 30, -13, 60, 56, 2, 0x8FD0C8)
	for side = -1, 1, 2 do
		wall(side * 30, 30, 0, 2.4, 56, 28, Wood.CREAM)
	end
	wall(0, 30, 0, 60, 2, 28, Wood.WOOD)
	wall(0, 57.4, 0, 66, 2.4, 32, Wood.CREAM)
	wall(-6, 16, -2, 1.8, 28, 22, 0xFFD9B0)
	wall(8, 44, -2, 1.8, 26, 22, 0xFFD9B0)
	-- The roof: two boards, tiles like scales.
	for side = -1, 1, 2 do
		out:Add(
			Shape.box(Vector3.new(46, 3, 36), { round = 0.8, colour = Wood.RED }):Turn(0, 0, -side * 40),
			side * 17.4,
			72,
			0
		)
	end
	out:Add(Shape.slab({ { -28, 58 }, { 28, 58 }, { 0, 82 } }, 2, { colour = 0xF6C9B0 }), 0, 0, -11)
	wall(20, 80, -4, 7, 16, 7, Wood.BLUE)
	Wood.lit(out, { deep = 0.5 })
	local more = Shape.new()
	-- Warm light in the rooms, and what stands in them: a bed, a table, a bath with a duck.
	for _, r in { { -18.6, 16, 22, 26 }, { 11.4, 16, 35, 26 }, { -11, 44, 36, 24 }, { 19, 44, 20, 24 } } do
		more:Add(Wood.flat(Shape, Shape.Outline.rect(r[3], r[4], 0, 1), 0xFFDC8E), r[1], r[2], -11.8)
	end
	more:Add(
		Wood.lit(Shape.box(Vector3.new(16, 5, 14), { round = 1, colour = Wood.BLUE }), { deep = 0.4 }),
		-18,
		34,
		-2
	)
	more:Add(
		Wood.lit(Shape.box(Vector3.new(5, 3, 10), { round = 1, colour = Wood.CREAM }), { deep = 0.4 }),
		-24,
		38,
		-2
	)
	more:Add(
		Wood.lit(
			Shape.lathe(
				{ { 0, 9 }, { 8, 9, true }, { 8, 10.4, true }, { 0, 10.4 } },
				{ sides = 16, colour = Wood.YELLOW }
			),
			{ deep = 0.4 }
		),
		12,
		3,
		0
	)
	more:Add(
		Wood.lit(
			Shape.lathe(
				{ { 0, 0 }, { 3.4, 0 }, { 1.2, 2 }, { 1.2, 9 }, { 0, 9 } },
				{ sides = 10, colour = Wood.DARK }
			),
			{ deep = 0.4 }
		),
		12,
		3,
		0
	)
	more:Add(Wood.lit(Shape.ball(Vector3.new(14, 9, 9), 4):Paint(0xFFFFFF), { deep = 0.4 }), 20, 34, 0)
	more:Add(Wood.lit(Shape.ball(4, 3):Paint(Wood.YELLOW), { deep = 0.3 }), 18, 39.6, 1)
	more:Add(Wood.fill(Shape, Shape.Outline.heart(6, 16), Wood.RED), 0, 67, -9.6)
	return Wood.with(make, out, more)
end

-- A rocking horse, 70 long and 66 high, that is very proud of its mane.
local CHESTNUT = 0xE2864A
local function horse(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 34, -14, 11 },
		{ 0, 34, 0, 10.6 },
		{ 0, 36, 12, 11 },
		{ 0, 44, 18, 7.6, 0, 55, 23, 6.6 },
		{ 0, 56, 26, 7, 0, 51, 38, 5 },
	}, 1.6)
	local out = Skin.make(Shape, field, { detail = 8, centre = { 0, 40, 10 }, reach = 48, colour = CHESTNUT })
	-- Painted by hand, long ago: a white muzzle, a bridle, a girth under the belly.
	Wood.band(out, function(_, y, z)
		return z - y * 0.32
	end, 17.4, 60, 0xFFFBF0)
	Wood.band(out, function(_, y, z)
		return z - y * 0.32
	end, 15.2, 17.4, Wood.RED)
	Wood.band(out, function(_, y, z)
		return z + math.max(0, y - 47) * 9
	end, -8.6, -3.4, Wood.RED)
	for side = -1, 1, 2 do
		for _, z in { -18, 14 } do
			out:Add(Shape.tube({
				{ side * 6, 30, z },
				{ side * 8.6, 16, z + (if z < 0 then -5 else 5) },
				{ side * 9, 6, z + (if z < 0 then -8 else 8) },
			}, function(t)
				return 4.4 - 1.4 * t
			end, { sides = 9, smooth = 2, colour = CHESTNUT }):Paint(function(_, y)
				return if y < 10.6 then 0x8A5236 else CHESTNUT
			end))
		end
		-- Dapples, on both flanks and low on the chest.
		for _, p in
			{
				{ 34, -17, 5 },
				{ 28.6, -13, 3.4 },
				{ 40, -12, 3 },
				{ 29, 4, 4.6 },
				{ 36, 8, 3.6 },
				{ 30.6, 15, 4.4 },
				{ 40, 18, 3 },
				{ 25.4, 9, 2.8 },
			}
		do
			local x = 16
			while field(x, p[1], p[2]) > 0 and x > 0 do
				x -= 0.2
			end
			if x > 1 then
				local dx = field(x + 0.3, p[1], p[2]) - field(x - 0.3, p[1], p[2])
				local dy = field(x, p[1] + 0.3, p[2]) - field(x, p[1] - 0.3, p[2])
				local dz = field(x, p[1], p[2] + 0.3) - field(x, p[1], p[2] - 0.3)
				local size = math.sqrt(dx * dx + dy * dy + dz * dz)
				dx, dy, dz = dx / size, dy / size, dz / size
				local spot = Wood.disc(Shape, p[3], p[3] * 0.86, 0xFFE3BC, 12)
				spot:Turn(-math.deg(math.asin(dy)), 0, 0):Turn(0, math.deg(math.atan2(dx, dz)), 0)
				if side < 0 then
					spot:Mirror("x")
				end
				out:Add(spot, side * (x + dx * 0.25), p[1] + dy * 0.25, p[2] + dz * 0.25)
			end
		end
		-- The runners.
		local curve = {}
		for i = 0, 8 do
			local t = i / 4 - 1
			curve[i + 1] = { side * 9, 1.6 + 8 * t * t, t * 38 }
		end
		out:Add(Shape.tube(curve, 1.9, { sides = 7, smooth = 1, colour = Wood.RED }))
		out:Add(
			Shape.lathe(
				{ { 2.6, 0 }, { 1.8, 3 }, { 0, 5.4 } },
				{ sides = 8, colour = Wood.PALE, open = true }
			)
				:Outward()
				:Turn(0, 0, -side * 14),
			side * 3.6,
			60.6,
			21.6
		)
	end
	out:Add(Shape.tube({ { -14, 6, 26 }, { 14, 6, 26 } }, 1.4, { sides = 7, colour = Wood.YELLOW }))
	out:Add(Shape.tube({ { -14, 6, -26 }, { 14, 6, -26 } }, 1.4, { sides = 7, colour = Wood.YELLOW }))
	Wood.lit(out, { deep = 0.55 })
	local more = Shape.new()
	-- Mane and tail of wool, saddle, bridle.
	for i = 0, 6 do
		local t = i / 6
		more:Add(
			Wood.lit(
				Shape.ball(9.4 - 2 * t, 3):Paint(if i % 2 == 0 then Wood.RED else 0xF8705E),
				{ deep = 0.5 }
			),
			0,
			42 + 22 * t,
			9.5 + 9 * t + 3 * t * t
		)
	end
	more:Add(
		Wood.lit(
			Shape.tube({ { 0, 40, -23 }, { 0, 42, -31 }, { 0, 32, -38 }, { 0, 20, -36 } }, function(t)
				return 2 + 4 * math.sin(math.min(1, t * 1.1 + 0.05) * math.pi)
			end, { sides = 9, smooth = 2, colour = Wood.RED }),
			{ deep = 0.5 }
		)
	)
	more:Add(Wood.lit(Shape.ball(Vector3.new(25, 12, 18), 4):Paint(Wood.TEAL), { deep = 0.5 }), 0, 41, -4)
	for side = -1, 1, 2 do
		local eye = Wood.eye(Shape, 4.4, { iris = 0x8A5A2A, points = 14 })
		more:Add(eye:Turn(0, side * 74, 0), side * 7.1, 57, 27)
		more:Add(Wood.disc(Shape, 4, 2.6, Wood.CHEEK, 10):Turn(0, side * 74, 0), side * 6.5, 51.6, 30)
		more:Add(Wood.disc(Shape, 1.3, 1.8, 0x8A5236, 8):Turn(-10, side * 24, 0), side * 1.9, 52.6, 43)
	end
	return Wood.with(make, out, more)
end

return Far.Recipes(
	{
		["toys/drum_red"] = { landmark = true, make = drum("red") },
		["toys/drum_blue"] = { landmark = true, make = drum("blue") },
		["toys/drum_open"] = { landmark = true, make = drum_open },
		["toys/cushion"] = { landmark = true, make = cushion },
		["toys/stack"] = { landmark = true, make = stack },
		["toys/balloons"] = balloons,
		["toys/mobile"] = mobile,
		["toys/shelf"] = { landmark = true, make = shelf },
		["toys/lamp"] = { landmark = true, make = lamp },
		["toys/house"] = { landmark = true, make = house },
		["toys/horse"] = { landmark = true, make = horse },
	},
	{ "toys/drum_red", "toys/drum_blue", "toys/stack", "toys/balloons", "toys/mobile" },
	{ ["toys/shelf"] = 0.005, ["toys/lamp"] = 0.005, ["toys/house"] = 0.005, ["toys/horse"] = 0.005 }
)

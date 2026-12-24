--[[
	Ships: the galleon (104 long along z, bow at +z, y = 0 a little over the water line), the rowing boat, and what they throw: pillows
	and feathers. The chest with legs, because the treasure has had enough.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Deck = require(script.Parent.Parent.Deck)

local HULL = {
	{ -48, 8.4, 24, -2 },
	{ -42, 11, 23, -9 },
	{ -27, 13, 17, -14 },
	{ -9, 14, 11.6, -16 },
	{ 10, 13.6, 10.6, -15.6 },
	{ 26, 11, 12.4, -13.4 },
	{ 39, 6.8, 15.6, -8 },
	{ 49, 1.2, 19.6, 3 },
}

-- The flag: a capybara, not amused, over two crossed oars.
local function flag(Shape: any, wide: number, high: number): any
	local function wave(u: number): number
		return math.sin(u * 5.4) * wide * 0.07 * (0.3 + u)
	end
	local cloth = Shape.sheet(wide, high, { cells = { 6, 2 }, colour = Deck.NAVY }):Turn(90, 0, 0)
	local out = Shape.new()
	local art = Shape.new()
	local h = high * 0.3
	for side = -1, 1, 2 do
		art:Add(
			Deck.line(
				Shape,
				{ { -side * wide * 0.3, -high * 0.36 }, { side * wide * 0.3, high * 0.1 } },
				high * 0.09,
				Deck.SAIL
			)
		)
		art:Add(Deck.disc(Shape, h * 0.34, h * 0.4, Deck.SAIL, 10), side * h * 0.62, h * 1.02, 0.1)
	end
	art:Add(
		Deck.fill(
			Shape,
			Deck.round({ { -h, -h * 0.8 }, { h, -h * 0.8 }, { h * 0.86, h }, { -h * 0.86, h } }, h * 0.6, 4),
			Deck.SAIL
		),
		0,
		0,
		0.2
	)
	for side = -1, 1, 2 do
		art:Add(
			Deck.line(Shape, { { side * h * 0.3, 0 }, { side * h * 0.74, 0 } }, h * 0.13, Deck.NAVY),
			0,
			h * 0.4,
			0.4
		)
		art:Add(Deck.disc(Shape, h * 0.16, h * 0.24, Deck.NAVY, 8), side * h * 0.2, -h * 0.2, 0.4)
	end
	out:Add(art:Calm(0.9), 0, 0, 0.25)
	local back = art:Clone():Turn(0, 180, 0)
	out:Add(back, 0, 0, -0.25)
	cloth:Add(out)
	cloth:Fine(wide * 0.3)
	return cloth:Warp(function(x, y, z)
		return x, y, z + wave(x / wide + 0.5)
	end)
end

local function ship(make)
	local Shape = make.Shape
	local out = Deck.hull(Shape, HULL, { rows = 7, rail = 4 })
	Deck.lit(out, { deep = 0.55, calm = 0.7 })
	local more = Shape.new()
	-- The cabin: high at the stern, with windows that are lit.
	local cabin = Shape.box(Vector3.new(17, 11, 17), { round = 1, colour = 0xD98A48 })
	more:Add(Deck.lit(cabin, { deep = 0.5 }), 0, 22.6, -36.6)
	local roof = Shape.box(Vector3.new(20.6, 2, 21), { round = 0.8, colour = Deck.RED })
	more:Add(Deck.lit(roof, { deep = 0.45 }), 0, 28.6, -36.8)
	local pane = Deck.round({ { -1.9, -2.4 }, { 1.9, -2.4 }, { 1.9, 1.4 }, { 0, 3 }, { -1.9, 1.4 } }, 0.8, 2)
	local function window(x: number, y: number, z: number, turn: number)
		local one = Deck.fill(Shape, Deck.offset(pane, 0.7), Deck.GOLD)
		one:Add(Deck.fill(Shape, pane, 0xFFF0A8), 0, 0, 0.2)
		more:Add(one:Turn(0, turn, 0), x, y, z)
	end
	for side = -1, 1, 2 do
		window(side * 8.7, 23.4, -40, side * 90)
		window(side * 8.7, 23.4, -33.6, side * 90)
		window(side * 4, 15.4, -48.6, 180)
		window(side * 4, 22, -45.3, 180)
		-- Three ports, a pillow looks out of each.
		for k = 0, 2 do
			local z = -14 + k * 14
			local x = 14.6 - k * 0.55
			more:Add(
				Shape.box(Vector3.new(1.4, 5, 5.4), { round = 0.3, colour = Deck.INK }):Calm(0.8),
				side * x,
				1.6,
				z
			)
			more:Add(
				Deck.lit(
					Shape.box(Vector3.new(0.9, 5.4, 6), { round = 0.3, colour = Deck.RED }),
					{ deep = 0.4 }
				)
					:Turn(0, 0, side * 66),
				side * (x + 2.3),
				5.4,
				z
			)
			local gun = Shape.lathe({
				{ 0, 0 },
				{ 1.7, 0, true },
				{ 1.5, 4.2 },
				{ 2.1, 4.6, true },
				{ 2.1, 5.6, true },
				{ 1.4, 5.6, true },
				{ 0, 4.6 },
			}, { sides = 7, colour = 0x4A4470 })
			more:Add(Deck.lit(gun, { deep = 0.45 }):Turn(0, 0, -side * 90), side * x, 1.4, z)
			more:Add(
				Deck.lit(Shape.ball(Vector3.new(2.4, 2.4, 2.6), 2):Paint(0xFFFFFF), { deep = 0.4 }),
				side * (x + 5.6),
				1.4,
				z
			)
		end
	end
	-- Masts, yards, canvas, set across the wind.
	for i, m in { { -20, 74, 40, 1 }, { 16, 64, 34, 0.86 } } do
		local z, high, wide, size = m[1], m[2], m[3], m[4]
		local mast = Shape.lathe(
			{ { 1.9 * size, 4 }, { 1.4 * size, high * 0.6 }, { 0.8 * size, high }, { 0, high + 0.6 } },
			{ sides = 8, colour = Deck.WOOD, open = true }
		):Outward()
		more:Add(Deck.lit(mast, { deep = 0.5 }), 0, 0, z)
		local rig = Shape.new()
		for k, y in { high * 0.93, high * 0.56 } do
			local w = wide * (if k == 1 then 0.74 else 1)
			local tall = if k == 1 then high * 0.31 else high * 0.36
			rig:Add(
				Deck.lit(
					Shape.tube(
						{ { -w * 0.54, y, 1.6 }, { 0, y + 0.8, 1.6 }, { w * 0.54, y, 1.6 } },
						0.8,
						{ sides = 7, smooth = 2, colour = Deck.DARK }
					)
				)
			)
			local sail = Deck.sail(Shape, w, tall, {
				stripes = 7,
				rows = 4,
				deep = w * 0.2,
				taper = if k == 1 then 0.78 else 0.88,
			})
			rig:Add(Deck.lit(sail, { deep = 0.42, calm = 0.75 }), 0, y - 0.6, 2.2)
		end
		more:Add(rig:Turn(0, 52, 0), 0, 0, z)
		-- The nest at the top, and ropes down to the rail.
		more:Add(
			Deck.lit(
				Shape.lathe(
					{ { 0, 0 }, { 2.2, 0, true }, { 3, 3, true }, { 2.6, 3, true }, { 0, 1 } },
					{ sides = 10, colour = Deck.WOOD }
				),
				{ deep = 0.5 }
			),
			0,
			high * 0.95,
			z
		)
		for side = -1, 1, 2 do
			for _, dz in { -7, 7 } do
				more:Add(Deck.rope(Shape, { { side * 13.4, 11, z + dz }, { 0, high * 0.94, z } }, 0.28))
			end
		end
		if i == 1 then
			more:Add(Deck.lit(flag(Shape, 21, 13), { deep = 0.35 }):Turn(0, 74, 0), 2.6, high + 9.6, z - 10)
			more:Add(
				Shape.tube({ { 0, high, z }, { 0, high + 17, z } }, 0.6, { sides = 6, colour = Deck.DARK })
			)
		end
	end
	-- The bowsprit, and a lantern at each end.
	more:Add(Deck.lit(Shape.tube({ { 0, 17, 42 }, { 0, 27, 66 } }, function(t)
		return 1.5 - 0.8 * t
	end, { sides = 8, colour = Deck.DARK })))
	more:Add(Deck.rope(Shape, { { 0, 26.6, 65 }, { 0, 60, 16 } }, 0.3))
	for _, p in { { 0, 34, -46 }, { 0, 22.4, 57 } } do
		local lamp = Shape.lathe({
			{ 0, -2.6 },
			{ 1.6, -2.4, true },
			{ 1.6, -2, true },
			{ 2, 0 },
			{ 1.6, 2, true },
			{ 2, 2.2, true },
			{ 0, 4 },
		}, { sides = 10, colour = 0xFFF0A8 })
		lamp:Paint(function(_, y, _, _, _, _, old)
			return if math.abs(y) > 1.9 then Deck.GOLD else old
		end)
		more:Add(lamp:Calm(0.9), p[1], p[2], p[3])
	end
	-- He is made of gold and carries an orange, too: the figure under the bow.
	local figure = Shape.ball(Vector3.new(5, 5.4, 7), 4):Paint(Deck.GOLD)
	figure:Add(Shape.ball(Vector3.new(3.6, 3.6, 5), 3):Paint(Deck.GOLD), 0, -0.6, 3)
	figure:Add(Shape.ball(2.6, 3):Paint(Deck.ORANGE), 0, 3.8, 0)
	more:Add(Deck.lit(figure, { deep = 0.4 }):Turn(-10, 0, 0), 0, 15, 51)
	return Deck.with(make, out, more)
end

-- A rowing boat, 26 long, four oars; the crew sits on it as things of their own.
local function boat(make)
	local Shape = make.Shape
	local out = Deck.hull(Shape, {
		{ -12, 3, 4.4, 0 },
		{ -7, 4.6, 3.6, -2.4 },
		{ 0, 5.2, 3.2, -3 },
		{ 7, 4, 3.8, -2.2 },
		{ 13, 0.5, 5.6, 1.4 },
	}, { rows = 4, rail = 2, trim = Deck.RED })
	Deck.lit(out, { deep = 0.5 })
	local more = Shape.new()
	for _, z in { -6, 1.6 } do
		more:Add(
			Deck.lit(
				Shape.box(Vector3.new(8.6, 0.8, 2.6), { round = 0.3, colour = Deck.LIGHT }),
				{ deep = 0.4 }
			),
			0,
			2.6,
			z
		)
		for side = -1, 1, 2 do
			more:Add(
				Shape.tube(
					{ { side * 3, 5.2, z }, { side * 12, -1.6, z + 2 } },
					0.36,
					{ sides = 6, colour = Deck.LIGHT }
				)
			)
			local blade = Shape.slab(
				Shape.Outline.smooth(
					{ { -1, 1.6 }, { 1, 1.6 }, { 1.4, -1.6 }, { 0, -2.4 }, { -1.4, -1.6 } },
					2
				),
				0.5,
				{ colour = Deck.RED }
			)
			more:Add(Deck.lit(blade, { deep = 0.4 }):Turn(0, 0, side * 52), side * 13, -2.4, z + 2.2)
		end
	end
	return Deck.with(make, out, more)
end

-- A pillow that sleeps, 12 wide; and one of its feathers.
local function pillow(make)
	local Shape = make.Shape
	local out = Shape.slab(
		Shape.Outline.smooth(
			{ { -6, -4 }, { 0, -3.5 }, { 6, -4 }, { 5.5, 0 }, { 6, 4 }, { 0, 3.5 }, { -6, 4 }, { -5.5, 0 } },
			3
		),
		1.2,
		{ puff = 1.7, rings = 3, colour = 0xFFFDF6 }
	)
	Deck.lit(out, { deep = 0.42, calm = 0.75 })
	local more = Shape.new()
	Deck.face(Shape, out, more, {
		size = 2,
		apart = 1.9,
		y = 0.6,
		eyes = "shut",
		mouth = "smile",
		wide = 1.4,
		low = 1.4,
		points = 12,
		cheek = 0xFFB0B4,
		lift = 0.12,
	})
	for side = -1, 1, 2 do
		more:Add(
			Shape.tube({ { side * 4.9, -3.2, 0.4 }, { side * 4.6, 0, 1.2 }, { side * 4.9, 3.2, 0.4 } }, 0.3, {
				sides = 5,
				smooth = 2,
				colour = 0x6DB6F2,
			})
		)
	end
	return Deck.with(make, out, more)
end

local function feather(make)
	local Shape = make.Shape
	local out = Shape.slab(
		Shape.Outline.smooth({ { 0, -3 }, { 1, -1 }, { 1.2, 1.4 }, { 0, 3 }, { -1, 1 }, { -0.8, -1.4 } }, 2),
		0.3,
		{ puff = 0.2, rings = 1, colour = 0xFFFDF6 }
	)
	return Deck.with(make, Deck.lit(out, { deep = 0.35 }):Bend(30))
end

-- The treasure itself: a chest that has grown legs and runs. 16 wide, 19 high with its open lid.
local function chest(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(15, 8, 9.6), { round = 0.7, colour = Deck.WOOD }):Move(0, 7.4, 0)
	for _, y in { 5.6, 8.4 } do
		Deck.band(out, function(_, py)
			return py
		end, y - 0.18, y + 0.18, Deck.DARK)
	end
	local more = Shape.new()
	-- The lid: half a barrel, thrown back.
	local lid = Shape.new()
	local arc, count = {}, 9
	for i = 0, count do
		local a = math.pi * i / count
		arc[i + 1] = { math.cos(a) * 4.8, math.sin(a) * 4.4 }
	end
	lid:Add(Shape.slab(arc, 15, { round = 0.4, steps = 1, colour = 0xCB8044 }):Turn(0, 90, 0))
	Deck.lit(lid, { deep = 0.5 })
	for _, x in { -5.6, 5.6 } do
		local band = {}
		for i = 0, count do
			local a = math.pi * i / count
			band[i + 1] = { x, math.sin(a) * 4.6, math.cos(a) * 5 }
		end
		lid:Add(Deck.lit(Shape.tube(band, 0.7, { sides = 6, colour = Deck.GOLD }), { deep = 0.35 }))
		more:Add(
			Deck.lit(
				Shape.box(Vector3.new(1.6, 8.6, 10.2), { round = 0.3, colour = Deck.GOLD }),
				{ deep = 0.4 }
			),
			x,
			7.4,
			0
		)
	end
	more:Add(lid:Move(0, 0, 4.8):Turn(-52, 0, 0), 0, 11.6, -4.8)
	-- Gold, heaped up.
	local heap = Shape.puff(
		{ { 0, 0, 0, 3.6 }, { -4, -0.6, 0, 2.6 }, { 4, -0.6, 0, 2.6 } },
		{ detail = 4, blend = 0.2, colour = Deck.GOLD }
	):Scale(1, 0.7, 1)
	more:Add(Deck.lit(heap, { deep = 0.35 }), 0, 11.6, 0)
	for i = 0, 8 do
		local a = i * 2.4
		local coin = Shape.lathe(
			{ { 0, -0.25 }, { 1.4, -0.25, true }, { 1.4, 0.25, true }, { 0, 0.25 } },
			{ sides = 12, colour = 0xFFDA5E }
		)
		more:Add(
			Deck.lit(coin, { deep = 0.35 }):Turn(i * 37, i * 71, 20),
			math.cos(a) * 4.6,
			13 + (i % 3) * 0.5,
			math.sin(a) * 2.6
		)
	end
	Deck.lit(out, { deep = 0.5 })
	Deck.face(Shape, out, more, {
		size = 3,
		apart = 2.7,
		y = 8.6,
		iris = 0x2FA95E,
		mouth = "sing",
		wide = 2.6,
		low = 2.2,
		points = 18,
		cheek = 0xFF9A7E,
		lift = 0.14,
	})
	-- Legs in stripes and shoes much too large.
	for side = -1, 1, 2 do
		local leg = Shape.tube(
			{ { side * 3.6, 4, 0 }, { side * 4, 1.6, side * 2.6 }, { side * 4, -0.6, side * 3.4 } },
			0.95,
			{ sides = 8, smooth = 2, colour = 0xFFFFFF }
		)
		leg:Paint(function(_, y)
			return if (y * 0.8) % 1 < 0.5 then Deck.RED else 0xFFFFFF
		end)
		more:Add(Deck.lit(leg, { deep = 0.35 }))
		more:Add(
			Deck.lit(Shape.ball(Vector3.new(3.4, 2.4, 5), 3):Paint(Deck.NAVY), { deep = 0.4 }),
			side * 4,
			-1.6,
			side * 3.4 + 1
		)
	end
	return Deck.with(make, out, more)
end

return Far.Recipes({
	["pirate/ship"] = { landmark = true, make = ship },
	["pirate/boat"] = boat,
	["pirate/pillow"] = pillow,
	["pirate/feather"] = feather,
	["pirate/chest"] = { landmark = true, make = chest },
}, { "pirate/ship", "pirate/boat" }, { ["pirate/chest"] = 0.004 })

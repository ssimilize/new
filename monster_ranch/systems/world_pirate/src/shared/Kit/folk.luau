--[[
	Who sails here: capybaras, who are never in a hurry, each with an orange on the head. The sailor in his striped shirt, the captain
	with spyglass, the one who takes a bath in a tub; sharks in swimming rings, because they cannot swim. All stand on y = 0, front +z.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Deck = require(script.Parent.Parent.Deck)
local Skin = require(script.Parent.Parent.Skin)

local TAU = 2 * math.pi

-- A capybara upright, 14 high: a barrel, a head like a brick with round corners, a blunt snout.
local function capy(Shape: any, detail: number, arms: any?): (any, any)
	local a = arms or { 6, 4.6, 2.2, 6, 4.6, 2.2 }
	local field = Skin.field({
		{ 0, 3.8, 0, 4.1 },
		{ 0, 7, -0.2, 3.5 },
		{ 0, 11, -0.4, 3 },
		-- The snout: long, high and blunt.
		{ 0, 10.7, 0.6, 2.8, 0, 10.1, 4, 2.35 },
		{ -1.1, 9.8, 4.4, 1.7 },
		{ 1.1, 9.8, 4.4, 1.7 },
		-- Arms and feet.
		{ -3, 7, 0.6, 1.25, -a[1], a[2], a[3], 1.1 },
		{ 3, 7, 0.6, 1.25, a[4], a[5], a[6], 1.1 },
		{ -2, 0.9, 1.8, 1.4 },
		{ 2, 0.9, 1.8, 1.4 },
	}, 0.42)
	local out =
		Skin.make(Shape, field, { detail = detail, centre = { 0, 7.4, 0.2 }, reach = 12, colour = Deck.FUR })
	out:Paint(function(x, y, z)
		local c = Shape.Colour.mix(Deck.FUR, Deck.BELLY, math.clamp((8 - y) * 0.16 + z * 0.12 - 0.1, 0, 0.8))
		-- The end of the snout is dark.
		return Shape.Colour.mix(c, 0x6B4030, math.clamp((z - 4.6) * 0.8 - math.abs(x) * 0.05, 0, 1) * 0.7)
	end)
	return out, field
end

-- Eyes that have seen everything, ears, nostrils, and no opinion.
local function calm(Shape: any, body: any, into: any, open: boolean?)
	for side = -1, 1, 2 do
		local eye = Deck.disc(Shape, 1.5, 1.7, Deck.INK, 14)
		eye:Add(Deck.disc(Shape, 0.55, 0.55, 0xFFFFFF, 8), -0.25, 0.3, 0.06)
		if not open then
			-- The lid hangs down to the middle.
			local lid = Deck.bowl(Shape, 2.1, 1.05, 0xC98E58, 10):Turn(0, 0, 180)
			eye:Add(lid, 0, 0.18, 0.1)
			eye:Add(Deck.line(Shape, { { -1, 0.16 }, { 1, 0.16 } }, 0.24, Deck.INK), 0, 0, 0.14)
		end
		Deck.on(body, eye, side * 2, 11.7, into, 0.14)
		Deck.on(body, Deck.disc(Shape, 1.5, 0.9, Deck.CHEEK, 12), side * 2.5, 9.9, into, 0.1)
		Deck.on(body, Deck.disc(Shape, 0.55, 0.75, Deck.INK, 8), side * 0.72, 10.9, into, 0.1)
		local ear = Shape.ball(Vector3.new(1.5, 1.7, 1), 2):Paint(0x9A6238)
		into:Add(Deck.lit(ear, { deep = 0.4 }), side * 2.2, 13.7, -1.2)
	end
	Deck.on(
		body,
		Deck.line(Shape, { { -0.8, 0.12 }, { 0, -0.1 }, { 0.8, 0.12 } }, 0.24, Deck.INK),
		0,
		9,
		into,
		0.1
	)
end

local function orange(Shape: any, size: number): any
	local out = Shape.ball(Vector3.new(size, size * 0.92, size), 3):Paint(Deck.ORANGE)
	Deck.lit(out, { deep = 0.4 })
	out:Add(
		Shape.ball(Vector3.new(size * 0.2, size * 0.16, size * 0.2), 1):Paint(0x7A5A2A),
		0,
		size * 0.46,
		0
	)
	local leaf = Shape.slab(
		Shape.Outline.smooth({ { 0, 0 }, { 0.5, 0.36 }, { 1.2, 0.2 }, { 0.5, -0.24 } }, 2),
		0.1,
		{ colour = Deck.LEAF }
	)
	return out:Add(leaf:Scale(size * 0.5):Turn(-60, 0, 0):Turn(0, 0, 14), size * 0.08, size * 0.5, 0)
end

local function stripes(Shape: any, out: any)
	-- A shirt: cream with four stripes, from the hips to the neck.
	Deck.band(
		out,
		function(x, y)
			return y + math.abs(x) * 0.02
		end,
		3,
		7.9,
		function()
			return Shape.Colour.of(0xFFF6E4)
		end
	)
	for k = 0, 2 do
		Deck.band(out, function(_, y)
			return y
		end, 3.6 + k * 1.5, 4.3 + k * 1.5, Deck.NAVY)
	end
end

local function sailor(make)
	local Shape = make.Shape
	local out = capy(Shape, 8, { 6.4, 9, 1.6, 6, 4.4, 2.6 })
	local body = out:Clone()
	stripes(Shape, out)
	Deck.lit(out, { deep = 0.45, calm = 0.75 })
	local more = Shape.new()
	calm(Shape, body, more)
	-- A red kerchief with dots, its knot over one ear; the orange on top.
	local cloth = Shape.ball(Vector3.new(7, 5.4, 6.4), 4):Paint(Deck.RED)
	Deck.cull(cloth, function(_, y)
		return y < 0.4
	end)
	Deck.lit(cloth, { deep = 0.45 })
	more:Add(cloth:Turn(-10, 0, 0), 0, 12.1, -0.7)
	for _, p in { { -1.8, 13.7 }, { 0.6, 13.6 }, { 2.4, 13.2 } } do
		local dot = Deck.disc(Shape, 0.62, 0.62, 0xFFFFFF, 8)
		more:Add(dot:Turn(-38, p[1] * 14, 0), p[1], p[2], 1.95 - math.abs(p[1]) * 0.24)
	end
	for side = -1, 1, 2 do
		local tail = Shape.slab(
			{ { 0, 0.4 }, { 0, -0.4 }, { 2.4, -1.1 }, { 2, 0.3 } },
			0.3,
			{ colour = Deck.RED }
		)
		more:Add(Deck.lit(tail, { deep = 0.4 }):Turn(0, 20, side * 24 - 24), 3.2, 12.6, -1.4)
	end
	more:Add(orange(Shape, 3), -0.3, 16, -0.8)
	return Deck.with(make, out, more)
end

-- The captain: a long blue coat, gold on his shoulders, a spyglass; the orange sits on the hat.
local function captain(make)
	local Shape = make.Shape
	local out = capy(Shape, 8, { 6, 9.4, 3, 5.8, 4.4, 2.6 })
	local body = out:Clone()
	Deck.band(out, function(_, y)
		return y
	end, 1.5, 8, Deck.NAVY)
	-- The coat stands open over a white shirt.
	out:Split(function(x, y, z)
		return if z > 0.5 and y > 1.5 and y < 8 then 1.5 - math.abs(x) - (8 - y) * 0.05 else -1
	end, function()
		return 0xFFF6E4
	end)
	Deck.lit(out, { deep = 0.45, calm = 0.75 })
	local more = Shape.new()
	calm(Shape, body, more)
	for side = -1, 1, 2 do
		local pad = Shape.ball(Vector3.new(2.8, 1.2, 2.6), 3):Paint(Deck.GOLD)
		more:Add(Deck.lit(pad, { deep = 0.35 }):Turn(0, 0, -side * 20), side * 3.6, 8.3, 0.2)
		for k = 0, 1 do
			Deck.on(body, Deck.disc(Shape, 0.8, 0.8, Deck.GOLD, 10), side * 2, 6 - k * 1.8, more, 0.16)
		end
	end
	-- The hat: two horns and a border of gold.
	local hat = Shape.slab(
		Deck.round({ { -6.2, 0 }, { 6.2, 0 }, { 3.2, 3.6 }, { 0, 4.8 }, { -3.2, 3.6 } }, 1.4, 3),
		3.4,
		{ puff = 1, rings = 2, colour = Deck.NAVY }
	)
	more:Add(Deck.lit(hat, { deep = 0.45 }), 0, 12.8, -0.6)
	more:Add(
		Deck.lit(
			Shape.tube(
				{ { -6, 13.3, 1.2 }, { 0, 12.9, 2.2 }, { 6, 13.3, 1.2 } },
				0.42,
				{ sides = 6, smooth = 2, colour = Deck.GOLD }
			),
			{ deep = 0.35 }
		)
	)
	more:Add(Deck.fill(Shape, Shape.Outline.star(5, 1.2, 0.56, 0.2), Deck.GOLD), 0, 15.2, 1.6)
	more:Add(orange(Shape, 2.6), 0, 18.4, -0.6)
	-- The spyglass, held up.
	local glass = Shape.lathe({
		{ 0, 0 },
		{ 0.6, 0, true },
		{ 0.6, 2.2, true },
		{ 0.85, 2.2, true },
		{ 0.85, 4.4, true },
		{ 1.15, 4.4, true },
		{ 1.15, 6.4, true },
		{ 0, 6.4 },
	}, { sides = 12, colour = Deck.GOLD })
	glass:Paint(function(_, y)
		return if y > 6.3 then 0xBFF4FF elseif y > 2.3 and y < 4.3 then 0xA85A2A else Deck.GOLD
	end)
	more:Add(Deck.lit(glass, { deep = 0.35 }):Turn(58, -26, 0), -6.4, 9.4, 1.6)
	return Deck.with(make, out, more)
end

-- Bath time: a tub of staves, water, foam, somebody up to the chin in it. 13 wide.
local function bather(make)
	local Shape = make.Shape
	local tub = Shape.lathe(
		{ { 0, 0 }, { 5.4, 0, true }, { 6.6, 6, true }, { 6, 6, true }, { 5.8, 5 }, { 0, 5 } },
		{ sides = 24, colour = Deck.WOOD }
	)
	local x, z, f, c = tub.x, tub.z, tub.f, tub.c
	for i = 1, #f, 3 do
		local a = math.atan2(z[f[i]] + z[f[i + 1]] + z[f[i + 2]], x[f[i]] + x[f[i + 1]] + x[f[i + 2]])
		local tone = math.floor(a / TAU * 12 + 0.01) % 2 * 0.24
		for e = 0, 2 do
			c[i + e] = Shape.Colour.mix(Deck.WOOD, Deck.DARK, tone)
		end
	end
	for _, y in { 1.4, 4.6 } do
		tub:Add(Shape.lathe({
			{ 5.55 + y * 0.2, y - 0.4 },
			{ 5.8 + y * 0.2, y - 0.3, true },
			{ 5.8 + y * 0.2, y + 0.4, true },
			{ 5.5 + y * 0.2, y + 0.5 },
		}, { sides = 24, colour = Deck.GOLD, open = true }):Outward())
	end
	tub:Paint(function(px, y, pz, _, _, _, old)
		return if y > 4.9 and px * px + pz * pz < 34 then 0x7FE0E8 else old
	end)
	Deck.lit(tub, { deep = 0.5 })
	local who = capy(Shape, 7, { 4, 9.4, 3, 4, 9.4, 3 })
	local body = who:Clone()
	Deck.lit(who, { deep = 0.45, calm = 0.75 })
	Deck.cull(who, function(_, y)
		return y < 5
	end)
	local more = Shape.new()
	calm(Shape, body, more)
	more:Add(orange(Shape, 3.2), 0, 15.3, -0.6)
	for i = 0, 6 do
		local a = i * 2.3
		more:Add(
			Deck.lit(Shape.ball(1.5 + i % 3 * 0.5, 2):Paint(0xFFFFFF), { deep = 0.35 }),
			math.cos(a) * 4.6,
			8.4 - 1.2,
			math.sin(a) * 4.6
		)
	end
	-- One orange swims with him.
	more:Add(orange(Shape, 2.4), 4, 7.3, 2.6)
	who:Add(more):Move(0, -2, 0)
	return Deck.with(make, tub:Add(who))
end

-- A shark upright, 17 high, in a swimming ring with the head of a duck. He is beside himself.
local function shark(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 9.4, 0, 4.4 },
		{ 0, 12.4, 0.4, 3.4 },
		{ 0, 9, 0, 4, 0, 0, -1.4, 2 },
		-- Fins like arms, up in the air.
		{ -3.4, 8.6, 0, 1.3, -7.4, 13.4, 0.6, 0.7 },
		{ 3.4, 8.6, 0, 1.3, 7.4, 13.4, 0.6, 0.7 },
	}, 0.5)
	local out = Skin.make(Shape, field, { detail = 8, centre = { 0, 8, 0 }, reach = 14, colour = 0x4A86DC })
	out:Split(function(x, y, z)
		return z - 1.5 - 0.05 * x * x - math.max(0, y - 11) * 0.7
	end, function()
		return 0xF6FBFF
	end)
	Deck.lit(out, { deep = 0.5, calm = 0.75 })
	local body = out:Clone()
	local more = Shape.new()
	Deck.face(Shape, body, more, {
		size = 2.5,
		apart = 2,
		y = 12.2,
		iris = 0x2A9AD0,
		mouth = false,
		points = 18,
		cheek = 0xFF9AA0,
		lift = 0.12,
	})
	for side = -1, 1, 2 do
		Deck.on(
			body,
			Deck.line(Shape, { { -side * 0.9, 0.3 }, { side * 0.8, -0.4 } }, 0.4, 0x23477E),
			side * 2,
			14.4,
			more,
			0.2
		)
	end
	-- The mouth wide open, with two teeth he has never used.
	local mouth = Deck.disc(Shape, 3.6, 2.9, Deck.MOUTH, 18)
	mouth:Add(Deck.disc(Shape, 2.2, 1.2, Deck.TONGUE, 12), 0, -0.6, 0.06)
	for side = -1, 1, 2 do
		mouth:Add(
			Deck.flat(Shape, { { -0.42, 0 }, { 0, -0.8 }, { 0.42, 0 } }, 0xFFFFFF),
			side * 0.7,
			1.26,
			0.1
		)
	end
	Deck.on(body, mouth, 0, 8.9, more, 0.16)
	-- Fin on his back, tail below.
	local fin = Shape.slab(
		Shape.Outline.smooth({ { 0, -2.6 }, { 0, 2.6 }, { 3.6, 3.4 }, { 1.6, 0 } }, 3),
		0.9,
		{ puff = 0.3, rings = 1, colour = 0x3E76CC }
	)
	more:Add(Deck.lit(fin, { deep = 0.45 }):Turn(0, 90, 0), 0, 9, -3.6)
	local tail = Shape.slab(
		Shape.Outline.smooth(
			{ { 0, 1 }, { 3, -0.4 }, { 4, -2.6 }, { 0, -1.4 }, { -4, -2.6 }, { -3, -0.4 } },
			3
		),
		0.9,
		{ puff = 0.3, rings = 1, colour = 0x3E76CC }
	)
	more:Add(Deck.lit(tail, { deep = 0.45 }), 0, -0.6, -1.6)
	-- The ring.
	local ring = {}
	for i = 0, 19 do
		local a = i / 20 * TAU
		ring[i + 1] = { math.cos(a) * 5, 4.6, math.sin(a) * 5 }
	end
	local float = Shape.tube(ring, 1.7, { sides = 9, closed = true, smooth = 1, colour = 0xFFD23E })
	for k = 0, 3 do
		local a = (k + 0.5) / 4 * TAU
		float:Paint(function(x, _, z, _, _, _, old)
			local far = math.abs((math.atan2(z, x) - a + math.pi) % TAU - math.pi)
			return if far < 0.2 then 0xFFFFFF else old
		end)
	end
	Deck.lit(float, { deep = 0.45 })
	local duck = Shape.ball(3.6, 4):Paint(0xFFD23E)
	Deck.lit(duck, { deep = 0.4 })
	duck:Add(
		Deck.lit(Shape.ball(Vector3.new(1.8, 0.8, 1.6), 2):Paint(Deck.ORANGE), { deep = 0.3 }),
		0,
		-0.3,
		1.9
	)
	for side = -1, 1, 2 do
		duck:Add(Deck.disc(Shape, 0.5, 0.6, Deck.INK, 8):Turn(-10, side * 26, 0), side * 0.8, 0.6, 1.72)
	end
	more:Add(float)
	more:Add(duck, 0, 7.2, 6.2)
	return Deck.with(make, out, more)
end

return Far.Recipes({
	["pirate/sailor"] = { landmark = true, make = sailor },
	["pirate/captain"] = { landmark = true, make = captain },
	["pirate/bather"] = { landmark = true, make = bather },
	["pirate/shark"] = { landmark = true, make = shark },
}, { "pirate/sailor", "pirate/captain", { "pirate/bather", 0.022 } })

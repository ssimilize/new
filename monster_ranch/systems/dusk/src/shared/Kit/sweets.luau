-- What grows out of the ground round King Pudding while he has a wish: a doughnut to stand on, a star that runs, one great biscuit, cakes.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Sweet = require(script.Parent.Parent.Sweet)

local TAU = 2 * math.pi

local function cookie(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -4.6 }, { 18, -4.2 }, { 21.6, -1.6 }, { 22, 0.4 }, { 20.4, 3 }, { 0, 4.8 } },
		{
			sides = 32,
			smooth = 1,
			colour = 0xE8A860,
			wave = function(angle)
				return 1 + 0.014 * math.sin(angle * 5) + 0.01 * math.sin(angle * 9 + 1)
			end,
		}
	)
	out:Paint(function(x, _, z)
		return Shape.Colour.mix(
			0xF2BC74,
			0xC4783A,
			math.clamp(math.sqrt(x * x + z * z) / 22 * 1.6 - 0.85, 0, 1)
		)
	end)
	Sweet.lit(out, { deep = 0.35, calm = 0.75 })
	local more = Shape.new()
	for i = 0, 10 do
		local a, r = i * 2.4, 6 + 12 * ((i * 0.618) % 1)
		if r > 9 or i % 2 == 0 then
			for side = -1, 1, 2 do
				more:Add(
					Shape.ball(Vector3.new(4.4, 2.6, 3.8), 2):Paint(Sweet.CHOC):Turn(0, i * 50, 0),
					math.cos(a) * r,
					side * 4 - math.sign(side) * r * 0.03,
					math.sin(a) * r
				)
			end
		end
	end
	Sweet.lit(more, { deep = 0.4 })
	-- From below a face, happy to see somebody.
	for side = 0, 180, 180 do
		local mask = Shape.new()
		for s = -1, 1, 2 do
			mask:Add(Sweet.eye(Shape, 6.4, { iris = 0x8A4A24, points = 20 }), s * 5.6, 2.6, 0)
			mask:Add(Sweet.disc(Shape, 4.8, 2.8, Sweet.CHEEK, 14), s * 10, -2.4, 0)
		end
		local mouth = Sweet.bowl(Shape, 7, 5, Sweet.MOUTH, 16)
		mouth:Add(Sweet.disc(Shape, 4, 2.4, Sweet.TONGUE, 10), 0, -3.2, 0.15)
		mask:Add(mouth, 0, -1.6, 0)
		more:Add(mask:Turn(-90 + side, 0, 0):Move(0, if side == 0 then 5.4 else -5.4, 0))
	end
	return Sweet.with(make, out, more)
end

local function doughnut(make)
	local Shape = make.Shape
	local ring = {}
	for i = 0, 25 do
		local a = i / 26 * TAU
		ring[i + 1] = { math.cos(a) * 14, 0, math.sin(a) * 14 }
	end
	local out = Shape.tube(ring, 7.6, { sides = 10, closed = true, smooth = 1, colour = 0xE9A65C })
	-- Icing above and below, its edge like a wave.
	for side = -1, 1, 2 do
		out:Split(function(x, y, z)
			local a = math.atan2(z, x)
			local far = math.sqrt(x * x + z * z)
			return side * y
				- 1.6
				- (if far > 14 then 1.3 * math.sin(a * 7 + side) + 0.7 * math.sin(a * 12) else 0)
		end, function()
			return if side < 0 then Sweet.ROSE else Sweet.CHOC
		end)
	end
	Sweet.lit(out, { deep = 0.4, calm = 0.75 })
	local more = Shape.new()
	for i = 0, 15 do
		local a, r = i * 2.4, 14 + 3.6 * math.sin(i * 1.7)
		for side = -1, 1, 2 do
			local y = 7.6 * math.sqrt(math.max(0, 1 - ((r - 14) / 7.6) ^ 2)) + 0.1
			more:Add(
				Sweet.sprinkle(
					Shape,
					3,
					0.95,
					({ Sweet.GOLD, Sweet.MINT, 0xFFFFFF, Sweet.BLUE, Sweet.CHERRY })[i % 5 + 1]
				)
					:Turn(0, i * 77, 0),
				math.cos(a) * r,
				side * y,
				math.sin(a) * r
			)
		end
	end
	return Sweet.with(make, out, more)
end

local function cupcake(make)
	local Shape = make.Shape
	local cup = Shape.lathe({ { 0, -8 }, { 4.6, -8, true }, { 6.6, 0 }, { 6.2, 0.8, true }, { 0, 1 } }, {
		sides = 32,
		colour = Sweet.MINT,
		wave = function(angle, share)
			return 1 + 0.045 * math.cos(angle * 16) * math.clamp(share * 4, 0, 1)
		end,
	})
	Sweet.lit(cup, { deep = 0.5, calm = 0.8 })
	local top = Shape.puff(
		{ { 0, 1.6, 0, 6 }, { -3.4, 1, 1.6, 4 }, { 3.4, 1, 1.6, 4 }, { 0, 5.4, 0, 3.6 }, { 0, 1, -3, 4 } },
		{
			detail = 6,
			blend = 0.2,
			colour = Sweet.ROSE,
		}
	)
	Sweet.lit(top, { deep = 0.5, calm = 0.8 })
	local more = Shape.new()
	Sweet.face(Shape, top, more, {
		size = 2.8,
		apart = 2.3,
		y = 2.4,
		iris = 0x8A4AD0,
		mouth = "cat",
		wide = 2,
		low = 2,
		points = 16,
		cheek = 0xFF6A8C,
		lift = 0.12,
	})
	for i, p in { { -4, 5.2, 12 }, { 0.6, 6.4, -40 }, { 3.8, 5.4, 60 }, { -1.8, 7.8, 100 } } do
		Sweet.on(
			top,
			Sweet.sprinkle(Shape, 1.5, 0.5, ({ Sweet.GOLD, Sweet.MINT, 0xFFFFFF, Sweet.BLUE })[i])
				:Turn(0, 0, p[3]),
			p[1],
			p[2],
			more,
			0.1
		)
	end
	more:Add(Sweet.lit(Shape.ball(2.8, 3):Paint(Sweet.CHERRY), { deep = 0.35 }), 0, 9.6, 0)
	return Sweet.with(make, cup:Add(top), more)
end

-- 3.6 across.
local function star(make)
	local Shape = make.Shape
	local out =
		Shape.slab(Shape.Outline.star(5, 1.85, 1.08, 0.5), 0.5, { puff = 0.3, rings = 1, colour = 0xC97A34 })
	local icing =
		Shape.slab(Shape.Outline.star(5, 1.6, 0.92, 0.5), 0.78, { puff = 0.5, rings = 2, colour = 0xFFD75A })
	icing:Paint(function(_, y)
		return Shape.Colour.mix(0xFFA62E, 0xFFEC8A, math.clamp(0.5 + y * 0.4, 0, 1))
	end)
	icing:Calm(0.85)
	local more = Shape.new()
	Sweet.face(Shape, icing, more, {
		size = 0.52,
		apart = 0.4,
		y = 0.16,
		mouth = "smile",
		wide = 0.42,
		low = 0.5,
		iris = 0xC23A6A,
		points = 12,
		cheek = 0xFF8A6A,
	})
	return Sweet.with(make, Sweet.lit(out, { deep = 0.4 }):Add(icing), more)
end

-- One layer of his tower: two waffles with cream between them, 40 across; its upper side is where one stands, 3 over the origin.
local function wafer(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -2.9 },
		{ 18.4, -2.9 },
		{ 19.8, -2.4 },
		{ 19.8, -1.1 },
		{ 18.6, -0.8 },
		{ 18.6, 1 },
		{ 19.8, 1.3 },
		{ 19.8, 2.6 },
		{ 18.4, 3 },
		{ 0, 3 },
	}, {
		sides = 28,
		colour = 0xE9A44E,
		wave = function(angle)
			return 1 + 0.022 * math.cos(angle * 14)
		end,
	})
	out:Paint(function(x, y, z)
		local far = math.sqrt(x * x + z * z)
		if math.abs(y) < 1.05 and far > 17 then
			return 0xFFE9F2
		end
		return Shape.Colour.mix(0xF4BC66, 0xCF8238, math.clamp(far / 20 * 1.7 - 0.9, 0, 1))
	end)
	Sweet.lit(out, { deep = 0.3, calm = 0.8 })
	local more = Shape.new()
	for i = -2, 2 do -- the pattern of the iron, above
		local half = math.sqrt(17 ^ 2 - (i * 6.4) ^ 2)
		for turn = 0, 90, 90 do
			more:Add(
				Shape.tube(
					{ { -half, 3, i * 6.4 }, { half, 3, i * 6.4 } },
					0.55,
					{ sides = 4, colour = 0xC4762F, soft = 60 }
				):Turn(0, turn, 0)
			)
		end
	end
	for i = 0, 8 do -- cream that has come out between them
		local a = i * 2.399
		more:Add(
			Shape.ball(Vector3.new(3.4, 1.7 + i % 3 * 0.5, 2.4), 2)
				:Paint(0xFFF4F8)
				:Soft(180)
				:Turn(0, 90 - math.deg(a), 0),
			math.cos(a) * 18.9,
			-0.1,
			math.sin(a) * 18.9
		)
	end
	return Sweet.with(make, out, more)
end

return Far.Recipes({
	["dusk/wafer"] = { landmark = true, make = wafer },
	["dusk/cookie"] = { landmark = true, make = cookie },
	["dusk/doughnut"] = { landmark = true, make = doughnut },
	["dusk/cupcake"] = cupcake,
	["dusk/star"] = star,
}, { { "dusk/wafer", 0.025 }, { "dusk/star", 0.025 } }, {
	["dusk/doughnut"] = 0.003,
	["dusk/cookie"] = 0.003,
})

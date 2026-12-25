-- Islands, what grows on them, bubbles and what floats in them, and the small ones who live here.
local Critter = require(script.Parent.Parent.Critter)
local Goo = require(script.Parent.Parent.Goo)

local function cherry(Shape, size: number): any
	local out = Shape.ball(size, 2):Paint(Goo.RED)
	out:Add(
		Shape.tube(
			{ { 0, size * 0.42, 0 }, { size * 0.12, size * 0.9, 0 }, { size * 0.5, size * 1.3, 0 } },
			size * 0.07,
			{ sides = 4, colour = 0x3FBF62 }
		):Minor()
	)
	return out
end

return {
	-- An island of 34: a cake somebody has begun, cherries hang under it.
	["jelly/isle_cake"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local layers = {
				{ 16.6, 3, Goo.CREAM },
				{ 15.6, -0.6, 0xF2B36B },
				{ 16.4, -4.6, Goo.RED },
				{ 15.4, -6.4, 0xF2B36B },
				{ 16.2, -10.4, Goo.CREAM },
			}
			local isle, fruit = Shape.new(), Shape.new()
			for i, layer in layers do
				local below = if layers[i + 1] then layers[i + 1][2] else -12.6
				isle:Add(Shape.lathe({
					{ 0, layer[2] },
					{ layer[1] - 0.8, layer[2] },
					{ layer[1], layer[2] - 0.9 },
					{ layer[1] - 0.3, below },
					{ 0, below },
				}, {
					sides = 16,
					colour = layer[3],
				}))
			end
			for i, at in { { 6, 7, 11 }, { -8, 4, 17 }, { 2, -8, 8 }, { -3, 10, 23 } } do
				isle:Add(
					Shape.tube(
						{ { at[1], -12, at[2] }, { at[1], -12 - at[3], at[2] } },
						0.35,
						{ sides = 4, smooth = 1, colour = 0x3FBF62 }
					)
				)
				fruit:Add(Shape.ball(5 + i % 2, 1):Paint(Goo.RED):Soft(180), at[1], -14 - at[3], at[2])
			end
			Goo.around(7, function(a)
				fruit:Add(
					Shape.ball(Vector3.new(5.6, 3.6, 5.6), 1):Paint(0xFFC4DE):Soft(180),
					math.cos(a) * 12.6,
					3.4,
					math.sin(a) * 12.6
				)
			end)
			return Goo.glaze(make, isle, fruit, { unit = 24, gloss = 2, wobble = 0 })
		end,
	},

	-- A lollipop, 22 tall, licked on one side.
	["jelly/lolly"] = function(make)
		local Shape = make.Shape
		local sweet =
			Shape.slab(Shape.Outline.circle(6.4, 18), 2.2, { puff = 0.5, rings = 3, colour = Goo.PINK })
		sweet:Split(function(x, y)
			return math.sin(math.sqrt(x * x + y * y) * 1.55 - math.atan2(y, x) * 2)
		end, Goo.CREAM)
		sweet:Move(0, 15.6, 0)
		sweet:Add(
			Shape.tube({ { 0, -1, 0 }, { 0, 10, 0 } }, 0.7, { sides = 6, smooth = 1, colour = 0xFFFFFF })
		)
		return Goo.glaze(make, sweet, nil, { unit = 9, gloss = 1 })
	end,
	-- A candy cane with a bubble for a lamp, 20 tall.
	["jelly/cane"] = function(make)
		local Shape = make.Shape
		local cane = Shape.tube(
			{ { 0, -1, 0 }, { 0, 9, 0 }, { 0, 16, 0 }, { 2.6, 19.6, 0 }, { 6, 18.6, 0 }, { 7, 15.4, 0 } },
			1,
			{ sides = 6, smooth = 2, cap = "round", colour = 0xFFFFFF }
		)
		cane:Split(function(x, y, z)
			return math.sin((y - x * 0.6) * 1.5 + math.atan2(z, x) * 0.6)
		end, Goo.RED)
		local light = Shape.ball(4.4, 2):Paint(0xFFE27A):Move(7, 11.6, 0)
		return make.Craft.pieces(
			Goo.glaze(make, cane, nil, { unit = 8, gloss = 0 }),
			{ make.Craft.piece(light, "Neon", { light = true }) }
		)
	end,
	["jelly/cherry"] = function(make)
		return Goo.glaze(make, cherry(make.Shape, 8), nil, { unit = 6, gloss = 2 })
	end,

	-- A bubble, 40 across, nothing in it: whoever is in it is a thing of its own.
	["jelly/bubble"] = function(make)
		local ball = make.Shape.ball(40, 4):Paint(0xD9F6FF)
		return Goo.clear(make, ball, nil, { unit = 40, clear = 0.74, glow = Goo.PINK, gloss = 4, wobble = 0 })
	end,
	-- A bathtub with all that belongs to it, 20 wide; the bather is a jelly/gummy_glad.
	["jelly/tub"] = function(make)
		local Shape = make.Shape
		local tub = Shape.lathe(
			{ { 0, 0.6 }, { 4, 0.6 }, { 6, 3 }, { 6.6, 6 }, { 7.4, 6.2 }, { 6, 6.6 }, { 0, 5.6 } },
			{ sides = 14, smooth = 1, colour = 0xFFFFFF, soft = 70 }
		):Scale(1.3, 1, 0.95)
		tub:Paint(Goo.PINK, function(_, y)
			return y < 3.4
		end)
		for i = 0, 8 do
			tub:Add(
				Shape.ball(2.4 + 0.9 * (i % 3), 1):Paint(0xE8FBFF):Soft(180),
				-7 + i * 1.8,
				6.7,
				4 * math.sin(i * 2.2)
			)
		end
		for _, side in { -1, 1 } do
			for _, z in { -3, 3 } do
				tub:Add(Shape.ball(2, 1):Paint(Goo.GOLD), side * 4.6, 0.4, z)
			end
		end
		tub:Add(
			Shape.tube(
				{ { 9.6, 4, -2 }, { 10, 17, -2 }, { 6, 20, -2 }, { 3.6, 18, -2 } },
				0.6,
				{ sides = 5, smooth = 1, cap = "round", colour = Goo.GOLD }
			)
		)
		tub:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 1, 1.2 }, { 2.4, -0.4 }, { 0, -0.6 } },
				{ sides = 9, colour = Goo.GOLD }
			),
			3.4,
			17,
			-2
		)
		return Goo.glaze(make, tub, nil, { unit = 12, gloss = 2 })
	end,

	-- Gummy bears: white, the clone brings the colour. 60 tall, 56 from hand to hand.
	["jelly/bear"] = {
		landmark = true,
		make = function(make)
			return Critter.make(make, "bear")
		end,
	},
	["jelly/bear_glad"] = {
		landmark = true,
		make = function(make)
			return Critter.make(make, "bear_glad")
		end,
	},

	-- The same bear for a small place: on a slice of cake, in a bathtub.
	["jelly/gummy"] = function(make)
		return Critter.make(make, "gummy")
	end,
	["jelly/gummy_glad"] = function(make)
		return Critter.make(make, "gummy_glad")
	end,

	-- A small jellyfish, bell 13 across, and its arms, which swing by themselves.
	["jelly/medusa"] = function(make)
		local Shape = make.Shape
		local bell = Shape.lathe(
			{ { 0, 7 }, { 3.6, 6.4 }, { 6, 3.6 }, { 6.8, 0 }, { 5.4, -1.2 }, { 0, 0.6 } },
			{
				sides = 16,
				smooth = 1,
				colour = 0xFFB0E0,
				soft = 180,
				wave = function(a, t)
					return 1 + 0.07 * math.sin(a * 8) * math.max(0, t - 0.4)
				end,
			}
		)
		local solid =
			Goo.look(bell, Shape.new(), Shape, { y = 2.2, apart = 1.9, size = 1.5, wide = 1.8, low = 0.9 })
		solid:Add(Shape.ball(Vector3.new(5, 3.6, 5), 1):Paint(Goo.GOLD):Soft(180), 0, 2.4, -0.4)
		return Goo.clear(make, bell, solid, { unit = 11, clear = 0.25, glow = Goo.GRAPE, gloss = 3 })
	end,
	["jelly/arms"] = function(make)
		local Shape = make.Shape
		local arms = Shape.new()
		Goo.around(6, function(a, i)
			local c, s = math.cos(a), math.sin(a)
			local long = 11 + 4 * (i % 3)
			arms:Add(
				Shape.tube(
					{
						{ c * 3.6, 0, s * 3.6 },
						{ c * 4.6, -long * 0.35, s * 4.6 },
						{ c * 3, -long * 0.7, s * 3 },
						{ c * 4.4, -long, s * 4.4 },
					},
					function(t)
						return 0.8 * (1 - t) + 0.24
					end,
					{ sides = 4, smooth = 1, colour = if i % 2 == 0 then Goo.PINK else 0xFFC4DE, soft = 180 }
				)
			)
		end)
		return { make.Craft.piece(arms:Shade(), "SmoothPlastic", { reflectance = 0.04 }) }
	end,
}

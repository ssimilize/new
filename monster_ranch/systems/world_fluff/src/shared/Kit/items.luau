-- What a flight through Fluff Peaks meets.
local Wool = require(script.Parent.Parent.Wool)

return {
	-- 3.4 studs across: gold, warm, with little curls on the shoulders. She has just been woken and is glad.
	["fluff/star"] = function(make)
		local Shape = make.Shape
		local star = Shape.slab(
			Shape.Outline.star(5, 1.75, 1.04, 0.8),
			0.55,
			{ puff = 0.66, rings = 2, colour = Wool.GOLD }
		)
		star:Split(function(x, y)
			return y * 0.9 - x * 0.35 - 0.62
		end, 0xFFE48A)
		local face = Shape.new()
		Wool.on(star, Wool.face(make, 0.5, { nose = false, blush = 0xFF8F6B }), 0, 0.12, face, 0.06)
		local curls = Shape.new()
		for i = 0, 4 do
			local a = math.rad(90 + i * 72 + 36)
			curls:Add(
				make.Craft.Details.puff(0.62, Wool.PEACH, Wool.SNOW):Turn(0, 0, math.deg(a) - 90),
				math.cos(a) * 0.98,
				math.sin(a) * 0.98,
				0.12
			)
		end
		return {
			make.Craft.piece(star, "Neon", { light = true }),
			make.Craft.piece(face:Add(curls):Minor(), "SmoothPlastic"),
		}
	end,

	-- A hoop of fleece in two colours, 8.4 across, tied with a bow.
	["fluff/ring"] = function(make)
		local Shape = make.Shape
		local hoop = Shape.tube(
			Wool.ring(24, function()
				return 4
			end),
			0.62,
			{ closed = true, sides = 7, smooth = 1, soft = 180, colour = Wool.ROSE }
		)
		hoop:Paint(function(x, y)
			return if math.floor((math.atan2(y, x) / math.pi + 1) * 6) % 2 == 0 then Wool.ROSE else Wool.LEMON
		end)
		local bow = Shape.new()
		for side = -1, 1, 2 do
			bow:Add(
				Shape.ball(Vector3.new(1.5, 1, 0.7), 2):Paint(Wool.BLUE):Turn(0, 0, side * 24),
				side * 0.85,
				4.75,
				0.3
			)
			bow:Add(
				Shape.ball(Vector3.new(0.5, 1.4, 0.35), 2):Paint(Wool.BLUE):Turn(0, 0, side * 24),
				side * 0.45,
				3.7,
				0.75
			)
		end
		bow:Add(Shape.ball(0.75, 2):Paint(Wool.PLUM), 0, 4.6, 0.5)
		return Wool.done(make, hoop, { unit = 5, locks = 100, length = 0.13, seed = 3 }, bow:Minor())
	end,

	-- The glow ring of the dive: a halo with down flying off it.
	["fluff/glow"] = function(make)
		local Shape = make.Shape
		local halo = Shape.tube(
			Wool.ring(20, function()
				return 4.1
			end),
			0.42,
			{ closed = true, sides = 6, smooth = 1, soft = 180, colour = 0xFFE9A6 }
		)
		local down = Shape.new()
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			local long = if i % 2 == 0 then 1.5 else 1
			down:Add(
				Shape.slab(
					Shape.Outline.leaf(long * 1.5, 0.75, 8),
					0.2,
					{ rings = 1, colour = if i % 2 == 0 then Wool.PEACH else Wool.LILAC }
				):Turn(0, 0, math.deg(a) + 20),
				math.cos(a) * 5,
				math.sin(a) * 5,
				-0.1
			)
		end
		return {
			make.Craft.piece(halo, "Neon", { light = true }),
			make.Craft.piece(down:Calm(0.6), "SmoothPlastic"),
		}
	end,

	-- The hazard: a pompom in a very bad mood. It puffs itself up when somebody comes.
	["fluff/puff"] = function(make)
		local Shape = make.Shape
		local ball = Shape.ball(4, 3):Paint(Wool.PLUM)
		local bare = Shape.new()
		Wool.on(
			ball,
			Wool.face(make, 1, { angry = true, mouth = "o", nose = false, blush = Wool.PAD, ink = 0x2E2A57 }),
			0,
			0.25,
			bare,
			0.28
		)
		for side = -1, 1, 2 do
			bare:Add(Shape.ball(Vector3.new(0.95, 0.6, 1.1), 2):Paint(Wool.PEACH), side * 0.8, -2.1, 0.4)
		end
		return Wool.done(make, ball, {
			locks = 210,
			length = 0.2,
			comb = { 0, 0.3, 0 },
			seed = 5,
			where = Wool.bare({ 0, 0.1, 2, 1.15 }),
		}, bare:Minor())
	end,

	-- The nest: a bunny slipper. Somebody forgot it up here, and it is warm.
	["fluff/nest"] = function(make)
		local Shape = make.Shape
		local shoe = Shape.puff(
			{ { 0, 0, 1.4, 2.3 }, { 0, -0.2, -0.6, 2.1 }, { 0, -0.3, -2.4, 2 } },
			{ detail = 4, colour = Wool.ROSE }
		):Scale(1, 0.72, 1)
		shoe:Paint(function(_, y, z, _, ny, _, colour)
			return if ny > 0.35 and z < -0.2 and y > 0.4 then Wool.CREAM else colour
		end)
		local bare = Shape.new()
		Wool.on(shoe, Wool.face(make, 0.85, { nose = 0.5 }), 0, 0.25, bare, 0.16)
		for side = -1, 1, 2 do
			bare:Add(Wool.limb(Shape, {
				{ side * 0.8, 1.2, 1.4 },
				{ side * 1.1, 2.9, 1 },
				{ side * 1.9, 3.5, 0.3 },
				{ side * 2.6, 2.7, -0.1 },
			}, 0.42, Wool.ROSE))
			bare:Add(Wool.limb(Shape, {
				{ side * 0.86, 1.6, 1.62 },
				{ side * 1.1, 2.9, 1.25 },
				{ side * 1.85, 3.4, 0.6 },
			}, 0.24, Wool.CREAM))
		end
		bare:Add(Shape.ball(Vector3.new(4, 0.5, 6.8), 2):Paint(Wool.WOOD), 0, -1.55, -0.4)
		bare:Add(make.Craft.Details.puff(1.5, Wool.CREAM, Wool.SNOW):Turn(-90, 0, 0), 0, 0, -4.1)
		return Wool.done(make, shoe, {
			locks = 110,
			length = 0.11,
			comb = { 0, 0, -1 },
			where = Wool.bare({ 0, 0.1, 3.4, 1.9 }),
		}, bare:Minor())
	end,

	-- The weather cell: a dream catcher, 12 across.
	["fluff/cell"] = function(make)
		local Shape = make.Shape
		local hoop = Shape.tube(
			Wool.ring(20, function()
				return 5
			end),
			0.55,
			{ closed = true, sides = 6, smooth = 1, soft = 180, colour = Wool.LILAC }
		)
		local web = Shape.new()
		for i = 0, 4 do
			local a, b = math.rad(90 + i * 144), math.rad(90 + (i + 1) * 144)
			web:Add(
				Wool.line(
					Shape,
					{ { math.cos(a) * 4.8, math.sin(a) * 4.8 }, { math.cos(b) * 4.8, math.sin(b) * 4.8 } },
					0.16,
					Wool.GOLD
				)
			)
		end
		for i = -1, 1 do
			web:Add(
				Shape.ball(Vector3.new(1, 3.2, 0.3), 2)
					:Paint(if i == 0 then Wool.MINT else Wool.PEACH)
					:Turn(0, 0, i * 14),
				i * 2.9,
				-7 - (1 - math.abs(i)) * 0.8,
				0
			)
			web:Add(Shape.ball(0.8, 2):Paint(Wool.GOLD), i * 2.6, -5.2 - (1 - math.abs(i)) * 0.6, 0)
		end
		return Wool.done(make, hoop, { unit = 6, locks = 100, length = 0.13 }, web:Minor())
	end,
}

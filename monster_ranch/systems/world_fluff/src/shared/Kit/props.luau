-- Things on the islands: a bedroom that has gone on growing. Feet on the origin.
local Wool = require(script.Parent.Parent.Wool)

return {
	-- A tea cosy with somebody at home, 10 high.
	["fluff/hut"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 0 }, { 5, 0 }, { 5.6, 2.4 }, { 5, 5.6 }, { 2.6, 8.2 }, { 0, 9 } },
			{ sides = 14, smooth = 1, colour = Wool.BLUE }
		)
		body:Paint(function(_, y, _, _, _, _, colour)
			return if y > 3.4 and y < 5 then Wool.CREAM elseif y > 5 then Wool.PLUM else colour
		end)
		local bare = Shape.new()
		bare:Add(make.Craft.Details.puff(3, Wool.ROSE, Wool.SNOW), 0, 8.6, 0)
		Wool.on(body, Wool.disc(Shape, 3, 4.2, Wool.INK, 12), 0, 1.9, bare, 0.12)
		Wool.on(body, Wool.disc(Shape, 2.4, 3.6, Wool.LEMON, 12), 0, 1.8, bare, 0.2)
		for side = -1, 1, 2 do
			Wool.on(body, Wool.disc(Shape, 1.7, 1.7, Wool.LEMON, 10), side * 2.2, 5.9, bare, 0.2)
		end
		bare:Add(Shape.tube({ { 5, 2, 0 }, { 7.6, 2.4, 0 }, { 7.4, 5, 0 }, { 4.8, 5.6, 0 } }, 0.7, {
			sides = 5,
			smooth = 2,
			soft = 180,
			colour = Wool.CREAM,
		}))
		return Wool.done(
			make,
			body,
			{ locks = 150, length = 0.11, where = Wool.bare({ 0, 2, 5.5, 2.8 }) },
			bare:Minor()
		)
	end,

	-- A tree: three pompoms on a crooked stick.
	["fluff/tree"] = function(make)
		local Shape = make.Shape
		local crown = Shape.bunch({
			{ 0, 9, 0, 3.4, Wool.MINT },
			{ 2.8, 6.4, 0.6, 2.2, Wool.LEMON },
			{ -2.6, 6.8, -0.4, 2.3, Wool.ROSE },
		}, { detail = 3 })
		local trunk = Wool.limb(Shape, { { 0, -0.4, 0 }, { 0.5, 3, 0 }, { -0.2, 7, 0 } }, 0.7, Wool.WOOD, 1)
		return Wool.done(make, crown, { locks = 130, length = 0.16, comb = { 0, 0.4, 0 } }, trunk)
	end,

	-- The night light: a mushroom that glows.
	["fluff/lamp"] = function(make)
		local Shape = make.Shape
		local foot = Shape.lathe(
			{ { 0, 0 }, { 1.3, 0 }, { 0.9, 1.2 }, { 1, 3.6 }, { 0, 3.8 } },
			{ sides = 10, smooth = 1, colour = Wool.CREAM }
		)
		Wool.on(foot, Wool.face(make, 0.6, { nap = true, nose = false }), 0, 2.1, foot, 0.08)
		local cap = Shape.ball(Vector3.new(6, 4, 6), 4):Paint(0xFF9E7A)
		cap:Warp(function(x, y, z)
			return x, if y < 0 then y * 0.35 else y, z
		end)
		local dots = Shape.new()
		for i = 0, 4 do
			local a = i / 5 * 6.28
			dots:Add(
				Shape.ball(Vector3.new(1.2, 0.5, 1.2), 1):Paint(0xFFF0CE):Turn(0, 0, 0),
				math.cos(a) * 1.9,
				5,
				math.sin(a) * 1.9
			)
		end
		return {
			make.Craft.piece(foot, "SmoothPlastic"),
			make.Craft.piece(Shape.new():Add(cap, 0, 3.9, 0):Add(dots:Minor()), "Neon", { light = true }),
		}
	end,

	-- A bed with nobody in it, or so it seems: the hump under the blanket breathes, two feet look out.
	["fluff/bed"] = function(make)
		local Shape = make.Shape
		local blanket = Shape.ball(Vector3.new(7.4, 4.6, 9), 3, 3):Paint(Wool.BLUE):Move(0, 2.7, 0)
		blanket:Split(function(_, _, z)
			return 0.5 - math.abs(z - 1.4)
		end, Wool.CREAM)
		local bare = Shape.new()
		bare:Add(
			Shape.box(Vector3.new(8.4, 1.4, 11), { round = 0.4, steps = 1, colour = Wool.WOOD }),
			0,
			1.3,
			-0.4
		)
		bare:Add(Shape.ball(Vector3.new(8.6, 7, 1.2), 3, 3):Paint(Wool.WOOD), 0, 3.6, -5.9)
		bare:Add(Wool.pillow(Shape, 6, 2, 3.4, Wool.SNOW, nil, 2), 0, 4.2, -4)
		for side = -1, 1, 2 do
			bare:Add(Wool.paw(make, 2.2, Wool.PEACH), side * 1.5, 2.8, 4.9)
			for _, z in { -5, 4.4 } do
				bare:Add(Shape.ball(1.5, 2):Paint(Wool.GOLD), side * 3.6, 0.5, z)
			end
		end
		return Wool.done(make, blanket, { locks = 60, length = 0.08, comb = { 0, 0, 1 } }, bare:Minor())
	end,

	-- A hot-water bottle, the warmest person up here.
	["fluff/bottle"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(5, 7, 2.4), 3, 2.8):Paint(Wool.PEACH):Move(0, 3.9, 0)
		local bare = Shape.new()
		Wool.on(body, Wool.face(make, 1.1, { mouth = "open", nose = false }), 0, 4.6, bare, 0.12)
		bare:Add(
			Shape.lathe(
				{ { 0.8, 0 }, { 0.7, 1 }, { 1.2, 1.2 }, { 1.2, 1.9 }, { 0, 2 } },
				{ sides = 8, smooth = 1, colour = Wool.PLUM }
			),
			0,
			7.1,
			0
		)
		for side = -1, 1, 2 do
			bare:Add(Shape.ball(Vector3.new(1.5, 0.9, 2), 2):Paint(Wool.PLUM), side * 1.2, 0.45, 0.3)
		end
		return Wool.done(
			make,
			body,
			{ locks = 80, length = 0.11, where = Wool.bare({ 0, 4.3, 1.3, 1.9 }) },
			bare:Minor()
		)
	end,

	-- A hair brush, standing: somebody combs this world every morning.
	["fluff/brush"] = function(make)
		local Shape = make.Shape
		local back = Shape.ball(Vector3.new(4.4, 6.6, 1.6), 3, 2.4):Paint(Wool.PLUM):Move(0, 7.4, 0)
		back:Add(Wool.limb(Shape, { { 0, 0, 0 }, { 0, 2.4, 0 }, { 0, 4.8, 0 } }, function(share)
			return 0.8 - 0.25 * share
		end, Wool.PLUM, 1))
		for i = -2, 2 do
			for j = -1, 1 do
				back:Add(
					Shape.box(Vector3.new(0.2, 0.2, 1.6), { colour = Wool.CREAM }):Minor(),
					j * 1.1,
					7.4 + i * 1.05,
					1.4
				)
			end
		end
		back:Add(make.Craft.Details.puff(1.7, Wool.LEMON, Wool.SNOW):Turn(90, 0, 0), 0.6, 8.2, 1.5)
		return { make.Craft.piece(back:Shade({}), "SmoothPlastic") }
	end,

	-- The fence that sheep are counted at, 12 long.
	["fluff/fence"] = function(make)
		local Shape = make.Shape
		local fence = Shape.new()
		for i = 0, 2 do
			fence:Add(
				Shape.ball(Vector3.new(1.5, 5.4 - i % 2 * 0.5, 1.2), 2, 3):Paint(Wool.SNOW),
				(i - 1) * 4.6,
				2.4,
				0
			)
		end
		for i = 0, 1 do
			fence:Add(
				Shape.ball(Vector3.new(12.6, 0.95, 0.8), 2, 4):Paint(Wool.PEACH):Turn(0, 0, i * 4 - 2),
				0,
				1.7 + i * 1.9,
				0.4
			)
		end
		return { make.Craft.piece(fence:Shade({}), "SmoothPlastic") }
	end,

	-- The pile of all pillows that nobody needs right now.
	["fluff/pile"] = function(make)
		local Shape = make.Shape
		local pile = Shape.new()
		for i, colour in { Wool.LEMON, Wool.ROSE, Wool.MINT, Wool.LILAC } do
			pile:Add(
				Wool.pillow(Shape, 8.4 - i * 0.9, 2.4, 7 - i * 0.7, colour, nil, 3)
					:Turn(i % 2 * 6 - 3, i * 24, i % 2 * -8 + 4),
				math.sin(i * 2) * 0.5,
				i * 1.8 - 0.5,
				0
			)
		end
		return { make.Craft.piece(pile:Shade({}), "SmoothPlastic") }
	end,

	-- One pillow with a grin, thrown in the great fight. 20 across.
	["fluff/cushion"] = function(make)
		local Shape = make.Shape
		local body = Wool.pillow(Shape, 20, 8, 20, Wool.LEMON, Wool.PAD, 4)
		local bare = Shape.new()
			:Add(Wool.face(make, 3.4, { mouth = "open", nose = false }):Turn(90, 0, 0), 0, -4.7, -1)
		bare:Add(Wool.face(make, 3.4, { mouth = "open", nose = false }):Turn(-90, 0, 0), 0, 4.7, 1)
		return Wool.done(make, body, { locks = 30, length = 0.1 }, bare:Minor())
	end,

	-- A feather, 8 long, bent: what everything here leaves behind.
	["fluff/feather"] = function(make)
		local Shape = make.Shape
		local feather = Shape.slab(Shape.Outline.leaf(8, 2.6, 10), 0.35, { rings = 1, colour = Wool.SNOW })
		feather:Paint(function(x, y)
			return if x < -1.8 then Wool.LILAC elseif y > 0 then Wool.SNOW else Wool.CREAM
		end)
		feather:Bend(38)
		return { make.Craft.piece(feather, "SmoothPlastic") }
	end,
}

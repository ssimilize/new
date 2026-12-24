--[[
	Who lives in the Sugar Kingdom besides the king: the guard, biscuits in uniform (22 high, on y = 0, front +z), their captain, who is
	half as high and twice as loud, cupcakes who look down through the floor, and the one cake that has no cherry.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Sweet = require(script.Parent.Parent.Sweet)

local TAU = 2 * math.pi
local BAKED, BROWN = 0xE09A50, 0xB4642C

-- A biscuit that has risen well: round limbs, a big head, flat like a cushion.
local GUARD = Skin.field({
	{ 0, 14.6, 0, 6.2 },
	{ 0, 7.4, 0, 4.4 },
	{ 0, 5.6, 0, 4.2 },
	{ -3.4, 9, 0, 2, -7.4, 6.4, 0.4, 2 },
	{ 3.4, 9, 0, 2, 7.4, 6.4, 0.4, 2 },
	{ -2.4, 4, 0, 2.6, -3.2, 1.8, 0.4, 2.3 },
	{ 2.4, 4, 0, 2.6, 3.2, 1.8, 0.4, 2.3 },
	-- Cheeks.
	{ -3.4, 12.6, 2.6, 2.6 },
	{ 3.4, 12.6, 2.6, 2.6 },
}, 0.7)

local function biscuit(Shape: any, detail: number): any
	local out =
		Skin.make(Shape, GUARD, { detail = detail, centre = { 0, 8.6, 0 }, reach = 16, colour = BAKED })
	-- Darker at the edge, where the oven was hotter.
	out:Paint(function(_, _, _, _, _, nz)
		return Shape.Colour.mix(BAKED, BROWN, math.clamp(0.75 - math.abs(nz) * 1.1, 0, 0.7))
	end)
	out:Scale(1, 1, 0.72)
	return Sweet.lit(out, { deep = 0.45, calm = 0.8 })
end

-- A wavy line of icing around a limb or along a hem, laid on the front.
local function icing(Shape: any, body: any, out: any, points: { { number } }, thick: number, colour: any)
	local line = {}
	for i, p in points do
		line[i] = { p[1], p[2], (body:Front(p[1], p[2]) or 1.6) + thick * 0.3 }
	end
	out:Add(
		Sweet.lit(
			Shape.tube(line, thick, { sides = 6, smooth = 2, colour = colour }),
			{ deep = 0.4, calm = 0.9 }
		)
	)
end

local function guard(make)
	local Shape = make.Shape
	local out = biscuit(Shape, 8)
	local body = out:Clone()
	local more = Shape.new()
	Sweet.face(Shape, body, more, {
		size = 2.9,
		apart = 2.5,
		y = 14.4,
		iris = 0x3E9C7A,
		mouth = "smile",
		wide = 1.8,
		low = 2.7,
		points = 18,
		cheek = 0xFF8A70,
		lift = 0.12,
	})
	-- His uniform is icing: a white braid on wrists and ankles, two buttons, a sash.
	for side = -1, 1, 2 do
		icing(
			Shape,
			body,
			more,
			{ { side * 5.6, 9.4 }, { side * 6, 8 }, { side * 5.2, 7.2 }, { side * 5.6, 5.8 } },
			0.42,
			Sweet.CREAM
		)
		icing(
			Shape,
			body,
			more,
			{ { side * 1.2, 3.2 }, { side * 2.4, 3.9 }, { side * 3.6, 3.2 }, { side * 4.8, 3.9 } },
			0.42,
			Sweet.CREAM
		)
	end
	icing(Shape, body, more, { { -3.6, 10.2 }, { -1.4, 8.4 }, { 1.4, 6.6 }, { 3.4, 5 } }, 0.62, Sweet.ROSE)
	for i = 0, 1 do
		local gum =
			Sweet.lit(Shape.ball(1.5, 2):Paint(if i == 0 then Sweet.CHERRY else Sweet.MINT), { deep = 0.3 })
		more:Add(gum, 1.9 - i * 0.6, 8.6 - i * 3.4, (body:Front(1.9 - i * 0.6, 8.6 - i * 3.4) or 3) + 0.2)
	end
	-- A tall hat of chocolate with a brim of cream and a strawberry.
	local hat = Shape.lathe({ { 5.2, 18.2 }, { 5, 19 }, { 4.6, 25 }, { 5, 26.6 }, { 0, 27.6 } }, {
		sides = 20,
		smooth = 1,
		colour = Sweet.CHOC,
		open = true,
	}):Outward()
	Sweet.lit(hat, { deep = 0.5, calm = 0.85 })
	local brim = {}
	for i = 0, 13 do
		local a = i / 14 * TAU
		brim[i + 1] = { math.cos(a) * 5.1, 18.6 + 0.35 * math.sin(a * 7), math.sin(a) * 4.8 }
	end
	more:Add(
		Sweet.lit(
			Shape.tube(brim, 0.95, { sides = 7, closed = true, smooth = 1, colour = Sweet.CREAM }),
			{ deep = 0.5 }
		)
	)
	more:Add(hat)
	more:Add(Sweet.lit(Shape.ball(Vector3.new(3, 3.2, 3), 3):Paint(Sweet.CHERRY), { deep = 0.4 }), 0, 28.4, 0)
	more:Add(Sweet.fill(Shape, Shape.Outline.heart(2.6, 14), Sweet.GOLD), 0, 22.6, 4.95)
	-- Shouldered: a stick of candy.
	local stick = Shape.tube(
		{
			{ 7.6, 3.4, 1.6 },
			{ 8.4, 20, 0.8 },
			{ 8.6, 23, 0.8 },
			{ 10.4, 24.8, 0.8 },
			{ 12, 23.6, 0.8 },
			{ 11.8, 21.8, 0.8 },
		},
		0.85,
		{
			sides = 7,
			smooth = 3,
			colour = 0xFFFFFF,
		}
	)
	stick:Paint(function(x, y)
		return if (y * 0.42 + x * 0.3) % 1 < 0.5 then Sweet.CHERRY else 0xFFFFFF
	end)
	more:Add(Sweet.lit(stick, { deep = 0.35 }))
	return Sweet.with(make, out, more)
end

-- The captain: 13 high with his hat, a moustache of icing, a lollipop to point with, and he is beside himself.
local function captain(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 7.4, 0, 4.8 },
		{ 0, 3, 0, 3 },
		{ -2, 3.6, 0, 1.4, -5, 2.6, 0.8, 1.4 },
		{ 2, 4, 0, 1.4, 6, 7, 1, 1.4 },
		{ -1.4, 1.2, 0.2, 1.5 },
		{ 1.4, 1.2, 0.2, 1.5 },
		{ -2.6, 6.2, 2.2, 2 },
		{ 2.6, 6.2, 2.2, 2 },
	}, 0.6)
	local out = Skin.make(Shape, field, { detail = 7, centre = { 0, 5, 0 }, reach = 11, colour = BAKED })
	out:Paint(function(_, _, _, _, _, nz)
		return Shape.Colour.mix(0xE8A458, BROWN, math.clamp(0.75 - math.abs(nz) * 1.1, 0, 0.7))
	end)
	Sweet.lit(out, { deep = 0.45, calm = 0.8 })
	local body = out:Clone()
	local more = Shape.new()
	Sweet.face(Shape, body, more, {
		size = 2.7,
		apart = 1.9,
		y = 8.2,
		iris = 0x9A5A2A,
		mouth = "sing",
		wide = 2.4,
		low = 3.1,
		points = 18,
		cheek = 0xFF7A6A,
		lift = 0.1,
	})
	for side = -1, 1, 2 do
		icing(
			Shape,
			body,
			more,
			{ { side * 0.2, 6.2 }, { side * 1.6, 6.3 }, { side * 2.8, 5.6 }, { side * 3.6, 6.4 } },
			0.55,
			Sweet.CREAM
		)
		icing(
			Shape,
			body,
			more,
			{ { side * 0.8, 10.6 }, { side * 2, 10.2 }, { side * 2.9, 10.8 } },
			0.3,
			Sweet.CHOC
		)
	end
	-- A cocked hat with a border of gold and a plume of cream.
	local hat = Shape.slab(
		Sweet.round({ { -7, 0 }, { 7, 0 }, { 3.4, 4.6 }, { 0, 5.4 }, { -3.4, 4.6 } }, 1.4, 3),
		3.6,
		{
			puff = 1.2,
			rings = 2,
			colour = Sweet.CHOC,
		}
	)
	more:Add(Sweet.lit(hat, { deep = 0.5 }), 0, 10.6, 0.4)
	more:Add(
		Sweet.lit(
			Shape.tube(
				{ { -6.8, 11.2, 2.6 }, { 0, 10.8, 3.6 }, { 6.8, 11.2, 2.6 } },
				0.5,
				{ sides = 6, smooth = 2, colour = Sweet.GOLD }
			),
			{ deep = 0.35 }
		)
	)
	more:Add(Sweet.lit(Sweet.cream(Shape, 2, 4.4, { sides = 14, folds = 5 }), { deep = 0.5 }), 0, 15.2, 0.4)
	-- The lollipop he points with.
	more:Add(Shape.tube({ { 6, 6.4, 1.6 }, { 8.4, 13, 1.6 } }, 0.36, { sides = 6, colour = 0xFFFFFF }))
	local pop = Shape.slab(Shape.Outline.circle(3, 20), 1.1, { puff = 0.4, rings = 1, colour = Sweet.ROSE })
	pop:Paint(function(x, y)
		local far, a = math.sqrt(x * x + y * y), math.atan2(y, x)
		return if (a / TAU * 2 + far * 0.36) % 1 < 0.5 then Sweet.ROSE else 0xFFFFFF
	end)
	more:Add(Sweet.lit(pop, { deep = 0.3 }), 9.4, 15.6, 1.6)
	return Sweet.with(make, out, more)
end

-- ─── Cupcakes ───────────────────────────────────────────────────────────────────────

-- 13 wide, 17 high, 0 in the middle; asleep they breathe, and she who is awake looks down at whoever comes.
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

-- ─── The cake without a cherry ──────────────────────────────────────────────────────

local CAKE = { { 0, 27 }, { 25, 27 }, { 27.4, 26 }, { 28, 23.6 }, { 28.6, 2 }, { 27.6, 0 }, { 0, 0 } }
local LOOK = { x = 0.4, y = 15.4 }

local function crumb(Shape: any, sides: number, rows: number): any
	return Sweet.turned(Shape, sides, rows, Sweet.SPONGE, function(a, t)
		local r, y = Sweet.along(CAKE, 0.3 + 0.4 * t)
		if t >= 1 then
			r, y = 27.6, 0
		end
		if a > math.pi then
			a -= TAU
		end
		local push = 0
		for side = -1, 1, 2 do
			push += 2 * math.exp(-((a - side * 0.62) / 0.26) ^ 2 - ((y - 8.6) / 4.6) ^ 2)
			push -= 1.4 * math.exp(-((a - side * LOOK.x) / 0.16) ^ 2 - ((y - LOOK.y) / 4) ^ 2)
		end
		return r + push, y
	end)
end

-- The top storey, 56 wide and 27 high, on y = 0: rose icing that runs down like a fringe, and a crown of cream that waits.
local function cake(make)
	local Shape = make.Shape
	local out = crumb(Shape, 44, 10)
	-- Its layers, seen where the icing does not reach.
	out:Split(function(x, y, z)
		return if z > 8 and math.abs(x) < 17 then -1 else 1.1 - math.abs(y - 9)
	end, function()
		return Sweet.ROSE
	end)
	Sweet.lit(out, { deep = 0.45, calm = 0.8 })
	local cap = Sweet.icing(Shape, CAKE, {
		low = 30.5,
		long = 12,
		drips = 10,
		thick = 1.5,
		colour = 0xFFA6C0,
		rows = 4,
		seed = 8,
	})
	Sweet.lit(cap, { deep = 0.5, calm = 0.85 })
	local more = Shape.new()
	more:Add(Sweet.lit(Sweet.cream(Shape, 11, 12, { sides = 22 }), { deep = 0.5, calm = 0.85 }), 0, 28, 0)
	-- Little swirls all around, strawberries between them.
	for i = 0, 5 do
		local a = i / 6 * TAU
		more:Add(
			Sweet.lit(Sweet.cream(Shape, 4.2, 5.4, { sides = 10, folds = 5 }), { deep = 0.5 }),
			math.sin(a) * 20,
			27.8,
			math.cos(a) * 20
		)
		local b = a + TAU / 12
		more:Add(
			Sweet.lit(Shape.ball(Vector3.new(4.6, 5.6, 4.6), 3):Paint(Sweet.CHERRY), { deep = 0.4 }),
			math.sin(b) * 20,
			29.6,
			math.cos(b) * 20
		)
	end
	local body = out:Clone()
	for side = -1, 1, 2 do
		Sweet.on(body, Sweet.disc(Shape, 6, 3.8, 0xFF9A86, 16), side * 16.6, 9.4, more, 0.3)
	end
	return Sweet.with(make, out:Add(cap), more)
end

local function face(kind: string)
	return function(make)
		local Shape = make.Shape
		local body = crumb(Shape, 52, 12)
		local out = Shape.new()
		for side = -1, 1, 2 do
			local x = math.sin(LOOK.x) * 28 * side
			if kind == "sad" then
				-- Eyes that swim, brows that ask.
				local eye = Shape.lathe(
					{ { 4.7, -0.6, true }, { 4.5, 0.6 }, { 3.4, 1.4 }, { 1.8, 1.8 }, { 0, 1.9 } },
					{ sides = 24, colour = Sweet.INK, open = true }
				)
					:Outward()
					:Turn(90, 0, 0)
					:Scale(1, 1.18, 1)
				eye:Paint(function(_, y)
					return Shape.Colour.mix(0xC46A3C, Sweet.INK, math.clamp(0.55 + y * 0.2, 0, 1))
				end)
				eye:Calm(0.95)
				eye:Add(Sweet.disc(Shape, 3.6, 3.8, 0xFFFFFF, 14), -1.2, 1.9, 1.9)
				eye:Add(Sweet.disc(Shape, 2, 2, 0xFFFFFF, 10), 1.4, -2.4, 1.8)
				eye:Add(Sweet.bowl(Shape, 7, 2.2, 0xBFEFFF, 12), 0, -2.8, 1.75)
				Sweet.on(body, eye, x, LOOK.y, out, 0.5)
				Sweet.on(
					body,
					Sweet.line(
						Shape,
						{ { -side * 3.4, 2 }, { 0, 0.8 }, { side * 3.2, -1 } },
						1.3,
						Sweet.CHOC,
						true
					),
					x * 0.98,
					23.4,
					out,
					1.9
				)
			else
				local arc = {}
				for i = 0, 8 do
					local a = math.pi * (0.06 + 0.88 * i / 8)
					arc[i + 1] = { math.cos(a) * 4.6, math.sin(a) * 4.6 - 2 }
				end
				Sweet.on(body, Sweet.line(Shape, arc, 1.7, Sweet.INK, true), x, LOOK.y, out, 0.9)
			end
		end
		if kind == "sad" then
			Sweet.on(
				body,
				Sweet.line(
					Shape,
					{ { -3, -0.9 }, { -1.2, 0.7 }, { 1.2, 0.7 }, { 3, -0.9 } },
					1.1,
					Sweet.INK,
					true
				),
				0,
				8.2,
				out,
				0.6
			)
		else
			local mouth = Sweet.bowl(Shape, 11, 7, Sweet.MOUTH, 22)
			mouth:Add(Sweet.disc(Shape, 6.4, 3.4, Sweet.TONGUE, 14), 0, -4.4, 0.25)
			Sweet.on(body, mouth, 0, 11.4, out, 0.9)
		end
		return Sweet.with(make, out:Plain("ball"))
	end
end

return Far.Recipes({
	["sugar/guard"] = { landmark = true, make = guard },
	["sugar/captain"] = captain,
	["sugar/cupcake"] = cupcake,
	["sugar/cake"] = { landmark = true, make = cake },
	["sugar/cake_sad"] = face("sad"),
	["sugar/cake_happy"] = face("happy"),
}, { "sugar/cupcake" }, { ["sugar/cake"] = 0.003, ["sugar/captain"] = 0.003, ["sugar/guard"] = 0.003 })

--[[
	Suction Night: the bell, what the Muchlings wear and carry, and the Baron's machine.

	  night/bell        on its post, the ribbon with a ring at its end hangs down       origin = the foot, front +z
	  night/gap         a gap in the hedge where a way begins: two posts, a string of little flags          origin = the ground, 9 wide
	  night/vac         a vacuum cleaner on the back; origin = between the shoulders      night/hose   from the shoulder forward, along +z
	  night/hat_<kind>  what he wears says what makes him laugh; origin = the top of the head, about 1.6 wide
	  night/umbrella    origin = the hand       night/pillow   origin = its middle       night/parcel   origin = its underside
	  night/chair       a sheet over somebody who thinks he is a chair; origin = the ground
	  night/machine     the Baron's cart: a boiler with a face, a funnel, three wheels; origin = the ground, front +z, 12 tall
	  night/lantern     a guest's light on the fence; origin = the hook
]]
local TAU = math.pi * 2
local MUSTARD, CREAM, NIGHT, STEEL, PINK, TEAL = 0xFFC52E, 0xFFF6E0, 0x33204A, 0xCFE4F5, 0xFF7E9D, 0x4FC3C9
local WOOD, RED, GREEN, BRASS, BLUE = 0xB9793F, 0xE94F4A, 0x67C26B, 0xF2B63C, 0x5B8DEF

local kit = {}

local function dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.24 })
end

local function ring(Shape: any, r: number, thick: number, colour: number, count: number?): any
	local points = {}
	for i = 1, count or 10 do
		local a = i / (count or 10) * TAU
		points[i] = { math.cos(a) * r, math.sin(a) * r, 0 }
	end
	return Shape.tube(points, thick, { sides = 6, smooth = 1, closed = true, colour = colour })
end

kit["night/bell"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.7 }, { 1.7, 0.6 }, { 1.9, 0.2 }, { 1.7, 0 }, { 0, 0 } },
		{ sides = 14, smooth = 1, colour = 0x8E7BB8 }
	)
	out:Add(
		Shape.tube(
			{ { 0, 0.4, 0 }, { -0.12, 4, 0 }, { 0.05, 8.4, 0 } },
			0.42,
			{ sides = 8, smooth = 2, colour = WOOD }
		)
	)
	-- The arm is curled like the handle of an umbrella; the bell hangs from it.
	out:Add(Shape.tube({
		{ 0, 7.6, 0 },
		{ 0.1, 9.2, 0 },
		{ 1.2, 10.2, 0 },
		{ 2.5, 9.9, 0 },
		{ 3, 8.9, 0 },
	}, 0.32, { sides = 7, smooth = 2, colour = WOOD }))
	out:Add(
		Shape.lathe({
			{ 0, 2.7 },
			{ 0.5, 2.62 },
			{ 1.0, 2.1 },
			{ 1.2, 1.2 },
			{ 1.75, 0.35 },
			{ 1.95, 0 },
			{ 1.6, 0.02 },
			{ 0, 0.5 },
		}, { sides = 18, smooth = 1, colour = BRASS }),
		3,
		6,
		0
	)
	out:Add(Shape.ball(Vector3.new(0.9, 0.9, 0.9), 2):Paint(0xC9822B), 3, 5.95, 0)
	out:Add(
		Shape.tube(
			{ { 3, 5.6, 0 }, { 3.15, 4.4, 0.1 }, { 3, 3.3, 0 } },
			0.14,
			{ sides = 5, smooth = 2, colour = RED }
		)
	)
	out:Add(ring(Shape, 0.5, 0.13, RED), 3, 2.75, 0)
	return dress(make, out, 5, 0.12)
end

kit["night/gap"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(Shape.tube({ { side * 4.5, -0.4, 0 }, { side * 4.7, 3, 0 }, { side * 4.4, 6.2, 0 } }, 0.42, {
			sides = 7,
			smooth = 1,
			colour = WOOD,
		}))
		out:Add(Shape.ball(Vector3.new(1.3, 1.3, 1.3), 2):Paint(MUSTARD), side * 4.4, 6.7, 0)
	end
	out:Add(Shape.tube({ { -4.4, 6, 0 }, { -2, 5, 0 }, { 0, 4.7, 0 }, { 2, 5, 0 }, { 4.4, 6, 0 } }, 0.09, {
		sides = 4,
		smooth = 2,
		colour = CREAM,
	}))
	for i, colour in { PINK, TEAL, MUSTARD, GREEN, RED } do
		local x = (i - 3) * 1.45
		out:Add(
			Shape.box(Vector3.new(0.85, 0.85, 0.1), { colour = colour }):Turn(0, 0, 45),
			x,
			4.25 + math.abs(i - 3) * 0.22,
			0
		)
	end
	return dress(make, out, 4, 0.1)
end

kit["night/vac"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 1.9 },
		{ 0.5, 1.85 },
		{ 0.72, 1.5 },
		{ 0.78, 0.3 },
		{ 0.6, 0 },
		{ 0, 0 },
	}, { sides = 10, colour = TEAL })
	out:Add(ring(Shape, 0.8, 0.1, CREAM):Turn(90, 0, 0), 0, 1.1, 0)
	out:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.3), 2):Paint(RED), 0, 0.75, -0.7)
	out:Add(Shape.tube({ { 0, 1.8, 0 }, { 0.2, 2.4, 0 }, { 0.75, 2.4, 0.2 }, { 1, 1.7, 0.5 } }, 0.2, {
		sides = 6,
		smooth = 2,
		colour = 0x6E86A8,
	}))
	return dress(make, out, 1.8, 0.06)
end

kit["night/hose"] = function(make)
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, 0, 0 }, { 0.15, -0.35, 0.7 }, { 0.05, -0.2, 1.7 }, { 0, 0, 2.4 } },
		0.2,
		{ sides = 6, smooth = 2, colour = 0x6E86A8 }
	)
	out:Add(
		Shape.lathe(
			{ { 0.62, 0.8 }, { 0.68, 0.7 }, { 0.26, 0 }, { 0, 0 } },
			{ sides = 12, smooth = 1, colour = RED }
		)
			:Turn(90, 0, 0),
		0,
		0,
		2.2
	)
	return dress(make, out, 1.6, 0.06)
end

-- ─── What he wears says what makes him laugh ────────────────────────────────────────

local hats: { [string]: (any) -> any } = {}

function hats.nib(Shape) -- bounce: a spring with a ball
	local points = {}
	for i = 0, 16 do
		local a = i / 16 * TAU * 2.5
		points[i + 1] = { math.cos(a) * 0.42, i * 0.075, math.sin(a) * 0.42 }
	end
	local out = Shape.tube(points, 0.09, { sides = 5, smooth = 1, colour = STEEL })
	return out:Add(Shape.ball(Vector3.new(0.75, 0.75, 0.75), 2):Paint(RED), 0, 1.45, 0)
end

function hats.pip(Shape) -- slide: a tea tray one sits on
	return Shape.box(Vector3.new(1.9, 0.16, 1.4), { colour = RED })
		:Turn(0, 0, 12)
		:Add(Shape.box(Vector3.new(1.4, 0.08, 0.95), { colour = CREAM }):Turn(0, 0, 12), 0, 0.12, 0)
end

function hats.tub(Shape) -- wet: a bath tub with foam
	local out = Shape.lathe({ { 0, 0.3 }, { 0.8, 0.55 }, { 1, 0.7 }, { 0.95, 0.35 }, { 0.6, 0 }, { 0, 0 } }, {
		sides = 14,
		smooth = 1,
		colour = CREAM,
	})
	for i = 0, 4 do
		local a = i / 5 * TAU
		out:Add(
			Shape.ball(Vector3.one * 0.5, 2):Paint(0xBFE9FF),
			math.cos(a) * 0.45,
			0.72,
			math.sin(a) * 0.45
		)
	end
	return out
end

function hats.vroom(Shape) -- spin: a propeller
	local out = Shape.lathe(
		{ { 0, 0.5 }, { 0.5, 0.42 }, { 0.8, 0 }, { 0, 0 } },
		{ sides = 12, smooth = 1, colour = MUSTARD }
	)
	out:Add(Shape.box(Vector3.new(2.3, 0.08, 0.42), { colour = RED }):Turn(8, 0, 0), 0, 0.72, 0)
	return out:Add(Shape.ball(Vector3.one * 0.32, 2):Paint(BLUE), 0, 0.72, 0)
end

function hats.snatch(Shape) -- throw: a sling
	local out = Shape.tube({ { 0, 0, 0 }, { 0, 0.7, 0 } }, 0.16, { sides = 6, colour = WOOD })
	for _, side in { -1, 1 } do
		out:Add(Shape.tube({ { 0, 0.6, 0 }, { side * 0.5, 0.95, 0 }, { side * 0.6, 1.5, 0 } }, 0.14, {
			sides = 6,
			smooth = 1,
			colour = WOOD,
		}))
	end
	return out:Add(Shape.tube({ { -0.6, 1.4, 0 }, { 0, 1.15, -0.45 }, { 0.6, 1.4, 0 } }, 0.08, {
		sides = 4,
		smooth = 1,
		colour = PINK,
	}))
end

function hats.dusty(Shape) -- leaf: a feather duster
	local out = Shape.tube({ { 0, 0, 0 }, { 0, 0.5, 0 } }, 0.12, { sides = 6, colour = WOOD })
	for i = 0, 6 do
		local a = i / 7 * 360
		out:Add(
			Shape.slab(Shape.Outline.leaf(1.1, 0.5, 3), 0.1, {
				colour = if i % 2 == 0 then GREEN else 0xA6DD7A,
			}):Turn(38, a, 0),
			math.sin(math.rad(a)) * 0.35,
			0.85,
			math.cos(math.rad(a)) * 0.35
		)
	end
	return out
end

function hats.drip(Shape) -- light: a candle
	local out = Shape.lathe(
		{ { 0, 1 }, { 0.36, 0.95 }, { 0.4, 0.1 }, { 0.95, 0.08 }, { 0.95, -0.05 }, { 0, -0.05 } },
		{
			sides = 12,
			smooth = 1,
			colour = CREAM,
		}
	)
	return out:Add(Shape.ball(Vector3.new(0.36, 0.62, 0.36), 2):Paint(MUSTARD), 0, 1.35, 0)
end

function hats.coat(Shape) -- music: the horn of a gramophone
	return Shape.lathe({ { 1.15, 1.5 }, { 1.2, 1.4 }, { 0.5, 0.75 }, { 0.2, 0 }, { 0, 0 } }, {
		sides = 14,
		smooth = 1,
		colour = BRASS,
	}):Turn(28, 0, 0)
end

function hats.shh(Shape) -- ring: a small bell
	local out = Shape.lathe({ { 0, 1.1 }, { 0.35, 1.02 }, { 0.55, 0.5 }, { 0.95, 0.05 }, { 0, 0.05 } }, {
		sides = 14,
		smooth = 1,
		colour = BRASS,
	})
	return out:Add(ring(Shape, 0.22, 0.07, RED, 8), 0, 1.28, 0)
end

function hats.plug(Shape) -- roll: a wheel
	local out = ring(Shape, 0.7, 0.24, NIGHT, 14)
	for i = 0, 2 do
		out:Add(Shape.box(Vector3.new(1.3, 0.12, 0.12), { colour = STEEL }):Turn(0, 0, i * 60))
	end
	return out:Move(0, 0.85, 0)
end

function hats.doze(Shape) -- room: a small house
	local out = Shape.box(Vector3.new(1.1, 0.8, 1), { colour = CREAM }):Move(0, 0.4, 0)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.box(Vector3.new(1.05, 0.16, 1.25), { colour = RED }):Turn(0, 0, -side * 38),
			side * 0.37,
			1.02,
			0
		)
	end
	return out:Add(Shape.box(Vector3.new(0.34, 0.5, 0.08), { colour = BLUE }), 0, 0.27, 0.52)
end

function hats.stamp(Shape) -- slide: a sledge
	local out = Shape.box(Vector3.new(0.9, 0.14, 1.7), { colour = BLUE }):Move(0, 0.5, 0)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.tube(
				{ { side * 0.4, 0.1, -0.9 }, { side * 0.4, 0.1, 0.7 }, { side * 0.4, 0.6, 1.2 } },
				0.1,
				{
					sides = 5,
					smooth = 1,
					colour = WOOD,
				}
			)
		)
	end
	return out
end

function hats.nephew(Shape) -- hug: a heart
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(0.85, 1.25, 0.6), 2):Paint(PINK):Turn(0, 0, side * 36),
			side * 0.27,
			0.75,
			0
		)
	end
	return out
end

function hats.same(Shape) -- the last one's joke: a mirror
	return ring(Shape, 0.62, 0.14, BRASS, 14):Add(
		Shape.lathe(
			{ { 0, 0.05 }, { 0.58, 0.05 }, { 0.58, -0.05 }, { 0, -0.05 } },
			{ sides = 14, colour = STEEL }
		)
			:Turn(90, 0, 0)
	):Move(0, 0.8, 0)
end

for id, hat in hats do
	kit["night/hat_" .. id] = function(make)
		return dress(make, hat(make.Shape), 1.6, 0.06)
	end
end

-- ─── Their tricks ───────────────────────────────────────────────────────────────────

kit["night/umbrella"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 1.25 }, { 0.9, 1.05 }, { 1.7, 0.5 }, { 2.05, 0 }, { 1.65, 0.35 }, { 0, 1 } },
		{
			sides = 16,
			smooth = 1,
			colour = PINK,
			wave = function(a)
				return 1 + 0.045 * math.cos(a * 8)
			end,
		}
	)
		:Move(0, 3, 0)
	out:Split(function(x, _, z)
		return math.sin(math.atan2(z, x) * 4)
	end, CREAM)
	out:Add(Shape.tube({ { 0, 4.5, 0 }, { 0, 0, 0 }, { 0.12, -0.45, 0 }, { 0.5, -0.4, 0 } }, 0.1, {
		sides = 5,
		smooth = 1,
		colour = WOOD,
	}))
	return dress(make, out, 3, 0.08)
end

kit["night/pillow"] = function(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(2.2, 0.95, 1.6), 3, 4):Paint(CREAM)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			out:Add(Shape.ball(Vector3.one * 0.32, 2):Paint(TEAL), x * 0.98, 0, z * 0.7)
		end
	end
	return dress(make, out, 2, 0.07)
end

kit["night/parcel"] = function(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(2, 1.6, 1.8), { colour = 0xD9A566 }):Move(0, 0.8, 0)
	out:Add(Shape.box(Vector3.new(0.35, 1.68, 1.88), { colour = RED }), 0, 0.8, 0)
	out:Add(Shape.box(Vector3.new(2.08, 1.68, 0.35), { colour = RED }), 0, 0.8, 0)
	for _, side in { -1, 1 } do
		out:Add(ring(Shape, 0.36, 0.13, RED, 8):Scale(1.3, 1, 1):Turn(0, 0, side * 24), side * 0.45, 1.9, 0)
	end
	return dress(make, out, 2, 0.07)
end

kit["night/chair"] = function(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(2.6, 2.3, 2.6), { colour = CREAM }):Move(0, 1.15, 0)
	out:Add(Shape.box(Vector3.new(2.6, 2.9, 0.75), { colour = 0xF1E6CB }), 0, 3.2, -0.95)
	-- Two holes for the eyes, where no chair has any, and two shoes.
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(Vector3.new(0.5, 0.62, 0.2), 2):Paint(NIGHT), side * 0.48, 3.5, -0.56)
		out:Add(Shape.ball(Vector3.new(0.2, 0.24, 0.12), 1):Paint(CREAM), side * 0.48 + 0.08, 3.62, -0.45)
		out:Add(Shape.ball(Vector3.new(0.75, 0.5, 1.1), 2):Paint(RED), side * 0.7, 0.2, 1.4)
	end
	return dress(make, out, 3, 0.09)
end

kit["night/machine"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 8.4 },
		{ 1.4, 8.2 },
		{ 3.2, 7.2 },
		{ 3.9, 5.4 },
		{ 3.7, 3 },
		{ 2.9, 1.7 },
		{ 0, 1.5 },
	}, { sides = 16, smooth = 1, colour = 0x7D5BC4 })
	out:Split(function(_, y)
		return 0.35 - math.abs(y - 4.1)
	end, BRASS)
	out:Add(
		Shape.lathe({ { 1.9, 3.4 }, { 2, 3.2 }, { 0.8, 1.2 }, { 0.75, 0 }, { 0, 0 } }, {
			sides = 14,
			smooth = 1,
			colour = BRASS,
		}),
		0,
		8,
		-0.4
	)
	for _, wheel in { { -3.4, 1.4 }, { 3.4, 1.4 }, { 0, -3 } } do
		local tyre = Shape.lathe(
			{ { 0, 0.4 }, { 1.2, 0.4 }, { 1.55, 0 }, { 1.2, -0.4 }, { 0, -0.4 } },
			{ sides = 14, colour = NIGHT }
		):Turn(0, 0, 90)
		tyre:Add(Shape.ball(Vector3.new(0.7, 1, 1), 2):Paint(MUSTARD))
		out:Add(tyre, wheel[1], 1.55, wheel[2])
	end
	-- The nose is a hose, and it points at what it wants.
	local bare = out:Clone()
	local pieces = dress(make, out, 9, 0.16)
	local shape = pieces[1].shape
	shape.Front = function(_, x: number, y: number)
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, {
		y = 6,
		size = 1.7,
		mouth = "o",
		drop = 1.6,
		brow = false,
		hair = NIGHT,
		cheeks = PINK,
		iris = MUSTARD,
		sides = 12,
	})
	shape.Front = nil
	return pieces
end

kit["night/lantern"] = function(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 0.6, -0.25 },
		{ 0.5, -0.4 },
		{ 0.62, -0.5 },
		{ 0.62, -1.4 },
		{ 0.4, -1.6 },
		{ 0, -1.65 },
	}, {
		sides = 10,
		smooth = 1,
		colour = MUSTARD,
	})
	out:Add(ring(Shape, 0.25, 0.07, NIGHT, 8), 0, 0.22, 0)
	return dress(make, out, 1.5, 0.05)
end

return kit

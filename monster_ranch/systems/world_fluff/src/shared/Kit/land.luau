--[[
	What floats beside the way: knolls of wool with a small llama on them, and beasts as large as towns that lie on a cloud and
	let their feet hang down, because the flyer comes from below. Seats on top are at y = 0 where somebody can sit (knoll),
	of a beast the middle of its body is the origin; faces look to +z.
]]
local Wool = require(script.Parent.Parent.Wool)

local TAU = 2 * math.pi
local GOLD, MINT, MILK, PAD = 0xFFC865, 0x7FD6BC, 0xFFF1DE, 0xFF8FA6

-- Tufts that hang from a rim: { count, radius, y, long, from, to } around y.
local function shag(make: any, into: any, o: any)
	local Details = make.Craft.Details
	for i = 0, o.count - 1 do
		local a = ((i + 0.3 * math.sin(i * 7)) / o.count) * TAU
		local dx, dz = math.sin(a), math.cos(a)
		local out = o.out or 0.35
		local size = math.sqrt(1 + out * out)
		Details.stand(into, Details.tuft(o.wide or 0.9, o.root, o.tip, if i % 2 == 0 then 0.1 else -0.1), {
			dx * o.radius * (o.x or 1),
			o.y,
			dz * o.radius * (o.z or 1),
			dx * out / size,
			-1 / size,
			dz * out / size,
		}, o.long * (0.85 + 0.3 * math.abs(math.sin(i * 2.3))), -dx / size, -out / size, -dz / size, 0)
	end
end

-- The cloud a beast lies on: curls side by side, blue in their own shade.
local function bed(make: any, wide: number, deep: number): any
	local Shape = make.Shape
	local balls = {}
	for i = 0, 8 do
		local a = i / 9 * TAU
		balls[i + 1] =
			{ math.sin(a) * wide, 0.8 * math.sin(i * 2.1), math.cos(a) * deep, 8.6 + 1.4 * math.sin(i * 1.7) }
	end
	balls[10] = { 0, -2, 0, wide * 0.8 }
	local out = Shape.bunch(balls, { detail = 2, colour = 0xFFF6EC, flat = 0.72 })
	out:Split(function(_, y)
		return -2.4 - y
	end, 0xC6BDF6)
	return out
end

-- A leg that hangs over the edge, its pads or hoof to the flyer.
local function leg(
	Shape: any,
	x: number,
	y: number,
	z: number,
	long: number,
	thick: number,
	colour: any,
	sole: any
): any
	local out = Shape.tube(
		{ { x, y, z }, { x * 1.06, y - long * 0.5, z + 3 }, { x * 1.08, y - long, z + 2 } },
		function(t)
			return thick * (1 + 0.16 * t)
		end,
		{ sides = 10, smooth = 1, cap = "round", colour = colour, soft = 180 }
	)
	return out:Add(
		Shape.ball(Vector3.new(thick * 1.7, thick * 0.7, thick * 1.7), 2):Paint(sole):Soft(180),
		x * 1.08,
		y - long - thick * 0.95,
		z + 2
	)
end

return {
	-- 36 across: a knoll of wool, mint like a meadow above, and its fringe hangs down.
	["fluff/knoll"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, -17 },
			{ 7, -13.5 },
			{ 13, -7 },
			{ 17, -2.6 },
			{ 16.4, -0.4 },
			{ 10, 0.4 },
			{ 0, 0.7 },
		}, { sides = 18, smooth = 1, colour = 0x9FE3CF, soft = 180 }):Lumps(0.9, 12, 4)
		body:Split(function(x, y, z)
			return y + 3.6 + 1.3 * math.sin(math.atan2(z, x) * 5)
		end, MINT)
		local fringe = Shape.new()
		shag(
			make,
			fringe,
			{ count = 13, radius = 15.4, y = -2.6, long = 9, root = 0x5CC2A8, tip = 0xC9F5E8, out = 0.2 }
		)
		shag(
			make,
			fringe,
			{ count = 8, radius = 9.6, y = -8.4, long = 9, root = 0x4DB197, tip = 0xB4ECDC, out = 0.1 }
		)
		return Wool.done(make, body, {
			unit = 40,
			tufts = {
				count = 14,
				length = 0.2,
				width = 1.1,
				comb = { 0.2, 1, 0.2 },
				where = function(x, y, z)
					return y > -1 and x * x + z * z > 9 ^ 2
				end,
			},
		}, fringe)
	end,
	-- A pompom tree, 17 high.
	["fluff/tree"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, at in { { 0.6, 12.4, 0, 5.2, 0xFF9DB4 }, { -4.6, 8.2, 1.4, 3.3, 0xFFD27A } } do
			out:Add(Shape.ball(at[4] * 1.7, 3):Paint(at[5]):Soft(180), at[1], at[2], at[3])
			if i == 2 then
				break
			end
		end
		local pieces = make.Craft.fluff(out, {
			unit = 26,
			tufts = { count = 34, length = 0.34, width = 0.8, comb = { 0, 0.5, 0 }, pale = 0.4 },
		})
		local wood = Shape.tube({ { 0, -0.6, 0 }, { -0.5, 4, 0 }, { 0.5, 9, 0 } }, function(t)
			return 1 - 0.35 * t
		end, { sides = 8, smooth = 1, colour = 0xC98F6B, soft = 180 })
		wood:Add(
			Shape.tube(
				{ { -0.4, 4, 0 }, { -2.4, 5.4, 0.6 }, { -4.2, 7, 1.2 } },
				0.45,
				{ sides = 6, smooth = 1, colour = 0xC98F6B, soft = 180 }
			)
		)
		pieces[1].shape:Add(wood:Bare())
		return pieces
	end,
	-- A llama who has not grown yet: 13 high, sits, a scarf that somebody knitted for her.
	["fluff/cria"] = function(make)
		local Shape = make.Shape
		local wool = 0xFFF0DC
		local body = Shape.ball(Vector3.new(9.4, 7, 11), 3, 2.2):Paint(wool):Soft(180):Move(0, 3.2, -1.6)
		body:Add(Shape.tube({ { 0, 3, 2 }, { 0, 7, 3.2 }, { 0, 10, 3 } }, 2.3, {
			sides = 8,
			smooth = 1,
			colour = wool,
			soft = 180,
		}))
		body:Add(Shape.ball(Vector3.new(6.6, 5.8, 5.8), 3, 2.2):Paint(wool):Soft(180), 0, 11.4, 3.2)
		body:Add(Shape.ball(Vector3.new(3.5, 2.6, 3.2), 2, 2.2):Paint(0xFFD9BE):Soft(180), 0, 10.3, 6.2)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.tube({ { 0, 0, 0 }, { side * 0.7, 1.5, 0 }, { side * 0.4, 3.2, 0 } }, function(t)
					return 0.25 + 0.6 * math.sin((0.2 + 0.8 * t) * math.pi)
				end, { sides = 5, smooth = 1, cap = "round", rings = 1, colour = wool, soft = 180 }):Turn(
					0,
					0,
					side * -24
				),
				side * 2.1,
				13.4,
				2.8
			)
			body:Add(Shape.ball(Vector3.new(2.6, 2.2, 4.4), 1):Paint(wool):Soft(180), side * 2.5, 0.9, 4)
		end
		local function free(_: number, y: number, z: number): boolean
			return y < 12.6 and not (y > 5 and z > 3.6)
		end
		local pieces = make.Craft.fluff(body, {
			unit = 16,
			seed = 3,
			face = {
				cute = true,
				cell = 1.35,
				y = 12.2,
				size = 2.5,
				apart = 0.86,
				mouth = false,
				skin = wool,
				iris = 0x5B8DE0,
				look = { 0, 0.1 },
				cheeks = 0xFF9E9E,
				sides = 12,
			},
			tufts = { count = 9, length = 0.22, width = 1, comb = { 0, -1, -0.3 }, pale = 0.3, where = free },
			where = free,
		})
		local last = Shape.tube(
			Wool.ring(10, function()
				return 2.7
			end),
			0.95,
			{ closed = true, sides = 6, smooth = 1, soft = 180, colour = 0x4FBFA0 }
		)
			:Turn(84, 0, 0)
			:Move(0, 8, 3.1)
		last:Add(
			Shape.ball(Vector3.new(1.7, 4.4, 0.9), 2, 3):Paint(0x4FBFA0):Soft(180):Turn(-12, 0, 14),
			1.7,
			5.6,
			6
		)
		last:Add(Shape.ball(Vector3.new(1.5, 0.95, 0.8), 2):Paint(0xE27E88):Soft(180), 0, 10.8, 7.7)
		for _, side in { -1, 1 } do
			last:Add(
				Shape.tube(
					{ { 0, 10.3, 7.8 }, { side * 0.5, 9.75, 7.7 }, { side * 1.2, 10, 7.2 } },
					0.12,
					{ sides = 5, smooth = 1, cap = "round", colour = 0x7E3448, soft = 180 }
				)
			)
		end
		pieces[1].shape:Add(last:Bare())
		return pieces
	end,

	-- A highland calf on a cloud, 60 across: one eye looks out from under the fringe, the hooves hang down.
	["fluff/calf"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.ball(Vector3.new(44, 32, 50), 4, 2.2):Paint(GOLD):Soft(180):Move(0, 3, -10)
			body:Add(Shape.ball(Vector3.new(33, 29, 28), 4, 2.2):Paint(GOLD):Soft(180), 0, 11, 21)
			for _, side in { -1, 1 } do
				body:Add(
					Shape.ball(Vector3.new(17, 8, 6), 2):Paint(GOLD):Soft(180):Turn(0, side * -16, side * -14),
					side * 21,
					13,
					18
				)
				body:Add(leg(Shape, side * 10, -4, 17, 15, 5, GOLD, 0x8A5A3C))
				body:Add(leg(Shape, side * 13, -4, -20, 13, 5, GOLD, 0x8A5A3C))
			end
			local function free(x: number, y: number, z: number): boolean
				return y > -7 and not (z > 25 and math.abs(x) < 17)
			end
			local pieces = make.Craft.fluff(body, {
				unit = 60,
				seed = 2,
				face = {
					cute = true,
					cell = 0.7,
					y = 14.5,
					size = 10.5,
					apart = 0.95,
					mouth = false,
					skin = GOLD,
					iris = 0x4C8FD8,
					lid = 0.12,
					look = { 0, -0.15 },
					cheeks = 0xFF9EB8,
				},
				tufts = {
					count = 42,
					length = 0.3,
					width = 0.95,
					pale = 0.34,
					comb = { 0, -1, -0.2 },
					where = free,
				},
				where = free,
			})
			local out, last = pieces[1].shape, Shape.new()
			last:Add(Shape.ball(Vector3.new(21, 14, 14), 3, 2.3):Paint(0xFFDCD2):Soft(180), 0, 3.4, 35)
			for _, side in { -1, 1 } do
				last:Add(
					Shape.ball(Vector3.new(3.4, 2.6, 1.6), 2):Paint(0xB25A78):Soft(180),
					side * 5,
					5.6,
					41
				)
				last:Add(
					Shape.tube(
						{ { 0, 0.4, 41.6 }, { side * 4, -1.2, 40.8 }, { side * 8, 0.6, 37.6 } },
						0.5,
						{ sides = 5, smooth = 1, cap = "round", colour = 0x7E3448, soft = 180 }
					)
				)
				last:Add(Shape.tube({
					{ side * 12, 20, 19 },
					{ side * 21, 22, 20 },
					{ side * 27, 30, 22 },
					{ side * 25, 39, 22 },
				}, function(t)
					return 3.4 * (1 - t) ^ 0.7 + 0.5
				end, { sides = 9, smooth = 1, cap = "round", colour = 0xFFE8C4, soft = 180 }))
			end
			out:Add(last:Bare())
			-- The fringe, over one eye and a half.
			for i = 0, 8 do
				local x = -10 + i * 2.6
				local long = 13 + 5 * math.sin(i * 1.9)
				make.Craft.Details.stand(
					out,
					make.Craft.Details.tuft(0.5, 0xE59F3C, 0xFFE9B0, if i % 2 == 0 then 0.14 else -0.1),
					{ x * 0.7, 25 - (i % 3), 27, x * 0.03, -0.72, 0.69 },
					long * (if x > 3 then 0.72 else 1.05),
					0,
					-0.69,
					-0.72,
					0
				)
			end
			out:Add(bed(make, 25, 27):Bare(), 0, -12, -4)
			return pieces
		end,
	},
	-- A bear on his belly on a cloud: arms and legs hang down, he has one eye on you and does not mean to get up.
	["fluff/bear"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.ball(Vector3.new(46, 32, 52), 4, 2.2):Paint(MINT):Soft(180):Move(0, 3, -10)
			body:Add(Shape.ball(Vector3.new(38, 32, 31), 4, 2.2):Paint(MINT):Soft(180), 0, 9, 21)
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(12, 12, 6), 3):Paint(MINT):Soft(180), side * 14, 25, 17)
				body:Add(leg(Shape, side * 15, -3, 16, 18, 5.6, MINT, PAD))
				body:Add(leg(Shape, side * 14, -4, -22, 13, 5.8, MINT, PAD))
			end
			local function free(x: number, y: number, z: number): boolean
				return y > -7 and y < 24 and not (z > 25 and math.abs(x) < 19)
			end
			local pieces = make.Craft.fluff(body, {
				unit = 60,
				seed = 5,
				face = {
					cute = true,
					cell = 0.52,
					y = 13,
					size = 10,
					apart = 1.06,
					mouth = false,
					skin = MINT,
					iris = 0x7A54C8,
					lid = 0.42,
					angle = -0.5,
					look = { 0, -0.2 },
					cheeks = 0xFF9EA6,
				},
				tufts = {
					count = 54,
					length = 0.26,
					width = 1,
					pale = 0.36,
					comb = { 0, -0.7, -0.6 },
					where = free,
				},
				where = free,
			})
			local out, last = pieces[1].shape, Shape.new()
			last:Add(Shape.ball(Vector3.new(17, 12, 12), 3, 2.2):Paint(MILK):Soft(180), 0, 3.6, 36)
			last:Add(Shape.ball(Vector3.new(7, 4.6, 4), 3):Paint(0x4F4B7D):Soft(180), 0, 7.4, 41.4)
			for _, side in { -1, 1 } do
				last:Add(
					Shape.tube(
						{ { 0, 5.4, 42 }, { 0, 2.6, 42.2 }, { side * 3, 0.6, 41.4 }, { side * 6, 2, 39.4 } },
						0.5,
						{ sides = 5, smooth = 1, cap = "round", colour = 0x4F4B7D, soft = 180 }
					)
				)
				last:Add(Shape.ball(Vector3.new(7, 7, 3), 2):Paint(PAD):Soft(180), side * 14, 25, 19.2)
			end
			out:Add(last:Bare())
			out:Add(bed(make, 26, 28):Bare(), 0, -12, -4)
			return pieces
		end,
	},

	-- A cloud of curls, flat below, 40 across.
	["fluff/bank"] = function(make)
		local Shape = make.Shape
		local body = Shape.bunch({
			{ 0, 1, 0, 7.4 },
			{ 9, 0, 1, 5.8 },
			{ -9, 0.2, -1, 6 },
			{ 4, 5, -1, 5.4 },
			{ -15.4, -1.2, 0, 3.8 },
			{ 15.6, -1.4, 0, 3.6 },
		}, { detail = 3, colour = 0xFFF8F0, flat = 0.8 })
		body:Split(function(_, y)
			return -1.6 - y
		end, 0xC6BDF6)
		return Wool.done(
			make,
			body,
			{ unit = 40, tufts = { count = 16, length = 0.24, width = 1, comb = { 0, 0.6, 0 } } }
		)
	end,
}

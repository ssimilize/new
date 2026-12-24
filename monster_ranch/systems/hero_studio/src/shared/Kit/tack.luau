--!strict
--[[
	The tailor of the Plush Hills and his shop (client/Shop). Front +z.

		plush/tack  _head  _arm  _foot     a hedgehog: his spines are pins of every size, and he always has one to spare
		plush/tack_shop       a round cushion sewn of six pieces, behind it a patchwork blanket
		plush/tack_roof       a bobble hat somebody large has lost, on two knitting needles
		plush/tack_spool      three buttons, one on the other; on them stands a doll that looks like whoever comes in
]]
type Any = any

local FUR, BELLY, CREAM, NIGHT, STEEL, ROSE, WOOL, GOLD, SKY, LILAC =
	0xA8734A, 0xFFE3BE, 0xFFF6E0, 0x33204A, 0xDCE8F4, 0xFF6F91, 0x35B6A6, 0xFFC93C, 0x6FA8F0, 0xB58BE6

local cos, sin, pi = math.cos, math.sin, math.pi

local Dress = require(script.Parent.Parent.Dress)

local DYES = { ROSE, GOLD, WOOL, SKY, LILAC, CREAM }

return {
	-- ─── Tack ────────────────────────────────────────────────────────────────────────────
	["plush/tack"] = function(make: Any): Any
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(3.7, 3.9, 3.5), 3):Paint(FUR):Move(0, 1.15, 0)
		body:Split(function(x: number, y: number, z: number)
			return if z > 0 then 1.25 - math.sqrt(x * x + ((y - 0.95) * 0.85) ^ 2) else -1
		end, BELLY)
		-- The pins, pointing away from him behind.
		local n = 0
		for row = 0, 2 do
			local up = 0.05 + row * 0.42
			for i = -2, 2 - row % 2 do
				local a = -pi / 2 + (i + (row % 2) * 0.5) * 0.52
				local x, y, z = cos(a) * cos(up), sin(up), sin(a) * cos(up)
				local long = 2.75 + ((i + row * 2) % 3) * 0.3
				n += 1
				body:Add(Shape.tube({
					{ x * 1.5, 1.15 + y * 1.5, z * 1.5 },
					{ x * long, 1.15 + y * long, z * long },
				}, 0.09, { smooth = 0, sides = 4, colour = STEEL }))
				body:Add(
					Shape.ball(Vector3.new(0.5, 0.5, 0.5), 1):Paint(DYES[n % 6 + 1]),
					x * long,
					1.15 + y * long,
					z * long
				)
			end
		end
		-- A bow of ribbon that has cost nothing.
		for _, side in { -1, 1 } do
			body:Add(
				Shape.ball(Vector3.new(1.0, 0.68, 0.4), 1):Paint(ROSE):Turn(-12, 0, side * 14),
				side * 0.5,
				2.55,
				1.42
			)
		end
		body:Add(Shape.ball(0.42, 1):Paint(GOLD), 0, 2.55, 1.62)
		return Dress.dress(make, body, 3.6, 0.09)
	end,

	["plush/tack_head"] = function(make: Any): Any
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.9, 2.6, 2.6), 3):Paint(FUR):Move(0, 1.2, 0.05)
		head:Split(function(x: number, y: number, z: number)
			return if z > 0 then 1.12 - math.sqrt((x * 0.85) ^ 2 + (y - 1.05) ^ 2) else -1
		end, BELLY)
		head:Add(Shape.ball(Vector3.new(1.0, 0.8, 1.2), 2):Paint(BELLY):Turn(8, 0, 0), 0, 0.8, 1.35)
		head:Add(Shape.ball(Vector3.new(0.5, 0.44, 0.42), 1):Paint(NIGHT), 0, 0.98, 1.92)
		for _, side in { -1, 1 } do
			head:Add(Shape.ball(Vector3.new(0.85, 0.85, 0.5), 1):Paint(FUR), side * 1.15, 2.2, 0.1)
			head:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.3), 1):Paint(ROSE), side * 1.15, 2.2, 0.34)
		end
		-- His hat is a reel of thread with the needle still in it.
		local reel = Shape.lathe({
			{ 0, 1.2, true },
			{ 0.8, 1.2 },
			{ 0.86, 1.02, true },
			{ 0.62, 0.95, true },
			{ 0.7, 0.6 },
			{ 0.62, 0.25, true },
			{ 0.86, 0.18, true },
			{ 0.8, 0 },
			{ 0, 0 },
		}, { sides = 14, smooth = 0, colour = 0xF0C68A })
		reel:Split(function(x: number, y: number, z: number)
			return if math.sqrt(x * x + z * z) < 0.74 then 0.34 - math.abs(y - 0.6) else -1
		end, ROSE)
		reel:Add(
			Shape.tube(
				{ { -0.75, 0.2, 0.75 }, { 0.75, 1.5, 0.62 } },
				0.07,
				{ smooth = 0, sides = 4, colour = STEEL }
			)
		)
		head:Add(reel:Turn(-10, 0, -10), 0.12, 2.4, -0.1)
		return Dress.face(make, head, 2.8, 0.085, {
			y = 1.5,
			size = 0.62,
			apart = 0.74,
			sides = 10,
			iris = 0x4A7A3A,
			angle = 0,
			lid = 0.12,
			brow = -6,
			hair = 0x6E4526,
			thick = 0.15,
			mouth = false,
			cheeks = 0xFFB59A,
			skin = FUR,
		})
	end,

	["plush/tack_arm"] = function(make: Any): Any
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0.1, 0 }, { 0.14, -0.8, 0.05 }, { 0, -1.45, 0.2 } }, 0.36, {
			sides = 8,
			smooth = 1,
			colour = FUR,
		})
		arm:Add(Dress.glove(Shape, 0.95, BELLY), 0, -1.6, 0.2)
		-- On his wrist a cushion, in case of a hurry.
		arm:Add(Shape.ball(Vector3.new(0.85, 0.75, 0.6), 1):Paint(WOOL), 0.3, -1.1, 0.32)
		for i = -1, 1 do
			arm:Add(
				Shape.tube(
					{ { 0.42, -1.1 + i * 0.16, 0.4 }, { 0.95, -1.05 + i * 0.36, 0.62 } },
					0.04,
					{ smooth = 0, sides = 4, colour = STEEL }
				)
			)
			arm:Add(Shape.ball(0.2, 1):Paint(DYES[i + 2]), 0.97, -1.05 + i * 0.37, 0.63)
		end
		return Dress.dress(make, arm, 2.2, 0.07)
	end,

	["plush/tack_foot"] = function(make: Any): Any
		local Shape = make.Shape
		local foot = Shape.tube({ { 0, 0.7, 0 }, { 0, 0, 0 } }, 0.42, { smooth = 0, sides = 7, colour = FUR })
		foot:Add(Shape.ball(Vector3.new(1.05, 0.7, 1.45), 1):Paint(BELLY), 0, 0, 0.3)
		return Dress.dress(make, foot, 1.7, 0.07)
	end,

	-- ─── His shop ────────────────────────────────────────────────────────────────────────
	["plush/tack_shop"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local floor = Shape.lathe({
				{ 0, 0.3 },
				{ 4, 0.3 },
				{ 8.4, 0.3 },
				{ 10.2, 0 },
				{ 10.8, -0.7 },
				{ 10.2, -1.6 },
				{ 0, -1.6 },
			}, { sides = 36, smooth = 1, colour = ROSE })
			floor:Paint(function(x: number, _: number, z: number)
				local wedge = math.floor((math.atan2(z, x) / pi + 1) * 3)
				return if wedge % 2 == 0 then ROSE else CREAM
			end)
			local cuts = {}
			for i = 0, 2 do
				local a = i / 3 * pi
				local c, s = cos(a), sin(a)
				cuts[i + 1] = function(x: number, y: number, z: number)
					return if y > -0.6 then z * c - x * s else 9
				end
			end
			local pieces = make.Craft.plush(floor, {
				seed = 32,
				unit = 9,
				seams = cuts,
				depth = 0.02,
				fine = 0.4,
				thread = GOLD,
			})
			-- The blanket: five patches wide, three high, no two alike beside each other.
			local blanket = Shape.sheet(1, 1, {
				cells = { 40, 3 },
				thick = 0.35,
				at = function(u: number, v: number)
					local a = pi * (1.04 + u * 0.92)
					local r = 9.3 + 0.36 * sin(u * pi * 20) * (0.5 + 0.5 * v)
					return cos(a) * r, 11.4 - v * 11.1, sin(a) * r
				end,
			})
			blanket:Paint(function(x: number, y: number, z: number)
				local u = (math.atan2(-z, x) / pi - 0.04) / 0.92
				local column, row = math.floor(u * 8), math.floor(y / 3.8)
				return DYES[(column * 2 + row * 3) % 5 + 1]
			end)
			for _, piece in make.Craft.plush(blanket, { seed = 33, unit = 9, seams = false, fine = 0.6 }) do
				table.insert(pieces, piece)
			end
			-- It hangs on one more needle, bent for him by a friend.
			local rail = {}
			for i = 0, 16 do
				local a = pi * (1 + i / 16)
				rail[i + 1] = { cos(a) * 9.3, 11.5, sin(a) * 9.3 }
			end
			for _, piece in
				make.Craft.toon(
					Shape.tube(rail, 0.24, { smooth = 0, sides = 8, colour = GOLD }),
					{ seed = 34, unit = 5, strokes = 0 }
				)
			do
				table.insert(pieces, piece)
			end
			return pieces
		end,
	},

	["plush/tack_roof"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local hat = Shape.lathe({
				{ 0, 19.2 },
				{ 3.4, 18.7 },
				{ 7.4, 17 },
				{ 10, 14.6 },
				{ 10.7, 13.4, true },
				{ 11.9, 13.3 },
				{ 12.2, 12.2 },
				{ 11.8, 11.1 },
				{ 10.6, 11.2, true },
				{ 9.6, 13.6 },
				{ 6.8, 15.9 },
				{ 0, 17.6 },
			}, { sides = 72, smooth = 0, colour = WOOL })
			-- Knitted: ribs from the brim to the top, and two rings of another wool.
			for n = 1, #hat.x do
				local x, z = hat.x[n], hat.z[n]
				local k = 1 + 0.022 * cos(math.atan2(z, x) * 24)
				hat.x[n], hat.z[n] = x * k, z * k
			end
			hat:Touch()
			hat:Paint(function(x: number, y: number, z: number)
				local r = math.sqrt(x * x + z * z)
				return if r > 10.6 and y < 13.6 then CREAM elseif y > 14.6 and y < 16.8 then ROSE else WOOL
			end)
			-- The bobble.
			local bobble = Shape.ball(Vector3.new(5.4, 5, 5.4), 3):Paint(CREAM)
			bobble:Lumps(0.5, 1.1, 5)
			hat:Add(bobble, 0, 20.6, 0)
			local pieces = make.Craft.plush(hat, { seed = 35, unit = 9, seams = false, fine = 0.6 })
			local needles = Shape.new()
			for _, side in { -1, 1 } do
				needles:Add(Shape.tube({ { side * 9.6, 0, 3.2 }, { side * 9.6, 12.8, 3.2 } }, 0.42, {
					smooth = 0,
					sides = 10,
					colour = 0xF0C68A,
				}))
				needles:Add(
					Shape.ball(Vector3.new(1.7, 1.7, 1.7), 2):Paint(if side < 0 then ROSE else SKY),
					side * 9.6,
					0.9,
					3.2
				)
			end
			for _, piece in make.Craft.toon(needles, { seed = 36, unit = 5, strokes = 0 }) do
				table.insert(pieces, piece)
			end
			return pieces
		end,
	},

	["plush/tack_spool"] = function(make: Any): Any
		local Shape = make.Shape
		local stack = Shape.new()
		for i, wide in { 1.95, 1.8, 1.65 } do
			local button = Shape.lathe({
				{ 0, 0.42, true },
				{ wide * 0.72, 0.42, true },
				{ wide * 0.8, 0.56 },
				{ wide * 0.95, 0.54 },
				{ wide, 0.28 },
				{ wide * 0.92, 0 },
				{ 0, 0 },
			}, { sides = 22, smooth = 0, colour = ({ WOOL, GOLD, ROSE })[i] })
			stack:Add(button, (i % 2) * 0.12 - 0.06, (i - 1) * 0.56, 0)
		end
		for _, x in { -0.3, 0.3 } do
			for _, z in { -0.3, 0.3 } do
				stack:Add(Shape.ball(Vector3.new(0.3, 0.1, 0.3), 1):Paint(NIGHT), x, 1.56, z)
			end
		end
		return make.Craft.toon(stack, { seed = 37, unit = 3, strokes = 0 })
	end,
} :: { [string]: Any }

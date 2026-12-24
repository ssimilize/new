--!strict
--[[
	The tailor of the Jelly Lagoon and his shop (client/Shop). Front +z.

		jelly/pinch  _head  _arm  _foot     a crab whose claws are scissors; he goes sideways, also with prices
		jelly/pinch_shop       a biscuit as large as a house, behind it the shell he has grown out of
		jelly/pinch_roof       a jellyfish asleep on two sticks of candy: her ribbons are his stock
		jelly/pinch_spool      a macaroon; on it stands a doll that looks like whoever comes in
]]
type Any = any

local CORAL, DEEP, CREAM, SEA, NIGHT, STEEL, GOLD, PINK, PALE, WHITE =
	0xFF7466, 0xE04B5A, 0xFFF3D6, 0x39C6C0, 0x33204A, 0xDCE8F4, 0xFFC93C, 0xFF7FB6, 0xFFC4EC, 0xFFFFFF

local cos, sin, pi = math.cos, math.sin, math.pi

local Dress = require(script.Parent.Parent.Dress)
local ring = Dress.ring

return {
	-- ─── Pinch ───────────────────────────────────────────────────────────────────────────
	["jelly/pinch"] = function(make: Any): Any
		local Shape = make.Shape
		-- Wider than tall, and light below.
		local body = Shape.ball(Vector3.new(4.5, 3.1, 3.0), 3):Paint(CORAL):Move(0, 0.85, 0)
		body:Split(function(x: number, y: number, z: number)
			return if z > 0 then 1.35 - math.sqrt((x * 0.72) ^ 2 + (y - 0.45) ^ 2) else -1
		end, CREAM)
		-- An apron with a pocket, and in the pocket a comb and a piece of chalk.
		body:Add(
			Shape.box(Vector3.new(1.7, 0.95, 0.24), { round = 0.1, steps = 1, colour = SEA }):Turn(10, 0, 0),
			0,
			0.12,
			1.5
		)
		for i = -1, 1, 2 do
			body:Add(
				Shape.box(
					Vector3.new(0.26, 0.8, 0.14),
					{ round = 0.04, steps = 1, colour = if i < 0 then GOLD else WHITE }
				):Turn(8, 0, i * 12),
				i * 0.4,
				0.72,
				1.52
			)
		end
		-- The legs he does not walk on, two on each side.
		for _, side in { -1, 1 } do
			for i = 0, 1 do
				body:Add(Shape.tube({
					{ side * 1.9, 0.5 - i * 0.35, 0.1 - i * 0.7 },
					{ side * 2.8, 0.35 - i * 0.35, 0.2 - i * 0.9 },
					{ side * 3.0, -0.65, 0.3 - i * 1.1 },
				}, function(share: number)
					return 0.24 - 0.14 * share
				end, { sides = 6, smooth = 1, colour = DEEP }))
			end
		end
		-- Spots on the shell.
		for i, at in { { -1.2, 1.9, -0.8 }, { 0.2, 2.2, -0.75 }, { 1.4, 1.7, -0.8 } } do
			body:Add(
				Shape.ball(Vector3.new(0.7, 0.35, 0.7) * (1 - 0.12 * (i % 2)), 1):Paint(PALE),
				at[1],
				at[2],
				at[3]
			)
		end
		return Dress.dress(make, body, 3.2, 0.09)
	end,

	["jelly/pinch_head"] = function(make: Any): Any
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(3.02, 2.42, 2.38), 3):Paint(CORAL):Move(0.01, 1.05, 0.1)
		-- The measure, wound around him like a scarf, one end over the shoulder.
		head:Add(
			Shape.tube(ring(1.2, 12), 0.24, { smooth = 0, sides = 6, closed = true, colour = GOLD })
				:Turn(90, 0, 0),
			0,
			0.02,
			0.05
		)
		local tape = Shape.box(Vector3.new(0.46, 1.5, 0.12), { colour = GOLD })
		for i = 0, 2 do
			tape:Add(Shape.box(Vector3.new(0.26, 0.08, 0.06), { colour = NIGHT }), 0.05, 0.42 - i * 0.4, 0.07)
		end
		head:Add(tape:Turn(-14, 0, -8), -0.8, -0.72, 1.2)
		-- He smiles when he sees somebody with sleeves too long.
		head:Add(
			Shape.tube(
				{ { -0.42, 0.62, 1.2 }, { 0, 0.44, 1.26 }, { 0.42, 0.62, 1.2 } },
				0.09,
				{ sides = 5, smooth = 2, colour = NIGHT }
			)
		)
		-- A paper hat such as a cake wears, with a cherry.
		head:Add(
			Shape.lathe({
				{ 0, 0.8 },
				{ 0.72, 0.75 },
				{ 1.0, 0.1 },
				{ 1.12, -0.12 },
				{ 0, -0.1 },
			}, { sides = 14, smooth = 0, colour = WHITE }):Turn(-9, 3, 11),
			-0.45,
			2.3,
			-0.05
		)
		head:Add(Shape.ball(0.75, 2):Paint(DEEP), -0.62, 3.25, -0.12)
		return Dress.face(make, head, 2.8, 0.085, {
			y = 1.28,
			size = 0.72,
			apart = 0.8,
			sides = 10,
			iris = 0x2B8F8A,
			angle = 0,
			lid = 0.1,
			brow = 10,
			hair = 0xB5353F,
			thick = 0.16,
			mouth = false,
			cheeks = 0xFFB0A0,
			skin = CORAL,
		})
	end,

	["jelly/pinch_arm"] = function(make: Any): Any
		local Shape = make.Shape
		local arm = Shape.tube(
			{ { 0, 0.1, 0 }, { 0.25, -0.65, 0.1 }, { 0.05, -1.25, 0.25 } },
			0.32,
			{ sides = 7, smooth = 1, colour = CORAL }
		)
		arm:Add(Shape.ball(Vector3.new(1.25, 1.1, 0.95), 2):Paint(CORAL), 0.05, -1.55, 0.3)
		-- Two blades and a screw: a claw that cuts straight.
		for _, side in { -1, 1 } do
			local blade = Shape.slab({
				{ -0.3, 0.1 },
				{ 0.28, 0.1 },
				{ 0.34, -0.8 },
				{ 0.06, -1.55 },
				{ -0.24, -0.8 },
			}, 0.18, { colour = STEEL })
			if side < 0 then
				blade:Mirror("x")
			end
			arm:Add(blade:Turn(0, 0, side * 15), side * 0.2 + 0.05, -1.9, 0.3 + side * 0.06)
		end
		arm:Add(Shape.ball(Vector3.new(0.42, 0.42, 0.3), 1):Paint(GOLD), 0.05, -1.95, 0.52)
		return Dress.dress(make, arm, 2.2, 0.07)
	end,

	["jelly/pinch_foot"] = function(make: Any): Any
		local Shape = make.Shape
		local foot = Shape.tube(
			{ { 0, 0.8, -0.1 }, { 0.12, 0.35, 0 }, { 0, -0.1, 0.2 } },
			function(share: number)
				return 0.3 - 0.16 * share
			end,
			{ sides = 7, smooth = 1, colour = DEEP }
		)
		return Dress.dress(make, foot, 1.6, 0.06)
	end,

	-- ─── His shop ────────────────────────────────────────────────────────────────────────
	["jelly/pinch_shop"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local floor = Shape.lathe({
				{ 0, 0.3, true },
				{ 8.6, 0.3, true },
				{ 9.2, 0.6 },
				{ 10.3, 0.55 },
				{ 10.7, 0 },
				{ 10.4, -1.6 },
				{ 0, -1.6 },
			}, { sides = 40, smooth = 1, colour = 0xF2B45E })
			floor:Split(function(x: number, y: number, z: number)
				return if y > 0.2 then 8.6 - math.sqrt(x * x + z * z) else -1
			end, 0xFFD98F)
			-- Baked with teeth all around, and pricked with a fork.
			for i = 1, 26 do
				local a = i / 26 * pi * 2
				floor:Add(
					Shape.ball(Vector3.new(1.5, 1.5, 1.5), 1):Paint(0xF2B45E),
					cos(a) * 10.5,
					-0.35,
					sin(a) * 10.5
				)
			end
			for i = 1, 9 do
				local a = i / 9 * pi * 2
				floor:Add(
					Shape.lathe(
						{ { 0, 0.05 }, { 0.34, 0.04 }, { 0.38, 0 }, { 0, 0 } },
						{ sides = 8, smooth = 0, colour = 0xC57F35 }
					),
					cos(a) * 3.1,
					0.3,
					sin(a) * 3.1 + 2.6
				)
			end
			-- The shell: ribs that spread from below, highest in the middle.
			local shell = Shape.sheet(1, 1, {
				cells = { 55, 3 },
				thick = 0.4,
				at = function(u: number, v: number)
					local a = pi * (1.03 + u * 0.94)
					local rib = math.abs(sin(u * pi * 11))
					local up = 1 - v
					local r = 9.1 + 0.9 * rib * (0.4 + 0.6 * up) + 0.9 * up * up
					local top = 7.6 + 4.6 * sin(u * pi) + 0.9 * rib
					return cos(a) * r, 0.3 + up * top, sin(a) * r
				end,
			})
			shell:Paint(function(x: number, y: number, z: number)
				local u = (math.atan2(-z, x) / pi - 0.03) / 0.94
				local rib = math.abs(sin(u * pi * 11))
				return if y < 1.3 then WHITE elseif rib > 0.55 then PALE else PINK
			end)
			floor:Add(shell)
			-- A pearl on each end.
			for _, side in { -1, 1 } do
				floor:Add(Shape.ball(2, 2):Paint(CREAM), side * 9.6, 1.1, -0.2)
			end
			return make.Craft.toon(floor, { seed = 22, unit = 9, strokes = 0 })
		end,
	},

	["jelly/pinch_roof"] = {
		landmark = true,
		make = function(make: Any): Any
			local Shape = make.Shape
			local bell = Shape.lathe({
				{ 0, 19.4 },
				{ 3.6, 18.9 },
				{ 7.6, 17 },
				{ 10.4, 14.2 },
				{ 11.6, 11.8 },
				{ 10.9, 11.2 },
				{ 9.4, 13.2 },
				{ 6.6, 15.4 },
				{ 0, 17.2 },
			}, { sides = 28, smooth = 1, colour = PINK })
			local pieces = make.Craft.jelly(bell, {
				unit = 9,
				seed = 23,
				core = false,
				clear = 0.28,
				glow = PALE,
				gloss = 4,
				bubbles = 7,
				wobble = 0.006,
			})
			local firm = Shape.new()
			-- She sleeps: two bows and a small mouth on the front of the bell.
			local function on(x: number, y: number): { number }
				local r = 11.75 - (y - 11.8) * 0.55
				return { x, y, math.sqrt(r * r - x * x) + 0.12 }
			end
			for _, side in { -1, 1 } do
				local lid = {}
				for i = 0, 5 do
					local a = pi * (i / 5)
					lid[i + 1] = on(side * 3 + cos(a) * 1.05, 14 - sin(a) * 0.7)
				end
				firm:Add(Shape.tube(lid, 0.2, { smooth = 0, sides = 6, colour = NIGHT }))
			end
			local mouth = {}
			for i = 0, 4 do
				local a = pi * (i / 4)
				mouth[i + 1] = on(cos(a) * 0.55, 13.2 - sin(a) * 0.4)
			end
			firm:Add(Shape.tube(mouth, 0.17, { smooth = 0, sides = 6, colour = NIGHT }))
			-- Her ribbons, short where one walks in.
			local dyes = { WHITE, SEA, GOLD, PALE, CORAL }
			for i = 1, 18 do
				local a = i / 18 * pi * 2
				local long = if sin(a) > 0.35 then 1.5 else 3.2 + (i % 3) * 0.7
				local x, z = cos(a) * 11.1, sin(a) * 11.1
				firm:Add(Shape.tube({
					{ x, 11.7, z },
					{ x * 1.03, 11.6 - long * 0.5, z * 1.03 },
					{ x * 0.98, 11.6 - long, z * 0.98 },
				}, function(share: number)
					return 0.42 - 0.16 * share
				end, { sides = 6, smooth = 1, colour = dyes[i % 5 + 1] }))
			end
			-- Two sticks of candy.
			for _, side in { -1, 1 } do
				local stick = Shape.tube(
					{ { side * 9.7, 0, 3.2 }, { side * 9.7, 6, 3.2 }, { side * 9.7, 13, 3.2 } },
					0.5,
					{ sides = 10, smooth = 3, colour = WHITE }
				)
				stick:Split(function(x: number, y: number, z: number)
					local turn = math.atan2(z - 3.2, x - side * 9.7) / pi * 0.8
					return 0.42 - math.abs((y * 0.62 + turn) % 1.6 - 0.8)
				end, DEEP)
				firm:Add(stick)
			end
			for _, piece in make.Craft.toon(firm, { seed = 24, unit = 9, strokes = 0 }) do
				table.insert(pieces, piece)
			end
			return pieces
		end,
	},

	["jelly/pinch_spool"] = function(make: Any): Any
		local Shape = make.Shape
		local cake = Shape.lathe({
			{ 0, 1.7, true },
			{ 1.6, 1.68 },
			{ 1.95, 1.4 },
			{ 1.95, 1.12, true },
			{ 1.62, 1.08, true },
			{ 1.72, 0.85 },
			{ 1.62, 0.62, true },
			{ 1.95, 0.58, true },
			{ 1.95, 0.25 },
			{ 1.6, 0, true },
			{ 0, 0 },
		}, { sides = 24, smooth = 0, colour = 0x9BE3C9 })
		cake:Split(function(_: number, y: number, _: number)
			return 0.23 - math.abs(y - 0.85)
		end, CREAM)
		return make.Craft.toon(cake, { seed = 25, unit = 3, strokes = 0 })
	end,
} :: { [string]: Any }

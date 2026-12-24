--[[
	The three champions of Toon, on the same rig as the Muchlings (Kit/muchling): body, head, arm, foot. Front +z.
	  Madame Honk      a goose who does the washing of the whole land; her neck belongs to the head, so that she can duck
	  Conductor Baa    a sheep with a cap, a watch and no time
	  Grandpa Bean     the oldest bean of the beanstalk, with a moustache of tendrils
]]
local Dress = require(script.Parent.Parent.Dress)

local TAU = math.pi * 2
local CREAM, NIGHT, ORANGE, WHITE = 0xFFF6E0, 0x33204A, 0xFF9F2E, 0xFFFFFF

local dress, face, glove = Dress.dress, Dress.face, Dress.glove

return {
	-- ─── Madame Honk ───────────────────────────────────────────────────────────────────
	["folk/honk"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe({
			{ 0, 3.1 },
			{ 0.7, 2.9 },
			{ 1.25, 2.0 },
			{ 1.95, 0.7 },
			{ 1.75, -0.3 },
			{ 0.9, -0.7 },
			{ 0, -0.72 },
		}, { sides = 16, smooth = 1, colour = WHITE })
		-- An apron with a frill and one large pocket full of pegs.
		body:Split(function(x, y, z)
			return if z > 0 then 1.35 - math.abs(x) - 0.22 * math.max(0, y - 0.6) * 2 else -1
		end, 0x5CC8E8)
		body:Split(function(_, y, z)
			return if z > 0 then 0.13 - math.abs(y - 1.95) else -1
		end, CREAM)
		body:Add(Shape.box(Vector3.new(1.3, 0.85, 0.2), { colour = 0x3AA5CB }):Turn(12, 0, 0), 0, 0.35, 1.82)
		for index = -1, 1 do
			body:Add(
				Shape.box(Vector3.new(0.17, 0.72, 0.2), { colour = 0xF0C68A }):Turn(12, 0, index * 9),
				index * 0.36,
				0.92,
				1.78
			)
		end
		for index = 1, 7 do
			local a = (index / 8 + 0) * math.pi
			body:Add(
				Shape.ball(Vector3.new(0.62, 0.36, 0.42), 1):Paint(CREAM),
				math.cos(a) * 1.72,
				-0.32,
				math.sin(a) * 1.72
			)
		end
		-- The tail stands up, she is proud of it.
		for index, turn in { -26, 0, 26 } do
			body:Add(
				Shape.ball(Vector3.new(0.7, 1.9 - math.abs(index - 2) * 0.3, 0.55), 1)
					:Paint(WHITE)
					:Turn(-42, 0, turn),
				(index - 2) * -0.5,
				0.75,
				-1.95
			)
		end
		body:Add(
			Shape.tube(
				{ { -0.5, 0, 0 }, { 0, 0.22, -0.25 }, { 0.5, 0, 0 } },
				0.16,
				{ sides = 5, colour = CREAM }
			),
			0,
			1.9,
			-1.2
		)
		return dress(make, body, 3.4, 0.09)
	end,

	["folk/honk_head"] = function(make)
		local Shape = make.Shape
		local head = Shape.tube(
			{ { 0, -0.3, -0.1 }, { 0, 1.2, -0.35 }, { 0, 2.5, 0.05 }, { 0, 3.1, 0.3 } },
			function(share)
				return 0.72 - 0.26 * share
			end,
			{ sides = 10, smooth = 2, colour = WHITE }
		)
		head:Add(Shape.ball(Vector3.new(2.05, 1.95, 2.15), 3):Paint(WHITE), 0, 3.55, 0.35)
		-- Her beak is a loud one.
		head:Add(
			Shape.lathe({ { 0, 1.35 }, { 0.32, 1.2 }, { 0.5, 0.6 }, { 0.62, 0 }, { 0, 0 } }, {
				sides = 8,
				smooth = 0,
				colour = ORANGE,
			})
				:Scale(1.1, 1, 0.62)
				:Turn(96, 0, 0),
			0,
			3.38,
			1.2
		)
		-- A string of buttons that others have lost in the wash.
		for index = 0, 2 do
			local a = (index + 0.5) / 6 * TAU
			local colour = ({ 0xFF5D8F, 0x5CC8E8, 0x8BD450 })[index % 3 + 1]
			head:Add(
				Shape.box(Vector3.new(0.34, 0.34, 0.16), { colour = colour }):Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 0.72,
				0.35 + math.sin(a) * -0.14,
				-0.2 + math.sin(a) * 0.72
			)
		end
		-- The hat: a straw plate with a cloth, held by the famous peg.
		local hat = Shape.lathe(
			{ { 0, 0.62 }, { 0.62, 0.55 }, { 0.78, 0.12 }, { 1.55, 0 }, { 1.5, -0.12 }, { 0, -0.05 } },
			{
				sides = 14,
				smooth = 1,
				colour = 0xF6DDA0,
			}
		)
		hat:Split(function(_, y)
			return 0.15 - math.abs(y - 0.24)
		end, 0xFF5D8F)
		for _, side in { -1, 1 } do
			hat:Add(
				Shape.box(Vector3.new(0.2, 1.5, 0.3), { colour = 0xD99A55 }):Turn(0, 0, side * 6),
				side * 0.15 + 0.5,
				0.95,
				0.3
			)
		end
		hat:Add(
			Shape.tube(
				{ { -0.3, 0, 0 }, { 0, 0.16, 0.2 }, { 0.3, 0, 0 } },
				0.07,
				{ sides = 5, colour = 0x8FAFCB }
			),
			0.5,
			0.9,
			0.35
		)
		head:Add(hat:Turn(-8, 0, -9), 0.05, 4.4, 0.2)
		return face(make, head, 3, 0.085, {
			y = 3.98,
			size = 0.6,
			apart = 0.66,
			sides = 8,
			iris = 0x7A4FD0,
			angle = 0,
			lid = 0.24,
			brow = 12,
			hair = NIGHT,
			thick = 0.12,
			mouth = false,
			cheeks = 0xFFB3C7,
			skin = WHITE,
		})
	end,

	["folk/honk_arm"] = function(make)
		local Shape = make.Shape
		local wing = Shape.ball(Vector3.new(0.7, 1.9, 1.5), 2):Paint(WHITE):Move(0, -0.75, 0)
		for index = 0, 2 do
			wing:Add(
				Shape.ball(Vector3.new(0.42, 1.25, 0.6), 1):Paint(WHITE):Turn(-14 + index * 18, 0, 0),
				0,
				-1.75 + math.abs(index - 1) * 0.12,
				0.46 - index * 0.46
			)
		end
		return dress(make, wing, 2, 0.08)
	end,

	["folk/honk_foot"] = function(make)
		local Shape = make.Shape
		local foot = Shape.tube({ { 0, 1, 0 }, { 0, 0, 0 } }, 0.19, { sides = 6, colour = ORANGE })
		for index = -1, 1 do
			foot:Add(
				Shape.ball(Vector3.new(0.5, 0.26, 1.35), 1):Paint(ORANGE):Turn(0, index * 26, 0),
				index * 0.27,
				-0.02,
				0.45
			)
		end
		return dress(make, foot, 1.6, 0.07)
	end,

	-- ─── Conductor Baa ─────────────────────────────────────────────────────────────────
	["folk/baa"] = function(make)
		local Shape = make.Shape
		local body = Shape.bunch({
			{ 0, 1.0, 0, 1.75 },
			{ 0.75, 1.6, -0.3, 1.05 },
			{ -0.75, 1.6, -0.3, 1.05 },
			{ 0.85, 0.35, -0.4, 1.1 },
			{ -0.85, 0.35, -0.4, 1.1 },
			{ 0, 0.9, -1.05, 1.15 },
		}, { detail = 2, colour = WHITE })
		-- The waistcoat of the railway: it closes with one button, and that one is brave.
		local vest = Shape.ball(Vector3.new(3.3, 2.9, 3.4), 3):Paint(0xE8493F):Move(0, 0.95, 0.14)
		vest:Split(function(x, y, z)
			return if z > 0 then 0.5 * (y - 0.7) - math.abs(x) + 0.12 else -1
		end, CREAM)
		vest:Split(function(_, y)
			return y - 2.02
		end, WHITE)
		vest:Split(function(_, y)
			return -0.12 - y
		end, WHITE)
		body:Add(vest)
		body:Add(Shape.ball(Vector3.new(0.42, 0.42, 0.24), 2):Paint(0xBFD3E8), 0, 0.52, 1.8)
		-- A watch on a chain, wound far too often.
		body:Add(Shape.tube({ { 0.05, 0.55, 1.82 }, { 0.5, 0.18, 1.82 }, { 1.0, 0.5, 1.55 } }, 0.07, {
			sides = 5,
			smooth = 2,
			colour = 0xBFD3E8,
		}))
		body:Add(Shape.ball(Vector3.new(0.7, 0.7, 0.22), 1):Paint(0xBFD3E8):Turn(0, 32, 0), 1.08, 0.3, 1.5)
		body:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.12), 2):Paint(CREAM):Turn(0, 32, 0), 1.13, 0.3, 1.6)
		return dress(make, body, 3.6, 0.09)
	end,

	["folk/baa_head"] = function(make)
		local Shape = make.Shape
		local FUR = 0x5A4F78
		local head = Shape.ball(Vector3.new(1.75, 2, 1.9), 3):Paint(FUR):Move(0, 0.95, 0.2)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.ball(Vector3.new(1.35, 0.62, 0.45), 2):Paint(FUR):Turn(0, 0, -side * 22),
				side * 1.25,
				1.1,
				-0.05
			)
		end
		head:Add(
			Shape.puff({
				{ 0, 0, 0, 0.72 },
				{ 0.62, -0.12, -0.05, 0.5 },
				{ -0.62, -0.12, -0.05, 0.5 },
				{ 0, -0.1, -0.6, 0.62 },
			}, { detail = 1 }):Paint(WHITE),
			0,
			1.85,
			0
		)
		-- The whistle never leaves the corner of the mouth.
		head:Add(Shape.ball(Vector3.new(0.42, 0.4, 0.34), 1):Paint(0xBFD3E8), 0.42, 0.42, 1.12)
		head:Add(Shape.box(Vector3.new(0.2, 0.16, 0.5), { colour = 0xBFD3E8 }), 0.3, 0.5, 1.2)
		local cap = Shape.lathe(
			{ { 0, 0.98 }, { 0.95, 0.9 }, { 1.05, 0.62 }, { 0.86, 0.2 }, { 0.9, -0.1 }, { 0, -0.1 } },
			{
				sides = 14,
				smooth = 1,
				colour = 0x2F5FC4,
			}
		)
		cap:Split(function(_, y)
			return 0.17 - math.abs(y - 0.08)
		end, 0xE8493F)
		cap:Add(Shape.ball(Vector3.new(1.5, 0.16, 1.1), 2):Paint(NIGHT):Turn(14, 0, 0), 0, -0.02, 0.78)
		cap:Add(Shape.ball(Vector3.new(0.4, 0.4, 0.16), 1):Paint(CREAM), 0, 0.5, 0.98)
		head:Add(cap:Turn(-6, 0, 10), -0.12, 2.3, 0)
		return face(make, head, 2.4, 0.08, {
			y = 1.14,
			size = 0.64,
			apart = 0.5,
			sides = 10,
			iris = 0xE8893F,
			angle = 0,
			lid = 0.14,
			brow = -8,
			hair = WHITE,
			thick = 0.18,
			mouth = false,
			cheeks = 0x9A6F9F,
			skin = FUR,
		})
	end,

	["folk/baa_arm"] = function(make)
		local Shape = make.Shape
		local arm = Shape.bunch(
			{ { 0, -0.15, 0, 0.55 }, { 0.05, -0.65, 0.05, 0.48 }, { 0, -1.1, 0.15, 0.42 } },
			{
				detail = 1,
				colour = WHITE,
			}
		)
		arm:Add(glove(Shape, 0.95, CREAM), 0, -1.6, 0.25)
		return dress(make, arm, 1.8, 0.07)
	end,

	["folk/baa_foot"] = function(make)
		local Shape = make.Shape
		local foot = Shape.tube({ { 0, 0.7, 0 }, { 0, 0, 0 } }, 0.3, { sides = 7, colour = 0x5A4F78 })
		for _, side in { -1, 1 } do
			foot:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.95), 2):Paint(NIGHT), side * 0.22, -0.1, 0.16)
		end
		return dress(make, foot, 1.5, 0.065)
	end,

	-- ─── Grandpa Bean ──────────────────────────────────────────────────────────────────
	["folk/bean"] = function(make)
		local Shape = make.Shape
		local GREEN = 0x9BCB4A
		-- He is a bean: bent in the back from a hundred years of growing.
		local body = Shape.ball(Vector3.new(2.7, 4.3, 2.5), 3):Paint(GREEN):Move(0, 1.35, 0)
		body:Bend(-34, 0)
		body:Split(function(x, y, z)
			return if z > 0 then 1.15 - math.sqrt(x * x + ((y - 0.75) * 0.72) ^ 2) else -1
		end, 0xD6EE9A)
		for _, spot in
			{ { -1.12, 1.9, -0.2 }, { 1.15, 1.2, -0.3 }, { 0.75, 2.4, -0.75 }, { -0.7, 0.5, -1.0 } }
		do
			body:Add(Shape.ball(Vector3.new(0.34, 0.4, 0.34), 1):Paint(0x7FB238), spot[1], spot[2], spot[3])
		end
		-- Braces from tendrils, one button of bark.
		for _, side in { -1, 1 } do
			body:Add(
				Shape.tube(
					{ { side * 0.6, -0.1, 1.12 }, { side * 0.72, 1.2, 1.12 }, { side * 0.62, 2.4, 0.72 } },
					0.12,
					{ sides = 5, smooth = 1, colour = 0x5C8F2A }
				)
			)
		end
		body:Add(Shape.ball(Vector3.new(0.36, 0.36, 0.2), 1):Paint(0x9A6A3C), 0.6, 0.1, 1.2)
		return dress(make, body, 3.4, 0.09)
	end,

	["folk/bean_head"] = function(make)
		local Shape = make.Shape
		local SKIN = 0xB4DB63
		local head = Shape.ball(Vector3.new(2.2, 2.0, 2.0), 3):Paint(SKIN):Move(0, 0.9, 0.1)
		head:Add(Shape.ball(Vector3.new(0.72, 0.62, 0.8), 2):Paint(0x8FC23F), 0, 0.78, 1.14)
		-- The moustache: two tendrils that curl when he is pleased.
		for _, side in { -1, 1 } do
			head:Add(Shape.tube({
				{ side * 0.04, 0.42, 1.1 },
				{ side * 0.75, 0.2, 1.15 },
				{ side * 1.4, 0.32, 0.9 },
				{ side * 1.75, 0.75, 0.72 },
				{ side * 1.5, 1.0, 0.75 },
				{ side * 1.32, 0.76, 0.8 },
			}, function(share)
				return 0.2 - 0.13 * share
			end, { sides = 6, smooth = 2, cap = "round", colour = CREAM }))
		end
		-- A leaf for a hat, with a drop of dew that never falls.
		for index = 0, 4 do
			local leaf = Shape.slab(Shape.Outline.leaf(1.75, 1.05, 3), 0.16, {
				colour = if index % 2 == 0 then 0x4FA83A else 0x66BE4B,
			})
			head:Add(leaf:Turn(-68, 0, 0):Turn(0, index * 72 + 20, 0), 0, 1.82, 0)
		end
		head:Add(Shape.tube({ { 0, 1.8, 0 }, { 0.1, 2.4, 0 }, { 0.45, 2.7, 0.05 } }, 0.12, {
			sides = 5,
			smooth = 1,
			colour = 0x3D8A2E,
		}))
		head:Add(Shape.ball(Vector3.new(0.34, 0.42, 0.34), 1):Paint(0xBDEBFF), 0.5, 2.52, 0.08)
		return face(make, head, 2.4, 0.08, {
			y = 1.27,
			size = 0.6,
			apart = 0.68,
			sides = 10,
			iris = 0x8A5A2E,
			angle = 0,
			lid = 0.3,
			brow = -14,
			hair = CREAM,
			thick = 0.26,
			mouth = false,
			cheeks = 0xF2B06A,
			skin = SKIN,
		})
	end,

	["folk/bean_arm"] = function(make)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0.05, 0 }, { 0.12, -0.7, 0.05 }, { 0, -1.35, 0.25 } }, 0.2, {
			sides = 7,
			smooth = 2,
			colour = 0x7FB238,
		})
		arm:Add(glove(Shape, 0.85, 0xB4DB63), 0, -1.55, 0.3)
		return dress(make, arm, 1.6, 0.065)
	end,

	["folk/bean_foot"] = function(make)
		local Shape = make.Shape
		local foot = Shape.tube({ { 0, 0.7, 0 }, { 0, 0, 0 } }, 0.22, { sides = 6, colour = 0x7FB238 })
		foot:Add(Shape.ball(Vector3.new(0.95, 0.62, 1.45), 2, 2.2):Paint(0x9A6A3C), 0, -0.04, 0.25)
		foot:Add(Shape.ball(Vector3.new(0.3, 0.3, 0.3), 1):Paint(0xC9925A), 0, 0.12, 1.0)
		return dress(make, foot, 1.5, 0.065)
	end,

	-- His stick, held in the right hand; origin = the hand.
	["folk/bean_stick"] = function(make)
		local Shape = make.Shape
		local stick = Shape.tube({
			{ 0, -2.6, 0 },
			{ 0.12, -1, 0 },
			{ -0.05, 0.4, 0 },
			{ 0.2, 1.1, 0 },
			{ 0.75, 1.15, 0 },
			{ 0.8, 0.7, 0 },
		}, 0.16, { sides = 6, smooth = 2, cap = "round", colour = 0x9A6A3C })
		stick:Add(
			Shape.slab(Shape.Outline.leaf(0.8, 0.45, 2), 0.1, { colour = 0x66BE4B }):Turn(0, 0, -50),
			0.1,
			0.5,
			0
		)
		return dress(make, stick, 2, 0.06)
	end,
}

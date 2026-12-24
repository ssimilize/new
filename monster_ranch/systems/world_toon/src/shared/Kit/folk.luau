-- Who lives in Toon Meadows, and the three things one meets on the way.
local Ink = require(script.Parent.Parent.Ink)

local WOOL, RED = 0xFFFFFF, 0xFF5A5F

local function legs(Shape, spots: any, tall: number, thick: number, colour): any
	local out = Shape.new()
	for _, at in spots do
		out:Add(
			Shape.tube(
				{ { at[1], 0, at[2] }, { at[1], tall, at[2] } },
				thick,
				{ sides = 4, smooth = 1, colour = colour }
			)
		)
	end
	return out
end

return {
	-- A sheep, 7 long, that chews. Its feet at 0: it also stands on the underside of islands.
	["toon/sheep"] = function(make)
		local Shape = make.Shape
		local sheep = Shape.bunch({
			{ 0, 4.4, 0.9, 2.6 },
			{ 0, 4.6, -1.7, 2.3 },
			{ 0, 5.3, -0.2, 2.2 },
		}, {
			detail = 1,
			colour = WOOL,
		})
		sheep:Add(
			legs(Shape, { { 1.1, 1.5 }, { -1.1, 1.5 }, { 1.1, -1.6 }, { -1.1, -1.6 } }, 2.6, 0.42, Ink.INK)
		)
		local head = Shape.ball(Vector3.new(2.6, 3, 2.7), 1):Paint(0x4B4266):Move(0, 5.3, 4.1)
		sheep:Add(head)
		for _, side in { -1, 1 } do
			sheep:Add(
				Shape.ball(Vector3.new(2, 0.9, 1.1), 0):Paint(0x4B4266):Turn(0, 0, -side * 24),
				side * 1.8,
				5.8,
				3.7
			)
		end
		sheep:Add(Shape.ball(Vector3.new(2.5, 1.7, 2.1), 1):Paint(WOOL), 0, 6.8, 3.6)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.95, { look = { side * 0.6, 0.2 }, points = 7 }), side * 0.6, 5.6, 5.42)
		end
		face:Add(Shape.box(Vector3.new(0.5, 0.42, 0.1), { colour = 0xFFFFFF }):Minor(), 0.15, 4.45, 5.22)
		local pieces =
			make.Craft.toon(sheep, { unit = 5, line = 0.16, strokes = 0, shine = false, shade = 0.24 })
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A goose of the flying school: goggles, a red scarf, no idea where to. 9 long, flies towards +z.
	["toon/goose"] = function(make)
		local Shape = make.Shape
		local goose = Shape.ball(Vector3.new(4.4, 4, 6.7), 1):Paint(WOOL)
		goose:Add(
			Shape.tube(
				{ { 0, 0.7, 2 }, { 0, 2.2, 3.6 }, { 0, 3.6, 3.9 } },
				0.9,
				{ sides = 4, smooth = 1, colour = WOOL }
			)
		)
		goose:Add(Shape.ball(Vector3.new(2.7, 2.6, 2.9), 1):Paint(WOOL), 0, 4.5, 4.2)
		goose:Add(
			Shape.lathe({ { 0, 1.7 }, { 0.5, 1.3 }, { 0.9, 0 }, { 0, 0 } }, { sides = 5, colour = 0xFF9F2E })
				:Turn(90, 0, 0),
			0,
			4.2,
			5.2
		)
		goose:Add(
			Shape.tube(
				{ { -1.25, 1.9, 3.2 }, { 0, 1.5, 4.3 }, { 1.25, 1.9, 3.2 }, { 0, 2.5, 2.5 } },
				0.5,
				{ sides = 4, smooth = 1, closed = true, colour = RED }
			)
		)
		goose:Add(
			Shape.slab(Shape.Outline.leaf(4.4, 1.2, 1), 0.25, { colour = RED }):Turn(0, 90, -76),
			0.6,
			2.7,
			0.8
		)
		for _, side in { -1, 1 } do
			goose:Add(
				Shape.slab(Shape.Outline.leaf(2.6, 1.6, 1), 0.3, { colour = 0xFF9F2E }):Turn(-78, 0, 0),
				side * 0.9,
				-1.5,
				-3
			)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Shape.tube(
					Ink.ring(6, function()
						return 0.74
					end),
					0.2,
					{ closed = true, sides = 4, colour = 0x8A5A3A }
				):Minor(),
				side * 0.72,
				4.9,
				5.35
			)
			face:Add(
				Ink.eye(Shape, 1.15, { look = { side * 0.9, -side * 0.7 } }):Scale(1, 0.84, 1),
				side * 0.72,
				4.9,
				5.4
			)
		end
		local pieces =
			make.Craft.toon(goose, { unit = 5, line = 0.17, strokes = 0, shine = false, shade = 0.24 })
		pieces[1].shape:Add(face)
		return pieces
	end,
	-- Her wing: held at the origin, reaches 6 to +x.
	["toon/goose_wing"] = function(make)
		local Shape = make.Shape
		local wing = Shape.slab(
			{
				{ 0, 1.3 },
				{ 3, 1.7 },
				{ 6.4, 0.7 },
				{ 5.6, -0.2 },
				{ 5.9, -1 },
				{ 4.2, -1.1 },
				{ 4.2, -2 },
				{ 2.4, -1.8 },
				{ 0, -1.5 },
			},
			0.5,
			{
				round = 0.15,
				steps = 1,
				colour = WOOL,
			}
		):Turn(-90, 0, 0)
		return make.Craft.toon(wing, { unit = 5, line = 0.17, strokes = 0, shine = false, shade = 0.24 })
	end,

	-- A frog who fishes for stars from the edge of an island. The end of his line hangs 34 below.
	["toon/frog"] = function(make)
		local Shape = make.Shape
		local frog = Shape.ball(Vector3.new(6.2, 5.2, 5.2), 1):Paint(0x57D66B):Move(0, 2.4, 0)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			frog:Add(Shape.ball(2.6, 1):Paint(0x57D66B), side * 1.5, 4.9, 0.7)
			face:Add(Ink.eye(Shape, 1.7, { look = { side * 0.2, -0.9 } }), side * 1.5, 5, 2)
			frog:Add(
				Shape.tube(
					{ { side * 2.2, 1.6, 0.6 }, { side * 3, 1.4, 3 }, { side * 2.6, -1.6, 3.6 } },
					0.75,
					{ sides = 4, smooth = 1, colour = 0x3FBF62 }
				)
			)
			frog:Add(Shape.ball(Vector3.new(2.3, 1, 2.5), 0):Paint(0x3FBF62), side * 2.6, -1.9, 4)
		end
		face:Add(Ink.line(Shape, { { -1.7, 0.4 }, { 0, -0.35 }, { 1.7, 0.4 } }, 0.16), 0, 2.9, 2.55)
		-- A straw hat, a rod, a line, and a star that is too clever.
		frog:Add(
			Shape.lathe(
				{ { 0, 1.7 }, { 1.4, 1.5 }, { 1.7, 0.2 }, { 3.6, -0.3 }, { 3.6, -0.6 }, { 0, -0.6 } },
				{ sides = 6, smooth = 1, colour = 0xFFD98A }
			),
			0,
			6.6,
			-0.4
		)
		frog:Add(
			Shape.tube(
				{ { 1.8, 1.8, 2.2 }, { 1.4, 5.4, 6.6 }, { 0.8, 7.4, 11 } },
				0.22,
				{ sides = 4, smooth = 1, colour = Ink.BARK }
			)
		)
		frog:Add(
			Shape.tube(
				{ { 0.8, 7.3, 11 }, { 0.8, -31, 11 } },
				0.11,
				{ sides = 3, smooth = 1, colour = Ink.INK }
			)
		)
		frog:Add(Shape.slab(Shape.Outline.star(5, 2, 1.1, 0.5), 0.8, { colour = Ink.GOLD }), 0.8, -32.4, 11)
		face:Add(Ink.line(Shape, { { -0.5, 0.2 }, { 0, -0.1 }, { 0.5, 0.2 } }, 0.12), 0.8, -32.6, 11.5)
		local pieces =
			make.Craft.toon(frog, { unit = 5, line = 0.17, strokes = 0, shine = false, shade = 0.26 })
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A snail that has been on its way to the Moon since spring; its house is lit. 16 long, its foot towards -z.
	["toon/snail"] = function(make)
		local Shape = make.Shape
		local snail = Shape.tube({ { 0, -8, 0 }, { 0, -2, 0.4 }, { 0, 5, 0.6 }, { 0, 9, 3.4 } }, function(t)
			return 1.1 + 1.5 * math.sin(math.min(1, t * 1.2) * math.pi * 0.62)
		end, { sides = 7, smooth = 2, colour = 0xFFD9A0 })
		local house = Shape.lathe(
			{ { 0, 2.6 }, { 3, 2.4 }, { 5.2, 0.6 }, { 5.2, -1 }, { 0, -1.6 } },
			{ sides = 12, colour = RED }
		):Turn(0, 0, -90)
		house:Split(function(_, y, z)
			return math.sin(math.sqrt(y * y + z * z) * 2.1 + math.atan2(y, z))
		end, 0xFFB52E)
		snail:Add(house, -0.4, -1, 5.4)
		snail:Add(Shape.box(Vector3.new(1, 2.6, 1.3), { colour = Ink.BARK }), 0.5, 5, 7.4)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			snail:Add(
				Shape.tube(
					{ { side * 0.6, 9, 4 }, { side * 1.5, 12.2, 4.6 } },
					0.32,
					{ sides = 4, smooth = 1, colour = 0xFFD9A0 }
				)
			)
			face:Add(Ink.eye(Shape, 1.8, { look = { 0, 0.6 } }), side * 1.5, 12.6, 5.2)
		end
		local window = Shape.new()
		for i = 0, 2 do
			local a = i * 2.1 + 0.6
			window:Add(
				Shape.box(Vector3.new(0.3, 1.5, 1.3), {}),
				2.7,
				-1 + math.cos(a) * 2.5,
				5.4 + math.sin(a) * 2.5
			)
		end
		window:Paint(0xFFE27A)
		local pieces =
			make.Craft.toon(snail, { unit = 6, line = 0.2, strokes = 0, shine = false, shade = 0.26 })
		pieces[1].shape:Add(face)
		return make.Craft.pieces(pieces, { make.Craft.piece(window, "Neon", { light = true }) })
	end,

	-- A balloon with cheeks, 26 across and 44 tall, and a basket under it. Hangs from the origin at its middle.
	["toon/balloon"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local skin = Shape.lathe(
				{ { 0, 17 }, { 7, 15.6 }, { 12.4, 9 }, { 13, 2 }, { 9, -7 }, { 3.4, -14 }, { 0, -14 } },
				{
					sides = 12,
					smooth = 1,
					colour = 0xFFB52E,
				}
			)
			skin:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 4)
			end, RED)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Ink.on(skin, Ink.eye(Shape, 4.6, { look = { 0, -0.6 } }), side * 4, 5, face, 0.4)
				Ink.on(skin, Ink.disc(Shape, 3.6, 2.4, 0xFFFFFF, 8):Minor(), side * 7.2, 0, face, 0.35)
			end
			Ink.on(skin, Ink.mouth(Shape, 5, 3.2), 0, 1.6, face, 0.4)
			skin:Add(Shape.box(Vector3.new(6, 4.6, 6), { round = 0.8, colour = 0xD69A54 }), 0, -23, 0)
			for i = 0, 3 do
				local x, z = if i < 2 then 2.6 else -2.6, if i % 2 == 0 then 2.6 else -2.6
				skin:Add(
					Shape.tube(
						{ { x, -21, z }, { x * 1.1, -13, z * 1.1 } },
						0.2,
						{ sides = 3, smooth = 1, colour = Ink.INK }
					)
				)
			end
			local pieces =
				make.Craft.toon(skin, { unit = 16, line = 0.35, strokes = 0, shine = false, shade = 0.26 })
			pieces[1].shape:Add(face)
			return pieces
		end,
	},

	-- The windmill whose nose is its hub. The hub is the origin, its axis +z; the house leans back under it.
	["toon/mill"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mill = Shape.lathe({
				{ 0, 27 },
				{ 9, 24 },
				{ 16, 15 },
				{ 17, 12 },
				{ 14.5, 10 },
				{ 14.5, 6 },
				{ 21, -52 },
				{ 0, -52 },
			}, {
				sides = 10,
				colour = 0xFFC233, -- seen from below, in the shade: there cream is a dirty grey
			})
			mill:Paint(RED, function(_, y)
				return y > 11
			end)
			mill:Move(0, 0, -20)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Ink.on(
					mill,
					Ink.eye(Shape, 11, { look = { -side * 0.7, 0 }, lid = 0.2, skin = RED }),
					side * 7.5,
					10,
					face,
					0.7
				)
				Ink.on(mill, Ink.disc(Shape, 6, 4, Ink.CHEEK, 10):Minor(), side * 11, -8, face, 0.6)
			end
			local z = mill:Front(0, -13)
			face:Add(Ink.mouth(Shape, 15, 11, { teeth = true }), 0, -13, z + 1)
			mill:Add(Shape.box(Vector3.new(10, 15, 3), { colour = Ink.BARK }), 0, -45, 0.5)
			mill:Add(
				Shape.tube({ { 0, 0, -8 }, { 0, 0, 1 } }, 2, { sides = 5, smooth = 1, colour = Ink.BARK })
			)
			-- What it stands on.
			mill:Add(
				Shape.isle(
					32,
					34,
					{ top = 0x86EC58, side = 0xE6A468, seed = 11, dome = 2, lip = 8, teeth = 2, sides = 8 }
				),
				0,
				-52,
				-18
			)
			for i, at in { { 20, -8 }, { -16, 2 } } do
				mill:Add(
					Shape.bunch(
						{ { 0, 2, 0, 4 }, { 3, 1, 0, 3 } },
						{ detail = 2, colour = if i == 1 then 0x46C94F else 0xC4F76A }
					),
					at[1],
					-51,
					at[2]
				)
			end
			local pieces =
				make.Craft.toon(mill, { unit = 34, line = 0.6, strokes = 0, shine = false, shade = 0.26 })
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
	-- Its four sails, 176 from tip to tip, turning about z; patched with hearts.
	["toon/mill_sails"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wheel = Shape.ball(Vector3.new(10, 10, 9), 2):Paint(0xFF8A5B)
			for i = 0, 3 do
				local arm = Shape.box(Vector3.new(3, 86, 2.4), { colour = Ink.BARK }):Move(0, 45, 0)
				local cloth = Shape.sheet(
					20,
					60,
					{ cells = { 2, 3 }, colour = if i % 2 == 0 then 0x8B5CF0 else RED, thick = 1 }
				)
				arm:Add(cloth:Turn(90, 0, 0):Turn(0, 14, 0), 10.5, 54, -1)
				for k = 0, 1 do
					arm:Add(
						Shape.box(Vector3.new(22, 1.2, 1.6), { colour = Ink.BARK }):Turn(0, 14, 0),
						9.5,
						27 + 53 * k,
						0
					)
				end
				if i % 2 == 0 then
					arm:Add(
						Shape.slab(Shape.Outline.heart(13, 10), 2.6, { colour = Ink.GOLD }):Turn(0, 14, 0),
						11,
						62,
						-1
					)
				end
				wheel:Add(arm:Turn(0, 0, i * 90))
			end
			return make.Craft.toon(
				wheel,
				{ unit = 34, line = 0.55, strokes = 0, shine = false, shade = 0.26 }
			)
		end,
	},

	-- The underpants of a giant, drying in the wind. One flies in at a leg (front, +z) and out at the waist. The middle of
	-- the leg to fly through is the origin; it is 58 wide inside.
	["toon/pants"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local function hose(r: number, from: number, to: number, sides: number): any
				return Shape.lathe(
					{ { r, to }, { r, from }, { r - 1.6, from }, { r - 1.6, to }, { r, to } },
					{ sides = sides, colour = 0xFFCB3A, open = true }
				):Turn(90, 0, 0)
			end
			local pants = hose(31, -8, 34, 14)
			pants:Add(hose(31, -8, 34, 14):Turn(0, 7, 0), 62, 0, 0)
			local waist = Shape.lathe(
				{ { 34, 6 }, { 32, -34 }, { 30.4, -34 }, { 32.4, 6 }, { 34, 6 } },
				{ sides = 14, colour = 0xFFCB3A, open = true }
			)
				:Turn(90, 0, 0)
				:Scale(1.92, 1, 1)
			pants:Add(waist, 31, 0, -2)
			-- A red hem, a blue waistband, and hearts inside and out.
			pants:Paint(RED, function(_, _, z)
				return z > 32
			end)
			pants:Paint(0x5CC6FF, function(_, _, z)
				return z < -34
			end)
			local heart = Shape.slab(Shape.Outline.heart(13, 8), 2.6, { colour = RED })
			for leg = 0, 1 do
				for k = 0, 3 do
					local a = (k + leg * 0.5) / 4 * 2 * math.pi
					local at = heart:Clone():Turn(-90, 0, 0):Turn(0, 0, math.deg(a) - 90)
					pants:Add(at, leg * 62 + math.cos(a) * 30.2, math.sin(a) * 30.2, 12 + 12 * (k % 2))
				end
			end
			return make.Craft.toon(pants, { unit = 44, line = 0.7, strokes = 0, shine = false, shade = 0.24 })
		end,
	},
	-- The line it hangs on, 170 long, with a sock and a shirt for a small giant. The middle is the origin.
	["toon/laundry"] = function(make)
		local Shape = make.Shape
		local line = Shape.tube(
			{ { -85, 9, 0 }, { -30, 1, 0 }, { 30, 1, 0 }, { 85, 9, 0 } },
			0.7,
			{ sides = 4, smooth = 2, colour = Ink.BARK }
		)
		for i, x in { -30, -8, 18, 34 } do
			line:Add(
				Shape.box(Vector3.new(1.8, 6, 2.6), { colour = if i % 2 == 0 then Ink.GOLD else 0x5CC6FF }),
				x,
				0,
				0
			)
		end
		local sock = Shape.slab(
			{ { -4, 0 }, { -4, -18 }, { -13, -22 }, { -13, -28 }, { 4, -28 }, { 5, 0 } },
			3,
			{ round = 1, steps = 1, colour = 0xB78BFF }
		)
		sock:Split(function(_, y)
			return math.sin(y * 0.7)
		end, WOOL)
		line:Add(sock, -58, 4, 0)
		line:Add(sock:Clone():Turn(0, 0, 9), -74, 6, 0)
		line:Add(
			Shape.slab(
				{
					{ -8, 0 },
					{ -16, -7 },
					{ -12, -13 },
					{ -8, -10 },
					{ -8, -28 },
					{ 8, -28 },
					{ 8, -10 },
					{ 12, -13 },
					{ 16, -7 },
					{ 8, 0 },
				},
				2.6,
				{
					round = 0.8,
					steps = 1,
					colour = 0x5CC6FF,
				}
			),
			64,
			5,
			0
		)
		return make.Craft.toon(line, { unit = 18, line = 0.4, strokes = 0, shine = false, shade = 0.26 })
	end,
}

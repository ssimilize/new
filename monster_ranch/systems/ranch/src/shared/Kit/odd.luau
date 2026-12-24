--[[
	Odd: things on the plot that nobody asked for (World/Odd.luau says what they do) and what the evening brings (World/Day.luau).
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local WHITE, RED, GOLD, SKIN = 0xFFFDF5, 0xFF5A5F, 0xFFD23F, 0xFFC9A3

local function dress(make: any, shape: any, unit: number, line: number, more: any?): any
	local options = { unit = unit, line = line, strokes = 0, shine = false, shade = 0.22 }
	for key, value in more or {} do
		options[key] = value
	end
	return make.Craft.toon(shape, options)
end

-- The glass of a lantern: of light when it burns, plain glass when not.
local function bulb(make: any): any
	return make.Shape.lathe(
		{ { 0, 0.55 }, { 0.62, 0.4 }, { 0.8, -0.2 }, { 0.5, -0.8 }, { 0, -0.95 } },
		{ sides = 8, smooth = 1, colour = 0xFFFFFF }
	)
end

return {
	-- 4.6 tall, looks to +z, and only when nobody looks at him.
	["toon/gnome"] = function(make)
		local Shape = make.Shape
		local gnome = Shape.ball(Vector3.new(2.3, 2.1, 2), 2, 2.3):Paint(0x4DB8FF):Move(0, 1.1, 0)
		gnome:Add(Shape.ball(Vector3.new(1.5, 1.4, 1.4), 2):Paint(SKIN), 0, 2.2, 0)
		-- The beard, down to the belt.
		gnome:Add(
			Shape.slab({ { -0.72, 0.1 }, { 0.72, 0.1 }, { 0.5, -0.9 }, { 0, -1.5 }, { -0.5, -0.9 } }, 0.7, {
				puff = 0.4,
				rings = 1,
				colour = WHITE,
			}),
			0,
			2.05,
			0.6
		)
		gnome:Add(
			Shape.lathe({ { 0, 2.5 }, { 0.3, 1.7 }, { 0.72, 0.5 }, { 0.95, 0 }, { 0, 0 } }, {
				sides = 9,
				smooth = 1,
				colour = RED,
			}):Bend(24, 90),
			0,
			2.6,
			-0.05
		)
		gnome:Add(Shape.ball(0.52, 2):Paint(0xFF9C8A), 0, 2.28, 0.86)
		for _, side in { -1, 1 } do
			gnome:Add(Shape.ball(Vector3.new(0.9, 0.5, 1.3), 1):Paint(0x7A4A2B), side * 0.55, 0.25, 0.7)
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.34, { points = 6, look = { side * 0.8, 0 } }), side * 0.34, 2.5, 0.72)
		end
		local pieces = dress(make, gnome, 2.4, 0.1)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- The whole carrot: 13 long, its shoulder at the origin, the tip below. It takes a while.
	["toon/carrot"] = function(make)
		local Shape = make.Shape
		local carrot = Shape.lathe(
			{ { 0, 0.3 }, { 0.6, 0.25 }, { 0.95, -0.4 }, { 0.8, -5 }, { 0.45, -10.5 }, { 0, -13 } },
			{
				sides = 9,
				smooth = 1,
				colour = 0xFF8A3C,
				wave = function(a)
					return 1 + 0.06 * math.sin(a * 3)
				end,
			}
		)
		carrot:Split(function(_, y)
			return 0.1 - math.abs((y * 1.4) % 1.9 - 0.95)
		end, 0xE96F28)
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			carrot:Add(
				Shape.slab(
					{ { -0.12, 0 }, { 0.12, 0 }, { 0.42, 1.3 }, { 0, 2.2 }, { -0.42, 1.3 } },
					0.2,
					{ colour = 0x57D66B }
				):Turn(24, math.deg(a), 0),
				math.cos(a) * 0.12,
				0.15,
				math.sin(a) * 0.12
			)
		end
		local pieces = dress(make, carrot, 2.4, 0.11)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.4, { points = 6 }), side * 0.34, -1.2, 0.98)
		end
		face:Add(Ink.mouth(Shape, 0.4, 0.4, { points = 6 }), 0, -1.75, 0.98)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- 7 tall, arms out, a bucket for a hat; front +z.
	["toon/scarecrow"] = function(make)
		local Shape = make.Shape
		local crow = Shape.tube(
			{ { 0, 0, 0 }, { 0.1, 3.4, 0 } },
			0.3,
			{ sides = 5, smooth = 1, colour = 0xA8683A }
		)
		crow:Add(Shape.ball(Vector3.new(2.1, 2.6, 1.6), 2, 2.4):Paint(0xFF8AC8), 0, 3.3, 0)
		crow:Add(
			Shape.tube(
				{ { -2.9, 4.2, 0 }, { 0, 3.9, 0 }, { 2.9, 4.4, 0 } },
				0.42,
				{ sides = 6, smooth = 1, colour = 0xFFD98A }
			)
		)
		for _, side in { -1, 1 } do
			crow:Add(Shape.ball(0.95, 1):Paint(WHITE), side * 3.1, 4.3, 0)
		end
		crow:Add(Shape.ball(Vector3.new(2, 1.8, 1.8), 2):Paint(0xFFE3A8), 0, 5.4, 0)
		crow:Add(
			Shape.lathe({ { 0, 1.2 }, { 0.8, 1.2 }, { 1.1, 0 }, { 0, 0 } }, { sides = 10, colour = 0x9DB0C8 })
				:Turn(0, 0, -9),
			0.1,
			6,
			0
		)
		crow:Split(function(x, y)
			return if y < 4.4 and y > 2.2 then math.sin(x * 5) - 0.3 else -1
		end, 0xE85FA6)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.5, { points = 6 }), side * 0.42, 5.55, 0.88)
			face:Add(Ink.disc(Shape, 0.44, 0.28, 0xFF9FB2, 7), side * 0.72, 5.1, 0.82)
		end
		face:Add(Ink.line(Shape, { { -0.4, 0.12 }, { 0, -0.1 }, { 0.4, 0.12 } }, 0.09), 0, 5.02, 0.92)
		local pieces = dress(make, crow, 4, 0.13)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A lawn sprinkler, 1.8 tall, turns around y.
	["toon/sprinkler"] = function(make)
		local Shape = make.Shape
		local thing = Shape.lathe(
			{ { 0, 1.2 }, { 0.35, 1.1 }, { 0.4, 0.4 }, { 1.1, 0.2 }, { 1.1, 0 }, { 0, 0 } },
			{
				sides = 9,
				colour = 0x3FA9F5,
			}
		)
		thing:Add(
			Shape.tube({ { -1.5, 1.8, 0 }, { -0.7, 1.35, 0 }, { 0.7, 1.35, 0 }, { 1.5, 1.8, 0 } }, 0.24, {
				sides = 6,
				smooth = 1,
				colour = GOLD,
			})
		)
		for _, side in { -1, 1 } do
			thing:Add(Shape.ball(0.7, 1):Paint(RED), side * 1.6, 1.9, 0)
		end
		return dress(make, thing, 1.8, 0.09)
	end,

	-- A cloud of his own: 3.4 across, sulks towards +z. White: tint it grey or pink.
	["toon/drizzle"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.puff({
			{ 0, 0, 0, 1.05 },
			{ -1, -0.15, 0.05, 0.75 },
			{ 1, -0.1, 0, 0.8 },
			{ 0.35, 0.55, -0.1, 0.75 },
			{ -0.45, 0.45, 0.05, 0.65 },
		}, { detail = 2 }):Paint(0xFFFFFF)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 0.42, { points = 6, look = { 0, -0.8 } }), side * 0.4, 0.1, 1.02)
		end
		face:Add(Ink.line(Shape, { { -0.24, -0.08 }, { 0, 0.08 }, { 0.24, -0.08 } }, 0.08), 0, -0.4, 1.02)
		local pieces = dress(make, cloud, 3, 0.11)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- One wing, 1.7 long, from the origin to +x, its big lobe towards -z, with half of the body and one feeler.
	-- Two of them, the second turned over, are a butterfly. White.
	["toon/flutter"] = function(make)
		local Shape = make.Shape
		local wing = Shape.slab({
			{ 0, 0.55 },
			{ 0.9, 1.15 },
			{ 1.7, 0.9 },
			{ 1.35, 0.1 },
			{ 1.3, -0.7 },
			{ 0.7, -0.9 },
			{ 0, -0.4 },
		}, 0.12, { colour = 0xFFFFFF })
		wing:Split(function(x, y)
			return 0.35 - math.sqrt((x - 1) ^ 2 + (y - 0.35) ^ 2)
		end, GOLD)
		wing:Add(Shape.tube({ { 0, -0.85, 0 }, { 0, 0.95, 0 } }, function(t)
			return 0.1 + 0.12 * t
		end, { sides = 4, colour = 0x4A3550 }):Minor())
		wing:Add(
			Shape.tube({ { 0.04, 0.9, 0 }, { 0.45, 1.7, 0 } }, 0.05, { sides = 3, colour = 0x4A3550 }):Minor()
		)
		return dress(make, wing:Turn(-90, 0, 0), 1.6, 0.07)
	end,

	-- A lantern on a bent stalk like a flower that has not opened, 7 tall; the glass is a piece of its own.
	["toon/lantern"] = function(make)
		local Shape = make.Shape
		local stalk = Shape.tube(
			{ { 0, 0, 0 }, { -0.5, 3.2, 0 }, { 0.2, 6.4, 0 }, { 1.4, 6.9, 0 }, { 1.7, 6.1, 0 } },
			function(t)
				return 0.36 - 0.16 * t
			end,
			{ sides = 6, smooth = 2, colour = 0x3FBF62 }
		)
		stalk:Add(
			Shape.slab({ { 0, 0 }, { 0.9, 0.5 }, { 2, 0.2 }, { 1, -0.3 } }, 0.22, { colour = 0x57D66B })
				:Turn(0, 0, 24),
			-0.3,
			2,
			0
		)
		stalk:Add(
			Shape.lathe(
				{ { 0, 0.5 }, { 0.5, 0.3 }, { 0.95, -0.35 }, { 0, -0.1 } },
				{ sides = 8, colour = 0xFF7FC0 }
			),
			1.7,
			5.95,
			0
		)
		local pieces = dress(make, stalk, 3.4, 0.11)
		return pieces
	end,
	["toon/lantern_light"] = function(make)
		return { make.Craft.piece(bulb(make), "Neon") }
	end,
	["toon/lantern_glass"] = function(make)
		return { make.Craft.piece(bulb(make), "SmoothPlastic") }
	end,

	-- ─── What comes when the family grows (World/Growth.luau) ──────────
	-- A string of flags, 17 wide, hung between the posts of the gate and beyond.
	["toon/bunting"] = function(make)
		local Shape = make.Shape
		local rope = {}
		for i = 0, 8 do
			local t = i / 8
			rope[i + 1] = { -8.5 + 17 * t, -2.2 * 4 * t * (1 - t), 0 }
		end
		local flags = Shape.tube(rope, 0.12, { sides = 4, colour = WHITE })
		for i = 1, 8 do
			local a, b = rope[i], rope[i + 1]
			flags:Add(
				Shape.slab({ { -0.8, 0 }, { 0.8, 0 }, { 0, -1.8 } }, 0.16, {
					colour = ({ RED, GOLD, 0x5CC6FF, 0x62D96B, 0xFF7FC0 })[i % 5 + 1],
				}):Turn(0, 0, math.deg(math.atan2(b[2] - a[2], b[1] - a[1]))),
				(a[1] + b[1]) / 2,
				(a[2] + b[2]) / 2,
				0
			)
		end
		return dress(make, flags, 4, 0.09)
	end,

	-- A tree with a house in it: 17 tall, a door towards +z, and somebody at the window.
	["toon/treehouse"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local tree = Shape.tube(
				{ { 0, 0, 0 }, { 0.5, 4, 0 }, { -0.4, 9, 0 }, { 0.3, 13, 0 } },
				function(t)
					return 1.9 - 0.8 * t
				end,
				{ sides = 8, smooth = 1, colour = 0x9A5E38 }
			)
			tree:Add(
				Shape.bunch(
					{ { 0, 14.6, -0.8, 4.6 }, { -3.6, 12.4, -1, 3.2 }, { 3.6, 12.8, -1.2, 3.4 } },
					{ detail = 2, colour = 0x4CC75E }
				)
			)
			-- The house sits a little crooked, as it should.
			local house = Shape.box(Vector3.new(5.6, 4, 4.4), { round = 0.3, colour = 0xFFD98A })
			house:Add(Shape.slab({ { -3.7, 0 }, { 3.7, 0 }, { 0, 2.9 } }, 5.4, { colour = RED }), 0, 1.9, 0)
			house:Add(
				Shape.box(Vector3.new(1.7, 2.6, 0.3), { round = 0.12, colour = 0x5CC6FF }),
				-1.3,
				-0.6,
				2.25
			)
			house:Add(Shape.slab(Shape.Outline.circle(0.95, 12), 0.3, { colour = WHITE }), 1.35, 0.1, 2.25)
			tree:Add(house:Turn(0, 0, 4), 0.2, 7.4, 1.6)
			tree:Add(
				Shape.box(Vector3.new(7.4, 0.5, 6.6), { round = 0.15, colour = 0xB9703F }),
				0.1,
				5.2,
				1.9
			)
			for i = 0, 5 do
				tree:Add(
					Shape.box(Vector3.new(1.9, 0.26, 0.34), { colour = 0xB9703F }):Minor(),
					-1.4,
					0.6 + i * 0.85,
					4.9 - 0.02 * i
				)
			end
			for _, side in { -1, 1 } do
				tree:Add(
					Shape.tube(
						{ { -1.4 + side * 0.9, 0, 5 }, { -1.4 + side * 0.9, 5.4, 4.8 } },
						0.16,
						{ sides = 5, colour = 0x9A5E38 }
					)
				)
			end
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(
					Ink.eye(Shape, 0.56, { points = 7, look = { -0.4, -0.5 } }),
					1.6 + side * 0.36,
					7.6,
					4.05
				)
			end
			local pieces = dress(make, tree, 9, 0.2)
			pieces[1].shape:Add(face)
			return pieces
		end,
	},

	-- A rainbow around the gate for whoever has all nine: 35 wide, 17 high, 13 to its inner edge; Growth makes it larger.
	["toon/rainbow"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- One arch with five bands, a little rounded: smooth where one looks, and nothing between the bands.
			local bow, steps = Shape.new(), 24
			local owner = bow:Part("box")
			local bands = { RED, GOLD, 0x62D96B, 0x5CC6FF, 0xB78BFF }
			local rows = {}
			for k = 0, steps do
				local a = math.pi * k / steps
				local row = {}
				for i = 0, #bands do
					local r, deep = 17.6 - i * 0.9, 0.85 - 0.05 * (i - 2.5) ^ 2
					row[i] = bow:Vertex(math.cos(a) * r, math.sin(a) * r, deep)
					row[-1 - i] = bow:Vertex(math.cos(a) * r, math.sin(a) * r, -deep)
				end
				rows[k] = row
			end
			for k = 1, steps do
				local a, b = rows[k - 1], rows[k]
				for i, colour in bands do
					bow:Quad(a[i - 1], b[i - 1], b[i], a[i], colour, 0.5, owner)
					bow:Quad(a[-1 - i], b[-1 - i], b[-i], a[-i], colour, 0.5, owner)
				end
				bow:Quad(a[-1], b[-1], b[0], a[0], bands[1], 0.5, owner)
				bow:Quad(a[5], b[5], b[-6], a[-6], bands[5], 0.5, owner)
			end
			for _, side in { -1, 1 } do
				bow:Add(
					Shape.bunch(
						{ { 0, 1, 0.1, 2 }, { -2, 0.6, 0.8, 1.5 }, { 2, 0.7, 0.6, 1.6 } },
						{ detail = 2, colour = WHITE }
					),
					side * 15.3,
					0,
					0
				)
			end
			return dress(make, bow, 9, 0.18, { shade = 0.1 })
		end,
	},

	-- A small pet of gold on a post, for whoever has every line: 9 tall.
	["toon/monument"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local stone = Shape.lathe({
				{ 0, 3.4 },
				{ 2.3, 3.4 },
				{ 2.5, 3 },
				{ 1.9, 2.7 },
				{ 2.1, 0.8 },
				{ 2.9, 0.5 },
				{ 2.9, 0 },
				{ 0, 0 },
			}, {
				sides = 10,
				colour = WHITE,
			})
			local cat = Shape.ball(Vector3.new(2.9, 2.8, 2.5), 2, 2.2):Paint(GOLD):Move(0, 1.3, 0)
			cat:Add(Shape.ball(Vector3.new(2.9, 2.4, 2.4), 3, 2.3):Paint(GOLD), 0, 3.3, 0.3)
			for _, side in { -1, 1 } do
				cat:Add(
					Shape.slab({ { -0.6, 0 }, { 0.6, 0 }, { 0.2 * side, 1.2 } }, 0.5, { colour = 0xFFB52E })
						:Turn(0, 0, -side * 14),
					side * 0.95,
					4.1,
					0.2
				)
				cat:Add(Shape.ball(Vector3.new(1, 0.8, 1.4), 1):Paint(0xFFE48A), side * 0.8, 0.35, 1)
			end
			-- One paw up: hello.
			cat:Add(
				Shape.tube(
					{ { 1.2, 1.7, 0.5 }, { 2.2, 2.4, 0.8 }, { 2.3, 3.6, 0.9 } },
					0.42,
					{ sides = 6, colour = GOLD }
				)
			)
			stone:Add(cat, 0, 3.3, 0)
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Ink.eye(Shape, 0.72, { points = 7 }), side * 0.66, 6.8, 1.56)
			end
			face:Add(Ink.mouth(Shape, 0.7, 0.6, { points = 6 }), 0, 6.15, 1.56)
			local pieces = dress(make, stone, 6, 0.16)
			pieces[1].shape:Add(face)
			return pieces
		end,
	},
}

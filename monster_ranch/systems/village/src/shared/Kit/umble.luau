--[[
	Umble, small enough for a thought: what a visitor means who would like to ride on his back, or to see another land.
	  village/umble_up       he stands, a cloud at his knees, a house on his back
	  village/umble_<land>   he sleeps in this land
	All about 5 high, origin in the middle of the ground, his face towards +z. The large one: systems/walk, Umble and Head;
	what makes his face there makes it here: amber eyes, two halves of a muzzle, a rosy nose, leaves for ears, a blossom tree on his head.
]]
local FUR, CREAM, GRASS, ROSE, INK, WHITE = 0x35B8A6, 0xFFF0CF, 0x63C945, 0xFF8FA6, 0x1B1B2F, 0xFFFFFF
local AMBER, BARK, BLOSSOM = 0xF09A2E, 0x8A5A3C, 0xFFB7D5
local WALL, ROOF, MIST = 0xFFF0CF, 0xFF6F61, 0xEAF6FF

local kit = {}

-- size = from the middle to its skin (Shape.ball wants the whole width: for a while everything here was half as big as meant, and floated).
local function ball(Shape: any, size: Vector3, detail: number): any
	return Shape.ball(size * 2, detail)
end

-- plain = what gets no line round it: the small things of his face.
local function dress(make: any, shape: any, plain: any): any
	local pieces = make.Craft.toon(shape, { unit = 4, line = 0.09, strokes = 0, shine = false, shade = 0.2 })
	pieces[1].shape:Add(plain:Soft(180):Bare())
	return pieces
end

-- Belly at `up`, with or without open eyes.
local function umble(Shape: any, up: number, awake: boolean): (any, any)
	local all = ball(Shape, Vector3.new(2.15, 1.35, 1.9), 3):Paint(FUR)
	all:Split(function(_, y)
		return -0.55 - y
	end, CREAM)
	all:Split(function(x, y, z)
		return y - 0.62 + 0.16 * math.cos(math.atan2(z, x) * 7)
	end, GRASS)
	-- The head, low in front: crown, muzzle in two halves, chin, ears like leaves, turf and a blossom tree on top.
	local face = Shape.new()
	local head = ball(Shape, Vector3.new(1.2, 0.92, 0.9), 2):Paint(FUR)
	head:Split(function(x, y)
		return y - 0.56 + 0.12 * math.cos(x * 9)
	end, GRASS)
	head:Add(ball(Shape, Vector3.new(0.78, 0.36, 0.5), 1):Paint(CREAM), 0, -0.52, 0.62)
	for side = -1, 1, 2 do
		head:Add(ball(Shape, Vector3.new(0.48, 0.36, 0.46), 2):Paint(CREAM), side * 0.36, -0.28, 0.82)
		face:Add(ball(Shape, Vector3.new(0.16, 0.11, 0.05), 1):Paint(ROSE), side * 0.98, -0.24, 0.6)
		-- An ear: a leaf, rosy inside.
		local ear = ball(Shape, Vector3.new(0.4, 0.8, 0.15), 1):Paint(FUR)
		ear:Add(ball(Shape, Vector3.new(0.27, 0.62, 0.1), 1):Paint(ROSE), 0, -0.02, 0.1)
		head:Add(ear:Turn(0, side * 18, side * (if awake then 24 else 10)), side * 1.36, -0.22, 0.05)
		local x = side * 0.5
		if awake then
			face:Add(ball(Shape, Vector3.new(0.4, 0.42, 0.24), 2):Paint(WHITE), x, 0.2, 0.68)
			face:Add(ball(Shape, Vector3.new(0.29, 0.32, 0.12), 1):Paint(AMBER), x * 0.94, 0.19, 0.86)
			face:Add(ball(Shape, Vector3.new(0.2, 0.23, 0.08), 1):Paint(INK), x * 0.92, 0.19, 0.95)
			face:Add(ball(Shape, Vector3.new(0.085, 0.085, 0.04), 1):Paint(WHITE), x * 0.92 - 0.09, 0.3, 1.03)
		else
			-- Shut: a round lid, and its lashes in an arc.
			face:Add(ball(Shape, Vector3.new(0.4, 0.38, 0.24), 2):Paint(FUR), x, 0.16, 0.7)
			face:Add(
				Shape.tube({ { -0.36, 0.06, -0.08 }, { 0, -0.07, 0.06 }, { 0.36, 0.06, -0.08 } }, function()
					return 0.045
				end, { sides = 4, smooth = 1, colour = INK }),
				x,
				0.06,
				0.92
			)
		end
		head:Add(
			ball(Shape, Vector3.new(0.3, 0.09, 0.12), 1):Paint(GRASS):Turn(0, 0, -side * 8),
			x,
			0.68,
			0.72
		)
	end
	face:Add(ball(Shape, Vector3.new(0.34, 0.19, 0.2), 1):Paint(ROSE), 0, 0.02, 1.16)
	head:Add(
		Shape.lathe({ { 0.07, 0.5 }, { 0.1, 0 }, { 0, 0 } }, { sides = 5, smooth = 1, colour = BARK }),
		0.1,
		0.84,
		0
	)
	head:Add(ball(Shape, Vector3.new(0.42, 0.34, 0.42), 1):Paint(BLOSSOM), 0.1, 1.5, 0)
	all:Add(head, 0, 0.05, 1.8)
	face = Shape.new():Add(face, 0, 0.05 + up, 1.8)
	-- Her home.
	all:Add(Shape.box(Vector3.new(1.0, 0.8, 0.9)):Paint(WALL), 0, 1.6, -0.1)
	all:Add(
		Shape.lathe(
			{ { 0, 0.95 }, { 0.5, 0.45 }, { 0.98, 0 }, { 0, -0.02 } },
			{ sides = 9, smooth = 1, colour = ROOF }
		),
		0,
		2.0,
		-0.1
	)
	local out = Shape.new()
	out:Add(all, 0, up, 0)
	return out, face
end

kit["village/umble_up"] = function(make)
	local Shape = make.Shape
	local all, face = umble(Shape, 2.6, true)
	for _, at in { { -1.1, 0.9 }, { 1.1, 0.9 }, { -1.1, -0.9 }, { 1.1, -0.9 } } do
		all:Add(
			Shape.lathe({ { 0, 1.9 }, { 0.44, 0.3 }, { 0.56, 0 }, { 0, 0 } }, {
				sides = 6,
				smooth = 0,
				colour = FUR,
			}),
			at[1],
			0,
			at[2]
		)
	end
	for index, at in { { -1.7, 0.45, 1.3 } } do
		all:Add(ball(Shape, Vector3.new(1.0 - index * 0.1, 0.42, 0.55), 1):Paint(MIST), at[1], at[2], at[3])
	end
	return dress(make, all, face)
end

-- What stands beside him there: one look, and one knows the land.
local LANDS = {
	toon = {
		ground = 0x8FE055,
		mark = function(Shape: any): any
			local one = Shape.lathe(
				{ { 0.26, 1.4 }, { 0.34, 0 }, { 0, 0 } },
				{ sides = 8, smooth = 1, colour = CREAM }
			)
			one:Add(
				Shape.lathe({ { 0, 0.85 }, { 0.7, 0.6 }, { 1.05, 0 }, { 0, 0.05 } }, {
					sides = 12,
					smooth = 1,
					colour = 0xFF5A5A,
				}),
				0,
				1.3,
				0
			)
			return one
		end,
	},
	plush = {
		ground = 0xFFB3CF,
		mark = function(Shape: any): any
			-- a cushion with a button
			local one = ball(Shape, Vector3.new(1.0, 0.6, 1.0), 2):Paint(0xB48CFF)
			one:Add(ball(Shape, Vector3.new(0.26, 0.12, 0.26), 1):Paint(0xFFD45A), 0, 0.58, 0)
			local out = Shape.new()
			out:Add(one, 0, 0.6, 0)
			return out
		end,
	},
	jelly = {
		ground = 0x4FD8F0,
		mark = function(Shape: any): any
			return Shape.lathe({ { 0, 1.75 }, { 0.6, 1.6 }, { 0.8, 0.9 }, { 1.0, 0.1 }, { 0, 0 } }, {
				sides = 12,
				smooth = 1,
				colour = 0xFF7AC6,
				wave = function(a)
					return 1 + 0.08 * math.cos(a * 6)
				end,
			})
		end,
	},
}

for id, land in LANDS do
	kit["village/umble_" .. id] = function(make)
		local Shape = make.Shape
		local all = Shape.lathe({ { 0, 0.3 }, { 2.9, 0.22 }, { 3.4, 0 }, { 0, -0.05 } }, {
			sides = 12,
			smooth = 1,
			colour = land.ground,
		})
		local he, face = umble(Shape, 1.45, false)
		all:Add(he, -0.3, 0, -0.2)
		all:Add(land.mark(Shape), 2.45, 0.2, 1.3)
		return dress(make, all, Shape.new():Add(face, -0.3, 0, -0.2))
	end
end

return kit

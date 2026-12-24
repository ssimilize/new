--[[
	Umble, small enough for a thought: what a visitor means who would like to ride on his back, or to see another land.
	  village/umble_up       he stands, a cloud at his knees, a house on his back
	  village/umble_<land>   he sleeps in this land
	All about 5 high, origin in the middle of the ground, his face towards +z. The large one: systems/walk, Kit.
]]
local FUR, CREAM, GRASS, ROSE, INK, WHITE = 0x35B8A6, 0xFFF0CF, 0x63C945, 0xFF8FA6, 0x1B1B2F, 0xFFFFFF
local WALL, ROOF, MIST = 0xFFF0CF, 0xFF6F61, 0xEAF6FF

local kit = {}

local function dress(make: any, shape: any): any
	return make.Craft.toon(shape, { unit = 4, line = 0.09, strokes = 0, shine = false, shade = 0.2 })
end

-- Belly at `up`, with or without open eyes.
local function umble(Shape: any, up: number, awake: boolean): any
	local all = Shape.ball(Vector3.new(2.15, 1.35, 1.9), 3):Paint(FUR)
	all:Split(function(_, y)
		return -0.55 - y
	end, CREAM)
	all:Split(function(x, y, z)
		return y - 0.62 + 0.16 * math.cos(math.atan2(z, x) * 7)
	end, GRASS)
	-- The head, low in front, ears that hang.
	local head = Shape.ball(Vector3.new(1.25, 0.95, 0.9), if awake then 2 else 3):Paint(FUR)
	all:Add(head, 0, -0.1, 1.75)
	for side = -1, 1, 2 do
		all:Add(
			Shape.ball(Vector3.new(0.3, 0.72, 0.24), if awake then 1 else 2):Paint(ROSE),
			side * 1.35,
			-0.2,
			1.75
		)
		if awake then
			all:Add(Shape.ball(Vector3.new(0.34, 0.4, 0.14), 2):Paint(WHITE), side * 0.5, 0.14, 2.5)
			all:Add(Shape.ball(Vector3.new(0.19, 0.25, 0.1), 2):Paint(INK), side * 0.46, 0.14, 2.62)
		else
			all:Add(Shape.ball(Vector3.new(0.36, 0.07, 0.1), 1):Paint(INK), side * 0.5, 0.06, 2.55)
		end
	end
	all:Add(Shape.ball(Vector3.new(0.5, 0.26, 0.2), 2):Paint(CREAM), 0, -0.42, 2.52)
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
	return out
end

kit["village/umble_up"] = function(make)
	local Shape = make.Shape
	local all = umble(Shape, 2.6, true)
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
		all:Add(Shape.ball(Vector3.new(1.0 - index * 0.1, 0.42, 0.55), 1):Paint(MIST), at[1], at[2], at[3])
	end
	return dress(make, all)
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
			local one = Shape.ball(Vector3.new(1.0, 0.6, 1.0), 3):Paint(0xB48CFF)
			one:Add(Shape.ball(Vector3.new(0.26, 0.12, 0.26), 2):Paint(0xFFD45A), 0, 0.58, 0)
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
			sides = 18,
			smooth = 1,
			colour = land.ground,
		})
		all:Add(umble(Shape, 1.45, false), -0.3, 0, -0.2)
		all:Add(land.mark(Shape), 2.45, 0.2, 1.3)
		return dress(make, all)
	end
end

return kit

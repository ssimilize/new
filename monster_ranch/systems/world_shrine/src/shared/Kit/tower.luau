-- The tower: a pagoda without end, storeys of 50 studs, and a stair with a thousand small gates that winds around it.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Feast = require(script.Parent.Parent.Feast)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

local LOOK = { unit = 18, line = 0.36, strokes = 0, shine = false, shade = 0.26, ink = Feast.INK }

-- One storey, 50 high, its floor at 0: balcony, walls between red pillars, a roof whose corners rise. Its windows are a thing
-- of their own that stands at the same place.
local function storey(make: any): any
	local Shape = make.Shape
	local wood, light, dark = Shape.new(), Shape.new(), Shape.new()
	-- Walls of paper, a band of lacquer below and above.
	wood:Add(Shape.box(V(37, 24, 37), { colour = Feast.PAPER }), 0, 19, 0)
	wood:Add(Shape.box(V(39, 4, 39), { colour = Feast.LACQUER }), 0, 5, 0)
	wood:Add(Shape.box(V(39, 4, 39), { colour = Feast.LACQUER }), 0, 32, 0)
	for i = 0, 3 do
		local a = i * 90
		wood:Add(
			Shape.tube(
				{ { 0, 1, 0 }, { 0, 36, 0 } },
				2.3,
				{ sides = 7, cap = "flat", colour = Feast.LACQUER }
			),
			cos(math.rad(a + 45)) * 27.4,
			0,
			sin(math.rad(a + 45)) * 27.4
		)
		-- The railing: two rails, posts, golden knobs.
		local rail = Shape.new()
		rail:Add(Shape.box(V(54, 1.1, 1.1), { colour = Feast.LACQUER }), 0, 9, 26)
		rail:Add(Shape.box(V(51, 0.9, 0.9), { colour = Feast.LACQUER }), 0, 6, 26)
		for k = -2, 1 do
			dark:Add(
				Shape.box(V(1.3, 6.6, 1.3), { colour = Feast.WINE }):Move(k * 13 + 0.01, 6, 26):Turn(0, a, 0)
			)
		end
		rail:Add(Shape.ball(3, 1):Paint(Feast.GOLD), -26, 11.6, 26)
		wood:Add(rail:Turn(0, a, 0))
	end
	-- The floor of the balcony, seen from below: beams.
	wood:Add(Shape.box(V(56, 2.4, 56), { colour = Feast.WOOD }), 0, 2.4, 0)
	for k = -2, 2 do
		dark:Add(Shape.box(V(2.2, 1.6, 57), { colour = Feast.WINE }), k * 12, 0.6, 0)
	end
	local roof, rafters =
		Feast.roof(Shape, 80, 17, { lift = 10, tiles = 0, sides = 24, steps = 2, top = 0.42, rafters = 4 })
	wood:Add(roof, 0, 35, 0)
	dark:Add(rafters, 0, 35, 0)
	local pieces = make.Craft.toon(wood, LOOK)
	pieces[1].shape:Add(dark:Calm(0.9):Minor())
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local lamp, cap = Feast.lantern(Shape, 7, { ribs = 2, sides = 8, caps = 6 })
		local x, z = cos(a) * 52, sin(a) * 52
		light:Add(lamp, x, 35.5, z)
		pieces[1].shape:Add(cap:Minor(), x, 35.5, z)
	end
	return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
end

-- What is lit on the four sides of a storey: `window(light, dark, z, turn)` draws one that faces +z.
local function windows(make: any, window: (any, any, number, number) -> ()): any
	local Shape = make.Shape
	local light, dark = Shape.new(), Shape.new()
	for i = 0, 3 do
		local face, lines = Shape.new(), Shape.new()
		window(face, lines, 19.2, i)
		light:Add(face:Turn(0, i * 90, 0))
		dark:Add(lines:Turn(0, i * 90, 0))
	end
	return {
		make.Craft.piece(dark:Calm(0.9), "SmoothPlastic"),
		make.Craft.piece(light, "Neon", { light = true }),
	}
end

-- The shadow of somebody who dances behind the paper; `kind` 1 fox, 2 cat with a fan, 3 raccoon with a bottle.
local function shadow(Shape: any, kind: number, size: number): any
	local out = Shape.new()
	local ink = 0x7A2B2E
	local function disc(x: number, y: number, w: number, h: number)
		out:Add(Feast.disc(Shape, w * size, h * size, ink, 12), x * size, y * size, 0)
	end
	local function flat(points: any)
		for _, p in points do
			p[1], p[2] = p[1] * size, p[2] * size
		end
		out:Add(Feast.leaf(Shape, points, ink))
	end
	disc(0, 0.1, 0.46, 0.62)
	disc(0, 0.56, 0.5, 0.42)
	if kind == 1 then
		flat({ { -0.24, 0.6 }, { -0.06, 0.68 }, { -0.24, 1.08 } })
		flat({ { 0.06, 0.68 }, { 0.24, 0.6 }, { 0.24, 1.08 } })
		flat({ { 0.16, 0.4 }, { 0.5, 0.46 }, { 0.18, 0.62 } })
		flat({ { -0.16, -0.1 }, { -0.74, 0.1 }, { -0.86, 0.52 }, { -0.56, 0.36 }, { -0.14, 0.16 } })
	else
		flat({ { -0.25, 0.62 }, { -0.04, 0.72 }, { -0.22, 0.94 } })
		flat({ { 0.04, 0.72 }, { 0.25, 0.62 }, { 0.22, 0.94 } })
		disc(0.42, 0.5, 0.36, 0.36)
		flat({ { 0.12, 0.12 }, { 0.4, 0.34 }, { 0.34, 0.44 }, { 0.08, 0.26 } })
		flat({
			{ -0.1, -0.14 },
			{ -0.5, -0.02 },
			{ -0.62, 0.3 },
			{ -0.48, 0.34 },
			{ -0.36, 0.1 },
			{ -0.1, 0.04 },
		})
	end
	flat({ { -0.2, -0.24 }, { -0.04, -0.2 }, { -0.12, -0.5 }, { -0.26, -0.48 } })
	flat({ { 0.04, -0.2 }, { 0.2, -0.24 }, { 0.34, -0.44 }, { 0.22, -0.5 } })
	return out
end

return Far.Recipes(
	Skin.matte({
		["shrine/storey"] = { landmark = true, make = storey },
		-- Paper windows with a lattice; behind them somebody dances.
		["shrine/window"] = function(make)
			local Shape = make.Shape
			return windows(make, function(light, dark, z, turn)
				light:Add(Shape.box(V(25, 18, 0.5), { colour = 0xFFB65C }), 0, 19.5, z)
				for i = -2, 2 do
					dark:Add(Shape.box(V(0.6, 18.4, 0.5), { colour = Feast.WINE }), i * 6.2, 19.5, z + 0.35)
				end
				for i = -1, 1 do
					dark:Add(Shape.box(V(25.4, 0.6, 0.5), { colour = Feast.WINE }), 0, 19.5 + i * 9, z + 0.35)
				end
				dark:Add(shadow(Shape, turn % 2 + 1, 13), 1, 17, z + 0.3)
			end)
		end,
		-- Round windows like a full moon, a whole one on every side.
		["shrine/window_moon"] = function(make)
			local Shape = make.Shape
			return windows(make, function(light, dark, z, turn)
				light:Add(Feast.disc(Shape, 22, 22, 0xFFBE6A, 16), 0, 19.5, z + 0.1)
				dark:Add(
					Shape.lathe({ { 11, 0 }, { 12.8, 0 }, { 12.8, 1.4 }, { 11, 1.4 }, { 11, 0 } }, {
						sides = 16,
						open = true,
						colour = Feast.WINE,
					})
						:Outward()
						:Turn(90, 0, 0),
					0,
					19.5,
					z - 0.2
				)
				dark:Add(shadow(Shape, (turn + 1) % 2 + 1, 14), 0, 17, z + 0.4)
			end)
		end,
		-- A twelfth of a turn of the stair, 66 from the middle, up 20 studs towards -x: planks, stringers of lacquer, gates.
		["shrine/stair"] = function(make)
			local Shape = make.Shape
			local stair = Shape.new()
			local R, ARC, RISE = 66, 2 * pi / 12, 20
			local function at(u: number): (number, number, number, number)
				local a = (u - 0.5) * ARC
				return -sin(a) * R, u * RISE, cos(a) * R - R, math.deg(a)
			end
			for i = 0, 7 do
				local x, y, z, turn = at((i + 0.5) / 8)
				stair:Add(
					Shape.box(V(4.9, 0.9, 9.4), { colour = if i % 2 == 0 then Feast.WOOD else 0xB56F49 })
						:Turn(0, -turn, 0),
					x,
					y,
					z
				)
			end
			for side = -1, 1, 2 do
				local points = {}
				for i = 0, 3 do
					local x, y, z, turn = at(i / 3 * 1.02 - 0.01)
					local a = math.rad(turn)
					points[i + 1] = { x - sin(a) * side * 4.8, y - 0.4, z + cos(a) * side * 4.8 }
				end
				stair:Add(
					Shape.tube(points, 0.85, { sides = 4, smooth = 1, cap = "flat", colour = Feast.LACQUER })
				)
			end
			for i = 0, 2 do
				local x, y, z, turn = at((i + 0.5) / 3)
				stair:Add(Feast.arch(Shape, 1.12):Turn(0, 90 - turn, 0), x, y - 0.2, z)
			end
			return make.Craft.toon(stair, {
				unit = 12,
				line = 0.26,
				strokes = 0,
				shine = false,
				shade = 0.28,
				ink = Feast.INK,
			})
		end,
		-- A cherry tree that grows out of the wall: its root at the origin, towards +z, 44 long.
		["shrine/branch"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local tree = Shape.new()
				tree:Add(
					Shape.tube(
						{ { 0, -6, -4 }, { 0, -1, 6 }, { 3, 3, 16 }, { 0, 9, 25 }, { -5, 12, 33 } },
						function(share)
							return 3.4 - 2.3 * share
						end,
						{ sides = 6, smooth = 2, colour = Feast.BARK }
					)
				)
				tree:Add(Shape.tube({ { 2.4, 2.6, 14 }, { 11, 3, 21 }, { 17, 6, 26 } }, function(share)
					return 1.7 - 0.9 * share
				end, { sides = 5, smooth = 1, colour = Feast.BARK }))
				local strewn, fields = Shape.new(), {}
				for i, balls in
					{
						{ { -5, 15, 32, 9.5 }, { 4, 13, 36, 7 }, { -13, 12, 29, 6.8 } },
						{ { 18, 8, 27, 7.5 }, { 25, 7, 23, 5 } },
						{ { -1, 10, 17, 5.5 }, { -7, 8.6, 18, 4.2 } },
					}
				do
					local crown, flowers, field = Feast.crown(Shape, balls, {
						lumps = 1,
						body = 0xFF93C6,
						detail = 3,
						seed = i,
						flowers = ({ 12, 6, 4 })[i],
						flower = 3.9,
					})
					tree:Add(crown)
					strewn:Add(flowers)
					fields[i] = field
				end
				local pieces = make.Craft.toon(tree, {
					unit = 16,
					line = 0.32,
					strokes = 0,
					shine = false,
					shade = 0.34,
					level = 0.02,
					ink = 0x5A2350,
				})
				for _, field in fields do
					Skin.smooth(pieces[1].shape, field, 0.35)
				end
				pieces[1].shape:Add(strewn)
				return pieces
			end,
		},
	}),
	{ { "shrine/branch", 0.02 } },
	{
		["shrine/storey"] = 0.012,
		["shrine/window"] = 0.004,
		["shrine/window_moon"] = 0.004,
		["shrine/stair"] = 0.01,
		["shrine/branch"] = 0.006,
	},
	{
		["shrine/storey"] = 0.03,
		["shrine/stair"] = 0.03,
		["shrine/branch"] = 0.03,
		["shrine/window"] = 0.02,
		["shrine/window_moon"] = 0.03,
	}
)

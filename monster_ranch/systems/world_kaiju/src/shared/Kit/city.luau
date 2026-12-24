-- The tiny city: a tower of flats without end with a railway around it, houses that hold on to their roofs, blocks of streets that
-- float, a tower of rubber that somebody can sneeze over. All of it is toy: round edges, few and large windows, faces.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Bay = require(script.Parent.Parent.Bay)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

-- The same thing on all four sides of something square.
local function around(into: any, make: (number) -> any)
	for i = 0, 3 do
		into:Add(make(i):Turn(0, i * 90, 0))
	end
end

-- An awning in stripes, `w` wide, hangs out from a wall at z.
local function awning(Shape: any, w: number, y: number, z: number, deep: number, colour: any): any
	local cloth = Shape.slab({
		{ 0, 0 },
		{ deep, -deep * 0.55 },
		{ deep, -deep * 0.85 },
		{ 0, -deep * 0.3 },
	}, w, { colour = Bay.CREAM }):Turn(0, -90, 0)
	cloth:Split(function(x)
		return sin(x / w * pi * 7)
	end, colour)
	return cloth:Move(0, y, z)
end

-- ─── The tower ──────────────────────────────────────────────────────────────────────

-- One storey, 50 high, its floor at 0: a ledge, a soft block of flats, a balcony, a cornice. Windows are things of their own.
local function storey(make: any): any
	local Shape = make.Shape
	local house, dark, light = Shape.new(), Shape.new(), Shape.new()
	house:Add(Shape.box(V(53, 4, 53), { round = 1.6, steps = 1, colour = Bay.CORAL }), 0, 2, 0)
	house:Add(Shape.box(V(40, 42, 40), { round = 5, steps = 1, colour = Bay.CREAM }), 0, 25, 0)
	house:Add(Shape.box(V(45, 3.4, 45), { colour = Bay.MINT }), 0, 47.6, 0)
	around(house, function(i)
		local side = Shape.new()
		-- A balcony in the middle, its rail thick and round, an awning over it.
		side:Add(Shape.box(V(22, 1.6, 7), { colour = Bay.CORAL }), 0, 26, 22.5)
		side:Add(
			Shape.tube(
				{ { -10.4, 31, 20.4 }, { -10.4, 31, 25.4 }, { 10.4, 31, 25.4 }, { 10.4, 31, 20.4 } },
				0.62,
				{ sides = 5, colour = Bay.RED }
			)
		)
		side:Add(awning(Shape, 24, 43.6, 20.2, 6.4, if i % 2 == 0 then Bay.RED else 0x24A89E))
		return side
	end)
	around(dark, function()
		local side = Shape.new()
		for k = -2, 2 do -- bars of the rail
			side:Add(Shape.box(V(0.6, 4.4, 0.6), { colour = Bay.CREAM }), k * 4.6, 28.7, 25.4)
		end
		for k = -2, 2 do -- what carries the ledge: one sees it from below
			side:Add(Shape.box(V(2.2, 2.4, 5.4), { colour = Bay.PLUM }), k * 9.6, -0.4, 22.6)
		end
		return side
	end)
	dark:Add(Bay.pane(Shape, 49, 49, 0xD8553C):Turn(90, 0, 0), 0, -0.05, 0)
	local pieces = make.Craft.toon(house, Bay.look(18, 0.36, { shade = 0.24 }))
	pieces[1].shape:Add(dark:Calm(0.9):Minor())
	-- A row of bulbs under the ledge.
	around(light, function()
		local side = Shape.new()
		for k = -2, 2 do
			side:Add(Shape.ball(2.1, 1):Paint(Bay.LAMP), k * 10.4, 1.6, 26.9)
		end
		return side
	end)
	return make.Craft.pieces(pieces, { make.Craft.piece(light:Calm(0.8), "Neon", { light = true }) })
end

-- Who lives there, on all four sides: draw(light, dark, turn) makes one that faces +z.
local function windows(make: any, draw: (any, any, number) -> ()): any
	local Shape = make.Shape
	local light, dark = Shape.new(), Shape.new()
	for i = 0, 3 do
		local lit, lines = Shape.new(), Shape.new()
		draw(lit, lines, i)
		light:Add(lit:Turn(0, i * 90, 0))
		dark:Add(lines:Turn(0, i * 90, 0))
	end
	return {
		make.Craft.piece(dark:Calm(0.9):Plain("ball"), "SmoothPlastic"),
		make.Craft.piece(light, "Neon", { light = true }),
	}
end

-- Somebody at a window who has seen what is coming: a round head, two eyes, an O.
local function neighbour(Shape: any, size: number, colour: any, look: number): any
	local out = Bay.disc(Shape, size * 1.1, size * 1.12, Bay.INK, 12)
	out:Add(Bay.disc(Shape, size, size, colour, 12), 0, 0, 0.05)
	for side = -1, 1, 2 do
		out:Add(Bay.disc(Shape, size * 0.32, size * 0.38, 0xFFFFFF, 10), side * size * 0.2, size * 0.1, 0.1)
		out:Add(
			Bay.disc(Shape, size * 0.15, size * 0.18, Bay.INK, 8),
			side * size * 0.2 + look * size * 0.05,
			size * 0.12,
			0.15
		)
	end
	out:Add(Bay.disc(Shape, size * 0.2, size * 0.26, 0x6E1F33, 8), 0, -size * 0.2, 0.1)
	return out
end

-- ─── Houses ─────────────────────────────────────────────────────────────────────────

-- The face of a house on a wall that faces +z: eyes, an O, cheeks.
local function gaping(Shape: any, size: number, look: { number }?): any
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Bay.eye(Shape, size, look or { 0, 0.5 }), side * size * 0.82, 0, 0)
		out:Add(Bay.disc(Shape, size * 0.52, size * 0.32, 0xFF8E86, 14), side * size * 1.3, -size * 0.84, 0)
	end
	out:Add(Bay.gasp(Shape, size * 0.72, size * 0.86), 0, -size * 1.06, 0)
	return out:Minor()
end

-- Two arms from the walls up to the roof, w apart, from height y to height top, a mitten at each end.
local function arms(
	Shape: any,
	w: number,
	y: number,
	top: number,
	thick: number,
	colour: any,
	fine: number?
): any
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(Shape.tube({
			{ side * w * 0.46, y, 0 },
			{ side * w * 0.72, y + (top - y) * 0.2, thick },
			{ side * w * 0.72, y + (top - y) * 0.7, thick * 2 },
			{ side * w * 0.56, top, thick * 3 },
		}, thick, { sides = if fine then 7 else 5, smooth = fine or 1, cap = "flat", colour = colour }))
		out:Add(
			(
				if fine
					then Shape.lathe(
						{ { 0, -2.2 }, { 1.5, -1.6 }, { 2.05, -0.2 }, { 1.65, 1.3 }, { 0, 2.2 } },
						{ sides = 12, colour = Bay.CREAM }
					)
						:Soft(180)
						:Scale(thick, thick, thick * 0.85)
					else Shape.ball(V(thick * 4, thick * 4.4, thick * 3.4), 1):Paint(Bay.CREAM)
			),
			side * w * 0.53,
			top + thick,
			thick * 3.4
		)
	end
	return out
end

local function roof(Shape: any, w: number, h: number, d: number, colour: any): any
	local out = Shape.slab({
		{ -w * 0.62, 0 },
		{ w * 0.62, 0 },
		{ w * 0.6, h * 0.2 },
		{ w * 0.1, h },
		{ -w * 0.1, h },
		{ -w * 0.6, h * 0.2 },
	}, d * 1.2, { round = 0.5, steps = 1, colour = colour })
	out:Split(function(_, y)
		return h * 0.17 - y
	end, Bay.CREAM)
	return out
end

-- ─── A tower of rubber: floors that one can bend ────────────────────────────────────────
local function floor(colour: number, band: number, top: boolean): any
	return function(make)
		local Shape = make.Shape
		local house = Shape.box(V(25, 16.4, 25), { round = 3.8, steps = 1, colour = colour }):Move(0, 8, 0)
		house:Add(Shape.box(V(27.4, 2.2, 27.4), { colour = band }), 0, 0.6, 0)
		if top then
			house:Add(Shape.box(V(27.4, 2.4, 27.4), { colour = band }), 0, 16.6, 0)
			-- A tank for water as a hat.
			house:Add(
				Shape.lathe(
					{ { 0, 17 }, { 7, 17 }, { 7.4, 25 }, { 8.4, 25.4 }, { 0, 32 } },
					{ sides = 12, colour = Bay.CORAL }
				),
				-3,
				0,
				-3
			)
			house:Add(Shape.tube({ { 8, 17, 6 }, { 8, 33, 6 } }, 0.6, { sides = 5, colour = Bay.CREAM }))
		end
		local light, dark = Shape.new(), Shape.new()
		if top then
			dark:Add(gaping(Shape, 8.2, { 0.4, 0.2 }), 0, 10.6, 13.2)
			dark:Add(gaping(Shape, 8.2, { -0.4, 0.2 }):Turn(0, 180, 0), 0, 10.6, -13.2)
			light:Add(Shape.ball(3, 2):Paint(0xFF5A3C), 8, 34, 6)
		end
		for i = 0, 3 do
			if not (top and i % 2 == 0) then
				local lit, off = Shape.new(), Shape.new()
				Bay.windows(
					Shape,
					lit,
					off,
					{ across = 3, up = 1, step = 6.8, y = 9, w = 4.2, h = 6.8, z = 13.15, seed = i }
				)
				light:Add(lit:Turn(0, i * 90, 0))
				dark:Add(off:Turn(0, i * 90, 0))
			end
		end
		local pieces = make.Craft.toon(house, Bay.look(16, 0.36))
		pieces[1].shape:Add(dark:Minor())
		return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
	end
end

return Far.Recipes(
	Skin.matte({
		["kaiju/storey"] = { landmark = true, make = storey },
		-- Rows of windows, in some of them somebody who gasps.
		["kaiju/window"] = function(make)
			local Shape = make.Shape
			return windows(make, function(light, dark, turn)
				Bay.windows(
					Shape,
					light,
					dark,
					{ across = 4, up = 1, step = 8.6, y = 13.5, w = 5.4, h = 8.4, z = 20.9, seed = turn }
				)
				Bay.windows(
					Shape,
					light,
					dark,
					{ across = 2, up = 1, step = 27, y = 34, w = 5.4, h = 8.4, z = 20.9, seed = turn + 1 }
				)
				-- The door of the balcony, wide open, and who stands in it.
				light:Add(Bay.pane(Shape, 13, 11.4, Bay.LAMP), 0, 33.4, 20.95)
				dark:Add(
					neighbour(Shape, 7.4, ({ 0xFFB4C6, 0xA8D8F0, 0xFFF4E4, 0xC8E88A })[turn + 1], turn - 1.5),
					0,
					31.6,
					21.4
				)
				dark:Add(
					neighbour(Shape, 4.4, ({ 0xFFF4E4, 0xF5A25A, 0xFFD63E, 0xE0B4F0 })[turn + 1], 1),
					8.6 * 1.5 - 8.6 * turn,
					12.2,
					21.5
				)
			end)
		end,
		-- The tower itself: a face on every side, as wide as the wall.
		["kaiju/window_face"] = function(make)
			local Shape = make.Shape
			return windows(make, function(light, dark, turn)
				for side = -1, 1, 2 do
					dark:Add(Bay.disc(Shape, 15.6, 16.4, Bay.INK, 18), side * 9.4, 34.5, 25.9)
					dark:Add(Bay.disc(Shape, 13.2, 14, 0xFFF9EA, 18), side * 9.4, 34.5, 26) -- as light it burned white
					dark:Add(Bay.disc(Shape, 7, 8, Bay.INK, 14), side * 9.4 + (turn - 1.5) * 1.6, 36, 26.1)
				end
				dark:Add(Bay.disc(Shape, 9.6, 12, 0x6E1F33, 16), 0, 13.6, 21)
				dark:Add(Bay.disc(Shape, 6.2, 4.6, 0xFF7F7A, 12), 0, 10.6, 21.1)
				Bay.windows(
					Shape,
					light,
					dark,
					{ across = 2, up = 1, step = 25, y = 13.5, w = 5.4, h = 8.4, z = 20.9, seed = turn }
				)
			end)
		end,
		-- A twelfth of a turn of the railway, 66 from the middle, up 20 studs towards -x: a beam, two rails, a bracket to the wall.
		["kaiju/rail"] = function(make)
			local Shape = make.Shape
			local rail = Shape.new()
			local R, ARC, RISE = 66, 2 * pi / 12, 20
			local function at(u: number, out: number, up: number): { number }
				local a = (u - 0.5) * ARC
				return { -sin(a) * (R + out), u * RISE + up, cos(a) * (R + out) - R }
			end
			local function line(out: number, up: number): { { number } }
				local points = {}
				for i = 0, 4 do
					points[i + 1] = at(i / 4 * 1.02 - 0.01, out, up)
				end
				return points
			end
			rail:Add(Shape.tube(line(0, -1.4), 1.7, { sides = 6, cap = "flat", colour = Bay.CORAL }))
			for side = -1, 1, 2 do
				rail:Add(
					Shape.tube(line(side * 2.6, 0.9), 0.5, { sides = 4, cap = "flat", colour = Bay.CREAM })
				)
			end
			for i = 0, 5 do
				local u = (i + 0.5) / 6
				local p, a = at(u, 0, 0.1), (u - 0.5) * ARC
				rail:Add(
					Shape.box(V(1.5, 0.8, 7.6), { colour = Bay.PLUM }):Turn(0, -math.deg(a), 0),
					p[1],
					p[2],
					p[3]
				)
			end
			rail:Add(
				Shape.tube({ at(0.5, -1, -1.8), at(0.5, -20, -9), at(0.5, -40, -11) }, { 1.1, 1.3, 1.9 }, {
					sides = 5,
					smooth = 1,
					colour = 0x24A89E,
				})
			)
			return make.Craft.toon(rail, Bay.look(12, 0.28))
		end,
		-- A house alone in the sky, 16 wide, 13 to the roof: it holds on to that with both hands. Feet dangle under it.
		["kaiju/house"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local house =
					Bay.box(Shape, 16, 13.4, 14, { round = 2, wall = Bay.CREAM, band = 0x24A89E, high = 2.2 })
				house:Add(arms(Shape, 16, 5, 13.4, 0.85, 0x24A89E, 2))
				for side = -1, 1, 2 do
					house:Add(
						Shape.tube(
							{ { side * 3.6, 0.4, 1 }, { side * 4, -3.4, 1.6 }, { side * 4.2, -5.2, 2.4 } },
							0.85,
							{ sides = 5, cap = "flat", colour = 0x24A89E }
						)
					)
					house:Add(Shape.ball(V(3.4, 2.4, 4.8), 3):Paint(Bay.RED), side * 4.3, -6, 3.4)
				end
				local light, dark = Shape.new(), gaping(Shape, 5, { 0.2, 0.6 }):Move(0, 8.8, 7.35)
				for side = -1, 1, 2 do
					local lit, off = Shape.new(), Shape.new()
					Bay.windows(
						Shape,
						lit,
						off,
						{ across = 2, up = 1, step = 6, y = 7.4, w = 3.2, h = 4.4, z = 8.35, seed = side + 1 }
					)
					light:Add(lit:Turn(0, side * 90, 0))
					dark:Add(off:Turn(0, side * 90, 0))
				end
				local pieces = make.Craft.toon(house, Bay.look(11, 0.26))
				pieces[1].shape:Add(dark:Minor())
				return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
			end,
		},
		-- Its roof, held at its foot; it flies off and comes back.
		["kaiju/roof"] = function(make)
			local Shape = make.Shape
			local top = roof(Shape, 16, 9, 14, Bay.RED)
			top:Add(Shape.box(V(3.2, 7, 3.2), { colour = Bay.CORAL }), 4, 8, -1)
			top:Add(Shape.box(V(4.2, 1.4, 4.2), { colour = Bay.CREAM }), 4, 11.6, -1)
			local pieces = make.Craft.toon(top, Bay.look(11, 0.26))
			-- One sees it from below more often than from above: bare cardboard, and which side is up.
			local under = pieces[1].shape
			under:Add(Bay.pane(Shape, 18.4, 15.2, Bay.BOARD):Turn(90, 0, 0), 0, -0.55, 0)
			under:Add(Bay.arrows(Shape, 7):Turn(90, 0, 0), -4, -0.65, 0)
			under:Add(Bay.tape(Shape, 9, 2.4, 24):Turn(90, 0, 0), 5, -0.65, 2)
			return pieces
		end,
		["kaiju/floor"] = floor(0xFFE0A8, Bay.CORAL, false),
		["kaiju/floor_top"] = floor(0xFFE0A8, Bay.CORAL, true),
		-- A block of streets that floats, 52 across: three houses that hold on, a lamp, a crossing; under the street its cake of
		-- layers, pipes, and the end of a tunnel out of which a train looks.
		["kaiju/block"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local rng = 0
				local ground = Shape.new()
				local function layer(
					size: number,
					top: number,
					high: number,
					colour: any,
					turn: number,
					plain: boolean?
				)
					rng += 1
					ground:Add(
						Shape.box(V(size, high, size * 0.86), {
							round = if plain then nil else high * 0.34,
							steps = 1,
							colour = colour,
						}):Turn(0, turn, 0),
						1.2 * sin(rng * 2.4),
						top - high / 2,
						1.2 * cos(rng * 2.4)
					)
				end
				layer(52, 0, 3.4, Bay.CREAM, 0)
				layer(47, -3, 5.4, Bay.ROAD, 3)
				layer(41, -8, 6.4, Bay.CORAL, -4)
				layer(31, -14, 6.6, Bay.PLUM, 5, true)
				layer(18, -20, 6, Bay.PIPE, -6, true)
				-- Pipes that hang out of it.
				for i, p in
					{
						{ { -14, -16, 8 }, { -15, -25, 9 }, { -8, -28, 10 }, { -7, -34, 10 } },
						{ { 10, -18, -8 }, { 11, -29, -8 }, { 17, -31, -8 } },
						{ { 4, -24, 5 }, { 4, -31, 6 }, { 8, -36, 7 } },
					}
				do
					ground:Add(Shape.tube(p, 1.25, {
						sides = 6,
						smooth = 1,
						cap = "flat",
						colour = if i == 2 then Bay.GOLD else 0x24A89E,
					}))
				end
				-- The mouth of the tunnel, and who looks out of it.
				ground:Add(
					Shape.lathe(
						{ { 5.2, 0 }, { 6.6, 0 }, { 6.6, 5 }, { 5.2, 5 }, { 5.2, 0 } },
						{ sides = 14, open = true, colour = Bay.CREAM }
					)
						:Outward()
						:Turn(90, 0, 0),
					9,
					-10.6,
					17
				)
				ground:Add(Shape.box(V(8, 7, 8), { colour = Bay.RED }), 9, -10.8, 19)
				local light, dark = Shape.new(), Shape.new()
				local HOUSES = {
					{ -13, 6, 14, 24, 13, 0xFFC7A0, Bay.RED, 10 },
					{ 6, -9, 16, 34, 15, 0xBFE8E0, Bay.CORAL, -8 },
					{ 17, 8, 11, 15, 11, Bay.CREAM, 0x24A89E, -16 },
				}
				for i, h in HOUSES do
					local home = Bay.box(Shape, h[3], h[4], h[5], { round = 1.8, wall = h[6] })
					if i == 2 then
						home:Add(Shape.box(V(h[3] + 2, 2, h[5] + 2), { colour = h[7] }), 0, h[4], 0)
						home:Add(
							Shape.lathe(
								{ { 0, 1 }, { 4, 1 }, { 4.2, 6 }, { 0, 9.6 } },
								{ sides = 9, colour = h[7] }
							),
							0,
							h[4],
							0
						)
					else
						home:Add(
							roof(Shape, h[3], h[3] * 0.56, h[5], h[7]),
							0,
							h[4] + (if i == 1 then 1.6 else 1),
							0
						)
						home:Add(arms(Shape, h[3], h[4] * 0.5, h[4], h[3] * 0.05, h[7]))
					end
					local lit = Shape.new()
					local off = gaping(Shape, h[3] * 0.29, { if h[1] > 0 then -0.4 else 0.4, 0.6 }):Move(
						0,
						h[4] * 0.74,
						h[5] / 2 + 0.35
					)
					if h[4] > 20 then
						Bay.windows(Shape, lit, off, {
							across = 2,
							up = 2,
							step = h[3] * 0.42,
							rise = 5.4,
							y = 4,
							w = 2.9,
							h = 3.8,
							z = h[5] / 2 + 0.3,
							seed = i,
						}, function(_, row)
							return h[4] < 30 and row == 2
						end)
					end
					for side = -1, 1, 2 do
						local a, b = Shape.new(), Shape.new()
						Bay.windows(Shape, a, b, {
							across = 2,
							up = if h[4] > 20 then 2 else 1,
							step = h[5] * 0.42,
							rise = 8,
							y = h[4] * 0.36,
							w = 2.9,
							h = 4.4,
							z = h[3] / 2 + 0.3,
							seed = i + side,
						})
						lit:Add(a:Turn(0, side * 90, 0))
						off:Add(b:Turn(0, side * 90, 0))
					end
					ground:Add(home:Turn(0, h[8], 0), h[1], 0, h[2])
					light:Add(lit:Turn(0, h[8], 0), h[1], 0, h[2])
					dark:Add(off:Turn(0, h[8], 0), h[1], 0, h[2])
				end
				ground:Add(
					Shape.tube(
						{ { -2, 0, 17 }, { -2, 9, 17 }, { 1, 10.4, 17 } },
						0.5,
						{ sides = 5, smooth = 1, colour = Bay.PIPE }
					)
				)
				for i = -2, 2 do -- the crossing
					dark:Add(Bay.pane(Shape, 1.7, 7, 0xFFFFFF):Turn(-90, 0, 0), i * 3 + 1, 0.12, 15)
				end
				for side = -1, 1, 2 do
					light:Add(Bay.disc(Shape, 1.9, 1.9, 0xFFF0B4, 9), 9 + side * 2.2, -12.6, 23.15)
					dark:Add(Bay.eye(Shape, 2.6, { 0, 0.4 }), 9 + side * 1.6, -9.6, 23.1)
				end
				light:Add(Shape.ball(3, 2):Paint(Bay.LAMP), 1.6, 9.2, 17)
				-- Lamps under it, or its belly is dark.
				for i, p in { { -7, -35, 10 }, { 8.4, -37, 7 }, { 17.6, -31, -8 } } do
					light:Add(
						Shape.ball(if i == 1 then 3.4 else 2.8, 2)
							:Paint(if i == 3 then 0xFF6A3C else Bay.LAMP),
						p[1],
						p[2],
						p[3]
					)
				end
				local pieces = make.Craft.toon(ground, Bay.look(17, 0.34))
				pieces[1].shape:Add(dark:Minor())
				return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
			end,
		},
	}),
	{ { "kaiju/house", 0.02 }, "kaiju/roof", "kaiju/floor", "kaiju/floor_top", { "kaiju/block", 0.02 } },
	{
		["kaiju/storey"] = 0.01,
		["kaiju/window"] = 0.004,
		["kaiju/window_face"] = 0.004,
		["kaiju/rail"] = 0.01,
		["kaiju/block"] = 0.008,
		["kaiju/house"] = 0.004,
		["kaiju/floor_top"] = 0.004,
	},
	{ ["kaiju/storey"] = 0.03, ["kaiju/rail"] = 0.03, ["kaiju/block"] = 0.03, ["kaiju/house"] = 0.02 }
)

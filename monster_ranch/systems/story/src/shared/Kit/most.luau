--[[
	Baron Most and what he came with. A very small man, a very large vacuum: 6 studs of him sit on 40 studs of it.

	  toon/most          his body: coat, short legs, sits; origin = the seat, front +z
	  toon/most_head     head, moustache and the funnel he wears as a hat; origin = the neck
	  toon/most_arm      one arm with a white glove, along -y; origin = the shoulder
	  toon/most_vacuum   Schluck: a barrel on wheels with two lamps that are eyes; origin = the ground under the middle, front +z
	  toon/most_bag      his cloth bag, empty size; it is scaled as it fills. Origin = the pipe it sits on, grows upwards
	  toon/most_nozzle   the mouth of the hose, 13 wide; origin = where the hose ends, opens to +z
	  toon/most_ring     one ring of the hose, along z
	  toon/most_drop     a drop of Big, gold: only where Big itself draws no light (Minute/Thing)
	  toon/most_tear     a kitten's tear, 2 high, point up; origin = its middle
	  toon/most_wave     what a hill pushes before her when she wades: a breaker in the shape of a bow, 60 wide, she walks to -z;
	                     origin = the water under her breast
]]
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local PLUM, MUSTARD, CREAM, SKIN = 0x7A3FD0, 0xFFC52E, 0xFFF6E0, 0xFFC19A
local BRASS, STEEL, TEAL, RED, NIGHT = 0xFFB02E, 0xCFE4F5, 0x18B7B0, 0xFF4F5E, 0x33204A

local function dress(make: any, shape: any, unit: number, line: number, shade: number?): any
	return make.Craft.toon(
		shape,
		{ unit = unit, line = line, strokes = 0, shine = false, shade = shade or 0.24 }
	)
end

-- The face looks for the skin of the bare head. Around the drawn one lies the shell of the ink line, turned inside out, and an eye
-- set on that looks to the side.
local function faced(make: any, head: any, unit: number, line: number, options: any): any
	local bare = head:Clone()
	local pieces = dress(make, head, unit, line)
	local shape = pieces[1].shape
	shape.Front = function(_, x: number, y: number)
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, options)
	shape.Front = nil
	return pieces
end

return {
	["toon/most"] = function(make)
		local Shape = make.Shape
		-- A pear in a coat; the coat falls over what he sits on.
		local man = Shape.lathe({
			{ 0, 3.3 },
			{ 0.62, 3.1 },
			{ 0.95, 2.4 },
			{ 1.65, 1.1 },
			{ 1.95, 0.1 },
			{ 1.7, -0.5 },
			{ 0, -0.6 },
		}, {
			sides = 13,
			smooth = 1,
			colour = PLUM,
		}):Scale(1, 1, 0.92)
		man:Split(function(x, y, z)
			return if z > 0.2 then 0.62 - math.abs(x) - 0.12 * (3.2 - y) else -1
		end, CREAM)
		man:Split(function(_, y)
			return if y < 0.05 then 0.4 else -1
		end, MUSTARD)
		for i = 0, 2 do
			local y = 0.7 + i * 0.75
			local z = man:Front(0, y)
			man:Add(Shape.ball(Vector3.new(0.34, 0.34, 0.2), 2):Paint(MUSTARD), 0, y, z)
		end
		-- A collar far too large for him.
		man:Add(
			Shape.lathe({ { 0.6, 0 }, { 1.45, 0.75 }, { 1.62, 0.62 }, { 0.8, -0.35 }, { 0.6, 0 } }, {
				sides = 12,
				smooth = 1,
				colour = CREAM,
				wave = function(a)
					return 1 + 0.1 * math.sin(a * 7)
				end,
			}),
			0,
			2.75,
			-0.05
		)
		for _, side in { -1, 1 } do
			local leg = Shape.tube(
				{ { 0, 0, 0 }, { side * 0.15, -0.1, 1.5 }, { side * 0.25, -1.3, 2 } },
				0.42,
				{
					sides = 6,
					smooth = 1,
					colour = MUSTARD,
				}
			)
			leg:Split(function(_, y, z)
				return math.sin((z - y) * 5)
			end, PLUM)
			leg:Add(Shape.ball(Vector3.new(0.95, 0.75, 1.7), 2, 2.3):Paint(NIGHT), side * 0.3, -1.5, 2.45)
			man:Add(leg, side * 0.85, 0.15, 0.6)
		end
		return dress(make, man, 3.6, 0.09)
	end,

	["toon/most_head"] = function(make)
		local Shape = make.Shape
		local head = Shape.ball(Vector3.new(2.5, 2.35, 2.35), 3):Paint(SKIN):Move(0, 1.15, 0)
		for _, side in { -1, 1 } do
			head:Add(Shape.ball(Vector3.new(0.5, 0.75, 0.4), 1):Paint(0xFFAE8A), side * 1.24, 1.1, -0.1)
			-- Two tufts over the ears, that is all the hair he has.
			head:Add(
				Shape.puff(
					{ { 0, 0, 0, 0.42 }, { side * 0.3, 0.24, -0.1, 0.3 }, { side * 0.2, -0.26, -0.1, 0.28 } },
					{ detail = 1 }
				):Paint(NIGHT),
				side * 1.12,
				1.6,
				-0.25
			)
		end
		-- The moustache: twice as wide as he is, with two proud curls. It bobs when he laughs.
		for _, side in { -1, 1 } do
			head:Add(Shape.tube({
				{ side * 0.05, 0.62, 1.42 },
				{ side * 0.8, 0.42, 1.5 },
				{ side * 1.7, 0.5, 1.25 },
				{ side * 2.45, 1.05, 1 },
				{ side * 2.35, 1.6, 0.98 },
				{ side * 1.95, 1.45, 1.02 },
			}, function(share)
				return 0.1
					+ 0.36
						* math.sin(math.min(1, share * 1.5 + 0.12) * math.pi * 0.62)
						* (1 - share * 0.72)
			end, { sides = 6, smooth = 1, cap = "round", colour = NIGHT }))
		end
		head:Add(Shape.ball(Vector3.new(0.86, 0.74, 0.9), 2):Paint(0xFF7E6B), 0, 1.02, 1.3)
		-- The hat is a funnel, upside down, dented, with a band.
		local hat = Shape.lathe({
			{ 0.2, 3.9 },
			{ 0.34, 3.7 },
			{ 0.3, 2.2 },
			{ 0.55, 1.65 },
			{ 1.5, 0.25 },
			{ 1.72, 0.05 },
			{ 1.6, -0.08 },
			{ 0, -0.05 },
		}, {
			sides = 12,
			smooth = 1,
			colour = BRASS,
		})
		hat:Split(function(_, y)
			return 0.24 - math.abs(y - 0.72)
		end, RED)
		head:Add(hat:Bend(16, 70):Turn(-6, 0, 9), -0.12, 1.92, -0.1)
		return faced(make, head, 2.6, 0.085, {
			y = 1.5,
			size = 0.74,
			apart = 0.6,
			sides = 10,
			iris = 0x3BC27A,
			angle = 0.5,
			lid = 0.12,
			brow = 14,
			hair = NIGHT,
			thick = 0.24,
			mouth = false,
			cheeks = 0xFF8F86,
			skin = 0xFFB28C,
		})
	end,

	["toon/most_arm"] = function(make)
		local Shape = make.Shape
		local arm = Shape.tube({ { 0, 0.1, 0 }, { 0.1, -0.9, 0.1 }, { 0, -1.8, 0.35 } }, function(share)
			return 0.46 - share * 0.12
		end, { sides = 9, smooth = 2, colour = PLUM })
		arm:Add(
			Shape.lathe(
				{ { 0.36, 0 }, { 0.62, -0.1 }, { 0.6, -0.4 }, { 0.3, -0.45 } },
				{ sides = 10, smooth = 1, colour = MUSTARD }
			),
			0,
			-1.55,
			0.3
		)
		arm:Add(
			Shape.puff({
				{ 0, 0, 0, 0.5 },
				{ 0.34, -0.3, 0.12, 0.24 },
				{ 0, -0.44, 0.16, 0.25 },
				{ -0.32, -0.32, 0.12, 0.24 },
				{ 0.4, 0.14, 0.3, 0.22 },
			}, {
				detail = 2,
			}):Paint(CREAM),
			0,
			-2.35,
			0.45
		)
		return dress(make, arm, 2, 0.08)
	end,

	["toon/most_vacuum"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- A fat barrel lying on its belly, like a beetle that has eaten; the snout is a bumper.
			local body = Shape.lathe({
				{ 0, 21 },
				{ 6.4, 20.2 },
				{ 9.6, 16.5 },
				{ 11, 9 },
				{ 11.4, 0 },
				{ 10.9, -9 },
				{ 9.2, -16 },
				{ 5.4, -19.6 },
				{ 0, -20.4 },
			}, { sides = 18, smooth = 1, colour = TEAL })
				:Turn(90, 0, 0)
				:Scale(1.08, 0.94, 1)
			body:Split(function(_, _, z)
				return 1.9 - math.abs(z - 7.6)
			end, CREAM)
			body:Split(function(_, _, z)
				return 1.1 - math.abs(z + 11)
			end, MUSTARD)
			body:Split(function(_, y)
				return -5.6 - y
			end, 0x0E7F86)
			body:Add(Shape.tube(
				{
					{ -10.6, -5.4, 12 },
					{ -7.4, -5.8, 19.6 },
					{ 0, -6, 22.6 },
					{ 7.4, -5.8, 19.6 },
					{ 10.6, -5.4, 12 },
				},
				1.35,
				{
					sides = 8,
					smooth = 1,
					cap = "round",
					colour = RED,
				}
			))
			-- Wheels with a star, the front ones small.
			for _, side in { -1, 1 } do
				for _, at in { { -10, 5.6 }, { 11.5, 3.4 } } do
					local r = at[2]
					local wheel = Shape.lathe({
						{ 0, 1.5 },
						{ r * 0.7, 1.5 },
						{ r, 0.8 },
						{ r, -0.8 },
						{ r * 0.7, -1.5 },
						{ 0, -1.5 },
					}, {
						sides = 12,
						smooth = 0,
						colour = NIGHT,
					})
					wheel:Add(
						Shape.slab(Shape.Outline.star(5, r * 0.62, r * 0.32), 0.9, { colour = MUSTARD })
							:Turn(-90, 0, 0),
						0,
						1.4,
						0
					)
					body:Add(
						wheel:Turn(0, 0, -90 * side),
						side * (if r > 5 then 11.2 else 10),
						r - 12.2,
						at[1]
					)
				end
			end
			-- The saddle, much too grand; a lever and a dial that is at its end.
			body:Add(
				Shape.box(
					Vector3.new(7, 2.4, 6.4),
					{ round = 1.1, steps = 1, cells = 2, bulge = 0.3, colour = RED }
				),
				0,
				11.2,
				0.4
			)
			body:Add(
				Shape.box(
					Vector3.new(6.4, 5.4, 1.8),
					{ round = 0.8, steps = 1, cells = 2, bulge = 0.25, colour = RED }
				):Turn(-14, 0, 0),
				0,
				14,
				-3.2
			)
			body:Add(
				Shape.tube(
					{ { 0, 0, 0 }, { 0.4, 2.8, 0.4 }, { 0.2, 5.2, 1 } },
					0.34,
					{ sides = 6, smooth = 1, colour = STEEL }
				),
				4.8,
				9.4,
				4.6
			)
			body:Add(Shape.ball(1.5, 3):Paint(MUSTARD), 5, 14.9, 5.7)
			-- The pipe at the back on which the bag sits, the one at the front where the hose begins.
			body:Add(
				Shape.lathe(
					{ { 2.6, 0 }, { 2.6, 5 }, { 3.5, 5.4 }, { 3.5, 6.8 }, { 2.2, 6.8 }, { 2, 0 } },
					{ sides = 10, colour = BRASS }
				),
				0,
				8.4,
				-12
			)
			body:Add(
				Shape.lathe(
					{ { 3.4, 0 }, { 3.2, 3 }, { 3.9, 3.4 }, { 3.9, 4.8 }, { 2.4, 4.8 }, { 2.2, 0 } },
					{ sides = 10, colour = BRASS }
				):Turn(58, 0, 0),
				0,
				7.6,
				14
			)
			body:Move(0, 12.2, 0)
			-- Two lamps for eyes: it is a good beast that has the wrong master.
			return faced(make, body, 26, 0.36, {
				y = 15.2,
				size = 6.4,
				apart = 0.66,
				sides = 14,
				iris = 0xFFB02E,
				lid = 0.26,
				angle = -0.35,
				mouth = "wave",
				wide = 1.1,
				drop = 1,
				brow = false,
				cheeks = 0x5FE0D2,
				skin = 0x11999A,
			})
		end,
	},

	["toon/most_bag"] = function(make)
		local Shape = make.Shape
		local bag = Shape.lathe({
			{ 2.4, -0.4 },
			{ 3.6, 0.5 },
			{ 3, 1.3 },
			{ 5.4, 3.4 },
			{ 7.3, 7.6 },
			{ 7, 12 },
			{ 4.6, 15.4 },
			{ 2.2, 16.2 },
			{ 1.9, 17 },
			{ 3.2, 18.8 },
			{ 0, 18 },
		}, {
			sides = 18,
			smooth = 1,
			colour = 0xFF7BB0,
			wave = function(a, share)
				return 1 + 0.045 * math.sin(a * 6) * math.sin(share * math.pi)
			end,
		})
		bag:Split(function(x, _, z)
			return math.sin(math.atan2(x, z) * 6)
		end, 0xFFA9CC)
		-- A patch on the seam where it leaks, stitched by somebody who cannot sew.
		local z = bag:Front(1.6, 8)
		local patch = Shape.slab(Shape.Outline.rect(4.4, 4, 0.8), 0.5, { colour = MUSTARD }):Turn(0, 12, 9)
		for i = -1, 1 do
			patch:Add(
				Shape.box(Vector3.new(0.4, 1.3, 0.5), { colour = Ink.INK }):Turn(0, 0, 20 * i),
				i * 1.4,
				2,
				0.4
			)
			patch:Add(
				Shape.box(Vector3.new(0.4, 1.3, 0.5), { colour = Ink.INK }):Turn(0, 0, -20 * i),
				i * 1.4,
				-2,
				0.4
			)
		end
		bag:Add(patch, 1.6, 8, z)
		bag:Add(
			Shape.tube(
				{ { 2.3, 0, 0 }, { 0, 0, 2.3 }, { -2.3, 0, 0 }, { 0, 0, -2.3 } },
				0.42,
				{ sides = 6, smooth = 2, closed = true, colour = MUSTARD }
			),
			0,
			16.4,
			0
		)
		return dress(make, bag, 13, 0.24)
	end,

	["toon/most_nozzle"] = function(make)
		local Shape = make.Shape
		local mouth = Shape.lathe({
			{ 1.7, -1 },
			{ 2, 0 },
			{ 1.9, 2.5 },
			{ 2.7, 5 },
			{ 5, 8 },
			{ 7, 9.6 },
			{ 7.3, 10.6 },
			{ 6.5, 11 },
			{ 5.6, 9.8 },
			{ 2, 6 },
			{ 0, 5 },
		}, {
			sides = 18,
			smooth = 2,
			colour = BRASS,
		})
			:Turn(90, 0, 0)
			:Scale(1.12, 0.8, 1)
		mouth:Paint(NIGHT, function(x, y, z)
			return z < 9.8
				and z > 4.8
				and (x / 1.12) ^ 2 + (y / 0.8) ^ 2 < (1.2 + (z - 4.8) * 1.02) ^ 2 * 0.86
		end)
		mouth:Split(function(_, _, z)
			return 0.6 - math.abs(z - 3)
		end, RED)
		-- Brushes like a row of crooked teeth.
		for i = -3, 3 do
			mouth:Add(
				Shape.lathe(
					{ { 0, -2 }, { 0.42, -1.6 }, { 0.62, 0 }, { 0, 0.3 } },
					{ sides = 6, smooth = 1, colour = CREAM }
				):Turn(0, 0, i * 5),
				i * 1.7,
				4.9 - math.abs(i) * 0.5,
				10.2
			)
		end
		return dress(make, mouth, 11, 0.24)
	end,

	["toon/most_ring"] = function(make)
		local Shape = make.Shape
		local ring = Shape.lathe(
			{ { 1.5, -1.05 }, { 2.05, -0.7 }, { 2.25, 0 }, { 2.05, 0.7 }, { 1.5, 1.05 } },
			{ sides = 12, smooth = 1, colour = 0x5B4B8A, open = true }
		):Turn(90, 0, 0)
		return dress(make, ring, 5, 0.16)
	end,

	["toon/most_drop"] = function(make)
		local Shape = make.Shape
		local drop = Shape.lathe(
			{ { 0, 2.6 }, { 0.3, 1.8 }, { 0.95, 0.6 }, { 1.15, -0.2 }, { 0.8, -0.95 }, { 0, -1.2 } },
			{
				sides = 12,
				smooth = 2,
				colour = 0xFFC21C,
			}
		)
		return { make.Craft.piece(drop:Shade({}), "Neon", { light = true }) }
	end,

	["toon/most_tear"] = function(make)
		local Shape = make.Shape
		local tear = Shape.lathe(
			{ { 0, 1.15 }, { 0.22, 0.62 }, { 0.62, 0.02 }, { 0.72, -0.4 }, { 0.5, -0.76 }, { 0, -0.88 } },
			{ sides = 10, smooth = 2, colour = 0x8FDCFF }
		)
		local shine = Shape.ball(Vector3.new(0.34, 0.5, 0.2), 1):Paint(0xFFFFFF):Move(-0.24, -0.1, -0.6)
		return {
			make.Craft.piece(tear:Shade({}), "SmoothPlastic", { transparency = 0.12, reflectance = 0.12 }),
			make.Craft.piece(shine, "Neon", { light = true }),
		}
	end,

	["toon/most_wave"] = function(make)
		local Shape = make.Shape
		-- Crests along a bow round her breast, high in front, low behind; each a fat drop that leans outwards, with foam on it.
		local water, foam = Shape.new(), Shape.new()
		for i = -5, 5 do
			local a = i / 5 * 2.1
			local much = 1 - 0.6 * math.abs(i / 5) ^ 1.4
			local r = 26 + (if i % 2 == 0 then 1.8 else 0)
			local function crest(size: Vector3, colour: number, out: number, up: number)
				return Shape.ball(size * much, 1)
					:Paint(colour)
					:Soft(180)
					:Turn(-28, 0, 0)
					:Turn(0, -math.deg(a), 0)
					:Move(math.sin(a) * (r + out * much), up, 6 - math.cos(a) * (r + out * much) * 0.92)
			end
			water:Add(crest(Vector3.new(20, 19, 10), 0x2FB9E8, 0, 0.5 + 2.4 * much))
			foam:Add(crest(Vector3.new(16.5, 7, 8.4), 0xF7FEFF, 3.6, 2.4 + 8.2 * much))
		end
		return make.Craft.pieces(
			dress(make, water, 14, 0.45, 0.2),
			{ make.Craft.piece(foam:Shade({}), "SmoothPlastic") }
		)
	end,
}

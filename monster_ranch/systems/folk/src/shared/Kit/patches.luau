--[[
	The belt of the cups and what is sewn on it: a patch for each of the twelve rules (shared/Turns). Round, stitched, one bold picture that is
	known from the other side of a square. Front +z, origin in the middle, one stud from there to the rim.

	  folk/patch_1 .. _12
	  folk/belt        a wide belt with a copper buckle, origin = the middle of the waist, front +z; the patches sit on BELT (client World/Belt)
	  folk/pole, folk/cloth        the banner of a champion (client World/Banner): 21 studs, a bar across at 19.4; the cloth hangs from its origin,
                               white, so that it takes the colour of the champion
  folk/rosette     two tails of ribbon and a frill: behind the patch on the chest of a champion
]]
local INK, CREAM = 0x33204A, 0xFFF6E0
local SUN, ROSE, SKY, LEAF = 0xFFC52E, 0xFF5D8F, 0x5CC8E8, 0x55C04B
local PLUM, COPPER, TEAL = 0x8C6BD8, 0xE07A45, 0x1FA6A0

local kit = {}

local function dress(make: any, shape: any, line: number): any
	return make.Craft.toon(shape, { unit = 2, line = line, strokes = 0, shine = false, shade = 0.16 })
end

local function thread(Shape: any, points: { any }, wide: number, colour: number): any
	return Shape.tube(points, wide, { sides = 4, smooth = 1, cap = "round", colour = colour })
end

local function disc(Shape: any, r: number, colour: number): any
	return Shape.slab(Shape.Outline.circle(r, 9), 0.12, { colour = colour })
end

-- The pictures lie on z = 0.12.
local EMBLEMS: { { ground: number, rim: number, draw: (any, any) -> () } } = {
	{ -- small beats big: the crown is on the small one
		ground = SKY,
		rim = CREAM,
		draw = function(Shape, all)
			all:Add(disc(Shape, 0.4, PLUM), -0.24, -0.22, 0.12)
			all:Add(disc(Shape, 0.21, SUN), 0.36, -0.36, 0.14)
			all:Add(
				Shape.slab({
					{ -0.27, 0 },
					{ 0.27, 0 },
					{ 0.34, 0.36 },
					{ 0.13, 0.17 },
					{ 0, 0.42 },
					{ -0.13, 0.17 },
					{ -0.34, 0.36 },
				}, 0.12, { colour = SUN }),
				0.36,
				-0.08,
				0.14
			)
		end,
	},
	{ -- no horses: a shoe, crossed out
		ground = LEAF,
		rim = SUN,
		draw = function(Shape, all)
			all:Add(thread(Shape, {
				{ -0.34, -0.44, 0.14 },
				{ -0.46, 0.08, 0.14 },
				{ 0, 0.5, 0.14 },
				{ 0.46, 0.08, 0.14 },
				{ 0.34, -0.44, 0.14 },
			}, 0.13, CREAM))
			all:Add(thread(Shape, { { -0.55, 0.5, 0.22 }, { 0.55, -0.5, 0.22 } }, 0.1, ROSE))
		end,
	},
	{ -- powers only as duets: two notes on one beam
		ground = ROSE,
		rim = CREAM,
		draw = function(Shape, all)
			all:Add(thread(Shape, {
				{ -0.24, -0.34, 0.14 },
				{ -0.24, 0.38, 0.14 },
				{ 0.42, 0.52, 0.14 },
				{ 0.42, -0.2, 0.14 },
			}, 0.085, CREAM))
			all:Add(disc(Shape, 0.21, CREAM), -0.4, -0.38, 0.14)
			all:Add(disc(Shape, 0.21, SUN), 0.26, -0.24, 0.14)
		end,
	},
	{ -- whoever is hit stays what it is: a lock
		ground = COPPER,
		rim = CREAM,
		draw = function(Shape, all)
			all:Add(thread(Shape, {
				{ -0.28, 0, 0.14 },
				{ -0.26, 0.4, 0.14 },
				{ 0, 0.58, 0.14 },
				{ 0.26, 0.4, 0.14 },
				{ 0.28, 0, 0.14 },
			}, 0.09, CREAM))
			all:Add(
				Shape.slab(Shape.Outline.rect(0.92, 0.66, 0.14, 1), 0.14, { colour = SUN }),
				0,
				-0.24,
				0.12
			)
			all:Add(disc(Shape, 0.12, INK), 0, -0.22, 0.2)
		end,
	},
	{ -- everybody is jelly: a drop
		ground = CREAM,
		rim = TEAL,
		draw = function(Shape, all)
			all:Add(Shape.slab(Shape.Outline.drop(0.62, 14), 0.16, { colour = TEAL }), 0, -0.02, 0.12)
			all:Add(disc(Shape, 0.12, CREAM), -0.18, -0.12, 0.2)
		end,
	},
	{ -- one monster for all of it: one paw
		ground = PLUM,
		rim = SUN,
		draw = function(Shape, all)
			all:Add(disc(Shape, 0.34, CREAM), 0, -0.24, 0.12)
			for index = -1, 1 do
				all:Add(disc(Shape, 0.17, CREAM), index * 0.4, 0.34 - math.abs(index) * 0.14, 0.12)
			end
		end,
	},
	{ -- hidden until the clash: a question
		ground = INK,
		rim = PLUM,
		draw = function(Shape, all)
			all:Add(thread(Shape, {
				{ -0.32, 0.26, 0.14 },
				{ -0.12, 0.56, 0.14 },
				{ 0.26, 0.48, 0.14 },
				{ 0.28, 0.14, 0.14 },
				{ 0, -0.04, 0.14 },
				{ 0, -0.24, 0.14 },
			}, 0.12, SUN))
			all:Add(disc(Shape, 0.14, SUN), 0, -0.54, 0.12)
		end,
	},
	{ -- the team of the other one: two arrows that change places
		ground = TEAL,
		rim = CREAM,
		draw = function(Shape, all)
			for side = -1, 1, 2 do
				local colour = if side > 0 then SUN else CREAM
				all:Add(
					thread(
						Shape,
						{ { -0.42 * side, 0.24 * side, 0.14 }, { 0.2 * side, 0.24 * side, 0.14 } },
						0.1,
						colour
					)
				)
				all:Add(
					Shape.slab({ { 0, -0.26 }, { 0.36, 0 }, { 0, 0.26 } }, 0.12, { colour = colour })
						:Turn(0, 0, if side > 0 then 0 else 180),
					0.18 * side,
					0.24 * side,
					0.14
				)
			end
		end,
	},
	{ -- a tie counts for both: two of the same
		ground = SUN,
		rim = INK,
		draw = function(Shape, all)
			for side = -1, 1, 2 do
				all:Add(disc(Shape, 0.36, INK), side * 0.36, 0, 0.12)
				all:Add(disc(Shape, 0.25, if side < 0 then ROSE else SKY), side * 0.36, 0, 0.17)
			end
		end,
	},
	{ -- whoever is behind gets a light: a star
		ground = 0x3D5BFF,
		rim = SUN,
		draw = function(Shape, all)
			all:Add(Shape.slab(Shape.Outline.star(5, 0.72, 0.36), 0.18, { colour = SUN }), 0, -0.02, 0.12)
		end,
	},
	{ -- big gets used up: a candle that is nearly down
		ground = CREAM,
		rim = ROSE,
		draw = function(Shape, all)
			all:Add(
				Shape.slab(Shape.Outline.rect(0.62, 0.5, 0.12, 1), 0.14, { colour = PLUM }),
				0,
				-0.3,
				0.12
			)
			all:Add(
				Shape.slab(Shape.Outline.rect(1.1, 0.16, 0.07, 1), 0.14, { colour = TEAL }),
				0,
				-0.58,
				0.14
			)
			all:Add(Shape.slab(Shape.Outline.drop(0.42, 14), 0.14, { colour = COPPER }), 0, 0.32, 0.12)
			all:Add(Shape.slab(Shape.Outline.drop(0.2, 10), 0.12, { colour = SUN }), 0, 0.24, 0.2)
		end,
	},
	{ -- what it was last fights beside it: a head and its pale twin
		ground = LEAF,
		rim = CREAM,
		draw = function(Shape, all)
			for side = -1, 1, 2 do
				local colour, z = if side < 0 then 0xBFEFD8 else ROSE, 0.12 + (side + 1) * 0.04
				local x, y = side * 0.24, side * -0.1
				all:Add(disc(Shape, 0.34, colour), x, y - 0.12, z)
				for ear = -1, 1, 2 do
					all:Add(disc(Shape, 0.15, colour), x + ear * 0.22, y + 0.22, z)
				end
			end
		end,
	},
}

for n, emblem in EMBLEMS do
	kit["folk/patch_" .. n] = function(make)
		local Shape = make.Shape
		-- The rim is a cord that has been sewn around it.
		local all = Shape.slab(Shape.Outline.circle(1, 15), 0.14, { colour = emblem.rim })
		all:Add(Shape.slab(Shape.Outline.circle(0.82, 15), 0.12, { colour = emblem.ground }), 0, 0, 0.05)
		emblem.draw(Shape, all)
		return dress(make, all, 0.055)
	end
end

kit["folk/belt"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe({
		{ 1.0, -0.3 },
		{ 1.12, -0.24 },
		{ 1.12, 0.24 },
		{ 1.0, 0.3 },
	}, { sides = 16, smooth = 0, colour = PLUM })
	all:Scale(1, 1, 0.86)
	all:Add(Shape.box(Vector3.new(0.78, 0.74, 0.16), { round = 0.06, steps = 1, colour = SUN }), 0, 0, -1.0)
	return dress(make, all, 0.05)
end

kit["folk/pole"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe(
		{ { 0, 1 }, { 0.7, 0.8 }, { 1.3, 0 }, { 0, 0 } },
		{ sides = 8, smooth = 1, colour = PLUM }
	)
	all:Add(Shape.tube({ { 0, 0.4, 0 }, { 0, 38.8, 0 } }, 0.42, { sides = 6, smooth = 0, colour = CREAM }))
	all:Add(
		Shape.tube({ { -5, 37.4, 0.6 }, { 5, 37.4, 0.6 } }, 0.34, { sides = 6, smooth = 0, colour = SUN })
	)
	for _, side in { -1, 1 } do
		all:Add(Shape.ball(Vector3.new(1.3, 1.3, 1.3), 1):Paint(SUN), side * 5.2, 37.4, 0.6)
	end
	all:Add(Shape.ball(Vector3.new(2.6, 2.6, 2.6), 1):Paint(SUN), 0, 39.8, 0)
	return dress(make, all, 0.1)
end

kit["folk/cloth"] = function(make)
	local Shape = make.Shape
	local function cut(w: number, h: number, notch: number): { any }
		return { { -w, 0 }, { -w, -h }, { 0, -h + notch }, { w, -h }, { w, 0 } }
	end
	local all = Shape.slab(cut(4.5, 14, 2.8), 0.2, { colour = 0xFFFFFF })
	all:Add(Shape.slab(cut(3.8, 12.6, 2.5), 0.12, { colour = 0xD9D2E4 }), 0, -0.4, 0.13)
	return dress(make, all, 0.1)
end

kit["folk/rosette"] = function(make)
	local Shape = make.Shape
	local all = Shape.slab(Shape.Outline.star(12, 1.3, 1.08), 0.1, { colour = ROSE })
	for side = -1, 1, 2 do
		all:Add(
			Shape.slab(
				{ { -0.3, 0 }, { 0.3, 0 }, { 0.34, -1.7 }, { 0, -1.36 }, { -0.34, -1.7 } },
				0.08,
				{ colour = if side < 0 then ROSE else SUN }
			):Turn(0, 0, side * 15),
			side * 0.36,
			-0.7,
			-0.06
		)
	end
	return dress(make, all, 0.055)
end

return kit

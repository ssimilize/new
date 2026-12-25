--[[
	Wild, recipes: what belongs to those who are not on the ground (client/Perch).

	  wild/drop       a drop, its tip up, 1 high. Nearly white: it takes a colour
	  wild/ink_fish ink_star ink_heart ink_sock ink_smile      what an inklet drips on the street: flat, 2 wide, it lies on y 0, top to -z
	  wild/star       a small soft star that glows, 1 across: the tail of a falling cometkit
	  wild/button     the button on the quilt that holds the string of a balloon, 1 across
	  wild/string     red wool, 1 long, from y 0 up
	  wild/bloom      a flower under a watering drizzlet, 1 high. Nearly white: it takes a colour
	  wild/pocket     a pocket sewn on the quilt, four wide for bodies 1 high; its opening looks up, its front to -z
	  wild/scarf      one length of a knitted scarf, 1 long along z, hanging a little
	  wild/mound      the grass that has grown over somebody as tall as a hill (1 = its height): a hill with a path, and at its front, -z,
	                  where the face lies, the turf hangs over like the hem of a blanket. The form: shared/Perches.turf
]]

-- No Fabric in here: Roblox draws that material almost black (design/engine-facts.md, section 8). Cloth is Snow.
local Perches = require(script.Parent.Parent.Perches)

local TAU = 2 * math.pi
local INK, WET, PAPER = 0x1B1B2F, 0x3A3F7A, 0xFFFFFF

local function picture(draw: (any, any) -> ())
	return function(make)
		local Shape = make.Shape
		local whole = Shape.new()
		draw(Shape, function(outline, thick, colour, x, z, turn)
			local flat = Shape.slab(outline, thick, { round = thick * 0.45, steps = 2, colour = colour })
			whole:Add(flat:Turn(-90, 0, 0):Turn(0, turn or 0, 0):Soft(180), x or 0, thick / 2, z or 0)
		end)
		return { make.Craft.piece(whole, "SmoothPlastic") }
	end
end

-- Eyes that look up out of the ink.
local function eyes(Shape, add, x: number, z: number, apart: number, size: number)
	for side = -1, 1, 2 do
		add(Shape.Outline.circle(size, 12), 0.2, PAPER, x + side * apart, z)
		add(Shape.Outline.circle(size * 0.5, 8), 0.25, INK, x + side * apart + size * 0.2, z - size * 0.2)
	end
end

return {
	["wild/drop"] = function(make)
		local Shape = make.Shape
		local drop = Shape.lathe(
			{ { 0, 1 }, { 0.07, 0.8 }, { 0.2, 0.55 }, { 0.3, 0.3 }, { 0.24, 0.09 }, { 0, 0 } },
			{ sides = 10, smooth = 1, soft = 180, colour = 0xFFFFFF }
		)
		return { make.Craft.piece(drop, "SmoothPlastic") }
	end,

	["wild/ink_fish"] = picture(function(Shape, add)
		local O = Shape.Outline
		local body = {}
		for i = 0, 17 do
			local a = i / 18 * TAU
			table.insert(body, { math.cos(a) * 0.72, math.sin(a) * 0.44 })
		end
		add(body, 0.14, INK, -0.2, 0)
		add(O.smooth({ { 0, 0 }, { 0.55, 0.5 }, { 0.42, 0 }, { 0.55, -0.5 } }, 3), 0.13, INK, 0.38, 0)
		add(O.smooth({ { -0.2, 0 }, { 0.15, 0.32 }, { 0.3, 0 } }, 3), 0.13, INK, -0.2, -0.36)
		add(O.circle(0.15, 12), 0.19, PAPER, -0.56, -0.1)
		add(O.circle(0.07, 8), 0.22, INK, -0.59, -0.1)
		for i = 0, 2 do
			add(O.crescent(0.17, 0.12, 10), 0.18, WET, -0.12 + i * 0.22, 0.02)
		end
	end),
	["wild/ink_star"] = picture(function(Shape, add)
		add(Shape.Outline.star(5, 1, 0.52, 0.55), 0.15, INK)
		eyes(Shape, add, 0, -0.08, 0.2, 0.14)
	end),
	["wild/ink_heart"] = picture(function(Shape, add)
		add(Shape.Outline.heart(1.8, 28), 0.16, INK)
		add(Shape.Outline.circle(0.16, 10), 0.21, PAPER, -0.36, -0.34)
		add(Shape.Outline.circle(0.08, 8), 0.21, PAPER, -0.52, -0.06)
	end),
	["wild/ink_sock"] = picture(function(Shape, add)
		add(
			Shape.Outline.smooth({
				{ -0.3, 0.9 },
				{ 0.28, 0.9 },
				{ 0.26, 0.1 },
				{ 0.85, -0.2 },
				{ 0.85, -0.72 },
				{ 0, -0.75 },
				{ -0.32, -0.4 },
			}, 3),
			0.15,
			INK
		)
		for i = 0, 1 do
			add(
				{ { -0.24, -0.07 }, { 0.22, -0.07 }, { 0.22, 0.07 }, { -0.24, 0.07 } },
				0.2,
				PAPER,
				0,
				-0.62 + i * 0.32
			)
		end
	end),
	["wild/ink_smile"] = picture(function(Shape, add)
		add(Shape.Outline.circle(0.9, 26), 0.14, INK)
		eyes(Shape, add, 0, -0.3, 0.3, 0.17)
		add(Shape.Outline.crescent(0.46, 0.3, 16), 0.19, PAPER, 0, 0.12, 90)
	end),

	["wild/star"] = function(make)
		local Shape = make.Shape
		local star =
			Shape.slab(Shape.Outline.star(5, 0.52, 0.23, 0.4), 0.2, { puff = 0.5, colour = 0xFFE27A })
		return { make.Craft.piece(star:Soft(180), "Neon", { light = true }) }
	end,

	["wild/button"] = function(make)
		local Shape = make.Shape
		local button = Shape.lathe({
			{ 0, 0.16 },
			{ 0.32, 0.14 },
			{ 0.38, 0.24 },
			{ 0.47, 0.22 },
			{ 0.5, 0.1 },
			{ 0.46, 0 },
			{ 0, 0 },
		}, { sides = 20, smooth = 1, soft = 60, colour = 0xFFC93C })
		for i = 0, 3 do
			local a = (i + 0.5) / 4 * TAU
			button:Add(
				Shape.lathe({ { 0, 0.03 }, { 0.07, 0.02 }, { 0.07, 0 } }, { sides = 8, colour = 0x9C5F2C }),
				math.cos(a) * 0.15,
				0.15,
				math.sin(a) * 0.15
			)
		end
		button:Add(
			Shape.tube(
				{ { -0.12, 0.16, 0 }, { -0.09, 0.42, 0 }, { 0.09, 0.42, 0 }, { 0.12, 0.16, 0 } },
				0.045,
				{ sides = 6, smooth = 3, soft = 180, colour = 0xE8455A }
			),
			0,
			0,
			0
		)
		return { make.Craft.piece(button, "SmoothPlastic") }
	end,

	["wild/string"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 12 do
			local a = i / 12
			points[i + 1] = { 0.03 * math.sin(a * TAU) * math.sin(a * math.pi), a, 0 }
		end
		return {
			make.Craft.piece(
				Shape.tube(points, 0.5, { sides = 5, smooth = 1, soft = 180, colour = 0xE8455A }),
				"Snow",
				{ tile = false }
			),
		}
	end,

	["wild/bloom"] = function(make)
		local Shape = make.Shape
		local bloom = Shape.tube(
			{ { 0, 0, 0 }, { 0.05, 0.35, 0.02 }, { 0, 0.7, 0 } },
			0.045,
			{ sides = 6, smooth = 2, soft = 180, colour = 0x4FBF5B }
		)
		for side = -1, 1, 2 do
			bloom:Add(
				Shape.ball(Vector3.new(0.34, 0.05, 0.15), 2):Paint(0x63D26C):Turn(0, 20 * side, 28 * side),
				side * 0.17,
				0.24 + 0.05 * side,
				0
			)
		end
		for i = 0, 5 do
			local a = i / 6 * TAU
			bloom:Add(
				Shape.ball(Vector3.new(0.27, 0.12, 0.21), 2):Paint(0xFFFFFF):Turn(0, -math.deg(a), 18),
				math.cos(a) * 0.2,
				0.77,
				math.sin(a) * 0.2
			)
		end
		bloom:Add(Shape.ball(Vector3.new(0.2, 0.15, 0.2), 2):Paint(0xFFD23F), 0, 0.79, 0)
		return { make.Craft.piece(bloom:Soft(120), "SmoothPlastic") }
	end,

	["wild/pocket"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local WIDE, BACK, FRONT = 4.7, 1.3, 0.62
		local DENIM, PALE, THREAD, SEAM = 0x5B8DEF, 0x86AEFF, 0xFFE9B0, 0x3F6BC9
		-- Behind them the quilt, a padded field that stands up; before them the pocket, full and round, wider at its foot.
		local back = Shape.slab(
			Shape.Outline.rect(WIDE + 0.5, BACK, 0.4, 4),
			0.34,
			{ round = 0.16, steps = 2, colour = 0xFFB3CC }
		)
		local cloth = Shape.new()
		cloth:Add(back:Soft(80), 0, BACK / 2 - 0.12, 0.74)
		local bow = function(u: number): (number, number)
			local a = (u - 0.5) * math.pi
			return math.sin(a) * WIDE / 2, -math.cos(a) ^ 0.55 * 1.3
		end
		local function front(u: number, v: number, out: number): (number, number, number)
			local x, z = bow(u)
			local belly = 1 + 0.1 * math.sin(v * math.pi)
			local y = -0.1 + v * (FRONT + 0.1) - 0.07 * v * math.sin(u * math.pi) -- its rim sags in the middle
			return x * (belly + out), y, 0.6 + z * (belly + out)
		end
		local outside = Shape.sheet(1, 1, {
			cells = { 24, 5 },
			soft = 180,
			colour = DENIM,
			at = function(u, v)
				return front(u, v, 0)
			end,
		})
		local inside = Shape.sheet(1, 1, {
			cells = { 24, 3 },
			soft = 180,
			colour = SEAM,
			at = function(u, v)
				return front(1 - u, v, -0.06)
			end,
		})
		cloth:Add(outside, 0, 0, 0)
		cloth:Add(inside, 0, 0, 0)
		local rim = {}
		for i = 0, 18 do
			local x, y, z = front(i / 18, 1, -0.02)
			rim[i + 1] = { x, y, z }
		end
		cloth:Add(Shape.tube(rim, 0.055, { sides = 6, smooth = 1, soft = 180, colour = PALE }), 0, 0, 0)
		-- Big stitches, as somebody's grandmother makes them.
		for i = 0, 13 do
			for _, v in { 0.8, 0.12 } do
				local x, y, z = front((i + 0.2) / 14, v, 0.03)
				local x2, y2, z2 = front((i + 0.75) / 14, v, 0.03)
				local dx, dz = x2 - x, z2 - z
				cloth:Add(
					Shape.box(Vector3.new(math.sqrt(dx * dx + dz * dz), 0.05, 0.04), { colour = THREAD })
						:Turn(0, math.deg(math.atan2(-dz, dx)), 0),
					(x + x2) / 2,
					(y + y2) / 2,
					(z + z2) / 2
				)
			end
		end
		-- A patch with a heart on its belly.
		local x, y, z = front(0.5, 0.46, 0.05)
		cloth:Add(
			Shape.slab(Shape.Outline.heart(0.42, 16), 0.07, { round = 0.03, colour = 0xFF7F96 })
				:Turn(0, 180, 0),
			x,
			y,
			z
		)
		return Craft.pieces({ Craft.piece(cloth, "Snow", { tile = false }) })
	end,

	-- As large as a hill, one in the whole land.
	["wild/mound"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local GRASS, FRESH, DEEP, EARTH = 0x6BD64B, 0x8DE85F, 0x4DBB45, 0xB07A4B
			-- a = angle, 0 = where its face is; d = 0 on the top, 1 at the rim.
			local function turf(a: number, d: number): (number, number, number)
				local y, shut = Perches.turf(math.cos(a), math.min(1, d))
				local far = d * shut
				local x, z = math.sin(a) * far * Perches.WIDE, -math.cos(a) * far * Perches.LONG
				y += 0.012 * math.sin(5 * a + 1) * d * (1 - d) * 4
				return x, if y < 0.03 then y - 0.012 * d ^ 8 else y, z
			end
			local whole = Shape.sheet(1, 1, {
				cells = { 34, 11 },
				soft = 180,
				colour = GRASS,
				at = function(u, v)
					return turf(u * TAU, 1 - v * 0.999)
				end,
			})
			whole:Paint(function(x, y, z)
				local n = math.noise(x * 7, z * 7, 0.3)
				return if n > 0.22 then FRESH elseif n < -0.25 or y < 0.03 then DEEP else GRASS
			end)
			-- From inside: earth, for whoever looks past its cheek.
			whole:Add(Shape.sheet(1, 1, {
				cells = { 26, 5 },
				soft = 180,
				colour = 0x8A5B3C,
				at = function(u, v)
					local x, y, z = turf(-u * TAU, 1 - v * 0.999)
					return x * 0.985, y - 0.012, z * 0.985
				end,
			}))
			-- The path that somebody has worn, up from behind in a bow.
			local way = {}
			for i = 0, 15 do
				local d = 1 - i / 16 * 0.82
				local x, y, z = turf(math.pi + 1.5 * math.sin(i / 16 * 2.6), d)
				way[i + 1] = { x, y - 0.004, z }
			end
			whole:Add(Shape.tube(way, 0.02, { sides = 4, smooth = 1, soft = 180, colour = 0xE8C48A }))
			-- Its hem: torn turf with a bit of earth.
			for i = 0, 15 do
				local a = i / 16 * TAU
				local x, y, z = turf(a, 0.985)
				local tongue = Shape.ball(Vector3.new(0.22, 0.06 + 0.02 * (i % 3), 0.05), 2)
					:Paint(if i % 2 == 0 then DEEP else GRASS)
				tongue:Split(function(_, py)
					return -0.018 - py
				end, EARTH)
				whole:Add(tongue:Turn(0, -math.deg(a), 0), x, y - 0.01, z)
			end
			-- Bushes, daisies, a mushroom, and a fence somebody has built here, good people.
			for i, at in
				{
					{ 2.2, 0.6, 0.1 },
					{ 2.5, 0.72, 0.07 },
					{ 4.2, 0.55, 0.09 },
					{ 5.0, 0.78, 0.07 },
					{ 1.3, 0.7, 0.08 },
				}
			do
				local x, y, z = turf(at[1], at[2])
				whole:Add(
					Shape.puff({
						{ 0, 0, 0, at[3] * 0.6 },
						{ at[3] * 0.5, -0.01, 0.01, at[3] * 0.42 },
						{ -at[3] * 0.45, -0.012, 0, at[3] * 0.45 },
					}, { colour = if i % 2 == 0 then DEEP else 0x3FA84A, detail = 3 }):Soft(180),
					x,
					y + at[3] * 0.3,
					z
				)
			end
			for i = 1, 20 do
				local a, d = i * 2.39996, 0.25 + 0.68 * ((i * 0.7549) % 1)
				local x, y, z = turf(a, d)
				local colour = ({ 0xFFFFFF, 0xFFD23F, 0xFF7FAA, 0xFFFFFF, 0xB08CFF })[i % 5 + 1]
				whole:Add(
					Shape.slab(Shape.Outline.star(5, 0.026, 0.012), 0.006, { colour = colour })
						:Turn(90, i * 40, 0),
					x,
					y + 0.012,
					z
				)
				whole:Add(Shape.ball(Vector3.new(0.014, 0.012, 0.014), 1):Paint(0xFFB92E), x, y + 0.016, z)
			end
			-- The tree on its head: from afar it says "hill"; when it sneezes it nods.
			do
				local x, y, z = turf(0.5, 0.2)
				whole:Add(
					Shape.tube(
						{ { x, y - 0.02, z }, { x + 0.012, y + 0.07, z }, { x - 0.004, y + 0.14, z } },
						{ 0.02, 0.013, 0.012 },
						{ sides = 6, smooth = 2, soft = 180, colour = 0x9A5B34 }
					)
				)
				whole:Add(
					Shape.puff({
						{ 0, 0, 0, 0.075 },
						{ 0.062, -0.022, 0.01, 0.052 },
						{ -0.06, -0.018, -0.012, 0.055 },
						{ 0.012, -0.02, -0.06, 0.05 },
						{ -0.01, -0.024, 0.058, 0.052 },
						{ 0.01, 0.055, 0.004, 0.05 },
					}, { colour = 0x3FA84A, detail = 5 }):Soft(180),
					x - 0.004,
					y + 0.19,
					z
				)
				for i = 0, 6 do -- apples
					local b = i * 2.4
					whole:Add(
						Shape.ball(Vector3.new(0.022, 0.022, 0.022), 1):Paint(0xFF4D5E),
						x + 0.085 * math.cos(b),
						y + 0.16 + 0.012 * i,
						z + 0.085 * math.sin(b)
					)
				end
			end
			for i = 0, 5 do
				local x, y, z = turf(3.7 + i * 0.13, 0.62)
				whole:Add(
					Shape.box(Vector3.new(0.012, 0.075, 0.008), { colour = 0xFFF4DE })
						:Turn(0, i * 9, (i % 3 - 1) * 7),
					x,
					y + 0.03,
					z
				)
			end
			return { Craft.piece(whole, "SmoothPlastic") }
		end,
	},

	["wild/scarf"] = function(make)
		local Shape = make.Shape
		local N = 14
		local cloth = Shape.sheet(1, 1, {
			cells = { 10, N * 2 },
			soft = 180,
			colour = 0xFFFFFF,
			at = function(u, v)
				-- A flat tube, so that it has a wrong side too; it hangs through between two necks.
				local a = -u * TAU
				local wide = 0.085 * (1 + 0.05 * math.cos(v * N * TAU))
				return -math.cos(a) * wide, math.sin(a) * 0.028 - 0.16 * math.sin(v * math.pi), 0.5 - v
			end,
		})
		cloth:Paint(0xFFF1D6, function(_, _, at)
			return math.floor((at + 0.5) * N) % 4 == 1
		end)
		return { make.Craft.piece(cloth, "Snow", { tile = false }) }
	end,
}

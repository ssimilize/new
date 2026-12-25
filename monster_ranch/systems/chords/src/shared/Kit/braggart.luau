--[[
	  chords/molehill   the stage of the braggart: a heap of fresh earth with a carpet of moss, a little flag, and three pebbles in a row that
	                    applaud. 5 wide, its top is TOP over the origin; front +z
	  chords/sash       a champion's sash round a kitten, much too large for it, with a paper star it has made itself. A neck 1 wide
]]
local EARTH, DARK, MOSS, LIGHT = 0x9A6240, 0x6E4230, 0x7CCB5A, 0xA7E57C
local RED, GOLD, CREAM, POLE, INK = 0xF0476B, 0xFFCF45, 0xFFF4DC, 0xE9B26B, 0x3B2745

local function star(Shape: any, r: number, deep: number): any
	local line = {}
	for n = 0, 9 do
		local a, d = n * math.pi / 5, if n % 2 == 0 then r else r * 0.52
		line[n + 1] = { math.sin(a) * d, math.cos(a) * d }
	end
	return Shape.slab(line, deep, { bevel = deep * 0.3 })
end

return {
	["chords/molehill"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.lathe({
			{ 0, -0.6 },
			{ 2.7, -0.6 },
			{ 2.62, 0 },
			{ 2.2, 0.42 },
			{ 1.62, 0.92 },
			{ 1.22, 1.16 },
			{ 0, 1.22 },
		}, { sides = 22, colour = EARTH })
		shape:Add(
			Shape.lathe(
				{ { 0, 1.1 }, { 1.36, 1.02 }, { 1.4, 1.14 }, { 1.16, 1.3 }, { 0, 1.36 } },
				{ sides = 20, colour = MOSS }
			)
		)
		-- clods that rolled down when it dug
		for n = 0, 10 do
			local a = n * 2.4
			local r = 1.95 + 0.62 * ((n * 7) % 5) / 5
			local size = 0.34 + 0.24 * ((n * 3) % 4) / 4
			local y = math.max(0.1, 1.05 - (r - 1.2) * 0.85)
			shape:Add(
				Shape.ball(Vector3.new(size * 1.2, size * 0.9, size), 1)
					:Paint(if n % 3 == 0 then DARK else EARTH)
					:Turn(n * 40, n * 70, 0),
				math.sin(a) * r,
				y,
				math.cos(a) * r
			)
		end
		for n = 0, 6 do
			local a = n * 0.9 + 0.3
			shape:Add(
				Shape.ball(Vector3.new(0.34, 0.2, 0.34), 1):Paint(LIGHT),
				math.sin(a) * 1.24,
				1.2,
				math.cos(a) * 1.24
			)
		end
		-- the flag it has planted
		shape:Add(Shape.tube({ { -1.05, 0.9, -0.7 }, { -1.12, 2.3, -0.78 }, { -1.06, 3.7, -0.74 } }, 0.07, {
			sides = 6,
			cap = "round",
			colour = POLE,
		}))
		shape:Add(Shape.ball(Vector3.new(0.26, 0.26, 0.26), 2):Paint(GOLD), -1.06, 3.78, -0.74)
		shape:Add(
			Shape.slab({ { 0, 0.5 }, { 0, -0.5 }, { -1.5, 0.04 } }, 0.09, { bevel = 0.03 }):Paint(RED),
			-1.12,
			3.05,
			-0.74
		)
		shape:Add(star(Shape, 0.25, 0.16):Paint(CREAM), -1.55, 3.07, -0.72)
		return Craft.toon(shape, { unit = 5, seed = 11 })
	end,

	["chords/sash"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		-- a wide band from the left shoulder to the right hip: a tube pressed flat
		local ring, sides = {}, 20
		for n = 0, sides do
			local a = n / sides * 2 * math.pi
			ring[n + 1] = { math.sin(a) * 0.62, 0.34 * math.sin(a) - 0.05, math.cos(a) * 0.6 }
		end
		local shape = Shape.tube(ring, 0.1, { sides = 7, smooth = 1, colour = RED })
		local edge = {}
		for n = 0, sides do
			local a = n / sides * 2 * math.pi
			edge[n + 1] = { math.sin(a) * 0.665, 0.34 * math.sin(a) - 0.05, math.cos(a) * 0.645 }
		end
		shape:Add(Shape.tube(edge, 0.065, { sides = 6, smooth = 1, colour = CREAM }))
		-- the star, cut out by itself: one point is longer
		shape:Add(star(Shape, 0.36, 0.12):Paint(GOLD):Turn(0, 0, 9), 0.05, -0.04, 0.74)
		shape:Add(Shape.ball(Vector3.new(0.2, 0.2, 0.08), 2):Paint(INK), 0.05, -0.04, 0.8)
		shape:Add(Shape.ball(Vector3.new(0.14, 0.14, 0.08), 2):Paint(CREAM), 0.05, -0.04, 0.83)
		-- the tails of the knot
		for side = -1, 1, 2 do
			shape:Add(
				Shape.slab(
					{ { -0.09, 0 }, { 0.09, 0 }, { 0.12, -0.5 }, { 0, -0.4 }, { -0.12, -0.5 } },
					0.05,
					{ bevel = 0.015 }
				)
					:Paint(if side > 0 then RED else GOLD)
					:Turn(-14, 0, side * 16),
				0.56 + side * 0.07,
				0.2,
				0.22
			)
		end
		return Craft.toon(shape, { unit = 1.4, seed = 4 })
	end,
}

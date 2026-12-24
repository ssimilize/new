--[[
	Who saves Comic City. The masked comet stands on top, a hundred studs tall and in five parts, so that it moves
	(client/Hero.luau): body with one fist on the hip, head, the arm that points up, and the cape. Its suit has the colours
	a comic is printed in: cyan, pink, yellow. Around it small ones in masks, standing or flying.
	All face +z. comet_body stands on 0; head and cape hang at the neck, the arm at its shoulder.
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Ink = require(script.Parent.Parent.Ink)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local FUR, INNER = 0xFFF2DA, 0xFF9FB4
local SUIT, GLOVE, CAPE, LINING = 0x129FE0, Ink.YELLOW, 0xFF3F8E, 0xC21E78

local function limb(Shape: Any, points: { any }, r: any, colour: any, sides: number?): Any
	return Shape.tube(points, r, { sides = sides or 9, smooth = 2, cap = "flat", colour = colour })
end

-- An ear: a pointed or round pillow with its inside painted on the front.
local function ear(Shape: Any, kind: string, size: number, fur: any): Any
	local outline
	if kind == "cat" then
		outline = Shape.Outline.smooth(
			{ { -0.52, -0.3 }, { 0.52, -0.3 }, { 0.42, 0.35 }, { 0.1, 1 }, { -0.1, 1 }, { -0.42, 0.35 } },
			2
		)
	elseif kind == "bunny" then
		outline = Shape.Outline.smooth({
			{ -0.3, -0.3 },
			{ 0.3, -0.3 },
			{ 0.44, 0.9 },
			{ 0.28, 1.75 },
			{ 0, 1.95 },
			{ -0.28, 1.75 },
			{ -0.44, 0.9 },
		}, 2)
	else
		outline = Shape.Outline.circle(0.55, 12)
	end
	local small = {}
	for i, p in outline do
		outline[i] = { p[1] * size, p[2] * size }
		small[i] = { p[1] * size * 0.6, (p[2] - 0.05) * size * 0.7 }
	end
	local out = Shape.slab(outline, size * 0.1, { puff = size * 0.16, rings = 1, colour = fur })
	out:Add(Ink.poly(Shape, small, INNER, size * 0.24))
	return out
end

-- The heads of the small ones: { fur, suit, cape, mask, ears }.
local KIDS: { [string]: any } = {
	cat = {
		fur = 0xFFB35C,
		suit = 0x7A4BF0,
		cape = Ink.YELLOW,
		mask = 0x2A1F7A,
		ears = "cat",
		mark = Ink.YELLOW,
	},
	bear = {
		fur = 0xC98A5A,
		suit = Ink.RED,
		cape = 0x1BB4FF,
		mask = Ink.RED,
		ears = "bear",
		mark = Ink.PAPER,
	},
	bunny = {
		fur = 0xFFFFFF,
		suit = 0x1FC79A,
		cape = Ink.PINK,
		mask = Ink.PINK,
		ears = "bunny",
		mark = Ink.YELLOW,
	},
}

-- One small hero, 10 high without the ears. pose = "stand" | "fly"
local function kid(kind: string, pose: string): any
	local row = KIDS[kind]
	return function(make: Any)
		local Shape = make.Shape
		local shape, more = Shape.new(), Shape.new()
		local fly = pose == "fly"
		-- Body: a bean in a suit, trunks in the colour of the cape, boots.
		local belly = Shape.ball(Vector3.new(4.4, 4.6, 3.8), 3):Move(0, 3.2, 0)
		belly:Paint(function(_, y)
			return if y < 2.3 then row.cape else row.suit
		end)
		belly:Split(function(_, y)
			return y - 2.3
		end, row.suit, row.cape)
		shape:Add(belly)
		if fly then
			shape:Add(
				limb(Shape, { { -1, 1.8, 0 }, { -1.1, 0, -0.3 }, { -1.2, -1.6, -0.2 } }, 0.85, row.suit, 7)
			)
			shape:Add(limb(Shape, { { 1, 1.8, 0 }, { 1.2, 0.4, 0.8 }, { 1.2, -0.7, 0 } }, 0.85, row.suit, 7))
			shape:Add(Shape.ball(Vector3.new(2, 1.7, 2), 2):Paint(row.cape), -1.2, -1.9, -0.1)
			shape:Add(Shape.ball(Vector3.new(2, 1.7, 2), 2):Paint(row.cape), 1.2, -1, -0.2)
		else
			for side = -1, 1, 2 do
				shape:Add(limb(Shape, { { side * 1, 1.6, 0 }, { side * 1.35, 0.8, 0.1 } }, 0.9, row.suit, 7))
				shape:Add(Shape.ball(Vector3.new(2.1, 1.6, 2.7), 2):Paint(row.cape), side * 1.45, 0.65, 0.35)
			end
		end
		local head = Shape.ball(Vector3.new(7, 5.9, 5.6), 4, 2.25):Paint(row.fur)
		if kind == "bear" or kind == "cat" then
			-- A light muzzle.
			head:Paint(Shape.Colour.light(row.fur, 0.6), function(x, y, _, _, _, nz)
				return nz > 0 and (x / 1.7) ^ 2 + ((y + 1.55) / 1.05) ^ 2 < 1
			end)
		end
		local face = Ink.mask(Shape, head, {
			size = 1.9,
			y = 0.35,
			wide = 1.5,
			colour = row.mask,
			mouth = if pose == "stand" then "smile" else "grin",
			low = 1.35,
			lift = 0.13,
			deep = 2,
			fine = 1.7,
			look = if fly then { 0, 0.6 } else nil,
		})
		local up = 7.7
		more:Add(face, 0, up, 0)
		shape:Add(head, 0, up, 0)
		for side = -1, 1, 2 do
			local one = ear(Shape, row.ears, if row.ears == "bear" then 1.9 else 2.1, row.fur)
			local x = if row.ears == "bunny" then 1.5 else 2.35
			local y = if row.ears == "bear" then 2.3 elseif row.ears == "bunny" then 2.5 else 2.1
			shape:Add(
				one:Turn(-6, 0, -side * (if row.ears == "bunny" then 14 else 24)),
				side * x,
				up + y,
				-0.1
			)
		end
		-- Arms: on the hips, up, or one fist ahead.
		local function arm(side: number, points: { any })
			for _, p in points do
				p[1] *= side
			end
			shape:Add(limb(Shape, points, 0.68, row.suit, 7))
			local tip = points[#points]
			shape:Add(Shape.ball(1.85, 2):Paint(row.cape), tip[1], tip[2], tip[3])
		end
		if pose == "stand" then
			for side = -1, 1, 2 do
				arm(side, { { 1.7, 4.4, 0 }, { 3.5, 3.6, 0.1 }, { 2.4, 2.6, 0.7 } })
			end
		else
			arm(1, { { 1.7, 4.3, 0 }, { 3.7, 5.6, 1 }, { 4.6, 8.6, 1.2 } })
			arm(-1, { { 1.7, 4.4, 0 }, { 3.4, 3.4, 0.1 }, { 2.4, 2.5, 0.7 } })
		end
		Ink.on(belly, Ink.comet(Shape, 1.9, row.mark, row.mark), 0, 3.6, more, 0.08)
		-- The cape: down, or up and away in the wind.
		shape:Add(Ink.sheet(Shape, 5, 3, function(u, v)
			local wide = 1.5 + 2.3 * v
			if fly then
				return u * wide * 0.9 - 0.8 * v,
					5 - 6.6 * v,
					-1.5 - 1.6 * v + math.sin(u * 5 + v * 4) * 0.5 * v
			end
			return u * wide, 5.2 - 4.7 * v, -1.6 - 1.2 * v - math.cos(u * 6) * 0.35 * v
		end, 0.24, Shape.Colour.dark(row.cape, 0.18), row.cape))
		return Ink.make(make, shape, { line = 0.17, more = more, level = -0.45 }) -- little shade: so small, dots look like dirt
	end
end

local SKULL = { { 0, 21, 0, 21 }, { -11, 15, 4, 14 }, { 11, 15, 4, 14 }, { 0, 12, 10, 9 }, { 0, 33, -2, 10 } }

return Far.Recipes({
	["comic/comet_body"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local shape, more = Shape.new(), Shape.new()
			for side = -1, 1, 2 do
				shape:Add(
					limb(
						Shape,
						{ { side * 6, 27, 0 }, { side * 9, 16, 0.6 }, { side * 11.5, 6, 0 } },
						function(t)
							return 7 - 1.3 * t
						end,
						SUIT,
						10
					)
				)
				-- Boot with a turned cuff.
				shape:Add(Shape.ball(Vector3.new(14, 11, 20), 3, 2.4):Paint(GLOVE), side * 12.4, 4.6, 3)
				shape:Add(
					Shape.tube(
						Ink.belt(6.7, 14, 0),
						1.6,
						{ closed = true, smooth = 1, sides = 6, colour = GLOVE }
					),
					side * 10.4,
					11.5,
					0.3
				)
			end
			local chest = Shape.lathe({
				{ 0, 20 },
				{ 9, 21 },
				{ 13.5, 26 },
				{ 12.4, 33 },
				{ 13, 38 },
				{ 17, 46 },
				{ 17.4, 52 },
				{ 13, 58 },
				{ 6, 61 },
				{ 0, 61.5 },
			}, { sides = 20, smooth = 1, colour = SUIT })
			chest:Scale(1, 1, 0.8)
			chest:Split(function(_, y)
				return y - 27.5
			end, nil, CAPE)
			shape:Add(chest)
			local belt = Shape.tube(
				Ink.belt(12.9, 24, 0),
				1.9,
				{ closed = true, smooth = 1, sides = 6, colour = GLOVE }
			):Scale(1, 1, 0.82)
			shape:Add(belt, 0, 31, 0)
			shape:Add(
				Shape.slab(Shape.Outline.circle(4.4, 24), 1.6, { round = 0.5, steps = 1, colour = GLOVE }),
				0,
				31,
				12
			)
			more:Add(Ink.poly(Shape, Shape.Outline.star(5, 3.1, 1.5, 0.3), CAPE, 0), 0, 31, 12.95)
			-- The fist on the hip.
			shape:Add(
				limb(Shape, { { -14, 53, 0 }, { -25, 45, 0 }, { -24, 38, 3 }, { -15.5, 33, 6 } }, 5, SUIT, 8)
			)
			shape:Add(Shape.ball(Vector3.new(11, 10.5, 11), 3, 2.4):Paint(GLOVE), -14.6, 32.5, 7)
			shape:Add(
				Shape.tube(
					Ink.belt(4.9, 12, 0),
					1.5,
					{ closed = true, smooth = 1, sides = 6, colour = GLOVE }
				)
					:Turn(0, 0, 58),
				-19.8,
				35.6,
				4.8
			)
			-- The mark on the chest: a comet on a yellow disc.
			local badge = Ink.disc(Shape, 21, 19, Ink.INK, 32)
			badge:Add(Ink.disc(Shape, 19, 17, Ink.YELLOW, 32), 0, 0, 0.12)
			badge:Add(Ink.comet(Shape, 14, Ink.PAPER, CAPE), -0.6, -0.6, 0.24)
			more:Add(Ink.wrap(chest, badge:Move(0, 47.5, 0), 0.9, 5.5))
			return Ink.make(make, shape, { line = 0.95, more = more })
		end,
	},

	["comic/comet_head"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local field = Skin.field(SKULL, 3.4)
			local skull =
				Skin.make(Shape, field, { detail = 7, centre = { 0, 20, 0 }, reach = 40, colour = FUR })
			local body = skull:Clone()
			local more = Ink.mask(Shape, skull, {
				size = 13.5,
				y = 21.5,
				wide = 1.5,
				colour = CAPE,
				mouth = "grin",
				low = 9.2,
				lift = 0.6,
				fine = 5,
				deep = 1.3,
			})
			for side = -1, 1, 2 do
				body:Add(ear(Shape, "cat", 15, FUR):Turn(-6, side * 8, -side * 24), side * 14.5, 36.5, -1)
			end
			-- A quiff like the tail of a comet: it flies even when nothing blows.
			for _, lock in
				{
					{ { { 3, 37, 9 }, { 7, 46, 11 }, { 17, 50, 10 }, { 28, 47, 7 } }, 5.2 },
					{ { { -2, 38, 8 }, { -1, 49, 9 }, { 8, 57, 8 }, { 20, 58, 5 } }, 5.6 },
					{ { { -8, 37, 6 }, { -11, 46, 6 }, { -7, 55, 5 }, { 2, 63, 2 } }, 4.8 },
				}
			do
				body:Add(Shape.tube(lock[1], function(t)
					return lock[2] * (1 - t) ^ 0.85 + 0.25
				end, { sides = 8, smooth = 3, cap = "point", colour = 0xFF5A1F }))
			end
			return Ink.make(make, body, { line = 0.95, more = more, level = -0.3 }) -- or its dots look like a beard
		end,
	},

	-- The arm that shows the way: from the shoulder up to its fist.
	["comic/comet_arm"] = function(make)
		local Shape = make.Shape
		local shape = limb(Shape, { { -4, -2, 0 }, { 8, 3, 0 }, { 17, 15, 0 }, { 20, 30, 0 } }, function(t)
			return 5.6 - 0.8 * t
		end, SUIT, 8)
		shape:Add(
			Shape.tube(Ink.belt(5.2, 14, 0), 1.7, { closed = true, smooth = 1, sides = 6, colour = GLOVE }),
			20,
			29,
			0
		)
		local fist = Shape.ball(Vector3.new(14.5, 13.5, 13), 4, 2.5):Paint(GLOVE)
		shape:Add(fist:Clone(), 20.6, 38, 0.6)
		shape:Add(limb(Shape, { { 14.8, 34.5, 5 }, { 18.2, 35.4, 7.2 }, { 22.6, 35.6, 6.8 } }, 2.3, GLOVE, 7))
		local more = Shape.new()
		for k = -1, 1 do
			more:Add(
				Ink.wrap(fist, Ink.stroke(Shape, { { k * 3.4, 1 }, { k * 3.5, 5 } }, 0.8, Ink.INK), 0.3, 2),
				20.6,
				38,
				0.6
			)
		end
		return Ink.make(make, shape, { line = 0.9, more = more })
	end,

	-- The cape in the wind: seen from the front it stands out on both sides, more on its right.
	["comic/comet_cape"] = function(make)
		local Shape = make.Shape
		local cape = Ink.sheet(Shape, 12, 7, function(u, v)
			local wide = 13 + 33 * v ^ 0.8
			local wind = 26 * v ^ 1.7
			local fold = math.sin(u * 7 + v * 3) * 3.6 * v
			local hem = (math.cos(u * 9) * 3 + u * 9) * v ^ 3
			return u * wide + wind, 2 - 50 * v + hem + wind * 0.25, -11 - 9 * v + fold
		end, 1.3, LINING, CAPE)
		-- The collar holds it.
		cape:Add(
			Shape.tube(
				{ { -12, 0, -6 }, { -9, -3, 7 }, { 0, -5, 11 }, { 9, -3, 7 }, { 12, 0, -6 } },
				2.4,
				{ sides = 8, smooth = 4, colour = CAPE }
			)
		)
		return Ink.make(make, cape, { line = 0.95 })
	end,

	["comic/hero_cat"] = { landmark = true, make = kid("cat", "stand") },
	["comic/hero_bunny"] = { landmark = true, make = kid("bunny", "stand") },
	["comic/fly_cat"] = { landmark = true, make = kid("cat", "fly") },
	["comic/fly_bear"] = { landmark = true, make = kid("bear", "fly") },
}, { { "comic/hero_cat", 0.016 }, { "comic/hero_bunny", 0.016 } }, {
	["comic/comet_body"] = 0.003,
	["comic/comet_head"] = 0.003,
	["comic/comet_cape"] = 0.004,
	["comic/comet_arm"] = 0.004,
	["comic/fly_bear"] = 0.005,
	["comic/fly_cat"] = 0.005,
	["comic/hero_cat"] = 0.004,
	["comic/hero_bunny"] = 0.004,
}, { ["comic/hero_cat"] = 0.02, ["comic/hero_bunny"] = 0.02 })

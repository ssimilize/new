--[[
	  plays/spoon      a wooden spoon as tall as a tree: it stands on its handle, its face looks to +z. 42 high
	  plays/ladle      a ladle: the middle of its bottom at the origin, 21 across, its handle goes up behind it
	  plays/bowl       the wall of the bowl round the lawn, 10.5 high from y = 0, open inside (54 studs from the middle)
	  plays/soup       the soup, 108 across, flat on y = 0; white, so that each soup gives it a colour
	  plays/toast, plays/carrot, plays/lemon, plays/potato      what floats: 2 across, its top at y = 0
]]
local Tint = require(game:GetService("ReplicatedStorage").Systems.Plays.Tint)
local WOOD, WOODY, DARK, CREAM, ROSE, BLUE = 0xE0A060, 0xC47C3C, 0x3A2140, 0xFFF3DC, 0xFF6F91, 0x3E9BFF
local SIDES = 64

-- a coin with a soft edge, the top at y = 0
local function coin(make, thick, colour, sides, wave)
	return make.Shape.lathe({
		{ 0, 0 },
		{ 0.86, 0 },
		{ 0.97, -0.06 },
		{ 1, -thick * 0.5 },
		{ 0.94, -thick * 0.9 },
		{ 0.8, -thick },
		{ 0, -thick },
	}, { sides = sides or 28, colour = colour, wave = wave })
end

local function floats(make, body)
	return make.Craft.toon(body, { unit = 2, line = 0.045, strokes = 0, shade = 0.14, treads = 0.3 })
end

return {
	["plays/spoon"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local spoon = Shape.tube({ { 0, -2, 0 }, { 0.5, 9, 0 }, { -0.3, 19, 0 }, { 0, 28, 0 } }, 1.7, {
				sides = 10,
				smooth = 2,
				colour = WOOD,
			})
			spoon:Add(Shape.ball(Vector3.new(15, 19, 7), 5, 2.2):Paint(WOOD), 0, 33, 0)
			-- the hollow of it, where the face is
			spoon:Add(Shape.ball(Vector3.new(12, 15.4, 4), 4, 2.2):Paint(0xF2BE7E), 0, 33, 1.9)
			for i = 0, 2 do -- grain
				spoon:Add(
					Shape.tube(
						{ { -0.9 + i * 0.9, 6 + i * 3, 1.5 }, { -0.7 + i * 0.8, 13 + i * 3, 1.6 } },
						0.18,
						{
							sides = 4,
							colour = WOODY,
						}
					)
				)
			end
			-- a napkin round its neck: it is hungry
			local ring = {}
			for i = 0, 13 do
				local a = i / 14 * 2 * math.pi
				table.insert(ring, { math.sin(a) * 2.4, 23.4 + 0.3 * math.sin(a * 2), math.cos(a) * 2.4 })
			end
			spoon:Add(Shape.tube(ring, 0.9, { sides = 7, smooth = 1, closed = true, colour = ROSE }))
			spoon:Add(
				Shape.slab(
					{ { -4.6, 0 }, { 0, -7.6 }, { 4.6, 0 } },
					0.7,
					{ round = 0.3, steps = 1, colour = ROSE }
				)
					:Turn(-12, 0, 0),
				0,
				23.6,
				2.6
			)
			for i = 0, 2 do
				spoon:Add(
					Shape.ball(Vector3.new(1.1, 1.1, 0.5), 2):Paint(CREAM):Turn(-12, 0, 0),
					(i - 1) * 2.1,
					21.6 - (i % 2) * 2.2,
					3.4 + (i % 2) * 0.45
				)
			end
			local pieces = Craft.toon(spoon, { unit = 20, line = 0.3, strokes = 0, shade = 0.18 })
			Craft.Faces.put(pieces[1].shape, {
				y = 34.4,
				size = 4.2,
				apart = 0.62,
				lid = 0.1,
				iris = 0x7A3B12,
				brow = 10,
				hair = WOODY,
				mouth = "laugh",
				wide = 1.2,
				tall = 1.2,
				tongue = ROSE,
				cheeks = 0xFF9D7A,
				sides = 14,
			})
			return pieces
		end,
	},
	["plays/ladle"] = {
		landmark = true,
		make = function(make)
			local Shape, Craft = make.Shape, make.Craft
			local out = Shape.lathe(
				{ { 9.8, 7.4 }, { 10.6, 7.4 }, { 10.5, 6.4 }, { 9, 2.8 }, { 5.5, 0.5 }, { 0, 0 } },
				{
					sides = 32,
					smooth = 1,
					colour = BLUE,
					open = true,
				}
			)
			out:Add(Shape.lathe({ { 0, 2.1 }, { 5, 2.4 }, { 8.4, 4 }, { 9.9, 7.3 } }, {
				sides = 32,
				smooth = 1,
				colour = CREAM,
				open = true,
			}))
			-- the handle, and a hook at its end
			out:Add(Shape.tube({
				{ 0, 6.8, -10 },
				{ 0, 14, -14 },
				{ 0, 34, -15 },
				{ 0, 66, -11 },
				{ 0, 73, -5 },
				{ 0, 69, 1 },
			}, 1.5, { sides = 9, smooth = 2, cap = "round", colour = BLUE }))
			local pieces = Craft.toon(out, { unit = 18, line = 0.28, strokes = 0, shade = 0.16 })
			-- it sees whom it carries
			Craft.Faces.put(pieces[1].shape, {
				y = 4.6,
				size = 3.4,
				apart = 0.66,
				lid = 0.08,
				iris = 0x1C4FB0,
				brow = 8,
				hair = 0x1C4FB0,
				mouth = "smile",
				cheeks = ROSE,
				sides = 14,
			})
			return pieces
		end,
	},
	["plays/bowl"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wall = Shape.lathe({
				{ 54, 0 },
				{ 55, 5 },
				{ 55.9, 7.2 },
				{ 56.8, 9 },
				{ 58.2, 10.4 },
				{ 59.6, 9.8 },
				{ 59.4, 9 },
				{ 58.9, 7.2 },
				{ 57, 0 },
			}, { sides = SIDES, colour = CREAM, open = true })
			-- a broad stripe and a row of dots, as on a plate at grandmother's
			Tint(wall, BLUE, function(_, y)
				return y > 7.2 and y < 9
			end)
			-- a dot is a flat coin, not a ball: nobody sees it from the side
			local function dot(a: number, r: number, y: number, out: number, colour: number)
				local coin = Shape.lathe(
					{ { 0, 0.25 }, { 0.95, 0 } },
					{ sides = 9, colour = colour, open = true }
				)
				coin:Turn(90, 0, 0):Turn(0, math.deg(a) + (if out > 0 then 0 else 180), 0)
				return coin:Bare(), math.sin(a) * r, y, math.cos(a) * r
			end
			local pieces =
				make.Craft.toon(wall, { unit = 22, line = 0.26, strokes = 0, shade = 0.12, shine = true })
			for i = 0, 31 do
				local a = i / 32 * 2 * math.pi
				pieces[1].shape:Add(dot(a, 58.2, 4.4, 1, if i % 2 == 0 then ROSE else 0xFFD23F))
				if i % 2 == 0 then
					pieces[1].shape:Add(dot(a, 54.6, 4.4, -1, ROSE))
				end
			end
			return pieces
		end,
	},
	["plays/soup"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local soup = Shape.lathe({ { 0, 0 }, { 14, 0 }, { 30, 0 }, { 44, 0 }, { 54.6, 0 } }, {
				sides = SIDES,
				colour = 0xFFFFFF,
				open = true,
			})
			-- cream that somebody has stirred in: a spiral, brighter than the soup
			local swirl = {}
			for i = 0, 40 do
				local a = i * 0.36
				table.insert(swirl, { math.sin(a) * (4 + i * 0.95), 0.03, math.cos(a) * (4 + i * 0.95) })
			end
			local cream = Shape.tube(swirl, 0.8, { sides = 5, smooth = 1, cap = "round", colour = 0xFFFFFF })
			cream:Scale(1, 0.12, 1)
			return {
				make.Craft.piece(soup:Bare(), "SmoothPlastic", { tile = false }),
				make.Craft.piece(cream:Bare(), "Neon", { tile = false }),
			}
		end,
	},
	["plays/toast"] = function(make)
		local Shape = make.Shape
		local toast = Shape.slab({
			{ -0.8, -0.86 },
			{ -0.88, 0.2 },
			{ -1, 0.46 },
			{ -0.72, 0.84 },
			{ 0.72, 0.84 },
			{ 1, 0.46 },
			{ 0.88, 0.2 },
			{ 0.8, -0.86 },
		}, 0.34, { round = 0.09, steps = 2, colour = 0xC77B36 })
		toast:Add(
			Shape.slab({
				{ -0.66, -0.72 },
				{ -0.74, 0.2 },
				{ -0.82, 0.44 },
				{ -0.6, 0.7 },
				{ 0.6, 0.7 },
				{ 0.82, 0.44 },
				{ 0.74, 0.2 },
				{ 0.66, -0.72 },
			}, 0.06, { round = 0.02, steps = 1, colour = 0xFFD98F }),
			0,
			0,
			0.17
		)
		-- butter
		toast:Add(
			Shape.slab({ { -0.22, -0.2 }, { -0.24, 0.2 }, { 0.2, 0.24 }, { 0.24, -0.18 } }, 0.1, {
				round = 0.04,
				steps = 1,
				colour = 0xFFF07A,
			}):Turn(0, 0, 18),
			0.12,
			0.06,
			0.22
		)
		toast:Turn(-90, 0, 0):Move(0, -0.2, 0)
		return floats(make, toast)
	end,
	["plays/carrot"] = function(make)
		local Shape = make.Shape
		local slice = coin(make, 0.34, 0xFF8A2A, 24, function(a)
			return 1 + 0.03 * math.sin(a * 7)
		end)
		slice:Split(function(x, y, z) -- its heart, a star
			local a = math.atan2(x, z)
			return if y > -0.02 then 0.44 + 0.12 * math.cos(a * 5) - math.sqrt(x * x + z * z) else -1
		end, 0xFFC24D)
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi + 0.2
			slice:Add(
				Shape.ball(Vector3.new(0.06, 0.03, 0.2), 1):Paint(0xFFB347):Turn(0, math.deg(a), 0),
				math.sin(a) * 0.74,
				0,
				math.cos(a) * 0.74
			)
		end
		return floats(make, slice)
	end,
	["plays/lemon"] = function(make)
		local Shape = make.Shape
		local slice = coin(make, 0.3, 0xFFD93B, 24)
		slice:Split(function(x, y, z)
			return if y > -0.02 then 0.84 - math.sqrt(x * x + z * z) else -1
		end, 0xFFFBE0)
		for i = 0, 7 do
			local a = i / 8 * 360
			slice:Add(
				Shape.slab(
					{ { 0, 0.1 }, { -0.25, 0.64 }, { -0.14, 0.75 }, { 0.14, 0.75 }, { 0.25, 0.64 } },
					0.05,
					{
						round = 0.02,
						steps = 1,
						colour = 0xFFE75E,
					}
				)
					:Turn(-90, 0, 0)
					:Turn(0, a, 0),
				0,
				0.005,
				0
			)
		end
		return floats(make, slice)
	end,
	["plays/potato"] = function(make)
		local Shape = make.Shape
		-- a dumpling, flat on its head, with a face at its side: it does not mind
		local lump = coin(make, 0.62, 0xFFE3B0, 20, function(a, share)
			return 1 + 0.035 * math.sin(a * 3 + 1) + 0.02 * math.sin(a * 5) * (share or 0)
		end)
		for i = 0, 5 do
			local a = i * 2.4
			lump:Add(
				Shape.ball(Vector3.new(0.12, 0.03, 0.09), 1):Paint(0x5FB548):Turn(0, i * 50, 0),
				math.sin(a) * (0.2 + i * 0.1),
				0,
				math.cos(a) * (0.2 + i * 0.1)
			)
		end
		local pieces = floats(make, lump)
		for side = -1, 1, 2 do
			pieces[1].shape:Add(
				Shape.ball(Vector3.new(0.13, 0.17, 0.08), 2):Paint(DARK):Bare(),
				side * 0.24,
				-0.17,
				0.98
			)
			pieces[1].shape:Add(
				Shape.ball(Vector3.new(0.17, 0.1, 0.05), 2):Paint(0xFF9DB4):Bare(),
				side * 0.44,
				-0.26,
				0.92
			)
		end
		return pieces
	end,
}

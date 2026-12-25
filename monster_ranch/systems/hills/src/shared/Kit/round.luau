--[[
	What the friend Hill of a land wears on its walk at sunset (shared/Round): a cushion on its head, with lanterns round it and a crane over
	the brow, and the basket that goes down past its nose. The floor of both is y = 0, the front +z; wide as Round says.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Round = require(Hills.Round)
local Skin = require(script.Parent.Parent.Skin)

local look, line, tidy = Skin.look, Skin.line, Skin.tidy
local TAU = 2 * math.pi
local INK, GOLD = 0x3E2A50, 0xFFC13B
-- Two for the fields of the cushion, one for its edge and what hangs there, one for the wood, one for the light.
local TONES = {
	toon = { 0xFF5C78, 0xFFF1D9, 0x57BE45, 0x8A4F2C, 0xFFE27A },
	plush = { 0xFF9CC4, 0xFFF3E4, 0x9B7BFF, 0xC98B5E, 0xFFD9A0 },
	jelly = { 0x35CFC2, 0xFF9ED2, 0xFFC13B, 0x4B6FD6, 0x9CFFF0 },
}

-- A ball of 88 triangles that is round from every side, as wide as a vector or a number says.
local function bulb(Shape: any, wide: any, sides: number?): any
	local x, y, z = wide, wide, wide
	if typeof(wide) == "Vector3" then
		x, y, z = wide.X, wide.Y, wide.Z
	end
	return Shape.lathe(
		{ { 0, 0.5 }, { 0.3, 0.4 }, { 0.47, 0.17 }, { 0.47, -0.17 }, { 0.3, -0.4 }, { 0, -0.5 } },
		{ sides = sides or 11, soft = 180 }
	):Scale(x, y, z)
end

local function finish(make: any, land: string, out: any): any
	if land == "toon" then
		return make.Craft.toon(tidy(out), { unit = 9, line = 0.3, strokes = 0, shine = false, shade = 0.16 })
	end
	return {
		make.Craft.piece(
			tidy(out),
			"SmoothPlastic",
			if land == "plush" then { tile = "plush" } else { reflectance = 0.08, tile = false }
		),
	}
end

local function head(land: string)
	return function(make: any): any
		local Shape = make.Shape
		local one, two, edge, wood, light = table.unpack(TONES[land])
		local R = Round.RIM
		local out = Shape.lathe({
			{ 0, 0 },
			{ 9, 0 },
			{ R - 2.4, 0 },
			{ R - 0.4, -0.5 },
			{ R + 0.3, -2 },
			{ R - 1, -4.4 },
			{ 15, -8.6 },
			{ 7, -12.4 },
			{ 0, -13 },
		}, { sides = 28, colour = one, soft = 60 })
		out:Paint(function(x, y, z)
			local r = math.sqrt(x * x + z * z)
			if r > R - 1.6 and y > -3.2 then
				return edge
			elseif y < -0.3 then
				return if y < -6 then edge else two
			end
			return if (math.atan2(z, x) / TAU * 7 + 7.125) % 1 < 0.5 then one else two
		end)
		out:Add(bulb(Shape, Vector3.new(5, 1, 5)):Paint(GOLD):Soft(180), 0, 0, 0) -- the button in the middle
		local lamps, small = Shape.new(), Shape.new() -- small: no ink round it
		local tops = {}
		for i = 0, 8 do -- round it, but the front is open
			local a = math.rad(90 + 38 + i * (360 - 76) / 8)
			local x, z = math.cos(a) * (R - 1.2), math.sin(a) * (R - 1.2)
			tops[i + 1] = { x, 7.4, z }
			out:Add(
				Shape.tube({ { x, -0.6, z }, { x, 7.8, z } }, 0.42, { sides = 5, colour = wood, soft = 180 })
			)
			small:Add(bulb(Shape, Vector3.new(2.3, 0.9, 2.3), 6):Paint(edge):Soft(180), x, 10.6, z)
			lamps:Add(bulb(Shape, 2.7):Paint(light):Soft(180), x, 9.2, z)
			small:Add(
				bulb(Shape, 2.2, 8):Paint(if i % 2 == 0 then one else two):Soft(180),
				math.cos(a + 0.31) * (R + 0.6),
				-3,
				math.sin(a + 0.31) * (R + 0.6)
			)
		end
		for i = 1, #tops - 1 do -- a line with little flags from one to the next
			local a, b = tops[i], tops[i + 1]
			local mid = { (a[1] + b[1]) / 2, 5.6, (a[3] + b[3]) / 2 }
			small:Add(Shape.tube({ a, mid, b }, 0.17, { sides = 4, smooth = 2, colour = two, soft = 180 }))
			for k = 1, 3 do
				local u = k / 4
				local sag = 7.4 - 1.8 * 4 * u * (1 - u)
				small:Add(
					Shape.ball(Vector3.new(1.5, 1.9, 0.4), 0)
						:Paint(({ one, GOLD, edge })[(i + k) % 3 + 1])
						:Turn(0, math.deg(math.atan2(a[1] + b[1], a[3] + b[3])), 0),
					a[1] + (b[1] - a[1]) * u,
					sag - 0.9,
					a[3] + (b[3] - a[3]) * u
				)
			end
		end
		-- The crane: an arch one walks through, bent forward over the brow, with a wheel.
		out:Add(Shape.tube({
			{ -6.4, -1, R - 2.4 },
			{ -6.4, 9, R - 1.4 },
			{ -4.4, 15, 24.5 },
			{ 0, 17.4, Round.OUT },
			{ 4.4, 15, 24.5 },
			{ 6.4, 9, R - 1.4 },
			{ 6.4, -1, R - 2.4 },
		}, 0.8, { sides = 6, smooth = 2, colour = wood, soft = 180 }))
		out:Add(
			bulb(Shape, Vector3.new(4, 1.4, 4), 12):Turn(0, 0, 90):Paint(GOLD):Soft(180),
			0,
			16.6,
			Round.OUT
		)
		for _, side in { -1, 1 } do
			out:Add(
				bulb(Shape, Vector3.new(3, 1.8, 1.2), 8):Paint(one):Soft(180):Turn(0, 0, side * 20),
				side * 1.5,
				19.6,
				28.6
			)
		end
		out:Add(bulb(Shape, 1.3):Paint(edge):Soft(180), 0, 19.4, 28.8)
		local pieces = finish(make, land, out)
		pieces[1].shape:Add(small)
		table.insert(pieces, make.Craft.piece(lamps, "Neon", { tile = false }))
		return pieces
	end
end

local function basket(land: string)
	return function(make: any): any
		local Shape = make.Shape
		local one, two, edge, wood, light = table.unpack(TONES[land])
		local R = Round.WIDE
		local out = Shape.lathe({
			{ 0, 0 },
			{ R - 0.9, 0 },
			{ R - 0.3, 2.7 },
			{ R + 0.5, 3.1 },
			{ R + 0.7, 2.4 },
			{ R + 0.1, 0.6 },
			{ R - 1.2, -1.6 },
			{ 0, -2.2 },
		}, { sides = 24, colour = 0xE9B872, soft = 60 })
		out:Paint(function(x, y, z, _, ny)
			local r, a = math.sqrt(x * x + z * z), math.atan2(z, x) / TAU * 16
			if y > 2.5 then
				return edge
			elseif ny > 0.7 and r < R - 0.8 then
				return if r < 4.4 then one else two -- a little rug
			end
			return if (math.floor(a) + math.floor(y / 0.9)) % 2 == 0 then 0xE9B872 else 0xC98B4C
		end)
		out:Add(Shape.tube({
			{ -R - 0.2, 2.2, 0 },
			{ -R + 0.6, 9, 0 },
			{ -3.6, 14.4, 0 },
			{ 0, 15.4, 0 },
			{ 3.6, 14.4, 0 },
			{ R - 0.6, 9, 0 },
			{ R + 0.2, 2.2, 0 },
		}, 0.55, { sides = 6, smooth = 2, colour = wood, soft = 180 }))
		for _, side in { -1, 1 } do
			out:Add(
				bulb(Shape, Vector3.new(3, 2, 1.3), 8):Paint(one):Soft(180):Turn(0, 0, side * 22),
				side * 1.6,
				16.2,
				0
			)
			out:Add(
				bulb(Shape, Vector3.new(2.6, 2.8, 1.3), 8):Paint(0xE9B872):Soft(180):Turn(0, 0, side * -18),
				side * 4.4,
				3.4,
				R - 1.4
			) -- ears
		end
		out:Add(bulb(Shape, 1.4):Paint(edge):Soft(180), 0, 16, 0)
		local face = Shape.new()
		look(Shape, face, 1.9, 0.9, R + 0.35, 1.15)
		face:Add(
			line(
				Shape,
				{ { -0.65, -0.35, R + 0.15 }, { 0, -0.85, R - 0.1 }, { 0.65, -0.35, R + 0.15 } },
				0.2,
				INK,
				5
			)
		)
		local pieces = finish(make, land, out)
		pieces[1].shape:Add(face)
		local lamp = bulb(Shape, 2.6):Paint(light):Soft(180):Move(0, 12.4, 0)
		table.insert(pieces, make.Craft.piece(lamp, "Neon", { tile = false }))
		return pieces
	end
end

local kit = {}
for land in TONES do
	kit["round/head_" .. land] = Skin.big(head(land))
	kit["round/basket_" .. land] = basket(land)
end
return kit

--[[
	The hole of the Plush Land and what closes it (client/Seam). Everything lies on the floor of the hole; origin = its middle.

	  plush/seam_hole      what one sees through it: dark lining with a warm rim, 118 across
	  plush/seam_patch     a sixth of the quilt that closes it: from the rim at the origin inwards along -z, 60 long
	  plush/seam_star      the scar: a red star of six seams, puckered, and a button of 26 in its middle
	  plush/seam_loop      the end of the thread as a loop to pull, 15 across, stands on the origin
	  plush/seam_keep      a round of felt with a hem and two crossed stitches at its edge, 17 across: on it sits what she leaves here
	  plush/seam_bump      a cat below the quilt: 88 wide, 40 high, two ears; it runs towards +z
]]
local replicated = game:GetService("ReplicatedStorage")
local Plush = require(replicated.Systems.WorldPlush.Plush)

local sin, cos, pi = math.sin, math.cos, math.pi
local QUILT = { 0xFF9DBB, 0xFFE08A, 0x9BE3C4, 0xA9C8FF, 0xFFB98A, 0xD8B4FF }

-- A flat round: points on a wavy circle, laid down with its face up.
local function round(Shape: any, wide: number, colour: number, wave: number): any
	local line = {}
	for i = 0, 29 do
		local a = i / 30 * 2 * pi
		local r = wide / 2 * (1 + wave * sin(a * 9))
		table.insert(line, { cos(a) * r, sin(a) * r })
	end
	return Shape.slab(line, 0.3, { colour = colour }):Turn(-90, 0, 0):Calm(0.95)
end

return {
	["plush/seam_hole"] = function(make)
		local Shape = make.Shape
		local out = round(Shape, 118, 0xFF7A8A, 0.012)
		out:Add(round(Shape, 108, 0xB23A5C, 0.02), 0, 0.3, 0)
		out:Add(round(Shape, 88, 0x5E2348, 0.03), 0, 0.6, 0)
		return { make.Craft.piece(out, "Snow", { tile = false }) }
	end,
	["plush/seam_patch"] = function(make)
		local Shape = make.Shape
		-- Wide at the rim, a tip in the middle, so that what is still open is a star.
		local line = {
			{ -31, -2 },
			{ 31, -2 },
			{ 22, 16 },
			{ 11, 38 },
			{ 0, 60 },
			{ -11, 38 },
			{ -22, 16 },
		}
		local cloth = Shape.slab(line, 1.6, { puff = 1.4, rings = 1, colour = QUILT[1] })
		cloth:Split(function(_, y)
			return y - 26
		end, QUILT[2])
		-- Its hem is sewn with a big hand.
		for i = 0, 4 do
			for _, side in { -1, 1 } do
				local k = (i + 0.5) / 5
				local stitch = Shape.box(Vector3.new(0.9, 5, 0.7), { colour = 0xFFF6E4 })
					:Turn(0, 0, side * 27)
				cloth:Add(stitch, side * 25 * (1 - k), 52 * k, 1.6)
			end
		end
		return Plush.plain(make, cloth:Turn(-90, 0, 0))
	end,
	["plush/seam_star"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			local line = {}
			for k = 0, 6 do
				local r = 6 + k * 9
				local side = (if k % 2 == 0 then 1 else -1) * 1.4
				line[k + 1] = { cos(a) * r - sin(a) * side, 1.6, sin(a) * r + cos(a) * side }
			end
			out:Add(Shape.tube(line, function(t)
				return 2.6 - 1.4 * t
			end, { sides = 6, smooth = 2, cap = "round", colour = Plush.RED, soft = 180 }))
			for k = 1, 4 do -- the small stitches across it
				local r = 8 + k * 10
				out:Add(Shape.tube({
					{ cos(a) * r - sin(a) * 6, 1, sin(a) * r + cos(a) * 6 },
					{ cos(a) * r, 3.6, sin(a) * r },
					{ cos(a) * r + sin(a) * 6, 1, sin(a) * r - cos(a) * 6 },
				}, 0.9, { sides = 5, smooth = 1, cap = "round", colour = 0xFFF6E4, soft = 180 }))
			end
		end
		out:Add(Plush.button(Shape, 26, 0xFFD257, Plush.RED):Turn(-90, 0, 0), 0, 3, 0)
		return Plush.plain(make, out)
	end,
	["plush/seam_loop"] = function(make)
		local Shape = make.Shape
		local ring = {}
		for i = 0, 11 do
			local a = i / 12 * 2 * pi
			ring[i + 1] = { sin(a) * 6.6, 9.4 - cos(a) * 7.4, 0.5 * sin(a * 2) }
		end
		local out =
			Shape.tube(ring, 1, { closed = true, sides = 6, smooth = 1, colour = Plush.RED, soft = 180 })
		out:Add(Shape.ball(4.4, 2):Paint(0xF4677A):Soft(180), 0, 1.6, 0)
		return Plush.plain(make, out)
	end,
	["plush/seam_keep"] = function(make)
		local Shape = make.Shape
		local felt = Shape.lathe(
			{ { 0, 1.7 }, { 5.6, 1.6 }, { 7.6, 1.2 }, { 8.5, 0 }, { 8, -1 } },
			{ sides = 22, smooth = 2, colour = 0xFF7FA0, soft = 180, open = true }
		)
		felt:Split(function(x, _, z)
			return 6.1 - math.sqrt(x * x + z * z)
		end, 0xFFE9B8)
		for i = 0, 10 do
			local a = i / 11 * 2 * pi
			felt:Add(Shape.tube({
				{ cos(a) * 6.4, 1.4, sin(a) * 6.4 },
				{ cos(a) * 7.8, 2, sin(a) * 7.8 },
				{ cos(a) * 9.4, 0.2, sin(a) * 9.4 },
			}, 0.42, { sides = 5, smooth = 1, colour = 0xFFF6E4, soft = 180 }))
		end
		-- The red thread holds it: over the lap, and a bow in front.
		felt:Add(
			Shape.tube(
				{ { -5, 1.4, 2.2 }, { -2.4, 3.1, 3.6 }, { 2.4, 3.1, 3.6 }, { 5, 1.4, 2.2 } },
				0.55,
				{ sides = 6, smooth = 2, colour = Plush.RED, soft = 180 }
			)
		)
		for _, side in { -1, 1 } do
			felt:Add(
				Shape.tube(
					{ { 0, 3, 3.9 }, { side * 1.8, 4.2, 4.4 }, { side * 2.6, 3, 4.6 }, { 0, 2.9, 4 } },
					0.42,
					{ sides = 5, smooth = 2, colour = Plush.RED, soft = 180 }
				)
			)
		end
		return Plush.plain(make, felt)
	end,
	["plush/seam_bump"] = function(make)
		local Shape = make.Shape
		local back = Shape.lathe(
			{ { 0, 40 }, { 15, 38 }, { 28, 30 }, { 37, 17 }, { 44, 4 }, { 47, -4 } },
			{ sides = 24, smooth = 1, colour = QUILT[1], open = true, soft = 180 }
		)
		back:Paint(function(x, y, z)
			local turn = math.floor((math.atan2(z, x) / (2 * pi) + 0.5) * 8)
			return QUILT[(turn + (if y > 25 then 2 else 0)) % #QUILT + 1]
		end)
		for _, side in { -1, 1 } do
			local ear = Shape.lathe(
				{ { 0, 21 }, { 3, 17 }, { 8, 6 }, { 11, -4 } },
				{ sides = 9, smooth = 1, colour = QUILT[if side < 0 then 3 else 5], open = true, soft = 180 }
			)
			back:Add(ear:Turn(14, 0, side * -16), side * 17, 32, 14)
		end
		return Plush.plain(make, back:Scale(1, 1, 1.12))
	end,
}

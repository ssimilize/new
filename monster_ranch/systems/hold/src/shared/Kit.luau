--[[
	Hold, the things: the two hands it sits in, and the one that strokes it. White gloves, whoever wears them. One looks along
	-z, away from the wrists: its cuff is near the lens.

	  hold_cup_l, hold_cup_r   palm up, fingers forward and a little up. Origin: the middle of the palm's top
	  hold_touch_l, hold_touch_r   two fingers stretched, the others curled in. Origin: their tips; they bend towards -z, where
                               it is touched. Only they lie on it, the rest of the hand is beside it
	  hold_show_l, hold_show_r   the hand that shows her how: a mitten of chalk, no ink, no sleeve, not hers. Same origin. It is solid:
	                           a hand made see-through shows its ink and its insides, a claw of black glass (bus6_meet_2)
]]

local WHITE, CUFF, SEAM = 0xFFFAF0, 0xFF6F91, 0xE7D9C8

local function finger(Shape: any, points: { { number } }, r: number): any
	return Shape.tube(points, r, { sides = 7, smooth = 2, cap = "round", colour = WHITE })
end

-- A fat roll and the sleeve it belongs to, along +z from z = 0.
local function cuff(Shape: any, r: number): any
	local profile =
		{ { 0, 0 }, { r, 0 }, { r * 1.24, 0.1 }, { r * 1.24, 0.3 }, { r, 0.4 }, { r * 1.1, 1.5 }, { 0, 1.5 } }
	return Shape.lathe(profile, { sides = 12, smooth = 1, colour = CUFF }):Turn(90, 0, 0)
end

local function cup(side: number)
	return function(make: any): any
		local Shape = make.Shape
		local hand = Shape.ball(Vector3.new(1.32, 0.56, 1.4), 3, 2.5):Paint(WHITE):Move(0, -0.28, 0)
		for n = 0, 3 do
			local x, long = (n - 1.5) * 0.33, ({ 0.86, 1, 0.97, 0.78 })[if side > 0 then n + 1 else 4 - n]
			hand:Add(finger(Shape, {
				{ x * 0.9, -0.26, -0.5 },
				{ x * 1.05, -0.22, -0.5 - 0.42 * long },
				{ x * 1.02, 0.02, -0.5 - 0.72 * long },
				{ x * 0.95, 0.26, -0.5 - 0.78 * long },
			}, 0.185))
		end
		hand:Add(finger(Shape, {
			{ side * 0.42, -0.24, 0.32 },
			{ side * 0.78, -0.06, 0.12 },
			{ side * 0.86, 0.22, -0.08 },
			{ side * 0.76, 0.46, -0.2 },
		}, 0.2))
		hand:Add(cuff(Shape, 0.44), 0, -0.3, 0.58)
		return make.Craft.toon(hand, { unit = 1.5, strokes = 0, line = 0.04, seed = 4 })
	end
end

-- side 1 = her right hand: its thumb is on the left, as she sees its back.
local function touch(side: number)
	return function(make: any): any
		local Shape = make.Shape
		local hand =
			Shape.ball(Vector3.new(1.16, 1, 0.66), 3, 2.5):Paint(WHITE):Move(side * 0.22, -1.86, 0.16)
		for n = 0, 1 do -- the two that stroke
			local x, short = side * (n * 0.34 - 0.17), if n == 0 then -0.1 else 0
			hand:Add(finger(Shape, {
				{ x * 1.15, -1.7, 0.2 },
				{ x * 1.08, -1.1 + short, 0.3 },
				{ x, -0.48 + short, 0.22 },
				{ x * 0.96, -0.18 + short, -0.04 },
			}, 0.175))
		end
		for n = 0, 1 do -- the two that do not: knuckles
			local x = side * (0.5 + n * 0.29)
			hand:Add(finger(Shape, {
				{ x, -1.72 - n * 0.06, 0.24 },
				{ x, -1.36 - n * 0.1, 0.26 },
				{ x * 0.98, -1.28 - n * 0.1, 0 },
				{ x * 0.96, -1.52 - n * 0.08, -0.12 },
			}, 0.17))
		end
		hand:Add(finger(Shape, {
			{ side * -0.26, -2, 0.1 },
			{ side * -0.5, -1.68, 0 },
			{ side * -0.42, -1.36, -0.1 },
		}, 0.18))
		-- Three seams on the back, as gloves of the pictures have them.
		for n = -1, 1 do
			local x = side * (0.22 + n * 0.24)
			hand:Add(
				Shape.tube(
					{ { x, -2.08, 0.46 }, { x, -1.88, 0.5 }, { x, -1.68, 0.46 } },
					0.032,
					{ sides = 4, smooth = 1, cap = "round", colour = SEAM }
				):Minor()
			)
		end
		hand:Add(cuff(Shape, 0.42):Turn(90, 0, 0), side * 0.2, -2.24, 0.14)
		return make.Craft.toon(hand, { unit = 1.5, strokes = 0, line = 0.04, seed = 5 })
	end
end

local CHALK, SHADE = Color3.fromRGB(255, 255, 255), Color3.fromRGB(196, 186, 222)

local function show(side: number)
	return function(make: any): any
		local Shape = make.Shape
		local hand = Shape.ball(Vector3.new(1.16, 1.2, 0.5), 3, 2.3):Move(side * 0.14, -1.72, 0.2)
		hand:Add(
			Shape.ball(Vector3.new(0.98, 1.62, 0.46), 3, 2.5):Move(0, -0.8, 0):Turn(-9, 0, 0),
			side * 0.05,
			-0.14,
			0.06
		)
		hand:Add(Shape.tube({
			{ side * -0.2, -1.95, 0.18 },
			{ side * -0.62, -1.6, 0.12 },
			{ side * -0.72, -1.18, 0.02 },
		}, 0.23, { sides = 8, smooth = 2, cap = "round", colour = CHALK }))
		-- White from the front, lilac where it turns away: that is its only edge.
		hand:Paint(function(_, y, _, _, _, nz)
			local away = (1 - math.abs(nz)) ^ 1.6
			return CHALK:Lerp(SHADE, math.clamp(away * 0.8 + math.clamp(-1.7 - y, 0, 0.6) * 0.5, 0, 1))
		end)
		return { make.Craft.piece(hand, "SmoothPlastic") }
	end
end

return {
	["toon/hold_show_l"] = show(-1),
	["toon/hold_show_r"] = show(1),
	["toon/hold_cup_l"] = cup(-1),
	["toon/hold_cup_r"] = cup(1),
	["toon/hold_touch_l"] = touch(-1),
	["toon/hold_touch_r"] = touch(1),
}

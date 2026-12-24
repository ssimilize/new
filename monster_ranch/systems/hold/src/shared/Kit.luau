--[[
	Hold, the things: the two hands it sits in, and the one that strokes it. White gloves, whoever wears them. One looks along
	-z, away from the wrists: its cuff is near the lens.

	  hold_cup_l, hold_cup_r   palm up, fingers forward and a little up. Origin: the middle of the palm's top
	  hold_touch_l, hold_touch_r   the back of a hand, fingers up. Origin: the tip of the middle finger; it touches at -z
]]

local WHITE, CUFF, SEAM = 0xFFFAF0, 0xFF6F91, 0xE7D9C8

local function finger(Shape: any, points: { { number } }, r: number): any
	return Shape.tube(points, r, { sides = 9, smooth = 2, cap = "round", colour = WHITE })
end

-- A fat roll and the sleeve it belongs to, along +z from z = 0.
local function cuff(Shape: any, r: number): any
	local profile =
		{ { 0, 0 }, { r, 0 }, { r * 1.24, 0.1 }, { r * 1.24, 0.3 }, { r, 0.4 }, { r * 1.1, 1.5 }, { 0, 1.5 } }
	return Shape.lathe(profile, { sides = 14, smooth = 1, colour = CUFF }):Turn(90, 0, 0)
end

local function cup(side: number)
	return function(make: any): any
		local Shape = make.Shape
		local hand = Shape.ball(Vector3.new(1.32, 0.56, 1.4), 4, 2.5):Paint(WHITE):Move(0, -0.28, 0)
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
		local hand = Shape.ball(Vector3.new(1.28, 1.3, 0.6), 4, 2.5):Paint(WHITE):Move(0, -1.35, 0.12)
		for n = 0, 3 do
			local x, long = (n - 1.5) * 0.31, ({ 0.86, 1, 0.95, 0.76 })[if side > 0 then n + 1 else 4 - n]
			hand:Add(finger(Shape, {
				{ x * 0.95, -1.05, 0.12 },
				{ x * 1.15, -0.95 + 0.42 * long, 0.2 },
				{ x * 1.12, -0.95 + 0.72 * long, 0.1 },
				{ x * 1.05, -0.95 + 0.9 * long, -0.08 },
			}, 0.18))
		end
		hand:Add(finger(Shape, {
			{ side * -0.42, -1.5, 0.12 },
			{ side * -0.8, -1.2, 0.12 },
			{ side * -0.92, -0.86, 0 },
		}, 0.19))
		-- Three seams on the back, as gloves of the pictures have them.
		for n = -1, 1 do
			hand:Add(
				Shape.tube(
					{ { n * 0.24, -1.62, 0.41 }, { n * 0.27, -1.32, 0.45 }, { n * 0.28, -1.08, 0.38 } },
					0.035,
					{ sides = 5, smooth = 1, cap = "round", colour = SEAM }
				):Minor()
			)
		end
		hand:Add(cuff(Shape, 0.44):Turn(90, 0, 0), 0, -1.86, 0.12)
		return make.Craft.toon(hand, { unit = 1.5, strokes = 0, line = 0.04, seed = 5 })
	end
end

return {
	["toon/hold_cup_l"] = cup(-1),
	["toon/hold_cup_r"] = cup(1),
	["toon/hold_touch_l"] = touch(-1),
	["toon/hold_touch_r"] = touch(1),
}

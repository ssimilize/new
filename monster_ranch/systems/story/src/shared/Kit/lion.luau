--[[
	The lion of the Painted Forest while he is being painted, and the brush of the fox (client/Lion).

	  painted/guide_arc     a twelfth of the ring one rides for the mane: 58 from the origin, towards -x, 26 wide, white
	  painted/guide_line    a whisker on the ground: 58 along x, origin at its thick end, 8 wide, white
	  painted/guide_dot     an eye on the ground: 10 across, white
	  painted/lion_tuft     three autumn leaves of the mane, up from the middle of his head
	  painted/lion_whisker  one whisker, along +x, thick end first
	  painted/lion_eye      an eye that is awake, 14 across, looks along +z
	  painted/fox_brush     the brush as it was, 100 high, tip up; origin = its lower end
]]
local sin, cos, pi = math.sin, math.cos, math.pi
local WHITE, AMBER, NIGHT = 0xFFFFFF, 0xFFA62B, 0x33204A

-- A brush stroke seen from above: along x, with ends that run out.
local function stroke(Shape: any, line: { { number } }): any
	return Shape.slab(line, 0.3, { colour = WHITE }):Turn(-90, 0, 0):Calm(0.95)
end

local function disc(Shape: any, wide: number, colour: number, points: number?): any
	local line = {}
	for i = 0, (points or 16) - 1 do
		local a = i / (points or 16) * 2 * pi
		line[i + 1] = { cos(a) * wide / 2, sin(a) * wide / 2 }
	end
	return Shape.slab(line, 0.4, { colour = colour })
end

return {
	["painted/guide_arc"] = function(make)
		local line = {}
		for i = 0, 7 do
			local a = (i / 7 - 0.5) * pi / 6 * 0.9
			local r = 71 + 1.6 * sin(i * 2.4)
			table.insert(line, { -cos(a) * r, sin(a) * r })
		end
		for i = 7, 0, -1 do
			local a = (i / 7 - 0.5) * pi / 6 * 0.9
			local r = 45 + 1.6 * sin(i * 3.1)
			table.insert(line, { -cos(a) * r, sin(a) * r })
		end
		return { make.Craft.piece(stroke(make.Shape, line), "SmoothPlastic") }
	end,
	["painted/guide_line"] = function(make)
		local above, below = {}, {}
		for i = 0, 9 do
			local t = i / 9
			local wide = 4 * sin(math.min(1, t * 3 + 0.25) * pi / 2) * (1 - 0.8 * t ^ 3)
			local bend = 3 * sin(t * pi)
			table.insert(above, { t * 58, bend + wide })
			table.insert(below, 1, { t * 58, bend - wide })
		end
		table.move(below, 1, #below, #above + 1, above)
		return { make.Craft.piece(stroke(make.Shape, above), "SmoothPlastic") }
	end,
	["painted/guide_dot"] = function(make)
		return { make.Craft.piece(disc(make.Shape, 10, WHITE):Turn(-90, 0, 0):Calm(0.95), "SmoothPlastic") }
	end,
	["painted/lion_tuft"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, tone in { { 0xC9402E, 0xF2742A }, { 0x8E2436, 0xE4572E }, { 0xE8661F, 0xFFB030 } } do
			local leaf = Shape.slab(
				Shape.Outline.leaf(44 - 5 * i, 23, 5),
				1.6,
				{ puff = 2, rings = 1, colour = tone[1] }
			)
			leaf:Paint(function(_, y)
				return Shape.Colour.mix(tone[1], tone[2], math.clamp(y / 36 + 0.5, 0, 1))
			end)
			out:Add(leaf:Move(0, 50, 0):Turn(-14 - 5 * i, 0, 0):Turn(0, 0, ({ 9, -8, 0 })[i]), 0, 0, 5 * i)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["painted/lion_whisker"] = function(make)
		local whisker = make.Shape.tube(
			{ { 0, 0, 0 }, { 12, 2.4, 2 }, { 26, 3, 1 }, { 42, 0, -4 } },
			function(share)
				return 1.5 * (1 - share * 0.75)
			end,
			{ sides = 6, smooth = 2, cap = "round", colour = AMBER }
		)
		return { make.Craft.piece(whisker, "SmoothPlastic") }
	end,
	["painted/lion_eye"] = function(make)
		local Shape = make.Shape
		local eye = Shape.new()
		eye:Add(disc(Shape, 15, NIGHT, 20))
		eye:Add(disc(Shape, 13, WHITE, 20), 0, 0, 0.35)
		eye:Add(disc(Shape, 9.6, AMBER, 18), 0, -0.4, 0.7)
		eye:Add(disc(Shape, 5.4, NIGHT, 14), 0, -0.4, 1.05)
		eye:Add(disc(Shape, 2.8, WHITE, 10), -1.7, 2, 1.4)
		eye:Add(disc(Shape, 1.4, WHITE, 8), 1.6, -2.2, 1.4)
		return { make.Craft.piece(eye:Calm(0.95), "SmoothPlastic") }
	end,
	["painted/fox_brush"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wood = Shape.lathe({
				{ 0, 0 },
				{ 2, 0.6 },
				{ 3.4, 8 },
				{ 4.6, 26 },
				{ 3.6, 48 },
				{ 4.4, 58 },
				{ 0, 58 },
			}, { sides = 12, smooth = 1, colour = 0x2F5FD0 })
			wood:Split(function(_, y)
				return 4 - math.abs(y - 9)
			end, 0xFFE9C0)
			local tin = Shape.lathe({
				{ 0, 55 },
				{ 4.8, 55 },
				{ 5.4, 57 },
				{ 5.2, 60 },
				{ 6.4, 70 },
				{ 6.9, 71 },
				{ 6.4, 72 },
				{ 0, 72 },
			}, { sides = 14, smooth = 1, colour = 0xFFD257 })
			-- The hair: a belly, a bend, a tip full of orange.
			local hair = Shape.lathe({
				{ 0, 70 },
				{ 6, 70 },
				{ 8.6, 78 },
				{ 7.6, 87 },
				{ 3.6, 95 },
				{ 0, 101 },
			}, {
				sides = 14,
				smooth = 1,
				colour = 0xFFF1DC,
				wave = function(a)
					return 1 + 0.05 * sin(a * 9)
				end,
			})
			hair:Split(function(x, y, z)
				return y - 80 - 2.4 * sin(math.atan2(z, x) * 5)
			end, 0xFF8A2A)
			return make.Craft.pieces(
				{ make.Craft.piece(wood, "SmoothPlastic", { reflectance = 0.06 }) },
				{ make.Craft.piece(tin, "SmoothPlastic", { reflectance = 0.2 }) },
				{ make.Craft.piece(hair, "SmoothPlastic") }
			)
		end,
	},
}

-- The tower of the Painted Forest: a tree that is a brush. It stands in a glass, its crowns are the seasons, its tip paints the sky.
local Brush = require(script.Parent.Parent.Brush)

-- One piece of the trunk, 100 high, 15 thick, three rivers of paint climbing it (a third of a turn a piece).
local function trunk(Shape, colour, rivers)
	local out = Shape.lathe({ { 14, 0 }, { 13, 20 }, { 12.4, 50 }, { 13, 80 }, { 14, 100 } }, {
		sides = 11,
		colour = colour,
		open = true,
		wave = function(a, t)
			return 1 + 0.1 * math.sin(a * 5 + math.sin(t * 2 * math.pi) * 0.8)
		end,
	})
	out:Outward()
	for i, tone in rivers do
		local points = {}
		for k = 0, 6 do
			local t = k / 6
			local a = t * 2 * math.pi / 3 + i * 0.36
			points[k + 1] = { math.cos(a) * 14, t * 100, math.sin(a) * 14 }
		end
		out:Add(Shape.tube(points, 3.4, { sides = 4, colour = tone, soft = 180 }))
	end
	return out
end

-- A crown around the trunk, about 100 across: balls of leaves, a face on its front.
local BALLS = {
	{ 0, 2, 26, 24 },
	{ 27, -2, 10, 21 },
	{ -27, 0, 9, 21 },
	{ 18, 3, -20, 22 },
	{ -19, 4, -19, 21 },
	{ 0, 17, 0, 23 },
}
local function crown(Shape, colour, detail: number?)
	return Shape.puff(BALLS, { detail = detail or 5, blend = 0.3, colour = colour })
end
local function painted(make, tones, accents, o)
	local Shape = make.Shape
	local body = crown(Shape, tones[3])
	o.y, o.apart, o.size = 3, 9, 10
	o.low, o.lift = o.low or 11, 2.4
	local face = Brush.face(Shape, body, o)
	return Brush.paint(make, body, {
		unit = 62,
		seed = o.seed,
		strokes = 48,
		size = 0.27,
		tones = tones,
		drips = 3,
		accents = accents,
		keep = { { 0, -2, 50, 25 } },
	}, face)
end

return {
	["painted/trunk"] = {
		landmark = true,
		make = function(make)
			local out = trunk(make.Shape, 0x8A5A44, { 0xE4572E, 0xF6C445, 0x3E86D8 })
			return Brush.paint(make, out, {
				unit = 42,
				strokes = 40,
				size = 0.54,
				accents = { 0x5B3A6B, 0xE8A05A, 0x3E8F7B },
				flow = function(x, _, z)
					return -z * 0.02, 1, x * 0.02
				end,
			})
		end,
	},
	["painted/trunk_sketch"] = function(make)
		local Shape = make.Shape
		return Brush.sketch(
			make,
			trunk(Shape, 0xFFFFFF, { 0xFFFFFF }),
			{ unit = 42, hatch = 26, line = 0.016 }
		)
	end,

	["painted/crown_spring"] = {
		landmark = true,
		make = function(make)
			return painted(
				make,
				{ 0xC2407F, 0xE8709F, 0xFF9CC0, 0xFFD6E2 },
				{ 0xFFF6E8, 0xFFE08A, 0x9BD48A },
				{
					seed = 2,
					mouth = "laugh",
					iris = 0x3FA66B,
					cheek = 0xF2608E,
				}
			)
		end,
	},
	["painted/crown_summer"] = {
		landmark = true,
		make = function(make)
			return painted(
				make,
				{ 0x155A5C, 0x2B8A50, 0x55B14E, 0xB4DB5A },
				{ 0xD8E85A, 0xF6C445, 0x2E8FA5 },
				{
					seed = 5,
					mouth = "smile",
					iris = 0xB5651D,
					cheek = 0xF0905A,
				}
			)
		end,
	},
	["painted/crown_autumn"] = {
		landmark = true,
		make = function(make)
			return painted(
				make,
				{ 0x9A2C3A, 0xD94F2A, 0xF2872E, 0xFFC94A },
				{ 0xFFD24A, 0x8A3E7E, 0xE4572E },
				{
					seed = 7,
					mouth = "o",
					mood = "wide",
					look = { 0.2, -0.5 },
					lash = false,
					cheek = 0xC9402E,
				}
			)
		end,
	},
	["painted/crown_winter"] = {
		landmark = true,
		make = function(make)
			return painted(
				make,
				{ 0x5F7FCB, 0x9DB9EC, 0xD6E6FA, 0xFFFFFF },
				{ 0xBFD8F5, 0xF7B7C8, 0xFFFFFF },
				{
					seed = 9,
					mouth = "smile",
					mood = "shut",
					cheek = 0xF7A8B8,
				}
			)
		end,
	},
	["painted/crown_sketch"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = crown(Shape, 0xFFFFFF, 4)
			local face = Brush.face(Shape, body, {
				y = 3,
				apart = 9,
				size = 10,
				low = 11,
				lift = 1.4,
				mood = "shut",
				cheek = false,
			})
			return Brush.sketch(make, body, { unit = 62, hatch = 16 }, face)
		end,
	},

	-- The glass it stands in, 104 across, paint water in it up to 26; a cloud of colour that comes off the wood.
	["painted/glass"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local glass = Shape.lathe(
				{ { 0, -6 }, { 44, -6 }, { 47, -2 }, { 52, 38 }, { 50, 38 }, { 45, 1 }, { 0, 0 } },
				{ sides = 26, colour = 0xDDF3FF, soft = 40 }
			)
			local water = Shape.lathe(
				{ { 0, 1 }, { 44, 1.5 }, { 47.8, 26 }, { 0, 26 } },
				{ sides = 26, colour = 0x7FB8D8, soft = 40 }
			)
			-- Not its floor: that shows only from right below, and there nobody flies.
			water:Fine(14, function(_, y)
				return y > 2
			end)
			water:Paint(function(x, _, z)
				local r = math.sqrt(x * x + z * z)
				local a = math.atan2(z, x) + r * 0.07
				local s = math.sin(a * 3)
				local tone = if s > 0.35 then 0xF08A9A elseif s < -0.35 then 0xF6C445 else 0x6FB0E0
				return Shape.Colour.mix(tone, 0x9FD0E8, math.clamp(r / 60, 0, 0.7))
			end)
			return {
				make.Craft.piece(water, "SmoothPlastic", { reflectance = 0.08 }),
				make.Craft.piece(glass, "Glass", { transparency = 0.6 }),
			}
		end,
	},

	-- The upper end, 100 high: a ferrule of gold, bristles full of paint, the tip bent against the sky it paints.
	["painted/tip"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local metal = Shape.lathe({
				{ 14, 0 },
				{ 17, 3 },
				{ 17, 8 },
				{ 15.5, 10 },
				{ 17.5, 26 },
				{ 19.5, 28 },
				{ 19.5, 33 },
				{ 18.5, 36 },
			}, { sides = 18, colour = 0xF2BE4A, open = true, soft = 30 }):Outward()
			metal:Paint(function(_, _, _, nx, ny, nz, colour)
				local s = nx * 0.7 + nz * 0.5 + ny * 0.3
				return Shape.Colour.mix(
					colour,
					if s > 0 then 0xFFF6D0 else 0xA5552E,
					math.clamp(math.abs(s) ^ 1.5, 0, 0.7)
				)
			end)
			local hair = Shape.lathe({
				{ 18, 34 },
				{ 24, 50 },
				{ 26, 66 },
				{ 21, 84 },
				{ 9, 97 },
				{ 0, 101 },
			}, {
				sides = 20,
				smooth = 1,
				open = true,
				colour = 0xE4572E,
				wave = function(a, t)
					return 1 + 0.07 * math.sin(a * 10) * math.clamp(t * 4, 0, 1)
				end,
				shift = function(t)
					return 10 * t * t * t, 0
				end,
			}):Outward()
			local tones = { 0xE4572E, 0xF6C445, 0x3E86D8, 0x5FB873, 0xF7A8C4 }
			hair:Paint(function(x, y, z)
				local a = math.atan2(z, x)
				local edge = 50 + 5 * math.sin(a * 5)
				if y < edge then
					return 0xC98A5A
				end
				return tones[math.floor((a / (2 * math.pi) + 0.5) * 5 + y * 0.012) % 5 + 1]
			end)
			local pieces = Brush.paint(make, hair, {
				unit = 48,
				strokes = 70,
				size = 0.42,
				accents = { 0xFFF3C8 },
				flow = function(x, _, z)
					return -x * 0.012, 1, -z * 0.012
				end,
			})
			table.insert(pieces, make.Craft.piece(metal, "SmoothPlastic", { reflectance = 0.2 }))
			return pieces
		end,
	},
}

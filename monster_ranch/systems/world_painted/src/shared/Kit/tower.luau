-- The tower of the Painted Forest: a tree that is a brush. It stands in a glass, its crowns are
-- the seasons, and the seasons are alive (Beast); its tip paints the sky.
local Beast = require(script.Parent.Parent.Beast)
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
	-- Spring.
	["painted/rabbit"] = {
		landmark = true,
		make = function(make)
			return Beast.painted(make, "rabbit")
		end,
	},
	["painted/rabbit_sketch"] = {
		landmark = true,
		make = function(make)
			return Beast.sketch(make, "rabbit")
		end,
	},
	-- Summer.
	["painted/bear"] = {
		landmark = true,
		make = function(make)
			return Beast.painted(make, "bear")
		end,
	},
	["painted/bear_sketch"] = {
		landmark = true,
		make = function(make)
			return Beast.sketch(make, "bear")
		end,
	},
	-- Autumn.
	["painted/lion"] = {
		landmark = true,
		make = function(make)
			return Beast.painted(make, "lion")
		end,
	},
	["painted/lion_sketch"] = {
		landmark = true,
		make = function(make)
			return Beast.sketch(make, "lion")
		end,
	},
	-- Winter.
	["painted/owl"] = {
		landmark = true,
		make = function(make)
			return Beast.painted(make, "owl")
		end,
	},
	["painted/owl_sketch"] = {
		landmark = true,
		make = function(make)
			return Beast.sketch(make, "owl")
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
				strokes = 44,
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

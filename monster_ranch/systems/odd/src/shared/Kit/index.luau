--[[
	Odd, recipes. The front is +z.

	  odd/ears      the shadow of somebody's head with two ears too many: flat, lies on the ground, 1 wide, its tips at +z
	  odd/mirror    a puddle that shines: 2 long, 2.6 wide, upright, its near edge on the origin; whoever sets it down leans it back
	  odd/tail      a tail for whoever has none: 1.6 long, fixed at the origin, hangs out to -z
]]
local NIGHT, LIGHT = 0x2A1A47, 0xFFD86B
local FOAM, WATER, DEEP, SHINE = 0xFFFFFF, 0x8FE3FF, 0x3FA9E8, 0xBDF1FF

return {
	["odd/ears"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local Outline = Shape.Outline
		local line = Outline.smooth({
			{ -0.42, -0.1 },
			{ -0.2, -0.42 },
			{ 0.2, -0.42 },
			{ 0.42, -0.1 },
			{ 0.4, 0.2 },
			{ 0.52, 0.95 },
			{ 0.36, 1.12 },
			{ 0.17, 0.42 },
			{ 0, 0.36 },
			{ -0.17, 0.42 },
			{ -0.36, 1.12 },
			{ -0.52, 0.95 },
			{ -0.4, 0.2 },
		}, 4)
		local flat = Shape.slab(line, 0.04, { colour = NIGHT }):Turn(90, 0, 0)
		-- The edge catches the light, as on the long shadow of way 9: dark on dark grass nobody would see them.
		local path = {}
		for n = 1, #line + 1 do
			local point = line[(n - 1) % #line + 1]
			path[n] = { point[1], 0.015, point[2] }
		end
		local rim = Shape.tube(path, 0.03, { sides = 5, smooth = 1, colour = LIGHT })
		return {
			Craft.piece(flat, "SmoothPlastic", { transparency = 0.3, tile = false }),
			Craft.piece(rim, "Neon", { tile = false }),
		}
	end,

	["odd/mirror"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local line = Shape.Outline.smooth({
			{ -0.7, 0.06 },
			{ 0, -0.02 },
			{ 0.66, 0.08 },
			{ 1.2, 0.5 },
			{ 1.28, 1.12 },
			{ 0.92, 1.72 },
			{ 0.3, 1.9 },
			{ -0.24, 1.98 },
			{ -0.98, 1.7 },
			{ -1.34, 1.06 },
			{ -1.16, 0.44 },
		}, 5)
		local function within(share: number)
			local small = {}
			for n, point in line do
				small[n] = { point[1] * share, 0.98 + (point[2] - 0.98) * share }
			end
			return small
		end
		local rim = Shape.slab(line, 0.2, { round = 0.08, colour = DEEP }) -- flat: a puff would swell over the glass and who is in it
		-- The wet edge catches the light all the way round; inside it the water lies still and pale.
		local edge = Shape.slab(within(0.94), 0.12, { round = 0.04, colour = FOAM }):Move(0, 0, 0.07)
		local glass = Shape.slab(within(0.88), 0.1, { puff = 0.03, rings = 3, colour = SHINE })
			:Move(0, 0, 0.12)
		for _, stroke in
			{
				{ { -0.98, 0.98, 0.2 }, { -0.9, 1.3, 0.2 }, { -0.66, 1.56, 0.2 } },
				{ { 0.98, 1.06, 0.2 }, { 0.92, 0.74, 0.2 }, { 0.72, 0.5, 0.2 } },
				{ { -0.4, 0.26, 0.2 }, { 0, 0.21, 0.21 }, { 0.36, 0.27, 0.2 } },
			}
		do
			glass:Add(Shape.tube(stroke, 0.04, { sides = 5, smooth = 3, cap = "round", colour = FOAM }))
		end
		glass:Add(Shape.ball(Vector3.new(0.12, 0.12, 0.06), 2):Paint(FOAM), -1, 0.78, 0.2)
		local foam = Shape.bunch({
			{ -0.8, 0.08, 0.08, 0.18, FOAM },
			{ -0.46, 0.02, 0.16, 0.22, WATER },
			{ -0.1, 0, 0.2, 0.18, FOAM },
			{ 0.28, 0.02, 0.16, 0.23, WATER },
			{ 0.72, 0.08, 0.1, 0.19, FOAM },
			{ 1.16, 1.86, 0, 0.09, FOAM },
			{ 1.34, 1.68, 0, 0.06, WATER },
		}, { detail = 3 })
		return Craft.pieces(
			Craft.toon(rim:Add(edge):Add(foam), { unit = 2, line = 0.03, strokes = 0, shade = 0.12 }),
			{ Craft.piece(glass, "SmoothPlastic", { reflectance = 0.18, tile = false }) }
		)
	end,

	["odd/tail"] = function(make)
		local Shape = make.Shape
		local fur, dark, tip = 0xFFB454, 0xE07A2E, 0xFFF6E2
		local points =
			{ { 0, 0, 0.1 }, { 0, -0.12, -0.35 }, { 0, 0.1, -0.85 }, { 0, 0.62, -1.15 }, { 0, 1.1, -0.98 } }
		local tail = Shape.tube(points, function(share)
			return 0.1 + 0.27 * math.sin(math.min(1, share * 1.25) * math.pi) ^ 0.8 * (0.4 + share * 0.75)
		end, { sides = 12, smooth = 5, cap = "round", colour = fur })
		tail:Split(function(_, y, z)
			return y + 0.25 * math.sin(z * 9) - 0.55
		end, tip)
		tail:Split(function(_, y, z)
			local band = math.sin((z * 1.2 - y) * 7)
			return if y < 0.42 then band - 0.55 else -1
		end, dark)
		return make.Craft.toon(tail, { unit = 1.2, line = 0.03, strokes = 0, shine = false, shade = 0.2 })
	end,
}

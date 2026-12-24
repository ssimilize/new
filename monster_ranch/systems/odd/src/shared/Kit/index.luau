--[[
	Odd, recipes. The front is +z.

	  odd/ears      the shadow of somebody's head with two ears too many: flat, lies on the ground, 1 wide, its tips at +z
	  odd/mirror    a drop of water that stands up and holds itself like a mirror: 2 high, stands on the origin
	  odd/tail      a tail for whoever has none: 1.6 long, fixed at the origin, hangs out to -z
	  odd/hat       the hat of somebody who has dressed in a hurry
]]
local NIGHT = 0x2A1A47
local FOAM, WATER, DEEP = 0xFFFFFF, 0x8FE3FF, 0x3FA9E8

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
		return { Craft.piece(flat, "SmoothPlastic", { transparency = 0.42, tile = false }) }
	end,

	["odd/mirror"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local line = Shape.Outline.smooth({
			{ -0.5, 0.05 },
			{ 0, -0.05 },
			{ 0.5, 0.05 },
			{ 0.86, 0.6 },
			{ 0.8, 1.35 },
			{ 0.42, 1.86 },
			{ 0, 1.98 },
			{ -0.42, 1.86 },
			{ -0.8, 1.35 },
			{ -0.86, 0.6 },
		}, 5)
		local small = {}
		for n, point in line do
			small[n] = { point[1] * 0.86, 0.97 + (point[2] - 0.97) * 0.87 }
		end
		local rim = Shape.slab(line, 0.26, { puff = 0.5, rings = 3, colour = DEEP })
		local glass = Shape.slab(small, 0.12, { puff = 0.35, rings = 3, colour = WATER }):Move(0, 0, 0.12)
		-- Two strokes of light, and the foam it has brought up with it.
		glass:Add(Shape.tube({ { -0.52, 1.1, 0.24 }, { -0.36, 1.45, 0.25 }, { -0.14, 1.64, 0.24 } }, 0.045, {
			sides = 5,
			smooth = 3,
			cap = "round",
			colour = FOAM,
		}))
		glass:Add(Shape.ball(Vector3.new(0.12, 0.12, 0.06), 2):Paint(FOAM), -0.58, 0.9, 0.24)
		local foam = Shape.bunch({
			{ -0.62, 0.06, 0.05, 0.2, FOAM },
			{ -0.34, 0.02, 0.18, 0.24, WATER },
			{ 0, 0.02, 0.22, 0.22, FOAM },
			{ 0.32, 0.03, 0.16, 0.25, WATER },
			{ 0.62, 0.05, 0.05, 0.19, FOAM },
			{ 0.2, 0.02, -0.16, 0.24, FOAM },
			{ -0.24, 0.02, -0.16, 0.25, FOAM },
			{ 0.42, 1.98, 0, 0.1, FOAM },
			{ 0.6, 2.18, 0, 0.06, WATER },
		}, { detail = 3 })
		return Craft.pieces(
			Craft.toon(rim:Add(foam), { unit = 2, line = 0.035, strokes = 0, shade = 0.16 }),
			{ Craft.piece(glass, "SmoothPlastic", { reflectance = 0.12, tile = false }) }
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

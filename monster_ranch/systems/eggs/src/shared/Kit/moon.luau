-- The egg of the Moon: cut stone, craters, a vein of light. A ring and a pebble go around it (moon/egg_ring).
local Shell = require(script.Parent.Parent.Shell)

local kit = Shell.halves(
	"moon",
	{ inside = 0x9FC8FF, edge = 0xE9ECF5, material = "Limestone" },
	function(make)
		local Shape, c = make.Shape, make.colours
		local egg = Shell.body(Shape, { sides = 11, smooth = 1, tall = 1.06, colour = 0xD3D7E6 })
		return make.Craft.moon(egg, {
			unit = 3.4,
			craters = 5,
			crater = 0.12,
			crystals = 2,
			fine = 0.5,
			glow = c.third,
			seed = 3,
		})
	end
)

kit["moon/egg_ring"] = function(make)
	local Shape, c = make.Shape, make.colours
	local ring = Shape.lathe(
		{ { 2, -0.03 }, { 2.4, -0.03 }, { 2.4, 0.05 }, { 2, 0.05 }, { 2, -0.03 } },
		{ sides = 26, smooth = 1, colour = c.accent }
	)
	ring:Split(function(x, _, z)
		return 0.06 - math.abs(math.sqrt(x * x + z * z) - 2.2)
	end, 0x9A8FD0)
	local stone = Shape.ball(0.52, 2):Paint(0xD9DCE8):Lumps(0.07, 0.3, 4):Soft(12)
	ring:Add(stone, 2.2, 0, 0)
	ring:Add(stone:Clone():Scale(0.5), -1.7, 0.1, 1.5)
	return { make.Craft.piece(ring:Shade({ contact = 0.2 }), "SmoothPlastic") }
end

return kit

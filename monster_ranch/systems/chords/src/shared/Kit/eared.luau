--[[
	  chords/puddle     what a cloud leaves behind: 6 wide, on the ground, rings and drops that still jump
	  chords/cloudcap   a scrap of cloud that stays on a head: 1 wide, stands on the origin, front +z
]]
local WATER, LIGHT, FOAM, SHADE = 0x5FC4F2, 0xBDEBFF, 0xFFFFFF, 0xD9E6FF

return {
	["chords/puddle"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local pool, rim = Shape.new(), Shape.new()
		for n, lobe in
			{ { 0, 0, 4 }, { 1.7, 0.5, 2.2 }, { -1.6, 0.9, 2.4 }, { -0.7, -1.6, 2.1 }, { 1.2, -1.3, 1.8 } }
		do
			pool:Add(
				Shape.ball(Vector3.new(lobe[3], 0.22 + 0.01 * n, lobe[3] * 0.86), 3):Paint(WATER),
				lobe[1],
				0.02,
				lobe[2]
			)
		end
		for n, r in { 0.8, 1.45 } do
			local line = {}
			for i = 0, 18 do
				local a = i / 18 * 2 * math.pi
				line[i + 1] = { math.sin(a) * r, 0.14 - 0.01 * n, math.cos(a) * r * 0.86 }
			end
			rim:Add(Shape.tube(line, 0.045, { sides = 5, smooth = 1, colour = LIGHT }))
		end
		for n = 0, 5 do
			local a, r = n * 1.1 + 0.4, 1.9 + 0.35 * (n % 3)
			local size = 0.18 + 0.05 * (n % 3)
			rim:Add(
				Shape.ball(Vector3.new(size, size * 1.35, size), 2):Paint(LIGHT),
				math.sin(a) * r,
				0.3 + 0.24 * (n % 2),
				math.cos(a) * r * 0.86
			)
		end
		return Craft.pieces(
			{ Craft.piece(pool, "SmoothPlastic", { transparency = 0.2, reflectance = 0.12, tile = false }) },
			{ Craft.piece(rim, "SmoothPlastic", { transparency = 0.1, tile = false }) }
		)
	end,

	["chords/cloudcap"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local shape = Shape.ball(Vector3.new(0.8, 0.42, 0.74), 3):Paint(FOAM)
		shape:Move(0, 0.16, 0)
		for _, puff in
			{
				{ 0, 0.42, 0, 0.5 },
				{ 0.3, 0.28, 0.06, 0.4 },
				{ -0.3, 0.27, 0.04, 0.42 },
				{ 0.1, 0.26, 0.26, 0.36 },
				{ -0.12, 0.3, -0.24, 0.4 },
			}
		do
			shape:Add(
				Shape.ball(Vector3.new(puff[4], puff[4] * 0.86, puff[4]), 2):Paint(FOAM),
				puff[1],
				puff[2],
				puff[3]
			)
		end
		-- the tuft that will not lie down
		shape:Add(Shape.ball(Vector3.new(0.2, 0.26, 0.2), 2):Paint(SHADE):Turn(0, 0, -24), 0.12, 0.72, 0)
		shape:Add(Shape.ball(Vector3.new(0.12, 0.14, 0.12), 2):Paint(SHADE), 0.2, 0.86, 0)
		return Craft.toon(shape, { unit = 1, seed = 8 })
	end,
}

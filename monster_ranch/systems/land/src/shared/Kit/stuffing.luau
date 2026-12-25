-- What has come out of a burst seam of Plush and lies there like snow (client/Snow): heaps of cotton wool, flat below, all of soft lumps.
-- About eight studs across and three high, their foot at 0.
local TOP, FOLD, FOOT = 0xFBF8FC, 0xC9CFF2, 0xE3D2EC

local HEAPS = {
	{ { 0, 0.9, 0, 2.3 }, { 2.3, 0.5, 0.7, 1.8 }, { -2.1, 0.6, 0.9, 1.9 }, { 0.5, 0.4, -2.2, 1.8 } },
	{ { 0.7, 0.8, 0.3, 2.2 }, { -1.7, 1.1, -0.4, 2.1 }, { 2.9, 0.2, -0.9, 1.4 }, { -0.4, 0.3, 2.3, 1.6 } },
	{ { 0, 0.5, 0, 2.1 }, { 1.9, 0.3, 1.1, 1.7 }, { -1.8, 0.3, -1, 1.7 } },
}

-- Only what one can see: nothing of it that lies on the ground.
local function without(shape: any): any
	local kept = 0
	for i = 1, #shape.f / 3 do
		local high = false
		for k = 1, 3 do
			high = high or shape.y[shape.f[3 * i - 3 + k]] > 0.12
		end
		if high then
			kept += 1
			for k = 1, 3 do
				shape.f[3 * kept - 3 + k], shape.c[3 * kept - 3 + k] =
					shape.f[3 * i - 3 + k], shape.c[3 * i - 3 + k]
			end
			shape.k[kept], shape.g[kept], shape.o[kept] = shape.k[i], shape.g[i], shape.o[i]
		end
	end
	for i = #shape.f / 3, kept + 1, -1 do
		for k = 3, 1, -1 do
			shape.f[3 * i - 3 + k], shape.c[3 * i - 3 + k] = nil, nil
		end
		shape.k[i], shape.g[i], shape.o[i] = nil, nil, nil
	end
	return shape
end

local function heap(lumps: { { number } }): any
	return function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local out = Shape.bunch(lumps, { detail = 1, colour = TOP })
		out:Warp(function(x, y, z)
			return x, math.max(y, -0.3 + 0.1 * y), z
		end)
		out:Paint(function(x, y, z)
			-- how deep it lies between two lumps
			local near, second = math.huge, math.huge
			for _, l in lumps do
				local d = math.sqrt((x - l[1]) ^ 2 + (y - l[2]) ^ 2 + (z - l[3]) ^ 2) - l[4]
				if d < near then
					near, second = d, near
				else
					second = math.min(second, d)
				end
			end
			local fold = math.clamp(1 - (second - near) / 0.7, 0, 1)
			return mix(mix(TOP, FOLD, 0.75 * fold), FOOT, math.clamp(0.9 - y, 0, 0.8))
		end)
		return { make.Craft.piece(without(out):Soft(180), "Plaster") }
	end
end

return {
	["plush/stuffing_1"] = heap(HEAPS[1]),
	["plush/stuffing_2"] = heap(HEAPS[2]),
	["plush/stuffing_3"] = heap(HEAPS[3]),
}

-- What the rain leaves behind (client/Rain): puddles, 8 wide at scale 1, thin as paint, the ground at 0. The sky lies in them: pale in the
-- middle, deep at the rim, two drawn strokes of light and a dark wet edge around it.
local cos, sin, pi = math.cos, math.sin, math.pi

local RIM, DEEP, PALE, LIGHT = 0x3A6E86, 0x4C9FCB, 0xA9E4F2, 0xF4FDFF

local function puddle(seed: number, long: number): any
	return function(make)
		local Shape = make.Shape
		local function edge(a: number): number
			return 4
				* (1 + 0.13 * sin(2 * a + seed) + 0.07 * sin(3 * a + seed * 2.3) + 0.03 * sin(5 * a + seed))
		end
		local wet = Shape.sheet(8, 8, {
			cells = { 24, 3 },
			colour = PALE,
			soft = 180,
			at = function(u, v)
				local a, r = -u * 2 * pi, v ^ 0.8
				local far = edge(a) * r
				return cos(a) * far * long, 0.1 * (1 - r ^ 4) + 0.02, sin(a) * far
			end,
		})
		wet:Paint(function(x, _, z)
			local r = math.sqrt((x / long) ^ 2 + z * z) / edge(math.atan2(z, x / long))
			return if r > 0.93 then RIM else Shape.Colour.mix(PALE, DEEP, math.clamp((r - 0.25) / 0.6, 0, 1))
		end)
		local strokes = Shape.new()
		for _, row in { { 0.62, 3.7, 0.95, 0.34 }, { 0.44, 4, 0.55, 0.24 } } do -- how far out, where, how long, how wide
			strokes:Add(Shape.sheet(1, 1, {
				cells = { 6, 1 },
				colour = LIGHT,
				soft = 180,
				at = function(u, v)
					local a = row[2] - (u - 0.5) * row[3]
					local wide = row[4] * sin(math.clamp(u, 0.04, 0.96) * pi)
					local far = edge(a) * row[1] + (v - 0.5) * wide
					return cos(a) * far * long, 0.13, sin(a) * far
				end,
			}))
		end
		return {
			make.Craft.piece(wet, "SmoothPlastic", { reflectance = 0.22, tile = false }),
			make.Craft.piece(strokes, "SmoothPlastic", { tile = false }),
		}
	end
end

return {
	["toon/rain_puddle_1"] = puddle(0.7, 1.25),
	["toon/rain_puddle_2"] = puddle(2.9, 0.95),
	["toon/rain_puddle_3"] = puddle(4.4, 1.5),
}

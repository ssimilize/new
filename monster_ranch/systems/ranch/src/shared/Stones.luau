--[[
	Stones: where the stepping stones lie, in the frame of the plot. The recipe `toon/paths` is built from it, and the tune a
	player walks is read from it.

		Stones -> { { { x, z }, ... } }     one list for each path, in walking order
]]
local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)

local STEP = 4.3

local pad, pile = Ranch.PAD, Ranch.PILE
local PATHS = {
	{ { 0, -57 }, { 9, -49 }, { 32, -46 }, { 41, -32 }, { pad.X, pad.Z - 8 } },
	{ { pad.X - 8, pad.Z + 5 }, { 24, 21 }, { pile.X + 3, pile.Z - 14 } },
	{ { 19, 23 }, { 2, 12 }, { -14, 4 }, { -27, -3 } },
	{ { -9, 8 }, { -17, 20 }, { -23, 27 } },
}

local Stones = {}
for index, points in PATHS do
	local out = {}
	local last
	for i = 1, #points - 1 do
		local a, b = points[math.max(1, i - 1)], points[i]
		local c, d = points[i + 1], points[math.min(#points, i + 2)]
		for step = 0, 30 do
			-- Even steps along a soft line.
			local t = step / 30
			local function mix(k: number): number
				return b[k]
					+ (c[k] - a[k]) / 2 * t
					+ (a[k] - 2.5 * b[k] + 2 * c[k] - d[k] / 2) * t * t
					+ ((d[k] - a[k]) / 2 + 1.5 * (b[k] - c[k])) * t * t * t
			end
			local x, z = mix(1), mix(2)
			if not last or (x - last[1]) ^ 2 + (z - last[2]) ^ 2 > STEP ^ 2 then
				local side = if #out % 2 == 1 then 0.8 else -0.8
				local tx, tz = c[1] - b[1], c[2] - b[2]
				local long = math.sqrt(tx * tx + tz * tz)
				table.insert(out, { x - tz / long * side, z + tx / long * side })
				last = { x, z }
			end
		end
	end
	Stones[index] = out
end

return Stones

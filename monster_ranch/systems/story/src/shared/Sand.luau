--!strict
--[[
	Sand: the floor of Whale Bay without its sea, as a form: soft mounds, flat around the plug hole, and up to the shore at the rim. The
	picture (Kit/bay) and her feet (client/Bay, Mount:Floor) go by the same numbers.

	  Sand.WIDE                          studs from the middle of the bay to the rim
	  Sand.height(x, z) -> studs         over the floor; x, z from the middle of the bay
	  Sand.HOLE  { x, z }                the plug hole, from there
	  Sand.TRACK { { x, z, turn } }      the shoes of the thief, from the hole up to his bathtub: left, right, left ..
]]

local WIDE, FLAT = 142, 36
local HOLE = { x = 0, z = -49 } -- Config.JELLY: HOLE less BAY
local MOUNDS = { -- x, z, how wide, how high
	{ -94, -26, 42, 5 },
	{ 98, -30, 44, 6 },
	{ 62, -92, 28, 3 },
	{ -56, -96, 26, 2.6 },
}

local Sand = { WIDE = WIDE, HOLE = HOLE, TRACK = {} :: { { number } } }

function Sand.height(x: number, z: number): number
	local high = 0
	for _, m in MOUNDS do
		local d = ((x - m[1]) ^ 2 + (z - m[2]) ^ 2) / (m[3] * m[3])
		if d < 1 then
			high += m[4] * (1 - d) ^ 2
		end
	end
	local out = math.clamp((math.sqrt(x * x + z * z) - 112) / (WIDE - 112), 0, 1)
	local far = math.clamp((math.sqrt((x - HOLE.x) ^ 2 + (z - HOLE.z) ^ 2) - 14) / (FLAT - 14), 0, 1)
	return (high + 2.4 * out * out) * far * far
end

do
	local x0, z0, x1, z1 = -16, -52, -136, -40
	local dx, dz = x1 - x0, z1 - z0
	local long = math.sqrt(dx * dx + dz * dz)
	local turn = math.atan2(dx, dz)
	for i = 0, 15 do
		local k, side = i / 15, if i % 2 == 0 then -1 else 1
		-- He staggers: what he carries is a sea.
		local sway = 5 * math.sin(k * 9) + side * 3.4
		Sand.TRACK[i + 1] =
			{ x0 + dx * k - dz / long * sway, z0 + dz * k + dx / long * sway, turn + side * 0.16 }
	end
end

return Sand

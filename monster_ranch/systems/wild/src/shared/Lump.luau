--!strict
--[[
	Lump: the form of somebody under a blanket, for the recipe that sews it (Kit) and for the client that ties its knots.
	Stands on the origin, front +z. About 8 wide, 9 long and 4.4 tall at scale 1.

		Lump.skin(a, y) -> x, y, z        a point of the wool: a = angle, 0 = the front; y = 0 at the hem .. Lump.HIGH on its back
		Lump.knot(n, of) -> CFrame        where the n-th of so many knots sits on the cord, looking outward
		Lump.FEET                         where its two feet look out: { x, y, z, turn }
]]

local Lump = { HIGH = 4.4, CORD = 1.75 }

local EDGE =
	{ { 0, 4.05 }, { 0.5, 3.72 }, { 1.4, 3.42 }, { 2.4, 3.05 }, { 3.3, 2.35 }, { 4, 1.35 }, { 4.4, 0 } } -- height, how wide

local function wide(y: number): number
	for n = 2, #EDGE do
		local a, b = EDGE[n - 1], EDGE[n]
		if y <= b[1] then
			local k = (y - a[1]) / (b[1] - a[1])
			return a[2] + (b[2] - a[2]) * k
		end
	end
	return 0
end

function Lump.skin(a: number, y: number): (number, number, number)
	local low = 1 - y / Lump.HIGH
	-- Folds: deep at the hem, gone on its back. In front the wool lies over two feet.
	local r = wide(y) * (1 + low * (0.055 * math.cos(9 * a + 0.6) + 0.03 * math.cos(5 * a - 1)))
	local x, z = math.sin(a) * r, math.cos(a) * r * 1.12
	-- A back behind, a head in front, and between them a dip.
	local k = math.clamp(z / 3.4, -1, 1)
	local tall = 1 - 0.16 * k - 0.2 * math.exp(-((z - 0.7) / 0.9) ^ 2)
	return x * (1 - 0.1 * k), y * tall, z
end

function Lump.knot(n: number, of: number): CFrame
	local half = math.min(1.9, 0.115 * of)
	local a = if of > 1 then -half + 2 * half * (n - 1) / (of - 1) else 0
	local x, y, z = Lump.skin(a, Lump.CORD)
	local out = Vector3.new(math.sin(a), 0, math.cos(a))
	local at = Vector3.new(x, y, z) + out * 0.24
	return CFrame.lookAt(at, at - out) -- its front (+z) outward
end

Lump.FEET = { { -1.25, 0.62, 4.35, -0.2 }, { 1.2, 0.55, 4.45, 0.24 } }

return Lump

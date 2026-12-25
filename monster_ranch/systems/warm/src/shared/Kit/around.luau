--[[
	What is around the small cold kitten: her blanket (in the units of her body, shared/Form), and later what lies on the square.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)
local Form = require(script.Parent.Parent.Form) :: any
local Skin = require(Systems.Dusk.Skin) :: any
local Wood = require(Systems.Dusk.Wood) :: any

local clamp, sin, cos, sqrt, abs = math.clamp, math.sin, math.cos, math.sqrt, math.abs

local CLOTH, BAND, PATCH, THREAD = 0x5E93A8, 0xF3E3C4, 0xE58773, 0xFFF6E0

-- It lies round her like a tent: over her shoulders, out to the ground, a corner behind her. Held together under her chin.
local DRAPE = Skin.field({
	{ 0, 14, -4, 21 },
	{ 0, 30, 0, 15.5 },
	{ 0, 40, 1, 10.5 },
	{ -17, 6, 1, 16 },
	{ 17, 6, 1, 16 },
	{ 0, 3, -17, 17 },
	{ -10, 30, 5, 9.4 },
	{ 10, 30, 5, 9.4 },
	{ -14, 14, 10, 10 },
	{ 14, 14, 10, 10 },
	{ -17, 2, 12, 9 },
	{ 17, 2, 12, 9 },
}, 7)

-- How far above its lower edge, which lies in waves on the ground.
local function above(x: number, y: number, z: number): number
	local a = math.atan2(x, z)
	return y - (2.4 + 1.5 * sin(a * 9 + 0.6) + 0.9 * sin(a * 4 + 1))
end

-- Above 0: here is cloth. In front it is open like a tent, closed at the top.
local function cloth(x: number, y: number, z: number): number
	local gap = 1.4 + math.max(0, 40 - y) * 0.5 + 0.8 * sin(y * 0.35 + (if x > 0 then 1 else 0))
	return math.min(above(x, y, z), 46 - y, if z > 0 then abs(x) - gap else 99)
end

local function folds(x: number, y: number, z: number): number
	local a = math.atan2(x, z)
	return sin(a * 12 + 0.7 * sin(a * 5)) * clamp((36 - y) / 24, 0, 1)
end

local function blanket(make)
	local Shape = make.Shape
	local out = Skin.make(Shape, DRAPE, { detail = 15, centre = { 0, 18, 0 }, reach = 50, colour = CLOTH })
	-- three patches somebody has sewn on
	local function square(cx: number, cy: number, cz: number, r: number, turn: number): any
		local flat = sqrt(cx * cx + cz * cz)
		return function(x, y, z)
			if x * cx + z * cz < 0 then
				return -9
			end
			local along, up = (x * cz - z * cx) / flat, y - cy
			local u, v = along * cos(turn) - up * sin(turn), along * sin(turn) + up * cos(turn)
			-- a square with round corners
			return r - (abs(u) ^ 5 + abs(v) ^ 5) ^ 0.2
		end
	end
	local sewn = {
		{ square(24, 21, 9, 5.8, 0.2), PATCH },
		{ square(-22, 24, -4, 5, -0.25), 0xF2C15B },
		{ square(6, 27, -20, 5.4, 0.3), 0xB9D9A0 },
	}
	for _, one in sewn do
		out:Split(one[1], function()
			return one[2]
		end)
	end
	out:Split(cloth, function(_, _, _, _, _, _, old)
		return old
	end)
	Skin.smooth(out, DRAPE, 1.2)
	local hems, seams = out:Trace(cloth), {}
	for _, one in sewn do
		for _, line in out:Trace(one[1]) do
			table.insert(seams, line)
		end
	end
	local function fold(x: number, y: number, z: number): (number, number, number)
		local d = 1 + 0.045 * folds(x, y, z)
		return x * d, y, z * d
	end
	out = Wood.cull(out, function(x, y, z)
		return cloth(x, y, z) < -0.02
	end)
	local function lay(points: { any }, every: number): { { number } }
		local list = {}
		for i = 1, #points, every do
			table.insert(list, { points[i][1], points[i][2], points[i][3] })
		end
		return list
	end
	Wood.lit(out, { deep = 0.5, calm = 0.6 })
	-- folds: what lies deeper is darker
	out:Paint(function(x, y, z, _, _, _, old)
		return Shape.Colour.mix(old, 0x2D4A6B, clamp(-folds(x, y, z), 0, 1) * 0.28)
	end)
	for _, one in hems do
		if #one.points > 8 then
			local hem = Shape.tube(
				lay(one.points, 3),
				0.9,
				{ sides = 6, smooth = 1, closed = one.closed, colour = BAND }
			)
			out:Add(Wood.lit(hem, { deep = 0.4 }))
		end
	end
	for _, one in seams do
		local points = one.points
		for i = 1, #points - 1, 3 do
			local p = points[i]
			if cloth(p[1], p[2], p[3]) > 0.5 then
				local nx, ny, nz = p[4] or 0, p[5] or 0, p[6] or 0
				local stitch =
					Shape.ball(Vector3.new(1.5, 0.7, 0.7), 1):Paint(THREAD):Soft(180):Turn(0, i * 40, 20)
				out:Add(stitch, p[1] + nx * 0.2, p[2] + ny * 0.2, p[3] + nz * 0.2)
			end
		end
	end
	out:Warp(fold)
	return Wood.with(make, out)
end

return Far.Recipes({
	["warm/blanket"] = { landmark = true, make = blanket },
}, {}, {})

--!native
--[[
	Dojo: the training suit of set limitbreaker as numbers, for the three pieces that lie over each other: the jacket, the trousers
	under it and the rope around both.

		Dojo.ROWS                       the jacket from above to below: { y, half wide, front, back }
		Dojo.WAIST                      height of the rope
		Dojo.form(w, grow?) -> Field    the jacket as a body
		Dojo.hang(w) -> bind            both hang from it. In front a place follows her thigh just so far that it lies on top of it, and what
		                                lies farther out ends up farther out: the thigh never comes through the flaps. Below, each leg of
		                                the trousers goes with its own leg, from the knee down with the shin
		Dojo.on(form, x, y, side) -> Vector3    the place on a body before (side = -1) or behind (1) the point x, y
]]
local Dojo = {}

local V = Vector3.new
local clamp, max, min = math.clamp, math.max, math.min

Dojo.WAIST = 1.94
Dojo.ROWS = {
	{ 3.03, 0.335, 0.315, 0.325 },
	{ 2.94, 0.425, 0.385, 0.37 },
	{ 2.8, 0.49, 0.44, 0.405 },
	{ 2.56, 0.52, 0.48, 0.43 },
	{ 2.32, 0.52, 0.48, 0.435 },
	{ 2.1, 0.505, 0.455, 0.425 },
	{ 1.94, 0.5, 0.44, 0.42 },
	{ 1.8, 0.575, 0.505, 0.5 },
	{ 1.66, 0.65, 0.57, 0.575 },
	{ 1.62, 0.668, 0.585, 0.59 },
}

function Dojo.form(w: any, grow: number?): any
	local rows, more = {}, grow or 0
	for i = #Dojo.ROWS, 1, -1 do
		local r = Dojo.ROWS[i]
		table.insert(rows, { r[1], r[2] + more, r[3] + more, r[4] + more })
	end
	return w.Field.column(rows, 0.02)
end

function Dojo.on(form: any, x: number, y: number, side: number): Vector3
	local a, b = 0, 1.2
	for _ = 1, 18 do
		local m = (a + b) / 2
		if form(x, y, m * side) < 0 then
			a = m
		else
			b = m
		end
	end
	return V(x, y, a * side)
end

local function soft(a: number, b: number, t: number): number
	t = clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

function Dojo.hang(w: any): any
	local index = w.Figure.INDEX
	local root, waist = index.root, index.waist
	return function(x: number, y: number, z: number, out: { number }): number
		local chest = soft(1.88, 2.36, y)
		local d = max(-z, 0.05)
		-- The upper side of a lifted thigh; a cloth farther out lies as much higher.
		local lap = 1.99 + 0.9 * clamp(d - 0.42, -0.12, 0.2)
		local run, sit = 1.8 + 0.342 * (y - 1.8) + 0.94 * d, 1.8 + d
		local front = 0
		if lap > y then
			front = max(
				if run > lap then (lap - y) / (run - y) else 1,
				if sit > lap + 0.06 then (lap + 0.06 - y) / (sit - y) else 1
			)
		end
		front = min(front, 0.96) * soft(0, 0.12, 1.9 - y)
		local ahead, behind = soft(0.08, 0.36, -z), soft(0.08, 0.36, z)
		local legs = ahead * front
			+ behind * 0.72 * soft(1.78, 1.4, y)
			+ (1 - ahead - behind) * 0.82 * soft(1.88, 1.5, y)
		legs += (1 - legs) * soft(1.46, 1.08, y)
		local reach = 0.32 - 0.29 * soft(1.56, 1.4, y)
		local right = soft(-reach, reach, x)
		-- In front the knee stays with the thigh: what lies on it is not pulled long when she bends it.
		local down = 0.27 * soft(0.12, -0.12, z)
		local shin = soft(1.2 - down, 0.86 - down * 0.8, y)
		out[1], out[2] = root, (1 - legs) * (1 - chest)
		out[3], out[4] = waist, (1 - legs) * chest
		out[5], out[6] = index.righthip, legs * right * (1 - shin)
		out[7], out[8] = index.lefthip, legs * (1 - right) * (1 - shin)
		out[9], out[10] = index.rightknee, legs * right * shin
		out[11], out[12] = index.leftknee, legs * (1 - right) * shin
		return 6
	end
end

return Dojo

--!native
--[[
	Paw: the print of a paw as a rule, one large pad and four toes, and rolls of fleece with a bumpy outline (set pawcorps: the corps
	that washes giants).

		Paw.print(size) -> fn(u, v) -> studs       above 0 inside; u to its right, v to its toes, `size` = how broad it is (as high)
		Paw.fleece(many, deep, turn?) -> wave      for `wave` of Loft: so many round bumps around, as deep as that share of the radius
		Paw.curls(w, list, wide) -> rule           small round bows that make fleece of a plain form: list = { { u, v, turn } } for
		                                           a rule fn(u, v): each a bow open below, turned by degrees
]]
local Paw = {}

local abs, max, min, sqrt, cos, sin = math.abs, math.max, math.min, math.sqrt, math.cos, math.sin

local function egg(u: number, v: number, x: number, y: number, a: number, b: number, turn: number): number
	local c, s = cos(turn), sin(turn)
	local p, q = ((u - x) * c + (v - y) * s) / a, ((v - y) * c - (u - x) * s) / b
	return (1 - sqrt(p * p + q * q)) * min(a, b)
end
local function meet(a: number, b: number, k: number): number
	local h = max(k - abs(a - b), 0) / k
	return max(a, b) + h * h * k / 4
end

function Paw.print(size: number): (number, number) -> number
	return function(x, y)
		local u, v = abs(x) / size, y / size
		if u > 0.8 or abs(v) > 0.8 then
			return -0.2 * size
		end
		local pad = meet(egg(u, v, 0, -0.13, 0.22, 0.19, 0), egg(u, v, 0.15, -0.25, 0.145, 0.125, 0.3), 0.1)
		local toes =
			max(egg(u, v, 0.385, 0.1, 0.108, 0.15, 0.42), egg(u, v, 0.148, 0.335, 0.115, 0.165, 0.12))
		return max(pad, toes) * size
	end
end

function Paw.fleece(many: number, deep: number, turn: number?): any
	local at = math.rad(turn or 0)
	return function(degrees: number): number
		return 1 + deep * (abs(cos(math.rad(degrees) * many / 2 + at)) ^ 0.7 - 0.6)
	end
end

function Paw.curls(w: any, list: { any }, wide: number): (number, number) -> number
	local rows = {}
	for i, one in list do
		local a, r = math.rad(one[3] or 0), one[4] or 0.045
		local way, sizes = {}, {}
		for k = 0, 5 do
			local b = a + math.rad(-20 + 44 * k)
			way[k + 1] = Vector3.new(one[1] + cos(b) * r, one[2] + sin(b) * r, 0)
			sizes[k + 1] = wide * (0.35 + 0.65 * sin(math.pi * (k + 0.5) / 6))
		end
		rows[i] = { way, sizes, true }
	end
	local field = w.Cut.strokes(rows)
	return function(u, v)
		return field(u, v, 0)
	end
end

return Paw

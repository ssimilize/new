--!native
--[[
	Grump: a round red rubber stamp with a grumpy little face: what a teacher prints on a slip of someone who came too late.

		Grump.paint(w, shape, to, r, red, paper)     to(x, y, z) -> u, v in studs from the middle of the stamp (v up), or nil where it
		                                             does not lie. From afar only the round spot is there
]]
local Grump = {}

local V = Vector3.new

function Grump.paint(w: any, shape: any, to: any, r: number, red: number, paper: number)
	local function on(rule: (number, number) -> number): any
		return function(x, y, z)
			local u, v = to(x, y, z)
			return if u then rule(u, v) else -0.3
		end
	end
	w.Cut.split(
		shape,
		on(function(u, v)
			-- (Printed by hand: its edge is not quite round.)
			local a = math.atan2(v, u)
			return r * (1 + 0.022 * math.sin(a * 5 + 1) + 0.016 * math.sin(a * 9)) - math.sqrt(u * u + v * v)
		end),
		red
	)
	if w.far then
		return
	end
	w.Cut.split(
		shape,
		on(function(u, v)
			return r * 0.035 - math.abs(math.sqrt(u * u + v * v) - r * 0.84)
		end),
		paper
	)
	local list = {}
	for side = -1, 1, 2 do
		-- A brow that comes down to the middle, an eye half below it.
		table.insert(list, {
			{
				V(side * 0.56 * r, 0.44 * r, 0),
				V(side * 0.33 * r, 0.32 * r, 0),
				V(side * 0.1 * r, 0.13 * r, 0),
			},
			{ 0.05 * r, 0.085 * r, 0.075 * r },
			true,
		})
		table.insert(list, {
			{ V(side * 0.33 * r, 0.06 * r, 0), V(side * 0.33 * r, -0.05 * r, 0) },
			{ 0.105 * r, 0.105 * r },
			true,
		})
	end
	local mouth, sizes = {}, {}
	for i = 0, 6 do
		local t = i / 6 * 2 - 1
		mouth[i + 1] = V(t * 0.34 * r, (-0.31 - 0.22 * t * t) * r, 0)
		sizes[i + 1] = (0.085 - 0.03 * t * t) * r
	end
	table.insert(list, { mouth, sizes, true })
	local face = w.Cut.strokes(list)
	w.Cut.split(
		shape,
		on(function(u, v)
			return face(u, v, 0)
		end),
		paper
	)
end

return Grump

--!native
--[[
	Arm: where the cloth of the body ends and the sleeve begins, as the sheets draw it: one even line around the armhole.

		local arm = Arm.make(w, { trunk = { { y, wide, front, back } } (the rows of the trunk), long = 0.9, r = 0.226, r2 = 0.18,
		                          soft = 0.07, off = 0.05 })
			long, r, r2     of the sleeve: length, radius at the shoulder and at its end
			sleeve          instead of these: a Field in the space of the arm (0 at the shoulder, down is -y): a wide sleeve
			off             so far from the crease, on the trunk, lies the line, farther lower down: her arm hangs over it
		arm.form            trunk and both sleeves as one Field;      arm.trunk, arm.right: its parts
		arm.hole(x, y, z)   studs on the cloth to the line, above 0 on the trunk
		arm.down(x, y, z)   studs down the arm from the shoulder; and the place in the space of the right arm
]]
local Arm = {}

local V = Vector3.new
local abs, sqrt, max, clamp = math.abs, math.sqrt, math.max, math.clamp

function Arm.make(w: any, o: any): any
	local Field = w.Field
	local bind = w.Figure.bind("rightshoulder")
	local back = bind:Inverse()
	local rows = o.trunk
	local trunk = Field.column(rows, 0.06)
	local right = Field.put(
		o.sleeve or Field.rod({ 0, 0.02, 0 }, { 0, -(o.long or 0.9), 0 }, o.r or 0.226, o.r2 or 0.18),
		bind
	)
	local off = o.off or 0.05
	-- How wide and how deep the trunk is there.
	local function size(y: number, z: number): (number, number)
		local i = 2
		while i < #rows and rows[i][1] < y do
			i += 1
		end
		local p, q = rows[i - 1], rows[i]
		local t = clamp((y - p[1]) / (q[1] - p[1]), 0, 1)
		local k = if z < 0 then 3 else 4
		return p[2] + (q[2] - p[2]) * t, p[k] + (q[k] - p[k]) * t
	end
	local arm =
		{ trunk = trunk, right = right, form = Field.join(o.soft or 0.07, trunk, right, Field.flip(right)) }
	function arm.down(x: number, y: number, z: number): (number, Vector3)
		local p = back * V(abs(x), y, z)
		return -p.Y, p
	end
	function arm.hole(x: number, y: number, z: number): number
		x = abs(x)
		local down, p = -1, nil
		if x > 0.3 then
			down, p = arm.down(x, y, z)
		end
		if not p then
			return 0.3
		end
		local f = right(x, y, z) - trunk(x, y, z)
		-- Where the two skins run beside each other this grows slowly: in studs on the cloth it is more.
		local out = bind:VectorToWorldSpace(V(p.X, if down < 0 then p.Y else 0, p.Z))
		local wide, deep = size(y, z)
		local nx, nz = x / (wide * wide), z / (deep * deep)
		local both = (out.X * nx + out.Z * nz) / max(out.Magnitude * sqrt(nx * nx + nz * nz), 1e-6)
		f /= max(sqrt(max(1 - both * both, 0)), 0.3)
		return max(0.06 - down, f - off - 0.045 * clamp((2.75 - y) / 0.35, 0, 1))
	end
	return arm
end

return Arm

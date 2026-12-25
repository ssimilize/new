--!native
--[[
	Foot: how a big shoe goes with the leg. By height alone ("limb") the upper half of a high toe goes with the shin and sinks into
	the lower one when she crouches or kicks: here the whole front goes with the foot, only the shaft above the heel with the shin.

		Foot.bind(w, { ankle = 0.43, soft = 0.13, toe = 0.33, reach = 0.4 }) -> bind
			ankle = height where shin and foot take turns at the heel; toe = how much higher that lies `reach` studs in front
		w:Put(boot, { on = "leg", at = w.Figure.bind("righthip"):Inverse(), bind = Foot.bind(w), ... })     the shoe cut in the space of
		the hero, never nearer to the middle than its own ink: the leg is told by x
		Foot.apart(shape, line, at?) -> shape      presses flat what comes nearer to the middle than that; at = its place in the
		                                           space of the hero, when it was not cut there
		Foot.mark(w, { y = 0, colour, wide = 0.04, strokes = { { x, z, x, z } }, dots = { { x, z, r } }, at = 0.375 }) -> shape
			a drawing under the sole, hardly thicker than paint: when she flies, her soles are what one sees most of her. Up in the
			drawing is +z, the heel; it is put on without a line (line = false). Cut.split misses it there: the sole is one large face
]]
local Foot = {}

function Foot.bind(w: any, o: any?): any
	local want = o or {}
	local ankle, wide, toe, reach = want.ankle or 0.43, want.soft or 0.13, want.toe or 0.33, want.reach or 0.4
	local soft, index = w.Bind.soft, w.Figure.INDEX
	return function(x: number, y: number, z: number, out: { number }): number
		local side = if x > 0 then "right" else "left"
		local foot = soft(-wide, wide, ankle + toe * soft(0, reach, -z) - y)
		out[1], out[2], out[3], out[4] = index[side .. "knee"], 1 - foot, index[side .. "ankle"], foot
		return 2
	end
end

function Foot.apart(shape: any, line: number, at: CFrame?): any
	local place = at or CFrame.identity
	local back = place:Inverse()
	local function press(one: any, least: number): any
		for i = 1, #one.x do
			local p = place * Vector3.new(one.x[i], one.y[i], one.z[i])
			if p.X < least then
				local q = back * Vector3.new(least, p.Y, p.Z)
				one.x[i], one.y[i], one.z[i] = q.X, q.Y, q.Z
			end
		end
		return one
	end
	local hull = shape._hull
	if hull then
		-- (A shape that makes its own ink: that is pressed as well.)
		shape._hull = function(thick: number): any
			return press(hull(thick), 0.006)
		end
	end
	return press(shape, line + 0.008)
end

function Foot.mark(w: any, o: any): any
	local shape = w.Shape.new()
	local owner = shape:Part("lathe")
	local y, half, middle = (o.y or 0) - 0.006, (o.wide or 0.04) / 2, o.at or 0
	local function vertex(x: number, z: number): number
		return shape:Vertex(middle + x, y, z)
	end
	for _, one in o.strokes or {} do
		local dx, dz = one[3] - one[1], one[4] - one[2]
		local long = math.max(math.sqrt(dx * dx + dz * dz), 1e-4)
		dx, dz = dx / long * half, dz / long * half
		-- (As far over its ends as it is wide, so that corners close.)
		local a = vertex(one[1] - dx - dz, one[2] - dz + dx)
		local b = vertex(one[1] - dx + dz, one[2] - dz - dx)
		local c = vertex(one[3] + dx + dz, one[4] + dz - dx)
		local d = vertex(one[3] + dx - dz, one[4] + dz + dx)
		shape:Quad(a, b, c, d, o.colour, 0.2, owner)
	end
	for _, one in o.dots or {} do
		local ring = {}
		for i = 1, 8 do
			local a = 2 * math.pi * i / 8
			ring[i] = vertex(one[1] + one[3] * math.sin(a), one[2] + one[3] * math.cos(a))
		end
		for i = 2, 7 do
			shape:Triangle(ring[1], ring[i + 1], ring[i], o.colour, 0.2, owner)
		end
	end
	return shape
end

return Foot

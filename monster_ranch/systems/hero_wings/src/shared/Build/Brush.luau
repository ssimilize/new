--!native
--!optimize 2
--[[
	Brush: a fluffy tail with a painted end: fox, wolf, squirrel, a brush full of paint. The way of the tail lies in one plane.

		Brush.make({ path, wide, deep?, sides, rings, colour, tip = colour of the end?, from = 0.62 where the end begins (share
		             of the way), teeth = 5, bite = 0.16 how far the teeth reach, lean = 14 degrees they are blown aside,
		             shade = colour of the shade of `colour`? (without: the usual one), under = 0.3 how far down it begins,
		             pair = true when it is put mirrored as well }) -> { shape, near, long }
		    near(x, y, z) -> t, degrees, way from the middle line in studs, height over it     where a place lies on the tail
		The teeth of flame and the shade on the under side are cut into the picture of the piece, so they are crisp with few
		triangles; every corner carries its place on the tail (Sweep, `place`), so they run evenly around a bend too.
]]
local Sweep = require(script.Parent.Sweep)

type Any = any

local Brush = {}

function Brush.make(w: Any, o: Any): Any
	local shape, soft = Sweep.make({
		path = o.path,
		wide = o.wide,
		deep = o.deep,
		sides = o.sides,
		rings = o.rings,
		fine = o.fine,
		ends = { 1, 0 },
		colour = o.colour,
		place = true,
	})
	-- The middle line in even steps.
	local STEPS = 15
	local sum = { 0 }
	for i = 2, #soft do
		sum[i] = sum[i - 1] + (soft[i] - soft[i - 1]).Magnitude
	end
	local long = sum[#soft]
	local line, at = {}, 1
	for i = 0, STEPS do
		local goal = long * i / STEPS
		while at < #soft - 1 and sum[at + 1] < goal do
			at += 1
		end
		line[i + 1] = soft[at]:Lerp(soft[at + 1], (goal - sum[at]) / math.max(sum[at + 1] - sum[at], 1e-6))
	end
	-- The plane it bends in.
	local plane: Vector3 = (line[STEPS // 2 + 1] - line[1]):Cross(line[STEPS + 1] - line[STEPS // 2 + 1])
	plane = if plane.Magnitude > 1e-3 then plane.Unit else Vector3.xAxis
	-- Asked for every point of the picture, so in plain numbers, and the last answer is kept: colour and shade ask the same.
	local many = #line - 1
	local px, py, pz = table.create(many, 0), table.create(many, 0), table.create(many, 0)
	local dx, dy, dz, over =
		table.create(many, 0), table.create(many, 0), table.create(many, 0), table.create(many, 0)
	local ux, uy, uz = table.create(many, 0), table.create(many, 0), table.create(many, 0)
	for i = 1, many do
		local step = line[i + 1] - line[i]
		local up = step.Unit:Cross(plane)
		px[i], py[i], pz[i] = line[i].X, line[i].Y, line[i].Z
		dx[i], dy[i], dz[i], over[i] = step.X, step.Y, step.Z, 1 / step:Dot(step)
		ux[i], uy[i], uz[i] = up.X, up.Y, up.Z
	end
	local nx, ny, nz = plane.X, plane.Y, plane.Z
	local pair = o.pair
	local lx, ly, lz, lt, ld, lf, lh = math.huge, 0, 0, 0, 0, 0, 0
	local function near(x: number, y: number, z: number): (number, number, number, number)
		if pair and x < 0 then
			x = -x
		end
		if x == lx and y == ly and z == lz then
			return lt, ld, lf, lh
		end
		local best, t, ox, oy, oz, at_ = math.huge, 0, 0, 0, 0, 1
		for i = 1, many do
			local ax, ay, az = x - px[i], y - py[i], z - pz[i]
			local s = (ax * dx[i] + ay * dy[i] + az * dz[i]) * over[i]
			s = if s < 0 then 0 elseif s > 1 then 1 else s
			ax, ay, az = ax - dx[i] * s, ay - dy[i] * s, az - dz[i] * s
			local far = ax * ax + ay * ay + az * az
			if far < best then
				best, t, ox, oy, oz, at_ = far, (i - 1 + s) / many, ax, ay, az, i
			end
		end
		lx, ly, lz, lt, lf, lh = x, y, z, t, math.sqrt(best), oy
		ld = math.deg(math.atan2(ox * nx + oy * ny + oz * nz, ox * ux[at_] + oy * uy[at_] + oz * uz[at_]))
		return lt, ld, lf, lh
	end
	local from = o.from or 0.62
	if o.tip then
		local teeth, bite, lean = o.teeth or 5, o.bite or 0.16, math.rad(o.lean or 14)
		w.Cut.split(shape, function(_, _, _, _, _, _, t, c, s)
			local turn = (math.atan2(s, c) / math.pi / 2 + 1 + lean / math.pi / 2 * (t - from) * 10) * teeth
			local n = turn // 1
			local saw = 1 - math.abs(turn - n - 0.5) * 2 -- 0 between two teeth, 1 at the point of one
			-- One tooth longer, the next shorter; between them it is round, their points are sharp.
			local reach = bite * (0.85 + 0.25 * math.cos(n % teeth * 2.6)) * saw * saw * (1.6 - 0.6 * saw)
			return (t - from + reach) * long * 0.7
		end, o.tip)
	end
	-- The under side, running out to a point before the end.
	local under, shade, Cut = o.under or 0.3, o.shade, w.Cut
	Cut.split(shape, function(_, _, _, _, b, _, t)
		local out = math.max(t - 0.5, 0) / 0.5
		return (-b - under - 0.75 * out * out) * 0.35
	end, function(_, _, _, _, _, _, colour)
		return if shade and colour == o.colour then shade else Cut.shade(colour, 0.7)
	end)
	return {
		shape = shape,
		near = near,
		long = long,
	}
end

return Brush

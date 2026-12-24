--!native
--[[
	Stone: a heavy ring hewn from grey stone: eight flat sides with worn edges, a few chips, two cracks, and three short strokes: a tally.

		Stone.ring(w, at, { r, deep?, high, thick, count = 8, chips = { { corner, up = 1 | -1, much } }, tally = degrees,
		                    cracks = { degrees, ... } }) -> shape, drawn
			at      CFrame: its middle, Y through the hole. The paint is cut where it stands
			r, deep half its width and depth outside; high, thick: of its section
			drawn   for `tones`: the shade below and at her left
		degrees: 0 = to the front (-Z of `at`), 90 = to +X
]]
local Stone = {}

local V = Vector3.new
local rad, sin, cos, abs, min, max = math.rad, math.sin, math.cos, math.abs, math.min, math.max

function Stone.colours(w: any): any
	local mix, metal = w.Colour.mix, w.colours.metal
	return {
		stone = metal,
		light = mix(metal, 0xFFFFFF, 0.36),
		pale = mix(metal, 0xFFFFFF, 0.13),
		dark = mix(metal, w.ink, 0.42),
	}
end

function Stone.ring(w: any, at: CFrame, o: any): (any, any)
	local far = w.far
	local count, sub = if far then 6 else o.count or 8, if far then 1 else 2
	local many = count * sub
	local h, d, b = o.high / 2, o.thick, if far then 0 else min(o.high, o.thick) * 0.2
	local flat = cos(math.pi / count)
	-- The section: { inwards, up }, from below outside over the top to the inside.
	local section = if far
		then { { 0, -h }, { 0, h }, { d, h }, { d, -h } }
		else {
			{ b, -h },
			{ 0, -h + b },
			{ 0, h - b },
			{ b, h },
			{ d - b * 0.4, h },
			{ d, h - b * 0.6 },
			{ d, -h + b * 0.6 },
			{ d - b * 0.4, -h },
		}
	local tint = Stone.colours(w)
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local n = #section
	local rows = {}
	for i = 0, many - 1 do
		local a = (i / sub + 0.5) / count * 2 * math.pi
		local corner = i % sub == 0
		local row = {}
		for k, s in section do
			local into, up = s[1], s[2]
			for _, chip in o.chips or {} do
				if
					not far
					and i == chip[1]
					and k >= 2
					and k <= 4
					and (if chip[2] > 0 then k >= 3 else k <= 2)
				then
					into += chip[3] * 0.7
					up -= chip[2] * chip[3]
				end
			end
			local k2 = if corner then 1 else flat
			-- (Inside it is as round as outside: eight sides.)
			local x, z = (o.r - into) * k2 * sin(a), -((o.deep or o.r) - into) * k2 * cos(a)
			local p = at * V(x, up, z)
			row[k] = shape:Vertex(p.X, p.Y, p.Z)
		end
		rows[i] = row
	end
	for i = 0, many - 1 do
		local p, q = rows[i], rows[(i + 1) % many]
		local side = if (i // sub) % 2 == 0 then tint.stone else tint.pale
		for k = 1, n do
			local m = k % n + 1
			local colour = if far
				then (if k == 1 then side elseif k == 2 then tint.light else tint.dark)
				elseif k == 1 or k == 8 then tint.dark
				elseif k == 2 then side
				elseif k <= 4 then tint.light
				else tint.dark
			shape:Quad(p[k], q[k], q[m], p[m], colour, 0.95, owner)
		end
	end
	shape:Touch()
	if shape:Volume() < 0 then
		shape:Flip()
	end
	local back = at:Inverse()
	if not far then
		-- On its outer side: studs along it from `degrees`, studs up.
		local function out(degrees: number, rule: any): any
			local a = rad(degrees)
			local way, across = V(sin(a), 0, -cos(a)), V(cos(a), 0, sin(a))
			return function(x: number, y: number, z: number): number
				local p = back * V(x, y, z)
				if p:Dot(way) < o.r * 0.55 or V(p.X / o.r, 0, p.Z / (o.deep or o.r)).Magnitude < 0.8 then
					return -0.3
				end
				return rule(p:Dot(across), p.Y)
			end
		end
		local dark = w.Colour.mix(tint.stone, w.ink, 0.8)
		for i, degrees in o.cracks or {} do
			local s = if i % 2 == 0 then -1 else 1
			local strokes = w.Cut.strokes({
				{
					{ V(0, h * s, 0), V(0.024, h * 0.35 * s, 0), V(-0.012, 0, 0), V(0.02, -h * 0.55 * s, 0) },
					{ 0.012, 0.01, 0.008, 0.001 },
					true,
				},
				{ { V(-0.008, 0.01 * s, 0), V(-0.045, -h * 0.4 * s, 0) }, { 0.007, 0.001 }, true },
			})
			w.Cut.split(
				shape,
				out(degrees, function(u, v)
					return strokes(u, v, 0)
				end),
				dark
			)
		end
		if o.tally then
			w.Cut.split(
				shape,
				out(o.tally, function(u, v)
					local best = -0.3
					for i = -1, 1 do
						local s = u - i * 0.048 - v * 0.12 * (i + 0.4)
						best = max(best, min(0.0115 - abs(s), h * (0.6 - 0.08 * abs(i)) - abs(v - 0.008 * i)))
					end
					return best
				end),
				w.ink
			)
		end
	end
	return shape,
		function(x: number, y: number, z: number): number
			local p = back * V(x, y, z)
			return max(-h * 0.45 - p.Y, -p.X - o.r * 0.62)
		end
end

return Stone

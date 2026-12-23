--!native
--[[
	Late October: eight maple leaves a side that a wind has laid into the shape of a wing. They rustle, turn over a little and
	never quite come to rest.
]]
local Build = script.Parent.Parent.Parent.Build
local Flock = require(Build.Flock)
local Puff = require(Build.Puff)

local V = Vector3.new

-- Middle, size, degrees, colour
local LEAVES = {
	{ V(0.98, 3.12, 0.92), 0.62, -32, 1 },
	{ V(1.72, 3.74, 1.16), 0.78, -44, 2 },
	{ V(2.62, 4.18, 1.6), 0.72, -58, 3 },
	{ V(2.5, 3.18, 1.5), 0.7, -86, 1 },
	{ V(1.7, 2.7, 1.12), 0.66, -98, 3 },
	{ V(1.16, 2.14, 0.96), 0.52, -128, 2 },
	{ V(3.34, 3.62, 1.98), 0.5, -74, 2 },
	{ V(2.24, 2.2, 1.34), 0.46, -120, 1 },
}
-- A maple leaf: degrees and how far, half of it
local EDGE = {
	{ -78, 0.3 },
	{ -46, 0.66 },
	{ -26, 0.46 },
	{ -6, 0.8 },
	{ 4, 1.02 },
	{ 16, 0.76 },
	{ 26, 0.5 },
	{ 40, 0.72 },
	{ 52, 0.98 },
	{ 62, 0.66 },
	{ 72, 0.56 },
	{ 80, 0.86 },
}
local RAYS = { 90, 51, 129, 4, 176, -46, 226 }

return {
	id = "lateoctober",
	slot = "wings",
	name = "Late October",
	tier = 3,
	channels = { "accent", "glow", "tip" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local tones = { c.accent, c.glow, mix(c.tip, c.accent, 0.3) }
		local items = {}
		for n, one in LEAVES do
			items[n] = { at = one[1] }
		end
		local _, on = Flock.chain(
			w,
			{ name = "leaf", items = items, bob = 0.06, slow = 1.3, sway = 15, lag = 0.35, quick = 8 }
		)
		local line = {}
		local edges = if w.far
			then { EDGE[1], EDGE[2], EDGE[3], EDGE[5], EDGE[7], EDGE[9], EDGE[11] }
			else EDGE
		for n = 1, #edges do
			local a = math.rad(edges[n][1])
			line[n] = { math.cos(a) * edges[n][2], math.sin(a) * edges[n][2] }
		end
		table.insert(line, { 0, 1.2 })
		for n = #edges, 1, -1 do
			table.insert(line, { -line[n][1], line[n][2] })
		end
		for n, one in LEAVES do
			local size, own = one[2], tones[one[4]]
			local vein = mix(own, w.Cut.shade(own, 1), 0.8)
			local edge = {}
			for i, p in line do
				edge[i] = { p[1] * size, p[2] * size }
			end
			local shape = Puff.make({
				line = edge,
				deep = if w.far then 0.12 else 0.11,
				rim = 0.45,
				steps = if w.far then {} else { 0.55 },
				colour = function(_, _, share)
					return mix(mix(own, 0xFFF0B0, 0.35), own, share)
				end,
			})
			if not w.far then
				w.Cut.split(shape, function(x, y)
					local best = -1
					for i, turn in RAYS do
						local a = math.rad(turn)
						local dx, dy = math.cos(a), math.sin(a)
						local far = x * dx + y * dy
						local long = (
							if i == 1 then 0.98 elseif i < 4 then 0.74 elseif i < 6 then 0.78 else 0.45
						) * size
						if far > 0 then
							best = math.max(best, 0.024 * (1.15 - far / long) - math.abs(x * dy - y * dx))
						end
					end
					return best
				end, vein)
			end
			if not w.far then
				shape:Add(
					w.Shape.box(V(0.05, 0.42 * size, 0.05)):Paint(vein),
					CFrame.new(0.03 * size, -0.42 * size, 0) * CFrame.Angles(0, 0, 0.14)
				)
			end
			w:Put(
				Puff.at(
					shape,
					CFrame.new(one[1])
						* CFrame.Angles(0, math.rad(20), 0)
						* CFrame.Angles(0, 0, math.rad(one[3]))
				),
				{
					name = "leaf",
					pair = true,
					finish = "shine",
					far = true,
					thin = if w.far then false else nil,
					line = if w.far then 0.018 else 0.03,
					tones = { level = 0, depth = 0.35 },
					bind = on(n),
				}
			)
		end
	end,
}

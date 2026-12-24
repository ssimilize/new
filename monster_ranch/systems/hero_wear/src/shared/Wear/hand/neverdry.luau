--!native
--[[
	Never Dry: a dip pen as tall as she is, its holder rolled out of a sheet of paper, its nib as large as her hand. From the nib hangs a drop
	that has two eyes before and behind and a great fear of falling. When she uses it, it stretches, looks down, and climbs back up.
	Page: design/hero/lands/toon.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Wet = require(script.Parent.Parent.Parent.Build.Wet)
local V = Vector3.new
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt

local K = 0.94 -- all but the drop is that much smaller than it is drawn below
local TIP = V(0, 2.88, -0.05) * K
local function sized(shape: any): any
	for _, list in { shape.x, shape.y, shape.z } do
		for i, value in list do
			list[i] = value * K
		end
	end
	return shape
end

return {
	id = "neverdry",
	slot = "hand",
	name = "Never Dry",
	set = "stillwet",
	tier = 4,
	sound = "splat",
	channels = { "main", "metal", "second", "accent", "glow" },
	make = function(w)
		local c, mix, Cut, Move = w.colours, w.Colour.mix, w.Cut, w.Move
		local far = w.far
		local ink, light, blue = Wet.colours(w)

		local held
		held = Held.new(w, {
			lean = 30, -- away from her skirt and her mouth
			bones = {
				{ at = TIP },
				{ at = TIP + V(0, -0.3, 0), from = 2 },
			},
			move = function(i, s)
				if i == 1 then
					return held:Level(s, 9, 0.22, 26)
				end
				-- It trembles, lets itself down a little, thinks better of it.
				local t, much = s.time, Held.swell(s, 1.5)
				local slip = max(0, math.sin(t * 0.8)) ^ 6 * 0.12
				local bump = math.clamp(s.jolt.Y * 0.0016, -0.07, 0.12)
				local y = Move.spring(s.own, "y", slip + bump + 0.42 * much, 13, 0.24, s.dt)
				return CFrame.new(0, -max(y, -0.08), 0)
					* Move.turn(0, 9 * math.sin(t * 0.7) + 26 * much * math.sin(s.since * 14), 0)
			end,
		})

		-- ── The holder: a rolled sheet, its printed back runs round it ──
		held:Rod(c.main, -1.32 * K, 1.6 * K, { 0.045, 0.075, 0.088, 0.09 }, {
			name = "holder",
			points = { V(0, -1.32 * K, 0), V(0, -0.3 * K, 0), V(0, 0.7 * K, 0), V(0, 1.6 * K, 0) },
			smooth = 3,
			stripe = c.metal,
			pitch = 0.95 * K,
			wide = 0.34 * K,
		})
		held:Rod(c.accent, -1.42 * K, -1.2 * K, { 0.066, 0.074, 0.06 }, {
			name = "end",
			points = { V(0, -1.42 * K, 0), V(0, -1.32 * K, 0), V(0, -1.2 * K, 0) },
			smooth = 2,
		})
		local band = w.Loft.make({
			{ 1.42, 0.1 },
			{ 1.44, 0.135 },
			{ 1.52, 0.14 },
			{ 1.55, 0.122 },
			{ 1.62, 0.122 },
			{ 1.65, 0.14 },
			{ 1.72, 0.13 },
			{ 1.74, 0.09 },
		}, { sides = if far then 7 else 14, crisp = 50, colour = mix(c.second, c.glow, 0.34) })
		held:Put(sized(band), { name = "band", finish = "satin", far = true, line = 0.026 })

		-- ── The nib: a bent leaf of metal with a hole, a slit, shoulders and a wet point ──
		local gold = mix(c.metal, 0xFFE9A8, 0.3)
		local nib = w.Loft.make({
			{ 1.66, 0.12, 0.1, 0.08 },
			{ 1.79, 0.2, 0.12, 0.06 },
			{ 1.96, 0.3, 0.125, 0.045 },
			{ 2.12, 0.315, 0.12, 0.04 },
			{ 2.3, 0.215, 0.1, 0.035 },
			{ 2.56, 0.1, 0.08, 0.03 },
			{ 2.84, 0.034, 0.06, 0.02, 0, -0.02 },
			{ 2.89, 0.012, 0.03, 0.01, 0, -0.045 },
		}, { sides = if far then 8 else 18, crisp = 70, colour = gold })
		if not far then
			-- The shine first, then what is drawn over it.
			Cut.split(nib, function(x, y)
				return min(0.026 - abs(abs(x) - 0.17 + (y - 2) * 0.1), y - 1.86, 2.26 - y)
			end, mix(c.metal, 0xFFFFFF, 0.8))
			Cut.split(nib, function(x, y)
				-- The hole and the slit, before and behind: it is a pen from every side.
				return max(0.075 - sqrt(x * x + (y - 2.0) ^ 2), min(0.017 - abs(x), y - 2.03))
			end, w.ink)
		end
		Cut.split(nib, function(x, y, z)
			local a = math.atan2(x, -z)
			return y - 2.5 - 0.05 * math.sin(a * 2 + 0.6) - 0.03 * math.sin(a * 5)
		end, ink)
		if not far then
			Cut.split(nib, function(x, y, z)
				return if z > 0
					then -0.1
					else min(0.014 - abs(x - 0.045 + (y - 2.6) * 0.1), y - 2.56, 2.76 - y)
			end, light)
		end
		held:Put(
			sized(nib),
			{ name = "nib", far = true, line = 0.03, tones = if far then nil else { depth = 0.8 } }
		)

		-- ── The drop ──
		local wet = { line = false, tones = false, thin = false, finish = "satin", far = true }
		local neck = table.clone(wet)
		neck.name = "neck"
		held:Put(
			w.Loft.make({
				{ TIP.Y - 0.32, 0.09, nil, nil, 0, TIP.Z },
				{ TIP.Y - 0.16, 0.05, nil, nil, 0, TIP.Z },
				{ TIP.Y - 0.02, 0.052, nil, nil, 0, TIP.Z },
				{ TIP.Y + 0.06, 0.02, nil, nil, 0, TIP.Z },
			}, { sides = if far then 4 else 8, crisp = 180, colour = ink }),
			neck,
			3
		)
		local R, LOW = 0.27, TIP.Y - 0.86
		local drop = w.Loft.make({
			{ LOW, R * 0.02, nil, nil, 0, TIP.Z },
			{ LOW + R * 0.08, R * 0.5, nil, nil, 0, TIP.Z },
			{ LOW + R * 0.36, R * 0.88, nil, nil, 0, TIP.Z },
			{ LOW + R * 0.85, R * 1.02, nil, nil, 0, TIP.Z },
			{ LOW + R * 1.35, R * 0.86, nil, nil, 0, TIP.Z },
			{ LOW + R * 1.85, R * 0.52, nil, nil, 0, TIP.Z },
			{ LOW + R * 2.35, R * 0.24, nil, nil, 0, TIP.Z },
		}, { sides = if far then 7 else 18, crisp = 180, colour = ink })
		if not far then
			-- (Its light sits at the right rim, below: the usual one ran into the eye beside it and made a six of it.)
			for side = -1, 1, 2 do
				Cut.split(drop, function(x, y, z)
					local u, v = x * side - 0.13, y - LOW - 0.1
					return if z * side > 0 then -0.1 else 0.085 - sqrt(u * u + v * v)
				end, blue)
			end
			-- Two eyes that look down, brows that say so, a mouth as small as a pea.
			local middle = LOW + R * 1.02
			for side = -1, 1, 2 do
				local ex = side * 0.104
				local function eye(wide: number, high: number, dx: number, dy: number): any
					return function(x: number, y: number, _: number): number
						-- (Before and behind: whoever follows her is looked at too.)
						local p, q = (x - ex - dx) / wide, (y - middle - dy) / high
						return (1 - sqrt(p * p + q * q)) * wide
					end
				end
				Cut.split(drop, eye(0.096, 0.12, 0, 0.02), 0xFFFFFF)
				Cut.split(drop, eye(0.066, 0.086, -side * 0.01, -0.004), ink)
				Cut.split(drop, eye(0.022, 0.026, -side * 0.012 + 0.022, 0.026), 0xFFFFFF)
			end
			Cut.split(drop, function(x, y, _)
				return 0.024 - sqrt(x * x + ((y - middle + 0.165) * 0.8) ^ 2)
			end, mix(blue, 0xFFFFFF, 0.3))
		end
		local own = table.clone(wet)
		own.name = "drop"
		held:Put(drop, own, 3)
	end,
}

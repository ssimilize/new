--!native
--[[
	Never Dry: a dip pen that reaches from her knee to over her head, its holder rolled out of a sheet of paper. From the nib hangs a drop that has two
	eyes and a great fear of falling. When she uses it, it stretches, looks down, and climbs back up.
	Page: design/hero/lands/toon.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Wet = require(script.Parent.Parent.Parent.Build.Wet)
local V = Vector3.new
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt

local K = 0.78 -- all but the drop is that much smaller than it is drawn below
local TIP = V(0, 2.66, -0.05) * K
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
			lean = 9,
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
		}, { sides = if far then 7 else 14, crisp = 50, colour = c.accent })
		held:Put(sized(band), { name = "band", finish = "satin", far = true, line = 0.026 })

		-- ── The nib: a bent leaf of metal with a hole, a slit, shoulders and a wet point ──
		local nib = w.Loft.make({
			{ 1.66, 0.105, 0.09, 0.07 },
			{ 1.8, 0.16, 0.1, 0.05 },
			{ 1.98, 0.215, 0.105, 0.035 },
			{ 2.1, 0.215, 0.1, 0.03 },
			{ 2.24, 0.15, 0.085, 0.03 },
			{ 2.45, 0.075, 0.07, 0.03 },
			{ 2.64, 0.03, 0.06, 0.02, 0, -0.02 },
			{ 2.68, 0.012, 0.03, 0.01, 0, -0.045 },
		}, { sides = if far then 8 else 18, crisp = 70, colour = c.metal })
		if not far then
			-- The shine first, then what is drawn over it.
			Cut.split(nib, function(x, y)
				return min(0.018 - abs(x + 0.1 + (y - 2) * 0.08), y - 1.84, 2.18 - y)
			end, mix(c.metal, 0xFFFFFF, 0.75))
			Cut.split(nib, function(x, y, z)
				return if z > 0
					then -0.1
					else max(0.045 - sqrt(x * x + (y - 2.02) ^ 2), min(0.0095 - abs(x), y - 2.03))
			end, w.ink)
		end
		Cut.split(nib, function(x, y, z)
			local a = math.atan2(x, -z)
			return y - 2.2 - 0.06 * math.sin(a * 2 + 0.6) - 0.035 * math.sin(a * 5)
		end, ink)
		if not far then
			Cut.split(nib, function(x, y, z)
				return if z > 0
					then -0.1
					else min(0.013 - abs(x - 0.045 + (y - 2.3) * 0.1), y - 2.28, 2.52 - y)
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
				{ TIP.Y - 0.36, 0.05, nil, nil, 0, TIP.Z },
				{ TIP.Y - 0.18, 0.026, nil, nil, 0, TIP.Z },
				{ TIP.Y + 0.02, 0.024, nil, nil, 0, TIP.Z },
				{ TIP.Y + 0.3, 0.012, nil, nil, 0, TIP.Z + 0.03 },
			}, { sides = if far then 4 else 8, crisp = 180, colour = ink }),
			neck,
			3
		)
		local R, LOW = 0.185, TIP.Y - 0.74
		local drop = w.Loft.make({
			{ LOW, R * 0.02, nil, nil, 0, TIP.Z },
			{ LOW + R * 0.08, R * 0.5, nil, nil, 0, TIP.Z },
			{ LOW + R * 0.36, R * 0.88, nil, nil, 0, TIP.Z },
			{ LOW + R * 0.85, R * 1.02, nil, nil, 0, TIP.Z },
			{ LOW + R * 1.35, R * 0.86, nil, nil, 0, TIP.Z },
			{ LOW + R * 1.85, R * 0.52, nil, nil, 0, TIP.Z },
			{ LOW + R * 2.35, R * 0.24, nil, nil, 0, TIP.Z },
		}, { sides = if far then 7 else 18, crisp = 180, colour = ink })
		Wet.paint(w, drop)
		if not far then
			-- Two eyes that look down, brows that say so, a mouth as small as a pea.
			local middle = LOW + R * 1.02
			for side = -1, 1, 2 do
				local ex = side * 0.068
				local function eye(wide: number, high: number, dx: number, dy: number): any
					return function(x: number, y: number, z: number): number
						if z > TIP.Z then
							return -0.1
						end
						local p, q = (x - ex - dx) / wide, (y - middle - dy) / high
						return (1 - sqrt(p * p + q * q)) * wide
					end
				end
				Cut.split(drop, eye(0.056, 0.072, 0, 0), 0xFFFFFF)
				Cut.split(drop, eye(0.027, 0.034, -side * 0.008, -0.026), ink)
			end
			Cut.split(drop, function(x, y, z)
				return if z > TIP.Z then -0.1 else 0.017 - sqrt(x * x + ((y - middle + 0.105) * 0.8) ^ 2)
			end, mix(blue, 0xFFFFFF, 0.3))
		end
		local own = table.clone(wet)
		own.name = "drop"
		held:Put(drop, own, 3)
	end,
}

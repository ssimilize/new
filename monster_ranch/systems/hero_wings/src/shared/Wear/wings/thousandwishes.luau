--!native
--[[
	A Thousand Wishes: five paper cranes a side, the largest nearest to her. Three of them beat their own wings, each in its
	own time, and in the flight all row with her.
]]
local Build = script.Parent.Parent.Parent.Build
local Crystal = require(Build.Crystal)
local Flock = require(Build.Flock)
local Leaf = require(Build.Leaf)

local V = Vector3.new

-- Middle, size, degrees it looks up, does it beat its wings
local CRANES = {
	{ V(1.5, 3.28, 1.0), 1.12, 16, true },
	{ V(2.5, 3.98, 1.5), 0.9, 24, true },
	{ V(1.86, 2.16, 1.12), 0.82, 4, true },
	{ V(2.96, 2.92, 1.72), 0.62, 12, false },
	{ V(1.5, 4.5, 1.1), 0.56, 34, false },
}

return {
	id = "thousandwishes",
	slot = "wings",
	name = "A Thousand Wishes",
	tier = 4,
	channels = { "main", "accent", "tip", "glow", "second" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		local paper = { c.accent, c.tip, c.glow, c.accent, c.tip }
		local items, limbs = {}, {}
		local first = {}
		for n, one in CRANES do
			items[n] = { at = one[1] }
			if one[4] then
				first[n] = #limbs + 1
				local a = math.rad(one[3])
				local axis = V(math.cos(a), math.sin(a), 0)
				for z = 1, -1, -2 do
					table.insert(limbs, {
						from = n,
						at = one[1] + V(0, 0.1, 0.03 * z) * one[2],
						move = function(s: any): CFrame
							local k = s.side
							local calm = math.sin(
								s.time * (2.2 + n * 0.35) + n * 2 + (if k < 0 then 1 else 0)
							) * 13
							local stroke = Move.beat(s.phase - 0.5 * n) * s.beat / 24 * 30 * s.flat
							return CFrame.fromAxisAngle(
								V(axis.X * k, axis.Y, 0),
								math.rad(calm * (1 - s.flat) + stroke + 8) * z * k
							)
						end,
					})
				end
			end
		end
		local _, on =
			Flock.chain(w, { name = "crane", items = items, limbs = limbs, bob = 0.09, slow = 1.5, sway = 6 })
		for n, one in CRANES do
			local size = one[2]
			local place = CFrame.new(one[1]) * CFrame.Angles(0, 0, math.rad(one[3]))
			local own = paper[n]
			local white = mix(own, 0xFFFFFF, 0.72)
			local dark = mix(own, w.Cut.shade(own, 1), 0.75)
			local function P(x: number, y: number, z: number?): Vector3
				return place * (V(x, y, z or 0) * size)
			end
			local shape = w.Shape.new()
			local function fold(from: Vector3, to: Vector3, wide: number, high: number, flat: number)
				shape:Add(
					Crystal.make({
						from = from,
						to = to,
						wide = wide * size,
						sides = 4,
						high = high,
						low = 0.3,
						flat = flat,
						turn = 0.5,
						light = white,
						colour = own,
						dark = dark,
					}),
					CFrame.new()
				)
			end
			fold(P(-0.4, 0.03), P(0.4, 0.03), 0.2, 0.62, 0.8)
			fold(P(0.16, 0), P(0.66, 0.58), 0.085, 0.4, 0.7)
			fold(P(-0.16, 0), P(-0.8, 0.52), 0.1, 0.4, 0.7)
			if not w.far then
				fold(P(0.6, 0.57), P(0.9, 0.4), 0.06, 0.4, 0.7)
			end
			w:Put(shape, {
				name = "crane",
				pair = true,
				finish = "night",
				sheet = false,
				far = n < 5,
				thin = if w.far then false else nil,
				line = if w.far then 0.016 else 0.026,
				bind = on(n),
			})
			for z = 1, -1, -2 do
				local tip = if n % 2 == 0 then -0.08 else 0.06
				w:Put(
					Leaf.make({
						at = function(u, v)
							local root = V(0.26 - 0.5 * v, 0.1 - 0.05 * math.abs(v - 0.5), 0.03 * z)
							local out = V(tip + 0.07 - 0.16 * v, 0.98, 0.5 * z)
							return P(0, 0) + place:VectorToWorldSpace(root:Lerp(out, u)) * size
						end,
						cells = { 2, 2 },
						thick = if w.far then 0.06 else 0.03,
						colour = function(u, v)
							-- One fold down its middle: half in the light.
							local pale = if (v < 0.5) == (z > 0) then white else mix(own, 0xFFFFFF, 0.3)
							return mix(pale, own, 0.2 * u)
						end,
					}),
					{
						name = "fold",
						pair = true,
						finish = "night",
						sheet = false,
						far = n < 5 and z > 0,
						thin = if w.far then false else nil,
						line = if w.far then 0.014 else 0.026,
						bind = on(if one[4] then #CRANES + first[n] + (if z > 0 then 0 else 1) else n),
					}
				)
			end
		end
	end,
}

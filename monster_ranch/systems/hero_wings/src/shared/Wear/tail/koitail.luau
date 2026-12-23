--!native
--[[
	Slow Water: the tail of an ornamental fish, scales on its root and two long fins like veils. In the air it swims: the
	wave begins at her back and is still under way in the fins when the next one starts.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Tail = require(Build.Tail)

local V = Vector3.new

local ROOT = V(0, 1.14, 1.6)

return {
	id = "koitail",
	slot = "tail",
	name = "Slow Water",
	tier = 4,
	channels = { "accent", "second", "glow" },
	make = function(w)
		local c, Move, mix, soft = w.colours, w.Move, w.Shape.Colour.mix, w.Bind.soft
		local twigs = {}
		for side = 1, -1, -2 do
			for n = 1, 2 do
				table.insert(twigs, {
					at = if n == 1 then ROOT + V(0.12 * side, 0, 0.1) else ROOT + V(0.62 * side, -0.02, 0.66),
					from = if n == 1 then 3 else #twigs + 3,
					move = function(s: any): CFrame
						local t, flat = s.time, s.flat
						local late = 2 + n * 0.9
						local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
						local stroke = Move.beat(s.phase - late) * s.beat / 24 * flat * (1 - dive)
						local calm = math.sin(t * 1.3 - late + side * 0.4) * (5 + 4 * n) * (1 - 0.4 * flat)
						local open = flat * (1 - dive) * (if n == 1 then 16 else 8) - dive * 20
						return Move.turn(calm + 20 * stroke, side * open, side * (4 * calm / 9 + 10 * stroke))
					end,
				})
			end
		end
		local chain, _, _ = Tail.put(w, {
			path = { V(0, 2.0, 0.42), V(0, 1.7, 0.78), V(0, 1.36, 1.14), ROOT + V(0, 0, 0.12) },
			bones = { 1, 2, 3 },
			wide = { 0.36, 0.36, 0.26, 0.12 },
			deep = { 0.3, 0.32, 0.24, 0.1 },
			colour = function(t)
				return mix(c.second, c.accent, soft(0.1, 0.8, t))
			end,
			sides = 12,
			rings = 9,
			finish = "shine",
			twigs = twigs,
			after = function(shape, near)
				-- Scales in rows: a thin line round each.
				local line = mix(c.accent, w.Cut.shade(c.accent, 1), 0.8)
				w.Cut.split(shape, function(x, y, z)
					local _, t, across = near(x, y, z)
					local row = t * 8
					local n = row // 1
					local side = (across * 7.5 + (if n % 2 == 0 then 0 else 0.5)) % 1 - 0.5
					local high = row - n
					local arc = 0.92 * math.sqrt(math.max(0, 1 - 3.2 * side * side))
					return 0.075 - math.abs(high - arc)
				end, line)
			end,
			fly = { tilt = 30, dive = 48, wag = 1.1, slow = 1.2, stroke = 13, up = 40 },
		})
		-- The fins: from the root of each to a wavy hem, with rays in them.
		for side = 1, -1, -2 do
			local outer = Leaf.edge({
				ROOT + V(0.02 * side, 0.1, 0.02),
				ROOT + V(0.5 * side, 0.3, 0.42),
				ROOT + V(1.0 * side, 0.2, 0.95),
				ROOT + V(1.3 * side, -0.16, 1.42),
			})
			local inner = Leaf.edge({
				ROOT + V(0.0, -0.08, 0.05),
				ROOT + V(0.12 * side, -0.36, 0.42),
				ROOT + V(0.26 * side, -0.62, 0.86),
				ROOT + V(0.5 * side, -0.9, 1.3),
			})
			local first = if side > 0 then 4 else 6
			local bones = chain.bones
			local function at(u: number, v: number): Vector3
				-- Three lobes along the hem, and the veil lies in waves.
				local far = u * (0.8 + 0.2 * math.abs(math.cos(v * math.pi * 2.5)) ^ 0.7)
				return outer(far):Lerp(inner(far), v) + V(0, 0, 0.09 * math.sin(v * 9) * u)
			end
			w:Put(
				Leaf.make({
					at = at,
					cells = if w.far then { 3, 5 } else { 5, 12 },
					thick = if w.far then 0.09 else 0.04,
					colour = function(u)
						return if u < 0.5
							then mix(c.accent, c.glow, soft(0, 0.5, u) * 0.6)
							else mix(mix(c.accent, c.glow, 0.6), 0xFFFFFF, soft(0.5, 1, u) * 0.75)
					end,
				}),
				{
					name = "fin",
					finish = "shine",
					far = true,
					thin = if w.far then false else nil,
					line = if w.far then 0.015 else 0.026,
					tones = {
						level = 0,
						shine = 0,
						depth = 0.4,
						drawn = function(x: number, y: number, z: number): number
							local p = V(x, y, z) - ROOT
							local flatly = math.atan2(-p.Y + 0.12, math.abs(p.X) + 0.05)
							return 0.16 - math.abs((flatly * 3.2) % 1 - 0.5) - 0.02 * p.Magnitude
						end,
					},
					bind = function(x, y, z, to)
						local far = (V(x, y, z) - ROOT).Magnitude
						local a, b = soft(0, 0.35, far), soft(0.5, 1.15, far)
						to[1], to[2], to[3], to[4], to[5], to[6] =
							bones[3], 1 - a, bones[first], a * (1 - b), bones[first + 1], a * b
						return 3
					end,
				}
			)
		end
	end,
}

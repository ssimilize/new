--!native
--[[
	Gift Wrapped: a bow as broad as her back, with two long ribbons. The loops hop when she lands, the ribbons are always a
	little late, and in the flight they stream like the tails of a kite.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Puff = require(Build.Puff)

local V = Vector3.new

local KNOT = V(0, 2.12, 0.78)

return {
	id = "giftbow",
	slot = "tail",
	name = "Gift Wrapped",
	tier = 2,
	channels = { "accent", "second" },
	make = function(w)
		local c, Move, soft = w.colours, w.Move, w.Bind.soft
		local few = w.far
		local edge = w.Shape.Colour.mix(c.accent, c.second, 0.75)
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local ribbon = {
				KNOT + V(0.05, -0.08, -0.02) * flip,
				KNOT + V(0.26, -0.55, 0.16) * flip,
				KNOT + V(0.42, -1.08, 0.22) * flip,
				KNOT + V(0.62, -1.62, 0.36) * flip,
			}
			local points = { KNOT + V(0.12, 0, 0) * flip, ribbon[1], ribbon[2], ribbon[3], ribbon[4] }
			local chain = w:Chain({
				name = "bow",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = { 0, 0, 2, 3 },
				move = function(i: number, s: any): CFrame
					local own, dt, t, flat, k = s.own, s.dt, s.time, s.flat, s.side
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local strong = s.beat / 24 * flat * (1 - dive)
					if i == 1 then
						local hop = Move.spring(own, "hop", math.clamp(s.jolt.Y * 0.1, -16, 20), 14, 0.2, dt)
						local lay = Move.spring(own, "lay", flat * (30 + 30 * dive), 8, 0.5, dt)
						return Move.turn(lay, 0, 0)
							* Move.turn(
								0,
								k * -6 * flat,
								k * (hop + 2.5 * math.sin(t * 1.6) + 15 * Move.beat(s.phase) * strong)
							)
					end
					local n = i - 1
					local late = n * 0.8
					local walk = math.clamp(s.speed / 10, 0, 1.3) * (1 - flat)
					local up =
						Move.spring(own, i, walk * 16 + math.clamp(-s.jolt.Y * 0.08, -6, 20), 9 - n, 0.3, dt)
					local wave = math.sin(t * (1.4 + 5 * walk + 5 * dive) - late + k * 0.5) * (2 + 2 * n)
					local side_ = Move.spring(own, i + 10, math.clamp(-s.turn * 0.1, -16, 16), 8 - n, 0.3, dt)
					return Move.turn(
						-up
							+ wave
							+ 16 * Move.beat(s.phase - late) * strong
							- (if n == 1 then 8 * flat else 0),
						0,
						side_ + k * (if n == 1 then 12 * flat else 0)
					)
				end,
			})
			local bones = chain.bones
			-- A loop: a cushion, wide outside, drawn in at the knot.
			local line = w.Shape.Outline.smooth({
				{ 0.03, 0.1 },
				{ 0.0, -0.1 },
				{ 0.42, -0.36 },
				{ 0.86, -0.34 },
				{ 1.0, 0.04 },
				{ 0.84, 0.46 },
				{ 0.44, 0.4 },
			}, if few then 1 else 3)
			local place = CFrame.fromMatrix(KNOT, V(1, 0.1, 0.12).Unit, V(-0.1, 1, 0).Unit)
			local loop = Puff.at(
				Puff.make({
					line = line,
					deep = 0.36,
					rim = 0.45,
					steps = if few then {} else { 0.66 },
					middle = { 0.55, 0.03 },
					colour = c.accent,
				}),
				place
			)
			if side < 0 then
				loop:Mirror("x")
			end
			w:Put(loop, {
				name = "loop",
				finish = "satin",
				far = true,
				thin = if few then false else nil,
				bind = w.Bind.bone(bones[1]),
				tones = {
					level = 0,
					depth = 0.7,
					shine = 0,
					drawn = function(x: number, y: number): number
						-- Folds that run out of the knot, and the hollow of the loop.
						local a, b = math.abs(x), y - KNOT.Y - 0.1 * math.abs(x)
						local one = 0.05 - math.abs(b - 0.32 * a) - 0.09 * a
						local two = 0.05 - math.abs(b + 0.24 * a) - 0.08 * a
						return math.max(one, two, 0.09 - a + 0.07)
					end,
				},
			})
			local mid = Leaf.edge(ribbon)
			w:Put(
				Leaf.make({
					at = function(u, v)
						local half = 0.09 + 0.12 * u
						-- Its end is cut like a swallow's tail.
						local far = u
							- (if u > 0.8 then (u - 0.8) * 5 * 0.12 * (1 - math.abs(v * 2 - 1)) else 0)
						return mid(far)
							+ V((v * 2 - 1) * half, (v * 2 - 1) * half * 0.18 * side, 0.03 * math.sin(u * 7))
					end,
					cells = if few then { 4, 2 } else { 9, 4 },
					thick = if few then 0.09 else 0.035,
					colour = function(_, v)
						return if v < 0.2 or v > 0.8 then edge else c.accent
					end,
				}),
				{
					name = "ribbon",
					finish = "satin",
					far = true,
					thin = if few then false else nil,
					line = if few then 0.015 else 0.026,
					bind = function(_, y, _, to)
						local t = math.clamp((KNOT.Y - 0.08 - y) / 1.54, 0, 1) * 3
						local n = math.min(t // 1, 2)
						local share = soft(0.1, 0.9, t - n)
						if n >= 2 then
							to[1], to[2] = bones[4], 1
							return 1
						end
						to[1], to[2], to[3], to[4] = bones[2 + n], 1 - share, bones[3 + n], share
						return 2
					end,
				}
			)
		end
		w:Put(
			w.Shape.new():Add(
				w.Shape.ball(0.36, if few then 1 else 2):Paint(edge),
				CFrame.new(KNOT + V(0, 0, 0.06)) * CFrame.Angles(0, 0, 0)
			),
			{ name = "knot", finish = "satin", bind = w.Bind.bone(w.Figure.INDEX.waist), far = true }
		)
	end,
}

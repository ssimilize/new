--!native
--[[
	Sun Catchers: two blue solar panels on orange hinges. Standing they turn slowly after the sun, click by click; in the flight a
	second panel folds out of each, and they beat like the wings of something very patient. A small flag sticks to the left one:
	whoever comes first may name the cheese. Measured on the sheet (tools/cells.py firstcheese grid).
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Leaf = require(script.Parent.Parent.Parent.Build.Leaf)
local Puff = require(script.Parent.Parent.Parent.Build.Puff)
local Sweep = require(script.Parent.Parent.Parent.Build.Sweep)

local V = Vector3.new

local ROOT = V(0.72, 2.68, 0.66)
-- Her right panel from behind: lower inner, lower outer, upper outer, upper inner corner. The second is its
-- mirror image at the hinge, a finger smaller, so that it vanishes behind the first when it is folded.
local FIRST = { { 0.95, 2.27 }, { 2.36, 2.04 }, { 2.27, 3.2 }, { 0.86, 3.16 } }
local SECOND = { { 2.46, 2.09 }, { 3.79, 2.32 }, { 3.87, 3.11 }, { 2.56, 3.15 } }
local HOLES = { { -0.14, -0.04, 0.045 }, { 0.05, -0.08, 0.035 }, { 0.16, 0.02, 0.028 } }

return {
	id = "suncatchers",
	slot = "wings",
	name = "Sun Catchers",
	set = "firstcheese",
	tier = 4,
	channels = { "second", "metal", "accent", "glow", "main" },
	make = function(w)
		local Cut, Colour, Move = w.Cut, w.Colour, w.Move
		local c = w.colours
		local blue, orange = Colour.mix(c.second, 0xFFFFFF, 0.1), c.accent
		local frame = Colour.mix(c.main, blue, 0.28)
		local grid = Colour.mix(blue, 0xFFFFFF, 0.72)
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			-- The panels stand a little turned: the outer end lies further back.
			local place = CFrame.new(ROOT * flip)
				* CFrame.Angles(0, math.rad(-17 * side), 0)
				* CFrame.new(-ROOT * flip)
			local face = place:Inverse()
			local far = place * V(2.4 * side, 2.62, ROOT.Z - 0.075)
			local tip = place * V(3.5 * side, 2.6, ROOT.Z)
			local chain = w:Chain({
				name = "solar",
				kind = "own",
				side = side,
				above = "waist",
				points = { ROOT * flip, far, tip },
				from = { 0, 1 },
				move = function(i: number, s: any): CFrame
					local own, dt, flat, k = s.own, s.dt, s.flat, s.side
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					if i == 2 then
						-- Folded behind the first like the page of a book; open it is one long wing.
						-- (Running she holds her arms half open: that is no reason to unfold.)
						local wide = math.clamp(s.open * 2.5 - 1.5, 0, 1)
						local open = Move.spring(own, "open", math.max(flat * (1 - dive), wide), 7, 0.55, dt)
						local late = Move.beat(s.phase - 0.8) * flat * (1 - dive) * (s.beat / 24)
						-- Both edges at the hinge lean: open, the second one tips up and comes close, so that no sky shows between.
						return CFrame.new(k * -0.17 * open, 0, 0)
							* Move.turn(0, k * -180 * (1 - open), 0)
							* Move.turn(0, 0, k * (9.3 + 9 * late) * open)
					end
					-- After the sun: a step, a rest, a step.
					local t = s.time * 0.45 + (if k > 0 then 0 else 0.5)
					local step = math.floor(t) + math.clamp((t % 1) * 7, 0, 1)
					local sun = 7 * math.sin(step * 0.8) * (1 - flat)
					local at = Move.spring(own, "sun", sun, 16, 0.3, dt)
					local tilt = Move.spring(own, "tilt", flat * (54 - 40 * dive), 8, 0.6, dt)
					local lift = Move.spring(own, "lift", math.clamp(s.jolt.Y * 0.06, -10, 12), 11, 0.35, dt)
					local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.05 * k, -8, 8), 8, 0.5, dt)
					local stroke = Move.beat(s.phase) * flat * (1 - dive) * (s.beat / 24)
					return Move.turn(tilt + at, 0, 0)
						* Move.turn(
							0,
							k * (12 * flat - 40 * dive),
							k * (lift + lean + 15 * stroke + 6 * flat)
						)
				end,
			})
			local bones = { w.Bind.bone(chain.bones[1]), w.Bind.bone(chain.bones[2]) }

			for n, quad in { FIRST, SECOND } do
				local line = {}
				for i = 1, 4 do
					local p = quad[if side > 0 then i else 5 - i]
					line[i] = { p[1] * side, p[2] }
				end
				local mx, my = 0, 0
				for _, p in quad do
					mx, my = mx + p[1] / 4 * side, my + p[2] / 4
				end
				local panel = Puff.at(
					Puff.make({
						line = line,
						deep = 0.085,
						rim = 1,
						steps = { 0.6 },
						middle = { mx, my },
						colour = frame,
						crisp = 30,
					}),
					place * CFrame.new(0, 0, ROOT.Z)
				)
				local edge = Cut.poly(line)
				-- u runs along it, v up, both from 0 to 1.
				local a, b, d, e = quad[1], quad[2], quad[3], quad[4]
				local function cells(x: number, y: number): (number, number)
					local u = (x - a[1]) / (b[1] - a[1])
					local low, high = a[2] + (b[2] - a[2]) * u, e[2] + (d[2] - e[2]) * u
					return u, (y - low) / (high - low)
				end
				local function on(rule: any): any
					return function(x: number, y: number, z: number): number
						local p = face * V(x, y, z)
						return rule(p.X, p.Y)
					end
				end
				Cut.split(
					panel,
					on(function(x, y)
						return edge(x, y) - 0.045
					end),
					blue
				)
				-- A broad band of light across the glass.
				Cut.split(
					panel,
					on(function(x, y)
						local u, v = cells(x * side, y)
						return math.min(edge(x, y) - 0.045, 0.09 - math.abs(u - 0.42 - 0.35 * (v - 0.5)))
					end),
					Colour.mix(blue, 0xFFFFFF, 0.14)
				)
				local thin = if w.far then 0.017 else 0.0105
				Cut.split(
					panel,
					on(function(x, y)
						local u, v = cells(x * side, y)
						local best = 1
						for i = 1, 3 do
							best = math.min(best, math.abs(u - i / 4) * (b[1] - a[1]))
							if i < 3 then
								best = math.min(best, math.abs(v - i / 3) * 1.0)
							end
						end
						return math.min(thin - best, edge(x, y) - 0.045)
					end),
					grid
				)
				w:Put(panel, {
					name = "panel",
					bind = bones[n],
					line = 0.034,
					thin = false,
					far = true,
					tones = {
						tint = Lay.tone,
						drawn = on(function(x, y)
							local _, v = cells(x * side, y)
							return 0.12 - v
						end),
					},
				})
			end

			-- ── The hinge ──
			local hinge = w.Loft.make({
				{ 2.46, 0.1, 0.05, 0.05, 0.8 * side, ROOT.Z, 6 },
				{ 2.48, 0.125, 0.07, 0.07, 0.8 * side, ROOT.Z, 6 },
				{ 2.86, 0.125, 0.07, 0.07, 0.79 * side, ROOT.Z, 6 },
				{ 2.88, 0.1, 0.05, 0.05, 0.79 * side, ROOT.Z, 6 },
			}, { sides = 8, crisp = 45, colour = orange })
			w:Put(
				hinge,
				{ name = "hinge", bind = bones[1], line = 0.03, thin = false, tones = { tint = Lay.tone } }
			)

			-- ── The flag on her left ──
			if side < 0 then
				local low, high = place * V(-1.5, 3.12, ROOT.Z), place * V(-1.86, 4.5, ROOT.Z)
				local pole = Sweep.make({
					path = { low, high },
					wide = 0.034,
					sides = if w.far then 4 else 6,
					rings = 3,
					ends = { 0, 0 },
					colour = Colour.mix(c.glow, c.hair or orange, 0.25),
				})
				w:Put(
					pole,
					{ name = "pole", bind = bones[1], line = 0.024, thin = false, far = true, tones = false }
				)
				local ball = require(HeroWear.Build.Egg).make(
					w,
					{ { at = high, r = { 0.075, 0.075, 0.075 } } },
					{
						colour = orange,
						sides = 6,
						rings = 4,
					}
				)
				w:Put(
					ball,
					{ name = "knob", bind = bones[1], line = 0.024, thin = false, far = true, tones = false }
				)
				-- The cloth: from the pole outwards, two bones for the wind.
				local top, bottom = low:Lerp(high, 0.95), low:Lerp(high, 0.52)
				local point = place * V(-2.72, 3.98, ROOT.Z)
				local half = top:Lerp(bottom, 0.5):Lerp(point, 0.45)
				local wind = w:Chain({
					name = "flag",
					kind = "own",
					side = side,
					above = "waist",
					points = { ROOT * flip, top:Lerp(bottom, 0.5), half, point },
					from = { 0, 1, 2 },
					move = function(i: number, s: any): CFrame
						if i == 1 then
							return CFrame.identity
						end
						local fast = 2.2 + 4 * s.flat + math.clamp(s.speed / 8, 0, 1) * 3
						return Move.turn(0, (9 + 9 * s.flat) * math.sin(s.time * fast - i * 1.1), 0)
					end,
				})
				local sheet = Leaf.make({
					at = function(u: number, v: number): Vector3
						local p = top:Lerp(bottom, v)
						return p:Lerp(point, u * 0.985)
					end,
					cells = if w.far then { 2, 1 } else { 6, 3 },
					thick = if w.far then 0.05 else 0.03,
					colour = Colour.mix(c.glow, 0xFFFFFF, 0.72),
				})
				-- A wedge of cheese, painted: the front lighter than the side, three holes.
				local centre = top:Lerp(bottom, 0.5):Lerp(point, 0.32)
				local wedge = Cut.poly({
					{ -0.2, -0.15 },
					{ 0.21, -0.12 },
					{ 0.21, 0.03 },
					{ -0.02, 0.15 },
					{ -0.2, 0.03 },
				})
				local top_ = Cut.poly({ { -0.2, 0.03 }, { 0.21, 0.03 }, { -0.02, 0.16 } })
				local cheese, rind =
					Colour.rich(Colour.mix(c.glow, orange, 0.35), 0.9), Colour.mix(orange, c.glow, 0.25)
				local function local_(x: number, y: number): (number, number)
					return -(x - centre.X), y - centre.Y
				end
				Lay.on(w, sheet, function(x, y)
					return wedge(local_(x, y))
				end, cheese, 0.022)
				Cut.split(sheet, function(x, y)
					return top_(local_(x, y))
				end, Colour.mix(cheese, 0xFFFFFF, 0.35))
				if not w.far then
					Cut.split(sheet, function(x, y)
						local u, v = local_(x, y)
						local best = -0.1
						for _, h in HOLES do
							best = math.max(best, h[3] - math.sqrt((u - h[1]) ^ 2 + (v - h[2]) ^ 2))
						end
						return best
					end, rind)
				end
				local first, second, third = wind.bones[1], wind.bones[2], wind.bones[3]
				local out = (point - top:Lerp(bottom, 0.5))
				local long = out.Magnitude
				local way = out.Unit
				w:Put(sheet, {
					name = "flag",
					line = 0.03,
					thin = false,
					far = true,
					tones = false,
					bind = function(x: number, y: number, z: number, to: { number }): number
						local along = (V(x, y, z) - top:Lerp(bottom, 0.5)):Dot(way) / long
						local one, two = w.Bind.soft(-0.02, 0.35, along), w.Bind.soft(0.35, 0.8, along)
						to[1], to[2], to[3], to[4], to[5], to[6] =
							first, 1 - one, second, one * (1 - two), third, one * two
						return 3
					end,
				})
			end
		end
	end,
}

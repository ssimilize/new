--!native
--[[
	Comet Jets: three thrusters a side on a joint, cream and plum, a cyan light in every nozzle. While she stands they stir
	one after the other, in small steps, like a machine that is thinking. In the flight they swing out, look back and fire:
	a tongue of light slides out of each nozzle, longest with the stroke. In a dive all six close up behind her and burn.
]]
local Build = script.Parent.Parent.Parent.Build
local Near = require(Build.Near)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

local JOINT = V(0.78, 2.78, 0.82)
-- foot and end of each, standing; fly = where it points in the flight, dive = in a dive
local JETS = {
	{ V(0.92, 3.0, 0.92), V(2.16, 3.72, 1.6), V(0.72, -0.86, 0.62), V(0.16, -1, 0.3) },
	{ V(0.96, 2.78, 0.96), V(2.26, 2.92, 1.74), V(0.95, -0.9, 0.1), V(0.24, -1, 0.02) },
	{ V(0.9, 2.56, 0.92), V(1.98, 2.02, 1.58), V(0.68, -0.94, -0.42), V(0.14, -1, -0.24) },
}

return {
	id = "cometjets",
	slot = "wings",
	name = "Comet Jets",
	set = "cometunit",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local c, Move, INDEX = w.colours, w.Move, w.Figure.INDEX
		local few = w.far
		-- On a black machine the end of each tube needs another tone than the tube.
		local plum = if math.abs(Tint.bright(c.main) - Tint.bright(c.second)) < 0.12
			then w.Shape.Colour.mix(c.second, c.accent, 0.6)
			else c.second
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local points, from = { JOINT * flip }, { 0 }
			for n, jet in JETS do
				table.insert(points, jet[1] * flip)
				table.insert(from, 1)
				table.insert(points, jet[2] * flip)
				table.insert(from, n * 2)
			end
			table.insert(points, (JETS[3][2] + V(0.5, -0.3, 0.3)) * flip)
			chains[side] = w:Chain({
				name = "jets",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local strong = s.beat / 24 * flat * (1 - dive)
					if i == 1 then
						local out = Move.spring(own, "out", flat * (1 - 0.6 * dive), 12, 0.5, dt)
						local jolt =
							Move.spring(own, "jolt", math.clamp(s.jolt.Y * 0.05, -8, 10), 14, 0.35, dt)
						local lean =
							Move.spring(own, "lean", math.clamp(s.turn * 0.07 * k, -12, 12), 10, 0.6, dt)
						return CFrame.new(k * 0.3 * out, 0, 0.12 * out) * Move.turn(0, 0, k * (jolt + lean))
					end
					local n = i // 2
					local jet = JETS[n]
					local way = (jet[2] - jet[1]).Unit
					if i % 2 == 1 then
						-- The light: it hides in the tube, and comes out as far as it burns.
						local burn = Move.beat(s.phase - 0.3 * n) * strong
						local flicker = 0.05 * Move.wave(t * 9, n * 2 + k)
						local goal = flat * (0.72 + 0.42 * math.max(0, burn) + 0.4 * dive + flicker)
						local far = Move.spring(own, i, goal, 20, 0.7, dt)
						return CFrame.new(way * V(k, 1, 1) * math.max(0, far))
					end
					-- Standing: a small step up, a small step down, each in its turn.
					local turn = (t * 0.55 + n * 0.37 + (if k > 0 then 0 else 0.5)) % 2
					local goal = (if turn < 1 then 4 else -3) * (1 - flat)
					local step = Move.spring(own, i, goal, 16, 0.55, dt)
					local open = Move.spring(own, i + 10, flat, 11 - n, 0.5, dt)
					local shut = Move.spring(own, i + 20, dive, 10, 0.65, dt)
					local stroke = Move.beat(s.phase - 0.35 * n) * strong
					local fly = jet[3]:Lerp(jet[4], shut) + V(0, 0, 0.42 * stroke)
					local goalWay = way:Lerp(fly.Unit, math.clamp(open, 0, 1.1)).Unit
					local axis = way:Cross(goalWay)
					local swing = if axis.Magnitude > 1e-4
						then CFrame.fromAxisAngle(axis.Unit, math.asin(math.min(1, axis.Magnitude)))
						else CFrame.new()
					if way:Dot(goalWay) < 0 and axis.Magnitude > 1e-4 then
						swing =
							CFrame.fromAxisAngle(axis.Unit, math.pi - math.asin(math.min(1, axis.Magnitude)))
					end
					-- Reckoned for the right side; the left one is its mirror.
					if k < 0 then
						local x, y, z, a, b, d, e, f, g, h, l, m = swing:GetComponents()
						swing = CFrame.new(-x, y, z, a, -b, -d, -e, f, g, -h, l, m)
					end
					return swing * Move.turn(0, 0, k * (step + 3 * s.open * (2 - n)))
				end,
			})
		end

		-- ── The mount on her back ──
		local mount = function(_, _, _, to)
			to[1], to[2] = INDEX.waist, 1
			return 1
		end
		w:Put(
			Sweep.make({
				path = { V(0, 2.1, 0.72), V(0, 2.55, 0.78), V(0, 3.0, 0.72) },
				wide = { 0.22, 0.25, 0.22 },
				deep = { 0.17, 0.2, 0.17 },
				square = 5,
				sides = if few then 4 else 12,
				rings = if few then 2 else 5,
				ends = { 0.4, 0.4 },
				colour = c.second,
			}),
			{
				name = "mount",
				finish = "satin",
				bind = mount,
				far = true,
				after = function(shape)
					w.Cut.split(shape, function(x, y, z)
						return if z > 0.75
							then math.min(0.085 - math.abs(x), 0.31 - math.abs(y - 2.55))
							else -0.2
					end, c.accent)
				end,
			}
		)
		w:Put(
			Sweep.make({
				path = { V(0.08, 2.5, 0.68), V(0.42, 2.62, 0.78), JOINT },
				wide = { 0.15, 0.14, 0.17 },
				sides = if few then 5 else 9,
				rings = if few then 3 else 6,
				ends = { 1, 1 },
				colour = c.second,
			}),
			{
				name = "arm",
				pair = true,
				finish = "satin",
				far = true,
				bind = function(x, _, _, to)
					local own = w.Bind.soft(0.25, 0.6, math.abs(x))
					to[1], to[2], to[3], to[4] =
						INDEX.waist, 1 - own, chains[if x > 0 then 1 else -1].bones[1], own
					return 2
				end,
			}
		)
		w:Put(
			w.Shape.new():Add(
				w.Shape.ball(0.27, if few then 1 else 2):Paint(c.second),
				CFrame.new(JOINT + V(0.04, 0, 0.06))
			),
			{
				name = "joint",
				pair = true,
				finish = "satin",
				far = true,
				bind = function(x, _, _, to)
					to[1], to[2] = chains[if x > 0 then 1 else -1].bones[1], 1
					return 1
				end,
			}
		)

		-- ── The thrusters ──
		for n, jet in JETS do
			local foot, tip = jet[1], jet[2]
			local way = (tip - foot).Unit
			local long = (tip - foot).Magnitude
			local face = way:Cross(Vector3.yAxis):Cross(way).Unit -- up on it
			local near = Near.line({ foot, tip })
			local function on(which: number): any
				return function(x, _, _, to)
					to[1], to[2] = chains[if x > 0 then 1 else -1].bones[which], 1
					return 1
				end
			end
			w:Put(
				Sweep.make({
					path = { foot, foot:Lerp(tip, 0.5), tip },
					wide = { 0.075, 0.145, 0.19, 0.215, 0.215 },
					sides = if few then 6 else 13,
					rings = if few then 4 else 8,
					ends = { if few then 0 else 1, 0 },
					colour = c.main,
				}),
				{
					name = "jet",
					pair = true,
					finish = "satin",
					far = true,
					bind = on(n * 2),
					after = function(shape)
						-- Plum: the end, cut off aslant, and the belly.
						w.Cut.split(shape, function(x, y, z)
							local p = V(math.abs(x), y, z)
							local _, t = near(p.X, p.Y, p.Z)
							local high = (p - foot - way * t * long):Dot(face)
							return math.max((t - 0.68) * long + high * 1.3, -high - 0.1)
						end, plum)
					end,
				}
			)
			w:Put(
				Sweep.make({
					path = { tip - way * 0.06, tip + way * 0.05 },
					wide = { 0.225, 0.235 },
					sides = if few then 6 else 13,
					rings = 2,
					ends = { 0, 0.12 },
					colour = plum,
				}),
				{ name = "ring", pair = true, finish = "satin", bind = on(n * 2), far = true }
			)
			-- The light in the nozzle, a little dome: one sees it from the front as well.
			w:Put(
				Sweep.make({
					path = { tip - way * 0.02, tip + way * 0.17 },
					wide = { 0.185, 0.185 },
					sides = if few then 6 else 10,
					rings = if few then 3 else 5,
					ends = { 0, 1 },
					colour = function(t)
						return w.Shape.Colour.mix(c.glow, 0xFFFFFF, 0.55 * w.Bind.soft(0.7, 1, t))
					end,
				}),
				{ name = "light", pair = true, finish = "glow", bind = on(n * 2), far = true }
			)
			-- And what it burns: standing it is inside the tube.
			w:Put(
				Sweep.make({
					path = { tip - way * 1.12, tip - way * 0.55, tip + way * 0.02 },
					wide = { 0.1, 0.15, 0.13, 0.065, 0 },
					sides = if few then 5 else 9,
					rings = if few then 3 else 7,
					ends = { 0, 0 },
					colour = function(t)
						return w.Shape.Colour.mix(0xFFFFFF, c.glow, w.Bind.soft(0.2, 0.75, t))
					end,
				}),
				{ name = "fire", pair = true, finish = "glow", bind = on(n * 2 + 1), far = true }
			)
		end
	end,
}

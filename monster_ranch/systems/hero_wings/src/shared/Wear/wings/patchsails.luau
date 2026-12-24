--!native
--[[
	Patchwork Sails: two sails of an old ship on wooden spars, one crimson patch on each, thin ropes. Standing they hang nearly
	still, breathe with the air, and now and then she takes them in a little. In the flight the spars beat; with every stroke the
	cloth fills and the boom opens, on the way up it falls slack. When she turns, their free edge flaps.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

-- Read off the sheet: from behind x and y, from the side how far they lean back. All of a sail lies in one plane.
local function on(x: number, y: number, out: number?): Vector3
	return V(x, y, 0.77 + 0.492 * (x - 0.58) + 0.077 * (y - 2.74)) + V(-0.4405, -0.069, 0.895) * (out or 0)
end
local OUT = V(-0.4405, -0.069, 0.895)

local SPAR = { { 0.17, 2.655 }, { 0.9, 2.93 }, { 1.62, 3.2 }, { 2.33, 3.47 } }
-- (Its inner end lies in front of the cloth: from behind one sees only the hem there, as drawn.)
local BOOM = {
	{ 0.78, 2.45, -0.07 },
	{ 0.98, 2.43, -0.07 },
	{ 1.14, 2.365, -0.045 },
	{ 1.27, 2.29 },
	{ 1.6, 2.13 },
	{ 1.93, 1.95 },
}
-- The cloth: along the spar, along the boom.
local TOP = { { 0.575, 2.75 }, { 2.21, 3.37 } }
local LOW = { { 0.72, 2.42 }, { 0.98, 2.4 }, { 1.27, 2.29 }, { 1.6, 2.13 }, { 1.9, 1.965 } }

local function line(list: { { number } }): { Vector3 }
	local points = {}
	for i, p in list do
		points[i] = on(p[1], p[2], p[3])
	end
	return points
end

-- The height of a line over x.
local function height(list: { { number } }, x: number): number
	for i = 2, #list do
		local p, q = list[i - 1], list[i]
		if x <= q[1] or i == #list then
			return p[2] + (q[2] - p[2]) * (x - p[1]) / (q[1] - p[1])
		end
	end
	return 0
end

-- The shade as the set sheets paint it (as Lay.tone of the clothes): cream to sand, wine to deeper wine.
local function tone(colour: number): number
	local pale = math.clamp((Tint.bright(colour) - 0.35) / 0.3, 0, 1)
	local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
	r, g, b = r * (0.8 + 0.12 * pale), g * (0.745 + 0.12 * pale), b * (0.84 - 0.02 * pale)
	return math.floor(r + 0.5) * 65536 + math.floor(g + 0.5) * 256 + math.floor(b + 0.5)
end

return {
	id = "patchsails",
	slot = "wings",
	name = "Patchwork Sails",
	set = "crosswind",
	tier = 4,
	channels = { "second", "main", "metal" },
	make = function(w)
		local c, Cut, Move, mix, soft = w.colours, w.Cut, w.Move, w.Shape.Colour.mix, w.Bind.soft
		local few = w.far
		local canvas = mix(c.second, 0xFFFFFF, 0.16)
		local wood = mix(c.metal, 0xA4643C, 0.78)
		local rope = mix(mix(c.second, c.metal, 0.12), 0xC9A47C, 0.22)
		local knot = mix(wood, rope, 0.35)
		-- (White cloth on white: then the patch is golden.)
		local patch = Tint.seen(
			if math.abs(Tint.bright(c.main) - Tint.bright(canvas)) < 0.25
				then mix(c.metal, 0xB4622E, 0.25)
				else c.main,
			canvas,
			0.25
		)
		local thread = mix(c.second, c.metal, 0.35)

		-- ── Bones ──
		local HINGE, BELLY, LEECH = on(0.62, 2.55), on(1.35, 2.72), on(2.02, 2.68)
		local chains, straps = {}, {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local function own(point: Vector3): Vector3
				return point * flip
			end
			chains[side] = w:Chain({
				name = "sail",
				kind = "own",
				side = side,
				above = "waist",
				points = {
					own(on(0.24, 2.69)), -- 1 the spar
					own(on(1.3, 3.09)), -- 2 its outer half: old wood gives a little
					own(HINGE), -- 3 the boom
					own(BELLY), -- 4 the belly of the cloth
					own(LEECH), -- 5 the free edge
					own(on(0.28, 2.66, 0.1)), -- 6 the rope below
					own(on(1.0, 1.85, 0.1)),
				},
				from = { 0, 1, 1, 1, 2, 1 },
				move = function(i: number, s: any): CFrame
					local own_, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local strong = s.beat / 24 * flat * (1 - dive)
					local rest = 1 - flat
					local turning = math.clamp(math.abs(s.turn) / 110, 0, 1)
					local out = OUT * V(k, 1, 1)
					-- Standing she takes them in a little, slowly, and lets them out again.
					local furl = math.max(0, math.sin(t * 0.42) - 0.35) / 0.65 * rest
					if i == 1 then
						local stroke = Move.beat(s.phase) * strong
						local tilt = Move.spring(own_, "tilt", flat * (56 + 26 * dive), 9, 0.55, dt)
						local lift = Move.spring(
							own_,
							"lift",
							flat * (4 - 22 * dive) + s.open * 4 + math.clamp(s.jolt.Y * 0.05, -9, 12),
							11,
							0.42,
							dt
						)
						local lean =
							Move.spring(own_, "lean", math.clamp(s.turn * 0.07 * k, -11, 11), 8, 0.5, dt)
						return Move.turn(tilt, 0, 0)
							* Move.turn(
								0,
								k * (flat * (10 - 14 * dive) - 15 * (0.5 - 0.5 * stroke) * math.abs(strong)),
								k * (lift + lean + 21 * stroke + 1.4 * math.sin(t * 1.1) * rest)
							)
					elseif i == 2 then
						local late = Move.beat(s.phase - 0.6) * strong
						return Move.turn(0, 0, k * (7 * late + 0.5 * math.sin(t * 1.1 - 0.7) * rest))
					elseif i == 3 then
						-- Away from the spar when the wind stands in the cloth.
						local late = Move.beat(s.phase - 0.75) * strong
						local wide = Move.spring(own_, "boom", flat * (7 - 20 * dive), 8, 0.45, dt)
						return Move.turn(
							0,
							0,
							-k * (wide - 12 * late + 1.2 * math.sin(t * 0.9) * rest - 9 * furl)
						)
					elseif i == 4 then
						local late = Move.beat(s.phase - 0.9) * strong
						local full = Move.spring(
							own_,
							"full",
							flat * (0.15 - 0.12 * dive) + math.clamp(s.air.Z * 0.012, -0.06, 0.14),
							9,
							0.4,
							dt
						)
						return CFrame.new(
							out
								* (
									full
									- 0.12 * late
									+ (0.035 * math.sin(t * 0.9 - 0.6) + 0.05 * furl) * rest
								)
						)
					elseif i == 5 then
						local quick = math.sin(t * 15) * (0.02 * flat + 0.06 * turning)
							+ math.sin(t * 23 + 1) * 0.025 * turning
						local late = Move.beat(s.phase - 1.25) * strong
						return CFrame.new(
							out * (quick - 0.07 * late + 0.02 * math.sin(t * 1.3 - 1.4) * rest)
								+ V(-k * 0.05 * turning * (0.5 + 0.5 * math.sin(t * 15 + 1)), 0, 0)
						)
					end
					-- The rope hangs, whatever way the spar looks.
					local swing = Move.spring(
						own_,
						"swing",
						flat * -16 + math.clamp(s.jolt.Z * 0.1, -14, 14),
						6,
						0.25,
						dt
					)
					return Move.turn(
						swing + 2 * math.sin(t * 1.2 - 1),
						0,
						k * (1.6 * math.sin(t * 0.95) - 5 * flat)
					)
				end,
			})
		end

		local function split(x: number, to: { number }, at: number, bones: { number }, share: number): number
			local s = soft(0.7, 1.75, x)
			to[at + 1], to[at + 2], to[at + 3], to[at + 4] = bones[1], share * (1 - s), bones[2], share * s
			return at + 4
		end
		local function onSpar(x: number, _: number, _: number, to: { number }): number
			local bones = chains[if x > 0 then 1 else -1].bones
			return split(math.abs(x), to, 0, bones, 1) // 2
		end
		local function onBoom(x: number, _: number, _: number, to: { number }): number
			to[1], to[2] = chains[if x > 0 then 1 else -1].bones[3], 1
			return 1
		end
		local function onCloth(x: number, y: number, _: number, to: { number }): number
			local bones = chains[if x > 0 then 1 else -1].bones
			local u = math.abs(x)
			local high, low = height(TOP, u), height(LOW, u)
			local v = math.clamp((high - y) / math.max(high - low, 0.05), 0, 1)
			local mid = soft(0.08, 0.5, math.min(v, 1 - v))
			local edge = soft(1.45, 2.1, u)
			local inner = soft(0.6, 1.1, u)
			local free = mid * math.max(inner, edge)
			local at = split(u, to, 0, bones, (1 - free) * (1 - v))
			to[at + 1], to[at + 2] = bones[3], (1 - free) * v
			to[at + 3], to[at + 4] = bones[4], free * (1 - edge)
			to[at + 5], to[at + 6] = bones[5], free * edge
			return (at + 6) // 2
		end

		-- ── The cloth ──
		local top, low = Leaf.edge(line(TOP), 2), Leaf.edge(line(LOW), 6)
		local sail = Leaf.make({
			at = function(u, v)
				local p = top(u):Lerp(low(u), v)
				local round = 4 * v * (1 - v)
				-- Its free edge stands out in a bow, its middle bellies to the back.
				return p
					+ V(0.1, 0.02, 0.05) * (round * u ^ 3)
					+ OUT * (0.075 * round * math.sin(math.pi * u ^ 0.8))
			end,
			cells = if few then { 6, 4 } else { 10, 6 },
			thick = if few then 0.07 else 0.035,
			colour = canvas,
			crisp = 50,
		})
		-- Creases: they run from where the cloth is tied.
		local lines = Cut.strokes({
			{ { V(0.66, 2.69, 0), V(1.0, 2.7, 0), V(1.4, 2.695, 0) }, { 0.011, 0.008, 0.002 } },
			{ { V(1.92, 2.04, 0), V(1.915, 2.12, 0), V(1.93, 2.21, 0) }, { 0.012, 0.008, 0 } },
			{ { V(1.27, 2.34, 0), V(1.265, 2.4, 0), V(1.29, 2.46, 0) }, { 0.011, 0.007, 0 } },
		})
		local shades = Cut.strokes({
			{ { V(0.66, 2.71, 0), V(0.95, 2.72, 0), V(1.45, 2.7, 0) }, { 0.05, 0.036, 0.003 } },
			{ { V(2.13, 3.3, 0), V(2.07, 3.17, 0), V(1.96, 2.97, 0) }, { 0.05, 0.036, 0.003 } },
			{ { V(1.9, 2.05, 0), V(1.91, 2.16, 0), V(1.92, 2.32, 0) }, { 0.04, 0.025, 0.002 } },
			{ { V(1.72, 2.12, 0), V(1.76, 2.2, 0), V(1.83, 2.28, 0) }, { 0.022, 0.016, 0.002 } },
			{ { V(1.29, 2.33, 0), V(1.3, 2.43, 0), V(1.29, 2.55, 0) }, { 0.035, 0.022, 0.002 } },
			{ { V(1.36, 2.33, 0), V(1.44, 2.41, 0), V(1.56, 2.5, 0) }, { 0.032, 0.026, 0.002 } },
			{ { V(0.77, 2.43, 0), V(0.81, 2.5, 0), V(0.83, 2.57, 0) }, { 0.03, 0.02, 0.002 } },
		})
		-- The patch: a square with round corners, a little askew; two stitches at each side.
		local PX, PY, HALF = 1.81, 2.735, 0.232
		local turn = math.rad(4)
		local pc, ps = math.cos(turn), math.sin(turn)
		local function box(u: number, v: number, a: number, b: number, r: number): number
			local p, q = math.abs(u) - a + r, math.abs(v) - b + r
			return r - math.sqrt(math.max(p, 0) ^ 2 + math.max(q, 0) ^ 2) - math.min(math.max(p, q), 0)
		end
		local function square(x: number, y: number): number
			local u, v = math.abs(x) - PX, y - PY
			return box(u * pc + v * ps, v * pc - u * ps, HALF, HALF * 0.97, 0.05)
		end
		local STITCH = {
			{ -0.1, 1, 0.08 },
			{ 0.1, 1, -0.06 },
			{ -0.1, -1, 0.1 },
			{ 0.1, -1, 0.04 },
			{ 1, 0.09, 0.08 },
			{ 1, -0.1, -0.06 },
			{ -1, 0.1, 0.05 },
			{ -1, -0.09, 0.09 },
		}
		local function stitches(x: number, y: number): number
			local a, b = math.abs(x) - PX, y - PY
			local u, v = a * pc + b * ps, b * pc - a * ps
			local best = -0.4
			for _, o in STITCH do
				local across = math.abs(o[1]) == 1
				local p, q = u - o[1] * (if across then HALF else 1), v - o[2] * (if across then 1 else HALF)
				if across then
					best = math.max(best, box(p, q - o[3] * p, 0.045, 0.016, 0.015))
				else
					best = math.max(best, box(p - o[3] * q, q, 0.016, 0.045, 0.015))
				end
			end
			return best
		end
		local function print_(rule: any, more: number): any
			return function(x, y)
				return rule(x, y) + more
			end
		end
		if few then
			Cut.split(sail, square, patch)
		else
			Cut.split(sail, function(x, y)
				return lines(math.abs(x), y, 0)
			end, w.ink)
			Cut.split(sail, print_(square, 0.017), w.ink)
			Cut.split(sail, print_(square, -0.017), patch)
			Cut.split(sail, print_(stitches, 0.02), w.ink)
			Cut.split(sail, stitches, thread)
			-- Where spar and boom lie on the cloth.
			Cut.split(sail, function(x, y)
				local u = math.abs(x)
				return math.max(
					0.1 - (height(SPAR, u) - y) * 0.93,
					0.045
						+ 0.03 * soft(0.8, 1.9, u)
						- 0.16 * (1 - soft(1.12, 1.27, u))
						- (y - height(BOOM, u)) * 0.92
				)
			end, w.ink)
		end
		w:Put(sail, {
			name = "sail",
			pair = true,
			finish = "matt",
			far = true,
			thin = false,
			line = if few then 0.02 else 0.034,
			bind = onCloth,
			tones = {
				tint = tone,
				drawn = function(x: number, y: number, _: number): number
					local u = math.abs(x)
					if square(u, y) > 0 then
						return -0.1
					end
					return math.max(shades(u, y, 0), 0.17 - (height(SPAR, u) - y) * 0.93)
				end,
			},
		})

		-- ── Spar and boom ──
		local spar, way = line(SPAR), nil
		way = (spar[4] - spar[1]).Unit
		local down = way:Cross(OUT).Unit
		if down.Y > 0 then
			down = -down
		end
		local function rod(name: string, path: any, wide: any, rings: number, bind: any, over: any)
			w:Put(
				Sweep.make({
					path = path,
					wide = wide,
					out = OUT,
					sides = if few then 5 else 8,
					rings = if few then 4 else rings,
					ends = { 0.6, 0.6 },
					colour = wood,
				}),
				{
					name = name,
					pair = true,
					finish = "matt",
					far = true,
					line = if few then 0.02 else 0.034,
					bind = bind,
					tones = {
						tint = function(colour)
							return mix(tone(colour), colour, 0.25)
						end,
						drawn = over,
					},
				}
			)
		end
		rod("spar", spar, { 0.083, 0.078, 0.083, 0.095 }, 9, onSpar, function(x, y)
			return (height(SPAR, math.abs(x)) - y) * 0.93 - 0.022
		end)
		rod("boom", line(BOOM), { 0.034, 0.042, 0.05, 0.054, 0.058, 0.062 }, 9, onBoom, function(x, y)
			return (height(BOOM, math.abs(x)) - y) * 0.92 - 0.015
		end)

		-- ── What ties them: ropes wound around, knots ──
		local function wrap(at: Vector3, along: Vector3, long: number, r: number, colour: number, bind: any)
			w:Put(
				Sweep.make({
					path = { at - along * long / 2, at + along * long / 2 },
					wide = r,
					out = OUT,
					sides = 8,
					rings = 2,
					ends = { 0, 0 },
					colour = colour,
				}),
				{
					name = "wrap",
					pair = true,
					finish = "matt",
					line = 0.028,
					thin = false,
					bind = bind,
					tones = {
						tint = tone,
						drawn = function(x, y, z)
							return (V(math.abs(x), y, z) - at):Dot(down) - r * 0.25
						end,
					},
				}
			)
		end
		local function knob(at: Vector3, r: Vector3, colour: number, bind: any)
			w:Put(
				Sweep.make({
					path = { at + V(0, r.Y, 0), at - V(0, r.Y, 0) },
					wide = r.X,
					deep = r.Z,
					sides = if few then 5 else 8,
					rings = if few then 3 else 6,
					colour = colour,
				}),
				{
					name = "knot",
					pair = true,
					finish = "matt",
					far = true,
					line = if few then 0.018 else 0.03,
					bind = bind,
					tones = {
						tint = tone,
						drawn = function(x, y)
							return (at.Y - y) + (at.X - math.abs(x)) * 0.5 - r.Y * 0.25
						end,
					},
				}
			)
		end
		knob(on(1.915, 1.955), V(0.1, 0.1, 0.1), wood, onBoom)
		if few then
			return
		end
		wrap(on(0.53, 2.79), (way + down * 0.12).Unit, 0.075, 0.115, rope, onSpar)
		wrap(on(0.27, 2.693), (way - down * 0.15).Unit, 0.07, 0.112, rope, onSpar)
		wrap(on(2.14, 3.398), (way + down * 0.2).Unit, 0.085, 0.122, rope, onSpar)
		knob(on(2.12, 3.27), V(0.05, 0.11, 0.05), rope, onSpar)
		knob(on(0.61, 2.7), V(0.06, 0.1, 0.05), rope, onSpar)
		knob(on(1.27, 2.27), V(0.09, 0.075, 0.075), knot, onBoom)
		knob(on(0.72, 2.4), V(0.062, 0.06, 0.055), mix(knot, rope, 0.4), onBoom)
		wrap(on(1.72, 2.068), (on(1.93, 1.95) - on(1.6, 2.13)).Unit, 0.06, 0.09, rope, onBoom)

		-- ── The rope that hangs from the spar to the boom ──
		local function cord(
			name: string,
			path: { Vector3 },
			wide: any,
			rings: number,
			colour: number,
			bind: any
		)
			local shape, curve = Sweep.make({
				path = path,
				wide = wide,
				out = OUT,
				sides = 6,
				rings = rings,
				ends = { 0.5, 0.5 },
				colour = colour,
				place = true,
			})
			w:Put(shape, {
				name = name,
				pair = true,
				finish = "matt",
				line = 0.028,
				bind = bind,
				tones = { tint = tone, level = 0.05 },
			})
			return curve
		end
		cord(
			"rope",
			{
				on(0.27, 2.68, 0.12),
				V(0.31, 2.4, 0.76),
				V(0.52, 2.09, 0.86),
				V(0.84, 1.885, 0.97),
				V(1.18, 1.81, 1.07),
				V(1.5, 1.88, 1.18),
				on(1.72, 2.06, 0.07),
			},
			0.042,
			18,
			rope,
			function(x, y, _, to)
				local bones = chains[if x > 0 then 1 else -1].bones
				local u = math.abs(x)
				local start = if u < 0.6 then soft(2.35, 2.68, y) else 0
				local ending = soft(0.85, 1.7, u)
				to[1], to[2], to[3], to[4], to[5], to[6] =
					bones[1], start, bones[6], (1 - start) * (1 - ending), bones[3], ending
				return 3
			end
		)

		-- ── Two loose ends ──
		for n, one in
			{
				{
					{ V(0.4, 2.62, 0.72), V(0.41, 2.42, 0.78), V(0.47, 2.2, 0.84), V(0.53, 1.95, 0.92) },
					{ 0.036, 0.045, 0.05, 0.036 },
					wood,
				},
				{
					{ V(0.47, 2.64, 0.78), V(0.43, 2.46, 0.83), V(0.43, 2.28, 0.87), V(0.475, 2.1, 0.92) },
					{ 0.034, 0.034, 0.036, 0.042 },
					rope,
				},
			}
		do
			local path = one[1] :: any
			straps[n] = {}
			for side = 1, -1, -2 do
				local points = {}
				for i, p in w.Lock.along(w.Lock.soft(path, 6), 3) do
					points[i] = p * V(side, 1, 1)
				end
				straps[n][side] = w:Chain({
					name = "strap",
					kind = "cloth",
					side = side,
					above = "waist",
					points = points,
					stiff = 0.4,
					damp = 0.4,
					heavy = 0.7,
					wind = 0.8,
				})
			end
			local right, left = w.Bind.chain(straps[n][1]), w.Bind.chain(straps[n][-1])
			cord("strap", path, one[2], 8, one[3] :: any, function(x, y, z, to)
				return (if x > 0 then right else left)(x, y, z, to)
			end)
		end
	end,
}

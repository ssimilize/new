--!native
--[[
	Sleeves in the Wind: the sleeves of the jacket round her hips never hang still: they stream out to both sides, white stripe and
	knitted cuff at the end. Over her right shoulder a ball hangs in the air and turns; three stripes trail it like the tail of a
	comet. In the flight the sleeves beat, the cuffs last, like a whip; the ball runs in a small circle behind her shoulder and draws
	its own way behind it. When she lands it bounces twice on her shoulder. Measures: design/hero/anime/setpoint.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Court = require(HeroWear.Build.Court)
local Lay = require(HeroWear.Build.Lay)
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Near = require(Build.Near)
local Puff = require(Build.Puff)
local Sweep = require(Build.Sweep)

local V = Vector3.new
local abs, max, min, sin, cos, clamp = math.abs, math.max, math.min, math.sin, math.cos, math.clamp

-- The right sleeve, from the shoulder of the jacket (behind her hip) to the cuff.
local SLEEVE = {
	V(0.34, 1.9, 0.44),
	V(0.66, 1.76, 0.74),
	V(1.05, 1.82, 0.94),
	V(1.42, 2.13, 1.03),
	V(1.74, 2.55, 1.02),
	V(2.02, 2.9, 0.96),
	V(2.22, 3.08, 0.9),
}
local WIDE = { 0.125, 0.15, 0.17, 0.185, 0.19, 0.185, 0.14 }
local DEEP = { 0.08, 0.09, 0.1, 0.105, 0.105, 0.1, 0.085 }
-- In a dive: where each piece of it points, in degrees over the level.
local BACK = { -38, -45, -52, -58, -61, -63 }

-- (Farther out than the sketch says: her head is a big ball, and her hair stands around it.)
local BALL, R = V(1.72, 3.84, 0.96), 0.4
local TAIL = {
	BALL,
	V(1.86, 3.2, 1.2),
	V(1.6, 2.5, 1.45),
	V(1.02, 1.84, 1.62),
	V(0.3, 1.4, 1.64),
	V(-0.45, 1.25, 1.52),
	V(-1.1, 1.36, 1.34),
}
local NODES = 7 -- pieces of the tail
-- Each stripe: how far beside the middle one at the ball and at the end, its pieces { from, to }.
local STRIPES = {
	{ 0, 0, { { 0.07, 0.8 }, { 0.845, 1 } } },
	{ 0.24, 0.17, { { 0.09, 0.5 }, { 0.56, 0.72 } } },
	{ -0.24, -0.17, { { 0.08, 0.6 }, { 0.655, 0.86 } } },
}

-- How far down on her shoulder the ball is, so many seconds after she landed: a fall, two bounces, up again.
local function bounce(t: number): number
	if t < 0.24 then
		return (t / 0.24) ^ 2
	elseif t < 0.66 then
		local u = (t - 0.24) / 0.42
		return 1 - 0.62 * 4 * u * (1 - u)
	elseif t < 0.94 then
		local u = (t - 0.66) / 0.28
		return 1 - 0.3 * 4 * u * (1 - u)
	end
	return 1 - math.min((t - 0.94) / 0.6, 1) ^ 0.7
end
local SHOULDER = V(1.14, 3.32, 0.46)

return {
	id = "sleeves",
	slot = "wings",
	name = "Sleeves in the Wind",
	set = "setpoint",
	tier = 4,
	channels = { "accent", "second", "main", "glow" },
	make = function(w)
		local c, Move, mix, Cut = w.colours, w.Move, w.Colour.mix, w.Cut
		local few = w.far
		local orange, white = c.accent, c.second
		local cream = mix(white, c.glow, 0.34)
		local deep = Lay.tone(orange)

		-- ─── The sleeves ─────────────────────────────────────────────────────────────
		local fit, before = {}, 0
		for i = 1, 6 do
			local way = SLEEVE[i + 1] - SLEEVE[i]
			local need = BACK[i] - math.deg(math.atan2(way.Y, way.X))
			fit[i] = need - before
			before = need
		end
		local chains = {}
		for side = 1, -1, -2 do
			local points = {}
			for i, p in SLEEVE do
				points[i] = p * V(side, 1, 1)
			end
			chains[side] = w:Chain({
				name = "sleeve",
				kind = "own",
				side = side,
				above = "root",
				points = points,
				move = function(i: number, s: any): CFrame
					local own, dt, flat, k = s.own, s.dt, s.flat, s.side
					local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
					local late = (i - 1) * 0.72
					local run = Move.spring(own, "run", clamp(s.speed / 15, 0, 1) * (1 - flat), 5, 0.6, dt)
					local lie = Move.spring(own, "lie", dive, 7, 0.6, dt)
					-- A wave runs out to the cuff; the two are never at the same place of it.
					local t = s.time * (1.7 + 2.6 * run + 2.4 * flat + 5 * dive) + (if k > 0 then 0 else 1.9)
					local much = (2.4 + 1.3 * i) * (1 + 0.5 * run - 0.45 * flat)
					local wave = sin(t - late) * much
					-- The stroke: from the hip small, at the cuff large and late.
					local beat = Move.beat(s.phase - late) * s.beat / 24 * flat * (1 - lie)
					local stroke = beat * (if i == 1 then 15 else 5 + 1.7 * i)
					local drop = Move.spring(
						own,
						i,
						clamp(s.air.Y * 0.9 * (1 - flat) - s.jolt.Y * 0.04, -13, 16),
						12 - i,
						0.3,
						dt
					)
					local rudder =
						Move.spring(own, i + 10, clamp(-s.turn * 0.05, -9, 9) * flat, 9 - i * 0.6, 0.3, dt)
					local roll = wave + stroke + drop * (if i == 1 then 1 else 0.4) + fit[i] * lie
					if i == 1 then
						-- Whoever flies behind her sees them as one sees them standing: broad side to him.
						local tilt = Move.spring(own, "tilt", flat * (52 - 34 * dive), 8, 0.6, dt)
						return Move.turn(tilt, 0, 0)
							* Move.turn(0, -k * 34 * run, k * (roll - 6 * flat * (1 - lie)) + rudder)
					end
					return Move.turn(wave * 0.45, -k * 5 * run, k * roll + rudder)
				end,
			})
		end
		local function on(x: number): any
			return chains[if x > 0 then 1 else -1]
		end
		local binds = { [1] = w.Bind.chain(chains[1], 0.05), [-1] = w.Bind.chain(chains[-1], 0.05) }
		local function along(x: number, y: number, z: number, out: { number }): number
			return binds[if x > 0 then 1 else -1](x, y, z, out)
		end

		local size = 0
		for i = 2, #SLEEVE do
			size += (SLEEVE[i] - SLEEVE[i - 1]).Magnitude
		end
		local tube, soft = Sweep.make({
			path = SLEEVE,
			wide = WIDE,
			deep = DEEP,
			out = V(0.1, 0.25, 1).Unit,
			square = 2.3,
			sides = if few then 7 else 12,
			rings = if few then 11 else 18,
			ends = { 0.6, 0 },
			-- Soft folds: the cloth swells between them.
			wave = if few
				then nil
				else function(t, degrees)
					return 1 + 0.05 * sin(t * 34 + 1.6 * sin(math.rad(degrees)))
				end,
			colour = orange,
			place = true,
		})
		local function wide(p: number): number
			local at = clamp(p, 0, 1) * (#WIDE - 1)
			local i = min(math.floor(at), #WIDE - 2)
			return WIDE[i + 1] + (WIDE[i + 2] - WIDE[i + 1]) * (at - i)
		end
		-- The white stripe down its broad side, and its two lines.
		local function stripe(p: number, q: number): number
			return 0.052 + 0.012 * p - abs(q) * wide(p)
		end
		Cut.split(tube, function(_, _, _, _, _, _, p, q)
			return stripe(p, q) + (if few then 0.012 else 0)
		end, white)
		if not few then
			-- Its shade: along the lower edge, and where it bends out of the wind.
			Cut.split(tube, function(_, _, _, _, _, _, p, q)
				return (-q - 0.52 + 0.14 * sin(p * 17 + 0.6)) * wide(p)
			end, function(_, _, _, _, _, _, colour)
				return Lay.tone(colour)
			end)
			Cut.split(tube, function(_, _, _, _, _, _, p, q)
				return 0.0085 - abs(stripe(p, q))
			end, w.ink)
		end
		if not few then
			-- Folds: short strokes from the lower edge inwards, some from the upper one.
			local FOLDS = {
				{ 0.1, -1, 0.10 },
				{ 0.2, 1, -0.08 },
				{ 0.31, -1, 0.09 },
				{ 0.4, -1, 0.05 },
				{ 0.5, 1, -0.09 },
				{ 0.63, -1, 0.1 },
				{ 0.74, 1, -0.07 },
				{ 0.86, -1, 0.06 },
				{ 0.91, 1, -0.05 },
			}
			Cut.split(tube, function(_, _, _, _, _, _, p, q)
				local best = -0.1
				for _, one in FOLDS do
					local u = q * one[2] -- 1 at its edge
					if u > 0.42 then
						local off = abs((p - one[1]) * size - one[3] * (1 - u) * 1.6)
						best = max(best, 0.013 * (u - 0.42) / 0.58 - off)
					end
				end
				return best
			end, w.ink)
		end
		w:Put(tube, {
			name = "sleeve",
			pair = true,
			bind = along,
			home = "waist",
			far = true,
			line = if few then 0.02 else 0.034,
			thin = if few then false else 0.7,
			tones = false,
		})
		local last = soft[#soft] - soft[#soft - 3]
		local place = Court.place(soft[#soft] - last.Unit * 0.02, last, V(0, 0.1, 1))
		local cuff = Puff.at(
			Court.cuff(w, {
				wide = 0.165,
				deep = 0.125,
				long = 0.23,
				colour = white,
				rib = mix(Lay.tone(white), w.ink, 0.3),
				inside = deep,
			}),
			place
		)
		local back = place:Inverse()
		w:Put(cuff, {
			name = "cuff",
			pair = true,
			bind = function(x, _, _, out)
				out[1], out[2] = on(x).bones[6], 1
				return 1
			end,
			home = "waist",
			far = true,
			line = if few then false else 0.034,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local p = back * V(x, y, z)
					return if p.Y > 0.19 then -0.1 else p.X - 0.07
				end,
			},
		})

		-- ─── The ball and its tail ───────────────────────────────────────────────────
		local line = w.Lock.along(w.Lock.soft(TAIL, 8), NODES + 1)
		local FACE = V(0.05, 0.12, 1).Unit
		local function frame(way: Vector3, face: Vector3): CFrame
			local y = way.Unit
			local x = y:Cross(face)
			x = if x.Magnitude > 1e-3 then x.Unit else Vector3.xAxis
			return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
		end
		local undo = {}
		for n = 0, NODES do
			local a, b = line[max(n, 1)], line[min(n + 2, NODES + 1)]
			undo[n] = frame(b - a, FACE):Inverse()
		end
		-- bone 1 = the ball, bone n + 2 = place n of the tail; each is free.
		local points, from = { BALL }, { 0 }
		for n = 0, NODES do
			points[n + 2], from[n + 2] = line[n + 1], 0
		end
		points[NODES + 3] = line[NODES + 1] + V(-0.3, 0, 0)
		local comet = w:Chain({
			name = "comet",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local own, dt = s.own, s.dt
				if i == 1 then
					-- Once a step: where everything is now.
					local flat = Move.spring(own, "flat", s.flat, 6, 0.8, dt)
					local dive =
						Move.spring(own, "dive", clamp((s.sweep - 26) / 16, 0, 1) * s.flat, 5, 0.8, dt)
					local run = clamp(s.speed / 15, 0, 1) * (1 - s.flat)
					local now = {}
					local t = s.time
					local hit = if s.event == "land" and s.since < 1.54
						then bounce(s.since) * (1 - flat)
						else 0
					for n = 0, NODES do
						local u = n / NODES
						-- Standing: it hangs in the air, a slow wave runs down the tail; running it is left behind.
						local rest = line[n + 1]
							+ V(
								0.05 * sin(t * 1.3 - u * 4) * (0.4 + u),
								0.075 * sin(t * 1.7 - u * 3.4),
								0.05 * cos(t * 1.1 - u * 5) * u + run * (0.12 + 0.5 * u)
							)
						-- Flying: the way it has just flown, a circle behind her right shoulder, drawn out backwards.
						local angle = t * 2.5 - u * (3.4 - 1.2 * dive)
						local round = 0.3 + 0.16 * u - 0.12 * dive
						local air = V(
							1.3 + 0.35 * dive + round * cos(angle) + 0.3 * u,
							3.1 + 0.25 * dive - (2.7 + 1.7 * dive) * u,
							1.72 + 0.1 * dive + round * sin(angle) - 0.1 * u
						)
						local goal = rest:Lerp(air, flat)
						local quick = 13 - 7 * u
						local turn = clamp(s.turn, -140, 140) * 0.0045 * (0.3 + u)
						now[n] = V(
							Move.spring(own, n * 3 + 1, goal.X + turn, quick, 0.6, dt),
							Move.spring(
								own,
								n * 3 + 2,
								goal.Y - clamp(s.jolt.Y * 0.002, -0.2, 0.2),
								quick,
								0.6,
								dt
							),
							Move.spring(own, n * 3 + 3, goal.Z, quick, 0.6, dt)
						)
						if hit > 0 then
							now[n] += (SHOULDER - BALL) * (hit * (1 - u) ^ 2)
						end
					end
					own.now = now
					own.face = FACE:Lerp(V(0.1, -0.55, 0.85), flat)
					-- It turns slowly; its shade stays below, also for whoever flies behind.
					local spin = CFrame.Angles(0, t * 0.55 + 1.6 * flat * sin(t * 0.8), 0)
					return CFrame.new(now[0] - BALL)
						* CFrame.Angles(math.rad(58) * flat, 0, 0)
						* CFrame.Angles(0, 0, -0.12)
						* spin
				end
				local n = i - 2
				local now = own.now
				local way = now[min(n + 1, NODES)] - now[max(n - 1, 0)]
				if way.Magnitude < 1e-3 then
					way = V(0, -1, 0)
				end
				return CFrame.new(now[n] - line[n + 1]) * frame(way, own.face) * undo[n]
			end,
		})

		-- ── The ball: twelve bowed panels, three and three ──
		local rows, many = {}, if few then 5 else 11
		for i = 0, many do
			local a = math.pi * (0.06 + 0.88 * i / many)
			rows[i + 1] = { -R * cos(a), R * sin(a) }
		end
		local ball = w.Loft.make(rows, { sides = if few then 11 else 20, crisp = 100, colour = cream })
		local CORNERS, SIDES = {}, {}
		local lean = CFrame.Angles(0.5, 0.35, 0.3)
		for n, one in { V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1) } do
			CORNERS[n] = lean:VectorToWorldSpace(one.Unit)
			SIDES[n] = CORNERS[n]:Cross(lean:VectorToWorldSpace(V(0.2, 1, 0.3 * n).Unit)).Unit
		end
		-- Which three it belongs to, studs to their edge, and how far across them.
		local function panel(x: number, y: number, z: number): (number, number, number)
			local d = V(x, y, z).Unit
			local best, second, which = -2, -2, 1
			for n, one in CORNERS do
				local v = d:Dot(one)
				if v > best then
					best, second, which = v, best, n
				elseif v > second then
					second = v
				end
			end
			local axis: Vector3, e: Vector3 = CORNERS[which], SIDES[which]
			-- They are bowed: across turns a little farther out.
			local f = axis:Cross(e)
			local bow = 1.15 * (1 - best)
			return which, (best - second) / 1.633 * R, d:Dot(e) * cos(bow) + d:Dot(f) * sin(bow)
		end
		local STRIP = 0.3
		Cut.split(ball, function(x, y, z)
			local which, _, s = panel(x, y, z)
			local inner = (STRIP - abs(s)) * R
			return if which % 2 == 1 then inner else -inner
		end, c.main)
		if not few then
			Cut.split(ball, function(x, y, z)
				local _, edge, s = panel(x, y, z)
				return max(0.0105 - edge, 0.0085 - abs(abs(s) - STRIP) * R)
			end, w.ink)
			-- One small star.
			local star = Court.star(0.095)
			local a, e = CORNERS[4], SIDES[4]
			local up = a:Cross(e)
			Lay.on(w, ball, function(x, y, z)
				local p = V(x, y, z)
				return if p:Dot(a) < 0.2 then -0.3 else star(p:Dot(up), p:Dot(e))
			end, orange, 0.014)
		end
		w:Put(Puff.at(ball, CFrame.new(BALL)), {
			name = "ball",
			bind = w.Bind.bone(comet.bones[1]),
			home = "waist",
			far = true,
			line = if few then 0.02 else 0.034,
			thin = false,
			tones = {
				tint = Lay.tone,
				-- A sickle below, the same from every side: it turns.
				drawn = function(x: number, y: number, z: number): number
					return (V(x, y, z) - BALL - V(0, 0.17, 0)).Magnitude - R * 1.13
				end,
			},
		})

		-- ── Three stripes behind it, drawn with a brush: broad, thin, a gap, one more dash ──
		local middle = Leaf.edge(line, 4)
		local near = Near.line(line, 28)
		local first = comet.bones[2]
		local bright = w.Colour.rich(mix(orange, c.glow, 0.55), 0.8)
		local function follow(x: number, y: number, z: number, out: { number }): number
			local _, u = near(x, y, z)
			local at = clamp(u * NODES, 0, NODES)
			local n = min(math.floor(at), NODES - 1)
			out[1], out[2], out[3], out[4] = first + n, 1 - (at - n), first + n + 1, at - n
			return 2
		end
		for _, one in STRIPES do
			local stop = one[3][2][2]
			for part, piece in one[3] do
				if few and part == 2 then
					continue
				end
				local a, b = piece[1], if few then stop else piece[2]
				local band = Leaf.make({
					at = function(u, v)
						local t = a + (b - a) * u
						local way = (middle(min(t + 0.02, 1)) - middle(max(t - 0.02, 0))).Unit
						local side = way:Cross(FACE).Unit
						local far = one[1] + (one[2] - one[1]) * t
						-- Broad at the ball, thin at the end of the whole stripe; each piece begins with a point.
						local half = 0.088 * (1 - t / stop) ^ 0.75 + 0.006
						half *= if part == 1 then min(1, 0.55 + u * 5) else min(1, u * 4 + 0.1)
						half *= if part == 1 then min(1, (1 - u) * 6 + 0.12) else 1
						return middle(t) + side * (far + (v - 0.5) * 2 * half)
					end,
					cells = { if few then 10 elseif part == 1 then 20 else 6, 1 },
					thick = 0.022,
					crisp = 80,
					colour = orange,
				})
				-- It burns out: from tangerine to the light yellow, in one clean step.
				Cut.split(band, function(x, y, z)
					local far, t = near(x, y, z)
					return (t - stop * 0.45) * 4 - abs(far - abs(one[1] + (one[2] - one[1]) * t)) * 1.5
				end, bright)
				w:Put(band, {
					name = "stripe",
					bind = follow,
					home = "waist",
					far = true,
					line = if few then false else 0.028,
					thin = false,
					tones = false,
				})
			end
		end
	end,
}

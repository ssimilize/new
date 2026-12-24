--!native
--[[
	Hands Off: the robot has gone on holiday and left only its hands. Two of them, each as large as her head, on jointed arms that plug into
	her back. While she stands they hang half closed on both sides of her and tap their fingers, bored, her head is free; now and then the
	right one waves, in the flight too.
	Running they pump like fists. In the flight they open and paddle: fingers spread on the way down, closed on the way up. In a dive two
	fists stream behind her. When she lands they slap the ground and then give a thumbs up. Measures: design/hero/anime/pilotzero.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Pilot = require(HeroWear.Build.Pilot)
local Build = script.Parent.Parent.Parent.Build
local Plane = require(Build.Plane)
local Puff = require(Build.Puff)
local Star = require(Build.Star)
local Sweep = require(Build.Sweep)

local V = Vector3.new
local clamp, max, min, sin, cos, rad, sqrt =
	math.clamp, math.max, math.min, math.sin, math.cos, math.rad, math.sqrt

-- The right arm: where it plugs in, its elbow, its wrist. The hand: where the fingers point, where its back looks.
local SOCKET, ELBOW, WRIST = V(0.34, 2.62, 0.42), V(1.04, 2.88, 0.88), V(1.62, 3.06, 0.95)
local UP, OUT = V(0.72, 0.69, 0.04).Unit, V(0, 0, 1)
-- How they hang while she stands (the places above are those they are drawn in): wrist, fingers, back.
local HANG, LIMP, SHOWN = V(1.5, 2.06, 0.74), V(0.52, -0.85, 0.02), V(0.16, 0.05, 1)
local A_, B_ = (ELBOW - SOCKET).Magnitude, (WRIST - ELBOW).Magnitude

-- On the hand, from the wrist: u to the outside, v to the fingertips. { u, v of the knuckle, degrees it fans out, lengths of both links }
local FINGERS = {
	{ -0.385, 0.84, -25, 0.4, 0.35 },
	{ -0.135, 0.92, -8.5, 0.44, 0.38 },
	{ 0.135, 0.9, 8.5, 0.42, 0.37 },
	{ 0.385, 0.8, 26, 0.36, 0.31 },
}
local THUMB = { -0.42, 0.36, -56, 0.32, 0.3 }
local WIDE, THICK = 0.138, 0.132

local function frame(way: Vector3, back: Vector3): CFrame
	local y = way.Unit
	local z = (back - y * back:Dot(y)).Unit
	return CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z)
end
local REST = frame(UP, OUT)
local UNDO = REST:Inverse()

-- What stands on her right, seen in the mirror for her left.
local function mirror(at: CFrame): CFrame
	local x, y, z, a, b, c, d, e, f, g, h, i = at:GetComponents()
	return CFrame.new(-x, y, z, a, -b, -c, -d, e, f, -g, h, i)
end
local function turned(from: Vector3, to: Vector3): CFrame
	local axis = from.Unit:Cross(to.Unit)
	if axis.Magnitude < 1e-5 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, from.Unit:Dot(to.Unit)))
end
local function soft(a: number, b: number, t: number): number
	t = clamp((t - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

return {
	id = "robothands",
	slot = "wings",
	name = "Hands Off",
	set = "pilotzero",
	tier = 4,
	channels = { "main", "accent", "second", "metal", "glow" },
	make = function(w)
		local Move, Cut, Loft, mix = w.Move, w.Cut, w.Loft, w.Colour.mix
		local few = w.far
		local p, done = Pilot.paint(w)
		local tint = Pilot.tint(w)
		local at, A, F, N = Plane.of(WRIST, REST.XVector, UP)

		local limbs = {}
		for n, one in FINGERS do
			local lean = rad(one[3])
			local way = (F * cos(lean) + A * sin(lean)).Unit
			local root = at(one[1], one[2])
			limbs[n] = {
				root = root,
				way = way,
				middle = root + way * one[4],
				tip = root + way * (one[4] + one[5]),
				axis = N:Cross(way),
			}
		end
		local thumb
		do
			local a, b = rad(THUMB[3]), rad(THUMB[3] + 26)
			local root = at(THUMB[1], THUMB[2])
			local way, second = F * cos(a) + A * sin(a), F * cos(b) + A * sin(b)
			local middle = root + way * THUMB[4]
			thumb = {
				root = root,
				way = way,
				middle = middle,
				tip = middle + second * THUMB[5],
				second = second,
				axis = N:Cross(way),
			}
		end

		-- ─── How they move ───────────────────────────────────────────────────────────────
		-- Bones: 1 upper arm, 2 forearm, 3 hand, 4 to 11 fingers (two each), 12 thumb. Everything is reckoned for her right side.
		local function think(s: any)
			local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
			local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
			local strong = s.beat / 24 * flat * (1 - dive)
			local function ease(key: string, goal: number, quick: number): number
				return clamp(Move.spring(own, key, goal, quick, 0.9, dt), 0, 1)
			end
			local fly, fall = ease("fly", flat, 9), ease("dive", dive, 9)
			local run = ease("run", clamp((s.speed - 4) / 9, 0, 1) * (1 - flat) * soft(-14, -4, s.up), 9)
			local slap = ease("slap", clamp((s.sweep - 14) / 10, 0, 1) * (1 - flat), 16)
			local landed = s.event == "land" and s.since < 1.9
			local good = ease("good", if landed and s.since > 0.45 then 1 - flat else 0, 12) * (1 - slap)
			local glad = s.since < 1.9
				and (s.event == "cheer" or s.event == "gift" or s.event == "love" or s.event == "proud")
			-- Every nine seconds the right one waves; when something is worth it, both do.
			local turn = (t + 2.2) % 9
			local hello = if glad
				then soft(0, 0.25, s.since) * soft(1.9, 1.6, s.since)
				else (if k > 0 then soft(0, 0.35, turn) * soft(2.3, 1.9, turn) else 0)
			local wave = ease("wave", hello * (1 - flat) * (1 - run) * (1 - slap), 12) * (1 - good)
			local calm = (1 - fly) * (1 - run) * (1 - slap) * (1 - good) * (1 - wave)

			-- Where the wrist is, where fingers and back look.
			local wrist = HANG
				+ V(0.05 * s.open, 0.045 * sin(t * 1.7 - (if k > 0 then 0 else 1.2)) + 0.1 * s.open, 0)
			local up, back = LIMP:Lerp(V(0.9, -0.4, 0.02), 0.5 * s.open), SHOWN
			local function go(share: number, place: Vector3, way: Vector3, face: Vector3)
				if share > 0.001 then
					wrist, up, back = wrist:Lerp(place, share), up:Lerp(way, share), back:Lerp(face, share)
				end
			end
			local swing = 17 * sin(t * 9.5) * wave
			go(wave, V(1.6, 3.26, 0.82), V(0.5 + rad(swing), 0.86, 0), OUT)
			local pump = sin(t * 13.5 + (if k > 0 then 0 else math.pi))
			go(
				run,
				V(1.42, 2.62 + 0.2 * pump, 0.8 - 0.3 * pump),
				V(0.3, 0.75 + 0.2 * pump, -0.6),
				V(0.75, 0.3, 0.6)
			)
			local lag = s.phase - (if k > 0 then 0 else 0.15)
			local beat = Move.beat(lag) * strong
			go(
				fly,
				V(1.52 - 0.03 * beat, 2.45, 1.08 + 0.26 * beat),
				V(0.86, 0.3, 0.42 + 0.34 * Move.beat(lag - 0.5) * strong),
				V(0, -0.86, 0.5)
			)
			-- (Up and back: so whoever flies behind her sees it over her shoulder.)
			local salute = ease("salute", hello * flat * (1 - dive), 10) * (1 - fall)
			go(
				salute,
				V(1.62, 2.86, 1.12),
				V(0.42 + 0.42 * sin(t * 9.5) * salute, 0.42, 0.86),
				V(0.1, -0.86, 0.42)
			)
			go(fall, V(1.5, 2.12, 0.92), V(0.3, -0.92, 0.26), V(0.35, 0.2, 1))
			go(slap, V(1.2, 1.5, 0.45), V(0.74, -0.6, -0.38), V(0.45, 1, 0.1))
			go(good, V(1.42, 2.72, 0.3), V(-0.34, 0.05, -0.94), V(0.94, 0, -0.34))
			local air: Vector3 = s.air * 0.004 * (1 - run)
			wrist = V(
				Move.spring(own, "x", wrist.X - s.turn * 0.0022 * k, 13, 0.55, dt),
				Move.spring(own, "y", wrist.Y + air.Y - clamp(s.jolt.Y * 0.0016, -0.14, 0.14), 13, 0.45, dt),
				Move.spring(own, "z", wrist.Z + air.Z, 13, 0.55, dt)
			)

			-- Two bones reach for it; the elbow stays behind and outside.
			local way = wrist - SOCKET
			local far = clamp(way.Magnitude, 0.45, A_ + B_ - 0.012)
			way = way.Unit
			local along = (A_ * A_ - B_ * B_ + far * far) / (2 * far)
			local pole = (ELBOW - SOCKET):Lerp(V(1.2, 0.1, 0.5), max(fall, slap))
			pole = (pole - way * pole:Dot(way)).Unit
			local elbow = SOCKET + way * along + pole * sqrt(max(0, A_ * A_ - along * along))
			wrist = SOCKET + way * far
			local one, two = turned(ELBOW - SOCKET, elbow - SOCKET), turned(WRIST - ELBOW, wrist - elbow)
			local hand = frame(up, back) * UNDO
			own.one, own.two, own.three = one, one:Inverse() * two, two:Inverse() * hand

			-- The fingers: 0 stretched, 1 a fist.
			local still = 0.34 - 0.2 * s.open
			local closing = max(0, cos(lag)) * strong
			local bored = (t + (if k > 0 then 0 else 2.9)) % 6.4
			own.curls = own.curls or {}
			for n = 1, 4 do
				local tap = if bored < 2.6 then max(0, sin(bored * 7.5 - n * 0.85)) else 0
				local goal = still + 0.03 * sin(t * 1.3 - n * 0.7) + 0.2 * tap * calm
				goal += (0.02 - goal) * wave
				goal += (1 - goal) * max(run, good)
				goal += (0.05 + 0.5 * closing + 0.04 * n * closing - goal) * fly
				goal += (0.02 - goal) * salute
				goal += (1 - goal) * fall
				goal += (0.03 - goal) * slap
				own.curls[n] = Move.spring(own, n, goal, 17 - n, 0.6, dt)
			end
			-- The thumb: folded over the fist, out to the side, or up.
			local fold = 0.25 + 0.05 * sin(t * 0.9)
			fold += (0 - fold) * max(wave, slap)
			fold += (-0.12 + 0.5 * closing - fold) * fly
			fold += (0 - fold) * salute
			fold += (1 - fold) * max(run, fall)
			own.folded = Move.spring(own, "fold", fold * (1 - good), 14, 0.6, dt)
			own.raised = good
		end
		local function move(i: number, s: any): CFrame
			local own = s.own
			if i == 1 then
				think(s)
				return own.one
			elseif i == 2 then
				return own.two
			elseif i == 3 then
				return own.three
			elseif i == 12 then
				local fold = own.folded
				return CFrame.fromAxisAngle(
					N,
					rad(34) * own.raised - rad(24) * max(fold, 0) + rad(12) * min(fold, 0)
				) * CFrame.fromAxisAngle(thumb.axis, rad(78) * max(fold, 0))
			end
			local n = (i - 4) // 2 + 1
			local limb, curl = limbs[n], own.curls[n]
			if i % 2 == 0 then
				-- Closing, they come side by side.
				return CFrame.fromAxisAngle(N, rad(FINGERS[n][3]) * clamp(curl * 1.1, 0, 1))
					* CFrame.fromAxisAngle(limb.axis, rad(86) * curl)
			end
			return CFrame.fromAxisAngle(limb.axis, rad(100) * curl)
		end
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local points, from = { SOCKET, ELBOW, WRIST }, { 0, 1, 2 }
			for n, limb in limbs do
				points[2 + n * 2], points[3 + n * 2] = limb.root, limb.middle
				from[2 + n * 2], from[3 + n * 2] = 3, 2 + n * 2
			end
			points[12], from[12] = thumb.root, 3
			points[13] = thumb.tip
			for i, one in points do
				points[i] = one * flip
			end
			chains[side] = w:Chain({
				name = "hand",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					local turn = move(i, s)
					return if s.side > 0 then turn else mirror(turn)
				end,
			})
		end
		local function on(bone: number): any
			return function(x: number, _, _, out: { number }): number
				out[1], out[2] = chains[if x > 0 then 1 else -1].bones[bone], 1
				return 1
			end
		end
		local function put(shape: any, name: string, bone: number, more: any?)
			local o = {
				name = name,
				pair = true,
				finish = "satin",
				far = true,
				thin = false,
				line = if few then 0.022 else 0.034,
				tones = { tint = tint, depth = 0.9, shine = 0.5 },
				bind = on(bone),
			} :: any
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(shape, o)
		end

		-- ─── The arm ─────────────────────────────────────────────────────────────────────
		local function rod(a: Vector3, b: Vector3, r: number, bone: number)
			put(
				Sweep.make({
					path = { a, b },
					wide = r,
					sides = if few then 5 else 8,
					rings = 1,
					ends = { 0, 0 },
					colour = p.slate,
				}),
				"rod",
				bone
			)
		end
		put(
			w.Shape.new():Add(w.Shape.ball(0.15, 1):Paint(p.slate), CFrame.new(SOCKET + V(0.02, 0.01, 0.07))),
			"socket",
			1
		)
		rod(SOCKET, ELBOW, 0.092, 1)
		put(w.Shape.new():Add(w.Shape.ball(0.16, 1):Paint(p.slate), CFrame.new(ELBOW)), "elbow", 2)
		if not few then
			-- A cap on the elbow: whoever flies behind her sees its round eye.
			put(
				Pilot.hinge(w, {
					at = ELBOW + V(0.02, 0, 0.15),
					axis = V(0.1, 0, 1),
					out = V(0, 1, 0),
					half = 0.055,
					r = 0.105,
					sides = 8,
				}, p.cream),
				"cap",
				2,
				{ line = 0.02 }
			)
		end
		rod(ELBOW, WRIST - UP * 0.02, 0.092, 2)
		-- The wrist: a slate ring, a cream cuff before it.
		put(
			Puff.at(
				Loft.make({
					{ -0.14, 0.15, 0.13 },
					{ -0.12, 0.215, 0.19 },
					{ 0.03, 0.225, 0.2 },
					{ 0.06, 0.17, 0.15 },
				}, { sides = if few then 6 else 10, crisp = 50, colour = p.slate }),
				Plane.frame(at(0, 0.02), A, F)
			),
			"wrist",
			3
		)

		-- ─── The palm ────────────────────────────────────────────────────────────────────
		local rows = {
			{ 0.1, 0.26, 0.1, 0.1, 0, 0, 4 },
			{ 0.14, 0.36, 0.165, 0.15, 0, 0, 4.4 },
			{ 0.36, 0.475, 0.2, 0.18, 0, 0, 4.6 },
			{ 0.68, 0.535, 0.205, 0.18, 0, 0, 4.6 },
			{ 0.82, 0.515, 0.175, 0.16, 0, 0, 4.4 },
			{ 0.87, 0.44, 0.115, 0.1, 0, 0, 4 },
		}
		if few then
			rows = { rows[1], rows[3], rows[4], rows[6] }
		end
		local palm = Loft.make(rows, { sides = if few then 8 else 16, crisp = 70, colour = p.cream })
		if few then
			Cut.split(palm, function(u, v, n)
				return if n > 0 then -0.3 else Pilot.pad(u, v - 0.5, 0.34, 0.26, 0.12)
			end, p.slate)
		else
			-- Its inside: slate, a ring where the lamp sits.
			Lay.on(w, palm, function(u, v, n)
				return if n > 0 then -0.3 else Pilot.pad(u, v - 0.5, 0.36, 0.28, 0.13)
			end, p.slate, 0.028)
			Lay.on(w, palm, function(u, v, n)
				return if n > 0 then -0.3 else 0.215 - sqrt(u * u + (v - 0.5) ^ 2)
			end, p.cream, 0.024)
		end
		local HAND = Plane.frame(WRIST, A, F)
		put(Puff.at(palm, HAND), "palm", 3)
		put(
			Puff.at(
				Loft.make({ { 0, 0.165 }, { 0.055, 0.16 }, { 0.1, 0.1 }, { 0.115, 0 } }, {
					sides = if few then 6 else 12,
					bottom = false,
					top = false,
					crisp = 100,
					colour = { p.mint, p.mint, mix(p.mint, 0xFFFFFF, 0.5) },
				}),
				HAND * CFrame.new(0, 0.5, -0.185) * CFrame.Angles(rad(-90), 0, 0)
			),
			"lamp",
			3,
			{ finish = "glow", line = false, tones = false }
		)

		-- Its back: a glossy plate, a golden star for a switch, and the sticker.
		local PLATE = { u = 0, v = 0.5, a = 0.41, b = 0.29 }
		local top = 0.055
		local plate = Loft.make({
			{ -0.02, PLATE.a, PLATE.b, PLATE.b, 0, 0, 4.4 },
			{ top * 0.6, PLATE.a, PLATE.b, PLATE.b, 0, 0, 4.4 },
			{ top, PLATE.a * 0.94, PLATE.b * 0.93, PLATE.b * 0.93, 0, 0, 4.4 },
		}, { sides = if few then 8 else 16, bottom = false, crisp = 70, colour = p.lilac })
		-- (Local: x to the outside, z to the wrist, y out of the hand.)
		local card = Pilot.palm(w, 0.215)
		-- (Upright when the fingers point outwards: between how the hand hangs and how it flies.)
		local TILT = rad(-100)
		local function sticker(rule: (number, number) -> number): any
			return function(x: number, y: number, z: number): number
				if y < 0.02 then
					return -0.3
				end
				local u, v = x - 0.165, -z - 0.03
				return rule(u * cos(TILT) - v * sin(TILT), v * cos(TILT) + u * sin(TILT))
			end
		end
		local white = mix(p.cream, 0xFFFFFF, 0.7)
		Lay.on(w, plate, sticker(card.ring), white, 0.024)
		local function inside(rule: any): any
			return sticker(function(u, v)
				return min(rule(u, v), card.ring(u, v) - 0.026)
			end)
		end
		local sky = mix(p.mint, 0xFFFFFF, 0.45)
		Cut.split(
			plate,
			sticker(function(u, v)
				return card.ring(u, v) - 0.026
			end),
			sky
		)
		Cut.split(plate, inside(card.sea), w.Colour.rich(mix(p.mint, 0x2F8FD0, 0.6), 0.6))
		Cut.split(plate, inside(card.sand), mix(p.gold, 0xFFFFFF, 0.45))
		Cut.split(plate, inside(card.trunk), mix(p.gold, w.ink, 0.45))
		Cut.split(plate, inside(card.leaves), mix(0x2FA060, p.mint, 0.12))
		if not few then
			-- One hard glint across a corner.
			Cut.split(plate, function(x, y, z)
				local d = -x + -z - 0.44
				return if y < 0.03 then -0.3 else max(0.022 - math.abs(d + 0.1), 0.01 - math.abs(d + 0.035))
			end, mix(p.lilac, 0xFFFFFF, 0.6))
		end
		put(
			Puff.at(plate, HAND * CFrame.new(PLATE.u, PLATE.v, 0.165) * CFrame.Angles(rad(90), 0, 0)),
			"plate",
			3,
			{ line = if few then false else 0.026, tones = { tint = tint, depth = 0.8, shine = 0 } }
		)
		put(
			Puff.at(
				Star.make(w, { r = 0.135, deep = 0.09, gold = p.gold }),
				HAND * CFrame.new(-0.215, 0.56, 0.165 + top + 0.01)
			),
			"star",
			3,
			{ finish = "gold", line = if few then false else 0.024, tones = false }
		)

		-- ─── Fingers and thumb ───────────────────────────────────────────────────────────
		local function link(a: Vector3, b: Vector3, bone: number, k: number, last: boolean)
			local way = (b - a).Unit
			local long = (b - a).Magnitude
			local o = {
				path = { a, b },
				wide = if last
					then { WIDE * 0.95 * k, WIDE * 1.06 * k, WIDE * 0.98 * k }
					else { WIDE * k, WIDE * 0.95 * k },
				deep = if last
					then { THICK * 0.95 * k, THICK * 1.05 * k, THICK * 0.95 * k }
					else { THICK * k, THICK * 0.95 * k },
				out = N,
				square = 2.7,
				sides = if few then 5 else 8,
				rings = if few then 2 elseif last then 4 else 1,
				ends = { 0, if last then (if few then 0.7 else 0.9) else 0 },
				colour = p.cream,
			}
			local shape = Sweep.make(o)
			if last then
				-- The tip: a cap of lilac.
				local function cap(x: number, y: number, z: number): number
					return (V(x, y, z) - a):Dot(way) - long * 0.52
				end
				if few then
					Cut.split(shape, cap, p.lilac)
				else
					Lay.on(w, shape, cap, p.lilac, 0.026)
				end
			end
			put(shape, "link", bone)
			if few then
				-- (Too small for the kit to draw a line round it from there: a hand without one is a cloud.)
				local rim = table.clone(o) :: any
				rim.grow = 0.03
				w:Put(Sweep.shell((Sweep.make(rim)), w.ink), {
					name = "rim",
					finish = "ink",
					pair = true,
					far = true,
					thin = false,
					bind = on(bone),
				})
			end
		end
		local GAP = 0.045
		for n, limb in limbs do
			local way = limb.way
			link(limb.root + way * GAP, limb.middle - way * GAP, 2 + n * 2, 1, false)
			link(limb.middle + way * GAP, limb.tip, 3 + n * 2, 1, true)
			if not few then
				put(
					Pilot.hinge(
						w,
						{ at = limb.root, axis = limb.axis, out = way, half = WIDE * 0.96, r = 0.1 },
						p.slate
					),
					"joint",
					3,
					{ line = false }
				)
				put(
					Pilot.hinge(
						w,
						{ at = limb.middle, axis = limb.axis, out = way, half = WIDE * 1.04, r = 0.1 },
						p.slate
					),
					"joint",
					2 + n * 2,
					{ line = false }
				)
			end
		end
		link(thumb.root + thumb.way * 0.02, thumb.middle - thumb.way * 0.02, 12, 1.05, false)
		link(thumb.middle + thumb.second * 0.045, thumb.tip, 12, 1.08, true)
		if not few then
			put(
				Pilot.hinge(
					w,
					{ at = thumb.middle, axis = thumb.axis, out = thumb.way, half = WIDE * 1.06, r = 0.1 },
					p.slate
				),
				"joint",
				12,
				{ line = false }
			)
		end
		done()
	end,
}

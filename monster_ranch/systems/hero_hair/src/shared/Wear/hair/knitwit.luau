--!native
--[[
	Knit Wit: her hair is wool. It is pulled up tight from the hair line and wound to one ball, two needles through it. One thread
	hangs out: it runs after her, and the ball turns with it. On her brow a few loops nobody has cut. Page: design/hero/lands/plush.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local Clay = require(Systems.HeroWear.Build.Clay)
local Plush = require(Systems.HeroWear.Build.Plush)
local V = Vector3.new
local rad, sin, cos, abs, sqrt, max = math.rad, math.sin, math.cos, math.abs, math.sqrt, math.max

local OWN = 0xFF5470 -- the hair it was drawn in
local KNOT = { 176, 56 }
local WAY =
	V(sin(rad(KNOT[1])) * cos(rad(KNOT[2])), sin(rad(KNOT[2])), -cos(rad(KNOT[1])) * cos(rad(KNOT[2])))
local R = 0.6
local BALL = WAY * 1.5
-- How the wool lies: layers of parallel windings, the later ones over the earlier; { axis, half as broad as it lies }
local WOUND = {
	{ V(0.2, 1, 0.1).Unit, 2 },
	{ V(1, 0.25, -0.35).Unit, 0.52 },
	{ V(-0.45, 0.5, 0.9).Unit, 0.42 },
	{ V(0.75, 0.75, 0.55).Unit, 0.3 },
}
local TURNS = { star = 1.3, cheer = 1.6, gift = 1.3 }

return {
	id = "knitwit",
	slot = "hair",
	name = "Knit Wit",
	set = "readyornot",
	tier = 4,
	channels = { "hair", "tip", "metal", "accent" },
	line = { front = 0.72, side = 0.14, shade = 0.1 },
	cap = { back = -0.5, lift = 0.08, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local c, mix, HEAD = w.colours, w.Colour.mix, w.M.head
		local far = w.far
		local shade = Tone.mix(w, OWN, c.hair, Plush.tone(c.hair), 0.9)
		local light = Tone.mix(w, OWN, c.hair, c.tip, 0.85)
		Mane.begin(w, hair, {
			own = OWN,
			line = Tone.line(w, OWN, c.hair, 0x7A1C3E, 0.6),
			shade = function(before)
				return Tone.mix(w, OWN, before, 0xB8265A, 0.45)
			end,
			glint = Tone.glint(w, OWN, 0xFFC9C4),
		})
		Slick.put(w, hair, {
			lift = 0.15,
			line = Slick.COVER,
			knots = { KNOT },
			both = true,
			lit = Tone.glint(w, OWN, 0xFFC9C4),
			many = 34,
			from = {
				{ 22, 40 },
				{ 52, 30 },
				{ 78, 14 },
				{ 100, -14 },
				{ 128, -34 },
				{ 158, -40 },
			},
		})

		-- ── The ball ──
		local chain = w:Chain({
			name = "ball",
			kind = "own",
			above = "neck",
			points = { HEAD + WAY * 0.95, HEAD + BALL, HEAD + BALL + V(0, R, 0) },
			move = function(i, s)
				local own, dt = s.own, s.dt
				if i == 1 then
					-- It is heavy: it goes on when she stops.
					local x = Act.spring(
						own,
						"x",
						math.clamp(s.jolt.Z * 0.05 + s.air.Z * 0.35, -9, 12),
						9,
						0.14,
						dt
					)
					local z = Act.spring(
						own,
						"z",
						math.clamp(s.jolt.X * 0.05 - s.turn * 0.06, -13, 13),
						9,
						0.14,
						dt
					)
					local y = Act.spring(own, "y", math.clamp(-s.jolt.Y * 0.0009, -0.06, 0.06), 11, 0.16, dt)
					return CFrame.new(0, y, 0) * CFrame.Angles(rad(x), 0, rad(z + 1.6 * sin(s.time * 1.3)))
				end
				-- Whoever pulls at the thread turns the ball: it unwinds a little when she runs, and winds itself up again.
				local pull = Act.spring(
					own,
					"pull",
					math.clamp(sqrt(s.air.X ^ 2 + s.air.Z ^ 2) * 2.4, 0, 75),
					5,
					0.3,
					dt
				)
				local joy = TURNS[s.event]
				local round = if joy and s.since < joy then 360 * Act.soft(s.since / joy) else 0
				return CFrame.fromAxisAngle(WAY, rad(pull + round + 4 * sin(s.time * 0.9)))
			end,
		})
		local pin = w.Hair.pin(chain, 2)
		local rows = {}
		local N = if far then 5 else 10
		for i = 0, N do
			local a = -math.pi / 2 + math.pi * i / N
			rows[i + 1] = { sin(a) * R, max(cos(a) * R, 0.02) }
		end
		local ball = w.Loft.make(rows, { sides = if far then 8 else 18, crisp = 180, colour = c.hair })
		if not far then
			local Cut = w.Cut
			local STEP = 0.118
			-- The windings, layer over layer: where one ends its edge is dark on the one below.
			local function top(x: number, y: number, z: number): (number, number)
				for n = #WOUND, 1, -1 do
					local d = x * WOUND[n][1].X + y * WOUND[n][1].Y + z * WOUND[n][1].Z
					if abs(d) < WOUND[n][2] * R then
						return n, d
					end
				end
				return 1, 0
			end
			Cut.split(ball, function(x, y, z)
				local n, d = top(x, y, z)
				local s = d / STEP
				local u = (s - math.floor(s) - 0.5) * STEP
				local which = math.floor(s) + n
				return if which % 3 == 0 then 0.045 - abs(u) else -0.02
			end, light)
			Cut.split(ball, function(x, y, z)
				local n, d = top(x, y, z)
				local s = d / STEP
				return 0.0105 - abs(s - math.floor(s + 0.5)) * STEP + 0.002 * n
			end, mix(shade, w.ink, 0.34))
			Cut.split(ball, function(x, y, z)
				local best = -0.1
				for n = 2, #WOUND do
					local d = x * WOUND[n][1].X + y * WOUND[n][1].Y + z * WOUND[n][1].Z
					if top(x, y, z) <= n then
						best = max(best, 0.017 - abs(abs(d) - WOUND[n][2] * R))
					end
				end
				return best
			end, w.ink)
		end
		local place = { on = "neck", at = w.Figure.bind("neck"):Inverse() * CFrame.new(HEAD + BALL) }
		local function put(shape: any, name: string, more: any)
			local own = table.clone(place)
			own.name, own.bind, own.far, own.home, own.tones = name, pin, true, "neck", { tint = Plush.tone }
			for k, v in more do
				own[k] = v
			end
			w:Put(shape, own)
		end
		put(ball, "ball", { line = 0.036 })

		-- ── The needles: in from above, out again below ──
		for i, one in
			{ { V(0.62, 0.86, 0.12), V(-0.36, -0.5, 0.3) }, { V(-0.72, 0.7, 0.2), V(0.4, -0.42, 0.34) } }
		do
			local a, b = one[1], one[2]
			local knob = a + (a - b).Unit * 0.02
			put(
				Clay.roll(w, { b, b:Lerp(a, 0.12), a }, function(t)
					return if t < 0.05 then 0.014 else 0.036
				end, { colour = c.metal, uneven = 0, sides = 6, ink = 4, ends = 1 }),
				"needle",
				{ line = 0.026, thin = false }
			)
			put(
				w.Loft.make(
					{ { -0.095, 0.03 }, { -0.055, 0.085 }, { 0.02, 0.1 }, { 0.075, 0.065 }, { 0.095, 0.02 } },
					{
						sides = if far then 5 else 9,
						crisp = 180,
						colour = if i == 1 then c.accent else light,
					}
				),
				"knob",
				{ at = place.at * CFrame.new(knob), line = 0.026, thin = false }
			)
		end

		-- ── The thread ──
		local from = HEAD + BALL + V(0.42, -0.36, 0.16)
		local path = {
			from,
			from + V(0.2, -0.22, 0.14),
			from + V(0.26, -0.62, 0.16),
			from + V(0.18, -1.05, 0.14),
			from + V(0.28, -1.5, 0.16),
			from + V(0.2, -1.9, 0.2),
		}
		local bind = Act.swing(
			w,
			{ path = path, bones = 5, stiff = 0.12, heavy = 0.6, damp = 0.24, wind = 1.5, from = 0 }
		)
		local whole = w.Lock.along(w.Lock.soft(path, 4), if far then 7 else 18)
		-- (Its end has been wound up so long that it curls by itself.)
		if not far then
			local tail = whole[#whole]
			for i = 1, 7 do
				local a = i * 0.8
				local r = 0.1 * (1 - i / 11)
				table.insert(whole, tail + V(r * sin(a) + 0.02 * i, -0.1 + r * cos(a) - 0.0, 0.02))
			end
		end
		w:Put(
			Clay.roll(w, whole, 0.042, {
				colour = function(t)
					return if (t * 22) % 1 < 0.5 then c.hair else light
				end,
				uneven = 0.04,
				sides = 5,
				ink = 3,
				ends = 0.8,
			}),
			{
				name = "thread",
				bind = bind,
				home = "neck",
				line = 0.026,
				tones = { tint = Plush.tone },
				thin = false,
				far = true,
			}
		)
	end,
	front = function(w, _hair)
		-- Loops: out of the hair line, down to the brow, and back in beside it.
		local c, HEAD = w.colours, w.M.head
		local light = Tone.mix(w, OWN, c.hair, c.tip, 0.85)
		local LOOPS = {
			-- turn, how far it comes down (studs over the middle of the head), how broad, lift
			{ -46, 0.42, 9, 0.1 },
			{ -24, 0.5, 9, 0.13 },
			{ -2, 0.44, 10, 0.16 },
			{ 20, 0.52, 9, 0.13 },
			{ 41, 0.42, 9, 0.1 },
			{ -76, -0.42, 7, 0.12 },
			{ 76, -0.46, 7, 0.12 },
		}
		for i, one in LOOPS do
			if w.far and i % 2 == 0 then
				continue
			end
			local side = abs(one[1]) > 60
			local function on(turn: number, y: number, lift: number): Vector3
				-- On the head at this height, `lift` above the skin.
				local way = V(sin(rad(turn)), 0, -cos(rad(turn)))
				local r = 0.6
				for _ = 1, 24 do
					if w.Head.near(way.X * r, y, way.Z * r) > lift then
						break
					end
					r += 0.03
				end
				return HEAD + V(way.X * r, y, way.Z * r)
			end
			local a, b = one[1] - one[3], one[1] + one[3]
			local top = if side then 0.36 else 0.8
			local low = one[2]
			local path = {
				on(a, top, 0.06),
				on(a - 2, top + (low - top) * 0.45, one[4]),
				on(a + 1, low + 0.06, one[4]),
				on(one[1], low, one[4] + 0.02),
				on(b - 1, low + 0.06, one[4]),
				on(b + 2, top + (low - top) * 0.45, one[4]),
				on(b, top, 0.06),
			}
			w:Put(
				Clay.roll(w, w.Lock.along(w.Lock.soft(path, 4), if w.far then 5 else 11), 0.062, {
					colour = if i % 2 == 0 then light else c.hair,
					uneven = 0.05,
					sides = 5,
					ink = 4,
					ends = 0.9,
				}),
				{
					name = "loop",
					bind = "neck",
					line = 0.026,
					tones = { tint = Plush.tone },
					thin = false,
					far = true,
				}
			)
		end
	end,
}

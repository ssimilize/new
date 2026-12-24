--!native
--[[
	Sleepy King: a cat made of night lies on her back, chin on her head, both paws over her shoulders, a crown that is too
	small for it. It breathes, kneads a little, its tail swings, an ear twitches, and now and then it opens one eye. In the
	flight it is awake: ears back, its body lifts from her like a cape and the tail rows with every stroke. In a dive it holds
	on tight. It is there instead of wings.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)

local V = Vector3.new

-- The head, in rings: height, half width, how far to the front and the back, x, z. Below it hangs behind her hair.
local HEAD = {
	{ 3.8, 0.32, 0.2, 0.16, 0, 1.06 },
	{ 3.9, 0.8, 0.4, 0.34, 0, 1.06 },
	{ 4.14, 1.12, 0.5, 0.52, 0, 1.06 },
	{ 4.55, 1.29, 0.66, 0.72, 0, 1.0 },
	{ 5.0, 1.29, 0.9, 0.9, 0, 0.8 },
	{ 5.35, 1.26, 1.12, 0.96, 0, 0.56 },
	{ 5.62, 1.18, 1.13, 0.98, 0, 0.46 },
	{ 5.87, 1.05, 1, 0.92, 0, 0.43 },
	{ 6.06, 0.82, 0.76, 0.74, 0, 0.42 },
	{ 6.19, 0.5, 0.46, 0.46, 0, 0.42 },
	{ 6.24, 0.18, 0.16, 0.16, 0, 0.42 },
}
local NAPE = V(0, 4.4, 1)
local EAR, CROWN = V(0.72, 5.95, 0.42), V(0.4, 6.1, 0.3)
local EYE = V(0.55, 5.8, -0.55)
local PAW = V(0.92, 3.1, 0.6)
-- Body and tail in one, from her neck to the last curl: a round back, as a full circle, that runs out below into a thin tail to her
-- right. With its rim the circle is 1.285 wide, and at the top it goes out so far itself: there the rim would hide behind the head.
local BACK, WIDE, RIM = V(0, 2.7, 0), 1.285, 0.155
local BODY = {
	path = {
		V(0, 3.985, 1.44),
		V(0, 3.79, 1.33),
		V(0, 3.41, 1.2),
		V(0, 2.937, 1.1),
		V(0.02, 2.435, 1.05),
		V(0.08, 1.96, 1.04),
		V(0.3, 1.52, 1.1),
		V(0.72, 1.16, 1.28),
		V(1.22, 1.02, 1.56),
		V(1.7, 1.12, 1.82),
		V(2.02, 1.42, 1.96),
		V(2.08, 1.78, 1.98),
		V(1.9, 2.08, 1.93),
		V(1.58, 2.16, 1.9),
	},
	-- stylua: ignore
	wide = {
		0, 0.659, 0.834, 0.928, 1.03, 1.096, 1.129, 1.123, 1.077, 0.978, 0.839, 0.7, 0.54, 0.451, 0.386,
		0.321, 0.29, 0.259, 0.232, 0.22, 0.207, 0.196, 0.188, 0.178, 0.165, 0.15, 0.13, 0.11, 0.1,
	},
	-- stylua: ignore
	deep = {
		0, 0.262, 0.377, 0.454, 0.498, 0.533, 0.54, 0.535, 0.52, 0.491, 0.457, 0.419, 0.371, 0.341, 0.316,
		0.29, 0.265, 0.24, 0.218, 0.207, 0.196, 0.186, 0.178, 0.169, 0.158, 0.143, 0.12, 0.1, 0.09,
	},
	sides = 20,
	rings = 40,
	fine = 0.55,
	ends = { 0, 1 },
}
local TAIL = { BODY.path[6], BODY.path[7], BODY.path[8], BODY.path[9], BODY.path[11] }
local WISPS = {
	{ V(1.96, 2.56, 1.96), 0.13, 150 },
	{ V(2.36, 2.48, 2.02), 0.08, 40 },
	{ V(2.56, 2.14, 2.06), 0.12, 70 },
}

-- 0..1..0: a thing that happens every `every` seconds and lasts `long`.
local function now(t: number, every: number, long: number, from: number): number
	local at = (t + from) % every
	if at > long then
		return 0
	end
	return math.clamp(math.min(at, long - at) / math.min(0.12, long / 2), 0, 1)
end

return {
	id = "sleepyking",
	slot = "wings",
	name = "Sleepy King",
	set = "shadowking",
	tier = 5,
	channels = { "hair", "accent", "glow", "metal" },
	make = function(w)
		local c, mix, Move, Field, soft = w.colours, w.Shape.Colour.mix, w.Move, w.Field, w.Bind.soft
		local night = c.hair
		local rims = { { 0.155, c.accent, 18, 1 } }

		-- ── Bones ──
		local points = { V(0, 3.5, 0.6), V(0.1, 2.1, 1.0), PAW, PAW * V(-1, 1, 1) }
		local from = { 0, 1, 0, 0 }
		for i, at in TAIL do
			table.insert(points, at)
			table.insert(from, if i == 1 then 2 else 3 + i)
		end
		for _, one in WISPS do
			table.insert(points, one[1])
			table.insert(from, 4 + #TAIL)
		end
		table.insert(points, V(3, 3, 1.4))
		local body = w:Chain({
			name = "cat",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local own, t, flat, dt = s.own, s.time, s.flat, s.dt
				local breath = math.sin(t * 1.55)
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local stroke = Move.beat(s.phase) * s.beat / 24 * flat * (1 - dive)
				if i == 1 then
					-- The whole body: it lifts from her like a cape, hinged at its shoulders.
					local lift = Move.spring(own, "lift", flat * (15 - 13 * dive) + 9 * stroke, 9, 0.55, dt)
					local side = Move.spring(own, "side", math.clamp(s.turn * 0.06, -12, 12), 7, 0.35, dt)
					local hop =
						Move.spring(own, "hop", math.clamp(-s.jolt.Y * 0.004, -0.1, 0.16), 13, 0.3, dt)
					return CFrame.new(0, hop, 0.045 * breath * (1 - flat) + 0.1 * flat)
						* Move.turn(-lift, 0, side)
				elseif i == 2 then
					local late = Move.beat(s.phase - 0.8) * s.beat / 24 * flat * (1 - dive)
					return CFrame.new(0, 0, 0.03 * math.sin(t * 1.55 - 0.5) * (1 - flat))
						* Move.turn(-8 * flat * (1 - dive) - 8 * late, 0, 1.5 * math.sin(t * 0.8))
				elseif i <= 4 then
					-- It kneads: one paw, then the other.
					local side = if i == 3 then 1 else -1
					local press = math.max(0, math.sin(t * 2.1 + (if i == 3 then 0 else math.pi)))
						* now(t, 11, 6, 2)
						* (1 - flat)
					return CFrame.new(0, 0.07 * press, 0.02 * press)
						* Move.turn(-9 * press + 5 * dive, 0, side * 3 * dive)
				elseif i <= 4 + #TAIL then
					local n = i - 4
					local late = n * 0.62
					local swing = math.sin(t * 1.25 - late) * (2.4 + 1.3 * n) * (1 - 0.6 * flat)
					local row = Move.beat(s.phase - 1 - late * 0.8)
						* s.beat
						/ 24
						* (3.5 + 3 * n)
						* flat
						* (1 - dive)
					local turn = Move.spring(own, i, math.clamp(s.turn * 0.09, -14, 14), 8 - n * 0.8, 0.4, dt)
					-- In a dive it lies along her, or it would hang over the way.
					return Move.turn(-row - 5 * flat, 0.35 * swing, swing + turn - 15 * dive)
				end
				local n = i - 4 - #TAIL
				return CFrame.new(
					0.05 * math.sin(t * 1.3 + n * 2.1),
					0.07 * math.sin(t * 1.7 + n * 1.3),
					0.04 * math.sin(t * 1.1 + n)
				) * Move.turn(0, 0, 14 * math.sin(t * 0.9 + n * 2))
			end,
		})
		local bones = body.bones
		local first, low = bones[1], bones[2]

		local mirror = V(-1, 1, 1)
		local head = w:Chain({
			name = "king",
			kind = "own",
			above = "neck",
			points = {
				NAPE,
				EAR,
				EAR * mirror,
				CROWN,
				EYE,
				EYE * mirror,
				EYE,
				EYE * mirror,
				V(0, 4, 1.6),
				V(0, 7.4, 0.3),
			},
			from = { 0, 1, 1, 1, 1, 1, 1, 1, 1 },
			move = function(i: number, s: any): CFrame
				local own, t, flat, dt = s.own, s.time, s.flat, s.dt
				if i == 1 then
					local hop =
						Move.spring(own, "hop", math.clamp(-s.jolt.Y * 0.005, -0.03, 0.2), 14, 0.28, dt)
					return CFrame.new(0, 0.018 * math.sin(t * 1.55 - 0.6) + hop, 0)
						* Move.turn(1.6 * math.sin(t * 1.55 - 0.9) * (1 - flat), 0, 1.2 * math.sin(t * 0.6))
				elseif i <= 3 then
					local side = if i == 2 then 1 else -1
					local twitch = now(t, if i == 2 then 5.3 else 8.9, 0.24, i * 1.7)
						+ now(t, if i == 2 then 5.3 else 8.9, 0.2, i * 1.7 - 0.34)
					local back = Move.spring(own, i, math.clamp(s.speed * 0.9, 0, 34) * flat, 12, 0.4, dt)
					return Move.turn(back, side * 14 * twitch, -side * (10 * twitch + back * 0.7))
				elseif i == 4 then
					local slip = Move.spring(
						own,
						"slip",
						math.clamp(-s.jolt.Y * 0.2 + s.turn * 0.05, -12, 12),
						11,
						0.2,
						dt
					)
					return CFrame.new(0, math.max(0, slip) * 0.006, 0) * Move.turn(0, 0, slip)
				elseif i == 9 then
					-- The cord of light at its neck comes out from under its head.
					return CFrame.new(0, 0.02 * flat, 0.34 * flat)
				end
				-- An eye is two things, a lid and an open eye: one of them hides in the head.
				local right = i % 2 == 1
				local peek = now(t, 15, 1.7, if right then 4 else 11)
				local wake = Move.spring(own, "wake", math.max(flat, math.clamp(s.lift * 2, 0, 1)), 10, 1, dt)
				local open = math.clamp(math.max(peek, wake), 0, 1)
				local hidden = if i <= 6 then open else 1 - open
				return CFrame.new(0, -0.03 * hidden, 0.2 * hidden)
			end,
		})
		local top = head.bones

		-- ── Body and tail ──
		local tail = { bones = {}, points = table.clone(TAIL), above = low }
		for i = 1, #TAIL do
			tail.bones[i] = bones[4 + i]
		end
		table.insert(tail.points, BODY.path[#BODY.path])
		local onTail = w.Bind.chain(tail, 0.1)
		local waist, nape = w.Figure.INDEX.waist, top[1]
		local function onBody(_: number, y: number, z: number, out: any): number
			-- What touches her stays with her, the rest breathes and lifts.
			local own = soft(0.4, 1.1, z) * (1 - 0.4 * soft(3.3, 4, y))
			-- Its neck goes with its head: when she looks up in the flight, that leans back over its body and would hide the rim.
			local neck = soft(3.05, 3.95, y)
			own *= 1 - neck
			local under = own * (1 - soft(1.6, 2.7, y))
			out[1], out[2], out[3], out[4], out[5], out[6] =
				waist, 1 - own - neck, first, own - under, low, under
			out[7], out[8] = nape, neck
			return 4
		end
		local violet = mix(night, c.accent, 0.9)
		local form = table.clone(BODY)
		-- The end of the tail burns out into violet smoke.
		form.colour = function(t: number): number
			return mix(night, violet, soft(0.7, 0.96, t))
		end
		Sweep.rim(w, form, rims, {
			name = "body",
			after = function(shape)
				-- Where its round back lies before its head no rim can shine through: it is painted there, at the same distance.
				w.Cut.split(shape, function(x, y, z)
					return math.min(math.sqrt(x * x + (y - BACK.Y) ^ 2) - WIDE + RIM, y - 3.3, z - 0.9)
				end, c.accent)
				-- Inside of the rim a second one, half as bright: it runs out where the tail begins.
				w.Cut.split(shape, function(x, y, z)
					local far = math.sqrt(x * x + (y - BACK.Y) ^ 2)
					local thin = soft(2.5, 1.5, y + 0.45 * math.min(-x, 0))
					return math.min(far - WIDE + RIM + 0.12 * (1 - thin), WIDE - RIM - far, z - 0.8)
				end, mix(night, c.accent, 0.42))
			end,
			tones = false, -- one smooth shape of night, as the sheet has it
			bind = w.Bind.mix(onBody, onTail, function(x, y)
				-- (Its last curl stands as high as her waist: whatever lies outside of the round back is tail all the same.)
				return math.max(
					soft(2, 1.3, y - 0.25 * math.max(x, 0)) * soft(-0.5, 0.5, x),
					soft(1.34, 1.52, x)
				)
			end),
		})

		-- In the flight one sees it from above, and the round of its head covers that line: a cord of light lies along it, a little
		-- farther out, and shows where its head ends.
		local cord = {}
		local onCord = w.Bind.mix(onBody, w.Bind.bone(top[9]), function(_, y)
			return soft(3.2, 3.75, y)
		end)
		for i = 0, 8 do
			local a = math.rad(-60 + 15 * i)
			cord[i + 1] = V(1.205 * math.sin(a), BACK.Y + 1.205 * math.cos(a), 1.66 - 0.5 * math.sin(a) ^ 2)
		end
		w:Put(
			Sweep.make({
				path = cord,
				wide = 0.08,
				sides = if w.far then 4 else 5,
				rings = if w.far then 6 else 12,
				ends = { 0, 0 },
				colour = c.accent,
			}),
			{ name = "seam", finish = "ink", tones = false, line = false, far = true, bind = onCord }
		)

		-- ── Paws: they only lie on her shoulders; from behind one sees the bow of each arm beside the round back ──
		local arm, toes =
			{
				path = {
					V(1.16, 3.4, 1.0),
					V(1.24, 3.3, 0.7),
					V(1.12, 3.06, 0.32),
					V(0.92, 2.88, -0.02),
					V(0.76, 2.76, -0.26),
				},
				wide = { 0.24, 0.28, 0.29, 0.31, 0.31 },
				sides = 14,
				rings = 12,
				ends = { 0, 1 },
				colour = function(t: number): number
					return mix(night, c.accent, 0.22 * soft(0.72, 1, t))
				end,
			}, {}
		for n = -1, 1 do
			local x = 0.78 + n * 0.14
			table.insert(toes, {
				{ V(x + 0.05, 2.76 + 0.03 * n, 0), V(x + 0.01, 2.64, 0), V(x + 0.03, 2.45, 0) },
				{ 0.014, 0.036, 0.05 },
			})
		end
		local strokes = w.Cut.strokes(toes)
		local function lines(x: number, y: number, z: number): number
			return if z < -0.14 then strokes(math.abs(x), y, 0) else -0.3
		end
		Sweep.rim(w, arm, { { 0.12, c.accent, 14, 1 } }, {
			name = "paw",
			tones = false,
			pair = true,
			bind = function(x, _, z, out)
				local own = 1 - soft(0.4, 1.1, z)
				out[1], out[2] = bones[if x > 0 then 3 else 4], own
				out[3], out[4], out[5], out[6] = first, (1 - own) * 0.5, waist, (1 - own) * 0.5
				return 3
			end,
			after = function(shape)
				w.Cut.split(shape, lines, c.accent)
				-- On the side of her neck the rim lies in the coat: a painted one goes on there.
				w.Cut.split(shape, function(x, y, z)
					x = math.abs(x)
					local t = math.clamp(((x - 0.98) * -0.22 + (y - 2.98) * -0.22) / 0.0968, 0, 1)
					local far = math.sqrt((x - 0.98 + 0.22 * t) ^ 2 + (y - 2.98 + 0.22 * t) ^ 2)
					return if z > 0.2 then -0.3 else math.min(far - 0.2, (0.84 - x) * 0.7 + (y - 2.9) * 0.7)
				end, c.accent)
			end,
		})

		-- ── Head ──
		local skull = Field.column(HEAD, 0.05)
		local onHead = w.Bind.bone(top[1])
		local round = w.Loft.make(HEAD, { sides = 26, colour = night, crisp = 80 })
		w:Put(round, {
			name = "head",
			tones = false,
			line = false,
			bind = onHead,
		})
		for i, rim in rims do
			if i == 1 or not w.far then
				local shell = w:_hull(w.Loft.make(HEAD, { sides = 24, colour = 0, crisp = 80 }), rim[1])
				w:Put(shell:Paint(rim[2]), { name = "rim", finish = "ink", bind = onHead, far = true })
			end
		end
		Sweep.rim(w, {
			path = { V(0.62, 5.62, 0.42), V(0.76, 6.02, 0.42), V(0.98, 6.44, 0.42) },
			wide = { 0.52, 0.47, 0.3, 0.09 },
			deep = { 0.28, 0.22, 0.14, 0.07 },
			sides = 12,
			rings = 8,
			ends = { 0, 1 },
			colour = night,
		}, { { 0.13, c.accent, 12, 1 } }, {
			name = "ear",
			tones = false,
			pair = true,
			bind = function(x, y, _, out)
				local own = soft(5.86, 6.14, y)
				out[1], out[2], out[3], out[4] = top[1], 1 - own, top[if x > 0 then 2 else 3], own
				return 2
			end,
		}, 1)
		local light = Tint.seen(mix(c.glow, 0xFFFFFF, 0.12), night)
		for side = 1, -1, -2 do
			local at, way = V(0.55 * side, 5.83, -1.4), V(-0.12 * side, 0, 1)
			-- Asleep: a moon that lies on its back, its outer end a little lower.
			local lid = {}
			for n = 0, 8 do
				local a = math.pi + math.pi * n / 8
				table.insert(lid, math.cos(a) * 0.27)
				table.insert(lid, math.sin(a) * 0.17 + 0.02 * math.cos(a) * side)
			end
			for n = 1, 3 do
				local u = 0.27 - 0.135 * n
				table.insert(lid, u)
				table.insert(lid, -0.075 * (1 - (u / 0.27) ^ 2) + 0.07 * u * side)
			end
			w:Put(w.Patch.on(skull, { at = at, way = way, outline = lid, lift = 0.02, colour = light }), {
				name = "lid",
				finish = "glow",
				bind = w.Bind.bone(top[if side == 1 then 5 else 6]),
			})
			w:Put(
				w.Patch.on(skull, {
					at = at,
					way = way,
					outline = w.Patch.oval(0.24, 0.2, 12),
					lift = 0.02,
					colour = light,
				}),
				{ name = "eye", finish = "glow", bind = w.Bind.bone(top[if side == 1 then 7 else 8]) }
			)
			w:Put(
				w.Patch.on(skull, {
					at = at + V(-0.02 * side, 0, 0),
					way = way,
					outline = w.Patch.oval(0.065, 0.16, 8),
					lift = 0.04,
					colour = night,
				}),
				{ name = "pupil", finish = "ink", bind = w.Bind.bone(top[if side == 1 then 7 else 8]) }
			)
			-- Half of the smile.
			w:Put(
				w.Patch.strip(skull, {
					path = {
						V(0, 5.68, -0.68),
						V(0.05 * side, 5.63, -0.68),
						V(0.11 * side, 5.63, -0.67),
						V(0.15 * side, 5.69, -0.66),
					},
					wide = 0.035,
					lift = 0.015,
					colour = light,
					steps = 6,
				}),
				{ name = "smile", finish = "glow", bind = w.Bind.bone(top[1]) }
			)
		end

		-- ── The crown, much too small and never straight ──
		local place = CFrame.new(CROWN) * Move.turn(-8, 0, -14)
		local function tooth(degrees: number, row: number): number
			return if row == 2 then 0.33 * math.abs((degrees / 72) % 1 - 0.5) * 2 else 0
		end
		local rows = { { 0, 0.3 }, { 0.25, 0.38 } }
		local crown = w.Loft.make(
			rows,
			{ sides = 20, lift = tooth, colour = c.metal, crisp = 60, bottom = false, top = false }
		)
		local inside = w.Loft.make({ { 0.01, 0.285 }, { 0.245, 0.365 } }, {
			sides = 20,
			lift = tooth,
			colour = mix(c.metal, c.accent, 0.6),
			crisp = 60,
			bottom = false,
			top = false,
		})
		inside:Flip()
		crown:Add(inside, CFrame.identity)
		w.Cut.split(crown, function(_, y)
			return 0.055 - math.abs(y - 0.06)
		end, w.Cut.shade(c.metal, 0.5))
		crown = Small.move(w, crown, place)
		local bone = w.Bind.bone(top[4])
		w:Put(crown, { name = "crown", finish = "gold", bind = bone, line = 0.026, far = true })
		for n = 0, 4 do
			local a = math.rad(n * 72)
			local ball = w.Shape.ball(0.07, 1)
			w:Put(
				w.Shape
					.new()
					:Add(
						ball:Paint(c.metal),
						place * CFrame.new(math.sin(a) * 0.39, 0.61, -math.cos(a) * 0.39)
					),
				{ name = "pearl", finish = "gold", bind = bone, line = 0.024 }
			)
		end

		-- ── Smoke that came off the tail ──
		for n, one in WISPS do
			local p, r, turn = one[1], one[2], math.rad(one[3])
			local way = V(math.cos(turn), math.sin(turn), 0)
			w:Put(
				w.Lock.make({
					path = { p - way * r * 1.4, p + V(-way.Y, way.X, 0) * r * 0.5, p + way * r * 1.4 },
					wide = { r * 0.8, r * 1.5, 0 },
					thick = 0.7,
					out = V(0, 0, 1),
					rings = 4,
					flat = true,
					lines = {},
					colour = c.accent,
				}),
				{ name = "wisp", finish = "ink", bind = w.Bind.bone(bones[4 + #TAIL + n]) }
			)
		end
	end,
}

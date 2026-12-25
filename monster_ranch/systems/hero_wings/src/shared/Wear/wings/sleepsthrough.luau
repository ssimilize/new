--!native
--[[
	Sleeps Through It: a flying squirrel sewn of patches holds on to her back and is asleep. On the ground one arm lies over her
	shoulder, the other has slipped down, and everything else hangs. In the air it stretches out all four paws and is a flying quilt.
	Its head lies beside her hair, the face to whoever comes behind. It does not wake up for any of that. The tail is as large as the rest
	of it, and curls up at her left side: hanging down the middle in rings it made her a moth. (No squirrel without a tail one can hug.)
	Page: design/hero/lands/plush.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Clay = require(HeroWear.Build.Clay)
local Plush = require(HeroWear.Build.Plush)

local V = Vector3.new
local sin, cos, abs, max, min, sqrt, clamp =
	math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp

-- Of its right side, stretched out in the air.
local SHOULDER, ELBOW, HAND = V(0.27, 2.74, 0.88), V(1.28, 2.95, 0.84), V(2.28, 3.06, 0.82)
local HIP, FOOT = V(0.2, 1.68, 0.88), V(1.5, 0.76, 0.86)
local INNER = V(0.22, 2.2, 0.9)
local FACE = CFrame.Angles(0, math.rad(-168), 0) -- so far its head is turned, asleep
local K = 1.36 -- its head is larger than one would sew it: it is what one sees of a sleeper
local HEAD, NECK = V(0, 3.02, 1.14), V(0, 2.74, 0.94)
-- Modelled straight out to her left (down it would go through the ground); TURNS is how each of its four bones lies while it only
-- holds on: out, up, up, and out again. No bend above 45 degrees: it is as thick as two of its bones are long, and folded like cardboard.
local ROOT = V(0, 1.66, 1.16)
local LONG = { 0, 0.46, 1.04, 1.64, 2.28 }
local TURNS, RISE = { 4, -40, -42, 36 }, { -8, -18, -16, 26 }
-- Where they are when it only holds on: the upper arm up over her shoulder, the lower one down before it like a strap.
local OVER, DOWN, HANG = V(0.2, 0.34, -0.94).Unit, V(0.04, -0.86, -0.5).Unit, V(0.66, -0.74, 0.12).Unit
-- And the other one, which has let go: out and down, the paw dangles.
local SLIPPED, LOOSE = V(0.62, -0.68, 0.4).Unit, V(0.2, -0.98, 0.02).Unit

-- The quilt: u from its body to the tips, v from the leg to the arm.
local function quilt(u: number, v: number): Vector3
	local low = V(0.2, 1.62, 0.88):Lerp(FOOT, u)
	local high = V(0.24, 2.76, 0.88):Lerp(HAND, u)
	local p = low:Lerp(high, v)
	-- Between the paws the cloth is drawn in, it sags a little, and its two tips are round: no toy has a point.
	local tip = max(2 * u - 1, 0) ^ 4 * (2 * v - 1) ^ 4 * 0.15
	return p:Lerp(V(1.0, 2.1, 0.88), tip)
		+ V(
			-0.18 * 4 * v * (1 - v) * u * u,
			0.2 * 4 * u * (1 - u) * (1 - v) ^ 2 - 0.03 * 4 * u * (1 - u) * v * v,
			0.07 * sin(math.pi * u) * sin(math.pi * v)
		)
end
local function back(x: number, y: number, _z: number): (number, number)
	local u, v = clamp((x - 0.2) / 1.85, 0, 1), clamp((y - 1.2) / 1.6, 0, 1)
	for _ = 1, 4 do
		local p = quilt(u, v)
		local e = 0.02
		local a, b = (quilt(u + e, v) - p) / e, (quilt(u, v + e) - p) / e
		local dx, dy = x - p.X, y - p.Y
		local det = a.X * b.Y - a.Y * b.X
		u = clamp(u + (dx * b.Y - dy * b.X) / det, -0.1, 1.1)
		v = clamp(v + (a.X * dy - a.Y * dx) / det, -0.1, 1.1)
	end
	return u, v
end

local function arc(from: Vector3, to: Vector3, share: number): CFrame
	local axis = from:Cross(to)
	if axis.Magnitude < 1e-4 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(clamp(from:Dot(to), -1, 1)) * share)
end

return {
	id = "sleepsthrough",
	slot = "wings",
	name = "Sleeps Through It",
	set = "readyornot",
	tier = 4,
	channels = { "metal", "second", "hair", "tip", "main", "accent" },
	make = function(w)
		local Field, Move, Cut = w.Field, w.Move, w.Cut
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local tones = { tint = Plush.tone }
		local fur = mix(c.metal, c.second, 0.42)
		local dark, cream = mix(c.metal, w.ink, 0.28), mix(c.second, 0xFFFFFF, 0.2)

		-- ── Bones: body, head, tail; on either side two of the quilt, two of the arm, the leg ──
		local function tail(k: number): Vector3
			return ROOT - V(LONG[k], 0, 0)
		end
		local points, from =
			{ V(0, 2.2, 0.82), NECK, tail(1), tail(2), tail(3), tail(4) }, { 0, 1, 1, 3, 4, 5 }
		local first: { [number]: number } = {}
		for side = 1, -1, -2 do
			local n = #points
			first[side] = n
			for i, p in { INNER, quilt(0.5, 0.5), SHOULDER, ELBOW, HIP } do
				points[n + i] = V(p.X * side, p.Y, p.Z)
				from[n + i] = if i == 2 then n + 1 elseif i == 4 then n + 3 else 1
			end
		end
		table.insert(points, tail(5))
		local function move(i: number, s: any): CFrame
			local own, dt, flat, t = s.own, s.dt, s.flat, s.time
			local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
			local much = s.beat / 24 * flat * (1 - dive)
			-- It breathes, slowly, whatever happens.
			local breath = sin(t * 1.25)
			if i == 1 then
				local tilt = Move.spring(
					own,
					"tilt",
					flat * (-13 * (1 - dive)) + clamp(-s.jolt.Z * 0.03, -5, 7),
					8,
					0.4,
					dt
				)
				local roll =
					Move.spring(own, "roll", clamp(s.turn * 0.07 + s.jolt.X * 0.04, -13, 13), 7, 0.24, dt)
				local off = Move.spring(own, "off", flat * 0.46 - 0.1, 8, 0.5, dt)
				local down = Move.spring(own, "down", clamp(-s.jolt.Y * 0.0011, -0.08, 0.05), 10, 0.2, dt)
				return CFrame.new(0, down - 0.05 * Move.beat(s.phase) * much, off + 0.012 * breath)
					* Move.turn(tilt, 0, roll)
			elseif i == 2 then
				-- The head lies on her right shoulder, beside the hair, its face turned to whoever comes from behind: that is
				-- where one looks at it from. In the air it rests on its own arm, and nods with every stroke.
				local lean = Move.spring(
					own,
					"lean",
					-26 + (1 - flat) * 2.4 * breath + clamp(-s.turn * 0.08, -14, 14),
					6,
					0.16,
					dt
				)
				local nod = Move.spring(
					own,
					"nod",
					(1 - flat) * 8 + flat * (40 - 8 * Move.beat(s.phase - 0.9) * much),
					6,
					0.18,
					dt
				)
				local rest = Move.spring(own, "rest", flat, 7, 0.5, dt)
				return CFrame.new(0.52 + 0.1 * rest, 0.02 - 0.16 * rest, 0.16 + 0.2 * rest)
					* Move.turn(nod, 0, lean)
					* FACE
			elseif i < 7 then
				local k = i - 2
				local x = Move.spring(
					own,
					"x" .. i,
					-- (In the air it stands up behind it like a plume, and a wave runs through it.)
					clamp(s.air.Z * -0.5 + s.air.Y * 0.6, -20, 24)
						* (0.4 + 0.15 * k) * (1 - flat)
						+ flat * (RISE[k] * (1 - dive) + 6 * sin(t * 3.4 - k * 1.1)),
					8 - k * 0.8,
					0.16,
					dt
				)
				local z = Move.spring(
					own,
					"z" .. i,
					clamp(s.turn * 0.09 + s.jolt.X * 0.06, -18, 18)
						+ TURNS[k] * (1 - flat)
						+ (if k == 1 then 90 * flat else 0),
					8 - k * 0.8,
					0.2,
					dt
				)
				-- (Behind the quilt, not in it.)
				local away = if k == 1 then CFrame.new(0, 0, 0.34 * (1 - flat)) else CFrame.identity
				z += (1 + k) * sin(t * 1.1 - k * 0.9)
				x += 1.5 * breath
				return away * (if k == 1 then Move.turn(x, 0, z) else Move.turn(0, -x, z))
			end
			local side = if i > first[-1] then -1 else 1
			local which = i - first[side]
			local stroke = Move.beat(s.phase) * much
			local after = Move.beat(s.phase - 0.8) * much
			local lift = 14 * s.lift
			if which == 1 or which == 3 then
				-- In the air both do the same: the arm is the upper edge of the quilt.
				local y = 25 * stroke - 3 * much - 26 * dive
				local z = -9 * dive + 4 * after
				if which == 1 then
					y += (1 - flat) * (-46 + 1.6 * breath + clamp(s.jolt.Z * 0.08, -12, 12))
					z += (1 - flat) * (-44 + lift + clamp(s.jolt.Y * 0.05, -10, 18))
				end
				y = Move.spring(own, "y" .. i, y, 11, 0.34, dt)
				z = Move.spring(own, "z" .. i, z, 11, 0.34, dt)
				local fly = Move.turn(0, y * side, z * side)
				if which == 1 then
					return fly
				end
				local at, to = (ELBOW - SHOULDER).Unit, if side > 0 then OVER else SLIPPED
				local slip = if side > 0
					then 0
					else Move.spring(
						own,
						"slip",
						clamp(s.jolt.Z * 0.07 + s.air.Z * 0.6, -20, 20),
						7,
						0.12,
						dt
					)
				return CFrame.Angles(math.rad((1 - flat) * slip), 0, 0)
					* arc(V(at.X * side, at.Y, at.Z), V(to.X * side, to.Y, to.Z), 1 - flat)
					* fly
			elseif which == 2 or which == 4 then
				local y = 26 * after - 12 * dive
				if which == 2 then
					y += (1 - flat) * (38 + 2 * breath)
					local z = Move.spring(
						own,
						"z" .. i,
						(1 - flat) * (-30 + lift) + clamp(s.jolt.Y * 0.05, -9, 14),
						9,
						0.2,
						dt
					)
					y = Move.spring(own, "y" .. i, y, 12, 0.26, dt)
					return Move.turn(0, y * side, z * side)
				end
				y = Move.spring(own, "y" .. i, y, 12, 0.3, dt)
				local a, b = (ELBOW - SHOULDER).Unit, (HAND - ELBOW).Unit
				local over, down = if side > 0 then OVER else SLIPPED, if side > 0 then DOWN else LOOSE
				local up = arc(V(a.X * side, a.Y, a.Z), V(over.X * side, over.Y, over.Z), 1)
				local to = up:VectorToObjectSpace(V(down.X * side, down.Y, down.Z))
				return arc(V(b.X * side, b.Y, b.Z), to, (1 - flat) * (1 + 0.015 * breath))
					* Move.turn(0, y * side, 0)
			end
			local a = (FOOT - HIP).Unit
			local swing =
				Move.spring(own, "swing", clamp(s.jolt.Z * 0.07 + s.air.Z * 0.7, -24, 24), 8, 0.12, dt)
			return Move.turn(
				(1 - flat) * swing,
				(16 * after - 22 * dive) * side,
				(6 * stroke - 12 * dive) * side
			) * arc(V(a.X * side, a.Y, a.Z), V(HANG.X * side, HANG.Y, HANG.Z), 1 - flat)
		end
		local chain = w:Chain({
			name = "sleeper",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = move,
		})
		local bones = chain.bones
		local pin = function(i: number): any
			return w.Hair.pin(chain, i)
		end
		local function two(a: number, b: number, share: number, out: { number }): number
			out[1], out[2], out[3], out[4] = bones[a], 1 - share, bones[b], share
			return 2
		end
		local here = w.Figure.bind("waist"):Inverse()
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = {
				name = name,
				on = "waist",
				at = here,
				bind = bind,
				line = 0.034,
				tones = tones,
				thin = false,
				far = true,
			}
			for k, v in more or {} do
				(own :: any)[k] = v
			end
			w:Put(shape, own)
		end

		-- ── The quilt ──
		local PATCH = {
			{ c.hair, c.second, c.main },
			{ c.accent, mix(c.main, w.ink, 0.16), c.tip },
			{ mix(c.tip, c.second, 0.5), c.hair, c.accent },
		}
		local cloth = Plush.quilt(w, quilt, {
			across = 3,
			up = 3,
			cells = 3,
			thick = 0.1,
			puff = 0.135,
			colour = function(i, k)
				return PATCH[i][k]
			end,
			edge = c.accent,
		})
		Plush.stitches(w, cloth, back, 3, 3, { thread = cream, wide = 0.6, high = 0.52 })
		if not far then
			-- What is sewn on it: a star, a moon, a heart. (Seen from behind.)
			local function sewn(u0: number, v0: number, form: (number, number) -> number, colour: number)
				local m = quilt(u0, v0)
				Cut.split(cloth, function(x, y, z)
					return if z < m.Z then -0.1 else form(x - m.X, y - m.Y) + 0.014
				end, w.ink)
				Cut.split(cloth, function(x, y, z)
					return if z < m.Z then -0.1 else form(x - m.X, y - m.Y)
				end, colour)
			end
			sewn(0.5, 0.5, function(u, v)
				local k = (math.atan2(u, v) / (2 * math.pi) * 5 + 0.5) % 1 - 0.5
				return (0.17 - 0.17 * abs(k)) - sqrt(u * u + v * v)
			end, c.accent)
			sewn(0.17, 0.5, function(u, v)
				return min(0.125 - sqrt(u * u + v * v), sqrt((u - 0.065) ^ 2 + (v - 0.03) ^ 2) - 0.095)
			end, c.main)
			sewn(0.82, 0.8, function(u, v)
				u = abs(u)
				return max(
					0.066 - sqrt((u - 0.046) ^ 2 + (v - 0.035) ^ 2),
					min(0.105 - u + min(v, 0), 0.04 - v)
				)
			end, c.hair)
		end
		local soft = w.Bind.soft
		local folds: { [number]: any } = {}
		for side = 1, -1, -2 do
			local n = first[side]
			folds[side] = function(x: number, y: number, z: number, out: { number }): number
				local u = back(x * side, y, z)
				if u < 0.36 then
					return two(1, n + 1, soft(-0.02, 0.14, u), out)
				end
				return two(n + 1, n + 2, soft(0.4, 0.6, u), out)
			end
		end
		put(cloth, "quilt", function(x: number, y: number, z: number, out: { number }): number
			return folds[if x < 0 then -1 else 1](x, y, z, out)
		end, { pair = true })

		-- A fat hem along its outer edge, tied off like everything here.
		for side = 1, -1, -2 do
			if far then
				break
			end
			local hem = {}
			for i = 0, 8 do
				local p = quilt(1, i / 8)
				hem[i + 1] = V(p.X * side, p.Y, p.Z)
			end
			put(
				Clay.roll(w, hem, function(t)
					return if math.floor(t * 8 + 0.5) % 2 == 0 then 0.06 else 0.092
				end, { colour = c.accent, uneven = 0, sides = 6, ink = 4, ends = 0.8 }),
				"hem",
				folds[side],
				{
					line = 0.028,
				}
			)
		end

		-- ── Body and tail ──
		local body = w.Loft.make({
			{ -0.68, 0.12, 0.1, 0.12, 0, 0.06 },
			{ -0.56, 0.33, 0.2, 0.26, 0, 0.04 },
			{ -0.3, 0.42, 0.26, 0.33 },
			{ 0.1, 0.38, 0.26, 0.31 },
			{ 0.42, 0.29, 0.23, 0.26, 0, 0.03 },
			{ 0.62, 0.15, 0.13, 0.16, 0, 0.06 },
		}, { sides = if far then 6 else 14, crisp = 180, colour = fur })
		local spine = Plush.new(w, {
			thread = c.accent,
			seams = {
				{
					across = function(x)
						return x
					end,
					along = function(_, y)
						return y
					end,
					on = function(_, _, z)
						return z
					end,
				},
			},
		})
		local function brush(x: number, y: number, z: number): (number, number)
			return math.atan2(x, z) * 0.34, y
		end
		spine:Paint(body, fur, { nap = brush, size = 0.22 })
		put(body, "body", pin(1), { at = here * CFrame.new(0, 2.2, 0.9) })
		-- The tail: one soft brush, broad in the middle, a dark stripe down its back, a cream tip. (No rings: that is a bee; no
		-- tiers: that is a croissant.)
		local TUFT = {
			{ -2.62, 0.02 },
			{ -2.5, 0.17, true },
			{ -2.32, 0.32 },
			{ -2.08, 0.43, true },
			{ -1.8, 0.5 },
			{ -1.5, 0.52, true },
			{ -1.2, 0.5 },
			{ -0.9, 0.43, true },
			{ -0.62, 0.34 },
			{ -0.36, 0.24, true },
			{ -0.12, 0.15 },
			{ 0.1, 0.07 },
		}
		local tufts = {}
		for _, row in TUFT do
			if not (far and row[3]) then -- (rows that are only there so that it bends softly)
				table.insert(tufts, { row[1], row[2], row[2] * 0.72, row[2] * 0.72 })
			end
		end
		local function zig(t: number): number
			return 1 - 2 * abs(t % 1 - 0.5) * 2
		end
		local PALE = -1.98
		local brushy = w.Loft.make(tufts, {
			sides = if far then 6 else 16,
			crisp = 180,
			colour = if far
				then function(row)
					return if tufts[clamp(row, 1, #tufts)][1] < PALE - 0.05 then cream else fur
				end
				else fur,
		})
		if not far then
			local stripe = mix(fur, dark, 0.7)
			local function wide(y: number): number
				local t = clamp((y + 2.62) / 2.72, 0, 1)
				return 0.24 * (math.sin(math.pi * t ^ 0.8)) ^ 0.7
			end
			-- The stripe on the side one sees: its edges are hairs that all lie towards the tip.
			Cut.split(brushy, function(x, y, z)
				local side = if x > 0 then 1 else -1
				local edge = wide(y) + 0.055 * zig(y * 3.4 + abs(x) * 2.6 + side * 0.21)
				return if z > 0 then edge - abs(x) else -0.1
			end, stripe)
			-- The pale tip: long points that reach up into the brown.
			Cut.split(brushy, function(x, y, z)
				local a = math.atan2(x, z) / (2 * math.pi)
				return (PALE + 0.17 * zig(a * 7 + 0.5) - y) * 0.7
			end, cream)
			Cut.split(brushy, function(x, y, z)
				-- A few hairs.
				local a = math.atan2(x, z) / (2 * math.pi)
				local n = a * 9 + 0.3 * sin(y * 4)
				local k = abs(n - math.floor(n) - 0.5)
				local along = (y * 1.5 + math.floor(n) * 0.37) % 1
				return min(0.013 - k * 0.09, 0.12 - abs(along - 0.5) * 0.45)
			end, function(_, y)
				return if y < PALE then mix(cream, dark, 0.24) else mix(fur, dark, 0.5)
			end)
		end
		put(brushy, "tail", function(x, _, _, out)
			for k = 2, 4 do
				if -x < LONG[k] + 0.3 or k == 4 then
					return two(k + 1, k + 2, soft(LONG[k] - 0.3, LONG[k] + 0.3, -x), out)
				end
			end
			return 0
		end, { at = here * CFrame.new(ROOT) * CFrame.Angles(0, 0, math.rad(-90)) })

		-- ── Arms and legs: rolled, stuffed, a pad on every paw ──
		local thread = mix(dark, w.ink, 0.5)
		local function tied(shape: any, waist: (number) -> (number, number, number))
			if far then
				return
			end
			Cut.split(shape, function(x, y, z)
				local off, my, mz = waist(x)
				-- Creases run away from the thread: more in it than fits.
				local turn = math.atan2(y - my, z - mz) / (2 * math.pi) * 9
				return (0.17 * (1 - abs(off) / 0.17) * 0.24 - abs(turn - math.floor(turn) - 0.5) * 0.1)
					* (if abs(off) < 0.17 then 1 else -1)
			end, dark)
			Cut.split(shape, function(x)
				return 0.026 - abs((waist(x)))
			end, thread)
			Cut.split(shape, function(x)
				return 0.014 - abs((waist(x)))
			end, c.accent)
		end
		for side = 1, -1, -2 do
			local n = first[side]
			local function own(p: Vector3): Vector3
				return V(p.X * side, p.Y, p.Z)
			end
			-- Stuffed and tied off: sausages, a thread around every waist.
			local arm = {}
			local MANY = if far then 4 else 8
			for i = 0, MANY do
				local t = i / MANY * 2
				arm[i + 1] = own(if t < 1 then SHOULDER:Lerp(ELBOW, t) else ELBOW:Lerp(HAND, t - 1))
			end
			local function sausage(t: number): number
				return if far then 0.16 elseif math.floor(t * MANY + 0.5) % 2 == 0 then 0.115 else 0.185
			end
			local rope = Clay.roll(
				w,
				arm,
				sausage,
				{ colour = fur, uneven = 0, sides = 8, ink = 5, ends = 0.9, seed = 2 }
			)
			tied(rope, function(x: number): (number, number, number)
				-- Which waist is the nearest, how far it is, and the middle of the arm there.
				local u = abs(x)
				local t = if u < ELBOW.X
					then (u - SHOULDER.X) / (ELBOW.X - SHOULDER.X)
					else 1 + (u - ELBOW.X) / (HAND.X - ELBOW.X)
				local k = clamp(math.floor(t * 2 + 0.5), 1, 3)
				local mid = if t < 1 then SHOULDER:Lerp(ELBOW, t) else ELBOW:Lerp(HAND, t - 1)
				return t - k / 2, mid.Y, mid.Z
			end)
			put(rope, "arm", function(x: number, _: number, _: number, out: { number }): number
				return two(n + 3, n + 4, soft(ELBOW.X - 0.16, ELBOW.X + 0.16, abs(x)), out)
			end)
			local leg = {}
			for i = 0, 4 do
				leg[i + 1] = own(HIP:Lerp(FOOT, i / 4))
			end
			local limb = Clay.roll(w, leg, function(t)
				return if far then 0.18 elseif math.floor(t * 4 + 0.5) % 2 == 0 then 0.13 else 0.215
			end, { colour = fur, uneven = 0, sides = 8, ink = 5, ends = 0.9, seed = 3 })
			tied(limb, function(x: number): (number, number, number)
				local t = (abs(x) - HIP.X) / (FOOT.X - HIP.X)
				local mid = HIP:Lerp(FOOT, t)
				return (t - 0.5) * 1.3, mid.Y, mid.Z
			end)
			put(limb, "leg", pin(n + 5))
			for i, one in { { HAND, n + 4 }, { FOOT, n + 5 } } do
				local paw = w.Loft.make({
					{ -0.13, 0.05, 0.05, 0.05 },
					{ -0.07, 0.15, 0.11, 0.11 },
					{ 0.03, 0.165, 0.12, 0.12 },
					{ 0.12, 0.11, 0.09, 0.09 },
					{ 0.15, 0.03 },
				}, { sides = if far then 5 else 9, crisp = 180, colour = cream })
				local away = (one[1] - (if i == 1 then ELBOW else HIP)).Unit
				put(paw, "paw", pin(one[2]), {
					at = here * CFrame.lookAt(
						own(one[1] + away * 0.05),
						own(one[1] + away * 0.05) + Vector3.zAxis,
						own(away)
					),
				})
			end
		end

		-- ── The head, and a nightcap ──
		local skull = Field.join(
			0.05,
			Field.egg(0, 0, 0, 0.335, 0.285, 0.3),
			Field.egg(0, -0.09, -0.2, 0.17, 0.12, 0.13),
			Field.pair(Field.egg(0.29, 0.22, 0.02, 0.15, 0.155, 0.07))
		)
		local head = w.Skin.over(
			function(x: number, y: number, z: number): number
				return skull(x / K, y / K, z / K) * K
			end,
			{ -0.52 * K, -0.38 * K, -0.42 * K, 0.52 * K, 0.48 * K, 0.4 * K },
			if far then 0.27 else 0.142,
			{
				colour = fur,
				rim = 1.4,
			}
		)
		local function drawn(field: (number, number, number) -> number, colour: number)
			Cut.split(head, function(x, y, z)
				return field(x / K, y / K, z / K) * K
			end, colour)
		end
		if not far then
			drawn(function(x, y, z)
				return if z > -0.05 then -0.1 else 0.155 - sqrt((abs(x) - 0.08) ^ 2 + ((y + 0.08) * 1.15) ^ 2)
			end, cream)
			drawn(function(x, y, z)
				local d = abs(sqrt((abs(x) - 0.17) ^ 2 + (y - 0.035) ^ 2) - 0.062)
				return if z > -0.05 or y > 0.03 then -0.1 else 0.017 - d
			end, w.ink)
			drawn(function(x, y, z)
				return if z > -0.2 then -0.1 else 0.036 - sqrt(x * x + ((y + 0.055) * 1.4) ^ 2)
			end, c.hair)
			drawn(function(x, y, z)
				return if z > 0.03 then -0.1 else 0.088 - sqrt((abs(x) - 0.295) ^ 2 + (y - 0.225) ^ 2)
			end, c.tip)
		end
		put(head, "head", pin(2), { at = here * CFrame.new(HEAD) })
		local cap = {}
		for i, p in
			{
				V(0, 0.17, 0.06),
				V(0.02, 0.33, 0.05),
				V(0.12, 0.45, 0.01),
				V(0.28, 0.46, -0.05),
				V(0.41, 0.33, -0.11),
				V(0.46, 0.13, -0.14),
			}
		do
			cap[i] = HEAD + p * K
		end
		local along = w.Lock.along(w.Lock.soft(cap, 4), if far then 4 else 9)
		put(
			Clay.roll(w, along, function(t)
				return (0.205 * (1 - t) ^ 0.8 + 0.045) * K
			end, {
				colour = function(t)
					return if (t * 4.5) % 1 < 0.5 then c.hair else cream
				end,
				uneven = 0,
				sides = 9,
				ink = 7,
				ends = 1,
			}),
			"cap",
			pin(2)
		)
		put(
			w.Loft.make(
				{ { -0.15, 0.05 }, { -0.08, 0.135 }, { 0.04, 0.155 }, { 0.12, 0.095 }, { 0.155, 0.03 } },
				{
					sides = if far then 5 else 8,
					crisp = 180,
					colour = c.accent,
				}
			),
			"pompom",
			pin(2),
			{ at = here * CFrame.new(cap[6] - V(0, 0.11, 0)) }
		)
		local band = {}
		local AROUND = if far then 6 else 11
		for i = 1, AROUND do
			local a = 2 * math.pi * i / AROUND
			band[i] = HEAD + V(sin(a) * 0.225, 0.19 - 0.03 * cos(a), 0.06 - cos(a) * 0.21) * K
		end
		put(
			Clay.roll(w, band, 0.075, { closed = true, colour = cream, uneven = 0.2, sides = 5, seed = 7 }),
			"band",
			pin(2),
			{ line = 0.026 }
		)
	end,
}

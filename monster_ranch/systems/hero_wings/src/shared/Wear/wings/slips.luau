--!native
--[[
	Overdue Slips: three detention slips of thick paper stand in the air behind her, each with the red stamp of a grumpy little
	face, their lower corners burning with small mint flames. They wait like people in a line: one after the other bobs, and
	now and then one turns round to see how long the line is. In the flight the outer two are her wings, the third trails behind.
	All places come from the shape sketch (build/tailor/nightschool/SKETCH.md). The red strokes are no letters.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Grump = require(HeroWear.Build.Grump)
local Lay = require(HeroWear.Build.Lay)
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Puff = require(Build.Puff)

local V = Vector3.new

-- Of one slip, seen from the front: half its width, its upper edge, the lower edge with what the fire has eaten.
local S = 1.15
local HALF, TOP = 0.27 * S, 0.67 * S
local LOW = {
	{ -0.27, -0.42 },
	{ -0.225, -0.53 },
	{ -0.175, -0.5 },
	{ -0.12, -0.62 },
	{ -0.03, -0.66 },
	{ 0.05, -0.65 },
	{ 0.105, -0.53 },
	{ 0.155, -0.55 },
	{ 0.2, -0.38 },
	{ 0.235, -0.4 },
	{ 0.27, -0.24 },
}
for _, p in LOW do
	p[1], p[2] = p[1] * S, p[2] * S
end
local function low(x: number): number
	for i = 2, #LOW do
		local p, q = LOW[i - 1], LOW[i]
		if x <= q[1] then
			return p[2] + (q[2] - p[2]) * (x - p[1]) / (q[1] - p[1])
		end
	end
	return LOW[#LOW][2]
end

-- Two tongues of fire: { where it stands, high, wide, tip to the side }.
local FIRES = {
	{ V(0.225, -0.42, 0) * S, 0.56, 0.37, 0.06 },
	{ V(-0.225, -0.56, 0) * S, 0.41, 0.28, -0.05 },
}
-- The outline of a flame that is 1 high and 1 wide, its foot at 0: round below, a small tongue at its side, the tall one bends over. (Without the
-- small one it is a drop of water.)
local FLAME = {
	{ 0, -0.12 },
	{ 0.24, -0.08 },
	{ 0.42, 0.03 },
	{ 0.5, 0.19 },
	{ 0.49, 0.34 },
	{ 0.45, 0.47 },
	{ 0.5, 0.68 },
	{ 0.31, 0.55 },
	{ 0.23, 0.53 },
	{ 0.2, 0.66 },
	{ 0.22, 0.82 },
	{ 0.3, 1.04 },
	{ 0.06, 0.88 },
	{ -0.12, 0.72 },
	{ -0.3, 0.52 },
	{ -0.45, 0.33 },
	{ -0.49, 0.16 },
	{ -0.4, 0.01 },
	{ -0.22, -0.09 },
}

return {
	id = "slips",
	slot = "wings",
	name = "Overdue Slips",
	set = "nightschool",
	tier = 4,
	channels = { "metal", "accent", "glow" },
	make = function(w)
		local c, Move, mix, Cut = w.colours, w.Move, w.Shape.Colour.mix, w.Cut
		local paper = mix(c.metal, 0xFFFFFF, 0.8)
		local burnt, tan = mix(paper, 0x5A2E1C, 0.8), mix(paper, 0xE39A48, 0.6)
		local rim, core = w.Shape.Colour.rich(mix(c.glow, w.ink, 0.12), 0.25), mix(c.glow, 0xFFFFFF, 0.62)
		local soft = w.Bind.soft

		-- { place, in the flight, in the dive, lean, facing }
		local SLIPS = {
			{
				at = V(1.38, 2.95, 0.75),
				fly = V(1.55, 2.35, 0.62),
				dive = V(0.95, 1.95, 1.0),
				lean = -16,
				face = 14,
				k = 1,
			},
			{
				at = V(0, 2.55, 1.35),
				fly = V(0, 1.3, 1.2),
				dive = V(0, 1.75, 1.25),
				lean = 0,
				face = 0,
				k = 0,
			},
		}
		local function mover(n: number, one: any): any
			return function(i: number, s: any): CFrame
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local k = if one.k == 0 then 0 else s.side
				-- Their places in the line: left, middle, right.
				local turnOf = if one.k == 0 then 1 elseif s.side > 0 then 2 else 0
				local late = turnOf * 1.1
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local strong = s.beat / 24 * flat * (1 - dive)
				if i == 1 then
					local stroke = Move.beat(s.phase) * strong
					local rest: Vector3 = one.at
					local goal = rest:Lerp((one.fly :: Vector3):Lerp(one.dive, dive), flat)
					local hop = math.max(0, math.sin(t * 1.5 - late))
					goal += V(0, (0.05 * math.sin(t * 1.7 - late) + 0.05 * hop * hop) * (1 - 0.7 * flat), 0)
					goal += V(
						0.05 * s.open * one.k,
						0.03 * s.open,
						0.3 * stroke * (if n == 1 then 1 else -0.35)
					)
					goal += s.air * 0.003
					local quick = 10 - n
					local at = V(
						Move.spring(own, 1, goal.X - s.turn * 0.003 * k, quick, 0.5, dt),
						Move.spring(own, 2, goal.Y, quick, 0.5, dt),
						Move.spring(own, 3, goal.Z, quick, 0.5, dt)
					)
					local tilt = Move.spring(
						own,
						4,
						if n == 1 then flat * (58 - 88 * dive) else flat * (-42 + 12 * dive),
						9,
						0.55,
						dt
					)
					-- As wings they lie across; whoever turns lets them fan out.
					local roll = Move.spring(
						own,
						5,
						if n == 1
							then flat * (92 - 50 * dive) + math.clamp(s.turn * 0.07 * k, -14, 14)
							else math.clamp(s.turn * 0.1, -16, 16),
						9,
						0.5,
						dt
					)
					-- Every nine seconds one of them looks behind it.
					local clock = (t + 3 * turnOf) % 9
					local round = if clock < 1.1 then 360 * soft(0, 1.1, clock) else 0
					local side = if n == 1 then k else 1
					return CFrame.new((at - rest) * V(if one.k == 0 then 1 else k, 1, 1))
						* Move.turn(tilt, 0, 0)
						* Move.turn(0, 0, side * (roll + (if n == 1 then 15 * stroke else 0)))
						* Move.turn(
							0,
							(round + 7 * math.sin(t * 1.2 - late)) * (1 - flat),
							2.5 * math.sin(t * 0.9 - late) * (1 - flat)
						)
				elseif i == 2 then
					-- The paper bends: it comes after.
					local after = Move.beat(s.phase - 0.9) * strong
					return Move.turn(
						4 * math.sin(t * 1.5 - late - 0.7) * (1 - flat)
							+ (if n == 1 then 0 else 10 * math.sin(t * 6) * flat)
							+ 22 * after * (if n == 1 then 1 else -0.6)
							- 8 * dive,
						0,
						0
					)
				end
				-- The fire licks, and streams away from where she flies.
				local side = if i == 3 then 1 else -1
				local lick = 7 * Move.wave(t * 5, i + turnOf * 2)
				local back = if n == 1 then k * flat * (92 + 42 * dive) else side * flat * 170
				return Move.turn(0, 0, lick * (1 + flat) + back)
			end
		end

		for n, one in SLIPS do
			local place = CFrame.new(one.at)
				* CFrame.Angles(0, math.rad(one.face), 0)
				* CFrame.Angles(0, 0, math.rad(one.lean))
			local back = place:Inverse()
			local chains = {}
			for side = 1, (if one.k == 0 then 1 else -1), -2 do
				local flip = V(side, 1, 1)
				chains[side] = w:Chain({
					name = "slip",
					kind = "own",
					side = side,
					above = "waist",
					points = {
						one.at * flip,
						(place * V(0, -0.08, 0)) * flip,
						(place * FIRES[1][1]) * flip,
						(place * FIRES[2][1]) * flip,
						(place * V(0, -1.2, 0)) * flip,
					},
					from = { 0, 1, 2, 2 },
					move = mover(n, one),
				})
			end
			local function bones(x: number): { number }
				return (if one.k ~= 0 and x < 0 then chains[-1] else chains[1]).bones
			end
			local pair = one.k ~= 0
			local function flat(x: number, y: number, z: number): Vector3
				return back * V(if pair then math.abs(x) else x, y, z)
			end
			local function onPaper(x: number, y: number, z: number, out: { number }): number
				local own = bones(x)
				local share = soft(0.18, -0.36, flat(x, y, z).Y)
				out[1], out[2], out[3], out[4] = own[1], 1 - share, own[2], share
				return 2
			end

			-- ── The paper, a little bent as if it came off a roll ──
			local us = {}
			for i, p in LOW do
				us[i] = (p[1] + HALF) / (2 * HALF)
			end
			local shape = Leaf.make({
				at = function(u, v)
					local x = -HALF + 2 * HALF * u
					local y = TOP + (low(x) - TOP) * v
					return V(x, y, 0.14 * (y / TOP) ^ 2 - 0.03 * math.sin(math.pi * u))
				end,
				cells = { if w.far then { us[1], us[5], us[6], us[11] } else us, if w.far then 2 else 4 },
				thick = if w.far then 0.07 else 0.035,
				colour = paper,
				crisp = 50,
			})
			if not w.far then
				-- Two red lines along each edge, a broad one and a thin one.
				Cut.split(shape, function(x, y)
					local a = math.abs(x)
					return math.max(
						0.013 - math.abs(a - 0.255),
						0.0065 - math.abs(a - 0.217),
						0.013 - math.abs(y - 0.705)
					)
				end, c.accent)
			end
			Grump.paint(w, shape, function(x, y)
				return x, y - 0.42
			end, 0.185, c.accent, paper)
			-- What the teacher wrote: a scribble that nobody can read.
			local notes = {}
			for _, one in { { 0.125, 0.29, 3 }, { 0.03, 0.2, 2 }, { -0.065, 0.27, 3 }, { -0.16, 0.1, 1 } } do
				local way, sizes = {}, {}
				local many = one[3] * 4
				for i = 0, many do
					local t = i / many
					way[i + 1] = V(
						-0.145 + one[2] * t,
						one[1] + 0.022 * math.sin(t * one[3] * 2 * math.pi) * (1 - 0.4 * t),
						0
					)
					sizes[i + 1] = 0.017 - 0.008 * t
				end
				table.insert(notes, { way, sizes, true })
			end
			local strokes = Cut.strokes(notes)
			Cut.split(shape, function(x, y)
				return strokes(x, y, 0)
			end, c.accent)
			-- What the fire has eaten: brown at the edge, tan before it, most at the corners.
			local line = { { -0.7, LOW[1][2] } }
			for _, p in LOW do
				table.insert(line, p)
			end
			for _, p in { { 0.7, LOW[#LOW][2] }, { 0.7, 2 }, { -0.7, 2 } } do
				table.insert(line, p)
			end
			local eaten = Cut.poly(line)
			local function burn(x: number, y: number): number
				return eaten(x, y) - 0.05 * math.clamp(math.abs(x + 0.02) / 0.2, 0, 1.2)
			end
			Cut.split(shape, function(x, y)
				return 0.04 - burn(x, y)
			end, tan)
			Cut.split(shape, function(x, y)
				return 0.008 - burn(x, y)
			end, burnt)
			w:Put(Puff.at(shape, place), {
				name = "paper",
				pair = pair,
				bind = onPaper,
				finish = "matt",
				far = true,
				thin = if w.far then false else nil,
				line = if w.far then 0.02 else 0.034,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local p = back * V(x, y, z)
						return math.max(0.05 - HALF - p.X, p.Y - 0.69 + 0.2 * p.X)
					end,
				},
			})

			-- ── The fire ──
			for f, fire in FIRES do
				if w.far and f == 2 then
					continue
				end
				local high, wide = fire[2], fire[3]
				local out = {}
				for i, p in FLAME do
					out[i] = { p[1] * wide * (if f == 2 then -1 else 1) + fire[4] * p[2] ^ 2, p[2] * high }
				end
				if f == 2 then
					-- (Mirrored: the other way round.)
					local other = {}
					for i = #out, 1, -1 do
						table.insert(other, out[i])
					end
					out = other
				end
				local flame = Puff.make({
					line = out,
					deep = if w.far then 0.12 else 0.2,
					rim = 0.22,
					steps = if w.far then {} else { 0.62 },
					middle = { 0, high * 0.24 },
					colour = rim,
				})
				local heart = Cut.poly({
					{ 0, -0.02 * high },
					{ 0.24 * wide, 0.06 * high },
					{ 0.27 * wide, 0.24 * high },
					{ 0.12 * wide, 0.42 * high },
					{ 0.02 * wide, 0.62 * high },
					{ -0.12 * wide, 0.42 * high },
					{ -0.28 * wide, 0.24 * high },
					{ -0.2 * wide, 0.06 * high },
				})
				Cut.split(flame, function(x, y)
					return heart(x, y)
				end, core)
				local at = place * CFrame.new((fire[1] :: Vector3) + V(0, 0, 0.14 * (fire[1].Y / TOP) ^ 2))
				w:Put(Puff.at(flame, at), {
					name = "fire",
					pair = pair,
					bind = function(x: number, _, _, to: { number }): number
						to[1], to[2] = bones(x)[2 + f], 1
						return 1
					end,
					finish = "shine",
					far = true,
					thin = false,
					line = if w.far then 0.018 else 0.028,
					tones = false,
				})
			end
		end
	end,
}

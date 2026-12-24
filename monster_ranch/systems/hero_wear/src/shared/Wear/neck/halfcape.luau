--!native
--[[
	Paw Print: half a cape in brick red over her left shoulder, and on it the sign of the corps, as large as the cloth allows. It lies
	on the arm and goes up with it (Build/Drape); behind it hangs on three bones, and those swing to her left, never into the ladder.
	Places come from the shape sketch of the set (design/hero/anime/pawcorps.md), her arms down; Drape makes the bind pose of it.
]]
local Build = script.Parent.Parent.Parent.Build
local Drape = require(Build.Drape)
local Lay = require(Build.Lay)
local Paw = require(Build.Paw)
local Stud = require(Build.Stud)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local Tint = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Tint)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt
local sin, cos, rad, deg, clamp = math.sin, math.cos, math.rad, math.deg, math.clamp

-- y, how wide, how far in front, how far behind.
local ROWS = {
	{ 3.1, 0.4, 0.38, 0.4 },
	{ 3.05, 0.52, 0.42, 0.415 },
	{ 2.98, 0.66, 0.46, 0.43 },
	{ 2.86, 0.78, 0.505, 0.455 },
	{ 2.7, 0.86, 0.55, 0.49 },
	{ 2.45, 0.93, 0.58, 0.53 },
	{ 2.1, 1.02, 0.6, 0.64 },
	{ 1.7, 1.12, 0.62, 0.78 },
}
local MID, HIGH, BIG = 131, 2.21, 0.64 -- the paw: how far around, how high, how large

return {
	id = "halfcape",
	slot = "neck",
	name = "Paw Print",
	set = "pawcorps",
	tier = 3,
	channels = { "accent", "second", "metal" },
	make = function(w)
		local Cut, Field, Move, mix, far = w.Cut, w.Field, w.Move, w.Colour.mix, w.far
		local c = w.colours
		local red, done = Lay.night(w, c.accent)
		local cream = Tint.seen(c.second, red, 0.3)
		local drape = Drape.new(w, { most = 0.9 })

		local function size(y: number): (number, number, number)
			local i = 2
			while i < #ROWS and ROWS[i][1] > y do
				i += 1
			end
			local p, q = ROWS[i - 1], ROWS[i]
			local t = clamp((p[1] - y) / (p[1] - q[1]), 0, 1.3)
			return p[2] + (q[2] - p[2]) * t, p[3] + (q[3] - p[3]) * t, p[4] + (q[4] - p[4]) * t
		end
		-- The front edge runs from the clasp outwards over the arm; behind it ends in the middle of her back.
		local front = Field.curve({ 1.7, 2.0, 2.3, 2.6, 2.86, 3.1 }, { 0.82, 0.8, 0.7, 0.45, 0.24, 0.2 })
		local function first(y: number): number
			local wide = size(y)
			return deg(math.asin(clamp(front(y) / wide, 0, 0.96)))
		end
		local LAST = 183
		-- u = how far around: 0 the front edge, 1 the one behind.
		local top = Field.curve({ 0, 0.12, 0.3, 0.6, 1 }, { 2.84, 2.96, 3.06, 3.06, 3.03 })
		local hem = Field.curve({ 0, 0.1, 0.3, 0.6, 0.9, 1 }, { 2.05, 1.94, 1.87, 1.85, 1.84, 1.88 })
		local FOLDS = { { 0.44, 0.075 }, { 0.86, 0.07 } }
		local function fold(u: number, y: number): number
			local low = clamp((2.6 - y) / 0.8, 0, 1)
			local best = 0
			for _, one in FOLDS do
				best += math.exp(-((u - one[1]) / one[2]) ^ 2)
			end
			return best * low
		end
		-- From the sheet to the bind pose: a few steps towards the place whose sheet it is.
		local function back(x: number, y: number, z: number): Vector3
			local p, q = x, y
			for _ = 1, 30 do
				local a, b = drape.sheet(p, q, z)
				p, q = p - (a - x) * 0.8, q - (b - y) * 0.8
			end
			return V(p, q, z)
		end
		local function at(u: number, v: number): Vector3
			local y = top(u) + (hem(u) - top(u)) * v
			local wide, ahead, behind = size(y)
			local from = first(y)
			local a = rad(from + (LAST - from) * u)
			local out = 0.055 * fold(u, y)
			return back(-(wide + out) * sin(a), y, -((if cos(a) > 0 then ahead else behind) + out) * cos(a))
		end
		local cape = Leaf.make({
			at = at,
			cells = if far
				then { { 0, 0.16, 0.36, 0.55, 0.78, 1 }, { 0, 0.18, 0.5, 1 } }
				else {
					{ 0, 0.05, 0.12, 0.2, 0.29, 0.37, 0.44, 0.52, 0.6, 0.68, 0.76, 0.82, 0.87, 0.93, 1 },
					{ 0, 0.08, 0.18, 0.32, 0.5, 0.75, 1 },
				},
			thick = if far then 0.05 else 0.03,
			colour = red,
			crisp = 70,
		})

		-- Where a place lies on the cloth: around (0 to 1), its height on the sheet, degrees; and which side it looks to.
		local function where(x: number, y: number, z: number): (number, number, number)
			local p, q = drape.sheet(x, y, z)
			local wide, ahead, behind = size(q)
			local a = deg(math.atan2(-p / wide, -z / (if z < 0 then ahead else behind)))
			if a < -90 then
				a += 360
			end
			local from = first(q)
			return (a - from) / (LAST - from), q, a
		end
		local function outer(x: number, z: number, a: number?, k: number?): boolean
			return a == nil or k == nil or a * (x + 0.25) + k * z > 0
		end
		local function edge(u: number, y: number): number
			local wide = size(y)
			local s = clamp(u, 0, 1)
			local low = y - hem(s)
			local side = min(u * 1.75 * wide, (1 - u) * 1.75 * wide)
			-- Round corners below.
			local h = max(0.14 - abs(low - side), 0) / 0.14
			return min(low, side) - h * h * 0.035
		end
		Cut.split(cape, function(x, y, z, a, _, k)
			local u, q = where(x, y, z)
			return if outer(x, z, a, k) then (if far then 0.075 else 0.058) - edge(u, q) else -0.3
		end, cream)
		if not far then
			Cut.split(cape, function(x, y, z, a, _, k)
				local u, q = where(x, y, z)
				return if outer(x, z, a, k) then 0.008 - abs(edge(u, q) - 0.063) else -0.3
			end, w.ink)
		end
		-- How far around in studs, measured at the height of the paw.
		local arc = {}
		local broad, ahead, behind = size(HIGH)
		local sum = 0
		for i = 0, 200 do
			local a = rad(i)
			arc[i] = sum
			sum += sqrt((broad * cos(a)) ^ 2 + ((if i < 90 then ahead else behind) * sin(a)) ^ 2) * rad(1)
		end
		local function long(a: number): number
			local s = clamp(a, 0, 199)
			local i = math.floor(s)
			return arc[i] + (arc[i + 1] - arc[i]) * (s - i)
		end
		local paw = Paw.print(BIG)
		local middle = long(MID)
		Cut.split(cape, function(x, y, z)
			-- (On the lining too: it blows about.)
			local _, q, turn = where(x, y, z)
			return paw(long(turn) - middle, q - HIGH)
		end, cream)

		-- ── Behind it hangs on three bones ──
		local points = {}
		for i, v in { 0.24, 0.5, 0.75, 1 } do
			local p = at(0.8, v)
			points[i] = p
		end
		local chain = w:Chain({
			name = "halfcape",
			kind = "own",
			above = "waist",
			points = points,
			move = function(i: number, s: any): CFrame
				local own, dt = s.own, s.dt
				local run = clamp(s.speed / 14, 0, 1.2) * (1 - s.flat)
				-- To her left there is room for it; behind her stands the ladder. In the flight it streams along her left hip, flat:
				-- lifted, it stands edge-on to whoever flies behind her, and the paw is gone.
				local goal = clamp(s.jolt.X * 0.08 - s.jolt.Y * 0.07, -4, 22) + 6 * run + 22 * s.flat
				local side = Move.spring(own, i, goal, 8 - i, 0.22, dt)
				local lift = Move.spring(
					own,
					10 + i,
					clamp(s.jolt.Z * 0.03, 0, 5)
						+ 2 * run
						+ (3 * Move.beat(s.phase - 0.45 * i))
							* s.flat
							* (1 - clamp((s.sweep - 26) / 16, 0, 1)),
					7 - i,
					0.25,
					dt
				)
				local late = i * 0.9
				local flutter = sin(s.time * 12 - late * 1.6) * (0.8 + 1.1 * i) * (s.flat + 0.6 * run)
				local calm = sin(s.time * 1.4 - late) * 0.9 * (1 - s.flat)
				return Move.turn(-min(lift, 6), 0, -(max(side, -3) * (0.5 + 0.25 * i) + flutter + calm))
			end,
		})
		local bones = chain.bones
		local soft = w.Bind.soft
		local function bind(x: number, y: number, z: number, out: { number }): number
			local count = drape.bind(x, y, z, out)
			local u, q = where(x, y, z)
			-- What the arm does not hold and lies below the shoulder blade, belongs to the chain.
			local free = (out[2] + out[4]) * soft(0.42, 0.68, u) * soft(0, 0.4, 2.86 - q)
			if free <= 0.001 then
				return count
			end
			local rest = 1 - free / max(out[2] + out[4], 1e-6)
			out[2] *= rest
			out[4] *= rest
			local v = clamp((q - hem(clamp(u, 0, 1))) / 1.25, 0, 1)
			local t = clamp((1 - v) * 3.4 - 0.9, 0, 2)
			local n = min(math.floor(t), 1)
			-- (Its hold on her hips and legs goes over to the chain: four bones are the most.)
			for i = 9, 11, 2 do
				free += out[i + 1]
				out[i + 1] = 0
			end
			-- Low behind her leg pushes it, when that swings back.
			local push = 0.75
				* free
				* soft(0, 0.3, 2.16 - q)
				* soft(-0.1, 0.25, z)
				* (1 - soft(0.72, 0.96, u))
			free -= push
			out[11], out[12] = w.Figure.INDEX.lefthip, push
			out[13], out[14] = bones[n + 1], free * (1 - (t - n))
			out[15], out[16] = bones[n + 2], free * (t - n)
			return 8
		end
		w:Put(cape, {
			name = "halfcape",
			bind = bind,
			far = true,
			line = if far then 0.02 else INK,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a, _, k): number
					if not outer(x, z, a, k) then
						return 0.2
					end
					local u, q = where(x, y, z)
					-- Below the collar, and beside each fold where it falls in.
					local best = q - 2.93
					for _, one in FOLDS do
						best =
							max(best, 0.05 * clamp((2.5 - q) / 0.6, 0, 1.3) - abs(u - one[1] - 0.105) * 1.3)
					end
					return best
				end,
			},
		})

		-- ── The clasp ──
		if not far then
			local p = at(0.03, 0.05)
			local round = Stud.make(
				w,
				{ { at = p + V(0.015, 0, -0.02), out = V(-0.35, 0.15, -1), r = 0.088, high = 0.05 } },
				{
					colour = c.metal,
					light = mix(c.metal, 0xFFFFFF, 0.5),
					sides = 12,
				}
			)
			local place = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
			w:Put(round, {
				name = "clasp",
				bind = function(_: number, _: number, _: number, out: { number }): number
					local count = drape.bind(p.X, p.Y, p.Z, place)
					for i = 1, count * 2 do
						out[i] = place[i]
					end
					return count
				end,
				line = 0.03,
				thin = false,
				tones = false,
			})
		end
		done()
	end,
}

--!native
--[[
	Passed Around in Class: a paper dart as large as she is, folded out of a page of an exercise book, nose up on her back. Everybody
	has drawn on it. At rest its wings stand folded behind her; in the air they snap open and are her wings, stiff and quick.
	Both tips have been dipped in ink. In its crease sits a stowaway: a drop with two large eyes that looks back at whoever follows.
	Page: design/hero/lands/toon.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Fold = require(HeroWear.Build.Fold)
local Wet = require(HeroWear.Build.Wet)

local V = Vector3.new
local abs, min, sqrt = math.abs, math.min, math.sqrt

-- Of her right side, the wings open. The keel lies on her back.
local NOSE, TAIL = V(0, 3.72, 1.42), V(0, 0.98, 0.76)
local TIP = V(2.25, 0.62, 0.72)
local PIVOT = V(0, 2.2, 1.05)
local function edge(t: number): Vector3 -- the leading edge
	return NOSE:Lerp(TIP, t)
end
local ROOT = 0.045
local R = 0.34 -- the stowaway: half as wide
local SEAT = NOSE:Lerp(TAIL, 0.52) + V(0, 0, R * 0.92)
local HINGE = (NOSE - TAIL).Unit -- the crease between keel and wing
local AWAY = V(0, -HINGE.Z, HINGE.Y) -- straight out of it, away from her
local BEND, NOTCH = edge(0.56), V(1.16, 0.86, 0.75) -- the crease that lets the outer part bend, and where it meets the trailing edge

-- How far a place lies beyond that crease, towards the tip.
local ALONG = (NOTCH - BEND).Unit
local OUT = V(-ALONG.Y, ALONG.X, 0).Unit
local function beyond(x: number, y: number): number
	return (x - BEND.X) * OUT.X + (y - BEND.Y) * OUT.Y
end

-- How far outside of the leading edge.
local LEAD = V(TIP.X - NOSE.X, TIP.Y - NOSE.Y, 0).Unit
local function lead(a: number, y: number): number
	return -a * LEAD.Y + (y - NOSE.Y) * LEAD.X
end

-- ── What they drew: strokes { x1, y1, x2, y2 } or rings { x, y, r }; the pen is a blue one ──
type Any = any
local RIGHT: { Any } = {
	-- A round monster with ears, legs and a silly tooth.
	{ 0.62, 1.62, 0.2 },
	{ 0.48, 1.77, 0.45, 1.95 },
	{ 0.45, 1.95, 0.57, 1.82 },
	{ 0.68, 1.82, 0.8, 1.94 },
	{ 0.8, 1.94, 0.77, 1.76 },
	{ 0.55, 1.67, 0.03 },
	{ 0.69, 1.67, 0.03 },
	{ 0.52, 1.56, 0.6, 1.52 },
	{ 0.6, 1.52, 0.72, 1.56 },
	{ 0.55, 1.43, 0.53, 1.33 },
	{ 0.7, 1.43, 0.73, 1.33 },
}
local LEFT: { Any } = {
	-- An arrow: pass it on. And a heart.
	{ 0.36, 1.32, 0.86, 1.46 },
	{ 0.86, 1.46, 0.74, 1.52 },
	{ 0.86, 1.46, 0.79, 1.35 },
	{ 0.56, 1.72, 0.66, 1.9 },
	{ 0.56, 1.72, 0.44, 1.88 },
	{ 0.44, 1.88, 0.47, 1.96 },
	{ 0.47, 1.96, 0.56, 1.9 },
	{ 0.56, 1.9, 0.63, 1.97 },
	{ 0.63, 1.97, 0.66, 1.9 },
}
local function drawn(list: { Any }, x: number, y: number): number
	-- (By hand: no line is quite straight.)
	x += 0.008 * math.sin(y * 31)
	y += 0.008 * math.sin(x * 27)
	local best = 9
	for _, o in list do
		local d
		if #o == 3 then
			d = abs(sqrt((x - o[1]) ^ 2 + (y - o[2]) ^ 2) - o[3])
		else
			local dx, dy = o[3] - o[1], o[4] - o[2]
			local t = math.clamp(((x - o[1]) * dx + (y - o[2]) * dy) / (dx * dx + dy * dy), 0, 1)
			d = sqrt((x - o[1] - dx * t) ^ 2 + (y - o[2] - dy * t) ^ 2)
		end
		best = min(best, d)
	end
	return best
end

return {
	id = "passedaround",
	slot = "wings",
	name = "Passed Around in Class",
	set = "stillwet",
	tier = 4,
	channels = { "main", "metal", "second", "accent", "glow" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Colour.mix
		local far = w.far

		-- ── How it moves: one body, two wings, each bends once ──
		local function move(i: number, s: any): CFrame
			local own, dt, flat, t = s.own, s.dt, s.flat, s.time
			local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
			local strong = s.beat / 24 * flat * (1 - dive)
			if i == 1 then
				-- In the air it turns its nose to where she flies and makes room for her head; on the ground it nods after her.
				local tilt = Move.spring(
					own,
					"tilt",
					flat * (-20 * (1 - dive) + 6 * dive)
						+ math.clamp(s.jolt.Y * 0.05 - s.jolt.Z * 0.05, -9, 9),
					9,
					0.45,
					dt
				)
				local roll = Move.spring(
					own,
					"roll",
					math.clamp(s.turn * 0.09, -22, 22) * (0.4 + 0.6 * flat),
					7,
					0.45,
					dt
				)
				local off = Move.spring(
					own,
					"off",
					flat * (0.42 + 0.05 * Move.beat(s.phase - 0.5) * strong),
					9,
					0.5,
					dt
				)
				return CFrame.new(0, -0.06 * Move.beat(s.phase) * strong, off)
					* Move.turn(tilt, 0, roll + 1.2 * math.sin(t * 1.1) * (1 - flat))
			end
			if i == 6 then
				-- It sits where the two pages meet: folded they leave room for it only far out (a ball between two walls that stand 30
				-- degrees off lies two of its radii from their corner), open it lies in the crease. It looks to where she
				-- turns, ducks when the wings beat, and shakes with laughter when she is happy.
				local bob = Move.spring(own, "bob", math.clamp(-s.jolt.Y * 0.004, -0.1, 0.16), 15, 0.22, dt)
				local look = Move.spring(own, "look", math.clamp(-s.turn * 0.3, -40, 40), 6, 0.6, dt)
				look += (1 - flat) * 24 * math.clamp(math.sin(t * 0.5) * 2.4, -1, 1)
				local out = AWAY * (1.42 * R * (1 - flat))
					+ V(0, bob - 0.02 * strong * Move.beat(s.phase - 0.3), 0)
				return CFrame.new(out) * Move.turn(8 * flat, look, 5 * math.sin(t * 1.7) * (1 - 0.5 * flat))
			end
			local k = if i < 4 then 1 else -1
			if i == 2 or i == 4 then
				-- 60 degrees: folded. It opens with a snap and swings over, as stiff paper does.
				local stroke = Move.beat(s.phase) * strong
				local folded = 60 - 17 * s.open + 2.5 * math.sin(t * 1.3 + k * 0.4) - 20 * s.lift
				local open = 7 + 30 * dive + 24 * stroke - 6 * strong
				local wide = Move.spring(own, "wide" .. i, folded + (open - folded) * flat, 14, 0.36, dt)
				-- (Round the crease itself, which leans: round an upright line the paper would tear there.)
				return CFrame.fromAxisAngle(HINGE, math.rad(-k * wide))
			end
			-- The outer part comes a moment later and bends the other way.
			local after = Move.beat(s.phase - 0.75) * strong
			local bend = Move.spring(
				own,
				"bend" .. i,
				(1 - flat) * (-24 + 4 * math.sin(t * 1.3 - 0.9)) + flat * (-10 - 14 * dive) + 26 * after,
				16,
				0.34,
				dt
			)
			return CFrame.fromAxisAngle(V(ALONG.X * k, ALONG.Y, 0).Unit, math.rad(bend * k))
		end
		local flip = V(-1, 1, 1)
		local chain = w:Chain({
			name = "dart",
			kind = "own",
			above = "waist",
			points = {
				PIVOT,
				V(ROOT, 2.2, 1.05),
				(BEND + NOTCH) / 2,
				V(-ROOT, 2.2, 1.05),
				((BEND + NOTCH) / 2) * flip,
				SEAT,
				SEAT + V(0, 0.4, 0),
			},
			from = { 0, 1, 2, 1, 4, 1 },
			move = move,
		})
		local bones = {}
		for i = 1, 6 do
			bones[i] = w.Hair.pin(chain, i)
		end
		-- (The ink around the keel stands a little off it and has to stay with it, or it swings out with the wing as a black wedge.)
		local function bind(x: number, y: number, z: number, out: { number }): number
			local side = if x > 0 then 0 else 2
			local a = abs(x)
			local which = if a < ROOT + 0.045 then 1 elseif beyond(a, y) > 0.02 then 3 + side else 2 + side
			return bones[which](x, y, z, out)
		end

		-- ── Ink on the tips ──
		local dip, shine = Wet.run(w, nil, {
			{ { { 2.2, 0.62, 0.72 }, { 1.95, 0.75, 0.75 }, { 1.72, 0.95, 0.8 } }, { 0.36, 0.3, 0.1 } },
			{ { { 1.98, 0.7, 0.72 }, { 1.62, 0.79, 0.75 }, { 1.42, 0.83, 0.75 } }, { 0.22, 0.09, 0.05 } },
			{ { { 1.95, 0.9, 0.8 }, { 1.66, 1.22, 0.86 }, { 1.52, 1.38, 0.9 } }, { 0.18, 0.06, 0.075 } },
			{ { { 1.3, 0.98, 0.8 }, { 1.3, 0.98, 0.8 } }, { 0.05, 0.05 } },
			{ { { 1.42, 1.12, 0.8 }, { 1.42, 1.12, 0.8 } }, { 0.03, 0.03 } },
		})
		local onto = Wet.on(w, dip, shine)
		local ruled = mix(c.main, mix(c.glow, c.second, 0.25), 0.42)
		local pen = mix(c.glow, c.second, 0.42)
		local dart = Fold.new(w, {
			paper = c.main,
			print = c.metal,
			dots = mix(c.metal, c.accent, 0.62),
			thick = 0.03,
			step = 0.1,
			-- What lies open to the sky is light; folded or not, it stays as it was drawn.
			draw = function(_, x, y, _, front, panel, _, _, level)
				local a = abs(x)
				-- The leading edge gets its line on the sheet itself: flat in the wind nothing stands out behind it.
				if not far and panel.name ~= "keel" and lead(a, y) > -0.034 then
					return w.ink
				end
				if far or panel.name ~= "wing" or not front then
					return nil
				end
				if drawn(if x > 0 then RIGHT else LEFT, a, y) < 0.0135 then
					return pen
				end
				if abs(a - 1.02) < 0.0085 then
					return Fold.tone(mix(c.main, c.accent, 0.7), level)
				end
				return if y % 0.17 < 0.016 then Fold.tone(ruled, level) else nil
			end,
			over = function(colour, x, y, z, front)
				return onto(colour, abs(x), y, z, front)
			end,
		})
		for k = 1, -1, -2 do
			local function at(p: Vector3, more: number?): Vector3
				return V(p.X * k, p.Y, p.Z + (more or 0))
			end
			local nose, tail = at(NOSE + V(ROOT, 0, 0)), at(TAIL + V(ROOT, 0, 0))
			local bend, notch, tip = at(BEND), at(NOTCH), at(TIP)
			local front = V(0, 0, -9)
			local up = V(0, 1, 0)
			dart:Panel(
				{ nose, tail, notch, bend },
				{ from = front, along = up, name = "wing", level = if k > 0 then 0 else 1 }
			)
			dart:Panel(
				{ bend, notch, tip },
				{ from = front, along = up, name = "wing", level = if k > 0 then 1 else 0 }
			)
			-- The corner folded over the nose: there one sees the back of the page.
			local lift = 0.045
			local root, half = NOSE:Lerp(TAIL, 0.5) + V(ROOT, 0, 0), edge(0.4)
			dart:Panel(
				{ at(NOSE + V(ROOT + 0.01, -0.05, 0), lift), at(root, lift), at(half, lift) },
				{ from = front, along = up, back = true, level = if k > 0 then 0 else 1 }
			)
			-- The keel, down to her back.
			local keel, stern = V(0, 2.95, 0.86), V(0, 1.05, 0.5)
			dart:Panel(
				{ nose, tail, stern, keel },
				{ from = V(-9 * k, 0, 0), along = up, name = "keel", level = 2 }
			)
		end
		dart:Put({ name = "dart", bind = bind, line = 0.036, far = true })

		-- ── The stowaway ──
		do
			local ink, _, blue = Wet.colours(w)
			local low, x, z = SEAT.Y - R, SEAT.X, SEAT.Z
			local drop = w.Loft.make({
				{ low, R * 0.02, nil, nil, x, z },
				{ low + R * 0.08, R * 0.52, nil, nil, x, z },
				{ low + R * 0.38, R * 0.9, nil, nil, x, z },
				{ low + R * 0.88, R * 1.02, nil, nil, x, z },
				{ low + R * 1.4, R * 0.86, nil, nil, x, z },
				{ low + R * 1.86, R * 0.52, nil, nil, x + 0.01, z },
				{ low + R * 2.3, R * 0.24, nil, nil, x + 0.045, z },
				{ low + R * 2.62, R * 0.05, nil, nil, x + 0.13, z },
			}, { sides = if far then 8 else 22, crisp = 180, colour = ink })
			Wet.paint(w, drop)
			local middle = low + R * 1.02
			local function round(at: Vector3, wide: number, high: number): any
				return function(px: number, py: number, pz: number): number
					if pz < z then
						return -0.1
					end
					local p, q = (px - at.X) / wide, (py - at.Y) / high
					return (1 - sqrt(p * p + q * q)) * wide
				end
			end
			for side = -1, 1, 2 do
				local eye = V(x + side * 0.142, middle + 0.05, 0)
				w.Cut.split(drop, round(eye, 0.135, 0.165), 0xFFFFFF)
				w.Cut.split(drop, round(eye + V(-side * 0.02, -0.01, 0), 0.078, 0.1), w.ink)
				w.Cut.split(drop, round(eye + V(-side * 0.02 + 0.03, 0.045, 0), 0.028, 0.034), 0xFFFFFF)
			end
			-- A grin with one tooth.
			w.Cut.split(drop, function(px, py, pz)
				local u, v = px - x, py - middle + 0.16
				return if pz < z then -0.1 else min(0.074 - sqrt(u * u + v * v), -v)
			end, mix(blue, 0xFFFFFF, 0.25))
			w.Cut.split(drop, function(px, py, pz)
				local u, v = px - x - 0.02, py - middle + 0.16
				return if pz < z then -0.1 else min(0.02 - abs(u), -v, v + 0.032)
			end, 0xFFFFFF)
			w:Put(drop, {
				name = "stowaway",
				bind = bones[6],
				line = 0.024,
				tones = false,
				thin = false,
				finish = "satin",
				far = true,
			})
		end

		-- ── What gathers at the tips: thick ink round the corner, and a drop that does not fall in this lesson ──
		for k = 1, -1, -2 do
			local tip = V(TIP.X * k, TIP.Y, TIP.Z)
			local own = {
				name = "ink",
				bind = bind,
				line = false,
				tones = false,
				thin = false,
				finish = "satin",
				far = true,
			}
			local blob = w.Skin.over(
				w.Field.join(
					0.06,
					w.Field.egg(tip.X - 0.02 * k, tip.Y + 0.02, tip.Z, 0.12, 0.085, 0.075),
					w.Field.rod(
						{ tip.X - 0.1 * k, tip.Y + 0.08, tip.Z + 0.02 },
						{ tip.X - 0.3 * k, tip.Y + 0.3, tip.Z + 0.07 },
						0.06,
						0.035
					)
				),
				{ tip.X - 0.42, tip.Y - 0.12, tip.Z - 0.12, tip.X + 0.42, tip.Y + 0.42, tip.Z + 0.2 },
				if far then 0.14 else 0.06,
				{ colour = (Wet.colours(w)) }
			)
			Wet.paint(w, blob)
			w:Put(blob, own)
			if not far then
				w:Put(Wet.drop(w, tip + V(0.01 * k, -0.02, 0), if k > 0 then 0.3 else 0.2, 0.062), own)
			end
		end
	end,
}

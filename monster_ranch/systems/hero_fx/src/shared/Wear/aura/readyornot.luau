--!native
--[[
	Sewn Into the Air: a needle nobody holds sews once round her, in thick yellow stitches one can count: a rabbit, a star, a cloud.
	What is finished lives for a moment. Then the thread is pulled, all of it runs away along its own line, and it begins again.
	The smallest rabbit of the land stands beside it with both paws before its eyes. It only looks when there is nothing left to
	see. On the way the needle comes along and sews a short seam behind her.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Quilt = require(Build.Quilt)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, abs, min, max, floor, sqrt, pi, atan2 =
	math.sin, math.cos, math.abs, math.min, math.max, math.floor, math.sqrt, math.pi, math.atan2
local at, soft, into, pop = Ease.at, Ease.soft, Ease.into, Ease.pop

local SEWN, PULL, GONE, ROUND = 3.3, 4.7, 5.5, 6.2
local BEHIND = -0.7 -- the figure stands behind her
local WAITS = 2.0 -- where it waits with the end of the thread
local TAIL = 6.5 -- so far one sees the thread when it is pulled out
local OUT_X, OUT_Y = 0.83, 0.56 -- and there
local SEAM, PITCH = 9, 0.92 -- stitches behind her on the way

-- ─── What is sewn: closed lines round her, right in the picture and up ───────────────

local SAMPLES = 160

-- The same line in even steps, from the point that lies most to the right and low.
local function even(path: { number }): any
	local n = #path // 2
	local first, best = 1, -99
	for i = 1, n do
		local much = path[i * 2 - 1] - path[i * 2] * 1.5
		if much > best then
			first, best = i, much
		end
	end
	local xs, ys, far = {}, {}, { 0 }
	for i = 0, n do
		local p = (first - 1 + i) % n + 1
		xs[i + 1], ys[i + 1] = path[p * 2 - 1], path[p * 2]
		if i > 0 then
			far[i + 1] = far[i] + sqrt((xs[i + 1] - xs[i]) ^ 2 + (ys[i + 1] - ys[i]) ^ 2)
		end
	end
	local long, x, y, k = far[n + 1], {}, {}, 1
	for i = 0, SAMPLES do
		local want = long * i / SAMPLES
		while k < n and far[k + 1] < want do
			k += 1
		end
		local s = (want - far[k]) / max(far[k + 1] - far[k], 1e-6)
		x[i + 1], y[i + 1] = xs[k] + (xs[k + 1] - xs[k]) * s, ys[k] + (ys[k + 1] - ys[k]) * s
	end
	return { x = x, y = y, long = long }
end

-- One ear stands, the other one is too long and bends over.
local function rabbit(): { number }
	return Toon.Brush.smooth({
		{ 1.4, 0.4 },
		{ 2.4, 0.7 },
		{ 2.7, 1.7 },
		{ 2.0, 2.7 },
		{ 2.9, 3.5 },
		{ 3.1, 4.7 },
		{ 2.3, 5.8 },
		{ 2.3, 6.8 },
		{ 2.9, 7.3 },
		{ 3.6, 6.8 },
		{ 4.1, 5.7 },
		{ 4.9, 5.7 },
		{ 5.0, 7.2 },
		{ 4.0, 8.6 },
		{ 2.4, 8.8 },
		{ 1.2, 7.9 },
		{ 0.8, 6.5 },
		{ 0, 6.3 },
		{ -0.8, 6.5 },
		{ -1.0, 8.2 },
		{ -1.8, 9.9 },
		{ -2.9, 9.7 },
		{ -3.1, 8.0 },
		{ -2.3, 5.8 },
		{ -3.1, 4.7 },
		{ -2.9, 3.5 },
		{ -2.0, 2.7 },
		{ -2.7, 1.7 },
		{ -2.4, 0.7 },
		{ -1.4, 0.4 },
	}, true, 6)
end

local function star(): { number }
	local points = {}
	for i = 0, 9 do
		local a, r = pi / 2 + i * pi / 5, if i % 2 == 0 then 4.6 else 2.6
		points[i + 1] = { r * cos(a), 3.95 + r * sin(a) }
	end
	return Toon.Brush.smooth(points, true, 6)
end

local BUMPS = {
	{ -3.5, 2.3, 1.8 },
	{ -2.0, 5.1, 1.75 },
	{ 1.5, 5.7, 2.2 },
	{ 3.7, 2.4, 1.9 },
}
local function cloud(): { number }
	local path = {}
	for i = 0, 119 do
		local a = i / 120 * 2 * pi
		local dx, dy, far = cos(a), sin(a), if sin(a) < -0.1 then min(-2.5 / sin(a), 3.4) else 0 -- flat below
		for _, c in BUMPS do
			-- How far a ray from her middle goes until it leaves this one.
			local px, py = c[1], c[2] - 3
			local on = px * dx + py * dy
			local under = c[3] * c[3] - (px * px + py * py - on * on)
			if under > 0 then
				far = max(far, on + sqrt(under))
			end
		end
		table.insert(path, dx * far)
		table.insert(path, 3 + dy * far)
	end
	return path
end

local figures: { any }? = nil
local function drawn(): { any }
	local all = figures or { even(rabbit()), even(star()), even(cloud()) }
	figures = all
	return all
end

-- ─── The piece ───────────────────────────────────────────────────────────────────────

return {
	id = "readyornot",
	slot = "aura",
	name = "Sewn Into the Air",
	line = "A needle nobody holds sews a rabbit, a star and a cloud. A real rabbit would love to see them, but does not dare to look.",
	set = "readyornot",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "hair", "tip", "glow" },
	budget = { particles = 8, parts = 42, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, stitches = {}, clock = 0, calm = 0, way = {} }
		state.count = if kit.own then 30 else 22
		for i = 1, state.count do
			state.stitches[i] = Quilt.stitch(kit)
		end
		Toon.rest()
		state.needle, state.thread = Quilt.needle(kit), Quilt.thread(kit)
		state.rabbit = Quilt.hides(kit)
		state.shade = Toon.shade(kit)
		state.pack = Pack.new(kit, {
			{ at = V(2.9, 0, -0.9), air = V(-1.9, -1.5, 2.4) },
		}, "hop")
		state.spot = kit:Point()
		state.bits = kit:Spray(state.spot, {
			sprite = "star",
			n = 8,
			life = { 0.3, 0.6 },
			speed = { 2, 5 },
			size = { { 0, 0 }, { 0.2, 0.36 }, { 1, 0 } },
			colour = { kit.colours.accent, kit.colours.second },
			from = "ball",
			drag = 3,
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local shown = pack.shown * (0.8 + 0.2 * pack.much)
		state.calm = math.clamp(state.calm + (if pack.quiet then dt / 0.4 else -dt / 0.2), 0, 1)
		if state.calm > 0 then
			state.clock += dt
		else
			state.clock = 0
		end
		if shown < 0.05 then
			for _, one in state.stitches do
				one:Hide()
			end
			state.needle:Hide()
			state.thread:Hide()
			state.rabbit:Hide()
			state.shade:Hide()
			table.clear(state.way)
			return
		end
		local t = kit.time
		local calm = soft(state.calm)
		local round = floor(state.clock / ROUND)
		local p = state.clock - round * ROUND
		local own = drawn()[round % 3 + 1]
		local feet = Toon.upright(kit, kit.hero:Feet().Position)

		-- ─── The figure: a place on its line, in studs from where it began ───
		local lives = Ease.bump(p, SEWN + 0.1, PULL, 0.12)
		local up, wide, tall, roll = 0, 1, 1, 0
		local kind = round % 3
		if kind == 0 then
			-- A rabbit hops.
			local h = abs(sin((p - SEWN) * 6.6))
			up, tall = 0.5 * h * lives, 1 + (0.07 * h - 0.04) * lives
			wide = 2 - tall
		elseif kind == 1 then
			roll = 0.16 * sin((p - SEWN) * 9) * lives
		else
			wide = 1 + 0.06 * sin((p - SEWN) * 8) * lives
			tall = 2 - wide
		end
		local pulled = if p > PULL then (own.long + TAIL + 1.5) * at(p, PULL, GONE) ^ 2 else 0
		local function line(q: number): (number, number)
			local s = math.clamp(q / own.long, 0, 1) * SAMPLES
			local i = min(floor(s), SAMPLES - 1)
			local x = own.x[i + 1] + (own.x[i + 2] - own.x[i + 1]) * (s - i)
			local y = own.y[i + 1] + (own.y[i + 2] - own.y[i + 1]) * (s - i)
			if q > own.long then
				-- Out of the end, straight on to the needle.
				return x + OUT_X * (q - own.long), y + OUT_Y * (q - own.long)
			end
			x *= wide
			y = y * tall + up
			if roll ~= 0 then
				local c, d = cos(roll), sin(roll)
				local dy = y - 3.5
				return x * c - dy * d, 3.5 + x * d + dy * c
			end
			return x, y
		end
		local function place(x: number, y: number, near: number?): Vector3
			return (feet * CFrame.new(-x, y, -(near or BEHIND))).Position
		end
		local ahead = own.long * at(p, 0.1, SEWN)

		-- ─── On the way: where the needle has been ───
		local way = state.way
		if calm < 1 then
			local swing = sin(t * 7)
			local here = (if pack.air
				then kit.hero:Feet() * CFrame.new(1.9 + 0.3 * swing, -0.4 + 0.5 * cos(t * 7), 1.2)
				else kit.hero:Feet() * CFrame.new(-1.2, 1.9 + 0.45 * swing, 2.0)).Position
			local last = way[1]
			if last and (last - here).Magnitude > 40 then
				table.clear(way)
				last = nil
			end
			if not last or (last - here).Magnitude > 0.12 then
				table.insert(way, 1, here)
			else
				way[1] = here
			end
			while #way > 60 do
				table.remove(way)
			end
		else
			table.clear(way)
		end
		local function been(back: number): Vector3?
			for i = 1, #way - 1 do
				local a, b = way[i], way[i + 1]
				local long = (b - a).Magnitude
				if back <= long and long > 1e-4 then
					return a:Lerp(b, back / long)
				end
				back -= long
			end
			return nil
		end

		-- ─── Stitches ───
		local n = state.count
		local step = own.long / n
		for i, one in state.stitches do
			local q0 = (i - 0.5) * step
			local size, a, b = 0, nil :: any, nil :: any
			if calm > 0.02 then
				if p < SEWN + 0.2 then
					local since = (ahead - q0 - step * 0.2) / own.long * SEWN
					size = min(pop(since, 1), 1.2)
				elseif p < GONE then
					size = 1 - at(q0 + pulled - own.long, TAIL - 1.5, TAIL)
				end
				if size > 0.03 then
					local x1, y1 = line(q0 + pulled - step * 0.36)
					local x2, y2 = line(q0 + pulled + step * 0.36)
					a, b = place(x1, y1), place(x2, y2)
				end
			end
			if calm < 1 then
				local back = 0.5 + (i - 1) * PITCH
				local from = if i <= SEAM then been(back) else nil
				local to = if from then been(back + PITCH * 0.72) else nil
				if from and to and not (a and calm > 0.5) then
					a, b = from, to
					size = (1 - calm) * (1 - 0.7 * at(i, SEAM - 3, SEAM + 1))
				else
					size *= calm
				end
			end
			size *= shown
			local long = if a then (b - a).Magnitude else 0
			if long > 0.05 and size > 0.04 then
				local middle = (a + b) / 2
				local much = max(long, 0.62) * size
				local half = (a - b).Unit * much / 2
				one:Put(
					Toon.along(kit, middle + half, middle - half),
					V(math.clamp(much * 1.3, 0.5, 1.3), much, 0.3)
				)
			else
				one:Hide()
			end
		end

		-- ─── The needle ───
		local tip, dx, dy = Vector3.zero, 1, 0
		local size = 0.92 * shown
		if calm > 0.5 then
			local x, y
			if p < SEWN then
				local q = min(ahead + step * 0.5, own.long)
				x, y = line(q)
				local x2, y2 = line(max(q - 0.5, 0))
				dx, dy = x - x2, y - y2
				-- In and out, once for every stitch.
				local turn = ahead / step * 2 * pi
				local long = max(sqrt(dx * dx + dy * dy), 1e-3)
				local nx, ny = -dy / long, dx / long
				local beat = 0.3 * sin(turn)
				x, y = x + nx * beat, y + ny * beat
				dx, dy = dx / long + nx * 0.35 * cos(turn), dy / long + ny * 0.35 * cos(turn)
				size *= at(p, 0, 0.1)
			else
				-- It waits in the air, takes a run, and pulls.
				local far = max(pulled, WAITS * soft(at(p, SEWN, SEWN + 0.3)))
				far -= 1.2 * Ease.hop(at(p, PULL - 0.35, PULL + 0.05))
				x, y = line(own.long + 0.3 + math.clamp(far, 0, TAIL))
				y += 0.14 * sin(p * 9) * (1 - at(p, PULL - 0.3, PULL))
				dx, dy = OUT_X, OUT_Y
				size *= 1 - into(at(p, GONE - 0.06, GONE + 0.24))
			end
			tip = place(x, y, BEHIND + 0.25)
		else
			tip = way[1] or place(2.3, 3.4)
			local before = been(0.8)
			if before then
				local d = feet:VectorToObjectSpace(tip - before)
				dx, dy = -d.X, d.Y
			end
		end
		state.thread:Hide()
		if size > 0.05 then
			local card = Toon.upright(kit, tip) * CFrame.Angles(0, 0, atan2(-dx, -dy))
			state.needle:Put(card, V(size, size, 0.3))
			-- The thread, from its eye to the last stitch.
			local eye = (card * CFrame.new(0, Quilt.EYE * size, 0)).Position
			local last = state.stitches[if calm > 0.5 then math.clamp(floor(ahead / step + 0.3), 1, n) else 1]
			local from = last.part.CFrame.Position
			local long = (eye - from).Magnitude
			if not last._away and long < 9 and long > 0.1 then
				state.thread:Put(Toon.along(kit, eye, from), V(1, long, 0.3))
			end
		else
			state.needle:Hide()
		end

		-- ─── Who does not dare to look ───
		local one = pack.ones[1]
		local ground = pack.floor or one.place.Y
		local mood, lean, lift = "hide", 0.05 * sin(t * 2.2), 0
		if pack.air then
			lean = 0.3 + 0.16 * sin(t * 5)
		elseif calm > 0.5 then
			if p > SEWN and p < PULL then
				-- It hears that something is finished.
				lift = 0.16 * abs(sin(p * 13))
			elseif p > PULL + 0.42 and p < PULL + 0.72 then
				mood = "peek"
				lean = 0.12
			elseif p >= PULL + 0.72 and p < ROUND - 0.1 then
				mood = "oh"
				lean = -0.14 * sin((p - PULL) * 9)
			end
		end
		local s = 0.98 * shown
		local high = one.lift + lift
		local stands =
			V(one.place.X, if pack.air then one.place.Y else max(one.place.Y, ground) + 0.03, one.place.Z)
		state.rabbit:Show(
			mood,
			Toon.upright(kit, stands + V(0, high, 0)) * CFrame.Angles(0, 0, lean),
			V(s * one.wide, s * one.tall, 0.3)
		)
		if pack.floor and not pack.air then
			state.shade:Put(CFrame.new(stands), V(0.6, 1, 0.34) * max(1 - high * 0.4, 0.2))
		else
			state.shade:Hide()
		end

		-- A few sparks when the last stitch is done.
		if calm > 0.5 and p >= SEWN and (state.last or 9) < SEWN then
			local x, y = line(own.long)
			kit:Put(state.spot, CFrame.new(place(x, y, 0)))
			state.bits:Burst(8)
		end
		state.last = p
	end,
}

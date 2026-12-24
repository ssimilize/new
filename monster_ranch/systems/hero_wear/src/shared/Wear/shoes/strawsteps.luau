--!native
--[[
	Straw Steps: calves bound with cream cloth, white socks with a split beside the big toe, plaited straw sandals with teal straps.
	A small moon is pressed into the straw under each foot. Measures: build/tailor/moonpatrol/SKETCH.md.
]]
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local INK = 0.034

return {
	id = "strawsteps",
	slot = "shoes",
	name = "Straw Steps",
	set = "moonpatrol",
	tier = 2,
	channels = { "accent", "tip" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
		local c = w.colours
		local X = 0.315
		local cream = mix(c.accent, 0xFFFFFF, 0.7)
		local white = mix(c.accent, 0xFFFFFF, 0.93)
		local teal = c.tip or c.second
		local straw = mix(c.accent, 0x8A5A2B, 0.35)
		local function put(shape: any, name: string, line: any, tones: any)
			w:Put(shape, {
				name = name,
				on = "leg",
				at = w.Figure.bind("righthip"):Inverse(),
				bind = "limb",
				line = line,
				tones = tones,
				far = true,
				thin = if w.far then false else nil,
			})
		end

		-- ── The sock with its strap ──
		local sock = Field.column({
			{ 0.08, 0.205, 0.43, 0.32, X, 0, 2.3 },
			{ 0.13, 0.232, 0.47, 0.34, X, 0, 2.35 },
			{ 0.2, 0.238, 0.475, 0.345, X, 0, 2.3 },
			{ 0.26, 0.23, 0.435, 0.34, X, 0, 2.2 },
			{ 0.32, 0.212, 0.34, 0.31, X, 0, 2.1 },
			{ 0.38, 0.192, 0.222, 0.24, X },
			{ 0.46, 0.165, 0.185, 0.2, X },
		}, 0.05)
		local TOE = X - 0.055 -- between the big toe and the rest: its big toe is nearer to the other foot
		local rows = {}
		for _, side in { -1, 1 } do
			local last: Vector3? = nil
			for _, p in
				w.Lock.soft({
					V(TOE, 0.25, -0.4),
					V(X + side * 0.075 - 0.02, 0.32, -0.33),
					V(X + side * 0.16, 0.33, -0.22),
					V(X + side * 0.225, 0.27, -0.08),
					V(X + side * 0.25, 0.17, 0.06),
					V(X + side * 0.24, 0.08, 0.14),
				}, 3)
			do
				local at = w.Patch.onto(sock, p)
				if last then
					local d = at - last
					table.insert(rows, { last.X, last.Y, last.Z, d.X, d.Y, d.Z, d:Dot(d) })
				end
				last = at
			end
		end
		local function strap(x: number, y: number, z: number): number
			local best = 1e9
			for _, o in rows do
				local px, py, pz = x - o[1], y - o[2], z - o[3]
				local t = math.clamp((px * o[4] + py * o[5] + pz * o[6]) / o[7], 0, 1)
				px, py, pz = px - o[4] * t, py - o[5] * t, pz - o[6] * t
				best = min(best, px * px + py * py + pz * pz)
			end
			return 0.05 - sqrt(best)
		end
		local foot = w.Skin.over(
			Lay.swell(w, sock, strap, 0.024),
			{ X - 0.35, 0.05, -0.6, X + 0.35, 0.5, 0.5 },
			if w.far then 0.19 else 0.105,
			{ colour = white }
		)
		-- The notch between the toes.
		for i = 1, #foot.x do
			local x, y, z = foot.x[i], foot.y[i], foot.z[i]
			if z < -0.33 then
				local near = math.exp(-((x - TOE) / 0.035) ^ 2) * math.clamp((-0.33 - z) / 0.08, 0, 1)
				foot.z[i] = z + 0.06 * near
				foot.y[i] = y - 0.015 * near
			end
		end
		foot:Touch()
		Cut.split(foot, function(x, y, z)
			return if z < -0.31 and y < 0.27 then 0.015 - abs(x - TOE) else -0.3
		end, w.ink)
		Cut.split(foot, function(_, y, _)
			return max(0.132 - y, y - 0.44)
		end, w.ink)
		Lay.on(w, foot, strap, teal, INK * 0.85)
		put(foot, "sock", INK, {
			tint = Lay.tone,
			drawn = function(x: number, y: number, z: number): number
				return max(
					0.115 - x,
					0.165 - y,
					if z > -0.25 then 0.012 - abs(strap(x, y + 0.02, z)) else -1,
					y - 0.33
				)
			end,
		})

		-- ── The bound calf: every turn lies a little over the one above ──
		local LOW, HIGH, TURNS = 0.31, 1.0, 5
		local step = (HIGH - LOW) / TURNS
		local function lean(degrees: number): number
			return 0.055 * math.sin(math.rad(degrees - 20))
		end
		local wraps = {}
		for i = 0, TURNS do
			local y = LOW + step * i
			local r = 0.205 + 0.04 * i / TURNS
			if i > 0 and not w.far then
				table.insert(wraps, { y - 0.006, r - 0.004, r + 0.008, r + 0.02, X })
			end
			if i < TURNS and (not w.far or i % 2 == 0) or i == 0 then
				table.insert(wraps, { y, r + 0.014, r + 0.028, r + 0.04, X })
			end
		end
		if w.far then
			table.insert(wraps, { HIGH, 0.245, 0.255, 0.265, X })
		end
		local calf = Loft.make(wraps, {
			sides = if w.far then 7 else 14,
			crisp = 100,
			colour = cream,
			lift = function(degrees)
				return lean(degrees)
			end,
		})
		local function turn(x: number, y: number, z: number): number
			-- Studs above the lower edge of the turn it lies in.
			local up = y - LOW - lean(math.deg(math.atan2(x - X, -z)))
			return (up + step * 0.5) % step - step * 0.5
		end
		if not w.far then
			Cut.split(calf, function(x, y, z)
				return 0.009 - abs(turn(x, y, z))
			end, mix(w.ink, cream, 0.12))
			-- The small knot outside: two loops and two ends.
			local round =
				Field.column({ { 0.3, 0.219, 0.233, 0.245, X }, { 1, 0.26, 0.274, 0.286, X } }, 0.02)
			local function knot(more: number): any
				local out = X + 0.24
				return Cut.strokes({
					{
						{ V(out, 0.49, 0), V(out, 0.545, -0.07), V(out, 0.52, -0.11) },
						{ 0.012 + more, 0.026 + more, 0.012 + more },
					},
					{
						{ V(out, 0.49, 0), V(out, 0.545, 0.07), V(out, 0.52, 0.11) },
						{ 0.012 + more, 0.026 + more, 0.012 + more },
					},
					{ { V(out, 0.49, 0), V(out, 0.4, -0.06) }, { 0.01 + more, 0.02 + more } },
					{ { V(out, 0.49, 0), V(out, 0.4, 0.06) }, { 0.01 + more, 0.02 + more } },
				}, round)
			end
			Cut.split(calf, knot(0.016), w.ink)
			Cut.split(calf, knot(0), white)
		end
		put(calf, "calf", INK, {
			tint = Lay.tone,
			drawn = function(x: number, y: number, z: number): number
				local t = turn(x, y, z)
				return max(0.2 - x, min(-t, t + 0.045), y - 0.72)
			end,
		})

		-- ── The sandal ──
		local sole = Loft.make({
			{ 0, 0.225, 0.475, 0.36, X, 0, 2.6 },
			{ 0.012, 0.243, 0.5, 0.38, X, 0, 2.6 },
			{ 0.056, 0.255, 0.512, 0.392, X, 0, 2.6 },
			{ 0.1, 0.247, 0.504, 0.384, X, 0, 2.6 },
			{ 0.108, 0.232, 0.488, 0.368, X, 0, 2.6 },
		}, { sides = if w.far then 9 else 24, crisp = 60, colour = straw })
		local under = mix(straw, 0x8A5A2B, 0.3)
		if not w.far then
			-- Two rows of plaits at its side: short strokes that lean against each other.
			Cut.split(sole, function(x, y, z)
				if y < 0.012 or y > 0.1 then
					return -0.3
				end
				local s = math.atan2((x - X) * 1.9, -z) * 0.37
				local row = if y > 0.056 then 1 else -1
				local off = (s + row * (y - 0.056) * 0.62) % 0.075 - 0.0375
				return max(0.0065 - abs(off), 0.005 - abs(y - 0.056))
			end, mix(under, w.ink, 0.45))
		end
		-- The moon under it.
		local function print(rule: any): any
			return function(x, y, z)
				return if y > 0.008 then -0.3 else rule(x - X, z + 0.06)
			end
		end
		Cut.split(
			sole,
			print(function(u, v)
				return 0.155 - sqrt(u * u + v * v)
			end),
			under
		)
		Cut.split(
			sole,
			print(function(u, v)
				return min(0.128 - sqrt(u * u + v * v), sqrt((u - 0.06) ^ 2 + (v + 0.035) ^ 2) - 0.105)
			end),
			mix(c.accent, 0xFFFFFF, 0.4)
		)
		put(sole, "sandal", INK, {
			tint = Lay.tone,
			drawn = function(_: number, y: number, _: number): number
				return if y < 0.008 then -1 else 0.034 - y
			end,
		})
		w:Cover(Field.pair(Field.grow(sock, 0.07)))
		w:Cover(
			Field.pair(Field.column({ { 0.3, 0.27, 0.27, 0.28, X }, { 1.02, 0.3, 0.32, 0.32, X } }, 0.02))
		)
		w:Cover(Field.pair(Field.box(X, 0.05, -0.08, 0.3, 0.16, 0.6, 0.02)))
	end,
}

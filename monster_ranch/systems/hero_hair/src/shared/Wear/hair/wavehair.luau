--!native
-- The sea on her head: one great wave that breaks over the forehead, foam on its edge, a splash that stands as a crown.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0x1678DC -- the hair it was drawn in

local FOAM = 0xFFFFFF

-- The drops of the splash never lie still: one after the other leaps up and falls back, and all of them when she lands.
local SPLASH = V(0, 0.94, 0.24)
local HIGH = { 1, 0.72, 0.92, 0.78, 0.86 }
local TURNS = { 14, 84, 158, 232, 306 }
local ACTS: { any } = {
	{
		"splash",
		SPLASH,
		function(s, own)
			local x =
				Act.spring(own, "x", math.clamp(s.jolt.X * 0.06 - s.turn * 0.04, -13, 13), 9, 0.14, s.dt)
			local z =
				Act.spring(own, "z", math.clamp(s.jolt.Z * 0.05 + s.air.Z * 0.35, -14, 18), 9, 0.2, s.dt)
			local y = 0.03 * math.sin(s.time * 2.1) + 0.12 * s.lift * math.sin(s.time * 6)
			return CFrame.new(0, y, 0) * CFrame.Angles(math.rad(z), 0, math.rad(x))
		end,
	},
	{
		-- The curl of the great wave rolls, and never breaks.
		"curl",
		V(-1.3, 0.62, -0.9),
		function(s, own)
			local roll = 6 * math.sin(s.time * 1.35)
				+ Act.spring(own, "roll", math.clamp(s.jolt.Y * 0.05 - s.air.Y * 0.35, -20, 20), 8, 0.2, s.dt)
			return CFrame.new(0, 0.05 * math.sin(s.time * 1.35 + 1), 0)
				* CFrame.Angles(0, 0, math.rad(roll + s.lift * 9 * math.sin(s.time * 5)))
		end,
	},
}
for i, turn in TURNS do
	local a = math.rad(turn)
	table.insert(ACTS, {
		"drop" .. i,
		SPLASH + V(
			math.sin(a) * (0.5 + 0.46 * HIGH[i]),
			0.45 + 0.76 * HIGH[i],
			-math.cos(a) * (0.5 + 0.46 * HIGH[i])
		),
		function(s, own)
			-- A leap every 2.6 seconds, a fifth of that later than the one beside it.
			local t = (s.time / 2.6 + i * 0.4) % 1
			local up = if t < 0.42 then 0.34 * math.sin(math.pi * t / 0.42) else 0
			up += s.lift * 0.3 * math.abs(math.sin(s.time * 5 + i * 1.3))
			up += Act.spring(own, i, math.clamp(math.abs(s.jolt.Y) * 0.0022, 0, 0.35), 11 + i, 0.2, s.dt)
			return CFrame.new(V(math.sin(a) * 0.3, 1, -math.cos(a) * 0.3) * up)
		end,
		"splash",
	})
end

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x061048, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x0A2A9A, 0.4),
		deep = Tone.mix(w, OWN, c.hair, 0x0A2284, 0.58),
	}, { tipMuch = 0, thick = 0.5 })
end

-- A wave: a broad band of water, foam on one edge (side: 1 or -1 across it), a light stripe behind the foam.
local function wave(w: any, hair: any, o: any): any
	local c = w.colours
	local head = w.M.head
	local path = {}
	for i, p in o.path do
		path[i] = if typeof(p) == "Vector3" then head + p else Mane.on(w, p[1], p[2], p[3])
	end
	local kit = hair._strands
	hair._strands = function(self, shape, _, options, _, _)
		self.count += 1
		local long, side = shape.long, o.side
		local function half(p: number): number
			return w.Lock.pick(options.wide, math.clamp(p, 0, 1)) / 2
		end
		-- At its root it is hair like all the rest; on its way it turns into water, and only where it breaks it foams.
		local function calm(p: number): number
			local t = 1 - math.clamp((p - (o.from or 0.04)) / (o.over or 0.16), 0, 1)
			return t * t * (3 - 2 * t)
		end
		shape.rules = {
			{
				-- Its hollow side is deep water.
				field = function(_, _, _, _, _, _, _, _, h)
					return if h < 0 then 0.05 else -0.05
				end,
				inside = Tone.mix(w, OWN, c.hair, 0x0A2A9A, 0.36),
			},
			{
				field = function(_, _, _, _, _, _, p, q)
					local v = q * side
					return (v - 0.3 - 0.07 * math.sin(p * 9) - 0.9 * calm(p)) * half(p)
				end,
				inside = c.tip,
			},
			{
				field = function(_, _, _, _, _, _, p, q)
					local v = q * side
					local t = (p - 0.1) / 0.8
					if t <= 0 or t >= 1 then
						return -0.05
					end
					return (0.08 * math.sin(math.pi * t) - math.abs(v + 0.5 + 0.08 * math.sin(p * 8)))
						* half(p)
				end,
				inside = Tone.mix(w, OWN, c.hair, 0x0A2A9A, 0.4),
			},
			{
				-- One thread of light along the middle of the water.
				field = function(_, _, _, _, _, _, p, q)
					local t = (p - 0.16) / 0.66
					if t <= 0 or t >= 1 then
						return -0.05
					end
					return (0.07 * math.sin(math.pi * t) - math.abs(q * side + 0.06 + 0.08 * math.sin(p * 8)))
						* half(p)
				end,
				inside = c.tip,
			},
			{
				field = function(_, _, _, _, _, _, p, q)
					local bump = math.abs(math.sin(p * long * 5.2)) * 0.12
					local v = q * side
					if p > 0.7 then
						v = math.max(v, -q * side + 1.6 * math.max(0, 0.86 - p))
					end
					return if o.foam == false then -0.05 else (v - 0.66 + bump - 0.7 * calm(p)) * half(p)
				end,
				inside = FOAM,
			},
		}
	end
	local paintAll = hair._strands
	hair._strands = function(self, shape, curve, options, a, b)
		paintAll(self, shape, curve, options, a, b)
		-- Its hollow side: deep water with the foam of the edge.
		local h, f, k, qq = shape.h, shape.f, shape.c, shape.q
		for i = 1, #f, 3 do
			if h[f[i]] + h[f[i + 1]] + h[f[i + 2]] < -0.2 then
				local v = (qq[f[i]] + qq[f[i + 1]] + qq[f[i + 2]]) / 3 * o.side
				local inner = if v > 0.5 and o.foam ~= false
					then w.Colour.mix(FOAM, c.tip, 0.3)
					else Tone.mix(w, OWN, c.hair, 0x0A2A9A, 0.3)
				k[i], k[i + 1], k[i + 2] = inner, inner, inner
			end
		end
	end
	local chain = hair:Lock({
		name = o.name or "wave",
		path = path,
		wide = o.wide,
		thick = o.thick or 0.4,
		out = o.out,
		flat = true,
		rings = o.rings or 18,
		bones = o.bones or 0,
		stiff = 0.45,
		damp = 0.4,
		heavy = 0.3,
		chain = o.chain,
		twist = o.twist,
	})
	hair._strands = kit
	if type(chain) == "table" and chain.bones then
		w:Spot("drip", chain, path[#path - 2])
	end
	return chain
end

-- A splash that stands as a crown: a cup whose rim runs out into five drops.
local function splash(w: any, hair: any, at: Vector3, act: any)
	local c = w.colours
	local around, rows = if w.far then 15 else 36, if w.far then 2 else 6
	local shape = w.Shape.new()
	local owner = shape:Part("tube")
	local function peak(t: number): number
		local best = 0
		for i, a in TURNS do
			local d = math.abs((t - a + 180) % 360 - 180) / 36
			if d < 1 then
				best = math.max(best, (0.5 + 0.5 * math.cos(math.pi * d)) ^ 1.25 * HIGH[i])
			end
		end
		return best
	end
	local rings = {}
	local high: { [number]: number } = {}
	for side = 1, 2 do
		for k = 0, rows do
			local v = if side == 1 then k / rows else 1 - k / rows
			local ring = {}
			for i = 0, around - 1 do
				local t = 360 * i / around
				local p = peak(t)
				local a = math.rad(t)
				local r = 0.42
					- 0.1 * math.sin(math.pi * math.min(v * 1.3, 1))
					+ v ^ 2 * (0.12 + 0.42 * p)
					- (if side == 2 then 0.09 else 0)
				local y = v * (0.42 + 0.72 * p) + (if side == 2 and k == 0 then 0.03 else 0)
				local id = shape:Vertex(at.X + math.sin(a) * r, at.Y + y, at.Z - math.cos(a) * r)
				high[id] = v
				ring[i + 1] = id
			end
			table.insert(rings, ring)
		end
	end
	for k = 1, #rings - 1 do
		for i = 1, around do
			local n = i % around + 1
			local a, b, e, f = rings[k][i], rings[k][n], rings[k + 1][i], rings[k + 1][n]
			shape:Triangle(a, f, b, c.hair, -1, owner)
			shape:Triangle(a, e, f, c.hair, -1, owner)
		end
	end
	shape:Touch()
	local function share(x: number, y: number, z: number): number
		local a, b = x - at.X, z - at.Z
		return (y - at.Y) / (0.42 + 0.72 * peak(math.deg(math.atan2(a, -b)) % 360))
	end
	shape.rules = {
		{
			field = function(x, y, z)
				local a, b = x - at.X, z - at.Z
				return (share(x, y, z) - 0.3 - 0.14 * math.sin(math.atan2(a, -b) * 5)) * 0.5
			end,
			inside = c.tip,
		},
		{
			field = function(x, y, z)
				return (share(x, y, z) - 0.8) * 0.5
			end,
			inside = FOAM,
		},
	}
	w:Put(shape, {
		name = "splash",
		finish = hair.finish,
		bind = act.splash,
		home = "neck",
		tones = false,
		thin = if w.far then false else nil,
	})
	for i, t in TURNS do
		local a, p = math.rad(t), HIGH[i]
		local way = V(math.sin(a), 0, -math.cos(a))
		local r = 0.09 + 0.03 * p
		local put =
			Small.on(w, CFrame.new(at + way * (0.5 + 0.46 * p) + V(0, 0.45 + 0.76 * p, 0)), act["drop" .. i])
		put.name, put.finish, put.tones = "foam", "matt", false
		w:Put(Small.ball(w, r, FOAM, { sides = 10, rows = 6 }), put)
		if not w.far then
			local far = Small.on(
				w,
				CFrame.new(at + way * (1.02 + 0.3 * (i % 2)) + V(0, 0.66 + 0.5 * ((i * 0.6) % 1), 0)),
				act["drop" .. (i % 5 + 1)]
			)
			far.name, far.finish, far.line, far.tones = "drop", "matt", 0.02, false
			local size = 0.1 - 0.015 * (i % 3)
			local drop = Small.bead(w, size, if i % 2 == 0 then FOAM else c.tip, { sides = 8, rows = 5 })
			w:Put(drop, far)
		end
	end
end

return {
	id = "wavehair",
	slot = "hair",
	name = "Breaking Wave",
	tier = 4,
	channels = { "hair", "tip" },
	live = require(Live.Sea),
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local act = Act.new(w, { ACTS[1], ACTS[3], ACTS[4], ACTS[5], ACTS[6], ACTS[7] })
		local head = w.M.head
		local cuts, tips = {}, {}
		for i = 0, 7 do
			cuts[i + 1] = { 78 + i * 29.2, -0.66 }
			if i < 7 then
				tips[i + 1] = { 92 + i * 29.2, -0.98 - 0.1 * math.sin(math.pi * (i + 0.5) / 7), 5, 1 }
			end
		end
		Fan.put(w, hair, {
			name = "water",
			part = { 180, 88 },
			crown = true,
			cuts = cuts,
			tips = tips,
			lift = 0.22,
			puff = 0.07,
			step = 0.01,
			rows = 8,
			across = 4,
			lining = true,
			shade = hair.shadeOf,
			dark = 0.28,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			throw = false,
		})
		-- Two waves that roll off her back to her right, one behind the other.
		wave(w, hair, {
			name = "roll",
			side = 1,
			wide = { 0.5, 1.0, 1.24, 1.16, 0.9, 0.56, 0.3, 0.04 },
			path = {
				{ 254, 44, 0.14 },
				{ 224, 30, 0.27 },
				{ 188, 10, 0.34 },
				V(0.56, -0.44, 1.42),
				V(1.06, -1.0, 1.24),
				V(1.46, -1.02, 1.1),
				V(1.56, -0.72, 1.04),
				V(1.34, -0.62, 1.02),
			},
			bones = 2,
		})
		wave(w, hair, {
			name = "roll",
			side = 1,
			wide = { 0.3, 0.6, 0.7, 0.66, 0.52, 0.36, 0.2, 0.04 },
			path = {
				{ 196, -14, 0.1 },
				{ 160, -34, 0.2 },
				V(0.86, -0.98, 0.72),
				V(1.14, -1.42, 0.5),
				V(1.5, -1.62, 0.34),
				V(1.78, -1.4, 0.28),
				V(1.66, -1.14, 0.28),
				V(1.48, -1.26, 0.28),
			},
			bones = 2,
		})
		splash(w, hair, head + SPLASH, act)
		w:Spot("crown", "neck", head + SPLASH + V(0, 0.4, 0))
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local act = Act.new(w, { ACTS[2] })
		local head = w.M.head
		Fan.put(w, hair, {
			name = "fringe",
			cuts = { { -78, 0.08 }, { -46, 0.42 }, { -22, 0.58 }, { 4, 0.6 }, { 30, 0.5 }, { 78, 0.08 } },
			tips = {
				{ -62, -0.32, -4, 1.05 },
				{ -34, 0.16, -5, 1.05 },
				{ -8, 0.28, -4, 1.05 },
				{ 18, 0.24, 5, 1.05 },
				{ 60, -0.32, 4, 1.05 },
			},
			lift = 0.17,
			puff = 0.07,
			step = 0.03,
			hug = 0.4,
			across = 7,
			rows = 6,
			lines = 1,
			shade = hair.shadeOf,
			dark = 0.3,
		})
		-- The great wave: up from behind her right ear, over the forehead, and down in a curl before her left temple.
		wave(w, hair, {
			name = "swell",
			side = 1,
			foam = false,
			from = 0.12,
			over = 0.3,
			wide = { 0.5, 0.94, 1.2, 1.3, 1.24, 1.0, 0.66, 0.1 },
			path = {
				{ 128, 2, 0.12 },
				{ 108, 28, 0.25 },
				{ 80, 54, 0.28 },
				{ 20, 76, 0.27 },
				{ -46, 66, 0.28 },
				{ -72, 44, 0.3 },
				{ -84, 20, 0.28 },
				{ -92, -2, 0.2 },
			},
			rings = 11,
			thick = 0.3,
		})
		wave(w, hair, {
			side = 1,
			wide = { 0.5, 0.76, 0.98, 1.14, 1.2, 1.12, 0.92, 0.76, 0.62, 0.54, 0.4, 0.1 },
			path = {
				{ 112, -10, 0.16 },
				{ 88, 12, 0.31 },
				{ 61, 37, 0.38 },
				{ 28, 57, 0.42 },
				{ -14, 60, 0.46 },
				V(-0.94, 1.2, -0.62),
				V(-1.44, 0.98, -0.74),
				V(-1.72, 0.56, -0.86),
				V(-1.58, 0.14, -0.96),
				V(-1.2, 0.04, -1.02),
				V(-0.98, 0.3, -1.06),
				V(-1.18, 0.5, -1.06),
			},
			rings = 27,
			twist = 74,
			chain = act.with("curl", function(a, b)
				return Act.soft((-0.5 - a) / 0.8) * Act.soft((1.25 - b) / 0.5)
			end),
		})
		for s = -1, 1, 2 do
			lock("side", { 0.05, 0.36, 0.42, 0.36, 0.24, 0 }, {
				{ 60 * s, 46, 0.05 },
				{ 74 * s, 14, 0.18 },
				{ 78 * s, -16, 0.2 },
				head + V(1.14 * s, -0.72, -0.34),
				head + V(1.3 * s, -1.02, -0.34),
				head + V(1.46 * s, -0.94, -0.34),
			}, { bones = 1, hold = 0.5, rings = 13, rise = false, light = Tone.glint(w, OWN) })
			w:Spot("drip", "neck", head + V(1.44 * s, -1, -0.34))
		end
	end,
}

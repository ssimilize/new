--!native
--[[
	Tied by Two Kittens: one enormous satin bow on her back, tied by two kittens with ears like the points of a star. While she
	stands they pull in turn, and the knot gives a little towards whoever pulls. In the flight the big loops are her wings: they beat
	from the knot, the two long ends stream behind her and the kittens hold on with their ears laid back; in a dive the loops
	fold back along her. All places come from the shape sketch (build/tailor/ribbonvow/SKETCH.md).
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Build = script.Parent.Parent.Parent.Build
local Bow = require(Build.Bow)
local Puff = require(Build.Puff)
local Star = require(Build.Star)
local Sweep = require(Build.Sweep)

local V = Vector3.new
local MIRROR = V(-1, 1, 1)

local KNOT, PILLOW = V(0, 2.35, 0.64), V(0.21, 0.18, 0.17)
-- Her right side; the bones lie on the same ways.
local LOOP = { V(0.1, 2.4, 0.64), V(0.55, 2.55, 0.74), V(1.18, 2.9, 0.88), V(2.0, 3.42, 0.95) }
local ELBOW = V(1.05, 2.82, 0.86)
local SMALL = { V(0.1, 2.3, 0.6), V(0.5, 2.16, 0.66), V(0.92, 1.96, 0.72), V(1.4, 1.72, 0.76) }
local TAIL = { V(0.06, 2.26, 0.74), V(0.2, 1.8, 0.97), V(0.36, 1.28, 1.13), V(0.52, 0.72, 1.16) }
local JOINTS = { 0, 0.27, 0.52, 0.77, 1 } -- four bones along an end
local HEAD, BODY = V(0.41, 2.63, 0.99), V(0.37, 2.36, 0.93)
local R = 0.19
-- The kittens are drawn as the sketch has them and then made larger round the place where they hold the knot: small, on a phone, they
-- were two white lumps.
local HOLD, SIZE = V(0.17, 2.62, 0.83), 1.45
local function large(at: Vector3): Vector3
	return HOLD + (at - HOLD) * SIZE
end

return {
	id = "greatbow",
	slot = "wings",
	name = "Tied by Two Kittens",
	set = "ribbonvow",
	tier = 4,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local c, Move, Cut, mix, soft = w.colours, w.Move, w.Cut, w.Colour.mix, w.Bind.soft
		local few = w.far
		local main, done = Lay.night(w, c.main)
		local satin = Bow.satin(w, main)
		local under = Bow.satin(w, Lay.tone(main))

		-- ── Bones ──
		local tail, tailWay = Bow.tail(w, {
			path = TAIL,
			wide = { 0.07, 0.13, 0.165, 0.18, 0.18 },
			across = V(1, 0.12, -0.16),
			notch = 0.24,
			satin = satin,
			band = { 0.6, 0.1 },
			steps = 9,
			wave = 0.035,
			top = 0.2,
		})
		local function on(share: number): Vector3
			local at = share * (#tailWay - 1)
			local i = math.min(math.floor(at) + 1, #tailWay - 1)
			return tailWay[i]:Lerp(tailWay[i + 1], at - i + 1)
		end
		local ends = {}
		for i = 1, 4 do
			ends[i] = on(JOINTS[i])
		end
		local points: { Vector3 }, from = {}, {}
		local number: { [string]: number } = {}
		local function bone(name: string, at: Vector3, above: number)
			table.insert(points, at)
			table.insert(from, above)
			number[name] = #points
		end
		bone("knot", KNOT, 0)
		for side = 1, -1, -2 do
			local m, tag = if side == 1 then V(1, 1, 1) else MIRROR, if side == 1 then "R" else "L"
			bone("loop" .. tag, LOOP[1] * m, 1)
			bone("outer" .. tag, ELBOW * m, #points)
			bone("small" .. tag, SMALL[1] * m, 1)
			for i, at in ends do
				bone("end" .. i .. tag, at * m, if i == 1 then 0 else #points)
			end
			bone("cat" .. tag, V(0.2, 2.42, 0.82) * m, 1)
			bone("ears" .. tag, large(HEAD + V(-0.02, 0.1, 0)) * m, #points)
			bone("wag" .. tag, large(BODY + V(0.06, -0.13, 0.05)) * m, #points - 1)
		end
		table.insert(points, V(0, 4, 0.8))
		local names = {}
		for name, i in number do
			names[i] = {
				string.match(name, "^(%l+)%d*"),
				if string.sub(name, -1) == "L" then -1 else 1,
				tonumber(string.match(name, "%d")),
			}
		end

		local chain = w:Chain({
			name = "bow",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local own, dt, t, flat = s.own, s.dt, s.time, s.flat
				local what, k, n = names[i][1], names[i][2], names[i][3]
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local strong = s.beat / 24 * flat * (1 - dive)
				local still = 1 - flat
				-- Who pulls: 1 her right one, -1 the left one, with a rest between them.
				local pull = math.clamp(math.sin(t * 1.35) * 1.7, -1, 1) * still
				if what == "knot" then
					-- In the flight the bow stands up from her back, so that whoever flies behind her sees all of it.
					local lay = Move.spring(own, "lay", flat * (50 - 38 * dive), 8, 0.55, dt)
					local nod = Move.spring(own, "nod", math.clamp(-s.jolt.Y * 0.05, -7, 9), 13, 0.25, dt)
					local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.05, -10, 10), 7, 0.45, dt)
					return CFrame.new(0, 0, 0.1 * flat) * Move.turn(lay + nod, 4 * pull, lean - 6 * pull)
				elseif what == "loop" then
					local hop = Move.spring(own, i, math.clamp(s.jolt.Y * 0.08, -13, 16), 12, 0.25, dt)
					local fold = Move.spring(own, i + 100, 82 * dive - 5 * s.open * still, 8, 0.6, dt)
					local idle = 1.8 * math.sin(t * 1.35 + 0.6 * k) * still
					local beat = Move.beat(s.phase) * strong
					return Move.turn(
						0,
						-k * (6 * flat + 9 * beat),
						k * (hop + idle - fold + 19 * beat + 5 * flat * (1 - dive))
					)
				elseif what == "outer" then
					local late = Move.beat(s.phase - 0.85) * strong
					local hop = Move.spring(own, i, math.clamp(s.jolt.Y * 0.07, -12, 14), 9, 0.25, dt)
					return Move.turn(
						0,
						-k * (8 * late + 4 * flat),
						k * (hop + 1.6 * math.sin(t * 1.35 - 0.5) * still + 14 * late - 8 * dive)
					)
				elseif what == "small" then
					local late = Move.beat(s.phase - 0.6) * strong
					local hop = Move.spring(own, i, math.clamp(s.jolt.Y * 0.09, -12, 18), 10, 0.25, dt)
					return Move.turn(
						0,
						0,
						k * (hop + 1.5 * math.sin(t * 1.35 + 1) * still - 3 * flat - 12 * late - 24 * dive)
					)
				elseif what == "end" then
					local late = n * 0.75
					local walk = math.clamp(s.speed / 11, 0, 1.2) * still
					local up =
						Move.spring(own, i, walk * 14 + math.clamp(-s.jolt.Y * 0.07, -5, 18), 9 - n, 0.3, dt)
					local wave = math.sin(t * (1.3 + 4.5 * walk + 5.2 * flat) - late + k * 0.5)
						* (1.6 + 1.4 * n)
						* (1 + 0.8 * flat)
					local aside =
						Move.spring(own, i + 100, math.clamp(-s.turn * 0.09, -15, 15), 8 - n, 0.35, dt)
					return Move.turn(
						-up
							+ wave
							- (if n == 1 then 7 * flat * (1 - 0.5 * dive) else 0)
							+ 7 * Move.beat(s.phase - late) * strong,
						0,
						aside + k * (if n == 1 then 9 * flat - 5 * dive else -2 * flat)
					)
				elseif what == "cat" then
					-- It leans far back when it is its turn; holds tight in the flight; bounces when she lands.
					local mine = math.max(0, pull * k)
					local lean = Move.spring(own, i, 21 * mine - 5 * flat, 10, 0.4, dt)
					local hop =
						Move.spring(own, i + 100, math.clamp(-s.jolt.Y * 0.004, -0.02, 0.12), 14, 0.22, dt)
					return CFrame.new(0.05 * k * mine, hop, 0) * Move.turn(-5 * mine, 0, -k * lean)
				elseif what == "ears" then
					local twitch = math.max(0, math.sin(t * 0.9 + k * 1.4) - 0.96) * 25 * math.sin(t * 40)
					local back = Move.spring(own, i, math.clamp(s.speed * 0.8, 0, 32) * flat, 12, 0.4, dt)
					return Move.turn(-back, 0, 6 * twitch * still)
				end
				return Move.turn(
					6 * math.sin(t * 2.2 + k) - 10 * flat,
					0,
					k * (12 * math.sin(t * 2.7 + k * 0.8) + 14 * flat * math.sin(t * 7 + k))
				)
			end,
		})
		local bones = chain.bones
		local function tag(x: number): string
			return if x > 0 then "R" else "L"
		end
		local function stiff(name: string): any
			return function(x: number, _, _, to: { number }): number
				to[1], to[2] = bones[number[name .. tag(x)]], 1
				return 1
			end
		end

		-- ── The loops ──
		local lower = Bow.loop(w, {
			path = SMALL,
			wide = { 0.07, 0.17, 0.27, 0.32, 0.33, 0.27 },
			deep = { 0.06, 0.09, 0.11, 0.11, 0.1, 0.08 },
			satin = under,
			folds = { { 0.45, 0.6, 0.035 }, { -0.3, 0.68, 0.035 } },
			band = { 0.68, 0.075 },
			low = -0.6,
			sides = if few then 7 else 13,
			rings = if few then 4 else 8,
		})
		w:Put(lower, {
			name = "small",
			finish = "satin",
			pair = true,
			far = true,
			thin = if few then false else nil,
			line = if few then 0.02 else 0.034,
			tones = false,
			bind = stiff("small"),
		})
		local loop = Bow.loop(w, {
			path = LOOP,
			wide = { 0.08, 0.2, 0.33, 0.44, 0.5, 0.49, 0.4 },
			deep = { 0.08, 0.12, 0.15, 0.17, 0.17, 0.15, 0.11 },
			satin = satin,
			folds = { { 0.55, 0.62, 0.05 }, { 0.05, 0.8, 0.055 }, { -0.45, 0.6, 0.05 } },
			band = { 0.68, 0.125 },
			lens = { 0.36, 0.93, 0.2, 0.17, 0.2 },
			sides = if few then 10 else 18,
			rings = if few then 6 else 13,
		})
		w:Put(loop, {
			name = "loop",
			finish = "satin",
			pair = true,
			far = true,
			thin = if few then false else nil,
			line = if few then 0.024 else 0.036,
			tones = false,
			bind = function(x: number, y: number, z: number, to: { number }): number
				local a = V(math.abs(x), y, z) - LOOP[1]
				local d = ELBOW - LOOP[1]
				local share = soft(0.62, 1.38, a:Dot(d) / d:Dot(d))
				local name = tag(x)
				to[1], to[2] = bones[number["loop" .. name]], 1 - share
				to[3], to[4] = bones[number["outer" .. name]], share
				return 2
			end,
		})

		-- ── The two long ends ──
		local many = #tailWay
		w:Put(tail, {
			name = "end",
			finish = "satin",
			pair = true,
			far = true,
			thin = if few then false else nil,
			line = if few then 0.016 else 0.034,
			tones = false,
			bind = function(x: number, y: number, z: number, to: { number }): number
				local p = V(math.abs(x), y, z)
				local best, t = math.huge, 0
				for i, at in tailWay do
					local far = (p - at).Magnitude
					if far < best then
						best, t = far, (i - 1) / (many - 1)
					end
				end
				-- (Between two places of the way: by height, it hangs.)
				local i = math.clamp(math.floor(t * (many - 1)) + 1, 1, many - 1)
				local a, b = tailWay[i], tailWay[i + 1]
				t = (i - 1 + math.clamp((a.Y - y) / (a.Y - b.Y), 0, 1)) / (many - 1)
				local n = 1
				while n < 4 and t > JOINTS[n + 1] do
					n += 1
				end
				local name = tag(x)
				local share = if n < 4
					then soft(0.45, 1, (t - JOINTS[n]) / (JOINTS[n + 1] - JOINTS[n]))
					else 0
				to[1], to[2] = bones[number["end" .. n .. name]], 1 - share
				if share == 0 then
					return 1
				end
				to[3], to[4] = bones[number["end" .. n + 1 .. name]], share
				return 2
			end,
		})

		-- ── The knot ──
		w:Put(Bow.knot(w, KNOT, PILLOW, satin, if few then 0.2 else 0.125), {
			name = "knot",
			finish = "satin",
			far = true,
			thin = if few then false else nil,
			line = if few then 0.02 else 0.034,
			tones = false,
			bind = w.Bind.bone(bones[1]),
		})

		-- ── A kitten, her right one; the other is its mirror image ──
		local fur, blush = c.second, mix(c.accent, c.main, 0.18)
		local place = CFrame.new(HEAD) * CFrame.Angles(math.rad(-6), 0, math.rad(13))
		local function small(x: number, y: number, z: number): (number, number, number)
			return HOLD.X + (x - HOLD.X) / SIZE, HOLD.Y + (y - HOLD.Y) / SIZE, HOLD.Z + (z - HOLD.Z) / SIZE
		end
		-- The shape larger, and what is painted on it: a rule is asked where the point was before.
		local function grown(shape: any): any
			local new = Puff.at(shape, CFrame.identity)
			for n = 1, #new.x do
				local p = large(V(new.x[n], new.y[n], new.z[n]))
				new.x[n], new.y[n], new.z[n] = p.X, p.Y, p.Z
			end
			for _, rule in new.rules or {} do
				local field = rule.field
				rule.field = function(x: number, y: number, z: number, ...: any): number
					local a, b, d = small(x, y, z)
					return field(a, b, d, ...) * SIZE
				end
			end
			return new:Touch()
		end
		local function cat(shape: any, name: string, bind: string, more: any?)
			local o: any = {
				name = name,
				pair = true,
				bind = stiff(bind),
				far = true,
				line = if few then 0.016 else 0.028,
				thin = if few then false else nil,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						x, y = small(math.abs(x), y, z)
						return (if y > HEAD.Y - 0.18 then HEAD.Y - 0.115 - y - 0.12 * (x - 0.4) else 2.27 - y)
							* SIZE
					end,
				},
			}
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(grown(shape), o)
		end
		if not few then
			local belly = w.Loft.make({
				{ -0.17, 0.05 },
				{ -0.13, 0.12 },
				{ -0.03, 0.145, 0.13 },
				{ 0.08, 0.115 },
				{ 0.15, 0.07 },
			}, { sides = 9, crisp = 90, colour = fur })
			cat(Puff.at(belly, CFrame.new(BODY)), "cat", "cat")
			-- Both paws on the ribbon, two small feet against it.
			for _, one in
				{
					{ V(0.38, 2.47, 1.02), V(0.27, 2.44, 0.99), V(0.17, 2.46, 0.85) },
					{ V(0.33, 2.41, 0.9), V(0.25, 2.33, 0.9), V(0.16, 2.33, 0.84) },
					{ V(0.38, 2.26, 1.0), V(0.29, 2.2, 1.0), V(0.2, 2.24, 0.88) },
				}
			do
				cat(
					Sweep.make({
						path = one,
						wide = { 0.04, 0.045, 0.056 },
						sides = 5,
						rings = 4,
						ends = { 0, 1 },
						colour = fur,
					}),
					"paw",
					"cat",
					{ tones = false, line = 0.024 }
				)
			end
			local wag = {
				BODY + V(0.09, -0.1, 0.05),
				BODY + V(0.23, -0.14, 0.1),
				BODY + V(0.3, -0.02, 0.13),
			}
			cat(
				Sweep.make({
					path = wag,
					wide = { 0.036, 0.034, 0.028 },
					sides = 6,
					rings = 5,
					ends = { 0, 0 },
					colour = fur,
				}),
				"tail",
				"wag",
				{ tones = false, line = 0.024 }
			)
		end
		-- The star at the end of its tail.
		cat(
			Puff.at(
				Star.make(w, { r = if few then 0.13 else 0.11, deep = 0.08, gold = c.metal }),
				CFrame.new(BODY + V(0.31, 0.05, 0.14)) * CFrame.Angles(0, math.pi, math.rad(-12))
			),
			"star",
			"wag",
			{ finish = "gold", tones = false }
		)

		local head = w.Loft.make({
			{ -0.88 * R, 0.4 * R, 0.4 * R },
			{ -0.66 * R, 0.86 * R, 0.76 * R },
			{ -0.18 * R, 1.13 * R, 0.96 * R },
			{ 0.3 * R, 1.06 * R, 0.94 * R },
			{ 0.68 * R, 0.76 * R, 0.7 * R },
			{ 0.9 * R, 0.32 * R, 0.32 * R },
		}, { sides = if few then 7 else 11, crisp = 95, colour = fur })
		if not few then
			-- Closed and happy, a small mouth, warm cheeks.
			local cheeks, lines = {}, {}
			for side = -1, 1, 2 do
				table.insert(lines, Lay.arc(side * 0.09, -0.012, 0.082, -0.05, 0.0135))
				table.insert(lines, Lay.arc(side * 0.021, -0.062, 0.042, 0.022, 0.0095))
				table.insert(
					cheeks,
					{ { V(side * 0.142, -0.066, 0), V(side * 0.162, -0.064, 0) }, { 0.026, 0.026 }, true }
				)
			end
			local warm, face = Cut.strokes(cheeks), Cut.strokes(lines)
			Cut.split(head, function(x, y, z)
				return if z > 0 then warm(x, y, 0) else -0.3
			end, blush)
			Cut.split(head, function(x, y, z)
				return if z > 0 then face(x, y, 0) else -0.3
			end, if w.Colour.bright(fur) < 0.3 then mix(fur, 0xFFFFFF, 0.75) else w.ink) -- (black kittens)
		end
		cat(Puff.at(head, place), "head", "cat")
		for side = -1, 1, 2 do
			-- Each ear is one point of a star.
			local ear = Sweep.make({
				path = { V(side * 0.095, 0.08, 0), V(side * 0.135, 0.2, 0), V(side * 0.18, 0.325, 0) },
				wide = { 0.095, 0.066, 0.008 },
				deep = { 0.05, 0.038, 0.008 },
				sides = if few then 4 else 6,
				rings = if few then 2 else 4,
				ends = { 0, 0 },
				colour = fur,
			})
			if not few then
				local inner = Cut.strokes({
					{ { V(side * 0.122, 0.16, 0), V(side * 0.158, 0.262, 0) }, { 0.036, 0.006 }, true },
				})
				Cut.split(ear, function(x, y, z)
					return if z > 0 then inner(x, y, 0) else -0.3
				end, blush)
			end
			cat(Puff.at(ear, place), "ear", "ears", { tones = false, line = if few then 0.014 else 0.026 })
		end
		done()
	end,
}

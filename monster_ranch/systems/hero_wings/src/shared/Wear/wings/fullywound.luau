--!native
--[[
	Fully Wound: a golden key as wide as she is stands out of her back, and on each side it drives a wing of three brass wheels.
	The key clicks on, a step and a rest; every wheel turns against its neighbour, as fast as its teeth say (Build/Gear). In the
	flight the wings unfold, the key whirls, faster with every stroke; in the dive the wheels swing back along her.
]]
local Build = script.Parent.Parent.Parent.Build
local Gear = require(Build.Gear)

local V = Vector3.new
local rad, floor, clamp = math.rad, math.floor, math.clamp

local HEART = V(0, 2.72, 0.76) -- the wheel on the shaft of the key, all others mesh with it one after the other
local DRIVE = 8
-- From her back outwards: teeth, and where it lies seen from the wheel before it: standing, + flying, + diving.
local WHEELS = {
	{ 9, -36, 30, -44 },
	{ 12, 33, -6, -88 },
	{ 7, 0, 24, -102 },
}
local STEP, REST = 30, 1.5 -- degrees a click, seconds between two

-- Middles (from the heart, in the plane of the wing) and turns of the three wheels of one side.
local function train(key: number, side: number, ways: { number }): ({ Vector3 }, { number })
	local at, turn, teeth = Vector3.zero, key, DRIVE
	local places, turns = {}, {}
	for n, wheel in WHEELS do
		local way = if side > 0 then ways[n] else 180 - ways[n]
		at += V(math.cos(rad(way)), math.sin(rad(way)), 0) * (Gear.pitch(teeth) + Gear.pitch(wheel[1]))
		turn = Gear.mesh(teeth, turn, way, wheel[1])
		teeth = wheel[1]
		places[n], turns[n] = at, turn
	end
	return places, turns
end

return {
	id = "fullywound",
	slot = "wings",
	name = "Fully Wound",
	set = "windup",
	tier = 4,
	channels = { "metal", "glow", "second" },
	make = function(w)
		local c, Move, Field, mix = w.colours, w.Move, w.Field, w.Colour.mix
		local gold = mix(c.metal, c.glow, 0.5)
		local brass = Gear.brass(w, gold)
		local few = w.far

		local still = {}
		for n, wheel in WHEELS do
			still[n] = wheel[2]
		end
		local places, turns = train(0, 1, still)
		local left, leftTurns = train(0, -1, still)
		local points = { HEART }
		for n = 1, 3 do
			points[n + 1], points[n + 4] = HEART + places[n], HEART + left[n]
		end
		points[8] = HEART + V(0, 0, 1)

		local function feel(own: any, s: any)
			local dt, flat = s.dt, s.flat
			local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
			local stroke = Move.beat(s.phase) * s.beat / 24 * flat * (1 - dive)
			-- The key: clicks while she stands, runs while she flies.
			local clicks = floor((s.time + 0.4) / REST)
			own.goal = (own.goal or clicks * STEP)
				+ (if own.clicks and flat < 0.5 then (clicks - own.clicks) * STEP else 0)
				+ flat * (300 + 260 * math.max(0, stroke) + 420 * dive) * dt
			own.clicks = clicks
			own.key = Move.spring(own, "turn", own.goal, 26, 0.3, dt)
			local fly = Move.spring(own, "fly", flat, 9, 0.5, dt)
			local shut = Move.spring(own, "shut", dive, 8, 0.7, dt)
			own.wings = {}
			for side = 1, -1, -2 do
				local drop = Move.spring(own, "drop" .. side, clamp(s.jolt.Y * 0.05, -9, 9), 12, 0.35, dt)
				local lean = Move.spring(own, "lean" .. side, clamp(s.turn * 0.06 * side, -9, 9), 9, 0.6, dt)
				local ways = {}
				for n, wheel in WHEELS do
					local late = Move.beat(s.phase - 0.5 * n) * s.beat / 24 * flat * (1 - dive)
					ways[n] = wheel[2]
						+ wheel[3] * fly
						+ wheel[4] * shut
						+ (n - 1) * (5 * late - 0.5 * drop + 2 * s.open * (1 - flat))
						+ lean * 0.4
				end
				local fold = fly * 7 + shut * 12 - 15 * stroke
				local plane = CFrame.Angles(0, rad(-side * fold), 0)
				local now, spin = train(own.key, side, ways)
				own.wings[side] = { plane, now, spin }
			end
		end
		local chain = w:Chain({
			name = "clockwork",
			kind = "own",
			above = "waist",
			points = points,
			from = { 0, 0, 0, 0, 0, 0, 0 },
			move = function(i: number, s: any): CFrame
				local own = s.own
				if i == 1 then
					feel(own, s)
					return CFrame.Angles(0, 0, rad(own.key))
				end
				local side, n = if i > 4 then -1 else 1, (i - 2) % 3 + 1
				local wing = own.wings[side]
				local was = if side > 0 then turns[n] else leftTurns[n]
				return CFrame.new(HEART + wing[1] * wing[2][n] - points[i])
					* wing[1]
					* CFrame.Angles(0, 0, rad(wing[3][n] - was))
			end,
		})
		local function on(n: number): any
			return function(x, _, _, out)
				out[1], out[2] = chain.bones[if n == 0 then 1 elseif x > 0 then n + 1 else n + 4], 1
				return 1
			end
		end
		local LINE = 0.034

		-- ── The wheels ──
		for n, wheel in WHEELS do
			local shape = Gear.make(w, {
				teeth = wheel[1],
				at = points[n + 1],
				turn = turns[n],
				hub = ({ 0.8, 1, 0.68 })[n],
				sides = if few then nil else ({ 16, 20, 12 })[n],
				colours = brass,
			})
			w:Put(shape, {
				name = "wheel",
				pair = true,
				bind = on(n),
				tones = false,
				line = LINE,
				far = true,
				thin = if few then false else 0.5,
			})
		end

		-- ── The key: its shaft with the driving wheel, and the bow, two rings bent back like the wings of a nut ──
		local drive = Gear.make(w, {
			teeth = DRIVE,
			at = HEART,
			hub = 0,
			sides = if few then 6 else 12,
			colours = brass,
		})
		w:Put(drive, {
			name = "drive",
			bind = on(0),
			tones = false,
			line = LINE,
			far = true,
			thin = if few then false else 0.5,
		})
		local END = 1.5
		local shaft = w.Loft.make(
			if few
				then { { 0.42, 0.14 }, { END, 0.13 } }
				else {
					{ 0.42, 0.19 },
					{ 0.56, 0.19 },
					{ 0.585, 0.125 },
					{ 0.93, 0.125 },
					{ 0.93, 0.165 },
					{ 1.02, 0.165 },
					{ 1.02, 0.115 },
					{ END, 0.115 },
				},
			{
				sides = if few then 5 else 10,
				bottom = false,
				top = false,
				crisp = 40,
				colour = {
					brass.face,
					brass.light,
					brass.side,
					brass.light,
					brass.face,
					brass.light,
					brass.face,
				},
			}
		)
		local along = CFrame.new(HEART.X, HEART.Y, 0) * CFrame.Angles(rad(90), 0, 0)
		w:Put(w.Shape.new():Add(shaft, along), {
			name = "shaft",
			bind = on(0),
			tones = false,
			line = LINE,
			far = true,
			thin = false,
		})

		local FAR, BIG, HOLE, HALF = 0.485, 0.41, 0.19, 0.085
		local function bow(x: number, y: number): number
			local u, v = math.abs(x), y - HEART.Y
			local ring = math.sqrt((u - FAR) ^ 2 + v * v)
			local hub = math.max(u - 0.2, math.abs(v) - 0.215)
			return Field.smax(Field.smin(ring - BIG, hub, 0.1), HOLE - ring, 0)
		end
		local function bent(x: number, z: number): number
			return z - END - 0.4 * (math.sqrt(x * x + 0.03) - 0.173)
		end
		local form = function(x: number, y: number, z: number): number
			return Field.smax(bow(x, y), math.abs(bent(x, z)) - HALF, 0.05)
		end
		local y = HEART.Y
		local key: any
		if few then
			-- From afar: two rings and a bar.
			key = w.Shape.new()
			for side = 1, -1, -2 do
				local ring = w.Loft.hoop(
					(BIG + HOLE + 0.05) / 2,
					BIG - HOLE - 0.05,
					HALF * 2,
					{ sides = 9, colour = brass.face }
				)
				key:Add(
					ring,
					CFrame.new(side * FAR, y, END + 0.13)
						* CFrame.Angles(0, -side * 0.35, 0)
						* CFrame.Angles(rad(90), 0, 0)
				)
			end
			key:Add(w.Shape.box(V(0.6, 0.4, HALF * 2)):Paint(brass.face), CFrame.new(0, y, END + 0.02))
		else
			key = w.Skin.over(
				form,
				{ -1.02, y - 0.5, END - 0.12, 1.02, y + 0.5, END + 0.5 },
				0.105,
				{ colour = brass.face }
			)
			w.Cut.split(key, function(x, _, z)
				return HALF - 0.05 - math.abs(bent(x, z))
			end, brass.side)
			w.Cut.split(key, function(x, v, z)
				return math.min(bow(x, v) + 0.045, math.abs(bent(x, z)) - HALF + 0.05)
			end, brass.light)
		end
		w:Put(key, {
			name = "key",
			bind = on(0),
			tones = false,
			line = LINE,
			far = true,
			thin = if few then false else 1.2,
		})

		if not few then
			-- The screw that holds it.
			local screw = w.Loft.make({ { 0, 0.115 }, { 0.03, 0.105 }, { 0.055, 0 } }, {
				sides = 12,
				bottom = false,
				top = false,
				crisp = 100,
				colour = mix(gold, c.second, 0.6),
			})
			local head =
				w.Shape.new():Add(screw, CFrame.new(0, y, END + HALF - 0.004) * CFrame.Angles(rad(90), 0, 0))
			w.Cut.split(head, function(x, v, _)
				local far = math.sqrt(x * x + (v - y) ^ 2)
				return math.max(far - 0.088, 0.011 - math.abs(math.abs(x) - math.abs(v - y)) * 0.7)
			end, w.ink)
			w:Put(head, {
				name = "screw",
				bind = on(0),
				tones = false,
				line = false,
				thin = false,
			})
		end
	end,
}

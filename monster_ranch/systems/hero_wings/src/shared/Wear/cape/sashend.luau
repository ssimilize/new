--!native
--[[
	Long Farewell: the wide pale sash that ties the coat and holds the sheath, with a flat knot at her left behind. Its two long ends
	blow to her left while she stands, stream behind her when she runs, and in the flight they trail straight after her.
	Measures: build/tailor/moonpatrol/SKETCH.md; the coat it lies on: Build/Haori.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Build = script.Parent.Parent.Parent.Build
local Haori = require(Build.Haori)
local Leaf = require(Build.Leaf)
local Near = require(Build.Near)
local Tint = require(Build.Tint)

local V = Vector3.new

local LOW, HIGH = 1.47, 1.65
local KNOT = V(-0.43, 1.545, 0.68)
local WIDE = 0.27
local ENDS = {
	{
		V(-0.45, 1.52, 0.71),
		V(-0.62, 1.32, 0.87),
		V(-0.9, 1.1, 0.97),
		V(-1.27, 0.95, 1.0),
		V(-1.7, 0.9, 0.96),
		V(-2.12, 0.99, 0.9),
	},
	{
		V(-0.42, 1.5, 0.73),
		V(-0.5, 1.23, 0.9),
		V(-0.66, 0.94, 1.02),
		V(-0.93, 0.7, 1.06),
		V(-1.26, 0.55, 1.03),
		V(-1.62, 0.52, 0.97),
	},
}

return {
	id = "sashend",
	slot = "cape",
	name = "Long Farewell",
	set = "moonpatrol",
	tier = 3,
	channels = { "accent", "main" },
	make = function(w)
		local c, Move, mix, Cut, Loft = w.colours, w.Move, w.Colour.mix, w.Cut, w.Loft
		local abs, max, min = math.abs, math.max, math.min
		Tint.paint(w)
		local few = w.far
		local yellow = mix(c.accent, 0xFFFFFF, 0.12)
		local deep = Lay.tone(yellow)
		local print = Tint.seen(c.main, yellow, 0.3)
		local hang = Haori.hang(w)

		-- ── The band: from one edge of the coat around her back to the other ──
		local rows = {}
		for i, one in
			{
				{ LOW - 0.005, 0.0 },
				{ LOW, 0.034 },
				{ (LOW + HIGH) / 2, 0.046 },
				{ HIGH, 0.034 },
				{ HIGH + 0.005, 0.0 },
			}
		do
			local y = one[1]
			local n = 2
			while Haori.ROWS[n][1] > y do
				n += 1
			end
			local p, q = Haori.ROWS[n - 1], Haori.ROWS[n]
			local t = (p[1] - y) / (p[1] - q[1])
			local row = { y }
			for k = 2, 4 do
				row[k] = p[k] + (q[k] - p[k]) * t + one[2]
			end
			rows[i] = row
		end
		local from = math.deg(math.asin((Haori.half(1.56) + 0.11) / rows[3][2])) + 1
		local band = Loft.make(rows, {
			sides = if few then 12 else 24,
			from = from,
			to = 360 - from,
			bottom = false,
			top = false,
			crisp = 60,
			colour = yellow,
		})
		if not few then
			-- Two folds run along it, drawn together at the knot, and its ends are inked.
			Cut.split(band, function(x, y, z)
				local a = math.atan2(x, z)
				local near = math.clamp(abs(a + 0.58) / 0.8, 0, 1)
				local middle = (LOW + HIGH) / 2
				local one = 0.0065 * math.min(1, near * 3)
					- abs(y - middle - (0.038 + 0.008 * math.sin(a * 3)) * near)
				local two = 0.0055
					- abs(y - middle + (0.045 - 0.01 * math.sin(a * 2.3 + 1)) * near)
					- max(0, 0.02 * math.sin(a * 2))
				return max(one, two, if z < 0 then abs(x) * -1 + Haori.half(1.56) + 0.128 else -0.3)
			end, mix(deep, w.ink, 0.55))
		end
		w:Put(band, {
			name = "sash",
			bind = hang,
			home = "waist",
			far = true,
			line = 0.034,
			thin = if few then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(LOW + 0.05 + 0.012 * math.sin(x * 8) - y, -x - 0.6)
				end,
			},
		})

		-- ── The two ends ──
		for which, path in ENDS do
			-- How far each piece turns so that all of them lie straight behind her in the flight.
			local fit, before = {}, 0
			for i = 1, 5 do
				local way = path[i + 1] - path[i]
				local now = math.deg(math.atan2(-way.X, -way.Y))
				local goal = if which == 1 then 13 else 5
				fit[i] = (now - goal) - before
				before = now - goal
			end
			local chain = w:Chain({
				name = "sashend",
				kind = "own",
				above = "root",
				points = path,
				move = function(i: number, s: any): CFrame
					local own, dt, t, flat = s.own, s.dt, s.time + which * 1.9, s.flat
					local late = i * 0.75
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local run =
						Move.spring(own, "run", math.clamp(s.speed / 15, 0, 1) * (1 - flat), 5, 0.6, dt)
					local lie = Move.spring(own, "lie", flat, 6, 0.55, dt)
					local rudder = Move.spring(own, i, math.clamp(-s.turn * 0.1, -15, 15), 9 - i, 0.32, dt)
					local drop =
						Move.spring(own, i + 10, math.clamp(-s.jolt.Y * 0.07, -12, 16), 10 - i, 0.25, dt)
					-- A wave runs through them: slow and small at rest, quick in the wind.
					local wave =
						math.sin(t * (1.3 + 4 * run + (4 + 4 * dive) * lie) - late * (1 + 0.35 * lie))
					local much = (2.2 + 1.1 * i) * (1 + 0.5 * run + 0.35 * lie)
					local roll = 0.6 * wave * much * (1 - 0.5 * lie) + fit[i] * lie + rudder
					local pitch = (wave * much - drop) * (0.35 + 0.65 * max(lie, run))
						- (if i == 1 then 9 * lie else -2.5 * lie)
						+ 5 * Move.beat(s.phase - late) * s.beat / 24 * lie * (1 - dive)
					return Move.turn(pitch, (if i == 1 then 66 else 3) * run, roll)
				end,
			})
			local line = w.Lock.soft(path, 6)
			local mid = Leaf.edge(path, 6)
			local size = 0
			for n = 2, #line do
				size += (line[n] - line[n - 1]).Magnitude
			end
			local function across(u: number): (Vector3, Vector3)
				local way = (mid(min(u + 0.03, 1)) - mid(max(u - 0.03, 0))).Unit
				-- Its face looks back, a little more to the sky near the end.
				local face = V(0.05, 0.12 + 0.2 * u, 1).Unit
				return way:Cross(face).Unit, way
			end
			local slant = if which == 1 then 0.11 else -0.1
			local cells = {}
			for i = 0, if few then 5 else 13 do
				cells[i + 1] = i / (if few then 5 else 13)
			end
			local strip = Leaf.make({
				at = function(u, v)
					local side, way = across(u)
					local gather = 0.42 + 0.58 * w.Bind.soft(0, 0.24, u)
					return mid(u)
						+ side * ((v - 0.5) * WIDE * gather)
						+ way * (slant * (v - 0.5) * u ^ 6)
						+ V(0, 0, 0.012 * math.cos(v * 9 + u * 5))
				end,
				cells = { cells, if few then 1 else 2 },
				thick = 0.02,
				crisp = 80,
				colour = yellow,
			})
			local near = Near.line(path, 24, Vector3.zAxis)
			if not few then
				-- One fold line from the knot, a border before the fringe, and one rabbit.
				Cut.split(strip, function(x, y, z)
					local _, t, d = near(x, y, z)
					return 0.0075 * math.clamp((0.62 - t) * 6, 0, 1) - abs(d + 0.025 - 0.05 * t)
				end, mix(deep, w.ink, 0.55))
			end
			Cut.split(strip, function(x, y, z)
				local _, t, d = near(x, y, z)
				return 0.014 - abs((1 - t) * size - 0.085 + slant * d / WIDE)
			end, print)
			local rabbit = Haori.rabbit("sit")
			Cut.split(strip, function(x, y, z)
				local _, t, d = near(x, y, z)
				local p, q = d / 0.2, ((1 - t) * size - 0.13) / 0.2
				return rabbit(p, q) * 0.2 -- (upright when the ends hang or trail)
			end, print)
			local bind = w.Bind.chain(chain, 0.08)
			w:Put(strip, {
				name = "end",
				bind = bind,
				home = "waist",
				far = true,
				line = 0.03,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local _, t, d = near(x, y, z)
						return max(-d - 0.07 - 0.03 * math.sin(t * 13 + which), 0.16 - t * size)
					end,
				},
			})
			if not few then
				-- Three fringes.
				local side, way = across(1)
				for n = -1, 1 do
					local root = mid(1) + side * (n * WIDE * 0.36) + way * (slant * n * 0.36)
					local tuft = Loft.make({
						{ -0.01, 0.024, 0.011, 0.011 },
						{ 0.05, 0.033, 0.013, 0.013 },
						{ 0.12, 0.02, 0.01, 0.01 },
					}, { sides = 5, bottom = false, crisp = 100, colour = yellow })
					w:Put(w.Shape.new():Add(tuft, CFrame.fromMatrix(root, side, way, side:Cross(way))), {
						name = "fringe",
						bind = w.Bind.bone(chain.bones[5]),
						home = "waist",
						line = 0.026,
						thin = false,
						tones = false,
					})
				end
			end
		end

		-- ── The knot: a flat one with a short loop above it ──
		local place = CFrame.new(KNOT) * CFrame.Angles(0, math.rad(-28), math.rad(18))
		local lump = w.Shape.new():Add(
			w.Skin.over(
				w.Field.join(
					0.03,
					w.Field.egg(0, 0, 0.02, 0.115, 0.125, 0.085),
					w.Field.egg(-0.14, 0.07, 0, 0.13, 0.085, 0.05),
					w.Field.egg(0.13, 0.05, 0, 0.12, 0.08, 0.05)
				),
				{ -0.32, -0.16, -0.1, 0.32, 0.2, 0.13 },
				if few then 0.15 else 0.085,
				{ colour = yellow }
			),
			place
		)
		local back = place:Inverse()
		if not few then
			local crease = Cut.strokes({
				{
					{ V(-0.105, 0.13, 0), V(-0.085, 0.02, 0), V(-0.1, -0.09, 0) },
					{ 0.009, 0.013, 0.006 },
					true,
				},
				{ { V(0.1, 0.13, 0), V(0.085, 0.02, 0), V(0.095, -0.09, 0) }, { 0.009, 0.013, 0.006 }, true },
				{
					{ V(-0.03, 0.09, 0), V(-0.015, 0.0, 0), V(-0.04, -0.07, 0) },
					{ 0.002, 0.007, 0.002 },
					true,
				},
				{ { V(-0.12, 0.05, 0), V(-0.2, 0.075, 0) }, { 0.008, 0.002 }, true },
				{ { V(0.12, 0.04, 0), V(0.19, 0.05, 0) }, { 0.008, 0.002 }, true },
			})
			Cut.split(lump, function(x, y, z)
				local p = back * V(x, y, z)
				return if p.Z < -0.01 then -0.3 else crease(p.X, p.Y, 0)
			end, w.ink)
		end
		w:Put(lump, {
			name = "knot",
			bind = function(_: number, _: number, _: number, out: { number }): number
				return hang(KNOT.X, KNOT.Y, KNOT.Z, out)
			end,
			home = "waist",
			far = true,
			line = 0.032,
			thin = if few then false else 0.6,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local p = back * V(x, y, z)
					return max(-0.05 - p.Y, -p.X - 0.2)
				end,
			},
		})
	end,
}

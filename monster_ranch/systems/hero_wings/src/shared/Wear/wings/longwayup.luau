--!native
--[[
	Long Way Up: what one needs to wash a giant: half a ladder and a scrubbing brush as long as she is, on one brass hinge at her back.
	Standing, the ladder leans away over her right shoulder and the brush lies slanting across her back like a sword, its head with the
	foam above her left shoulder. In the flight both swing out and beat as if they were a pair of wings: the ladder clacks open and the
	cloth between its outer rungs snaps tight, the brush scrubs the air, its bristles bend. A wet cloth dries on the ladder, bubbles
	leave the foam. Places come from the shape sketch of the set (design/hero/anime/pawcorps.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)
local Wear = game:GetService("ReplicatedStorage").Systems.HeroWear.Build
local Egg = require(Wear.Egg)
local Lay = require(Wear.Lay)
local Stud = require(Wear.Stud)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)

local V = Vector3.new
local abs, max, min, sin, cos, rad, clamp =
	math.abs, math.max, math.min, math.sin, math.cos, math.rad, math.clamp

-- Her right half lies in a plane of its own: X from the hinge to its tip, Y across to the upper rail, Z out to whoever is behind.
local HINGE = V(0, 2.2, 0.79)
local ALONG = V(2.125, 1.275, 0.36).Unit
local UP = (V(-0.15, 0.85, 0) - ALONG * ALONG:Dot(V(-0.15, 0.85, 0))).Unit
local OUT = ALONG:Cross(UP)
local PLACE = CFrame.fromMatrix(HINGE + V(0.12, 0.07, 0.02), ALONG, UP, OUT)
local BACK = PLACE:Inverse()
local RUNGS = { 0.24, 0.79, 1.35, 1.92, 2.48 }
local JOINT, LONG = 3, 2.62
-- The brush, on her left, lies outside of the ladder: X from the hinge to the bristles, Z out to whoever is behind.
local M = V(-1, 1, 1)
local BRUSH = CFrame.fromMatrix(HINGE + V(0, 0, 0.17), ALONG * M, UP * -M, OUT * M)
local TAIL, BLOCK, HAIR, END = -0.62, 1.84, 1.96, 2.5
local WIDE, DEEP = 0.082, 0.07 -- half of a rail
local function half(x: number): number
	return 0.15 + 0.115 * x
end
local function on(x: number, y: number, z: number?): Vector3
	return PLACE * V(x, y, z or 0)
end
local function flat(x: number, y: number, z: number): Vector3
	return BACK * V(abs(x), y, z)
end

return {
	id = "longwayup",
	slot = "wings",
	name = "Long Way Up",
	set = "pawcorps",
	tier = 4,
	channels = { "second", "metal", "main", "accent", "glow" },
	make = function(w)
		local c, Cut, Move, mix, few = w.colours, w.Cut, w.Move, w.Shape.Colour.mix, w.far
		local canvas = mix(c.second, 0xFFFFFF, 0.12)
		local wood = mix(c.metal, 0xF2C894, 0.6)
		local grain = mix(wood, 0x7A4420, 0.42)
		local brass = c.metal
		local twine = Tint.seen(mix(mix(c.metal, 0x8A4A2A, 0.7), c.accent, 0.12), canvas, 0.3)
		local patch = Tint.seen(c.main, canvas, 0.2)
		local red = Tint.seen(c.accent, canvas, 0.22)
		local foam = mix(c.glow, 0xFFFFFF, 0.6)
		local rubber = mix(c.main, w.ink, 0.45)

		-- ── Bones: 1 the ladder or the brush, 2 its outer part or the bristles, 3 to 6 the fields of cloth, 7 and 8 what hangs below ──
		local HANG = on(1.1, -half(1.1) - WIDE - 0.02, 0)
		local chains = {}
		for side = 1, -1, -2 do
			local function own(p: Vector3): Vector3
				return p * V(side, 1, 1)
			end
			local points = { HINGE, own(on(if side > 0 then RUNGS[JOINT] else HAIR, 0)) }
			for i = 1, if side > 0 then 4 else 0 do
				points[i + 2] = own(on((RUNGS[i] + RUNGS[i + 1]) / 2, 0))
			end
			if side > 0 then
				points[7], points[8], points[9] = HANG, HANG - V(0, 0.28, 0), HANG - V(0, 0.6, 0)
			else
				points[3] = own(on(END, 0))
			end
			local out = own(OUT)
			local hinge = V(UP.X, UP.Y * side, UP.Z * side) -- (an axis in the mirror)
			chains[side] = w:Chain({
				name = "ladder",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = if side > 0 then { 0, 1, 1, 1, 2, 2, 1, 7 } else { 0, 1 },
				move = function(i: number, s: any): CFrame
					local mine, dt, k, t = s.own, s.dt, s.side, s.time
					local dive = clamp((s.sweep - 26) / 16, 0, 1) * s.flat
					local strong = s.beat / 24 * s.flat * (1 - dive)
					if i == 1 then
						-- (Running she holds her arms half open: that is no reason to unfold.)
						local wide = clamp(s.open * 2.5 - 1.5, 0, 1)
						local open = Move.spring(mine, "open", max(s.flat, wide), 11, 0.3, dt)
						local down = Move.spring(mine, "down", dive, 10, 0.5, dt)
						mine.wide, mine.dive = open, down
						local rattle =
							Move.spring(mine, "rattle", clamp(s.jolt.Y * 0.05, -9, 9), 27, 0.12, dt)
						local lean = Move.spring(mine, "lean", clamp(s.turn * 0.06 * k, -10, 10), 8, 0.5, dt)
						local stroke = Move.beat(s.phase) * strong
						local rest = clamp(1 - open, 0, 1)
						local tilt = 13 * rest
							+ 52 * (if s.flat > 0.02 then open * s.flat else 0) * (1 - down)
						-- In a dive both halves are blown back and lie along her back, their tips at her heels.
						-- (The brush stands steeper than the ladder; in the flight it scrubs, and below it one sees the paw on her cape.)
						local roll = (
							if k > 0 then 9 else 17 * rest + 14 * s.flat + 7 * sin(s.phase + 1.2) * strong
						)
								* (1 - down)
							- 92 * down
							+ rattle
							+ lean * (1 - down)
							+ 19 * stroke
							+ 0.9 * sin(t * 1.3) * rest
						return Move.turn(tilt, 0, 0)
							* Move.turn(
								0,
								k * (s.flat * (8 - 8 * down) - 13 * (0.5 - 0.5 * stroke) * abs(strong)),
								k * roll
							)
					end
					local open, down = mine.wide or 0, mine.dive or 0
					if i == 2 then
						-- It clacks home a moment after the first half, and a little too far.
						local goal = if open > 0.75 then 0 else 1
						local fold = Move.spring(mine, "fold", goal, 17, 0.24, dt)
						local late = Move.beat(s.phase - 0.75) * strong
						if k < 0 then
							-- Bristles: they bend after the stroke.
							local bend = Move.spring(
								mine,
								"bend",
								15 * late + 0.5 * (mine.rattle and mine.rattle[1] or 0),
								15,
								0.25,
								dt
							)
							return CFrame.fromAxisAngle(hinge, rad(-bend))
								* Move.turn(0, 0, -6 * sin(s.phase) * strong)
						end
						return CFrame.fromAxisAngle(
							hinge,
							rad(-(17 * fold * (1 - down) + 9 * late - 3 * down))
						) * Move.turn(0, 0, k * 5 * late)
					elseif i <= 6 then
						local n = i - 2
						-- Slack while it opens, then tight; in the glide it swells, on the way up it falls in.
						local tight = open * clamp(1.6 - abs((mine.fold and mine.fold[1] or 0)) * 1.6, 0, 1)
						local goal = 0.05 * (1 - tight)
							+ s.flat * (0.035 + 0.055 * n / 4) * (1 - 0.8 * down)
							+ clamp(s.air.Z * 0.004, -0.03, 0.06)
						local full = Move.spring(mine, "full" .. n, goal, 15, 0.22, dt)
						local late = Move.beat(s.phase - 0.8 - 0.25 * n) * strong
						local shiver = sin(t * 21 - n * 1.3) * (0.006 * s.flat + 0.012 * down)
						local calm = 0.014 * sin(t * 1.2 - n * 0.8) * (1 - s.flat)
						return CFrame.new(out * (full - 0.075 * late + shiver + calm))
					elseif i == 7 then
						return Move.level(s, mine, 7, 0.2, 38)
					end
					local swing = Move.spring(mine, "swing", clamp(s.jolt.Z * 0.12, -18, 18), 9, 0.2, dt)
					return Move.turn(
						swing + (3 + 7 * s.flat) * sin(t * (2 + 7 * s.flat) - 1),
						0,
						3 * sin(t * 1.6)
					)
				end,
			})
		end
		local inner, outer = w.Bind.bone(chains[1].bones[1]), w.Bind.bone(chains[1].bones[2])
		local line = if few then 0.018 else 0.034
		local function put(shape: any, name: string, bind: any, more: any?)
			local o = more or {}
			w:Put(shape, {
				name = name,
				bind = bind,
				far = o.far ~= false,
				line = if o.line == nil then line else o.line,
				thin = false,
				tones = if o.drawn == false then false else { tint = Lay.tone, drawn = o.drawn },
			})
		end

		-- ── The rails, each of two pieces that meet at the middle rung ──
		local MID = RUNGS[JOINT]
		for up = 1, -1, -2 do
			for part = 1, 2 do
				local a, b = if part == 1 then -0.03 else MID + 0.006, if part == 1 then MID - 0.006 else LONG
				local function rail(x: number): Vector3
					return on(x, up * half(x))
				end
				local shape = Sweep.make({
					path = { rail(a), rail(b) },
					wide = if few then WIDE * 1.3 else WIDE,
					deep = if few then DEEP * 1.45 else DEEP,
					out = if few then (OUT + UP).Unit else OUT,
					sides = if few then 4 else 8,
					rings = if few then 1 else 2,
					square = if few then 2 else 6,
					ends = { 0, 0 },
					crisp = 38,
					colour = wood,
				})
				if not few then
					-- Its grain: long lines that swing round a knot.
					local knot = if up > 0 then 0.5 else 0.92
					Cut.split(shape, function(x, y, z)
						local p = flat(x, y, z)
						local v = p.Y - up * half(p.X)
						if abs(v) > WIDE - 0.012 then
							return 0.006 - abs(p.Z - 0.012 * sin(p.X * 5 + up))
						end
						local off = (p.X - (knot + (if part == 1 then 0 else 1.25))) / 0.13
						local bow = math.exp(-off * off)
						local best = 0.0065 - abs(abs(v - 0.006 * sin(p.X * 7)) - 0.02 - 0.024 * bow)
						local own = min(best, 0.05 * sin(p.X * 6.1 + up * 2 + part) + 0.035)
						return max(own, 0.012 - math.sqrt((off * 0.05) ^ 2 + v * v))
					end, grain)
					if part == 2 then
						-- Feet of rubber at the tip.
						Lay.on(w, shape, function(x, y, z)
							return flat(x, y, z).X - (LONG - 0.115)
						end, rubber, 0.024)
					end
				elseif part == 2 then
					Cut.split(shape, function(x, y, z)
						return flat(x, y, z).X - (LONG - 0.13)
					end, rubber)
				end
				put(shape, "rail", if part == 1 then inner else outer, {
					drawn = function(x: number, y: number, z: number): number
						local p = flat(x, y, z)
						return up * half(p.X) - 0.02 - p.Y
					end,
				})
			end
		end

		-- ── The rungs, with the twine that holds the cloth ──
		local STITCH = 0.2
		local function near(v: number): number
			return abs(v / STITCH - math.floor(v / STITCH) - 0.5) * STITCH
		end
		for n, at in RUNGS do
			local h = half(at)
			local rung = Sweep.make({
				path = { on(at, -h), on(at, h) },
				wide = if few then 0.068 else 0.056,
				out = OUT,
				sides = if few then 4 else 7,
				rings = 1,
				ends = { 0, 0 },
				colour = wood,
			})
			if not few then
				Cut.split(rung, function(x, y, z)
					local p = flat(x, y, z)
					return min(0.028 - near(p.Y), h - WIDE - 0.035 - abs(p.Y))
				end, w.ink)
				Cut.split(rung, function(x, y, z)
					local p = flat(x, y, z)
					return min(0.02 - near(p.Y), h - WIDE - 0.046 - abs(p.Y))
				end, twine)
			end
			put(rung, "rung", if n <= JOINT then inner else outer, {
				line = if few then 0.016 else 0.03,
				drawn = function(x: number, y: number, z: number): number
					return flat(x, y, z).X - at - 0.022
				end,
			})
		end

		-- ── The cloth between the outer ones: what is nearer to her stays a ladder ──
		-- The last field on her right is torn at its upper corner.
		local TORN = {
			{ 0, 1 },
			{ 0.3, 1 },
			{ 0.5, 1 },
			{ 0.62, 0.97 },
			{ 0.68, 0.72 },
			{ 0.78, 0.8 },
			{ 0.86, 0.56 },
			{ 1, 0.63 },
		}
		local sails = {}
		for i = JOINT, 4 do
			sails[i] = function(x: number, y: number, z: number, to: { number }): number
				local bones = chains[1].bones
				local p = flat(x, y, z)
				local u = clamp((p.X - RUNGS[i]) / (RUNGS[i + 1] - RUNGS[i]), 0, 1)
				local free = sin(math.pi * u) ^ 0.8 * (0.72 + 0.28 * cos(p.Y / half(p.X) * math.pi / 2))
				to[1], to[2], to[3], to[4] = bones[2], 1 - free, bones[i + 2], free
				return 2
			end
		end
		do
			for i = JOINT, 4 do
				local a, b = RUNGS[i], RUNGS[i + 1]
				local torn = i == 4
				local vs = {}
				for n, one in TORN do
					vs[n] = one[1]
				end
				local function ends(v: number): number
					if not torn then
						return 1
					end
					for n = 2, #TORN do
						if v <= TORN[n][1] then
							local p, q = TORN[n - 1], TORN[n]
							return p[2] + (q[2] - p[2]) * (v - p[1]) / (q[1] - p[1])
						end
					end
					return 0.63
				end
				local cloth = Leaf.make({
					at = function(u, v)
						local s = u * ends(v)
						local x = a + (b - a) * s
						-- Taut from rung to rung: between them its edges draw in.
						local high = half(x) - WIDE - 0.004 - 0.022 * sin(math.pi * s)
						local y = (v * 2 - 1) * high
						local curl = if torn then 0.1 * max(0, (v - 0.55) / 0.45) * u ^ 2 else 0
						return on(x, y, 0.08 * sin(math.pi * s) * (1 - 0.35 * (v * 2 - 1) ^ 2) + curl)
					end,
					cells = if few
						then { 2, if torn then { 0, 0.62, 1 } else 1 }
						else { 5, if torn then vs else 4 },
					thick = if few then 0.05 else 0.026,
					colour = canvas,
					crisp = 60,
				})
				local mx = (a + b) / 2
				local function top(x: number): number
					return half(x) - WIDE - 0.004 - 0.022 * sin(math.pi * (x - a) / (b - a))
				end
				local function print_(rule: any): any
					return function(x, y, z)
						local p = flat(x, y, z)
						return rule(p.X, p.Y)
					end
				end
				if not few then
					-- Creases run from the corners into the field.
					local pull = Cut.strokes({
						{
							{ V(a + 0.06, -top(a) + 0.03, 0), V(a + 0.2, -top(mx) * 0.45, 0) },
							{ 0.02, 0.003 },
							true,
						},
						{
							{ V(a + 0.06, top(a) - 0.05, 0), V(a + 0.17, top(mx) * 0.55, 0) },
							{ 0.02, 0.003 },
							true,
						},
						{
							{ V(b - 0.06, -top(b) + 0.05, 0), V(b - 0.19, -top(mx) * 0.6, 0) },
							{ 0.02, 0.003 },
							true,
						},
					})
					Cut.split(
						cloth,
						print_(function(x, y)
							return pull(x, y, 0)
						end),
						Lay.tone(Lay.tone(canvas))
					)
				end
				if i == 3 then
					-- A teal square, sewn on askew.
					local turn = rad(12)
					local function square(x: number, y: number): number
						local p, q = x - mx, y + 0.02
						local u, v =
							abs(p * cos(turn) + q * sin(turn)) - 0.12,
							abs(q * cos(turn) - p * sin(turn)) - 0.12
						return 0.03 - math.sqrt(max(u, 0) ^ 2 + max(v, 0) ^ 2) - min(max(u, v), 0)
					end
					Lay.on(w, cloth, print_(square), patch, 0.026)
					if not few then
						Cut.split(
							cloth,
							print_(function(x, y)
								local p, q = x - mx, y + 0.02
								local u, v = p * cos(turn) + q * sin(turn), q * cos(turn) - p * sin(turn)
								local along = if abs(u) > abs(v) then v else u
								return min(
									0.0085 - abs(square(x, y) - 0.04),
									0.016 - abs(along / 0.06 - math.floor(along / 0.06) - 0.5) * 0.06
								)
							end),
							mix(canvas, patch, 0.15)
						)
					end
				end
				if not few then
					-- Big stitches of twine at both rungs.
					local function thread(more: number): any
						return print_(function(x, y)
							local far = min(x - a, if torn and y > 0.1 then 1 else b - x)
							return min(
								0.019 + more - near(y),
								0.12 + more - far,
								top(x) - 0.03 + more - abs(y)
							)
						end)
					end
					Cut.split(cloth, thread(0.008), Lay.tone(Lay.tone(canvas)))
					Cut.split(cloth, thread(0), twine)
				end
				put(cloth, "canvas", sails[i], {
					line = if few then 0.016 else 0.03,
					drawn = print_(function(x, y)
						-- What the rung throws, and the hollow along its lower edge.
						return max(0.105 - (x - a), 0.05 + 0.025 * sin(x * 19) - (y + top(x)))
					end),
				})
			end
		end

		-- ── The hinge: a disc for each half, a bolt through both, a pad of leather between them and her ──
		for side = 1, -1, -2 do
			local disc = w.Loft.make({
				{ -0.05, 0.225 },
				{ 0.03, 0.235 },
				{ 0.05, 0.21 },
			}, { sides = if few then 8 else 18, crisp = 50, colour = brass })
			local at = CFrame.new(HINGE + V(0, 0, 0.055 * side)) * CFrame.Angles(rad(90), 0, 0)
			local whole = w.Shape.new():Add(disc, at)
			if not few then
				Cut.split(whole, function(x, y)
					local r = math.sqrt(x * x + (y - HINGE.Y) ^ 2)
					local best = 0.01 - abs(r - 0.168)
					for i = 0, 5 do
						local a = i / 6 * 2 * math.pi + 0.3
						best = max(
							best,
							0.017 - math.sqrt((x - 0.198 * cos(a)) ^ 2 + (y - HINGE.Y - 0.198 * sin(a)) ^ 2)
						)
					end
					return best
				end, mix(brass, w.ink, 0.6))
			end
			local bone = w.Bind.bone(chains[side].bones[1])
			put(whole, "hinge", bone, {
				drawn = function(x: number, y: number): number
					return HINGE.Y - 0.06 - y - 0.4 * x
				end,
			})
			if side > 0 and not few then
				put(
					Stud.make(
						w,
						{ { at = HINGE + V(0, 0, 0.235), out = V(0, 0, 1), r = 0.088, high = 0.06 } },
						{
							colour = brass,
							light = mix(brass, 0xFFFFFF, 0.45),
							sides = 10,
						}
					),
					"bolt",
					w.Bind.bone(chains[-1].bones[1]),
					{ line = 0.026, drawn = false }
				)
			end
		end
		put(
			Sweep.make({
				path = { V(0, 2.2, 0.36), V(0, 2.2, 0.76) },
				out = V(0, 1, 0),
				wide = 0.15,
				sides = if few then 5 else 10,
				rings = 1,
				ends = { 0, 0 },
				colour = mix(mix(c.metal, 0x5A3218, 0.72), w.ink, 0.1),
			}),
			"pad",
			"waist",
			{ far = false, drawn = false }
		)

		-- ── The brush: a long handle, a block with a brass collar, eight tufts of bristles, foam ──
		local stick, hair = w.Bind.bone(chains[-1].bones[1]), chains[-1].bones[2]
		local HOME = BRUSH:Inverse()
		local function lower(x: number, y: number, z: number): number
			return (HOME * V(x, y, z)).Y -- (its Y looks down)
		end
		local handle = Sweep.make({
			path = { BRUSH * V(TAIL, 0, 0), BRUSH * V(BLOCK - 0.1, 0, 0) },
			wide = if few then 0.1 else { 0.095, 0.075, 0.072, 0.075, 0.085 },
			out = BRUSH.ZVector,
			sides = if few then 5 else 9,
			rings = if few then 3 else 8,
			ends = { 1, 0 },
			colour = wood,
		})
		Cut.split(handle, function(x, y, z)
			local u = (HOME * V(x, y, z)).X
			return max(TAIL + 0.24 - u, 0.13 - abs(u - (BLOCK - 0.24)))
		end, brass)
		if not few then
			Cut.split(handle, function(x, y, z)
				local u = (HOME * V(x, y, z)).X
				return 0.013 - min(abs(u - TAIL - 0.24), abs(u - BLOCK + 0.37), abs(u - BLOCK + 0.24))
			end, w.ink)
		end
		put(handle, "handle", stick, {
			drawn = function(x: number, y: number, z: number): number
				return lower(x, y, z) - 0.02
			end,
		})
		local rows = {
			{ -0.7, 0.09, 0.09, 0.09, 0, 0, 4 },
			{ -0.66, 0.145, 0.145, 0.145, 0, 0, 4 },
			{ 0.66, 0.145, 0.145, 0.145, 0, 0, 4 },
			{ 0.7, 0.09, 0.09, 0.09, 0, 0, 4 },
		}
		local block = w.Loft.make(rows, { sides = if few then 6 else 12, crisp = 50, colour = c.main })
		if not few then
			-- One long glint, worn off at its end.
			Cut.split(block, function(x, y, z)
				return if z < 0.08 then -0.3 else min(0.016 - abs(x + 0.05), 0.42 - abs(y + 0.12))
			end, mix(c.main, 0xFFFFFF, 0.45))
		end
		put(Small.move(w, block, BRUSH * CFrame.new(BLOCK, 0, 0)), "block", stick, {
			drawn = function(x: number, y: number, z: number): number
				return max((HOME * V(x, y, z)).X - BLOCK - 0.05, lower(x, y, z) - 0.56)
			end,
		})
		local function bends(x: number, y: number, z: number, to: { number }): number
			local u = clamp(((HOME * V(x, y, z)).X - HAIR) / (END - HAIR), 0, 1)
			to[1], to[2], to[3], to[4] = chains[-1].bones[1], 1 - u, hair, u
			return 2
		end
		local bristle = mix(c.second, 0xFFFFFF, 0.25)
		local tufts = if few then 3 else 8
		for n = 1, tufts do
			local v = (n - 0.5) / tufts * 2 - 1
			local long = END + 0.05 * sin(n * 2.4) - 0.08 * v * v
			local broad = 0.62 / tufts
			local tuft = Sweep.make({
				path = { BRUSH * V(HAIR - 0.02, 0.6 * v, 0), BRUSH * V(long, 0.72 * v, 0) },
				wide = { broad * 0.92, broad * 1.05, broad * 1.24 },
				deep = { 0.1, 0.12, 0.155 },
				out = BRUSH.ZVector,
				square = 4,
				sides = if few then 5 else 8,
				rings = if few then 1 else 3,
				ends = { 0, if few then 0 else 0.35 },
				colour = bristle,
			})
			-- Wet at the tips, a hair drawn here and there.
			Cut.split(tuft, function(x, y, z)
				return (HOME * V(x, y, z)).X - long + 0.15 + 0.02 * sin(n * 1.9)
			end, mix(c.glow, c.main, 0.3))
			if not few then
				Cut.split(tuft, function(x, y, z)
					local p = HOME * V(x, y, z)
					local across = p.Y / (1 + 0.2 * clamp((p.X - HAIR) / (END - HAIR), 0, 1)) - 0.6 * v
					return min(0.005 - abs(abs(across) - 0.026), p.X - HAIR - 0.1)
				end, Lay.tone(Lay.tone(bristle)))
			end
			put(tuft, "tuft", bends, {
				line = if few then 0.016 else 0.026,
				drawn = function(x: number, y: number, z: number): number
					local p = HOME * V(x, y, z)
					return max(HAIR + 0.07 - p.X, p.Y - 0.72 * v - broad * 0.45)
				end,
			})
		end
		if not few then
			local lumps = {}
			for n, one in
				{
					{ 1.9, -0.42, 0.14, 0.17 },
					{ 2.02, -0.19, 0.15, 0.135 },
					{ 1.92, 0.02, 0.15, 0.1 },
					{ 2.13, -0.5, 0.12, 0.125 },
					{ 2.2, -0.31, 0.15, 0.1 },
					{ 2.06, 0.47, 0.14, 0.13 },
					{ 1.93, 0.6, 0.12, 0.095 },
				}
			do
				lumps[n] =
					{ at = BRUSH * V(one[1], one[2], one[3]), r = { one[4], one[4] * 0.9, one[4] * 0.8 } }
			end
			put(Egg.make(w, lumps, { colour = foam, sides = 8, rings = 5 }), "foam", stick, {
				line = 0.024,
				drawn = function(x: number, y: number, z: number): number
					local best = -0.3
					for _, one in lumps do
						local away = V(x, y, z) - one.at
						if away.Magnitude < one.r[1] * 1.06 then
							best = max(best, -away.Y - 0.35 * one.r[1])
						end
					end
					return best
				end,
			})
		end

		-- Brass where the two parts of a rail meet, and a rivet on it.
		if not few then
			local list = {}
			for up = 1, -1, -2 do
				for _, dx in { -0.052, 0.052 } do
					local part = dx > 0
					local plate = Sweep.make({
						path = {
							on(MID + dx - 0.045, up * half(MID + dx)),
							on(MID + dx + 0.045, up * half(MID + dx)),
						},
						wide = WIDE + 0.014,
						deep = DEEP + 0.014,
						out = OUT,
						sides = 8,
						square = 6,
						rings = 1,
						ends = { 0, 0 },
						crisp = 38,
						colour = brass,
					})
					put(plate, "plate", if part then outer else inner, {
						line = 0.024,
						drawn = function(x: number, y: number, z: number): number
							return up * half(MID) - 0.03 - flat(x, y, z).Y
						end,
					})
				end
				table.insert(
					list,
					{ at = on(MID - 0.052, up * half(MID), DEEP + 0.012), out = OUT, r = 0.034, high = 0.025 }
				)
			end
			put(
				Stud.make(w, list, { colour = mix(brass, w.ink, 0.5), sides = 6 }),
				"rivet",
				inner,
				{ drawn = false, line = false }
			)
		end

		if few then
			return
		end

		-- ── On her right a wet cloth on its peg ──
		local TOP = HANG + V(0, 0.03, 0)
		local rag = Leaf.make({
			at = function(u, v)
				local wide = 0.05 + 0.17 * v ^ 0.6
				local fold = 0.045 * v ^ 0.5 * sin(u * 9.5 + 0.6)
				return TOP + V((u * 2 - 1) * wide, -0.47 * v + 0.05 * (abs(u * 2 - 1)) ^ 2 * v, fold + 0.02)
			end,
			cells = { 8, 4 },
			thick = 0.022,
			colour = mix(c.glow, 0xFFFFFF, 0.25),
			crisp = 70,
		})
		local stripe = Tint.seen(mix(c.main, c.glow, 0.35), mix(c.glow, 0xFFFFFF, 0.25), 0.2)
		Cut.split(rag, function(_, y)
			local v = TOP.Y - y
			return max(0.026 - abs(v - 0.36), 0.013 - abs(v - 0.3))
		end, stripe)
		local bones = chains[1].bones
		local function hang(_: number, y: number, _: number, to: { number }): number
			local low = w.Bind.soft(0.14, 0.42, TOP.Y - y)
			to[1], to[2], to[3], to[4] = bones[7], 1 - low, bones[8], low
			return 2
		end
		put(rag, "rag", hang, {
			pair = false,
			line = 0.028,
			drawn = function(x: number, y: number): number
				return max(TOP.X - 0.05 - 0.2 * (TOP.Y - y) - x, 0.09 - (TOP.Y - y))
			end,
		})
		put(
			Sweep.make({
				path = { TOP + V(0, 0.13, 0.03), TOP - V(0, 0.1, -0.03) },
				wide = 0.036,
				deep = 0.05,
				sides = 6,
				rings = 1,
				ends = { 0, 0 },
				colour = red,
			}),
			"peg",
			w.Bind.bone(bones[7]),
			{ line = 0.026, drawn = false }
		)
		-- Two drops that have had enough.
		local drops = {}
		for n, d in { V(-0.13, -0.52, 0), V(0.1, -0.58, 0.02) } do
			drops[n] = { at = TOP + d, r = V(0.026, 0.045, 0.026), top = 0.3 }
		end
		for _, one in drops do
			one.r = { one.r.X, one.r.Y, one.r.Z }
		end
		put(
			Egg.make(w, drops, { colour = mix(c.glow, c.main, 0.25), sides = 6, rings = 4 }),
			"drop",
			w.Bind.bone(bones[8]),
			{
				line = false,
				drawn = false,
			}
		)

		-- ── Three bubbles: they leave the foam, drift up beside her, and are gone ──
		local START = V(-1.6, 3.45, 1.3)
		local SIZES = { 0.15, 0.085, 0.115 }
		local chain = w:Chain({
			name = "bubbles",
			kind = "own",
			above = "waist",
			points = { START, START, START, START + V(0, 0.2, 0) },
			from = { 0, 0, 0 },
			move = function(i: number, s: any): CFrame
				local u = (s.time * (0.17 + 0.02 * i) + i / 3) % 1
				if u > 0.93 then
					return CFrame.new(V(0, 2.4, 0) - START) -- burst: until it comes again it waits inside of her
				end
				local rise = u * (2 - u)
				local air: Vector3 = s.air
				local late = if air.Magnitude > 0.1
					then air.Unit * min(air.Magnitude, 24) / 24 * 0.9 * u
					else Vector3.zero
				return CFrame.new(
					s.high * (rise * 1.75)
						+ late
						+ V(
							-0.3 * u + 0.16 * sin(s.time * 1.7 + i * 2.2) * (0.3 + u),
							0,
							0.16 * sin(s.time * 1.3 + i)
						)
				)
			end,
		})
		for n, r in SIZES do
			local place = CFrame.new(START)
			local bone = w.Bind.bone(chain.bones[n])
			local ball = w.Shape.ball(r * 2, 2, 2)
			ball:Paint(function(x: number, y: number)
				return mix(
					mix(mix(c.glow, 0x9FE6FF, 0.5), 0xFFC9F4, clamp(0.5 + x / r * 0.6, 0, 1)),
					0xFFFFFF,
					clamp(0.25 + y / r * 0.4, 0, 0.6)
				)
			end)
			w:Put(w.Shape.new():Add(ball, place), {
				name = "bubble",
				bind = bone,
				finish = "clear",
				line = false,
				sheet = false,
				thin = false,
			})
			-- A light ring round it and a glint on it, on the side of whoever flies behind her.
			local loop, light = {}, {}
			for k = 0, 15 do
				local a = k / 16 * 2 * math.pi
				loop[k + 1] = V(cos(a) * r, sin(a) * r, 0)
			end
			for k = 0, 4 do
				local a = rad(108 + 13 * k)
				light[k + 1] = V(cos(a) * r * 0.66, sin(a) * r * 0.66, r * 0.72)
			end
			local white = mix(c.glow, 0xFFFFFF, 0.7)
			local both = w.Shape
				.new()
				:Add(
					w.Shape.tube(loop, 0.011, { closed = true, smooth = 1, sides = 3, colour = white }),
					place
				)
				:Add(w.Shape.tube(light, 0.016, { smooth = 1, sides = 3, colour = 0xFFFFFF }), place)
			w:Put(
				both,
				{ name = "gleam", bind = bone, finish = "night", line = false, sheet = false, thin = false }
			)
		end
	end,
}

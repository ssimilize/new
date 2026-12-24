--!native
--[[
	Bath Day Breeches: plum breeches, wide where there is much to carry and tight where the boots begin. On the belt what a scout of
	the corps needs: a sponge in front at her left, behind her right hip a small tin bucket whose foam never settles.
	Places come from the shape sketch of the set (design/hero/anime/pawcorps.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Egg = require(Build.Egg)
local Lay = require(Build.Lay)
local Skirt = require(Build.Skirt)
local Square = require(Build.Square)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034
local X = 0.345
local abs, max, min, sqrt, sin = math.abs, math.max, math.min, math.sqrt, math.sin

return {
	id = "bathday",
	slot = "bottom",
	name = "Bath Day Breeches",
	set = "pawcorps",
	tier = 2,
	channels = { "accent", "metal", "second", "glow" },
	make = function(w)
		local Field, Cut, Loft, Move, mix, far = w.Field, w.Cut, w.Loft, w.Move, w.Colour.mix, w.far
		local c = w.colours
		local plum, done = Lay.night(w, w.Colour.rich(mix(c.accent, mix(w.ink, 0x5A2A6A, 0.55), 0.62), 0.6))
		local leather = mix(mix(c.metal, 0x5A3218, 0.72), w.ink, 0.12)
		local seam = mix(plum, w.ink, 0.55)

		local hips = Field.column({
			{ 1.45, 0.5, 0.41, 0.43 },
			{ 1.8, 0.51, 0.41, 0.43 },
			{ 1.96, 0.475, 0.375, 0.39 },
			{ 2.04, 0.44, 0.35, 0.365 },
		}, 0.1)
		-- One leg: a bulge outside, tight from the knee down, its end in the boot.
		local leg = Field.column({
			{ 0.76, 0.17, 0.18, 0.185, X - 0.005 },
			{ 0.9, 0.19, 0.2, 0.205, X - 0.005 },
			{ 1.02, 0.225, 0.24, 0.25, X },
			{ 1.14, 0.275, 0.3, 0.31, X + 0.025 },
			{ 1.3, 0.335, 0.37, 0.38, X + 0.065 },
			{ 1.46, 0.35, 0.405, 0.415, X + 0.08 },
			{ 1.62, 0.32, 0.405, 0.42, X + 0.05 },
			{ 1.78, 0.27, 0.38, 0.4, X - 0.02 },
		}, 0.08)
		local half = Field.both(0.03, Field.join(0.08, hips, leg), Field.plane(-1, 0, 0, 0.002))
		local cloth = w.Skin.over(
			half,
			{ -0.06, 0.7, -0.6, 0.95, 2.12, 0.6 },
			if far then 0.2 else 0.147,
			{ colour = plum }
		)
		local function around(x: number, z: number): number
			return math.atan2(x - X, -z)
		end
		if not far then
			-- Two large folds that fall from the bulge to the knee, in front and behind; the seam outside, double.
			local folds = Cut.strokes({
				{ { V(0.66, 1.3, -1), V(0.56, 1.13, -1), V(0.42, 1.07, -1) }, { 0.003, 0.016, 0.003 }, true },
				{ { V(0.2, 1.48, -1), V(0.24, 1.27, -1), V(0.33, 1.17, -1) }, { 0.003, 0.015, 0.003 }, true },
				{ { V(0.68, 1.3, 1), V(0.58, 1.13, 1), V(0.42, 1.06, 1) }, { 0.003, 0.016, 0.003 }, true },
				{ { V(0.18, 1.42, 1), V(0.22, 1.24, 1), V(0.32, 1.15, 1) }, { 0.003, 0.015, 0.003 }, true },
			})
			Cut.split(cloth, function(x, y, z)
				return if abs(z) < 0.1 then -0.3 else folds(x, y, if z > 0 then 1 else -1)
			end, w.ink)
			Cut.split(cloth, function(x, _, z)
				local off = abs(z - 0.02)
				return if x < X + 0.1 then -0.3 else max(0.0065 - abs(off - 0.017), -0.3)
			end, seam)
			-- Behind: the yoke and the seat seam, so that it reads as trousers in every colour.
			Cut.split(cloth, function(x, y, z)
				return if z < 0 then -0.2 else 0.012 - abs(y - 1.72 + 0.12 * min(x, 0.4))
			end, w.ink)
		end
		-- Leather inside of each knee: they have ridden on many a back.
		Lay.on(w, cloth, function(x, y, z)
			local u, v = (z + 0.02) / 0.22, (y - 1.08) / 0.24
			return if x > X - 0.05 then -0.3 else (1 - (abs(u) ^ 2.6 + abs(v) ^ 2.6) ^ (1 / 2.6)) * 0.2
		end, leather, 0.026)
		-- As "half" does it, but without her arms: the hands hang beside the bulge and would take it along.
		local function none(): number
			return 10
		end
		local halves = {}
		for side = 1, -1, -2 do
			halves[side] = w.Bind.body({
				torso = hips,
				arm = function()
					return none
				end,
				leg = function(which: number): any
					return function(x: number, y: number, z: number): number
						return leg(x * which, y, z)
					end
				end,
			}, side)
		end
		local function bind(x: number, y: number, z: number, to: { number }): number
			return halves[if x < 0 then -1 else 1](x, y, z, to)
		end
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = bind,
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = around(x, z)
					local gather = 1.0 + 0.05 * sin(a * 3 + 1) - y
					local lit = 0.42 - sqrt((x - X - 0.16) ^ 2 + ((y - 1.4) * 0.72) ^ 2)
					return max(gather, if x < X + 0.02 then -lit else -1, y - 1.83)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.05))
		w:Cover(Field.pair(Field.column({ { 0.7, 0.3, 0.32, 0.32, X }, { 1.3, 0.36, 0.42, 0.42, X } }, 0.01)))
		w:Cover(Field.column({ { 1.5, 0.76, 0.54, 0.56 }, { 2.04, 0.74, 0.52, 0.54 } }, 0.02))

		-- ── The belt ──
		local hang = Skirt.hang(w)
		local belt = Loft.make(
			if far
				then {
					{ 1.85, 0.5, 0.41, 0.42 },
					{ 1.87, 0.548, 0.458, 0.468 },
					{ 1.98, 0.535, 0.445, 0.455 },
					{ 2.0, 0.49, 0.4, 0.41 },
				}
				else {
					{ 1.848, 0.5, 0.41, 0.42 },
					{ 1.856, 0.545, 0.455, 0.465 },
					{ 1.98, 0.533, 0.443, 0.453 },
					{ 1.99, 0.49, 0.4, 0.41 },
				},
			{ sides = if far then 12 else 24, bottom = false, top = false, crisp = 60, colour = leather }
		)
		if not far then
			Cut.split(belt, function(_, y)
				return max(0.0055 - abs(y - 1.882), 0.0055 - abs(y - 1.955))
			end, mix(leather, c.second, 0.45))
			for side = 1, -1, -2 do
				-- Loops of plum hold it.
				Cut.split(belt, function(x, _, z)
					return 0.034 - abs(x - side * (if z < 0 then 0.29 else 0.17))
				end, w.ink)
				Cut.split(belt, function(x, _, z)
					return 0.02 - abs(x - side * (if z < 0 then 0.29 else 0.17))
				end, plum)
			end
		end
		w:Put(belt, {
			name = "belt",
			bind = hang,
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(1.872 - y, -x - 0.42)
				end,
			},
		})
		if not far then
			local buckles = { { at = V(0, 1.918, -0.455), out = V(0, 0.05, -1), half = 0.082, high = 0.04 } }
			w:Put(
				Square.make(w, buckles, {
					colour = c.metal,
					line = mix(c.metal, w.ink, 0.6),
					light = mix(c.metal, 0xFFFFFF, 0.6),
				}),
				{ name = "buckle", bind = "root", line = 0.028, thin = false, tones = false, far = false }
			)
		end

		-- What hangs on the belt rides on the leg below it: it follows as the cloth there does, stiff.
		local lap = Skirt.hang(w, nil, 0.42)
		local function ride(p: Vector3, bone: number?): any
			return function(_: number, _: number, _: number, to: { number }): number
				lap(p.X, p.Y, p.Z, to)
				to[1] = bone or to[1]
				to[2] += to[4]
				to[3], to[4], to[5], to[6] = to[5], to[6], to[7], to[8]
				return 3
			end
		end

		-- ── The sponge ──
		local yellow = w.Colour.rich(mix(c.metal, 0xFFDF5E, 0.6), 0.9)
		local AT = V(-0.36, 1.68, -0.5)
		local face = V(-0.45, 0.12, -1).Unit
		local across = V(0, 1, 0):Cross(face).Unit
		local place = CFrame.fromMatrix(AT, across, face, across:Cross(face))
			* CFrame.Angles(0, math.rad(9), 0)
		local block = Loft.make({
			{ -0.075, 0.1, 0.08, 0.08, 0, 0, 3.4 },
			{ -0.045, 0.128, 0.102, 0.102, 0, 0, 3.4 },
			{ 0.03, 0.13, 0.104, 0.104, 0, 0, 3.4 },
			{ 0.062, 0.108, 0.084, 0.084, 0, 0, 3.4 },
		}, { sides = if far then 8 else 12, crisp = 70, bottom = false, colour = yellow })
		local sponge = w.Shape.new():Add(block, place)
		if not far then
			local back = place:Inverse()
			local HOLES = {
				{ -0.07, -0.04, 0.019 },
				{ 0.01, -0.055, 0.013 },
				{ 0.072, -0.02, 0.021 },
				{ -0.022, 0.012, 0.022 },
				{ -0.083, 0.045, 0.012 },
				{ 0.045, 0.05, 0.017 },
			}
			Cut.split(sponge, function(x, y, z)
				local p = back * V(x, y, z)
				local best = -0.1
				if p.Y > 0 then
					for _, h in HOLES do
						best = max(best, h[3] - sqrt((p.X - h[1]) ^ 2 + (p.Z - h[2]) ^ 2))
					end
				end
				return best
			end, mix(Lay.tone(Lay.tone(yellow)), 0x8A4A1E, 0.3))
		end
		w:Put(sponge, {
			name = "sponge",
			bind = ride(AT),
			line = if far then false else 0.03,
			thin = false,
			far = far,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(1.635 - y, AT.X - 0.085 - x)
				end,
			},
		})
		if not far then
			-- A cord of twine from the belt to it.
			w:Put(
				Sweep.make({
					path = { V(-0.3, 1.9, -0.44), V(-0.32, 1.83, -0.51), V(-0.35, 1.76, -0.545) },
					wide = 0.016,
					sides = 5,
					rings = 3,
					ends = { 0, 0 },
					colour = mix(c.second, leather, 0.3),
				}),
				{ name = "cord", bind = ride(AT), line = 0.018, thin = false, tones = false }
			)
		end

		-- ── The bucket, behind her right hip ──
		local HOOK = V(0.42, 1.86, 0.44)
		local MID = V(0.47, 1.52, 0.62)
		local tin = mix(mix(c.glow, 0x8A97A8, 0.62), c.metal, 0.08)
		local chain = w:Chain({
			name = "bucket",
			kind = "own",
			above = "root",
			points = { HOOK, MID, MID - V(0, 0.2, 0) },
			move = function(i: number, s: any): CFrame
				if i == 2 then
					return CFrame.identity
				end
				local own, dt = s.own, s.dt
				local walk = math.clamp(s.speed / 12, 0, 1.2) * (1 - s.flat)
				-- Forward it cannot go, there she is; back it swings freely.
				local x = Move.spring(
					own,
					"x",
					math.clamp(s.jolt.Z * 0.07 - s.jolt.Y * 0.05, -10, 20) + 9 * walk + 8 * s.flat,
					9,
					0.16,
					dt
				)
				local z =
					Move.spring(own, "z", math.clamp(s.turn * 0.08 - s.jolt.X * 0.06, -18, 18), 8, 0.16, dt)
				return Move.turn(
					-max(x + 5 * walk * sin(s.time * 13.5), -2),
					0,
					z + 6 * walk * sin(s.time * 6.7) + 2 * sin(s.time * 1.5)
				)
			end,
		})
		local pull = ride(V(0.42, 1.6, 0.42), chain.bones[1])
		local lean = CFrame.new(MID) * CFrame.Angles(math.rad(-6), 0, math.rad(-5))
		local steel = mix(tin, w.ink, 0.35)
		local pail = Loft.make(
			if far
				then { { -0.11, 0.09 }, { 0.09, 0.128 }, { 0.12, 0.1 } }
				else {
					{ -0.118, 0.07 },
					{ -0.11, 0.09 },
					{ 0.075, 0.122 },
					{ 0.08, 0.136 },
					{ 0.106, 0.136 },
					{ 0.108, 0.11 },
					{ 0.075, 0.1 },
				},
			{
				sides = if far then 7 else 14,
				crisp = 50,
				colour = if far then tin else { tin, tin, tin, tin, steel, steel },
			}
		)
		if not far then
			Cut.split(pail, function(x, y, z)
				-- A hoop round it, a paw's worth of shine.
				local shine = min(0.018 - abs(math.atan2(x, z) * 0.1 - 0.02), 0.045 - abs(y + 0.015))
				return max(shine, 0.009 - abs(math.atan2(x, z) * 0.1 - 0.055), -0.1)
			end, mix(tin, 0xFFFFFF, 0.6))
			Cut.split(pail, function(_, y)
				return 0.008 - abs(y + 0.07)
			end, steel)
		end
		local shape =
			require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff).at(pail, lean)
		w:Put(shape, {
			name = "bucket",
			bind = pull,
			home = "waist",
			line = if far then 0.018 else 0.03,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(MID.X - 0.06 - x, if y > MID.Y + 0.05 then -1 else -1)
				end,
			},
		})
		local foam = mix(c.glow, 0xFFFFFF, 0.6)
		local list = {
			{ at = V(-0.055, 0.125, 0.03), r = { 0.075, 0.062, 0.07 } },
			{ at = V(0.05, 0.13, 0.045), r = { 0.07, 0.066, 0.066 } },
			{ at = V(0.0, 0.165, -0.02), r = { 0.078, 0.066, 0.075 } },
			{ at = V(0.115, 0.085, 0.055), r = { 0.044, 0.055, 0.04 } },
		}
		if far then
			list = { { at = V(0, 0.14, 0), r = { 0.12, 0.07, 0.11 } } }
		end
		for _, one in list do
			one.at = lean * one.at
		end
		w:Put(
			Egg.make(w, list, { colour = foam, sides = if far then 6 else 7, rings = if far then 3 else 4 }),
			{
				name = "foam",
				bind = pull,
				home = "waist",
				line = if far then false else 0.026,
				far = far,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number): number
						return MID.Y + 0.1 - y - 0.3 * (x - MID.X)
					end,
				},
			}
		)
		if not far then
			local function on(x: number, y: number, z: number): Vector3
				return lean * V(x, y, z)
			end
			w:Put(
				Sweep.make({
					path = {
						on(-0.134, 0.09, 0),
						on(-0.12, 0.22, -0.03),
						HOOK + V(-0.01, 0, 0.02),
						on(0.12, 0.22, -0.03),
						on(0.134, 0.09, 0),
					},
					wide = 0.013,
					sides = 5,
					rings = 9,
					ends = { 0, 0 },
					colour = steel,
				}),
				{ name = "handle", bind = pull, home = "waist", line = 0.016, thin = false, tones = false }
			)
		end
		done()
	end,
}

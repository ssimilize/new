--!native
--[[
	Nothing to Draw: a plain dark wooden sheath across her lower back, held by the sash. There is no sword in it: a small white rabbit
	sleeps in its mouth. It rides with her hips, bobs a little, and the ears come after. Measures: build/tailor/moonpatrol/SKETCH.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Build = script.Parent.Parent.Parent.Build
local Near = require(Build.Near)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

-- From its mouth, high at her right, to its tip, low at her left; bowed as a sword is.
local PATH = {
	V(0.97, 1.9, 0.76),
	V(0.5, 1.73, 0.74),
	V(0, 1.575, 0.735),
	V(-0.5, 1.44, 0.77),
	V(-1.0, 1.34, 0.83),
}

return {
	id = "sheath",
	slot = "pack",
	name = "Nothing to Draw",
	set = "moonpatrol",
	tier = 2,
	channels = { "metal", "tip", "accent" },
	make = function(w)
		local c, Move, mix, Cut = w.colours, w.Move, w.Colour.mix, w.Cut
		Tint.paint(w)
		local abs, sqrt, max = math.abs, math.sqrt, math.max
		local wood, light = 0x4A3026, 0x6E4A38
		local silver = c.metal
		local teal = c.tip or c.second
		local white = mix(c.metal, 0xFFFFFF, 0.88)
		local out = (PATH[1] - PATH[2]).Unit
		local mouth = PATH[1]
		local head = mouth + out * 0.13 + V(0, 0.05, 0.02)
		local chain = w:Chain({
			name = "sheath",
			kind = "own",
			above = "root",
			points = { V(0, 1.58, 0.6), head, head + V(0.1, -0.1, 0.05) },
			from = { 0, 1 },
			move = function(i: number, s: any): CFrame
				local own, dt = s.own, s.dt
				local walk = math.clamp(s.speed / 14, 0, 1) * (1 - s.flat)
				if i == 1 then
					local knock = Move.spring(own, "knock", math.clamp(s.jolt.Y * 0.05, -7, 7), 15, 0.22, dt)
					local tip = Move.spring(own, "tip", math.clamp(s.turn * 0.04, -5, 5), 9, 0.4, dt)
					return Move.turn(
						-0.5 * abs(knock),
						0,
						knock + tip + 0.7 * math.sin(s.time * 1.4) + 1.8 * math.sin(s.time * 10.5) * walk
					)
				end
				-- It breathes in its sleep and nods with every step.
				local nod = Move.spring(own, "nod", math.clamp(s.jolt.Y * 0.09, -14, 14), 10, 0.25, dt)
				return Move.turn(
					nod + 2.5 * math.sin(s.time * 1.7) + 3 * math.sin(s.time * 10.5 - 1) * walk,
					0,
					2 * math.sin(s.time * 0.9)
				)
			end,
		})
		local stiff, asleep = w.Bind.bone(chain.bones[1]), w.Bind.bone(chain.bones[2])

		-- ── The sheath ──
		local long = 0
		for n = 2, #PATH do
			long += (PATH[n] - PATH[n - 1]).Magnitude
		end
		local along = Near.line(PATH, 8, Vector3.zAxis)
		local body = Sweep.make({
			path = PATH,
			wide = { 0.094, 0.092, 0.088, 0.082 },
			deep = { 0.064, 0.062, 0.058 },
			square = 2.5,
			out = Vector3.zAxis,
			sides = if w.far then 5 else 10,
			rings = if w.far then 4 else 11,
			ends = { 0.15, 0.5 },
			colour = wood,
		})
		local function at(rule: any): any
			return function(x, y, z)
				local _, t, across = along(x, y, z)
				return rule(t * long, across)
			end
		end
		Cut.split(
			body,
			at(function(s, across)
				-- Light along its upper side, broken off once.
				local broken = max(0, 0.03 - abs(s - 1.35)) * 2
				return 0.013
					- abs(across * (if out.X > 0 then 1 else -1) - 0.042)
					- broken
					- max(0, 0.18 - s)
					- max(0, s - long + 0.24)
			end),
			light
		)
		local THIRD = long * 0.34
		if not w.far then
			-- The cord is wound round it beside the ring.
			Cut.split(
				body,
				at(function(s)
					return 0.105 - abs(s - THIRD - 0.13)
				end),
				w.ink
			)
			Cut.split(
				body,
				at(function(s, across)
					local n = (s - THIRD - 0.13 + 0.25 * across + 0.0975) % 0.065 - 0.0325
					return math.min(0.026 - abs(n), 0.0975 - abs(s - THIRD - 0.13))
				end),
				teal
			)
		end
		w:Put(body, {
			name = "sheath",
			bind = stiff,
			far = true,
			line = 0.034,
			thin = if w.far then false else 0.7,
			tones = {
				tint = function(colour)
					return mix(colour, Cut.shade(colour, 1), 0.6)
				end,
				drawn = function(x, y, z)
					local _, _, across = along(x, y, z)
					return -0.02 - across * (if out.X > 0 then 1 else -1)
				end,
			},
		})
		-- Silver: a cap at each end, a ring at a third.
		local function silverware(from: number, to: number, grow: number, ends: any)
			local path = {}
			local line = w.Lock.soft(PATH, 6)
			for i = 0, 2 do
				path[i + 1] = w.Lock.along(line, { 0, (from + (to - from) * i / 2) / long, 1 })[2]
			end
			local band = Sweep.make({
				path = path,
				wide = 0.09 + grow,
				deep = 0.063 + grow,
				square = 2.6,
				out = Vector3.zAxis,
				sides = if w.far then 5 else 10,
				rings = if w.far then 2 else 3,
				ends = ends,
				colour = silver,
			})
			w:Put(band, {
				name = "silver",
				bind = stiff,
				far = true,
				line = 0.03,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x, y, z)
						local _, _, across = along(x, y, z)
						return -0.025 - across * (if out.X > 0 then 1 else -1)
					end,
				},
			})
		end
		silverware(0.0, 0.15, 0.02, { 0.1, 0.05 })
		silverware(long - 0.2, long + 0.0, 0.018, { 0.05, 0.6 })
		if not w.far then
			silverware(THIRD - 0.035, THIRD + 0.025, 0.02, { 0.05, 0.05 })
			-- The end of the cord hangs from it.
			local from = w.Lock.along(w.Lock.soft(PATH, 6), { 0, (THIRD + 0.13) / long, 1 })[2]
				+ V(0, -0.07, 0.065)
			w:Put(
				Sweep.make({
					path = { from, from + V(0.02, -0.09, 0.03), from + V(0.0, -0.2, 0.01) },
					wide = { 0.02, 0.018, 0.026, 0.05, 0.045 },
					deep = { 0.02, 0.018, 0.024, 0.04, 0.036 },
					sides = 6,
					rings = 6,
					ends = { 0.4, 0.2 },
					colour = teal,
				}),
				{ name = "cord", bind = stiff, line = 0.026, thin = false, tones = { tint = Lay.tone } }
			)
		end

		-- ── Who sleeps in it: its head on the rim, turned to whoever flies behind her ──
		local face = CFrame.new(head) * CFrame.Angles(math.rad(-8), math.rad(14), math.rad(-12))
		local fur = w.Skin.over(
			w.Field.join(
				0.03,
				w.Field.egg(0, 0, 0, 0.158, 0.132, 0.13),
				w.Field.egg(-0.075, -0.118, 0.07, 0.05, 0.04, 0.045),
				w.Field.egg(0.06, -0.125, 0.07, 0.05, 0.04, 0.045)
			),
			{ -0.2, -0.18, -0.16, 0.2, 0.16, 0.16 },
			if w.far then 0.13 else 0.078,
			{ colour = white }
		)
		local shape = w.Shape.new():Add(fur, face)
		local back = face:Inverse()
		local function on(rule: any): any
			return function(x, y, z)
				local p = back * V(x, y, z)
				return if p.Z < 0 then -0.3 else rule(p.X, p.Y)
			end
		end
		Cut.split(
			shape,
			on(function(u, v)
				return 0.027 - sqrt(((abs(u) - 0.096) / 1.2) ^ 2 + (v + 0.035) ^ 2)
			end),
			mix(white, 0xF08A74, 0.5)
		)
		local asleepEyes = Cut.strokes({
			Lay.arc(-0.06, 0.012, 0.062, 0.026, 0.0085, 0.006),
			Lay.arc(0.06, 0.012, 0.062, 0.026, 0.0085, 0.006),
			Lay.arc(-0.013, -0.04, 0.026, 0.014, 0.0055, 0.004),
			Lay.arc(0.013, -0.04, 0.026, 0.014, 0.0055, 0.004),
		})
		Cut.split(
			shape,
			on(function(u, v)
				return asleepEyes(u, v, 0)
			end),
			w.ink
		)
		w:Put(shape, {
			name = "rabbit",
			bind = asleep,
			far = true,
			line = 0.03,
			thin = if w.far then false else 0.5,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y, z)
					local p = back * V(x, y, z)
					return max(-0.075 - p.Y, -p.X - 0.115)
				end,
			},
		})
		for side = 1, -1, -2 do
			local path = {}
			for n, p in
				{
					V(0.055, 0.1, 0),
					V(0.125, 0.195, 0.01),
					V(0.21, 0.16, 0.03),
					V(0.25, 0.01, 0.045),
					V(0.255, -0.17, 0.04),
				}
			do
				path[n] = face * (p * V(side, 1, 1))
			end
			local ear = Sweep.make({
				path = path,
				wide = { 0.026, 0.036, 0.044, 0.05, 0.042 },
				deep = { 0.026, 0.026, 0.026 },
				out = face:VectorToWorldSpace(V(0, 0, 1)),
				sides = if w.far then 4 else 8,
				rings = if w.far then 4 else 8,
				ends = { 0.5, 1 },
				colour = white,
			})
			w:Put(ear, {
				name = "ear",
				bind = asleep,
				far = true,
				line = 0.028,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x, y, z)
						local p = back * V(x, y, z)
						return -p.Y - 0.03
					end,
				},
			})
		end
	end,
}

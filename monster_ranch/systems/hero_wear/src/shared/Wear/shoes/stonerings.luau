--!native
--[[
	Stone Rings: flat shoes of dark cloth, and on them the heaviest thing she owns: a ring of stone round each ankle, with a tally cut into
	it. It rests on the foot and tips a little with every step.
	Measures: design/hero/anime/limitbreaker.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Lay = require(Build.Lay)
local Stone = require(Build.Stone)
local V = Vector3.new

local INK = 0.034

return {
	id = "stonerings",
	slot = "shoes",
	name = "Stone Rings",
	set = "limitbreaker",
	tier = 2,
	channels = { "main", "second", "metal" },
	make = function(w)
		local Field, Cut, Loft, Move, mix = w.Field, w.Cut, w.Loft, w.Move, w.Colour.mix
		local abs, max, min = math.abs, math.max, math.min
		local c, far = w.colours, w.far
		local X = 0.32
		local plain = mix(c.main, w.ink, 0.55)
		local cloth, done = Lay.night(w, plain)
		local cream = c.second

		-- ── The shoe: a soft point in front, open round the ankle ──
		local form = Field.column({
			{ 0.05, 0.21, 0.44, 0.31, X, 0, 2.2 },
			{ 0.11, 0.235, 0.485, 0.335, X, 0, 2.15 },
			{ 0.18, 0.238, 0.475, 0.338, X, 0, 2.1 },
			{ 0.25, 0.224, 0.4, 0.305, X, 0, 2.1 },
			{ 0.31, 0.205, 0.3, 0.262, X, 0, 2.05 },
			{ 0.38, 0.196, 0.225, 0.232, X },
			{ 0.46, 0.185, 0.2, 0.215, X },
		}, 0.05)
		local shoe = w.Skin.over(
			form,
			{ X - 0.35, 0.02, -0.62, X + 0.35, 0.52, 0.5 },
			if far then 0.17 else 0.118,
			{ colour = cloth }
		)
		-- Between the big toe and the rest: that toe is nearer to the other foot.
		local TOE = X - 0.06
		if not far then
			for i = 1, #shoe.x do
				local x, z = shoe.x[i], shoe.z[i]
				if z < -0.32 then
					local near = math.exp(-((x - TOE) / 0.035) ^ 2) * math.clamp((-0.32 - z) / 0.08, 0, 1)
					shoe.z[i] = z + 0.05 * near
				end
			end
			shoe:Touch()
			Cut.split(shoe, function(x, y, z)
				return if z < -0.22 and y < 0.3 then 0.014 - abs(x - TOE) - 0.05 * max(0, z + 0.27) else -0.3
			end, w.ink)
			-- A seam over the instep and down to the sole.
			Cut.split(shoe, function(_, y, z)
				return if y < 0.1 then -0.3 else 0.008 - abs(z + 0.08 + 0.9 * (y - 0.32) ^ 2 * 4)
			end, mix(cloth, w.ink, 0.6))
		end
		local LEG = { on = "leg", at = w.Figure.bind("righthip"):Inverse() }
		local bind = Foot.bind(w)
		w:Put(shoe, {
			name = "shoe",
			on = LEG.on,
			at = LEG.at,
			bind = bind,
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(X - 0.18 - x, 0.12 - y, if z > -0.36 then y - 0.27 + 0.2 * abs(z) else -1)
				end,
			},
		})
		local sole = Loft.make({
			{ 0, 0.215, 0.46, 0.325, X, 0, 2.25 },
			{ 0.012, 0.236, 0.49, 0.345, X, 0, 2.25 },
			{ 0.058, 0.244, 0.5, 0.352, X, 0, 2.25 },
			{ 0.072, 0.228, 0.48, 0.335, X, 0, 2.25 },
		}, { sides = if far then 9 else 18, crisp = 60, colour = cream })
		if not far then
			-- Below: she walked them flat. Three worn lines.
			Cut.split(sole, function(x, y, z)
				if y > 0.008 then
					return -0.3
				end
				local best = -0.3
				for _, at in { -0.27, -0.14, 0.17 } do
					best = max(best, min(0.012 - abs(z - at - 0.5 * (x - X) ^ 2), 0.15 - abs(x - X)))
				end
				return best
			end, mix(cream, w.ink, 0.35))
		end
		w:Put(sole, {
			name = "sole",
			on = LEG.on,
			at = LEG.at,
			bind = bind,
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(_: number, y: number): number
					return if y < 0.01 then -1 else 0.026 - y
				end,
			},
		})

		-- ── The ring: it rests on the foot, so in front it stands a little higher ──
		local MIDDLE = V(0.405, 0.335, 0.005)
		local chains = {}
		for side = 1, -1, -2 do
			local p = V(MIDDLE.X * side, MIDDLE.Y, MIDDLE.Z)
			chains[side] = w:Chain({
				name = "ring",
				kind = "own",
				side = side,
				above = if side > 0 then "rightankle" else "leftankle",
				points = { p, p + V(0, 0.2, 0) },
				move = function(_: number, s: any): CFrame
					-- Stone is slow: it stays behind, then falls back into its place.
					local own, dt = s.own, s.dt
					local tip = Move.spring(own, "x", math.clamp(s.jolt.Z * 0.05, -6, 6), 9, 0.25, dt)
					local lean = Move.spring(
						own,
						"z",
						math.clamp(-s.jolt.X * 0.05 + s.turn * 0.02, -6, 6),
						9,
						0.25,
						dt
					)
					local up = Move.spring(own, "y", math.clamp(-s.jolt.Y * 0.0009, 0, 0.05), 12, 0.3, dt)
					local walk = math.clamp(s.speed / 12, 0, 1) * (1 - s.flat)
					return CFrame.new(0, up, 0)
						* Move.turn(tip + 4 * walk * Move.wave(s.time * 8, side), 0, lean)
				end,
			})
		end
		local ring, drawn = Stone.ring(w, CFrame.new(MIDDLE) * CFrame.Angles(math.rad(7), 0, 0), {
			r = 0.355,
			deep = 0.385,
			high = 0.16,
			thick = 0.12,
			chips = { { 0, 1, 0.035 }, { 6, -1, 0.03 }, { 13, 1, 0.03 } },
			cracks = { 62, -118 },
			tally = 22,
		})
		w:Put(ring, {
			name = "ring",
			pair = true,
			bind = function(x: number, _: number, _: number, out: { number }): number
				out[1], out[2] = chains[if x > 0 then 1 else -1].bones[1], 1
				return 1
			end,
			line = INK,
			far = true,
			thin = false,
			tones = { tint = Lay.tone, drawn = drawn },
		})
		w:Cover(Field.pair(Field.grow(form, 0.07)))
		w:Cover(Field.pair(Field.box(X, 0.05, -0.08, 0.3, 0.16, 0.6, 0.02)))
		done()
	end,
}

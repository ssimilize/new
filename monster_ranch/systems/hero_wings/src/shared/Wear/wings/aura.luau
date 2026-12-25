--!native
--[[
	Almost There: no wings, the fire of somebody who has nearly found the end of what she can do. Seven tongues rise from her back in
	a fan, a wave runs through each of them from the foot to the tip, every one in its own time. While she stands
	they smoulder no higher than her ears; when she runs they shoot up over her head. In the flight they lie back like wings and every stroke makes them longer; in a dive they close to
	one flame behind her. Sparks rise at her right side. Measures: design/hero/anime/limitbreaker.md.
]]
local Blaze = require(script.Parent.Parent.Parent.Build.Blaze)

local V = Vector3.new
local clamp, sin = math.clamp, math.sin

-- On paper: x = away from the middle, y = along the tongue. The first stroke is the tongue, the others are its side points.
local INNER = {
	{
		{ { 0, -0.05 }, { 0.09, 0.35 }, { 0.02, 0.85 }, { -0.1, 1.25 }, { 0.0, 1.65 }, { 0.2, 1.98 } },
		{ 0.1, 0.25, 0.265, 0.2, 0.115, 0 },
	},
	{ { { 0.04, 0.42 }, { 0.28, 0.76 }, { 0.39, 1.08 }, { 0.33, 1.44 } }, { 0.18, 0.155, 0.095, 0 } },
	{ { { -0.03, 0.2 }, { -0.26, 0.46 }, { -0.35, 0.74 }, { -0.27, 1.02 } }, { 0.15, 0.125, 0.075, 0 } },
}
local OUTER = {
	{
		{ { 0, -0.05 }, { -0.08, 0.35 }, { 0.0, 0.85 }, { 0.12, 1.25 }, { 0.04, 1.65 }, { -0.14, 2.02 } },
		{ 0.1, 0.24, 0.27, 0.21, 0.12, 0 },
	},
	{ { { 0.0, 0.62 }, { 0.3, 0.9 }, { 0.42, 1.2 }, { 0.37, 1.55 } }, { 0.19, 0.16, 0.095, 0 } },
	{ { { -0.04, 0.42 }, { -0.29, 0.72 }, { -0.38, 1.0 }, { -0.3, 1.3 } }, { 0.17, 0.135, 0.08, 0 } },
}
local LOW = {
	{
		{ { 0, -0.05 }, { 0.07, 0.3 }, { 0.0, 0.7 }, { -0.09, 1.05 }, { 0.02, 1.4 }, { 0.16, 1.68 } },
		{ 0.1, 0.22, 0.235, 0.17, 0.1, 0 },
	},
	{ { { -0.02, 0.45 }, { -0.25, 0.7 }, { -0.33, 0.95 }, { -0.25, 1.24 } }, { 0.15, 0.125, 0.075, 0 } },
}
-- The one in the middle is the hearth of them all: its broad foot covers the feet of the others.
local MIDDLE = {
	{
		{ { 0, -0.12 }, { -0.06, 0.4 }, { 0.07, 0.9 }, { 0.11, 1.32 }, { -0.03, 1.72 }, { -0.16, 2.12 } },
		{ 0.26, 0.4, 0.34, 0.22, 0.12, 0 },
	},
	{ { { 0.14, 0.2 }, { 0.44, 0.52 }, { 0.54, 0.88 }, { 0.43, 1.3 } }, { 0.24, 0.19, 0.11, 0 } },
	{ { { -0.14, 0.1 }, { -0.46, 0.38 }, { -0.58, 0.7 }, { -0.47, 1.08 } }, { 0.22, 0.175, 0.1, 0 } },
	{ { { 0.16, -0.04 }, { 0.52, 0.1 }, { 0.7, 0.34 }, { 0.65, 0.66 } }, { 0.18, 0.14, 0.08, 0 } },
	{ { { -0.2, -0.08 }, { -0.58, 0.0 }, { -0.8, 0.22 }, { -0.76, 0.5 } }, { 0.17, 0.13, 0.075, 0 } },
}

-- foot, towards, tip: as they burn in full; fly, dive: the same there. out: where the face looks.
-- In the flight she lies on the air and the camera looks from behind her feet: there they turn their face to it.
local BACK, BEHIND = V(0, 0.15, 1), V(0, -0.85, 1)
local TONGUES = {
	{
		ink = LOW,
		high = 1.7,
		full = { V(0.42, 2.5, 0.52), V(1.42, 2.4, 0.66), V(2.1, 3.5, 0.92) },
		fly = { V(0.42, 2.5, 0.52), V(1.2, 2.2, 0.7), V(1.85, 1.35, 0.95) },
		dive = { V(0.34, 2.4, 0.55), V(0.75, 1.75, 1.1), V(0.3, 0.75, 1.9) },
	},
	{
		ink = OUTER,
		high = 2.0,
		full = { V(0.4, 2.6, 0.55), V(1.5, 3.0, 0.75), V(2.05, 4.75, 1.0) },
		fly = { V(0.42, 2.62, 0.55), V(1.45, 2.95, 0.68), V(2.5, 2.35, 0.95) },
		dive = { V(0.36, 2.6, 0.58), V(0.85, 2.0, 1.2), V(0.25, 0.8, 2.2) },
	},
	{
		ink = INNER,
		high = 1.95,
		full = { V(0.22, 2.66, 0.58), V(1.2, 3.5, 1.05), V(1.36, 5.45, 1.25) },
		fly = { V(0.24, 2.7, 0.58), V(1.15, 3.5, 1.05), V(2.2, 3.5, 1.45) },
		dive = { V(0.2, 2.7, 0.6), V(0.5, 2.3, 1.3), V(0.12, 0.95, 2.5) },
	},
	{
		ink = MIDDLE,
		high = 2.1,
		full = { V(0, 2.6, 0.64), V(0, 3.6, 1.5), V(0.1, 5.75, 1.6) },
		fly = { V(0, 2.62, 0.64), V(0, 2.75, 1.4), V(0, 3.3, 2.35) },
		dive = { V(0, 2.7, 0.64), V(0, 2.35, 1.5), V(0, 0.9, 2.8) },
	},
}
-- On its bow a tongue is longer than on paper: so it is that much broader too.
local FAT = 1.26
-- Where the bones stand on the bow.
local STAND = { 0.02, 0.5, 0.97 }

local function flip(list: { Vector3 }, side: number): { Vector3 }
	local out = {}
	for i, v in list do
		out[i] = V(v.X * side, v.Y, v.Z)
	end
	return out
end

local function facing(): Vector3
	return BACK
end

return {
	id = "aura",
	slot = "wings",
	name = "Almost There",
	set = "limitbreaker",
	tier = 4,
	channels = { "accent", "glow" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		local fire = c.accent
		-- (Not mixed with the glow: teal and pink, as in neon, make a grey.)
		local light = mix(fire, 0xFFFFFF, 0.54)
		local core = mix(c.glow, 0xFFFFFF, 0.7)
		-- The line of fire is no black one: a deep shade of itself.
		local ink = w.ink
		w.ink = mix(ink, fire, 0.32)
		local layers = {
			{ light, { 0.76, 0.66 }, 0.64 },
			{ core, { 0.5, 0.3 }, 0.36 },
		}
		local far = w.far

		-- How high it burns, how much of the flight and of the dive there is: the same for all, each tongue a little later.
		-- (Falling, her wings are swept as far back as in a dive, but they still beat.)
		local function mood(s: any, quick: number): (number, number, number, number)
			local own, dt = s.own, s.dt
			local grow =
				Move.spring(own, "grow", clamp(math.max(s.open * 1.5, s.speed / 9), 0, 1), 7, 0.45, dt)
			local fly = Move.spring(own, "fly", s.flat, quick, 0.6, dt)
			local dive = Move.spring(
				own,
				"dive",
				clamp((s.sweep - 26) / 16, 0, 1) * clamp((13 - s.beat) / 9, 0, 1) * s.flat,
				quick,
				0.7,
				dt
			)
			local pull = Move.spring(own, "pull", clamp(s.turn * 0.0022, -0.4, 0.4), quick, 0.4, dt)
			return grow, fly, dive, pull
		end

		for k, one in TONGUES do
			for side = 1, if one.full[1].X == 0 then 1 else -1, -2 do
				-- No two are alike: those at her left are a little lower and wave the other way.
				local size = if side < 0 then 0.93 else 1
				local strokes, high = {}, one.high * size
				for n, stroke in one.ink do
					if far and n > (if k == 4 then 3 else 2) then
						break
					end
					local points = {}
					for i, p in stroke[1] do
						local up = p[2] * size
						if side < 0 and n > 1 then
							up += if n == 2 then -0.16 else 0.14
						end
						points[i] = { p[1] * side * FAT, up }
					end
					local wide = {}
					for i, half in stroke[2] do
						wide[i] = half * FAT
					end
					strokes[n] = { points, wide }
				end
				local full = flip(one.full, side)
				local fly, dive = flip(one.fly, side), flip(one.dive, side)
				local at = Blaze.bow(full[1], full[2], full[3])
				local points, rests = {}, {}
				for i, t in STAND do
					points[i] = at(t)
					rests[i] = Blaze.frame(at, facing, t):Inverse()
				end
				table.insert(points, at(1.1))
				local order = k * 1.7 + (if side < 0 then 0.9 else 0)
				local chain = w:Chain({
					name = "flame" .. k,
					kind = "own",
					side = side,
					above = "waist",
					points = points,
					from = { 0, 0, 0 },
					move = function(i: number, s: any): CFrame
						local own = s.own
						if i == 1 then
							local grow, flat, down, pull = mood(s, 9 - k * 0.7)
							local time = s.time
							-- Down is quick, up is slow; the outer ones come later.
							local stroke = Move.beat(s.phase - (4 - k) * 0.35)
								* s.beat
								/ 24
								* flat
								* (1 - down)
							-- (Standing it is only a glow behind her shoulders: head and braids are seen.)
							local long = (0.56 + 0.48 * math.max(grow, flat))
								* (1 + 0.15 * math.max(stroke, -0.4))
								* (1 + 0.05 * Move.wave(time * 4.3, order))
							local a: { Vector3 } = {}
							for n = 1, 3 do
								a[n] = full[n]
									:Lerp(fly[n], clamp(flat, 0, 1.1))
									:Lerp(dive[n], clamp(down, 0, 1.1))
							end
							local foot = a[1]
							local open = side * 0.24 * stroke
							a[2] = foot + (a[2] - foot) * long + V(open * 0.5, -0.12 * stroke, 0)
							a[3] = foot + (a[3] - foot) * long + V(open + pull, -0.3 * stroke, 0)
							-- What she runs through bends them back.
							local air = s.air * 0.018 * (1 - flat)
							a[3] += V(
								clamp(air.X, -0.5, 0.5),
								clamp(air.Y, -0.4, 0.4),
								clamp(air.Z, -0.3, 0.6)
							)
							local bow = Blaze.bow(a[1], a[2], a[3])
							local face = BACK:Lerp(BEHIND, clamp(flat, 0, 1))
							own.face = function(): Vector3
								return face
							end
							local wild = (0.1 + 0.06 * grow) * (1 - 0.35 * down)
							local beat = time * (4.6 + 2.2 * grow + 2.4 * flat) + order * 2.1
							own.at = function(t: number): Vector3
								-- The wave runs upwards and grows on its way.
								local u = math.max(t, 0)
								local much = wild * u * (0.45 + 0.75 * u)
								local off = sin(beat - u * 4.4) + 0.35 * sin(beat * 1.61 - u * 6.5 + order)
								local way = a[3] - a[1]
								local across = V(way.Y, -way.X, 0)
								across = if across.Magnitude > 0.2 then across.Unit else Vector3.xAxis
								return bow(t)
									+ across * (much * off)
									+ V(0, 0, much * 0.4 * sin(beat * 0.8 - u * 3))
							end
						end
						local now = Blaze.frame(own.at, own.face, STAND[i]) * rests[i]
						local p = points[i]
						return CFrame.new(-p) * now * CFrame.new(p)
					end,
				})
				local shape = Blaze.make(w, {
					strokes = strokes,
					place = Blaze.place(at, facing, high),
					rings = if far then { 6, 3 } elseif k == 4 then { 12, 6 } else { 10, 6 },
					thick = if k == 4 then 0.13 else 0.105,
					colour = fire,
					calm = if k == 4 then { 0, 0.55 } else { 0.6, 0.6 },
				})
				Blaze.paint(w, shape, strokes, layers)
				w:Put(shape, {
					name = "flame" .. k,
					finish = "shine",
					tones = false,
					far = true,
					line = if far then 0.024 else 0.032,
					thin = if far then false else 0.7,
					bind = Blaze.bind(at, STAND, chain.bones),
				})
			end
		end

		-- ── Sparks: they rise beside her right side, burst, and begin again in the fire ──
		local MANY = 6
		local from = V(0.62, 2.62, 0.62)
		local points = {}
		for i = 1, MANY + 1 do
			points[i] = from + V(0.1 * i, 0.3 * i, 0)
		end
		local none = {}
		for i = 1, MANY do
			none[i] = 0
		end
		local chain = w:Chain({
			name = "sparks",
			kind = "own",
			above = "waist",
			points = points,
			from = none,
			move = function(i: number, s: any): CFrame
				local grow, flat, down = mood(s, 8)
				local pace = 0.42 + 0.3 * grow + 0.35 * flat
				local own = s.own
				if i == 1 then
					own.time = (own.time or 0) + s.dt * pace
				end
				local t = (own.time * (0.8 + 0.13 * (i % 4)) + i * 0.618) % 1
				local high = 1.1 + 0.9 * grow + 0.12 * (i % 2)
				local up = V(1.25 + 0.16 * (i % 3), high, 0.35)
				local back = V(1.7 + 0.25 * (i % 3), -0.9, 1.6)
				local steep = V(0.35 + 0.1 * (i % 3), -1.9, 1.9)
				local way = up:Lerp(back, clamp(flat, 0, 1)):Lerp(steep, clamp(down, 0, 1))
				-- First out of the fire, then up.
				local along = V(way.X * math.sqrt(t), way.Y * t, way.Z * t)
				local turn = t * 7 + i * 1.9
				-- (It lies in the way it flies; where it begins and where it burns out nobody sees it: it is inside the fire, then tiny.)
				local place = from + along + V((0.1 + 0.05 * (i % 3)) * sin(turn), 0, 0.05 * math.cos(turn))
				return CFrame.new(place) * Move.turn(0, 0, 28 * math.cos(turn)) * CFrame.new(-points[i])
			end,
		})
		for i = 1, MANY do
			if far and i % 2 == 0 then
				continue
			end
			-- A splinter of fire: pointed above and below, fat a little under its middle.
			local r = 0.06 + 0.035 * ((i * 5) % MANY) / (MANY - 1)
			local ball = w.Loft.make({
				{ -1.5 * r, 0.004 },
				{ -0.5 * r, r },
				{ 0.4 * r, r * 0.72 },
				{ 2.9 * r, 0.004 },
			}, {
				sides = if far then 4 else 6,
				bottom = false,
				top = false,
				crisp = 180,
				colour = if i % 3 == 0 then light else core,
			})
			local bone = chain.bones[i]
			w:Put(w.Shape.new():Add(ball, CFrame.new(points[i])), {
				name = "spark",
				finish = "shine",
				tones = false,
				far = true,
				line = 0.02,
				thin = false,
				bind = function(_, _, _, out)
					out[1], out[2] = bone, 1
					return 1
				end,
			})
		end
		w.ink = ink
	end,
}

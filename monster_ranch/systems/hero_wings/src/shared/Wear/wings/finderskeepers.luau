--!native
--[[
	Finders Keepers: five balloons that somebody let go of, on their strings, and all five strings are knotted to the back of her gown: a
	heart, a star, a fish that has taken offence, a moon asleep, a cat's head. On the ground they stand over her shoulders, bump into each
	other and look around; in the air they spread to both sides, and every stroke is all of them pulling. Faces before and behind.
	Page: design/hero/lands/foil.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Foil = require(HeroWear.Build.Foil)

local V = Vector3.new
local abs, clamp, sin, cos, sqrt, rad = math.abs, math.clamp, math.sin, math.cos, math.sqrt, math.rad

local KNOT = V(0, 2.32, 0.52)

-- rest = where it stands, fly = where it pulls in the flight, dive = there when she falls; lean = degrees it hangs askew.
local LIST = {
	{
		id = "cat",
		rest = V(0.12, 3.0, 1.45),
		fly = V(0, 2.75, 2.0),
		dive = V(0, 1.7, 2.5),
		lean = 7,
		string = 0,
	},
	{
		id = "heart",
		rest = V(-1.55, 4.35, 1.15),
		fly = V(-1.5, 3.35, 1.4),
		dive = V(-0.75, 2.6, 2.4),
		lean = 14,
		string = 0.12,
	},
	{
		id = "star",
		rest = V(1.72, 4.05, 1.12),
		fly = V(1.55, 3.25, 1.4),
		dive = V(0.75, 2.3, 2.5),
		lean = -12,
		string = -0.14,
	},
	{
		id = "fish",
		rest = V(-2.05, 3.05, 1.2),
		fly = V(-2.75, 2.75, 1.15),
		dive = V(-0.9, 1.4, 2.7),
		lean = 6,
		string = 0.1,
	},
	{
		id = "moon",
		rest = V(2.1, 2.85, 1.2),
		fly = V(2.75, 2.65, 1.15),
		dive = V(0.95, 1.2, 2.7),
		lean = -8,
		string = -0.1,
	},
}

-- ── Faces: fields on the plain of the balloon, u to the right of whoever looks, v up ──
type Field = (number, number) -> number
local function dot(x: number, y: number, a: number, b: number): Field
	return function(u, v)
		return (1 - sqrt(((u - x) / a) ^ 2 + ((v - y) / b) ^ 2)) * math.min(a, b)
	end
end
local function arc(x: number, y: number, half: number, bend: number, thick: number): Field
	return function(u, v)
		local p = (u - x) / half
		return if abs(p) > 1.05 then -0.1 else thick - abs(v - y - bend * (p * p - 0.5))
	end
end
local function any(...: Field): Field
	local all = { ... }
	return function(u, v)
		local best = -1
		for _, f in all do
			best = math.max(best, f(u, v))
		end
		return best
	end
end

return {
	id = "finderskeepers",
	slot = "wings",
	name = "Finders Keepers",
	set = "dontletgo",
	tier = 5,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Colour.mix
		local far, ink = w.far, w.ink

		-- ── How they move: each on its own string, each a little later than the one before ──
		local points, from = {}, {}
		for i, one in LIST do
			points[i], from[i] = one.rest, 0
		end
		points[#LIST + 1] = LIST[#LIST].rest + V(0, 0.4, 0)
		local chain = w:Chain({
			name = "balloons",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local one = LIST[i]
				local own, dt, t = s.own, s.dt, s.time + i * 1.7
				local flat = Move.spring(own, "flat" .. i, s.flat, 5.5 - i * 0.3, 0.55, dt)
				local dive =
					Move.spring(own, "dive" .. i, clamp((s.sweep - 26) / 16, 0, 1) * s.flat, 5, 0.6, dt)
				local k = if one.rest.X > 0.5 then 1 elseif one.rest.X < -0.5 then -1 else 0
				local goal = one.rest:Lerp(one.fly, clamp(flat, 0, 1.1)):Lerp(one.dive, clamp(dive, 0, 1.05))
				-- Every stroke is a pull: outwards and up, the outer ones a beat later.
				local pull = Move.beat(s.phase - (if abs(one.rest.X) > 1.9 then 0.9 else 0.3))
					* s.beat
					/ 24
					* s.flat
					* (1 - dive)
				goal += V(k * 0.2 * pull, 0.1 * pull, 0.34 * pull)
				-- What she does they do later; there is only air in them, so they overshoot far and come back slowly.
				local away = V(
					clamp(s.air.X * 0.055 - s.jolt.X * 0.004 + s.turn * 0.004, -0.75, 0.75),
					clamp(s.air.Y * 0.03 - s.jolt.Y * 0.0035, -0.6, 0.5),
					clamp(s.air.Z * 0.05 - s.jolt.Z * 0.004, -0.35, 0.9)
				) * (1 - 0.55 * s.flat)
				goal += away + V(0.07 * sin(t * 0.9), 0.09 * sin(t * 1.25), 0.06 * sin(t * 0.7))
				local quick = 6.2 - i * 0.35
				local x = Move.spring(own, "x" .. i, goal.X, quick, 0.24, dt)
				local y = Move.spring(own, "y" .. i, goal.Y, quick, 0.24, dt)
				local z = Move.spring(own, "z" .. i, goal.Z, quick, 0.24, dt)
				-- It turns to and fro on its string and leans away from where it is drawn; in the air it stands
				-- upright behind her, though she lies, and its face looks at whoever follows.
				local look = (13 * sin(t * 0.55) + 6 * sin(t * 1.3)) * (1 - 0.5 * s.flat)
				local lean = one.lean * (0.6 + 0.4 * sin(t * 0.8)) - (x - goal.X) * 24
				-- (It turns about its own middle: what is told here begins at its point.)
				return CFrame.new(V(x, y, z) - points[i])
					* Move.turn(56 * flat * (1 - dive) + 74 * dive, look, lean)
			end,
		})
		local home = w.Figure.bind("waist"):Inverse()
		local function put(shape: any, name: string, i: number, place: CFrame, line: number)
			w:Put(shape, {
				name = name,
				on = "waist",
				at = home * CFrame.new(points[i]) * place,
				bind = w.Hair.pin(chain, i),
				line = line,
				thin = false,
				tones = false,
				far = true,
			})
		end
		-- Drawn on both sides, so that nobody is behind it.
		local function draw(shape: any, field: Field, colour: number)
			w.Cut.split(shape, function(x: number, y: number, z: number): number
				return field(if z > 0 then x else -x, y)
			end, colour)
		end
		local white = 0xFFFFFF
		local silver = mix(c.metal, white, 0.25)

		local function pillow(
			outline: (number) -> number,
			size: number,
			thick: number,
			colour: number,
			o: any?
		): any
			local m = o or {}
			return Foil.pillow(w, outline, thick, {
				size = size,
				many = m.many or 26,
				few = m.few or 9,
				colour = colour,
				edge = mix(colour, white, 0.45),
				weld = 0.05,
				step = 0.15,
				reach = 0.075,
				turn = m.turn,
				from = m.from,
			})
		end

		-- The heart: it is glad that somebody came.
		local heart = pillow(Foil.heart, 0.6, 0.25, c.main, { many = 28, few = 12 })
		if not far then
			draw(
				heart,
				any(
					dot(-0.17, 0.08, 0.055, 0.085),
					dot(0.17, 0.08, 0.055, 0.085),
					arc(0, -0.09, 0.11, 0.09, 0.02)
				),
				ink
			)
			draw(heart, any(dot(-0.155, 0.11, 0.02, 0.026), dot(0.185, 0.11, 0.02, 0.026)), white)
		end
		put(heart, "heart", 2, CFrame.identity, 0.036)

		-- The star: wide awake, one tooth.
		local star = pillow(Foil.star(5, 0.44), 0.72, 0.24, c.second, { many = 30, few = 10 })
		if not far then
			draw(star, any(dot(-0.13, 0.06, 0.07, 0.09), dot(0.13, 0.06, 0.07, 0.09)), white)
			draw(
				star,
				any(
					dot(-0.12, 0.05, 0.036, 0.05),
					dot(0.14, 0.05, 0.036, 0.05),
					arc(0, -0.13, 0.13, 0.08, 0.02)
				),
				ink
			)
		end
		put(star, "star", 3, CFrame.identity, 0.036)

		-- The fish: it looks away. It was won in a lottery and forgotten on a bench.
		local fish = pillow(function(a: number): number
			local s, k = sin(a), cos(a)
			return 1 / sqrt((k / 1) ^ 2 + (s / 0.68) ^ 2)
		end, 0.54, 0.24, c.accent, { many = 24, few = 9 })
		local tail = pillow(Foil.heart, 0.29, 0.1, mix(c.accent, c.glow, 0.35), { many = 16, few = 8 })
		if not far then
			draw(fish, dot(-0.23, 0.07, 0.115, 0.125), white)
			-- Scales: three rows of bows.
			draw(fish, function(u: number, v: number): number
				if u < 0.02 or u > 0.4 or abs(v) > 0.26 then
					return -0.1
				end
				local row = math.floor(u / 0.13)
				local p = ((v / 0.15 + 0.5 * (row % 2)) % 1 - 0.5) * 0.15
				return 0.011 - abs((u - row * 0.13) - 0.03 - (0.07 - 14 * p * p))
			end, mix(c.accent, ink, 0.55))
			draw(
				fish,
				any(
					dot(-0.27, 0.06, 0.055, 0.07),
					-- One brow, down; a mouth that turns down.
					function(u: number, v: number): number
						return if u < -0.37 or u > -0.1
							then -0.1
							else 0.024 - abs(v - 0.19 - (u + 0.23) * 0.5)
					end,
					arc(-0.36, -0.14, 0.085, -0.09, 0.02)
				),
				ink
			)
		end
		put(fish, "fish", 4, CFrame.identity, 0.036)
		-- (Both sides are the same fish: its tail is where its nose is not, seen from either.)
		put(tail, "tail", 4, CFrame.new(0.68, 0.02, 0) * CFrame.Angles(0, 0, rad(90)), 0.03)

		-- The moon: asleep, with a nightcap of its own shadow.
		local moon = pillow(Foil.round, 0.47, 0.25, silver, { many = 24, few = 10 })
		draw(moon, function(u: number, v: number): number
			return sqrt((u - 0.27) ^ 2 + (v - 0.13) ^ 2) * -1 + 0.4
		end, mix(c.accent, ink, 0.42))
		if not far then
			draw(
				moon,
				any(
					arc(-0.2, 0.0, 0.085, 0.07, 0.02),
					arc(-0.17, -0.2, 0.05, 0.035, 0.017),
					dot(-0.33, -0.12, 0.05, 0.03)
				),
				ink
			)
			draw(
				moon,
				any(
					dot(0.2, 0.18, 0.034, 0.034),
					dot(0.33, 0.02, 0.024, 0.024),
					dot(0.13, 0.34, 0.022, 0.022)
				),
				c.second
			)
		end
		put(moon, "moon", 5, CFrame.identity, 0.036)

		-- The cat: it belongs to nobody, and it is the one on the shortest string.
		local cat = pillow(Foil.cat, 0.56, 0.27, mix(c.main, c.second, 0.62), { many = 30, few = 12 })
		if not far then
			draw(
				cat,
				any(dot(-0.17, 0.03, 0.07, 0.095), dot(0.17, 0.03, 0.07, 0.095), dot(0, -0.09, 0.035, 0.024)),
				ink
			)
			draw(cat, any(dot(-0.15, 0.07, 0.026, 0.034), dot(0.19, 0.07, 0.026, 0.034)), white)
			draw(
				cat,
				any(
					arc(-0.055, -0.135, 0.055, 0.045, 0.016),
					arc(0.055, -0.135, 0.055, 0.045, 0.016),
					function(u: number, v: number): number
						-- Whiskers, two on each side; three stripes on the brow.
						local p = abs(u)
						local hair = if p < 0.24 or p > 0.42
							then -0.1
							else 0.012 - math.min(
								abs(v + 0.05 - (p - 0.24) * 0.15),
								abs(v + 0.13 + (p - 0.24) * 0.12)
							)
						local brow = if v < 0.24 or v > 0.24 + 0.13 - 0.6 * p
							then -0.1
							else 0.017 - math.min(p, abs(p - 0.085))
						return math.max(hair, brow)
					end
				),
				ink
			)
		end
		put(cat, "cat", 1, CFrame.identity, 0.036)

		-- ── The strings ──
		local LOW = { cat = -0.52, heart = -0.7, star = -0.5, fish = -0.42, moon = -0.52 }
		for i, one in LIST do
			local to = points[i] + V(0, LOW[one.id], 0)
			local places = {}
			local n = if far then 3 else 7
			for k = 0, n do
				local u = k / n
				-- It hangs through a little and curls just under the balloon.
				places[k + 1] = KNOT:Lerp(to, u)
					+ V(one.string * sin(u * math.pi), 0, 0.05 * sin(u * math.pi * 3) * u)
			end
			local pin = w.Hair.pin(chain, i)
			local waist = w.Figure.INDEX.waist
			w:Put(Foil.thread(w, places, 0.018, mix(silver, white, 0.4)), {
				name = "string",
				bind = function(x: number, y: number, z: number, out: { number }): number
					local d = to - KNOT
					local u = clamp((V(x, y, z) - KNOT):Dot(d) / d:Dot(d), 0, 1)
					local many = pin(x, y, z, out)
					out[2] = u
					out[3], out[4] = waist, 1 - u
					return if many > 0 then 2 else 0
				end,
				home = "waist",
				line = if far then false else 0.016,
				thin = false,
				tones = false,
				far = true,
			})
			-- The neck of the balloon, tied off.
			if not far then
				put(
					w.Loft.make({
						{ -0.09, 0.055 },
						{ -0.03, 0.022 },
						{ 0.05, 0.05 },
					}, { sides = 6, crisp = 180, colour = mix(silver, white, 0.2) }),
					"neck",
					i,
					CFrame.new(0, LOW[one.id] + 0.02, 0),
					0.022
				)
			end
		end
		-- All five are knotted here.
		local bow = w.Skin.over(
			w.Field.egg(KNOT.X, KNOT.Y, KNOT.Z + 0.02, 0.13, 0.1, 0.09),
			{ -0.2, KNOT.Y - 0.18, KNOT.Z - 0.14, 0.2, KNOT.Y + 0.18, KNOT.Z + 0.18 },
			if far then 0.14 else 0.085,
			{ colour = c.second }
		)
		w:Put(bow, { name = "knot", bind = "body", line = 0.026, tones = false, far = true })
	end,
}

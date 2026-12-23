--!native
--[[
	Five Little Lights: no wings, five small candle flames in an arc behind the shoulders. They burn one after the other as if
	a breath went through them. In the flight they spread like the tips of two wings and pulse with the stroke, their fire
	streams after them; in a dive they run in a line behind her.
]]
local Build = script.Parent.Parent.Parent.Build
local Flame = require(Build.Flame)
local Tint = require(Build.Tint)

local V = Vector3.new

-- x, y, z, high; from her left to her right.
local PLACES = {
	V(-1.74, 3.92, 1.28),
	V(-1.24, 3.42, 1.16),
	V(0, 2.84, 1.2),
	V(1.24, 3.42, 1.16),
	V(1.74, 3.92, 1.28),
}
local HIGH = { 0.55, 0.49, 0.45, 0.49, 0.55 }
-- In the flight they are a crown of fire that opens and closes with the stroke; in a dive an arc over her feet.
local FLY =
	{ V(-2.4, 2.75, 0.9), V(-1.62, 2.35, 1.2), V(0, 1.75, 1.6), V(1.62, 2.35, 1.2), V(2.4, 2.75, 0.9) }
local DIVE =
	{ V(-1.6, 1.9, 1.05), V(-0.95, 1.5, 1.75), V(0, 1.3, 2.05), V(0.95, 1.5, 1.75), V(1.6, 1.9, 1.05) }
-- And where the fire points there: out and away from her back.
local POINT =
	{ V(-0.8, -0.12, 0.6), V(-0.5, -0.05, 0.85), V(0, 0, 1), V(0.5, -0.05, 0.85), V(0.8, -0.12, 0.6) }

return {
	id = "fivelights",
	slot = "wings",
	name = "Five Little Lights",
	set = "surge",
	tier = 3,
	channels = { "hair", "tip", "accent" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		-- The heart of a flame is always the lightest: of black hair it would be a hole.
		local light = if Tint.bright(c.hair) > 0.5 then c.hair else mix(c.accent, 0xFFFFFF, 0.6)
		local core, middle = mix(light, 0xFFFFFF, 0.3), mix(c.accent, light, 0.25)
		local points, from = {}, {}
		for i, p in PLACES do
			points[i * 2 - 1], points[i * 2] = p, p + V(0, HIGH[i] * 0.22, 0)
			from[i * 2 - 1], from[i * 2] = 0, i * 2 - 1
		end
		table.insert(points, PLACES[5] + V(0, 1, 0))
		local chain = w:Chain({
			name = "lights",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(bone: number, s: any): CFrame
				local i = (bone + 1) // 2
				local side = math.sign(i - 3)
				if bone % 2 == 0 then
					-- The tip: it flickers, lags behind when the light is carried off, and is drawn long by the air.
					local t = s.time * 5.2
					-- A breath goes through them, from the first to the last: each burns high, then low.
					local breath = math.sin(s.time * 1.7 - (i - 1) * 0.85) * (1 - 0.6 * s.flat)
					local long = HIGH[i]
						* (0.07 * Move.wave(t * 0.9, i + 3) + 0.02 * s.speed * s.flat + 0.24 * breath)
					return CFrame.new(0, long, 0)
						* Move.turn(13 * Move.wave(t * 1.1, i), 0, 15 * Move.wave(t, i + 7) - 0.03 * s.turn)
				end
				local own, dt = s.own, s.dt
				local rest = PLACES[i]
				-- How much of the flight, and of the dive, there is.
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
				local goal = rest:Lerp(FLY[i], s.flat):Lerp(DIVE[i], dive)
				local late = math.abs(i - 3) * 0.55
				local stroke = Move.beat(s.phase - late) * s.beat / 24
				local breath = math.sin(s.time * 1.7 - (i - 1) * 0.85)
				goal += V(
					side * ((if math.abs(i - 3) == 2 then 0.36 else 0.1) * stroke * s.flat + 0.05 * s.open),
					0.09 * breath * (1 - 0.6 * s.flat),
					-0.38 * stroke * s.flat + 0.05 * math.sin(s.time * 1.1 + i)
				)
				goal += s.air * 0.006 - V(side * 0.0035 * s.turn, 0, 0)
				local quick = 9 - 1.3 * math.abs(i - 3)
				local off = V(
					Move.spring(own, i * 3, goal.X, quick, 0.55, dt),
					Move.spring(own, i * 3 + 1, goal.Y, quick, 0.5, dt),
					Move.spring(own, i * 3 + 2, goal.Z, quick, 0.55, dt)
				) - rest
				-- Fire goes up, and where the air takes it.
				local way = (s.high * 9 + s.air):Lerp(
					(POINT[i] + V(side * 0.35 * stroke, 0, 0)) * 9,
					math.min(1, s.flat * 1.2)
				)
				own.way = own.way or {}
				local seen = own.way[i]
				seen = if seen then seen:Lerp(way, 1 - math.exp(-dt * 7)) else way
				own.way[i] = seen
				return CFrame.new(off) * Move.to(seen)
			end,
		})
		for i, p in PLACES do
			local side = if i == 3 then 0.4 else math.sign(p.X)
			local high = HIGH[i] * (if w.awake then 1.35 else 1)
			local a, b = chain.bones[i * 2 - 1], chain.bones[i * 2]
			Flame.put(w, {
				at = p,
				high = high,
				wide = high * 0.78,
				lean = high * 0.13 * side,
				turn = if i == 3 then 20 else 0,
				rim = c.tip,
				middle = middle,
				core = core,
				seed = i * 1.9,
			}, {
				name = "light",
				finish = "shine",
				tones = false,
				line = 0.028,
				thin = 0.8,
				bind = function(_, y, _, out)
					-- Evenly, so that the air draws the whole drop long, not only its tip.
					local s = math.clamp((y - p.Y) / high + 0.33, 0, 1)
					out[1], out[2], out[3], out[4] = a, 1 - s, b, s
					return 2
				end,
			})
		end
	end,
}

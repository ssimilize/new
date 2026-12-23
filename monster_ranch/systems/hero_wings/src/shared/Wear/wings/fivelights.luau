--!native
--[[
	Wish Lights: no wings, six small candle flames, three on each side, going up and out from the shoulders. They burn one
	after the other as if a breath went through them. In the flight they spread like the tips of two wings and pulse with the
	stroke, their fire streams after them; in a dive they run in an arc behind her.
]]
local Build = script.Parent.Parent.Parent.Build
local Flame = require(Build.Flame)
local Tint = require(Build.Tint)

local V = Vector3.new

-- Of her right side, from her shoulder outwards: where they stand, how high they burn; where they are in the flight, a crown
-- of fire that opens and closes with the stroke; in a dive, an arc over her feet; and where the fire points there.
local PLACES = { V(1.04, 3.12, 0.85), V(1.42, 3.44, 1.1), V(1.76, 3.86, 1.35) }
local HIGH = { 0.42, 0.46, 0.5 }
local FLY = { V(1.02, 2.02, 1.5), V(1.76, 2.42, 1.15), V(2.46, 2.82, 0.88) }
local DIVE = { V(0.45, 1.34, 2.0), V(1.08, 1.58, 1.65), V(1.64, 1.95, 1.05) }
local POINT = { V(0.25, 0, 1), V(0.5, -0.05, 0.85), V(0.8, -0.12, 0.6) }

local function flip(v: Vector3, side: number): Vector3
	return V(v.X * side, v.Y, v.Z)
end

return {
	id = "fivelights",
	slot = "wings",
	name = "Wish Lights",
	set = "surge",
	tier = 3,
	channels = { "hair", "tip", "accent" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		-- The heart of a flame is always the lightest: of black hair it would be a hole.
		local light = if Tint.bright(c.hair) > 0.5 then c.hair else mix(c.accent, 0xFFFFFF, 0.6)
		local core, middle = mix(light, 0xFFFFFF, 0.1), mix(c.accent, light, 0.3)
		-- One to three on her right, four to six on her left.
		local points, from = {}, {}
		for i = 1, 6 do
			local p = flip(PLACES[(i - 1) % 3 + 1], if i > 3 then -1 else 1)
			points[i * 2 - 1], points[i * 2] = p, p + V(0, HIGH[(i - 1) % 3 + 1] * 0.22, 0)
			from[i * 2 - 1], from[i * 2] = 0, i * 2 - 1
		end
		table.insert(points, points[11] + V(0, 1, 0))
		local chain = w:Chain({
			name = "lights",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(bone: number, s: any): CFrame
				local i = (bone + 1) // 2
				local k, side = (i - 1) % 3 + 1, if i > 3 then -1 else 1
				-- From the outermost on her left to the outermost on her right.
				local order = if side < 0 then 3 - k else 2 + k
				if bone % 2 == 0 then
					-- The tip: it flickers, lags behind when the light is carried off, and is drawn long by the air.
					local t = s.time * 5.2
					-- A breath goes through them, from the first to the last: each burns high, then low.
					local breath = math.sin(s.time * 1.7 - order * 0.75) * (1 - 0.6 * s.flat)
					local long = HIGH[k]
						* (0.07 * Move.wave(t * 0.9, i + 3) + 0.02 * s.speed * s.flat + 0.24 * breath)
					return CFrame.new(0, long, 0)
						* Move.turn(13 * Move.wave(t * 1.1, i), 0, 15 * Move.wave(t, i + 7) - 0.03 * s.turn)
				end
				local own, dt = s.own, s.dt
				local rest = flip(PLACES[k], side)
				-- How much of the flight, and of the dive, there is.
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
				local goal = rest:Lerp(flip(FLY[k], side), s.flat):Lerp(flip(DIVE[k], side), dive)
				local late = (k - 1) * 0.5
				local stroke = Move.beat(s.phase - late) * s.beat / 24
				local breath = math.sin(s.time * 1.7 - order * 0.75)
				goal += V(
					side * (0.12 * k * stroke * s.flat + 0.05 * s.open),
					0.09 * breath * (1 - 0.6 * s.flat),
					-0.38 * stroke * s.flat + 0.05 * math.sin(s.time * 1.1 + i)
				)
				goal += s.air * 0.006 - V(side * 0.0035 * s.turn, 0, 0)
				local quick = 9 - 1.1 * (k - 1)
				local off = V(
					Move.spring(own, i * 3, goal.X, quick, 0.55, dt),
					Move.spring(own, i * 3 + 1, goal.Y, quick, 0.5, dt),
					Move.spring(own, i * 3 + 2, goal.Z, quick, 0.55, dt)
				) - rest
				-- Fire goes up, and where the air takes it.
				local way = (s.high * 9 + s.air):Lerp(
					(flip(POINT[k], side) + V(side * 0.35 * stroke, 0, 0)) * 9,
					math.min(1, s.flat * 1.2)
				)
				own.way = own.way or {}
				local seen = own.way[i]
				seen = if seen then seen:Lerp(way, 1 - math.exp(-dt * 7)) else way
				own.way[i] = seen
				return CFrame.new(off) * Move.to(seen)
			end,
		})
		for i = 1, 6 do
			local side, p = if i > 3 then -1 else 1, points[i * 2 - 1]
			local high = HIGH[(i - 1) % 3 + 1] * (if w.awake then 1.35 else 1)
			local a, b = chain.bones[i * 2 - 1], chain.bones[i * 2]
			Flame.put(w, {
				at = p,
				high = high,
				wide = high * 0.78,
				lean = high * 0.13 * side,
				rim = c.tip,
				middle = middle,
				core = core,
				full = true,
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

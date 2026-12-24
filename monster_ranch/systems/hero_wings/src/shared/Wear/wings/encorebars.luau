--!native
--[[
	Encore: four bars of light on each side, as on a mixing desk. They dance to a song only she hears, softly while she stands.
	In the flight they turn over one after the other into two fans, and every stroke is a loud note that runs from the inside
	to the outside. In a dive the fans close and all bars stand at the top.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)

local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

-- On her right side, from the inside to the outside: the foot of the bar and how high it is.
local FOOT = { V(1.0, 2.1, 0.62), V(1.28, 2.16, 0.7), V(1.56, 2.24, 0.78), V(1.84, 2.33, 0.86) }
local HIGH = { 0.76, 0.86, 0.95, 1.05 }
-- In the flight: where the foot is, how far the bar leans outwards from her back, how long it is.
local FLY = { { 0.44, 1.05, 16 }, { 0.68, 0.96, 40 }, { 0.88, 0.76, 63 }, { 1.02, 0.48, 86 } }
local LONG = { 1.3, 1.65, 1.9, 1.98 }

-- The song: a drum twice a second and a voice for every bar. The same on every screen.
local function level(t: number, i: number, wave: any): number
	local beat = t * 2.1
	local drum = math.exp(-4.5 * (beat % 1)) * (0.6 + 0.4 * sin(i * 2.1 + math.floor(beat) * 1.7))
	return math.clamp(0.22 + 0.5 * drum + 0.42 * (0.5 + 0.6 * wave(t * 4.2, i * 1.3)), 0, 1)
end

return {
	id = "encorebars",
	slot = "wings",
	name = "Encore",
	set = "encore",
	tier = 3,
	channels = { "glow", "accent", "second" },
	make = function(w)
		local c, mix, Move, soft = w.colours, w.Shape.Colour.mix, w.Move, w.Bind.soft
		-- Two lights mixed go grey: brought back to full colour and made light again.
		local function pure(colour: number, light: number): number
			return mix(w.Shape.Colour.rich(colour, 0.7), 0xFFFFFF, light)
		end
		-- From the light of her music over blue and violet to the colour of the star on her cheek.
		local TONES = {
			pure(mix(c.glow, c.second, 0.3), 0.14),
			pure(mix(c.glow, c.second, 0.62), 0.3),
			pure(mix(c.accent, c.second, 0.55), 0.28),
			c.accent,
		}
		for side = 1, -1, -2 do
			local points, from = {}, {}
			for i, foot in FOOT do
				local p = foot * V(side, 1, 1)
				points[i * 2 - 1], points[i * 2] = p, p + V(0, HIGH[i], 0)
				from[i * 2 - 1], from[i * 2] = 0, i * 2 - 1
			end
			table.insert(points, V(2.1 * side, 4.5, 1.4))
			local chain = w:Chain({
				name = "bars",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(bone: number, s: any): CFrame
					local own, dt, k = s.own, s.dt, s.side
					local i = (bone + 1) // 2
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
					-- One after the other, the inner one first.
					local fly = Move.spring(own, i, s.flat, 13 - 1.5 * i, 0.5, dt)
					local shut = Move.spring(own, i + 10, dive, 11, 0.7, dt)
					if bone % 2 == 0 then
						local loud = level(s.time, i, Move.wave)
						local note = math.max(0, Move.beat(s.phase - 0.45 * i)) * s.beat / 24
						local rest = HIGH[i] * (0.7 + 0.5 * loud) + 0.1 * s.open
						local wide = LONG[i] * (0.62 + 0.3 * loud + 0.42 * note) * (1 - 0.18 * shut)
							+ 0.35 * shut
						return CFrame.new(0, rest + (wide - rest) * math.clamp(fly, 0, 1.1) - HIGH[i], 0)
					end
					local at, one = FOOT[i], FLY[i]
					local stroke = Move.beat(s.phase - 0.2 * i) * s.beat / 24
					local lean = one[3] * (1 - 0.42 * shut) + 7 * stroke
					local foot = V(one[1], 2.5 - 0.1 * i, one[2])
					local way = V(sin(rad(lean)), 0.1, cos(rad(lean)))
					local float = V(0, 0.035 * sin(s.time * 1.6 - i * 0.7), 0)
					local off = (foot - at) * fly
						+ float * (1 - s.flat)
						- V(0.004 * s.turn * k * (i / #FOOT), 0, 0)
					way = V(0.03 * i * s.open, 1, 0.05 * i * s.open):Lerp(way, math.clamp(fly, 0, 1.15))
					return CFrame.new(off.X * k, off.Y, off.Z) * Move.to(V(way.X * k, way.Y, way.Z))
				end,
			})
			for i, foot in FOOT do
				local p, high = foot * V(side, 1, 1), HIGH[i]
				local colour = TONES[i]
				local light = mix(colour, 0xFFFFFF, 0.24)
				local a, b = chain.bones[i * 2 - 1], chain.bones[i * 2]
				w:Put(
					Sweep.make({
						path = { p, p + V(0, high, 0) },
						wide = 0.118,
						deep = 0.08,
						sides = if w.far then 6 else 12,
						rings = if w.far then 5 else 9,
						colour = function(t)
							return mix(colour, light, soft(0.45, 1, t))
						end,
					}),
					{
						name = "bar",
						finish = "shine",
						tones = false,
						line = 0.03,
						thin = false,
						far = true,
						bind = function(_, y, _, out)
							local s = soft(0.25, 0.75, (y - p.Y) / high)
							out[1], out[2], out[3], out[4] = a, 1 - s, b, s
							return 2
						end,
					}
				)
			end
		end
	end,
}

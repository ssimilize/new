--!native
--[[
	Felt Plates: three round plates of stuffed felt in a row down her back, as large as cushions. They nod one after the other
	from the neck to the belt; in the flight a ripple runs through them with every stroke.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

-- foot, way it looks, how far it stands out, half its width, half its height
local PLATES = {
	{ V(0, 2.78, 0.42), V(0, 0.2, 1), 0.92, 0.35, 0.33 },
	{ V(0, 2.16, 0.52), V(0, 0.18, 1), 0.74, 0.34, 0.32 },
	{ V(0, 1.6, 0.6), V(0, 0.3, 1), 0.84, 0.32, 0.31 },
}

return {
	id = "softplates",
	slot = "pack",
	name = "Felt Plates",
	set = "tinyterror",
	tier = 2,
	channels = { "accent" },
	make = function(w)
		local c, Move = w.colours, w.Move
		Tint.paint(w)
		local points, from = {}, {}
		for n, one in PLATES do
			points[n], from[n] = one[1], 0
		end
		points[4] = PLATES[3][1] + PLATES[3][2]
		local chain = w:Chain({
			name = "plates",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local ripple = Move.beat(s.phase - i * 0.8) * s.beat / 24 * flat
				local nod = math.max(0, math.sin(t * 1.6 - i * 0.9)) * 5 * (1 - flat)
				local drop = Move.spring(own, i, math.clamp(s.jolt.Y * 0.09, -14, 16), 12, 0.16, dt)
				local side = Move.spring(own, i + 5, math.clamp(-s.turn * 0.08, -12, 12), 9, 0.2, dt)
				return Move.turn(-nod - drop - 13 * ripple - 10 * flat, side, 0)
			end,
		})
		for n, one in PLATES do
			local foot, way, high, half, tall = one[1], one[2].Unit, one[3], one[4], one[5]
			w:Put(
				Sweep.make({
					path = { foot, foot + way * high * 0.5, foot + way * high + V(0, 0.05, 0) },
					wide = { half * 0.92, half, half * 0.9, half * 0.6 },
					deep = { tall * 0.92, tall, tall * 0.82, tall * 0.42 },
					out = Vector3.yAxis,
					sides = if w.far then 8 else 14,
					rings = if w.far then 5 else 8,
					ends = { 0, 1 },
					colour = c.accent,
				}),
				{
					name = "plate",
					finish = "matt",
					thin = if w.far then false else 0.4,
					tones = { level = -0.12, depth = 0.7 },
					bind = w.Bind.bone(chain.bones[n]),
					far = true,
				}
			)
		end
	end,
}

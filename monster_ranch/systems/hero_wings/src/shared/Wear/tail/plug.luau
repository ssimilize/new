--!native
--[[
	Unplugged: a black cable for a tail, a round plug at its end. It swings like something heavy on a string, long after she
	has stopped; in the flight it is dragged behind and wags against every turn.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

local PATH = {
	V(0, 1.82, 0.46),
	V(-0.06, 1.7, 0.82),
	V(-0.3, 1.38, 1.04),
	V(-0.56, 1.06, 1.1),
	V(-0.68, 0.84, 1.1),
}
local PLUG = V(-0.7, 0.62, 1.1)

return {
	id = "plug",
	slot = "tail",
	name = "Unplugged",
	set = "streamcat",
	tier = 2,
	channels = { "metal", "main", "second", "accent" },
	make = function(w)
		local c, Move = w.colours, w.Move
		Tint.paint(w)
		-- A dark plug on dark trousers would be gone.
		local body = if Tint.bright(c.main) < 0.2 then c.accent else c.main
		local points = { PATH[1], PATH[2], PATH[3], PATH[4], PATH[5], PLUG - V(0.02, 0.4, 0) }
		local chain = w:Chain({
			name = "cable",
			kind = "own",
			above = "waist",
			points = points,
			move = function(i: number, s: any): CFrame
				local own, t, flat, dt = s.own, s.time, s.flat, s.dt
				-- A weight on a string: it swings long.
				local side =
					Move.spring(own, "side", math.clamp(-s.turn * 0.12 - s.air.X * 1.2, -20, 20), 5, 0.12, dt)
				local back = Move.spring(
					own,
					"back",
					math.clamp(s.speed * 1.1 * (1 - flat), 0, 22) + math.clamp(s.jolt.Y * 0.08, -16, 16),
					5.5,
					0.14,
					dt
				)
				local late = i * 0.5
				local stroke = Move.beat(s.phase - 0.8 - late) * s.beat / 24 * flat
				local idle = math.sin(t * 1.25 - late) * (1 + 0.9 * i) * (1 - 0.4 * flat)
				local tilt = Move.spring(own, "tilt", flat * -6, 7, 0.4, dt)
				return Move.turn(
					tilt - 0.75 * back - 6 * stroke,
					0,
					side * 0.8 + idle + (if i == 1 then 24 else 13) * flat
				)
			end,
		})
		local where =
			w.Bind.chain({ bones = chain.bones, points = points, above = w.Figure.INDEX.waist }, 0.1)
		w:Put(
			Sweep.make({
				path = PATH,
				wide = if w.far then 0.09 else 0.066,
				sides = if w.far then 4 else 8,
				rings = if w.far then 7 else 13,
				ends = { 1, 0 },
				colour = c.metal,
			}),
			{ name = "cable", finish = "satin", bind = where, far = true, tones = { shine = 0.4 } }
		)
		local last = w.Bind.bone(chain.bones[5])
		-- The plug: a round body, a flat face below, a grip ring.
		w:Put(
			w.Loft.make({
				{ PLUG.Y - 0.15, 0.25, 0.25, 0.25, PLUG.X, PLUG.Z },
				{ PLUG.Y - 0.1, 0.275, 0.275, 0.275, PLUG.X, PLUG.Z },
				{ PLUG.Y + 0.02, 0.265, 0.265, 0.265, PLUG.X, PLUG.Z },
				{ PLUG.Y + 0.13, 0.215, 0.215, 0.215, PLUG.X, PLUG.Z },
				{ PLUG.Y + 0.2, 0.13, 0.13, 0.13, PLUG.X, PLUG.Z },
				{ PLUG.Y + 0.29, 0.1, 0.1, 0.1, PLUG.X, PLUG.Z },
			}, { sides = if w.far then 7 else 14, colour = body, crisp = 50 }),
			{ name = "plug", finish = "satin", bind = last, far = true }
		)
		for side = 1, -1, -2 do
			local at = PLUG + V(0.1 * side, -0.13, 0)
			w:Put(
				Sweep.make({
					path = { at, at - V(0, 0.33, 0) },
					wide = 0.05,
					deep = 0.036,
					sides = if w.far then 4 else 7,
					rings = 4,
					ends = { 0, 1 },
					colour = c.second,
				}),
				{ name = "pin", finish = "gold", bind = last, line = 0.028, far = true }
			)
		end
	end,
}

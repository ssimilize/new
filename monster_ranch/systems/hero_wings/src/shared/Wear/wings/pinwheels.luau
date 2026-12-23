--!native
--[[
	Pinwheels: two paper windmills as large as her head on cords from her back. In every breeze they turn a little, unevenly.
	In the flight they swing round until they look back like two propellers and whirl, faster with every stroke; the dive makes
	them hum, close to her.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)

local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

local ROOT, HUB = V(0.34, 2.5, 0.62), V(1.62, 3.05, 1.12)
local TURN, LEAN = 25, 24 -- degrees its face looks to the outside, and up in front
local ROUND, TIP = 1, 1.36

return {
	id = "pinwheels",
	slot = "wings",
	name = "Pinwheels",
	set = "paperwind",
	tier = 3,
	channels = { "main", "tip", "accent", "metal" },
	make = function(w)
		local c, Move, soft = w.colours, w.Move, w.Bind.soft
		local chains = {}
		for side = 1, -1, -2 do
			local mirror = V(side, 1, 1)
			local axis = (CFrame.Angles(0, rad(TURN * side), 0) * CFrame.Angles(rad(LEAN), 0, 0)).ZVector
			chains[side] = w:Chain({
				name = "wheel",
				kind = "own",
				side = side,
				above = "waist",
				points = { ROOT * mirror, HUB * mirror, HUB * mirror + axis },
				-- Its light comes along the axle, or it would go round with the wheel.
				even = { V(0, 0.93, -0.36), -axis },
				move = function(i: number, s: any): CFrame
					local own, flat, dt, k = s.own, s.flat, s.dt, s.side
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local stroke = Move.beat(s.phase - 0.25) * s.beat / 24 * flat * (1 - dive)
					if i == 1 then
						-- The cord: swings out and back with the stroke, and hangs a little in the wind.
						local out = Move.spring(own, "out", -flat * (12 - 6 * dive) + s.open * 3, 9, 0.45, dt)
						local back =
							Move.spring(own, "back", flat * (6 + 20 * dive) - 17 * stroke, 13, 0.6, dt)
						local sag = Move.spring(
							own,
							"sag",
							math.clamp(s.jolt.Y * 0.05 + s.turn * 0.05 * k, -14, 14),
							10,
							0.25,
							dt
						)
						return Move.turn(0, -k * back, k * (sag - out + 1.6 * Move.wave(s.time * 0.8, k + 2)))
					end
					-- How fast it turns: a breeze, the way through the air, and a push with every stroke.
					local breeze = 34 + 46 * math.max(0, Move.wave(s.time * 0.55, k * 2 + 3) + 0.2)
					local goal = breeze + s.speed * 6 + flat * (180 + 330 * math.max(0, stroke) + 380 * dive)
					local rate = Move.spring(own, "rate", goal, 5, 1, dt)
					own.angle = ((own.angle or (if k > 0 then 0 else 40)) + rate * dt) % 360
					-- In the flight its face looks to who flies behind her.
					local tilt = Move.spring(own, "tilt", flat * (46 + 24 * dive), 9, 0.5, dt)
					local wide = Move.spring(own, "wide", flat * (0.85 - 0.35 * dive), 9, 0.5, dt)
					return CFrame.new(k * wide, -0.35 * wide, 0)
						* Move.turn(tilt, 0, 0)
						* CFrame.fromAxisAngle(axis, rad(own.angle) * k)
				end,
			})
		end

		-- ── One wheel, flat in its own plane, then set in place ──
		local place = CFrame.new(HUB) * CFrame.Angles(0, rad(TURN), 0) * CFrame.Angles(rad(LEAN), 0, 0)
		-- Paper that turns: every line from the hub is bent.
		local function swirl(r: number): number
			return 19 * (r / ROUND) ^ 1.3 - 19
		end
		local function polar(degrees: number, r: number, z: number): Vector3
			local turn = rad(degrees + swirl(r))
			return place * V(cos(turn) * r, sin(turn) * r, z)
		end
		local wheel = {
			name = "blade",
			pair = true,
			finish = "matt",
			bind = function(x, _, _, out)
				out[1], out[2] = chains[if x > 0 then 1 else -1].bones[2], 1
				return 1
			end,
		}
		-- Shade along the edge at `from` degrees, broader towards the outside: what the next field throws on this one.
		local back = place:Inverse()
		local function shade(from: number, way: number, near: number, more: number): any
			return function(x, y, z)
				local p = back * V(math.abs(x), y, z)
				local r = math.sqrt(p.X * p.X + p.Y * p.Y)
				local off = (math.deg(math.atan2(p.Y, p.X)) - swirl(r) - from) * way
				off = (off + 180) % 360 - 180
				return near + more * r - r * rad(off)
			end
		end
		local function put(shape: any, drawn: any)
			local new = table.clone(wheel)
			new.tones = { drawn = drawn, level = 0, shine = 0, depth = 0.6 }
			w:Put(shape, new)
		end
		local few = w.far
		for n = 0, 3 do
			local from = 176 + n * 90
			-- Paper folded over: a coloured field from the round corner out to the tip, puffed up where it is not creased.
			put(
				Leaf.make({
					at = function(u, v)
						local r = u * (ROUND + (TIP - ROUND) * v * u)
						return polar(from + 33 * v, r, 0)
					end,
					thick = function(u, v)
						return 0.085 + 0.16 * sin(math.min(1, u) * math.pi) ^ 0.7 * sin(math.pi * v) ^ 0.8
					end,
					cells = if few then { 3, 2 } else { 6, 3 },
					colour = if n % 2 == 0 then c.tip else c.accent,
				}),
				shade(from + 33, -1, 0.03, 0.13)
			)
			-- Its white inside: a round field up to the next one.
			put(
				Leaf.make({
					at = function(u, v)
						return polar(
							from - 57 * (1 - v),
							u * (0.8 + (ROUND - 0.8) * v + 0.1 * sin(v * math.pi)),
							0
						)
					end,
					thick = 0.025,
					cells = if few then { 2, 3 } else { 4, 6 },
					colour = c.main,
				}),
				shade(from - 57, 1, 0.02, 0.2)
			)
		end
		local knob = w.Shape.ball(V(0.3, 0.3, 0.36), if few then 1 else 3):Paint(c.metal)
		w:Put(w.Shape.new():Add(knob, place), {
			name = "knob",
			pair = true,
			finish = "satin",
			bind = wheel.bind,
			far = true,
		})

		-- ── The cord ──
		w:Put(
			Sweep.make({
				path = { ROOT + V(-0.1, 0, -0.25), ROOT, V(0.95, 2.52, 1.02), V(1.42, 2.78, 1.12), HUB },
				wide = 0.06,
				sides = 6,
				rings = 9,
				ends = { 0, 0 },
				colour = c.tip,
			}),
			{
				name = "cord",
				pair = true,
				bind = function(x, _, z, out)
					local own = soft(0.42, 0.75, z)
					local bones = chains[if x > 0 then 1 else -1].bones
					out[1], out[2], out[3], out[4] = w.Figure.INDEX.waist, 1 - own, bones[1], own
					return 2
				end,
			}
		)
	end,
}

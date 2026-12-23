--!native
--[[
	After Dark: a sign from a street that never sleeps, bent into two wings: five feathers of light in two colours and a star.
	One of the tubes flickers. By day they have a dark edge, at night they are the brightest thing in the sky.
]]
local Build = script.Parent.Parent.Parent.Build
local Panel = require(Build.Panel)
local Plane = require(Build.Plane)
local Sweep = require(Build.Sweep)

local V = Vector3.new

local ROOT = V(0.42, 2.72, 0.72)
-- Feathers: degrees, length, half width
local FEATHERS =
	{ { 44, 3.25, 0.26 }, { 24, 3.0, 0.27 }, { 4, 2.45, 0.25 }, { -17, 1.85, 0.22 }, { -42, 1.3, 0.19 } }

return {
	id = "afterdark",
	slot = "wings",
	name = "After Dark",
	tier = 4,
	channels = { "glow", "accent" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		local at, _, _, N = Plane.of(ROOT, V(1, 0.12, 0.46))
		local fly = Panel.fly(
			w,
			{ phase = 0, tilt = 58, spread = 4, up = -2, clap = 22, beat = 20, slow = 6, fold = 16, seed = 0 }
		)
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local points, from = { ROOT * flip }, { 0 }
			for n in FEATHERS do
				points[n + 1], from[n + 1] = (ROOT + V(0.05 * n, 0, 0.02 * n)) * flip, 1
			end
			table.insert(points, at(2, 0) * flip)
			chains[side] = w:Chain({
				name = "neon",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					if i == 1 then
						return fly(1, s)
					end
					local n = i - 1
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
					local strong = s.beat / 24 * s.flat * (1 - dive)
					local fan = (3 - n)
						* (5 * Move.beat(s.phase - 0.5 - 0.12 * n) * strong + 5 * s.flat - 10 * dive)
					-- The third one has a bad contact: it jerks.
					local turn = (s.time + 1) % 5
					local jerk = if n == 3 and turn < 0.5
						then (if math.sin(turn * 60) > 0.3 then 2.5 else 0)
						else 0
					return Plane.turn(N, s.side, fan + jerk + 1.4 * math.sin(s.time * 1.3 - n * 0.7))
				end,
			})
		end
		local function on(n: number): any
			return function(x, _, _, to)
				to[1], to[2] = chains[if x > 0 then 1 else -1].bones[n], 1
				return 1
			end
		end
		local function tube(
			points: { Vector3 },
			colour: number,
			bind: any,
			wide: number,
			shut: boolean,
			name: string
		)
			local usual = {
				path = points,
				wide = wide,
				out = N,
				sides = if w.far then 4 else 5,
				rings = if w.far then 9 else if shut then 22 else 5,
				ends = if shut then { 0, 0 } else { 1, 1 },
			}
			usual.colour = mix(colour, 0xFFFFFF, 0.12)
			w:Put(Sweep.make(usual), {
				name = name,
				pair = true,
				finish = "night",
				sheet = false,
				far = true,
				thin = if w.far then false else nil,
				line = if w.far then 0.03 else 0.05,
				bind = bind,
			})
			if not w.far then
				-- The gas inside: a white line on both faces.
				usual.wide, usual.deep = wide * 0.36, wide * 1.12
				usual.colour = mix(colour, 0xFFFFFF, 0.82)
				usual.sides = 3
				w:Put(Sweep.make(usual), { name = "gas", pair = true, finish = "glow", bind = bind })
			end
		end
		for n, one in FEATHERS do
			local a, long, half = math.rad(one[1]), one[2], one[3]
			local out = 0.05 * n - 0.1
			local function P(far: number, side: number): Vector3
				local x, y = math.cos(a) * far - math.sin(a) * side, math.sin(a) * far + math.cos(a) * side
				return at(x, y, out + 0.05 * far * far * 0.3)
			end
			local points = {
				P(0.3, 0),
				P(long * 0.36, half * 0.72),
				P(long * 0.7, half),
				P(long * 0.93, half * 0.66),
				P(long, 0),
				P(long * 0.93, -half * 0.66),
				P(long * 0.7, -half),
				P(long * 0.36, -half * 0.72),
				P(0.3, -0.005),
			}
			local colour = if n % 2 == 1 then c.glow else c.accent
			tube(points, colour, on(n + 1), 0.058, true, "tube")
			if n < 4 and not w.far then
				tube(
					{ P(long * 0.4, 0), P(long * 0.8, 0) },
					if n % 2 == 1 then c.accent else c.glow,
					on(n + 1),
					0.045,
					false,
					"quill"
				)
			end
		end
	end,
}

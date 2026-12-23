--!native
--[[
	Quarter Past: wings from a tower clock. The face shows a quarter past, six blades of brass stand around it like the hands
	of six more clocks, two wheels drive them, and everything moves in ticks, with a small bounce after each.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Panel = require(Build.Panel)
local Plane = require(Build.Plane)
local Puff = require(Build.Puff)

local V = Vector3.new

local ROOT = V(0.62, 2.78, 0.8)
local BLADES = { { 46, 3.0 }, { 28, 3.05 }, { 10, 2.7 }, { -8, 2.2 }, { -27, 1.7 }, { -47, 1.25 } }
local WHEELS = { { 0.86, -0.62, 0.4, 10 }, { 0.98, 1.06, 0.32, 8 } }

-- A step every `long` seconds, with a bounce: how many steps so far.
local function ticks(t: number, long: number): number
	local n = t / long
	local whole = n // 1
	local rest = (n - whole) * long
	return whole + 1 - math.exp(-rest * 16) * math.cos(rest * 42)
end

return {
	id = "quarterpast",
	slot = "wings",
	name = "Quarter Past",
	tier = 4,
	channels = { "metal", "accent", "second", "main" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		local at, A, B, N = Plane.of(ROOT, V(1, 0.14, 0.44))
		local brass = mix(c.metal, 0xE9B04A, 0.45)
		local deep = mix(brass, w.Cut.shade(brass, 1), 0.8)
		local fly = Panel.fly(
			w,
			{ phase = 0, tilt = 58, spread = 4, up = -3, clap = 20, beat = 22, slow = 3, fold = 16, seed = 0 }
		)
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local points, from = { ROOT * flip }, { 0 }
			for n in BLADES do
				points[n + 1], from[n + 1] = at(0, 0, -0.02 * n) * flip, 1
			end
			for _, one in WHEELS do
				table.insert(points, at(one[1], one[2], -0.12) * flip)
				table.insert(from, 1)
			end
			table.insert(points, at(2, 0) * flip)
			chains[side] = w:Chain({
				name = "clock",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					if i == 1 then
						return fly(1, s)
					end
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
					local strong = s.beat / 24 * s.flat * (1 - dive)
					if i > 7 then
						-- The wheels: one step a second, and quickly in the flight.
						s.own.run = (s.own.run or 0) + s.dt * s.flat * (90 + 200 * dive)
						return Plane.turn(
							N,
							s.side,
							(if i == 8 then -1 else 1.25) * (ticks(s.time, 1) * 18 + s.own.run)
						)
					end
					local n = i - 1
					-- The blades open and close by ticks, never softly.
					local step = ticks(s.time + n * 0.09, 1) % 4
					local wide = (if step < 2 then step else 4 - step) - 1
					local fan = (3 - n) * (2.2 * wide * (1 - s.flat) + 4 * s.flat - 8 * dive)
					return Plane.turn(
						N,
						s.side,
						fan + (3.5 - n) * 3.4 * Move.beat(s.phase - 0.5 - 0.1 * n) * strong
					)
				end,
			})
		end
		local function on(n: number): any
			return function(x, _, _, to)
				to[1], to[2] = chains[if x > 0 then 1 else -1].bones[n], 1
				return 1
			end
		end
		local function put(shape: any, name: string, bone: number, finish: string, far: boolean)
			w:Put(shape, {
				name = name,
				pair = true,
				finish = finish,
				far = far,
				thin = if w.far then false else nil,
				line = if w.far then 0.018 else 0.032,
				bind = on(bone),
				tones = if finish == "night" then nil else { depth = 0.5, level = 0 },
			})
		end
		for n, one in BLADES do
			local a, long = math.rad(one[1]), one[2]
			local x, y = math.cos(a), math.sin(a)
			local function P(far: number, side: number, out: number): Vector3
				return at(x * far - y * side, y * far + x * side, out + 0.02 * far * far)
			end
			local blade = Leaf.make({
				at = function(u, v)
					-- A hand of a clock: thin, a wide place before its end, a point.
					local half = if u < 0.62
						then 0.085 + 0.12 * (u / 0.62) ^ 1.5
						else 0.205 * ((1 - u) / 0.38) ^ 0.8
					return P(0.3 + (long - 0.3) * u, (v * 2 - 1) * half, -0.03 * n)
				end,
				cells = if w.far then { { 0, 0.62, 1 }, 1 } else { { 0, 0.3, 0.5, 0.62, 0.76, 0.9, 1 }, 2 },
				thick = if w.far then 0.09 else 0.06,
				colour = if n % 2 == 1 then brass else mix(brass, 0xFFF1C4, 0.4),
			})
			if not w.far then
				-- An eye cut in the wide place, filled with the second colour.
				local middle = P(0.3 + (long - 0.3) * 0.62, 0, 0)
				w.Cut.split(blade, function(px, py, pz)
					local d = V(px, py, pz) - middle
					local along = d:Dot(A) * x + d:Dot(B) * y
					local side = -d:Dot(A) * y + d:Dot(B) * x
					return 0.1 - math.sqrt((along * 0.5) ^ 2 + side * side)
				end, c.accent)
			end
			put(blade, "blade", n + 1, "gold", true)
		end
		for i, one in WHEELS do
			local wheel = Puff.make({
				line = w.Shape.Outline.gear(one[4], one[3], one[3] * 0.76),
				deep = 0.12,
				rim = 0.9,
				steps = if w.far then {} else { 0.45 },
				colour = deep,
			})
			if not w.far then
				w.Cut.split(wheel, function(px, py)
					local r = math.sqrt(px * px + py * py)
					return math.min(
						0.13 - math.abs(r - one[3] * 0.42),
						r - 0.09,
						0.03 + r * 0.3 - math.abs(math.sin(math.atan2(py, px) * 2)) * r * 0.42
					)
				end, mix(deep, 0x1E1420, 0.6))
			end
			put(Puff.at(wheel, Plane.frame(at(one[1], one[2], -0.12), A, B)), "wheel", 7 + i, "gold", i == 1)
		end
		-- The face: a rim of brass, cream, twelve strokes and two hands at a quarter past.
		local face = Puff.make({
			line = w.Shape.Outline.circle(0.5, if w.far then 8 else 22),
			deep = 0.24,
			rim = 0.7,
			steps = if w.far then {} else { 0.8 },
			colour = mix(c.second, 0xFFFFFF, 0.55),
		})
		if not w.far then
			local dark = mix(c.main, 0x1E1420, 0.6)
			w.Cut.split(face, function(px, py)
				return math.sqrt(px * px + py * py) - 0.4
			end, brass)
			w.Cut.split(face, function(px, py)
				local r = math.sqrt(px * px + py * py)
				local turn = math.atan2(py, px) / math.pi * 6 % 1
				local mark = math.min(0.028 - math.min(turn, 1 - turn) * 0.52 * r, r - 0.3, 0.37 - r)
				local long = math.min(0.024 - math.abs(py), px + 0.03, 0.29 - px)
				local short = math.min(0.03 - math.abs(px * 0.99 - py * 0.13), py + 0.03, 0.2 - py)
				return math.max(mark, long, short)
			end, dark)
		end
		put(Puff.at(face, Plane.frame(at(0.02, 0, 0.07), A, B)), "face", 1, "shine", true)
	end,
}

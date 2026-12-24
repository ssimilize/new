--!native
--[[
	Peacock of Glass: a fan of nine crystal feathers, pink and ice in turn, a cut stone at the end of each and a large one where
	they meet. Glass does not bend: every feather turns as a whole, about the stone on her back. Standing, a breath runs from the
	middle to both sides; in the flight the fan opens wide and beats softly, the outer feathers last; in a dive it closes to a
	train behind her.
]]
local Gem = require(script.Parent.Parent.Parent.Build.Gem)
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)

local V = Vector3.new
local rad, sin, abs, clamp = math.rad, math.sin, math.abs, math.clamp

local ROOT = V(0, 2.4, 0.5)
local LEAN = 33 -- degrees they stand back from her
-- degrees from upright, length, half as wide; from the middle to her right
local FEATHERS = {
	{ 0, 3.02, 0.41 },
	{ 27, 2.84, 0.4 },
	{ 56.5, 3.12, 0.41 },
	{ 77.5, 3.05, 0.36 },
	{ 96, 2.8, 0.355 },
}
-- share of the length, share of the width (and of the thickness: the end stays thick, the stone lies on it)
local LINE = {
	{ 0.05, 0.13 },
	{ 0.45, 0.6 },
	{ 0.78, 1 },
	{ 0.88, 0.93 },
	{ 0.955, 0.6, 0.88 },
}

-- Where a feather stands that leans back by `lean` and to her right by `turn` degrees.
local function frame(turn: number, lean: number): CFrame
	return CFrame.Angles(0, 0, rad(-turn)) * CFrame.Angles(rad(lean), 0, 0)
end

-- y along it, x across, +Z the side that looks back. light: the side the light falls on, 1 or -1.
local function feather(long: number, wide: number, light: number, tone: any, few: boolean): any
	local function build(grow: number): any
		local shape = Shape.new()
		local owner = shape:Part("ball")
		local rings = {}
		for r, one in LINE do
			if few and (r == 2 or r == 4) then
				continue
			end
			local y, half = one[1] * long, one[2] * wide + grow
			if r == 1 then
				y -= grow
			end
			local deep = 0.27 * (one[3] or one[2]) * wide + 0.015 + grow
			-- Around: the dark edge, over the back to the light edge, over the front home.
			local ring = {}
			local across = if grow > 0 or few
				then { { -1, 0 }, { -0.3, 1 }, { 0.36, 1 }, { 1, 0 }, { 0.36, -1 }, { -0.3, -1 } }
				else {
					{ -1, 0 },
					{ -0.34, 1 },
					{ 0.3, 0.98 },
					{ 0.48, 0.84 },
					{ 1, 0 },
					{ 0.48, -0.84 },
					{ 0.3, -0.98 },
					{ -0.34, -1 },
				}
			for i, p in across do
				ring[i] = shape:Vertex(p[1] * half * light, y, p[2] * deep)
			end
			table.insert(rings, ring)
		end
		local many = #rings[1]
		local faces = if many == 8
			then { tone.deep, tone.mid, tone.shine, tone.light, tone.light, tone.shine, tone.mid, tone.deep }
			else { tone.deep, tone.mid, tone.light, tone.light, tone.mid, tone.deep }
		local function triangle(a: number, b: number, d: number, colour: number)
			if light > 0 then
				shape:Triangle(a, b, d, colour, 0.9999, owner)
			else
				shape:Triangle(a, d, b, colour, 0.9999, owner)
			end
		end
		for r = 1, #rings - 1 do
			local p, q = rings[r], rings[r + 1]
			for i = 1, many do
				local k = i % many + 1
				triangle(p[i], p[k], q[k], faces[i])
				triangle(p[i], q[k], q[i], faces[i])
			end
		end
		local tip = shape:Vertex(0, long + grow * 1.2, 0)
		local last, first = rings[#rings], rings[1]
		for i = 1, many do
			triangle(last[i], last[i % many + 1], tip, faces[i])
		end
		for i = 2, many - 1 do
			triangle(first[1], first[i + 1], first[i], tone.deep)
		end
		shape:Touch()
		return shape
	end
	local shape = build(0)
	shape._hull = build
	return shape
end

return {
	id = "peacockfan",
	slot = "wings",
	name = "Peacock of Glass",
	set = "gemqueen",
	tier = 4,
	channels = { "glow", "accent", "metal", "main" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		local function glass(colour: number, dark: number): any
			return {
				shine = mix(colour, 0xFFFFFF, 0.66),
				light = mix(colour, 0xFFFFFF, 0.42),
				mid = mix(colour, 0xFFFFFF, 0.08),
				deep = dark,
			}
		end
		local pink = glass(c.glow, mix(c.glow, c.main, 0.34))
		local ice = glass(c.accent, mix(c.accent, w.Cut.shade(c.accent), 0.75))
		local clear = Gem.tones(w)

		local list = {}
		for n = #FEATHERS, 1, -1 do
			table.insert(list, { n, -1 })
		end
		for n = 2, #FEATHERS do
			table.insert(list, { n, 1 })
		end
		local points, from = { ROOT }, { 0 }
		for _, one in list do
			table.insert(points, ROOT + V(0, 0, 0.001))
			table.insert(from, 1)
			one[3] = FEATHERS[one[1]][1] * one[2]
		end
		table.insert(points, ROOT + V(0, 2, 1))
		local fan = w:Chain({
			name = "fan",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
				if i == 1 then
					local jolt = Move.spring(own, "jolt", clamp(s.jolt.Y * 0.04, -7, 7), 12, 0.3, dt)
					local lean = Move.spring(own, "lean", clamp(s.turn * 0.05, -9, 9), 8, 0.6, dt)
					return Move.turn(jolt, 0, lean)
				end
				local n, side, turn = list[i - 1][1], list[i - 1][2], list[i - 1][3]
				local far = n - 1 -- 0 in the middle, 4 outside
				-- Standing: a breath from the middle outwards; walking it nods a little.
				local calm = (1 - flat) * (1 - 0.4 * s.open)
				local breath = sin(t * 1.7 - far * 0.75 - (if side < 0 then 0.25 else 0))
				local open = Move.spring(own, i, flat * (1 - dive), 11 - far, 0.5, dt)
				local shut = Move.spring(own, i + 20, dive, 12 - far * 0.8, 0.75, dt)
				local proud = Move.spring(own, i + 40, s.open * (1 - flat), 9, 0.45, dt)
				-- The flight: wider, flatter; the stroke is felt most at her sides.
				local beat = Move.beat(s.phase - far * 0.42) * s.beat / 24 * open
				local goal = turn * (1 + 0.1 * open + 0.05 * proud)
					+ side * 1.6 * breath * calm * math.min(far, 2)
				local lean = LEAN
					+ 2.6 * breath * calm
					+ 9 * clamp(s.speed / 20, 0, 1) * (1 - flat) -- her head leans back when she runs
					- 9 * open
					- 7 * proud
					- 17 * beat * (0.35 + 0.65 * abs(sin(rad(turn))))
				goal += (-turn * 0.2 - goal) * shut
				lean += (148 - lean) * shut
				return frame(goal, lean) * frame(turn, LEAN):Inverse()
			end,
		})

		for i, one in list do
			local n, turn = one[1], one[3]
			local row = FEATHERS[n]
			local long, wide = row[2], row[3]
			local tone = if n % 2 == 1 then pink else ice
			local at = CFrame.new(ROOT) * frame(turn, LEAN) * CFrame.new(0, 0, 0.012 * (n % 2))
			local bone = fan.bones[i + 1]
			local function bind(_, _, _, to: { number }): number
				to[1], to[2] = bone, 1
				return 1
			end
			local blade = feather(long, wide, if turn > 0 then -1 elseif turn < 0 then 1 else -1, tone, w.far)
			local placed = Shape.new():Add(blade, at)
			placed._hull = function(line: number): any
				return Shape.new():Add(blade._hull(line), at)
			end
			w:Put(placed, {
				name = "feather",
				finish = "night",
				sheet = false,
				thin = false,
				far = true,
				line = 0.034,
				bind = bind,
			})
			-- The stone at its end, to be seen from behind and from in front; it hangs upright, as in the drawing.
			for face = 1, 2 do
				Gem.put(w, {
					wide = 0.25,
					up = 0.29,
					down = 0.34,
					deep = 0.05,
					tone = clear,
					at = at
						* CFrame.new(0, long * 0.868, (if face == 1 then 1 else -1) * (0.27 * wide + 0.03))
						* (if face == 1 then CFrame.identity else CFrame.Angles(0, math.pi, 0)),
				}, { bind = bind, far = true, line = 0.028 })
			end
		end
		-- The large one on her back.
		Gem.put(w, {
			wide = 0.31,
			up = 0.36,
			down = 0.35,
			deep = 0.12,
			spark = true,
			at = CFrame.new(ROOT + V(0, -0.02, 0.34)),
			tone = clear,
		}, {
			far = true,
			line = 0.034,
			bind = function(_, _, _, to: { number }): number
				to[1], to[2] = fan.bones[1], 1
				return 1
			end,
		})
		-- The stones, for an effect that wants to sparkle there.
		for i, one in list do
			local tip = CFrame.new(ROOT) * frame(one[3], LEAN) * V(0, FEATHERS[one[1]][2] * 0.868, 0)
			w:Spot("fanstone", fan, tip, i + 1)
		end
	end,
}

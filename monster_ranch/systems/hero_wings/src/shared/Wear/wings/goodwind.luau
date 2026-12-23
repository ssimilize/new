--!native
--[[
	Good Wind: two kites a side on strings that are tied to her back, with tails of bows. They pull at their strings, dip, and
	in the flight they are the wings.
]]
local Build = script.Parent.Parent.Parent.Build
local Flock = require(Build.Flock)
local Leaf = require(Build.Leaf)
local Puff = require(Build.Puff)
local Sweep = require(Build.Sweep)

local V = Vector3.new

-- Middle, size, degrees, colours
local KITES = {
	{ V(1.98, 3.62, 1.24), 1.0, -42, "accent", "glow" },
	{ V(1.72, 2.12, 1.06), 0.74, -76, "tip", "second" },
}
local TAIL =
	{ V(0, -0.98, 0), V(-0.18, -1.36, 0.05), V(0.06, -1.72, 0.1), V(-0.14, -2.1, 0.12), V(0.04, -2.4, 0.14) }

return {
	id = "goodwind",
	slot = "wings",
	name = "Good Wind",
	tier = 2,
	channels = { "accent", "glow", "tip", "second", "metal" },
	make = function(w)
		local c, Move, mix, soft = w.colours, w.Move, w.Shape.Colour.mix, w.Bind.soft
		local items, limbs, places = {}, {}, {}
		for n, one in KITES do
			items[n] = { at = one[1] }
			-- Its tail hangs to the outside and down, whatever way it stands.
			places[n] = CFrame.new(one[1])
				* CFrame.Angles(0, math.rad(18), 0)
				* CFrame.Angles(0, 0, math.rad(one[3]))
		end
		local function tail(n: number, i: number): Vector3
			-- From the lower corner of the kite it hangs down.
			local place, size = places[n], KITES[n][2]
			local corner = place * (V(0, -0.98, 0) * size)
			local p = (TAIL[i] - TAIL[1]) * size * 0.9
			return corner + V(p.X + 0.2 * p.Y * -0.5, p.Y, p.Z)
		end
		for n = 1, #KITES do
			for i = 1, 2 do
				table.insert(limbs, {
					from = if i == 1 then n else #KITES + #limbs,
					at = tail(n, i * 2 - 1),
					move = function(s: any): CFrame
						local late = i * 1.1 + n
						local t, flat, k = s.time, s.flat, s.side
						local stroke = Move.beat(s.phase - 0.8 * i) * s.beat / 24 * flat
						return Move.turn(
							8 * math.sin(t * 1.7 - late) - (if i == 1 then 30 * flat else 0) + 16 * stroke,
							0,
							k * (11 * math.sin(t * 1.35 - late) + (if i == 1 then 26 * flat else 0))
						)
					end,
				})
			end
		end
		local chains, on = Flock.chain(w, {
			name = "kite",
			items = items,
			limbs = limbs,
			bob = 0.1,
			slow = 1.7,
			sway = 9,
			row = 0.45,
			quick = 7,
		})
		for n, one in KITES do
			local place, size = places[n], one[2]
			local first, other = c[one[4]], c[one[5]]
			local corners = { V(0, 0.72, 0), V(0.62, 0.12, 0), V(0, -0.98, 0), V(-0.62, 0.12, 0) }
			local kite = Leaf.make({
				at = function(u, v)
					local a = corners[1]:Lerp(corners[2], u)
					local b = corners[4]:Lerp(corners[3], u)
					local p = a:Lerp(b, v)
					return place * ((p + V(0, 0, 0.2 * math.sin(math.pi * u) * math.sin(math.pi * v))) * size)
				end,
				cells = if w.far then { 2, 2 } else { 4, 4 },
				thick = if w.far then 0.09 else 0.05,
				colour = first,
			})
			local back = place:Inverse()
			w.Cut.split(kite, function(x, y, z)
				local p = back * V(x, y, z) / size
				return p.X * (p.Y - 0.12) * 3
			end, other)
			if not w.far then
				w.Cut.split(kite, function(x, y, z)
					local p = back * V(x, y, z) / size
					return 0.03 - math.min(math.abs(p.X), math.abs(p.Y - 0.12))
				end, mix(c.metal, 0x7A4A2C, 0.5))
			end
			w:Put(kite, {
				name = "kite",
				pair = true,
				finish = "shine",
				far = true,
				thin = if w.far then false else nil,
				line = if w.far then 0.02 else 0.034,
				tones = { level = 0, depth = 0.4 },
				bind = on(n),
			})
			-- The tail and its bows.
			local path = {}
			for i = 1, #TAIL do
				path[i] = tail(n, i)
			end
			local bones = { #KITES + n * 2 - 1, #KITES + n * 2 }
			local split = tail(n, 3).Y
			local function onTail(x: number, y: number, _: number, to: any): number
				local own = chains[if x > 0 then 1 else -1].bones
				local share = soft(split + 0.2, split - 0.2, y)
				to[1], to[2], to[3], to[4] = own[bones[1]], 1 - share, own[bones[2]], share
				return 2
			end
			if not w.far then
				w:Put(
					Sweep.make({
						path = path,
						wide = 0.026,
						sides = 4,
						rings = 13,
						colour = mix(first, 0x33244A, 0.35),
					}),
					{
						name = "line",
						pair = true,
						finish = "night",
						sheet = false,
						line = 0.02,
						bind = onTail,
					}
				)
			end
			for i = 2, if w.far then 3 else 5 do
				local bow = {}
				for k, p in
					{
						{ -0.2, 0.13 },
						{ -0.2, -0.13 },
						{ 0, -0.04 },
						{ 0.2, -0.13 },
						{ 0.2, 0.13 },
						{ 0, 0.04 },
					}
				do
					bow[k] = { p[1] * (0.55 + 0.45 * size), p[2] * (0.55 + 0.45 * size) }
				end
				w:Put(
					Puff.at(
						Puff.make({
							line = bow,
							deep = 0.09,
							rim = 0.9,
							steps = {},
							colour = if i % 2 == 0 then other else first,
						}),
						CFrame.new(path[i]) * CFrame.Angles(0, 0, 0.5 - i * 0.3)
					),
					{
						name = "bow",
						pair = true,
						finish = "night",
						sheet = false,
						far = true,
						thin = if w.far then false else nil,
						line = if w.far then 0.018 else 0.026,
						bind = onTail,
					}
				)
			end
			-- The string: from her back to the cross of the kite.
			if not w.far then
				local from, to = V(0.28, 2.5, 0.6), place * V(0, 0.12 * size, 0.0)
				local way = to - from
				w:Put(
					Sweep.make({
						path = { from, from:Lerp(to, 0.5) - V(0, 0.16, 0), to },
						wide = 0.024,
						sides = 4,
						rings = 9,
						colour = mix(c.metal, 0xFFFFFF, 0.4),
					}),
					{
						name = "string",
						pair = true,
						finish = "night",
						sheet = false,
						line = 0.018,
						bind = function(x, y, z, put)
							local share =
								math.clamp((V(math.abs(x), y, z) - from):Dot(way) / way:Dot(way), 0, 1)
							put[1], put[2], put[3], put[4] =
								w.Figure.INDEX.waist,
								1 - share,
								chains[if x > 0 then 1 else -1].bones[n],
								share
							return 2
						end,
					}
				)
			end
		end
	end,
}

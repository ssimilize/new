--!native
--[[
	Out of the Picture: on her back a small canvas, a painting by numbers, two thirds done. On it a tall chick looks at its side,
	surprised: its wings are gone. They have run out over the lower edge, eight wet strokes, and hang there; of one there is only the
	pencil line left. In the air they sweep up and are her wings now.
	Page: design/hero/lands/painted.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Clay = require(HeroWear.Build.Clay)
local Paint = require(HeroWear.Build.Paint)
local Slab = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)

local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp, floor =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp, math.floor

local MID = V(0, 2.52, 0.8) -- of the canvas
local W, H = 0.64, 0.62 -- half as wide, half as high
-- The strokes of her right side as they are in the air, the uppermost first: where they leave the picture, how steep (degrees), how
-- long, how broad, how steep they hang when she stands.
-- (The two inner ones hang apart: tip to tip they were two blue hands clasped behind her.)
local STROKES = {
	{ V(0.47, 2.2, 0.92), 36, 2.15, 0.46, -34 },
	{ V(0.4, 2.08, 0.97), 17, 2.1, 0.46, -50 },
	{ V(0.31, 1.98, 1.01), -3, 1.8, 0.44, -64 },
	{ V(0.21, 1.92, 1.04), -26, 1.25, 0.38, -76 },
}

return {
	id = "outofthepicture",
	slot = "wings",
	name = "Out of the Picture",
	set = "nearlydone",
	tier = 5,
	channels = { "main", "second", "accent", "glow", "hair" },
	make = function(w)
		local Move = w.Move
		local c, mix, far = w.colours, w.Colour.mix, w.far

		-- ── Bones: the canvas, then two for each stroke, then the one that ends the chain ──
		local points, from = { MID }, { 0 }
		local paths: { { { Vector3 } } } = { {}, {} }
		for which, side in { 1, -1 } do
			for k, one in STROKES do
				local a = rad(one[2])
				local way = V(cos(a), sin(a), 0)
				local over = V(-sin(a), cos(a), 0)
				local root = one[1]
				local path = {}
				for i = 0, 4 do
					local t = i / 4
					-- (Bent like a feather: up at first, then down to the tip, and away from her.)
					local p = root
						+ way * (one[3] * t)
						+ over * (0.2 * sin(math.pi * t) - 0.1 * t * t)
						+ V(0, 0, 0.16 * t * t)
					path[i + 1] = V(p.X * side, p.Y, p.Z)
				end
				paths[which][k] = path
				local n = #points
				points[n + 1], points[n + 2] = path[1], path[3]
				from[n + 1], from[n + 2] = 1, n + 1
			end
		end
		table.insert(points, MID + V(0, 1, 0))
		local LAST = #points
		local function move(i: number, s: any): CFrame
			local own, dt, flat, t = s.own, s.dt, s.flat, s.time
			local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
			local much = s.beat / 24 * flat * (1 - dive)
			if i == 1 then
				-- The canvas hangs on one cord: it swings, and lies closer to her when she flies.
				local tilt = Move.spring(own, "tilt", flat * -6 + clamp(-s.jolt.Z * 0.04, -5, 9), 9, 0.3, dt)
				local roll =
					Move.spring(own, "roll", clamp(s.turn * 0.07 + s.jolt.X * 0.05, -13, 13), 8, 0.16, dt)
				return CFrame.new(0, 0, 0.12 * flat) * Move.turn(tilt, 0, roll + 1.2 * sin(t * 1.1))
			elseif i == LAST then
				return CFrame.identity
			end
			local n = i - 2
			local side = if n >= 8 then -1 else 1
			local k = floor((n % 8) / 2) + 1
			local one = STROKES[k]
			local rest = one[5] - one[2]
			-- Wet paint: it comes late, goes too far, and does not quite come back.
			local late = 0.35 * (k - 1)
			if n % 2 == 0 then
				local y = 30 * Move.beat(s.phase - late * 0.6) * much - 34 * dive
				local z = (1 - flat) * (rest + 9 * s.lift + 1.6 * sin(t * 0.9 + k * 1.3))
					+ flat * (7 * Move.beat(s.phase - 0.5 - late) * much - (10 + 6 * k) * dive)
					+ clamp(s.jolt.Y * 0.05, -9, 16)
				y = Move.spring(own, "y" .. i, y, 12 - k, 0.34, dt)
				z = Move.spring(own, "z" .. i, z, 9 - 0.8 * k, 0.42, dt)
				local x = Move.spring(
					own,
					"x" .. i,
					(1 - flat) * clamp(s.jolt.Z * 0.07 + s.air.Z * 0.7, -20, 26),
					8 - k * 0.6,
					0.14,
					dt
				)
				return CFrame.Angles(rad(x), 0, 0) * Move.turn(0, y * side, z * side)
			end
			local y = 34 * Move.beat(s.phase - 0.9 - late * 0.6) * much - 12 * dive
			local z = (1 - flat) * ((if k > 2 then 5 else -9) + 3 * sin(t * 1.4 + k * 1.7))
				+ flat * 6 * sin(t * 2.1 - k)
			y = Move.spring(own, "y" .. i, y, 11 - k, 0.24, dt)
			z = Move.spring(own, "z" .. i, z + clamp(s.turn * 0.07, -12, 12) * side, 7, 0.18, dt)
			local x = Move.spring(own, "x" .. i, (1 - flat) * clamp(s.air.Z * 0.6, -14, 22), 6, 0.12, dt)
			return CFrame.Angles(rad(x), 0, 0) * Move.turn(0, y * side, z * side)
		end
		local chain = w:Chain({
			name = "picture",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = move,
		})
		local bones, soft = chain.bones, w.Bind.soft
		local here = w.Figure.bind("waist"):Inverse()
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = {
				name = name,
				on = "waist",
				at = here,
				bind = bind,
				line = 0.034,
				thin = false,
				far = true,
			}
			for k, v in more or {} do
				(own :: any)[k] = v
			end
			w:Put(shape, own)
		end
		local pin = w.Hair.pin

		-- ── The canvas ──
		local place = CFrame.new(MID)
		local linen = c.glow
		local canvas = Slab.slab(w, {
			{ -W, -H, true },
			{ W, -H, true },
			{ W, H, true },
			{ -W, H, true },
		}, { thick = 0.08, rim = 0.06, side = mix(linen, w.ink, 0.2), border = linen, face = linen })
		if not far then
			local sky, hill = Paint.mix(w, c.main, c.glow, 0.52), Paint.mix(w, c.second, c.main, 0.34)
			local ground = function(u: number): number
				return -0.3 + 0.07 * sin(u * 4 + 1)
			end
			-- Where nobody has painted yet: the right third, down to a corner. (Seen from behind, x goes to the right.)
			local function open(u: number, v: number): boolean
				return u + 0.35 * v + 0.05 * sin(v * 13) + 0.03 * sin(v * 31) > 0.2
			end
			local uv = function(x: number, y: number)
				return x, y
			end
			local laid = Paint.cloth(w, {
				wide = 0.17,
				long = 0.38,
				seed = 12,
				turn = 1.2,
				uv = uv,
				colour = function(u: number, v: number): number?
					return if open(u, v) then nil elseif v > ground(u) then sky else hill
				end,
			})
			-- What the pencil has prepared there: the hill goes on, the sun, the wing that is still to come, and which pot is for what.
			local hills, sun = {}, {}
			for k = 0, 8 do
				local u = 0.1 + k * 0.07
				hills[k + 1] = { u, ground(u) }
				local a = k * 2 * math.pi / 8
				sun[k + 1] = { 0.44 + 0.13 * cos(a), 0.4 + 0.13 * sin(a) }
			end
			local lines: { any } = {
				hills,
				sun,
				{
					{ 0.12, 0.08 },
					{ 0.3, 0.16 },
					{ 0.44, 0.1 },
					{ 0.34, 0.02 },
					{ 0.42, -0.06 },
					{ 0.27, -0.09 },
					{ 0.12, -0.1 },
				},
			}
			for _, one in
				{
					{ 2, 0.4, 0.33, 0.14 },
					{ 3, 0.24, -0.04, 0.13 },
					{ 5, 0.44, -0.52, 0.16 },
					{ 1, 0.5, 0.1, 0.13 },
				}
			do
				for _, line in Paint.number(one[1], one[2], one[3], one[4]) do
					table.insert(lines, line)
				end
			end
			local paper = Paint.linen(w, { uv = uv, lines = lines })
			-- Where its wing was there is linen again, and from there a white trail leads to the lower edge.
			local BIRD = -0.14
			local function gone(x: number, y: number): number
				local u, v = -(x - BIRD) - 0.3, y - 0.06
				local wing = 0.15 - sqrt((u * 0.8 + v * 0.3) ^ 2 + (v * 1.5 - u * 0.5) ^ 2)
				local trail = min(0.09 + 0.03 * sin(y * 11) - abs(-(x - BIRD) - 0.33 + 0.05 * y), 0.03 - y)
				return max(wing, trail)
			end
			local yolk = Paint.mix(w, c.second, c.glow, 0.16)
			local ink = mix(c.main, w.ink, 0.72)
			-- A line from a to b, so far away.
			local function near(x: number, y: number, ax: number, ay: number, bx: number, by: number): number
				local dx, dy = bx - ax, by - ay
				local t = clamp(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
				return sqrt((x - ax - dx * t) ^ 2 + (y - ay - dy * t) ^ 2)
			end
			Paint.on(w, canvas, function(x, y, z, a, b, d, old)
				if z < 0 then
					return old
				elseif max(abs(x) / W, abs(y) / H) > 0.95 then
					return linen
				end
				-- The chick: tall as an egg, on long legs, three hairs that stand up, a small beak that is open.
				local bx, by = x - BIRD, y - 0.02
				local egg = sqrt((bx / (0.2 - 0.05 * by)) ^ 2 + (by / 0.29) ^ 2)
				if egg < 1 then
					if egg > 0.92 then
						return ink
					end
					-- (Both eyes look at where its wing was.)
					local ex, ey = abs(bx) - 0.075, by - 0.1
					local px, py = bx - (if bx > 0 then 0.075 else -0.075) + 0.02, by - 0.085
					local eye = sqrt(ex * ex + (ey / 1.35) ^ 2)
					if px * px + py * py < 0.0008 then
						return w.ink
					elseif eye < 0.052 then
						return 0xFFFFFF
					elseif eye < 0.064 then
						return ink
					elseif abs(bx) < 0.045 - abs(by + 0.012) * 0.9 then
						return c.accent
					elseif bx * bx + (by + 0.2) ^ 2 * 0.9 < 0.012 then
						return Paint.mix(w, yolk, 0xFFFFFF, 0.6)
					end
					return if bx + 0.5 * by > 0.11 then Paint.tone(yolk) else yolk
				end
				local thin = 9
				for k = -1, 1 do
					thin = min(thin, near(bx, by, 0.02 * k, 0.28, 0.06 * k + 0.02, 0.42 - 0.03 * abs(k)))
				end
				for k = -1, 1, 2 do
					local foot = near(bx, by, 0.075 * k, -0.27, 0.085 * k, -0.45)
					foot = min(foot, near(bx, by, 0.085 * k, -0.45, 0.085 * k + 0.07, -0.47))
					thin = min(thin, min(foot, near(bx, by, 0.085 * k, -0.45, 0.085 * k - 0.05, -0.48)))
				end
				if thin < 0.014 then
					return if by > 0 then ink else c.accent
				elseif gone(x, y) > 0 then
					return if gone(x, y) < 0.014 then mix(linen, w.ink, 0.5) else linen
				end
				return laid(x, y, z, a, b, d, paper(x, y, z, a, b, d, old))
			end)
		end
		put(canvas, "canvas", pin(chain, 1), { at = here * place, finish = "matt", tones = false })
		-- The frame: four laths that cross a little at the corners.
		local wood = mix(c.hair, c.second, 0.3)
		for _, one in
			{
				{ V(-W - 0.09, H, 0), V(W + 0.09, H, 0) },
				{ V(-W - 0.09, -H, 0), V(W + 0.09, -H, 0) },
				{ V(-W, -H - 0.07, 0.015), V(-W, H + 0.07, 0.015) },
				{ V(W, -H - 0.07, 0.015), V(W, H + 0.07, 0.015) },
			}
		do
			put(
				Clay.roll(
					w,
					{ one[1], one[1]:Lerp(one[2], 0.5), one[2] },
					0.075,
					{ colour = wood, uneven = 0, sides = 4, ink = 4, ends = 1 }
				),
				"frame",
				pin(chain, 1),
				{ at = here * place, line = 0.03 }
			)
		end

		-- Two cords over her shoulders hold it: it lies close, and hangs on something.
		if not far then
			for side = 1, -1, -2 do
				put(
					Clay.roll(w, {
						V(0.4 * side, 2.96, 0.18),
						V(0.44 * side, 3.03, 0.36),
						V(0.48 * side, 3.06, 0.58),
						V(0.52 * side, MID.Y + H - 0.02, MID.Z),
					}, 0.04, { colour = mix(wood, w.ink, 0.3), uneven = 0, sides = 5, ink = 4, ends = 1 }),
					"cord",
					pin(chain, 1),
					{ line = 0.022 }
				)
			end
		end

		-- ── Its wings ──
		local plum, sea = Paint.mix(w, c.accent, c.main, 0.5), Paint.mix(w, c.main, c.glow, 0.32)
		local LIST = {
			{ c.second, c.second, Paint.mix(w, c.second, c.accent, 0.5) },
			{ c.accent, c.accent, plum },
			{ plum, c.main, c.main },
			{ c.main, sea, sea },
		}
		for which = 1, 2 do
			for k, one in STROKES do
				local path = paths[which][k]
				local n = 2 + (which - 1) * 8 + (k - 1) * 2
				local a, b = bones[n], bones[n + 1]
				local first, half = path[1], (path[3] - path[1])
				local long = half.Magnitude
				local way = half / long
				local function bend(x: number, y: number, z: number, out: { number }): number
					local d = (x - first.X) * way.X + (y - first.Y) * way.Y + (z - first.Z) * way.Z
					local share = soft(long * 0.62, long * 1.38, d)
					out[1], out[2], out[3], out[4] = a, 1 - share, b, share
					return 2
				end
				put(
					Paint.stroke(w, {
						path = path,
						up = V(0, 0, 1),
						wide = if k
								== 4 -- (the inner one ends round, as a run does: with bristles it was a hand)
							then { one[4] * 0.62, one[4], one[4], one[4] * 0.74, one[4] * 0.42 }
							else { one[4] * 0.62, one[4], one[4] * 1.12, one[4], one[4] * 0.78 },
						thick = 0.075,
						cup = -0.16,
						colours = LIST[k],
						many = 5,
						rows = 6,
						ragged = if k == 4 then 0.03 elseif k == 3 then 0.17 else 0.3,
						seed = k + which * 10,
					}),
					"stroke",
					bend,
					{ finish = "satin", tones = false }
				)
				if not far and k % 2 == 1 then
					-- What hangs from it still.
					local at = path[4] + V(0, -one[4] * 0.36, 0)
					put(
						Paint.drop(w, at, 0.2 + 0.05 * k, 0.055, LIST[k][3]),
						"drip",
						pin(chain, n + 1),
						{ line = 0.024, tones = false }
					)
				end
			end
		end
	end,
}

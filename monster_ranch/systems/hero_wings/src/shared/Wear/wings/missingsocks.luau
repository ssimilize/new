--!native
--[[
	Missing Socks: the round door of a dryer on her back, and behind its glass the washing goes round. Every sock that was ever lost sticks
	to her by static: four to a side, no two a pair, and they are her wings. When she stands still they shiver and spread; when she runs
	they are blown back; in the air they beat one after the other. Page: design/hero/lands/fluff.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Fluff = require(Systems.HeroWear.Build.Fluff)
local Slab = require(Systems.HeroHair.Build.Small)

local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp, floor =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp, math.floor

local MID = V(0, 2.32, 0.86) -- the middle of the door
local R = 0.7
-- The socks of one side, from above: { angle, length, half as wide, how far behind the door's rim its root lies }
local SOCKS = {
	{ 64, 1.36, 0.19, 0.12 },
	{ 35, 1.62, 0.22, 0.02 },
	{ 6, 1.5, 0.21, 0.1 },
	{ -24, 1.18, 0.18, 0.0 },
}
local FOOT = 0.62 -- how long the largest foot is, studs

return {
	id = "missingsocks",
	slot = "wings",
	name = "Missing Socks",
	set = "tumbledry",
	tier = 5,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local Move = w.Move
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local function root(side: number, one: any): Vector3
			local a = rad(one[1])
			return MID + V(cos(a) * (R - 0.12) * side, sin(a) * (R - 0.12), one[4] - 0.04)
		end
		-- 1 the door, 2 the drum, 3 and 4 sparks, then for every sock its root and its ankle.
		local points = { MID, MID + V(0, 0, 0.02), MID + V(0.5, 0.5, 0), MID + V(-0.5, -0.5, 0) }
		local from = { 0, 1, 1, 1 }
		local FIRST = #points
		for side = 1, -1, -2 do
			for _, one in SOCKS do
				local a = rad(one[1])
				local at = root(side, one)
				local n = #points
				points[n + 1], from[n + 1] = at, 1
				points[n + 2], from[n + 2] = at + V(cos(a) * side, sin(a), 0) * (one[2] * 0.52), n + 1
			end
		end
		table.insert(points, MID + V(0, 1, 0))
		local LAST = #points

		local function move(i: number, s: any): CFrame
			local own, dt, flat, t = s.own, s.dt, s.flat, s.time
			local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
			local much = s.beat / 24 * flat * (1 - dive)
			if i == 1 then
				local tilt = Move.spring(own, "tilt", clamp(-s.jolt.Z * 0.03, -4, 7), 11, 0.3, dt)
				local roll = Move.spring(own, "roll", clamp(s.jolt.X * 0.04, -6, 6), 11, 0.25, dt)
				-- (It runs, and one sees that it does.)
				return CFrame.new(0.004 * sin(t * 31), 0.006 * sin(t * 38), 0) * Move.turn(tilt, 0, roll)
			elseif i == 2 then
				-- The washing is carried up and falls: it goes round, but not evenly.
				own.turn = (own.turn or 0) + (95 + min(s.speed, 30) * 9 + 260 * s.lift) * min(dt, 0.1)
				return CFrame.Angles(0, 0, -rad(own.turn + 16 * sin(rad(own.turn) * 2)))
			elseif i == LAST then
				return CFrame.identity
			elseif i <= FIRST then
				local n = i - 3
				local k = (t * (0.7 + 0.8 * s.lift) + n * 0.53) % 1
				local on = k < 0.07 or (k > 0.1 and k < 0.15)
				return if on then CFrame.identity else CFrame.new(0, 0, -0.5)
			end
			local n = i - FIRST - 1
			local side = if n < 8 then 1 else -1
			n %= 8
			local which, end_ = floor(n / 2) + 1, n % 2 == 1
			local angle = SOCKS[which][1]
			local still = clamp(1 - s.speed / 4, 0, 1) * (1 - flat)
			-- Static comes in fits.
			local fit = still * max(sin(t * 1.35 + 0.4), 0) ^ 5
			local shiver = fit * 3.2 * sin(t * 44 + which * 2 + side)
			local late = 0.32 * (which - 1)
			local stroke = Move.beat(s.phase - late * 0.5 - (if end_ then 0.55 else 0))
			-- (She lies in the air: up and down is towards her back and away from it.)
			local flap = stroke * max(much, 0.22) * flat
			if end_ then
				local z =
					Move.spring(own, "z" .. i, clamp(s.jolt.Y * -0.05, -26, 26) - 12 * flat, 15, 0.2, dt)
				local y = Move.spring(
					own,
					"y" .. i,
					30 * flap + flat * 14 * dive + (1 - flat) * 12 * (1 - still),
					15,
					0.2,
					dt
				)
				return Move.turn(
					0,
					-y * side,
					(z + 3 * sin(t * 1.4 + which * 1.3) * (1 - flat) + shiver * 1.6) * side
				)
			end
			-- At rest they hang a little and lie close; a fit spreads them. Running, the wind closes them behind her.
			local closed = -10 - angle * 0.24 + 14 * fit + 5 * sin(t * 1.1 + which * 0.8) * still
			local open = 4 + 5 * flap - angle * 0.55 * dive - 16 * dive
			local back = (1 - flat) * (20 + 34 * (1 - still)) + flat * (4 + 36 * dive) + 25 * flap
			local z = Move.spring(own, "z" .. i, closed + (open - closed) * flat + 12 * s.lift, 11, 0.24, dt)
			local y = Move.spring(own, "y" .. i, back + clamp(s.jolt.Z * -0.03, -8, 8), 11, 0.24, dt)
			return Move.turn(0, -y * side, (z + shiver) * side)
		end
		local chain = w:Chain({
			name = "dryer",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = move,
		})
		local bones, soft, pin = chain.bones, w.Bind.soft, w.Hair.pin
		local here = w.Figure.bind("waist"):Inverse()

		Fluff.soft(w, function()
			local plum = w.ink
			local function put(shape: any, name: string, place: CFrame, bind: any, more: any?)
				local own = {
					name = name,
					on = "waist",
					at = here * place,
					bind = bind,
					line = 0.032,
					thin = false,
					far = true,
					finish = "satin",
					tones = false,
				}
				for k, v in more or {} do
					(own :: any)[k] = v
				end
				w:Put(shape, own)
			end
			local toBack = CFrame.new(MID) * CFrame.Angles(rad(90), 0, 0)

			-- ── The door: chrome, thick, round, and inside of it the drum ──
			local hole = mix(c.second, plum, 0.62)
			local ring = w.Loft.make({
				{ -0.24, 0.3 },
				{ -0.22, R - 0.1 },
				{ 0.0, R - 0.08 },
				{ 0.01, R },
				{ 0.1, R + 0.03 },
				{ 0.17, R - 0.02 },
				{ 0.19, R - 0.1 },
				{ 0.15, R - 0.17 },
				{ 0.06, R - 0.19 },
				{ -0.07, R - 0.21 },
				{ -0.08, 0.02 },
			}, {
				sides = if far then 10 else 28,
				crisp = 50,
				bottom = false,
				top = false,
				colour = function(row)
					return if row <= 2 then c.main elseif row >= 8 then hole else c.metal
				end,
			})
			if not far then
				w.Cut.split(ring, function()
					return 1
				end, function(x, y, z, _, _, _, old)
					local r = sqrt(x * x + z * z)
					local a = math.atan2(x, -z)
					if y < -0.02 and r < R - 0.18 then
						-- The drum: holes in rings.
						local n = floor(r / 0.13)
						local d = r / 0.13 - n - 0.5
						local many = max(floor(n * 5), 1)
						local u = (a / (2 * math.pi) * many) % 1 - 0.5
						u *= 2 * math.pi * r / many / 0.13
						return if u * u + d * d < 0.06 then plum else hole
					elseif y > 0.02 and r > R - 0.15 then
						-- Chrome is drawn: a light above, a dark band beside it, a thin one below.
						local shine = (a + 0.75) % (2 * math.pi)
						if shine < 0.5 or (shine > 0.62 and shine < 0.72) then
							return 0xFFFFFF
						elseif shine > 3.1 and shine < 4.3 and r > R - 0.05 then
							return mix(c.metal, plum, 0.42)
						end
						return c.metal
					end
					return old
				end)
			end
			put(ring, "door", toBack, pin(chain, 1), { finish = "gold" })
			-- A latch and a hinge, so that it is a door.
			for _, one in { { R + 0.02, 0.13, 0.09, c.accent }, { -R - 0.02, 0.1, 0.16, c.metal } } do
				if far then
					break
				end
				local h, q = one[2], one[3]
				put(
					Slab.slab(w, {
						{ -h, -q, true },
						{ h, -q, true },
						{ h, q, true },
						{ -h, q, true },
					}, {
						thick = 0.16,
						rim = 0.22,
						side = one[4],
						border = one[4],
						face = mix(one[4], 0xFFFFFF, 0.25),
					}),
					"latch",
					CFrame.new(MID + V(one[1], 0, 0.09)),
					pin(chain, 1),
					{ line = 0.024 }
				)
			end

			-- ── The washing: five things that go round ──
			local LUMPS = {
				{ 20, 0.29, 0.17, c.accent },
				{ 96, 0.27, 0.15, c.main },
				{ 158, 0.31, 0.16, mix(c.glow, c.second, 0.3) },
				{ 232, 0.26, 0.18, c.second },
				{ 306, 0.3, 0.14, mix(c.accent, c.main, 0.5) },
			}
			for i, one in LUMPS do
				if far and i % 2 == 0 then
					continue
				end
				local a = rad(one[1])
				put(
					Slab.ball(
						w,
						one[3],
						one[4],
						{ sides = if far then 5 else 8, rows = if far then 3 else 5, flat = 0.8 }
					),
					"washing",
					CFrame.new(MID + V(sin(a) * one[2], cos(a) * one[2], 0.03))
						* CFrame.Angles(0, 0, -a)
						* CFrame.Angles(0.4, i, 0),
					pin(chain, 2),
					{ line = 0.022, finish = "matt" }
				)
			end
			-- The glass bulges, as such glasses do, and has one round light.
			if not far then
				local glass = w.Loft.make({
					{ 0.1, R - 0.17 },
					{ 0.18, R - 0.24 },
					{ 0.235, R - 0.42 },
					{ 0.25, 0.02 },
				}, { sides = 16, crisp = 180, bottom = false, colour = mix(c.glow, 0xFFFFFF, 0.55) })
				put(glass, "glass", toBack, pin(chain, 1), { finish = "clear", line = false })
				put(
					Slab.slab(w, {
						{ -0.33, 0.1 },
						{ -0.26, 0.26 },
						{ -0.12, 0.37 },
						{ -0.09, 0.31 },
						{ -0.2, 0.21 },
						{ -0.26, 0.08 },
					}, {
						thick = 0.02,
						side = 0xFFFFFF,
						border = 0xFFFFFF,
						face = 0xFFFFFF,
						middle = { -0.22, 0.235 },
					}),
					"light",
					CFrame.new(MID + V(0, 0, 0.225)),
					pin(chain, 1),
					{ finish = "matt", line = false }
				)
			end

			-- ── Eight socks, no two a pair ──
			local pale, sky = mix(c.main, 0xFFFFFF, 0.4), mix(c.glow, c.main, 0.25)
			local rose = mix(c.accent, c.main, 0.55)
			local dusk = mix(c.second, plum, 0.45)
			-- u: studs from the cuff, along the sock and round its heel; v: across, -1 .. 1; x, y: the place
			local PATTERN: { any } = {
				-- her right side, from above
				{
					c.accent,
					c.main,
					function(u, _)
						return if u % 0.26 < 0.13 then c.main else c.accent
					end,
				},
				{
					c.second,
					c.accent,
					function(u, v)
						-- Zigzag.
						local z = u + 0.11 * abs((v * 2.2) % 2 - 1)
						local k = z % 0.36
						return if k < 0.09 then pale elseif k < 0.16 then c.accent else c.second
					end,
				},
				{
					pale,
					dusk,
					function(_, _, x, y)
						local p, q = x * 5.2, y * 5.2 + (floor(x * 5.2) % 2) * 0.5
						return if (p - floor(p) - 0.5) ^ 2 + (q - floor(q) - 0.5) ^ 2 < 0.075
							then c.accent
							else pale
					end,
				},
				{
					sky,
					pale,
					function(u, _)
						return if u % 0.42 < 0.06 then pale else sky
					end,
				},
				-- her left side
				{
					sky,
					c.second,
					function(_, _, x, y)
						local p, q = floor(x * 6.5), floor(y * 6.5)
						return if (p + q) % 2 == 0 then sky else pale
					end,
				},
				{
					c.accent,
					c.second,
					function(u, v)
						-- One big heart after the other.
						local k = (u % 0.44 - 0.22) / 0.12
						local p = abs(v * 0.22) / 0.12
						return if p * p + (k + 0.1 - 0.62 * sqrt(p)) ^ 2 < 0.7 then pale else c.accent
					end,
				},
				{
					c.second,
					c.main,
					function(u, _)
						local k = u % 0.3
						return if k < 0.1 then c.main elseif k < 0.15 then dusk else c.second
					end,
				},
				{
					rose,
					sky,
					function(_, _)
						return rose
					end,
				},
			}
			for sideIndex, side in { 1, -1 } do
				for i, one in SOCKS do
					local L, W = one[2], one[3]
					local F = FOOT * W / 0.22 -- the foot
					local style = PATTERN[(sideIndex - 1) * 4 + i]
					-- Lying along +x, its foot turned down and outwards.
					local line = {
						{ 0, W * 0.8, true },
						{ L * 0.45, W * 0.86 },
						{ L - W * 0.9, W },
						{ L - W * 0.1, W * 0.86 },
						{ L + W * 0.32, W * 0.3 },
						{ L + W * 0.42, -W * 0.6 },
						{ L + W * 0.5, -F * 0.62 },
						{ L + W * 0.3, -F - W * 0.3 },
						{ L - W * 0.35, -F - W * 0.5 },
						{ L - W * 0.98, -F - W * 0.2 },
						{ L - W * 1.16, -F * 0.6 },
						{ L - W * 1.22, -W * 0.98 },
						{ L * 0.45, -W * 0.86 },
						{ 0, -W * 0.8, true },
					}
					if far then
						-- (From afar nine corners are a sock.)
						local few = {}
						for _, k in { 1, 3, 5, 7, 8, 10, 11, 12, 14 } do
							table.insert(few, line[k])
						end
						line = few
					end
					for _, p in line do
						p[1] *= side
					end
					local mx, my = L - W * 0.42, -W * 0.14
					local sock = Slab.slab(w, line, {
						thick = 0.17,
						rim = 0.3,
						side = style[1],
						border = style[1],
						face = style[1],
						middle = { mx * side, my },
					})
					if not far then
						-- Not a board: thick in its middle, thin at its edge.
						local corner = L - W * 0.4
						w.Cut.split(sock, function()
							return 1
						end, function(x, y, _, _, _, d)
							x *= side
							local u, v
							if x < corner - W * 0.8 or y > -W then
								u, v = min(x, corner), y / W
							else
								u, v = corner - y - W, (x - corner) / W
							end
							if x < 0.19 then
								-- The cuff: ribs.
								return if (y / W * 3.5) % 1 < 0.28
									then mix(style[2], plum, 0.42)
									else style[2]
							elseif x < 0.205 then
								return mix(style[2], plum, 0.6)
							end
							-- Heel and toes of another wool.
							local heel = sqrt((x - L - W * 0.22) ^ 2 + (y - W * 0.42) ^ 2) - W * 0.85
							local toe = -y - F + W * 0.16
							if heel < 0 or toe > 0 then
								return if abs(d) < 0.5 then mix(style[2], c.second, 0.25) else style[2]
							elseif heel < 0.014 or toe > -0.014 then
								return mix(style[2], plum, 0.6)
							end
							-- One of them has a hole.
							if sideIndex == 2 and i == 4 then
								local r = sqrt((x - L * 0.5) ^ 2 + (y + 0.01) ^ 2)
								if r < 0.075 then
									return plum
								elseif r < 0.095 then
									return pale
								end
							end
							return style[3](u, v, x, y)
						end)
					end
					local at = root(side, one)
					local n = FIRST + (sideIndex - 1) * 8 + (i - 1) * 2 + 1
					local first, second = bones[n], bones[n + 1]
					local a = rad(one[1])
					local way = V(cos(a) * side, sin(a), 0)
					local bend = L * 0.52
					put(
						sock,
						"sock",
						CFrame.new(at) * CFrame.Angles(0, 0, a * side),
						function(x: number, y: number, z: number, out: { number }): number
							local share = soft(bend - 0.25, bend + 0.25, (V(x, y, z) - at):Dot(way))
							out[1], out[2], out[3], out[4] = first, 1 - share, second, share
							return 2
						end,
						{ finish = "matt", line = 0.034 }
					)
				end
			end

			-- ── Sparks between the door and them ──
			if not far then
				for k, side in { 1, -1 } do
					for i, angle in { 49, 20, -10 } do
						if (i + k) % 2 == 0 then
							continue
						end
						local a = rad(angle)
						local way = V(cos(a) * side, sin(a), 0)
						put(
							Fluff.spark(w, {
								from = MID + way * (R + 0.02) + V(0, 0, 0.14),
								to = MID + way * (R + 0.55) + V(0, 0, 0.2),
								colour = c.glow,
								wide = 0.045,
								seed = i + k * 3,
							}),
							"spark",
							CFrame.identity,
							pin(chain, 2 + k),
							{ finish = "flame", line = false }
						)
					end
				end
			end
		end)
	end,
}

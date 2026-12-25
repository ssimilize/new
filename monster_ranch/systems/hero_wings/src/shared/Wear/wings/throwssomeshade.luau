--!native
--[[
	Throws Some Shade: a small projector on her back, two reels that turn, and on its back wall the film that is on. To both sides it throws
	a beam, and in each beam is the shadow of a wing. The shadow beats in pictures, twelve a second. No light, no wings: standing, the
	beams hang down beside her like a coat. Page: design/hero/lands/film.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Film = require(HeroWear.Build.Film)
local Slab = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)

local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt, clamp, floor, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt, math.clamp, math.floor, math.atan2

local MID = V(0, 2.5, 0.86) -- of the projector
local W, H, DEEP = 0.44, 0.36, 0.5 -- half as wide, half as high; how deep
local LENS = V(0.66, 2.56, 0.9) -- where the light comes out, at her right
local REELS = { { V(-0.27, 3.17, 0.93), 0.36, 5 }, { V(0.36, 3.05, 0.93), 0.25, 3 } }
-- The beam as rays with the night between them, each of another length: one large sheet was a card of cream paper.
-- { how far up it goes, half as wide, how long }, for each stud along it
local RAYS = {
	{ 0.355, 0.05, 2.24 },
	{ 0.2, 0.066, 2.5 },
	{ 0.035, 0.058, 2.36 },
	{ -0.13, 0.066, 2.54 },
	{ -0.29, 0.05, 2.2 },
}
local FIRST = 0.34 -- up to here it is one light
-- The shadow: an arm and four long feathers.
local WING = {
	{ 0.3, 0.02 },
	{ 0.62, 0.3 },
	{ 1.05, 0.52 },
	{ 1.5, 0.63 },
	{ 1.86, 0.62 },
	{ 2.16, 0.46, true },
	{ 1.76, 0.24, true },
	{ 1.96, -0.02, true },
	{ 1.52, -0.0, true },
	{ 1.58, -0.3, true },
	{ 1.27, -0.12, true },
	{ 1.16, -0.46, true },
	{ 0.98, -0.16, true },
	{ 0.78, -0.42, true },
	{ 0.7, -0.12, true },
}
local ELBOW = 1.15

return {
	id = "throwssomeshade",
	slot = "wings",
	name = "Throws Some Shade",
	set = "taketwo",
	tier = 5,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local Move = w.Move
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local points, from = { MID, REELS[1][1], REELS[2][1] }, { 0, 1, 1 }
		for side = 1, -1, -2 do
			local n = #points
			local root = V(LENS.X * side, LENS.Y, LENS.Z)
			points[n + 1], from[n + 1] = root, 1
			points[n + 2], from[n + 2] = root + V(0.3 * side, 0, 0), n + 1
			points[n + 3], from[n + 3] = root + V(ELBOW * side, 0.2, 0), n + 2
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
				-- (It hums.)
				return CFrame.new(0, 0.006 * sin(t * 40), 0) * Move.turn(tilt, 0, roll)
			elseif i == LAST then
				return CFrame.identity
			elseif i <= 3 then
				-- The reels, one hole after the other; faster when she is.
				own.turn = (own.turn or 0) + (1.2 + min(s.speed, 30) * 0.12) * min(dt, 0.1)
				local rate = if i == 2 then 40 else 62
				return CFrame.Angles(0, 0, -rad(rate * Film.step(own.turn * 1.0, 12)))
			end
			local n = i - 4
			local side = if n >= 3 then -1 else 1
			local k = n % 3
			if k == 0 then
				-- The beam is light: it does not wobble, it swings like a lamp that somebody turns.
				local z = (1 - flat) * (-66 + 7 * s.lift + 1.5 * sin(t * 0.8 + side)) + flat * (9 - 34 * dive)
				local y = 20 * Move.beat(s.phase - 0.2) * much - 40 * dive
				z = Move.spring(own, "z" .. i, z + clamp(s.turn * 0.06, -10, 10) * side, 9, 0.6, dt)
				y = Move.spring(own, "y" .. i, y + (1 - flat) * -24, 9, 0.6, dt)
				return Move.turn(0, y * side, z * side)
			end
			-- The shadow beats up and down within the light, and only when a picture changes.
			local flap = Move.beat(s.phase - (if k == 1 then 0 else 0.9))
			local want = if k == 1
				then flat * (15 * flap * max(much, 0.25) - 4) + (1 - flat) * (4 + 5 * sin(t * 1.6))
				else flat * (24 * flap * max(much, 0.25)) + (1 - flat) * (-10 + 8 * sin(t * 1.6 - 0.9))
			local z = Film.held(own, "h" .. i, Move.spring(own, "f" .. i, want, 16, 0.4, dt), s)
			return Move.turn(0, 0, z * side)
		end
		local chain = w:Chain({
			name = "projector",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = move,
		})
		local bones, soft, pin = chain.bones, w.Bind.soft, w.Hair.pin
		local here = w.Figure.bind("waist"):Inverse()
		local tones = { tint = Film.tone }
		local function put(shape: any, name: string, place: CFrame, bind: any, more: any?)
			local own = {
				name = name,
				on = "waist",
				at = here * place,
				bind = bind,
				line = 0.034,
				thin = false,
				far = true,
				finish = "satin",
				tones = tones,
			}
			for k, v in more or {} do
				(own :: any)[k] = v
			end
			w:Put(shape, own)
		end
		local lamp = mix(c.glow, 0xFFFFFF, 0.35)

		-- ── The projector: a black box, and its back wall is the screen ──
		local B = 0.09 -- its corners are cut
		local box = Slab.slab(w, {
			{ -W + B, -H, true },
			{ W - B, -H, true },
			{ W, -H + B, true },
			{ W, H - B, true },
			{ W - B, H, true },
			{ -W + B, H, true },
			{ -W, H - B, true },
			{ -W, -H + B, true },
		}, { thick = DEEP, rim = 0.12, side = c.main, border = c.main, face = c.main })
		local cat = Film.cat(0.1)
		Film.on(w, box, function(x, y, z, _, _, d, old)
			if d < 0.5 or z < 0 then
				return if not far and abs(d) < 0.5 and abs(z + 0.02) < 0.02 then c.accent else old
			end
			local u, v = abs(x) / (W - 0.075), abs(y) / (H - 0.07)
			local r = (u ^ 6 + v ^ 6) ^ (1 / 6)
			if r > 1.07 then
				return c.main
			elseif r > 1 then
				return c.metal
			elseif r > 0.94 then
				return w.ink
			end
			local got = cat(x / 0.255, (y + 0.02) / 0.255)
			if got == 1 then
				return w.ink
			elseif got > 1 then
				return 0xFFFFFF
			elseif y < -0.2 then
				return c.accent
			end
			return if u * u + v * v < 0.7 then lamp else mix(c.second, c.glow, 0.5)
		end)
		put(box, "box", CFrame.new(MID), pin(chain, 1), { tones = false })
		-- The strap that holds it, and a handle on top nobody can reach.
		for side = 1, -1, -2 do
			put(
				w.Shape.new():Add(
					w.Loft.make({
						{ 0, 0.2 },
						{ 0.02, 0.23 },
						{ 0.14, 0.2 },
						{ 0.16, 0.17 },
						{ 0.2, 0.17 },
						{ 0.22, 0.2 },
						{ 0.3, 0.2 },
						{ 0.31, 0.15 },
						{ 0.25, 0.13 },
						{ 0.24, 0.02 },
					}, {
						sides = if far then 6 else 14,
						crisp = 50,
						bottom = false,
						top = false,
						colour = function(row)
							return if row >= 8 then lamp elseif row == 2 or row == 7 then c.metal else c.main
						end,
					}),
					CFrame.Angles(0, 0, rad(-90 * side))
				),
				"lens",
				CFrame.new((W - 0.03) * side, LENS.Y, LENS.Z),
				pin(chain, 1),
				{ line = 0.028 }
			)
		end

		-- ── The reels ──
		for i, one in REELS do
			local R, holes = one[2], one[3]
			local many = if far then 8 else 20
			local ring = {}
			for k = 0, many - 1 do
				local a = 2 * math.pi * k / many
				ring[k + 1] = { sin(a) * R, cos(a) * R }
			end
			local reel = Slab.slab(
				w,
				ring,
				{ thick = 0.13, rim = 0.12, side = c.main, border = c.metal, face = c.metal }
			)
			Film.on(w, reel, function(x, y, _, _, _, d, old)
				if abs(d) < 0.5 then
					return old
				end
				local r, a = sqrt(x * x + y * y), atan2(x, y)
				local step = 2 * math.pi / holes
				local b = (a / step - floor(a / step) - 0.5) * step
				local mid = R * 0.55
				local hx, hy = r * sin(b), r * cos(b) - mid
				local hole = sqrt(hx * hx + hy * hy) / (R * (if holes > 4 then 0.235 else 0.3))
				if hole < 1 or r < R * 0.1 then
					return w.ink
				elseif far then
					return c.metal
				elseif hole < 1.16 or abs(r - R * 0.88) < 0.007 then
					return c.accent
				end
				return if abs(((a + 0.6) % math.pi) - 0.4) < 0.16 then 0xFFFFFF else c.metal
			end)
			put(reel, "reel", CFrame.new(one[1]), pin(chain, i + 1), { tones = false })
		end
		-- The film goes over both of them and down into the box, with a loop that is far too long.
		if not far then
			local a, b = REELS[1][1], REELS[2][1]
			put(
				Film.strip(w, {
					path = {
						a + V(0.02, 0.33, 0.12),
						a + V(0.27, 0.36, 0.14),
						V(0.1, 3.36, 1.0),
						b + V(-0.1, 0.27, 0.12),
						b + V(0.13, 0.24, 0.11),
						b + V(0.36, 0.06, 0.12),
						b + V(0.34, -0.26, 0.17),
						V(0.4, 2.72, 1.05),
					},
					up = function(t)
						return V(0.5 * t, 1 - 0.8 * t, 0.65)
					end,
					wide = 0.19,
					rows = 14,
					first = 2,
				}),
				"film",
				CFrame.identity,
				pin(chain, 1),
				{ line = 0.022, tones = false }
			)
		end

		-- ── Light, and what stands in it ──
		for which, side in { 1, -1 } do
			local n = 4 + (which - 1) * 3
			local place = CFrame.new(LENS.X * side, LENS.Y, LENS.Z)
			local function flip(outline: any): any
				local own = {}
				for k, p in outline do
					own[k] = { p[1] * side, p[2], p[3] }
				end
				return own
			end
			local beam = w.Shape.new()
			local owner = beam:Part("lathe")
			-- A light has no thickness: each ray is a sheet that one sees from both sides.
			local function sheet(outline: { any }, colour: number, z: number)
				local front, back = {}, {}
				for k, p in outline do
					front[k] = beam:Vertex(p[1] * side, p[2], z - 0.006)
					back[k] = beam:Vertex(p[1] * side, p[2], z + 0.006)
				end
				for k = 2, #outline - 1 do
					-- (Counted round to the left as one looks at it from behind, for her right side.)
					if side > 0 then
						beam:Triangle(back[1], back[k], back[k + 1], colour, 0.2, owner)
						beam:Triangle(front[1], front[k + 1], front[k], colour, 0.2, owner)
					else
						beam:Triangle(back[1], back[k + 1], back[k], colour, 0.2, owner)
						beam:Triangle(front[1], front[k], front[k + 1], colour, 0.2, owner)
					end
				end
			end
			sheet({
				{ 0, -0.1 },
				{ FIRST, -0.34 * FIRST - 0.02 },
				{ FIRST, 0.405 * FIRST + 0.02 },
				{ 0, 0.1 },
			}, lamp, 0)
			for i, one in RAYS do
				local up, half, long = one[1], one[2], one[3]
				local wide = half * long
				local colour = if i % 2 == 0 then lamp else c.glow
				sheet({
					{ FIRST, (up - half) * FIRST - 0.012 },
					{ long - 0.08, up * long - wide },
					{ long, up * long - wide * 0.55 },
					{ long, up * long + wide * 0.55 },
					{ long - 0.08, up * long + wide },
					{ FIRST, (up + half) * FIRST + 0.012 },
				}, colour, 0)
			end
			if not far then
				-- Dust in it, white, and a little of it has got out.
				for i = 1, 11 do
					local u = 0.6 + 2.1 * ((i * 0.618) % 1)
					local v = u * (-0.33 + 0.72 * ((i * 0.387) % 1))
					local r = 0.022 + 0.012 * ((i * 0.27) % 1)
					sheet({ { u - r, v }, { u, v - r }, { u + r, v }, { u, v + r } }, 0xFFFFFF, 0.02)
				end
			end
			put(beam, "beam", place, pin(chain, n), { finish = "flame", line = false, tones = false })
			local first, second = bones[n + 1], bones[n + 2]
			put(
				Slab.slab(w, flip(WING), {
					thick = 0.09,
					rim = 0.16,
					side = w.ink,
					border = w.ink,
					face = c.main,
					middle = { 1.2 * side, 0.12 },
				}),
				"shade",
				place,
				function(x: number, _: number, _: number, out: { number }): number
					local share = soft(ELBOW - 0.35, ELBOW + 0.3, abs(x) - LENS.X)
					out[1], out[2], out[3], out[4] = first, 1 - share, second, share
					return 2
				end,
				{ finish = "matt", line = false, tones = false }
			)
		end
	end,
}

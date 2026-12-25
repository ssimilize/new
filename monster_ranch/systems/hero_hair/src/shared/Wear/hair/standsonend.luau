--!native
--[[
	Stands on End: a head of wool that has been in the dryer. All of it stands straight up, a tower of puffs with a round end that leans a
	little to her left; two rows of smaller puffs go down over her ears to the neck (smooth hair there was a bathing cap). When she stands still, it shivers, single hairs stand off, and now and then a spark jumps. Nothing hangs down.
	Page: design/hero/lands/fluff.md.
]]
local V = Vector3.new
local Systems = game:GetService("ReplicatedStorage").Systems
local Fluff = require(Systems.HeroWear.Build.Fluff)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Shell = require(Build.Shell)
local Tone = require(Build.Tone)
local rad, sin, cos, clamp, max = math.rad, math.sin, math.cos, math.clamp, math.max

local OWN = 0xFFE07A -- the hair it was drawn in

-- Clean over the brow, high before the ears and in the neck.
local LINE = Shell.line({
	{ 0, 0.68 },
	{ 28, 0.63 },
	{ 46, 0.45 },
	{ 58, 0.08 },
	{ 68, -0.34 },
	{ 80, -0.58 },
	{ 120, -0.7 },
	{ 180, -0.72 },
})

-- The tower: { height, how far it reaches out, how many puffs, how large, turn of the first }
local FLOORS = {
	{ -0.6, 0.86, 11, 0.24, 16 },
	{ -0.26, 0.98, 11, 0.32, 0 },
	{ 0.18, 1.0, 9, 0.43, 0 },
	{ 0.66, 1.02, 9, 0.46, 20 },
	{ 1.12, 0.86, 8, 0.46, 0 },
	{ 1.56, 0.74, 7, 0.45, 24 },
	{ 1.96, 0.56, 6, 0.43, 0 },
}
local TOP = 2.28
local function lean(b: number): number
	return -0.17 * max(b - 0.3, 0) ^ 1.25
end
local MIDDLE = V(-0.08, 0.85, 0.14)

-- Late, light, and shivering when all is quiet.
local function rest(s: any, own: any): CFrame
	local x =
		Act.spring(own, "x", clamp(s.jolt.X * 0.05 - s.turn * 0.04 + s.air.X * 0.24, -13, 13), 7, 0.16, s.dt)
	local z = Act.spring(own, "z", clamp(s.jolt.Z * 0.05 + s.air.Z * 0.5, -8, 22), 6.5, 0.17, s.dt)
	local y = Act.spring(own, "y", clamp(s.air.Y * 0.007 - s.jolt.Y * 0.0009, -0.14, 0.2), 8, 0.16, s.dt)
	local still = clamp(1 - (s.speed or 0) / 3, 0, 1)
	-- (A short shiver, then calm again.)
	local much = still * max(sin(s.time * 1.35), 0) ^ 6
	x += 1.1 * much * sin(s.time * 47)
	y += 0.05 * much + 0.012 * sin(s.time * 1.6) + s.lift * 0.09 * (1 + 0.3 * sin(s.time * 31))
	return CFrame.new(0, y, 0) * CFrame.Angles(rad(z), 0, rad(x))
end
local function above(_: number, b: number, c: number): number
	return Act.soft((b - 0.45) / 1.1) * (0.55 + 0.45 * Act.soft(c + 0.7))
end

local function start(w: any, hair: any): any
	local c = w.colours
	local low = Tone.under(w, OWN, c.tip, 0.78)
	Mane.begin(w, hair, {
		own = OWN,
		line = Tone.mix(w, OWN, low, 0x3A2468, 0.55),
		shade = w.Colour.mix(c.hair, low, 0.8),
		deep = Tone.mix(w, OWN, low, 0x7A54B8, 0.24),
	})
	return {
		colour = w.Colour.mix(c.hair, low, 0.4),
		lit = c.hair,
		deep = low,
		cloud = 0.75,
		slope = 0.1,
		round = 0.75,
		middle = MIDDLE,
		domes = 9,
		fine = 3,
	}
end

return {
	id = "standsonend",
	slot = "hair",
	name = "Stands on End",
	set = "tumbledry",
	tier = 4,
	channels = { "hair", "tip", "glow" },
	line = { front = 0.66, side = 0.16, shade = 0.12 },
	cap = { back = -0.5, lift = 0.1, cell = 0.3, ink = false, ring = 200, ears = false },
	back = function(w, hair)
		Fluff.soft(w, function()
			local o = start(w, hair)
			local bind = Act.heap(w, { quick = 6, much = 1.2, move = rest, share = above })
			o.name, o.bind = "tower", bind
			o.balls = {}
			for i, one in FLOORS do
				if w.far and i == 1 then
					continue
				end
				for k = 0, one[3] - 1 do
					local a = rad(one[5] + 360 * k / one[3])
					local s, z = sin(a), -cos(a)
					-- (Before the face there is a row of its own.)
					if i <= 4 and z < (if i <= 2 then -0.12 else -0.3) then
						continue
					end
					local n = i * 3.1 + k * 1.7
					local r = one[4] * (1 + 0.1 * sin(n * 2.3))
					local out = one[2] * (1 + 0.05 * sin(n))
					table.insert(o.balls, {
						s * out + lean(one[1]),
						one[1] + 0.07 * sin(n * 1.9),
						z * out * 0.94 + 0.12,
						r,
					})
				end
			end
			table.insert(o.balls, { lean(TOP) - 0.03, TOP, 0.12, 0.52 })
			local near = w.Head.near
			o.form = function(a: number, b: number, z: number): number
				-- The head, and on it a column with a round end.
				local p, q = a - lean(b), z - 0.12
				local up = max(b - 1.72, 0)
				local r = 1.04 - 0.13 * clamp(b, 0, 2)
				local column = math.sqrt(p * p + q * q + up * up) - r
				return if b < 0.35 then near(a, b, z) - 0.2 else math.min(near(a, b, z) - 0.2, column)
			end
			o.line = LINE
			o.step, o.back, o.rows, o.soft = 10, 14, 8, 0.45
			Puff.head(w, hair, o)
			if w.far then
				return
			end
			-- Single hairs that stand off, more of them the higher up.
			local c, HEAD = w.colours, w.M.head
			local wisps = w.Shape.new()
			local owner = wisps:Part("lathe")
			for i = 0, 15 do
				local b = 0.35 + 2.1 * ((i * 0.618) % 1) ^ 0.75
				local a = rad(i * 137.5 + 20)
				local s, z = sin(a), -cos(a)
				if z < -0.35 and b < 1.2 then
					continue
				end
				local r = if b < 1.7 then 1.34 - 0.2 * b else 0.98 - 0.7 * (b - 1.7)
				local out = V(s, 0.5 + 0.55 * max(b - 0.6, 0), z).Unit
				local root = HEAD + V(lean(b) + s * r, b, z * r * 0.94 + 0.12) - out * 0.1
				local side = out:Cross(V(z, 0.2, -s)).Unit
				local other = out:Cross(side)
				local long = 0.34 + 0.12 * sin(i * 2.1)
				local before
				for k, share in { 0, 0.55, 1 } do
					local wide = ({ 0.075, 0.045, 0 })[k]
					local mid = root
						+ out * (long * share)
						+ side * (0.12 * share * share * sin(i * 1.3))
						+ V(0, 0.1 * share * share, 0)
					if wide == 0 then
						local tip = wisps:Vertex(mid.X, mid.Y, mid.Z)
						for n = 1, 3 do
							wisps:Triangle(before[n], before[n % 3 + 1], tip, c.hair, 0.2, owner)
						end
					else
						local ring = {}
						for n = 0, 2 do
							local t = 2 * math.pi * n / 3
							local p = mid + side * (cos(t) * wide) + other * (sin(t) * wide)
							ring[n + 1] = wisps:Vertex(p.X, p.Y, p.Z)
						end
						if before then
							for n = 1, 3 do
								local m = n % 3 + 1
								wisps:Quad(
									before[n],
									before[m],
									ring[m],
									ring[n],
									if n == 1 then o.deep else c.hair,
									0.2,
									owner
								)
							end
						end
						before = ring
					end
				end
			end
			w:Put(wisps:Outward() or wisps, {
				name = "wisps",
				bind = bind,
				home = "neck",
				finish = "matt",
				line = false, -- (seen from the tip, a line around a hair is a black splinter)
				thin = false,
				tones = false,
			})
			-- Sparks: they lie inside of the wool and come out for the tenth part of a second.
			local SPARKS = {
				{ V(-1.05, 1.34, 0.42), V(-0.3, 0.2, 0.06), 0 },
				{ V(0.74, 1.72, 0.3), V(0.3, 0.24, 0.05), 0.37 },
				{ V(-0.34, 1.5, 0.98), V(-0.05, 0.28, 0.24), 0.71 },
			}
			local points, from = {}, {}
			for i, one in SPARKS do
				points[i], from[i] = HEAD + one[1], 0
			end
			points[#SPARKS + 1] = HEAD + V(0, 3, 0)
			local chain = w:Chain({
				name = "static",
				kind = "own",
				above = "neck",
				points = points,
				from = from,
				move = function(i, s)
					local one = SPARKS[i]
					if not one then
						return CFrame.identity
					end
					local t = (s.time * (0.42 + 0.5 * s.lift) + one[3]) % 1
					local on = t < 0.06 or (t > 0.09 and t < 0.13)
					return if on
						then CFrame.new(0, 0, 0)
						else CFrame.new(-one[1] * 0.55 + V(0, 0.4, 0)) * CFrame.Angles(0, 0, 1)
				end,
			})
			for i, one in SPARKS do
				w:Put(
					Fluff.spark(w, {
						from = HEAD + one[1],
						to = HEAD + one[1] + one[2] * 1.5,
						colour = c.glow,
						wide = 0.05,
						seed = i,
					}),
					{
						name = "spark",
						bind = w.Hair.pin(chain, i),
						home = "neck",
						finish = "flame",
						line = false,
						tones = false,
						thin = false,
					}
				)
			end
		end)
	end,
	front = function(w, hair)
		Fluff.soft(w, function()
			local o = start(w, hair)
			o.name, o.balls, o.form, o.at = "brow", {}, false, Vector3.zero
			o.middle = V(0, 0.3, 0.1)
			o.domes, o.fine = 11, 4
			for _, one in
				{
					{ 0.04, 0.95, -0.64, 0.42 },
					{ 0.55, 0.88, -0.6, 0.4 },
					{ -0.52, 0.91, -0.6, 0.42 },
					{ 0.94, 0.52, -0.4, 0.38 },
					{ -0.94, 0.54, -0.4, 0.38 },
					{ 1.08, 0.08, -0.22, 0.3 },
					{ -1.08, 0.08, -0.22, 0.3 },
					{ 1.05, -0.3, -0.16, 0.25 },
					{ -1.05, -0.3, -0.16, 0.25 },
				}
			do
				table.insert(o.balls, one)
			end
			Puff.free(w, hair, o)
		end)
	end,
}

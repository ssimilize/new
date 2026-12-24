--!native
--[[
	Rolled to the Knee: short full trousers of navy cloth, turned up twice so that the sea only gets her calves. In the pocket at her
	right a rolled paper looks out: the part of the map that she has not finished yet.
	Places come from the shape sketch of the set (build/tailor/grandvoyage/SKETCH.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034
local X = 0.355
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt

return {
	id = "rolledup",
	slot = "bottom",
	name = "Rolled to the Knee",
	set = "grandvoyage",
	tier = 2,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c = w.colours
		local navy, done = Lay.night(w, mix(c.main, 0x1F4F86, 0.6))
		local light = mix(navy, 0xFFFFFF, 0.13)
		local thread = mix(c.second, navy, 0.2)

		local hips = Field.column({
			{ 1.45, 0.5, 0.42, 0.43 },
			{ 1.8, 0.51, 0.41, 0.43 },
			{ 1.98, 0.465, 0.37, 0.385 },
			{ 2.06, 0.44, 0.35, 0.365 },
		}, 0.1)
		local pillow = Field.column({
			{ 0.8, 0.27, 0.33, 0.33, X },
			{ 0.88, 0.31, 0.415, 0.42, X },
			{ 1.0, 0.335, 0.485, 0.495, X },
			{ 1.2, 0.338, 0.51, 0.51, X },
			{ 1.42, 0.315, 0.475, 0.48, X - 0.005 },
			{ 1.7, 0.275, 0.41, 0.43, X - 0.025 },
		}, 0.08)
		local function puff(x: number, y: number, z: number): number
			return pillow(x, y, z) * 0.75
		end
		local half = Field.both(0.03, Field.join(0.07, hips, puff), Field.plane(-1, 0, 0, 0.002))
		local cloth = w.Skin.over(half, { -0.06, 0.72, -0.62, 0.85, 2.15, 0.62 }, 0.147, { colour = navy })
		-- Gathers over the roll, long folds from the hip, the seam at the side.
		local function around(x: number, z: number): number
			return math.atan2(x - X, -z)
		end
		if not w.far then
			Cut.split(cloth, function(x, y, z)
				local a = around(x, z) / (2 * math.pi) * 9 + 0.2
				local n = math.floor(a) % 9
				local off = abs(a - math.floor(a) - 0.5) / 9 * 2 * math.pi * 0.4
				local high = 1.06 + 0.05 * (n % 3)
				local t = (high - y) / (high - 0.84)
				return if t < 0 or t > 1.2 then -0.1 else 0.012 * t - off
			end, w.ink)
			-- Behind: the seat seam and the yoke, so that it reads as trousers in every colour.
			Cut.split(cloth, function(_, y, z)
				return if z < 0 then -0.2 else 0.012 - abs(y - 1.7)
			end, w.ink)
		end
		w:Put(cloth, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = around(x, z)
					local gather = 0.93 + 0.045 * math.sin(a * 9 + 1) - y
					local lit = 0.35 - sqrt((x - X - 0.09) ^ 2 + ((y - 1.3) * 0.62) ^ 2)
					return max(gather, if x < X + 0.02 then -lit else -1, y - 1.79)
				end,
			},
		})
		-- (Wide enough for the shorts she wears below everything: they showed at her hips when she turned.)
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(pillow)), 0.13))
		w:Cover(
			Field.pair(Field.column({ { 0.76, 0.36, 0.42, 0.42, X }, { 1.1, 0.36, 0.42, 0.42, X } }, 0.01))
		)

		-- ── Turned up twice ──
		local roll = Loft.make(
			if w.far
				then {
					{ 0.8, 0.22, 0.28, 0.28, X },
					{ 0.7, 0.28, 0.37, 0.375, X },
					{ 0.78, 0.318, 0.43, 0.435, X },
					{ 0.88, 0.28, 0.38, 0.385, X },
				}
				else {
					{ 0.8, 0.21, 0.24, 0.24, X },
					{ 0.7, 0.25, 0.32, 0.325, X },
					{ 0.7, 0.285, 0.375, 0.38, X },
					{ 0.722, 0.305, 0.41, 0.415, X },
					{ 0.776, 0.316, 0.432, 0.437, X },
					{ 0.834, 0.312, 0.428, 0.433, X },
					{ 0.872, 0.29, 0.4, 0.405, X },
					{ 0.892, 0.27, 0.37, 0.375, X },
				},
			{
				sides = if w.far then 10 else 22,
				bottom = false,
				top = false,
				crisp = 60,
				colour = if w.far
					then light
					else { mix(navy, w.ink, 0.5), w.ink, light, light, light, light, w.ink },
				lift = function(degrees)
					return 0.012 * math.sin(math.rad(degrees * 2 + 30))
				end,
			}
		)
		if not w.far then
			-- A stitched line, dash by dash, and the edge of the first turn.
			Cut.split(roll, function(x, y, z)
				local a = around(x, z)
				local up = 0.012 * math.sin(a * 2 + 0.5)
				local s = a / (2 * math.pi) * 26
				local far = abs(s - math.floor(s) - 0.5) / 26 * 2 * math.pi * 0.37
				return if y < 0.71 then -0.1 else min(0.0095 - abs(y - 0.838 - up), 0.032 - far)
			end, thread)
			Cut.split(roll, function(x, y, z)
				local a = around(x, z)
				return if y < 0.71
					then -0.1
					else min(
						0.0085 - abs(y - 0.772 - 0.012 * math.sin(a * 2 + 0.5)),
						0.12 * math.sin(a + 1.2) + 0.08
					)
			end, w.ink)
		end
		w:Put(roll, {
			name = "roll",
			pair = true,
			bind = "half",
			far = true,
			line = INK,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(0.742 - y, X - 0.2 - x)
				end,
			},
		})

		-- ── The pocket and the paper in it, before her right thigh ──
		local OUT = V(0.5, 0.1, -0.866).Unit
		local AT = V(X + 0.165, 1.27, -0.43)
		local side = V(0, 1, 0):Cross(OUT).Unit
		local place = CFrame.fromMatrix(AT, side, OUT:Cross(side), OUT)
		local bend = w.Bind.body(w._fields, 1)
		local function stiff(_: number, _: number, _: number, out: { number }): number
			return bend(AT.X, 1.45, AT.Z, out)
		end
		if not w.far then
			local P, H, TOP = 0.15, 0.17, 0.15
			local rows = {}
			-- A patch that swells a little, its lower corners cut.
			local line = {
				{ -P, TOP },
				{ -P * 1.02, 0 },
				{ -P * 0.94, -H * 0.72 },
				{ -P * 0.3, -H * 1.12 },
				{ P * 0.3, -H * 1.12 },
				{ P * 0.94, -H * 0.72 },
				{ P * 1.02, 0 },
				{ P, TOP },
				{ 0, TOP - 0.015 },
			}
			table.move(line, 1, #line, 1, rows)
			local patch = w.Shape.new()
			local owner = patch:Part("ball")
			local function ring(share: number, z: number): { number }
				local out = {}
				for i, p in rows do
					-- It lies round the thigh.
					local u, v = p[1] * share, p[2] * share
					local q = place * V(u, v, z - 1.1 * u * u - 0.35 * v * v)
					out[i] = patch:Vertex(q.X, q.Y, q.Z)
				end
				return out
			end
			local low, edge, high = ring(1, -0.06), ring(1, 0.052), ring(0.8, 0.078)
			local q = place * V(0, 0, 0.086)
			local heart = patch:Vertex(q.X, q.Y, q.Z)
			for i = 1, #rows do
				local k = i % #rows + 1
				patch:Quad(low[i], low[k], edge[k], edge[i], light, 0.5, owner)
				patch:Quad(edge[i], edge[k], high[k], high[i], light, 0.5, owner)
				patch:Triangle(high[i], high[k], heart, light, 0.5, owner)
			end
			patch:Touch()
			local back = place:Inverse()
			Cut.split(patch, function(x, y, z)
				local p = back * V(x, y, z)
				local rim = min(
					P - 0.03 - abs(p.X),
					TOP - 0.05 - p.Y,
					p.Y + H * 1.12 - 0.035 - 0.3 * max(abs(p.X) - P * 0.3, 0) / 0.6
				)
				local s = (p.X + p.Y) / 0.05
				return min(0.007 - abs(rim), abs(s - math.floor(s) - 0.5) * 0.05 - 0.006)
			end, thread)
			w:Put(patch, {
				name = "pocket",
				bind = stiff,
				line = 0.03,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local p = back * V(x, y, z)
						return max(p.X * -1 - 0.09, -p.Y - 0.12)
					end,
				},
			})
			local paper = c.second
			local function on(u: number, v: number, n: number): Vector3
				return place * V(u, v, n)
			end
			local scroll = Sweep.make({
				path = { on(0.03, 0.02, -0.04), on(-0.005, 0.18, -0.012), on(-0.045, 0.37, 0.02) },
				wide = 0.066,
				deep = 0.066,
				sides = 9,
				rings = 3,
				ends = { 0, 0 },
				colour = paper,
				place = true,
			})
			-- Its end shows how it is rolled, and a coral ribbon holds it.
			Cut.split(scroll, function(_, _, _, _, _, _, p)
				if p < 0.97 then
					return -0.1
				end
				return 0.4 - abs(p - 1) * 10
			end, Lay.tone(paper))
			local tip, way = on(-0.045, 0.37, 0.02), (on(-0.045, 0.37, 0.02) - on(-0.005, 0.18, -0.012)).Unit
			Cut.split(scroll, function(x, y, z)
				local d = V(x, y, z) - tip
				if d:Dot(way) < -0.012 then
					return -0.1
				end
				local r = d.Magnitude
				local a = math.atan2(d:Dot(side), d:Dot(OUT)) / (2 * math.pi)
				local s = r / 0.026 - a
				return min(0.006 - abs(s - math.floor(s + 0.5)) * 0.026, 0.058 - r)
			end, w.ink)
			Cut.split(scroll, function(_, _, _, _, _, _, p)
				return 0.018 - abs(p - 0.66) * 0.36
			end, c.accent)
			w:Put(scroll, {
				name = "scroll",
				bind = stiff,
				line = 0.03,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local p = back * V(x, y, z)
						return max(-p.X - 0.02 - 0.22 * (p.Y - 0.1), 0.19 - p.Y)
					end,
				},
			})
		end
		done()
	end,
}

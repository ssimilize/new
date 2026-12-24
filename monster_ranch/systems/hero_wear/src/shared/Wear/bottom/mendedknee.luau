--!native
--[[
	Mended Knee: wide training trousers, gathered into a cream wrap above the ankle. One knee did not last as long as the rest: the patch
	on it is sewn with long stitches, and one of its corners has come loose again.
	Measures: design/hero/anime/limitbreaker.md. They hang as the jacket over them does (Build/Dojo).
]]
local Build = script.Parent.Parent.Parent.Build
local Dojo = require(Build.Dojo)
local Lay = require(Build.Lay)
local Wings = game:GetService("ReplicatedStorage").Systems.HeroWings
local Leaf = require(Wings.Build.Leaf)
local V = Vector3.new

local INK = 0.034
local abs, max, min, sin = math.abs, math.max, math.min, math.sin
local X = 0.4
-- Where the cloth is gathered, and where the wrap ends.
local TIE, LOW = 0.56, 0.34

return {
	id = "mendedknee",
	slot = "bottom",
	name = "Mended Knee",
	set = "limitbreaker",
	tier = 2,
	channels = { "main", "second" },
	make = function(w)
		local Field, Cut, Loft, mix = w.Field, w.Cut, w.Loft, w.Colour.mix
		local c, far = w.colours, w.far
		local cloth, done = Lay.night(w, c.main)
		local cream = c.second
		local function dim(colour: number): number
			return mix(colour, Cut.shade(colour, 1), 0.5)
		end
		local hips = Field.column({
			{ 1.4, 0.4, 0.34, 0.36 },
			{ 1.6, 0.5, 0.4, 0.43 },
			{ 1.8, 0.5, 0.41, 0.42 },
			{ 1.96, 0.455, 0.37, 0.375 },
			{ 2.04, 0.43, 0.35, 0.355 },
		}, 0.1)
		local leg = Field.column({
			{ TIE - 0.03, 0.2, 0.225, 0.235, 0.335 },
			{ TIE + 0.03, 0.285, 0.315, 0.32, 0.365 },
			{ 0.72, 0.335, 0.39, 0.395, 0.392 },
			{ 0.9, 0.355, 0.425, 0.43, X },
			{ 1.1, 0.355, 0.435, 0.44, X },
			{ 1.35, 0.33, 0.425, 0.435, X - 0.015 },
			{ 1.6, 0.285, 0.395, 0.42, X - 0.055 },
			{ 1.75, 0.24, 0.36, 0.38, X - 0.09 },
		}, 0.05)
		local half = Field.both(0.03, Field.join(0.08, hips, leg), Field.plane(-1, 0, 0, 0.002))
		local shape = w.Skin.over(
			half,
			{ -0.06, 0.48, -0.6, 0.9, 2.15, 0.62 },
			if far then 0.125 else 0.137,
			{ colour = cloth }
		)
		local function around(x: number, z: number): number
			return math.atan2(x - X, -z)
		end
		-- Four long folds, from the gathering upwards: { at so many radians, height, lean }.
		local FOLDS = {
			{ -0.42, 1.22, 0.12 },
			{ 0.62, 1.42, -0.1 },
			{ 1.75, 1.2, 0.12 },
			{ 2.75, 1.45, -0.14 },
			{ -2.4, 1.1, 0.1 },
		}
		local function fold(x: number, y: number, z: number, more: number): number
			local a, best = around(x, z), -0.3
			for _, one in FOLDS do
				local t = (y - TIE) / (one[2] - TIE)
				if t > -0.1 and t < 1 then
					local off = a - one[1] - one[3] * t * t
					off = abs((off + math.pi) % (2 * math.pi) - math.pi) * 0.39
					best = max(best, (0.017 + more) * (1 - t) ^ 0.7 - off)
				end
			end
			return best
		end
		if not far then
			-- The cloth goes in where a fold runs.
			for i = 1, #shape.x do
				local x, y, z = shape.x[i], shape.y[i], shape.z[i]
				if y < 1.3 and x > 0.06 then
					local deep = 0
					for _, one in FOLDS do
						local off = around(x, z) - one[1]
						off = (off + math.pi) % (2 * math.pi) - math.pi
						deep += math.exp(-(off / 0.2) ^ 2)
					end
					deep = 1 - 0.07 * min(deep, 1) * math.clamp((1.25 - y) / 0.5, 0, 1)
					shape.x[i], shape.z[i] = X + (x - X) * deep, z * deep
				end
			end
			shape:Touch()
			Cut.split(shape, function(x, y, z)
				return fold(x, y, z, 0)
			end, w.ink)
			-- Behind: the yoke.
			Cut.split(shape, function(x, y, z)
				if z < 0 then
					return -0.2
				end
				return 0.012 - abs(y - 1.52 + 0.05 * abs(x))
			end, w.ink)
		end
		local hang = Dojo.hang(w)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = hang,
			line = INK,
			tones = {
				tint = dim,
				drawn = function(x: number, y: number, z: number): number
					local a = around(x, z)
					return max(
						fold(x + 0.02, y, z, 0.026),
						0.66 + 0.05 * sin(a * 5 + 1) - y,
						0.13 - x - 0.12 * max(0, y - 1.1),
						y - 1.49 + 0.018 * sin(x * 13)
					)
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.1, hips, Field.pair(leg)), 0.05))
		w:Cover(
			Field.pair(
				Field.column({ { 0.5, 0.33, 0.36, 0.36, 0.35 }, { 1.25, 0.38, 0.42, 0.42, 0.37 } }, 0.02)
			)
		)
		-- A shirt is tucked in.
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.05)))

		-- ── The wrap: three slanting windings, each a little over the one below ──
		local step, M = (TIE + 0.02 - LOW) / 3, 0.325
		local list = {}
		local function lean(degrees: number): number
			return 0.03 * sin(math.rad(degrees + 30))
		end
		if far then
			list = { { LOW, 0.2, 0.225, 0.235, M }, { TIE + 0.03, 0.225, 0.25, 0.26, M } }
		else
			for i = 0, 2 do
				local y, r = LOW + step * i, 0.196 + 0.008 * i
				table.insert(list, { y - (if i == 0 then 0 else 0.004), r + 0.004, r + 0.026, r + 0.036, M })
				table.insert(list, { y + step * 0.75, r + 0.026, r + 0.048, r + 0.058, M })
			end
			table.insert(list, { TIE + 0.03, 0.215, 0.235, 0.245, M })
		end
		local wrap = Loft.make(list, {
			sides = if far then 8 else 14,
			crisp = 100,
			colour = cream,
			top = false,
			lift = function(degrees)
				return lean(degrees)
			end,
		})
		local function turn(x: number, y: number, z: number): number
			return y - LOW - lean(math.deg(math.atan2(x - M, -z)))
		end
		if not far then
			Cut.split(wrap, function(x, y, z)
				local t = turn(x, y, z)
				return max(0.0095 - abs(t - step * 0.95), 0.0095 - abs(t - step * 1.95))
			end, mix(w.ink, cream, 0.1))
		end
		w:Put(wrap, {
			name = "wrap",
			pair = true,
			bind = hang,
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local t = turn(x, y, z)
					return max(
						M - 0.11 - x,
						t - 3 * step + 0.05,
						if t > 0 then 0.022 - (t + step * 0.05) % step else 0.1
					)
				end,
			},
		})
		w:Cover(
			Field.pair(
				Field.column({ { LOW - 0.02, 0.24, 0.27, 0.27, M }, { 0.62, 0.27, 0.29, 0.3, M } }, 0.02)
			)
		)

		-- ── The patch, on her left knee only ──
		local whole = Field.join(0.08, hips, Field.pair(leg))
		local MX, MY, R = -X - 0.01, 1.0, 0.135
		local function at(u: number, v: number, off: number): Vector3
			local p = Dojo.on(whole, MX + u, MY + v, -1)
			return p - V(0, 0, off)
		end
		local patch = Leaf.make({
			at = function(u, v)
				local s, t = u * 2 - 1, v * 2 - 1
				-- A square with round corners; the lower one outside has come loose and bends up.
				local r = R * (1 - 0.13 * (s * s * t * t))
				local loose = max(0, -s - t - 0.9) / 1.1
				return at(s * r + 0.02 * loose, t * r + 0.05 * loose, 0.02 + 0.085 * loose)
			end,
			cells = if far then { 2, 2 } else { 5, 5 },
			thick = 0.024,
			colour = cream,
			crisp = 60,
		})
		if not far then
			Cut.split(patch, function(x, y)
				local s, t = (x - MX) / R, (y - MY) / R
				-- Seen where it bends: the line of the bend.
				return min(0.05 - abs(s + t + 1.0), 0.6 - abs(s - t)) * R
			end, mix(cream, w.ink, 0.55))
		end
		w:Put(patch, {
			name = "patch",
			bind = hang,
			line = 0.028,
			thin = false,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					local s, t = (x - MX) / R, (y - MY) / R
					return max(-0.72 - t, -s - t - 1.0)
				end,
			},
		})
		if not far then
			-- Stitches like lashes, on three sides: thread, so they stand out a little.
			local threads = w.Shape.new()
			local owner = threads:Part("ball")
			local function bar(u: number, v: number, du: number, dv: number)
				local a, b = at(u - du, v - dv, 0.036), at(u + du, v + dv, 0.016)
				local way = (b - a).Unit
				local out = V(0, 0, -1)
				local side = way:Cross(out).Unit * 0.0125
				local lift = out * 0.014
				local n = {}
				for i, p in
					{
						a + side,
						a - side,
						b + side * 0.7,
						b - side * 0.7,
						a + lift,
						b + lift,
						a - lift * 2,
						b - lift * 2,
					}
				do
					n[i] = threads:Vertex(p.X, p.Y, p.Z)
				end
				local ink = w.ink
				threads:Quad(n[1], n[3], n[6], n[5], ink, 0.5, owner)
				threads:Quad(n[5], n[6], n[4], n[2], ink, 0.5, owner)
				threads:Triangle(n[1], n[5], n[2], ink, 0.5, owner)
				threads:Triangle(n[3], n[4], n[6], ink, 0.5, owner)
				threads:Quad(n[2], n[4], n[8], n[7], ink, 0.5, owner)
				threads:Quad(n[7], n[8], n[3], n[1], ink, 0.5, owner)
			end
			for i = -1, 1 do
				local t = i * 0.078
				bar(t + 0.004 * i, R * 0.97, 0.007 * i, 0.034)
				bar(R * 0.97, t, 0.034, 0.007 * i)
				if i > -1 then
					bar(-R * 0.97, t + 0.01, -0.034, 0.007 * i)
				end
			end
			threads:Touch()
			if threads:Volume() < 0 then
				threads:Flip()
			end
			w:Put(threads, { name = "stitch", bind = hang, line = false, tones = false, thin = false })
		end
		done()
	end,
}

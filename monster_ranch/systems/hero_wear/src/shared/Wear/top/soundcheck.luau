--!native
-- Soundcheck Jacket: a short puffy white jacket, open over a black top with a star of light; cyan piping, a high collar, dark
-- knitted bands, and a belt with a square buckle.
-- Places are read off the sheet (tools/cells.py encore front:5,8,31,34,44 side:3,9,14,25).
local Arm = require(script.Parent.Parent.Parent.Build.Arm)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Leaf = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Leaf)
local V = Vector3.new

local INK = 0.034
local clamp, abs, max, min, sqrt = math.clamp, math.abs, math.max, math.min, math.sqrt

return {
	id = "soundcheck",
	slot = "top",
	name = "Soundcheck Jacket",
	set = "encore",
	tier = 4,
	channels = { "main", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local white, night, light = c.main, c.metal, c.glow
		local grey = w.Colour.mix(Cut.shade(white, 0.6), night, 0.16) -- in the shade of her head

		-- Trunk and the line around the armhole; the sleeves are two puffs each.
		local arm = Arm.make(w, {
			trunk = {
				{ 2.12, 0.46, 0.44, 0.345 },
				{ 2.26, 0.475, 0.455, 0.355 },
				{ 2.31, 0.51, 0.472, 0.395 },
				{ 2.38, 0.55, 0.485, 0.43 },
				{ 2.48, 0.54, 0.497, 0.41 },
				{ 2.6, 0.53, 0.495, 0.385 },
				{ 2.74, 0.515, 0.46, 0.355 },
				{ 2.86, 0.455, 0.4, 0.33 },
				{ 2.95, 0.385, 0.335, 0.312 },
				{ 3.02, 0.32, 0.285, 0.3 },
				{ 3.07, 0.265, 0.262, 0.265 },
				{ 3.2, 0.262, 0.26, 0.262 },
			},
			r = 0.205,
			r2 = 0.2,
			off = 0.03,
		})
		local trunk = arm.trunk
		local bind = w.Figure.bind("rightshoulder")
		local puffs = Field.column({
			{ -0.93, 0.165, 0.215, 0.205, 0.0, -0.05 },
			{ -0.87, 0.21, 0.275, 0.265, 0.005, -0.05 },
			{ -0.78, 0.237, 0.325, 0.3, 0.005, -0.05 },
			{ -0.66, 0.245, 0.335, 0.31, 0.005, -0.045 },
			{ -0.55, 0.228, 0.31, 0.29, 0.0, -0.04 },
			{ -0.47, 0.192, 0.275, 0.255, -0.005, -0.035 },
			{ -0.42, 0.178, 0.262, 0.243, -0.008, -0.03 },
			{ -0.36, 0.19, 0.27, 0.246, -0.004, -0.035 },
			{ -0.26, 0.2, 0.275, 0.25, 0.0, -0.03 },
			{ -0.12, 0.168, 0.235, 0.225, -0.01, -0.015 },
			{ 0.02, 0.115, 0.17, 0.17, -0.03 },
			{ 0.1, 0.06, 0.1, 0.1, -0.06 },
		}, 0.05)
		local right = Field.put(puffs, bind)
		local left = Field.flip(right)
		local crisp, round = Field.join(0.03, trunk, right, left), Field.join(0.1, trunk, right, left)
		local function jacket(x: number, y: number, z: number): number
			local t = clamp((y - 2.5) / 0.15, 0, 1)
			if t <= 0 then
				return crisp(x, y, z)
			elseif t >= 1 then
				return round(x, y, z)
			end
			local one = crisp(x, y, z)
			return one + (round(x, y, z) - one) * t
		end
		-- Where trunk and sleeve meet, above 0 on the trunk; over the shoulder it runs straight.
		local function seam(x: number, y: number, z: number): number
			local far = arm.hole(x, y, z)
			local t = clamp((y - 2.7) / 0.1, 0, 1)
			return if t <= 0 then far else far + (0.41 - abs(x) - far) * t
		end
		-- Open in front: above 0 on the jacket.
		local function edge(y: number): number
			return 0.247 + max(2.8 - y, 0) * 0.115
		end
		local function open(x: number, y: number, z: number): number
			-- It ends on its band; behind and at her sides under the collar.
			local low = min(if seam(x, y, z) > 0 then y - 2.295 else 0.3, (if z > 0 then 3.0 else 3.12) - y)
			if z > 0 then
				return min(low, 0.3)
			end
			return min(low, abs(x) - edge(y))
		end
		local form = Lay.swell(w, jacket, open, 0.03)
		local body = w.Skin.over(form, { -1.35, 2.1, -0.62, 1.35, 3.2, 0.6 }, 0.12, { colour = night })

		-- The black top: round at the neck, a star of light on it.
		local function neck(x: number, y: number, z: number): number
			if z > 0 then
				return y - 3.0
			end
			local far = sqrt((x / 0.205) ^ 2 + (min(y - 3.02, 0) / 0.155) ^ 2)
			return (1 - far) * 0.17
		end
		Lay.on(w, body, neck, c.skin, INK)
		-- Where top and light have one colour (neon) the star is of the jacket's.
		local function apart(p: number, q: number): number
			local far = 0
			for _, n in { 65536, 256, 1 } do
				far += abs(p // n % 256 - q // n % 256)
			end
			return far
		end
		local shine = if apart(night, light) < 90 then white else light
		local star = Cut.poly(Cut.star(0.2, 0.45, 5))
		Cut.split(body, function(x, y, z)
			return if z < 0 and abs(x) < 0.25 then star(-x, y - 2.585) else -0.3
		end, shine)

		-- The jacket over it.
		Lay.on(w, body, open, white, INK)
		local PIPE = 0.032 -- half of it
		local function pipes(x: number, y: number, z: number): number
			local u = abs(x)
			local hole = seam(x, y, z)
			local best = -0.3
			if hole > 0 then
				-- Across chest and back, and along both edges of the opening.
				best = PIPE - abs(y - 2.565)
				if z < 0 and y < 2.8 then
					best = max(best, PIPE - abs(u - edge(y) - 0.05))
				end
				return min(best, open(x, y, z) - INK / 2)
			end
			local down, p = arm.down(x, y, z)
			-- Around the upper puff, and from the shoulder down its outer side.
			best = PIPE - abs(down - 0.225)
			if p.X > 0 or down < 0 then
				best = max(best, PIPE - abs(p.Z + 0.11))
			end
			return best
		end
		Cut.split(body, pipes, light)
		-- Inside the collar one sees its lining.
		Cut.split(body, function(x, y, z)
			return min(open(x, y, z), y - 2.955 - 0.1 * z)
		end, grey)
		-- The line around the armhole: behind and over the shoulder all of it, in front only from the breast down.
		local function sewn(x: number, y: number, z: number): number
			local much = if z > -0.12
				then 1
				else max(clamp((2.72 - y) / 0.12, 0, 1), clamp((y - 2.86) / 0.05, 0, 1))
			return INK / 2 * much
				- abs(seam(x, y, z) + 0.05 * clamp((2.88 - y) / 0.3, 0, 1))
				- (if much <= 0 then 0.1 else 0)
		end
		Cut.split(body, sewn, w.ink)
		-- Lower down the arm hangs over the jacket: where it goes into it when she stands lies the line of its edge.
		local hang = w.Figure.bind("rightshoulder").Position
		local below = Field.column({
			{ 1.74, 0.7, 0.61, 0.565 },
			{ 1.94, 0.6, 0.535, 0.48 },
			{ 2.08, 0.51, 0.475, 0.39 },
			{ 2.2, 0.515, 0.487, 0.395 },
			{ 2.285, 0.51, 0.48, 0.39 },
			{ 2.38, 0.58, 0.515, 0.46 },
			{ 2.48, 0.57, 0.527, 0.44 },
			{ 2.6, 0.56, 0.525, 0.415 },
			{ 2.74, 0.545, 0.49, 0.385 },
			{ 2.86, 0.48, 0.42, 0.355 },
		}, 0.02)
		local rest = CFrame.new(hang) * CFrame.Angles(math.rad(4), 0, math.rad(13))
		local turned = rest * bind:Inverse()
		Cut.split(body, function(x, y, z, a, b, k)
			if seam(x, y, z) > 0.01 then
				return -0.2
			end
			local down, p = arm.down(x, y, z)
			if down < 0.05 or down > 0.9 or p.X > 0.05 then
				return -0.2
			end
			local q = rest * p
			local far = below(q.X, q.Y, q.Z)
			if abs(far) > 0.08 then
				return -0.05
			end
			-- Where both skins run beside each other it grows slowly: evened out, or the line would become a patch.
			local e = 0.01
			local way = V(
				below(q.X + e, q.Y, q.Z) - far,
				below(q.X, q.Y + e, q.Z) - far,
				below(q.X, q.Y, q.Z + e) - far
			) / e
			local out = turned:VectorToWorldSpace(V(if x < 0 then -a else a, b, k))
			way -= out * way:Dot(out)
			return min(
				INK * 0.6 - abs(far - 0.008) / max(way.Magnitude, 0.12),
				(0.05 - p.X) * 0.8,
				2.74 - q.Y
			)
		end, w.ink)
		-- Creases, drawn in ink, on the arm: { studs down, degrees around it (0 = outside, 90 = in front) }.
		local function at(down: number, degrees: number, side: number, r: number?): Vector3
			local a = math.rad(degrees)
			local p = bind * V(math.cos(a) * (r or 0.26), -down, -0.03 - math.sin(a) * ((r or 0.23) + 0.05))
			return V(p.X * side, p.Y, p.Z)
		end
		local creases, folds = {}, {}
		for _, side in { 1, -1 } do
			table.insert(creases, {
				{
					at(0.415, -75, side, 0.175),
					at(0.435, -30, side, 0.175),
					at(0.435, 10, side, 0.175),
					at(0.42, 46, side, 0.175),
				},
				{ 0, 0.011, 0.012, 0 },
			})
			table.insert(creases, {
				{ V(0.37 * side, 2.83, -0.4), V(0.385 * side, 2.76, -0.42), V(0.41 * side, 2.66, -0.42) },
				{ 0, 0.008, 0.013 },
			})
			-- Soft shade of the puffs.
			table.insert(folds, {
				{ at(0.58, 95, side), at(0.6, 60, side), at(0.68, 30, side) },
				{ 0.012, 0.03, 0 },
			})
			table.insert(
				folds,
				{ { at(0.62, -100, side), at(0.6, -60, side), at(0.67, -25, side) }, { 0.012, 0.03, 0 } }
			)
		end
		local crease = Cut.strokes(creases, form)
		if not w.far then
			Cut.split(body, crease, w.ink)
		end
		local fold = Cut.strokes(folds, form)
		w:Put(body, {
			name = "jacket",
			thin = 1.1,
			line = INK,
			tones = {
				tint = function(colour: number): number
					return if colour == c.skin then Cut.skin(colour) else Lay.tone(colour)
				end,
				drawn = function(x: number, y: number, z: number): number
					local slit = open(x, y, z)
					if slit < 0 then
						-- Her chin on her neck; nothing on the black.
						return if neck(x, y, z) > 0 then y - 2.96 else 0.02 + slit
					end
					local hole = seam(x, y, z)
					if hole > 0 then
						return max(2.355 + 0.02 * math.sin(x * 14) - y, y - 2.9, 0.045 - hole)
					end
					local down, p = arm.down(x, y, z)
					local a = math.atan2(-p.Z, p.X)
					local wave = 0.018 * math.sin(a * 3)
					return max(
						down - 0.765 - wave, -- under the lower puff
						0.032 - abs(down - 0.4 + wave), -- in the valley
						if down < 0.4 then -p.X - 0.13 else -p.X - 0.17,
						fold(x, y, z)
					)
				end,
			},
		})
		w:Cover(function(x, y, z)
			-- (The shoulders of the shirt are higher than those of the drawing.)
			local shoulder = clamp((abs(x) - 0.29) / 0.07, 0, 1) * clamp((y - 2.6) / 0.15, 0, 1)
			return max(jacket(x, y, z) - 0.06 - 0.2 * shoulder, y - 3.1)
		end)

		-- The collar: a band that stands and falls open, with a corner on each side.
		local function both(list: { Vector3 }): { Vector3 }
			local out = {}
			for i = 1, #list do
				out[i] = list[i]
			end
			for i = #list - 1, 1, -1 do
				table.insert(out, V(-list[i].X, list[i].Y, list[i].Z))
			end
			return out
		end
		local base = Leaf.edge(both({
			V(0.25, 2.79, -0.445),
			V(0.285, 2.885, -0.348),
			V(0.345, 2.95, -0.08),
			V(0.315, 2.985, 0.18),
			V(0, 3.0, 0.325),
		}))
		local rim = Leaf.edge(both({
			V(0.555, 3.15, -0.43),
			V(0.45, 3.12, -0.295),
			V(0.43, 3.133, -0.03),
			V(0.355, 3.175, 0.27),
			V(0, 3.2, 0.42),
		}))
		local place = Leaf.between(base, rim)
		local VS = if w.far then 1 else 3
		local SHARES = if w.far
			then { 0, 0.12, 0.3, 0.5, 0.7, 0.88, 1 }
			else {
				0,
				0.05,
				0.1,
				0.15,
				0.21,
				0.28,
				0.35,
				0.42,
				0.5,
				0.58,
				0.65,
				0.72,
				0.79,
				0.85,
				0.9,
				0.95,
				1,
			}
		local collar = Leaf.make({ at = place, cells = { SHARES, VS }, thick = 0.018, colour = white })
		-- Every corner knows where it is on the band: p from her right corner (0) to her left one (1), q up.
		collar.p, collar.q, collar.h = {}, {}, {}
		for n = 1, #collar.x do
			local here, best = V(collar.x[n], collar.y[n], collar.z[n]), math.huge
			for _, u in SHARES do
				for j = 0, VS do
					local far = (place(u, j / VS) - here).Magnitude
					if far < best then
						best = far
						collar.p[n], collar.q[n], collar.h[n] = u, j / VS, 0
					end
				end
			end
		end
		collar:Touch()
		-- Studs from the front edge and from the upper one.
		local LONG, HIGH = 2.4, 0.32
		local function front(p: number): number
			return min(p, 1 - p) * LONG
		end
		-- Lit near its corners, grey under her head.
		Cut.split(collar, function(x, _, z, a, _, k, p, q)
			local far = front(p)
			local inside = x * a + (z + 0.05) * k < 0
			return far - (if inside then 0.2 + 0.1 * q else 0.2 + 0.28 * q)
		end, grey)
		Cut.split(collar, function(x, _, z, a, _, k, p, q)
			local far, up = front(p), (1 - q) * HIGH
			local inside = x * a + (z + 0.05) * k < 0
			local along = 0.024 - abs(up - 0.06)
			local down = 0.024 - abs(far - 0.06)
			local ends = min(up - 0.036, 0.28 - up)
			return if inside
				then max(min(along, 0.24 - far, far - 0.075), min(0.027 - abs(far - 0.1), ends))
				else max(min(along, 0.62 - far, far - 0.031), min(down, ends))
		end, light)
		w:Put(collar, {
			name = "collar",
			bind = "waist",
			thin = false,
			line = INK,
			tones = false,
		})

		-- One band for both: the knitted hem of the jacket, and in front the belt.
		local band = Loft.make({
			{ 2.078, 0.49, 0.455, 0.37 },
			{ 2.112, 0.505, 0.48, 0.385 },
			{ 2.19, 0.515, 0.487, 0.395 },
			{ 2.262, 0.505, 0.482, 0.385 },
			{ 2.296, 0.49, 0.462, 0.37 },
		}, {
			sides = if w.far then 16 else 32,
			bottom = false,
			top = false,
			crisp = 70,
			colour = { w.ink, night, night, w.ink },
		})
		Cut.split(band, function(x, y, z)
			return if z > 0 then -0.3 else min(0.275 - abs(x), y - 2.132, 2.25 - y)
		end, white)
		Cut.line(band, function(x, _, z)
			return if z > 0 then 0.3 else abs(x) - 0.285
		end, 0.026, w.ink)
		Cut.line(band, function(x, _, z)
			return if z > 0 then 0.3 else abs(x) - 0.345
		end, 0.026, w.ink)
		Cut.split(band, function(x, y, z)
			return if z > 0 then -0.3 else 0.02 - sqrt((abs(x) - 0.41) ^ 2 + (y - 2.19) ^ 2)
		end, light)
		w:Put(band, {
			name = "belt",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x, y, z): number
					return max(2.135 - y, if z < 0 then 0.15 - abs(x) else -1)
				end,
			},
		})
		w:Cover(Field.column({ { 2.0, 0.56, 0.5, 0.43 }, { 2.4, 0.56, 0.5, 0.43 } }, 0.02))

		-- The buckle: a plate that stands on the belt.
		local buckle = Loft.make({
			{ -0.03, 0.16, 0.125, 0.125, 0, 0, 5 },
			{ 0.012, 0.16, 0.125, 0.125, 0, 0, 5 },
			{ 0.026, 0.142, 0.107, 0.107, 0, 0, 5 },
		}, { sides = 20, bottom = false, crisp = 60, colour = w.ink })
		local function plate(hu: number, hv: number): any
			return function(x, _, z)
				return min(hu - abs(x), hv - abs(z))
			end
		end
		Cut.split(buckle, function(x, y, z)
			return if y < 0 then -0.1 else (1 - ((abs(x) / 0.133) ^ 5 + (abs(z) / 0.098) ^ 5) ^ 0.2) * 0.11
		end, white)
		Cut.split(buckle, plate(0.086, 0.052), w.ink)
		Cut.split(buckle, plate(0.063, 0.03), light)
		w:Put(buckle, {
			name = "buckle",
			on = "waist",
			at = w.Figure.bind("waist"):Inverse()
				* CFrame.new(0, 2.19, -0.495)
				* CFrame.Angles(math.rad(-90), 0, 0),
			bind = "body",
			thin = false,
			line = false,
			tones = false,
		})

		-- Wide knitted cuffs.
		local cuff = Loft.make({
			{ -1.075, 0.13, 0.14, 0.13, 0, -0.02 },
			{ -1.12, 0.2, 0.243, 0.232, -0.02, -0.05 },
			{ -1.133, 0.22, 0.27, 0.255, -0.02, -0.05 },
			{ -1.095, 0.22, 0.273, 0.258, -0.02, -0.05 },
			{ -0.92, 0.2, 0.256, 0.24, -0.01, -0.05 },
			{ -0.86, 0.19, 0.235, 0.22, 0.005, -0.05 },
		}, {
			sides = if w.far then 10 else 20,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { w.ink, w.ink, w.ink, night, night },
		})
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			-- Its lower edge is painted: a line outside of it would hang in the air, with her wrist between the two.
			line = if w.far
				then INK
				else Lay.own(w, "arm", function(_, y)
					return if y < -1.11 or y > -1.085 and y < -1.065 then 0 else INK
				end),
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y)
					return max(-x - 0.15, y + 0.925)
				end),
			},
		})
	end,
}

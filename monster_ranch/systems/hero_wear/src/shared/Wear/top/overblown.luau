--!native
--[[
	Overblown: a bodice of two rings of mirror foil, blown up until they touch, two balls for sleeves, a golden ring for a collar. Where
	others wear a brooch she has the valve, with a bow on it so that it stays shut. Page: design/hero/lands/foil.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Foil = require(Build.Foil)
local Torso = require(Build.Torso)
local V = Vector3.new
local rad, abs, min, max, sqrt, atan2 = math.rad, math.abs, math.min, math.max, math.sqrt, math.atan2

return {
	id = "overblown",
	slot = "top",
	name = "Overblown",
	set = "dontletgo",
	tier = 4,
	channels = { "main", "accent", "second", "metal", "glow" },
	make = function(w)
		local c, mix, Loft = w.colours, w.Colour.mix, w.Loft
		local far = w.far
		local silver = mix(c.metal, 0xFFFFFF, 0.2)

		-- ── Two rings, one on the other ──
		local WAIST = 2.42
		local trunk = Loft.make({
			{ 1.98, 0.42, 0.35, 0.36 },
			{ 2.02, 0.54, 0.46, 0.46 },
			{ 2.12, 0.605, 0.53, 0.52 },
			{ 2.26, 0.61, 0.54, 0.52 },
			{ 2.36, 0.55, 0.48, 0.465 },
			{ WAIST, 0.475, 0.405, 0.395 },
			{ 2.48, 0.54, 0.47, 0.455 },
			{ 2.6, 0.6, 0.53, 0.5 },
			{ 2.76, 0.575, 0.5, 0.475 },
			{ 2.89, 0.47, 0.4, 0.395 },
			{ 2.98, 0.34, 0.31, 0.32 },
		}, { sides = if far then 10 else 22, crisp = 180, colour = c.main, bottom = false, top = false })
		Foil.mirror(w, trunk, c.main, {
			reach = 0.12,
			step = 0.15,
			weld = function(x: number, y: number, z: number): (number, number)
				return min(abs(y - WAIST), abs(y - 1.99), abs(y - 2.96)), atan2(x, -z) * 0.5
			end,
		})
		w:Put(
			trunk,
			{ name = "bodice", bind = Torso.bind(w), line = 0.034, thin = false, tones = false, far = true }
		)
		w:Cover(w.Field.column({
			{ 1.9, 0.6, 0.52, 0.52 },
			{ 2.6, 0.64, 0.56, 0.54 },
			{ 2.9, 0.6, 0.46, 0.46 },
			{ 3.12, 0.42, 0.38, 0.4 },
		}, 0.03))

		-- ── Two balls for sleeves ──
		local sky = c.accent
		local ball = Loft.make({
			{ -0.56, 0.19 },
			{ -0.52, 0.27 },
			{ -0.42, 0.355 },
			{ -0.26, 0.4 },
			{ -0.09, 0.39 },
			{ 0.06, 0.31 },
			{ 0.16, 0.18 },
			{ 0.2, 0.04 },
		}, { sides = if far then 8 else 16, crisp = 180, colour = sky, bottom = true, top = false })
		Foil.mirror(w, ball, sky, {
			reach = 0.13,
			step = 0.12,
			turn = 40,
			weld = function(x: number, y: number, z: number): (number, number)
				return min(y + 0.56, sqrt(x * x + z * z) + max(0, -0.1 - y) * 3 + 0.02), atan2(x, -z) * 0.32
			end,
		})
		w:Put(ball, {
			name = "sleeve",
			on = "arm",
			bind = "limb",
			line = 0.034,
			thin = false,
			tones = false,
			far = true,
		})
		local cuff = {}
		for i = 0, (if far then 7 else 13) do
			local a = rad(i * 360 / (if far then 8 else 14))
			cuff[i + 1] = V(math.sin(a) * 0.235, -0.575, -math.cos(a) * 0.235)
		end
		w:Put(Clay.roll(w, cuff, 0.05, { closed = true, colour = silver, uneven = 0, sides = 5 }), {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = 0.026,
			thin = false,
			tones = false,
			far = true,
		})
		local back = w.Figure.bind("rightshoulder"):Inverse()
		w:Cover(function(x, y, z)
			local p = back * V(abs(x), y, z)
			return max(sqrt(p.X * p.X + p.Z * p.Z) - 0.37, -0.52 - p.Y, p.Y - 0.16)
		end)

		-- ── The collar: one long ring ──
		local ring, n = {}, if far then 10 else 20
		for i = 0, n - 1 do
			local a = 2 * math.pi * i / n
			ring[i + 1] = V(math.sin(a) * 0.4, 3.0 + 0.02 * math.cos(a), -math.cos(a) * 0.39 + 0.01)
		end
		local collar = Clay.roll(w, ring, 0.105, { closed = true, colour = c.second, uneven = 0, sides = 8 })
		Foil.mirror(w, collar, c.second, { calm = 0.5, seam = 0 })
		w:Put(
			collar,
			{ name = "collar", bind = Torso.bind(w), line = 0.03, thin = false, tones = false, far = true }
		)

		-- ── The valve, and its bow ──
		if far then
			return
		end
		local at = CFrame.new(0, 2.64, -0.5) * CFrame.Angles(rad(-90 + 8), 0, 0) -- +Y of it looks ahead
		local home = w.Figure.bind("waist"):Inverse()
		local own = { on = "waist", bind = Torso.bind(w), thin = false, tones = false, line = 0.026 }
		local SIZE = 1.45 -- (as small as a real one nobody knew what it was)
		local function put(shape: any, name: string, place: CFrame)
			local o = table.clone(own)
			for i = 1, #shape.x do
				shape.x[i], shape.y[i], shape.z[i] = shape.x[i] * SIZE, shape.y[i] * SIZE, shape.z[i] * SIZE
			end
			shape:Touch()
			o.name, o.at = name, home * at * (CFrame.new(place.Position * SIZE) * place.Rotation)
			w:Put(shape, o)
		end
		put(
			Loft.make({
				{ -0.05, 0.1 },
				{ 0.03, 0.095 },
				{ 0.05, 0.05 },
				{ 0.12, 0.045 },
				{ 0.17, 0.1 },
				{ 0.19, 0.095 },
			}, { sides = 9, crisp = 50, colour = silver }),
			"valve",
			CFrame.identity
		)
		for side = 1, -1, -2 do
			local loop = Loft.make({
				{ 0.0, 0.03, 0.03 },
				{ 0.07, 0.1, 0.055 },
				{ 0.17, 0.135, 0.065 },
				{ 0.25, 0.1, 0.05 },
				{ 0.285, 0.02, 0.012 },
			}, { sides = 9, crisp = 180, colour = c.second })
			Foil.mirror(w, loop, c.second, { calm = 0.6 })
			put(loop, "bow", CFrame.new(0, 0.09, 0) * CFrame.Angles(0, 0, rad(-78 * side)))
			local tail = Loft.make({
				{ 0.0, 0.02, 0.012 },
				{ 0.1, 0.045, 0.014 },
				{ 0.24, 0.06, 0.014 },
			}, { sides = 6, crisp = 40, colour = c.second })
			put(
				tail,
				"tail",
				CFrame.new(0, 0.08, 0.03)
					* CFrame.Angles(rad(90), 0, 0)
					* CFrame.Angles(0, 0, rad(-24 * side))
			)
		end
	end,
}

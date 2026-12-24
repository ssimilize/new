--!native
--[[
	Lunar Lunch: a white rocket pack as round as an egg, with an orange nozzle that looks like an eye. It holds air for an hour
	and cheese for three. While she flies the nozzle glows.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Lay = require(HeroWear.Build.Lay)
local Sweep = require(script.Parent.Parent.Parent.Build.Sweep)

local V = Vector3.new

local MIDDLE = V(0, 2.46, 1.0)

return {
	id = "lunarlunch",
	slot = "pack",
	name = "Lunar Lunch",
	set = "firstcheese",
	tier = 3,
	channels = { "main", "accent", "glow", "metal" },
	make = function(w)
		local Cut, Loft, Colour = w.Cut, w.Loft, w.Colour
		local c = w.colours
		local white, orange = c.main, c.accent
		local rows = {}
		local RINGS = if w.far then 6 else 11
		for i = 0, RINGS do
			local a = -math.pi / 2 + math.pi * (0.02 + 0.96 * i / RINGS)
			local wide = math.cos(a)
			rows[i + 1] =
				{ MIDDLE.Y + 0.84 * math.sin(a), 0.7 * wide, 0.46 * wide, 0.55 * wide, 0, MIDDLE.Z, 2.1 }
		end
		local tank = Loft.make(rows, { sides = if w.far then 10 else 22, crisp = 100, colour = white })
		-- The seams bend with the egg: two thin ones in orange, three in ink.
		if not w.far then
			local seam = Colour.mix(Lay.tone(white), w.ink, 0.62)
			for _, one in
				{
					{ 2.92, 0.05, seam, 0.012 },
					{ 2.52, 0, orange, 0.013 },
					{ 2.475, 0, seam, 0.01 },
					{ 2.0, -0.05, seam, 0.011 },
					{ 1.9, -0.06, seam, 0.013 },
				}
			do
				Cut.split(tank, function(x, y)
					return one[4] - math.abs(y - one[1] + one[2] * 1.6 * x * x)
				end, one[3])
			end
		end
		Cut.split(tank, function(x, y, z)
			return if y < 3 then -0.1 else 0.24 - math.sqrt(x * x + ((z - MIDDLE.Z) * 1.3) ^ 2)
		end, Colour.mix(white, c.glow, 0.3))
		-- An orange belt round its front edge: where it is strapped on.
		Lay.on(w, tank, function(_, _, z)
			return 0.06 - math.abs(z - MIDDLE.Z + 0.33)
		end, orange, 0.026)
		Cut.split(tank, function(x, y, z)
			return if z < MIDDLE.Z + 0.2 then -0.1 else 0.4 - math.sqrt(x * x + (y - 2.5) ^ 2)
		end, w.ink)
		w:Put(tank, {
			name = "tank",
			bind = "waist",
			line = 0.036,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local bow = 0.32 * x * x
					return math.max(1.92 + bow - y, -x - 0.5 + 0.12 * math.abs(y - 2.4), MIDDLE.Z - 0.28 - z)
				end,
			},
		})

		-- ── The nozzle ──
		local AT = V(0, 2.5, MIDDLE.Z + 0.53)
		local path = {}
		local MANY = if w.far then 8 else 14
		for i = 0, MANY do
			local a = i / MANY * math.pi * 2
			path[i + 1] = AT + V(math.cos(a) * 0.275, math.sin(a) * 0.275, 0)
		end
		local ring = Sweep.make({
			path = path,
			wide = 0.09,
			out = V(1, 0, 0),
			sides = if w.far then 5 else 8,
			rings = if w.far then 9 else 19,
			ends = { 0, 0 },
			colour = orange,
		})
		w:Put(ring, {
			name = "nozzle",
			bind = "waist",
			line = 0.032,
			thin = false,
			far = true,
			finish = "satin",
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					-- Shade in the lower half outside and in the upper half inside.
					local far = math.sqrt(x * x + (y - AT.Y) ^ 2)
					return if far > 0.27 then AT.Y - 0.14 - y else y - AT.Y - 0.12
				end,
			},
		})
		local disc = Loft.make({
			{ -0.03, 0.22, 0.22, 0.22 },
			{ 0.02, 0.22, 0.22, 0.22 },
			{ 0.03, 0.12, 0.12, 0.12 },
		}, { sides = if w.far then 8 else 16, crisp = 40, colour = Colour.mix(orange, w.ink, 0.72) })
		disc = w.Shape.new():Add(disc, CFrame.new(AT) * CFrame.Angles(math.rad(90), 0, 0))
		Cut.split(disc, function(x, y, z)
			return if z < AT.Z + 0.01 then -0.1 else 0.165 - math.sqrt(x * x + (y - AT.Y) ^ 2)
		end, Colour.mix(white, c.glow, 0.22))
		w:Put(disc, {
			name = "eye",
			bind = "waist",
			line = false,
			thin = false,
			tones = false,
			far = true,
		})
	end,
}

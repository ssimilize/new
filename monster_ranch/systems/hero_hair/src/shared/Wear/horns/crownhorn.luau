--!native
-- Two heavy cream horns that sweep back and hook up, each with three golden rings.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

return {
	id = "crownhorn",
	slot = "horns",
	name = "Ringed Dragon Horns",
	set = "dragonlord",
	tier = 3,
	channels = { "accent", "metal" },
	make = function(w)
		Painted(w)
		local c, head = w.colours, w.M.head
		local root = w.Colour.mix(c.accent, 0x9A6A4A, 0.42)
		local horn, tube = Tube.make(w, {
			path = {
				head + V(0.62, 0.36, 0.06),
				head + V(1.02, 0.74, 0.14),
				head + V(1.38, 1.16, 0.32),
				head + V(1.44, 1.6, 0.42),
				head + V(1.2, 1.98, 0.34),
				head + V(0.88, 2.2, 0.16),
			},
			wide = { 0.33, 0.33, 0.29, 0.22, 0.13, 0 },
			sides = 10,
			rings = 9,
			colour = c.accent,
		})
		-- Darker where it leaves the hair.
		w.Cut.split(horn, function(x, y)
			return 0.98 - (x - head.X) * 0.9 - (y - head.Y - 0.8) * 0.5
		end, root)
		w:Put(horn, {
			name = "horn",
			bind = "neck",
			home = "neck",
			pair = true,
			finish = "satin",
			line = 0.03,
			far = true,
		})
		local rings = w.Shape.new()
		for i, t in { 0.3, 0.38, 0.46 } do
			local at, r = tube.at(t)
			local lean = CFrame.Angles(math.rad(({ 6, -5, 4 })[i]), 0, math.rad(({ -4, 7, 13 })[i]))
			rings:Add(
				Small.ring(w, r + 0.045, 0.06, c.metal, { sides = 12, around = 3, half = true }),
				at * lean
			)
		end
		w:Put(rings, {
			name = "horn rings",
			bind = "neck",
			home = "neck",
			pair = true,
			finish = "gold",
			line = 0.02,
			far = false,
		})
	end,
}

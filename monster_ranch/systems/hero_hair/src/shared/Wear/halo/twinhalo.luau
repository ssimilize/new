--!native
-- Two halos: a thin golden ring, and above it a ring of small stars.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Small = require(Build.Small)

return {
	id = "twinhalo",
	slot = "halo",
	name = "Halo and Star Ring",
	set = "sixwings",
	tier = 4,
	channels = { "metal" },
	make = function(w)
		local c = w.colours
		-- Leaning a little to the front, so that it is an open ring from every side.
		local place = CFrame.new(w.M.head + V(0, 1.5, 0.04)) * CFrame.Angles(math.rad(3), 0, 0)
		local function put(name: string, shape: any, line: number, far: any)
			w:Put(shape, {
				name = name,
				at = nil,
				bind = "neck",
				home = "neck",
				finish = "gold",
				line = line,
				thin = if w.far then false else nil, -- few faces already: thinned again a ring tears
				far = far,
			})
		end
		put(
			"ring",
			w.Shape
				.new()
				:Add(Small.ring(w, 0.94, 0.1, c.metal, { sides = 20, around = 5, high = 0.9 }), place),
			0.024,
			true
		)
		local many = if w.far then 6 else 7
		local stars = w.Shape.new()
		for i = 0, many - 1 do
			local a = math.pi * 2 * i / many
			-- Upright, its flat side outwards.
			local star = w.Loft.star(0.25, 0.54, 0.13, c.metal)
			stars:Add(
				star,
				place * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.6, -1) * CFrame.Angles(math.rad(-90), 0, 0)
			)
		end
		put("stars", stars, 0.02, false)
		if not w.far then
			put(
				"thread",
				w.Shape.new():Add(
					Small.ring(
						w,
						0.88,
						0.022,
						w.Colour.mix(c.metal, 0x8A5210, 0.3),
						{ sides = 18, around = 3 }
					),
					place * CFrame.new(0, 0.6, 0)
				),
				0,
				false
			)
		end
	end,
}

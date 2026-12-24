--!native
-- Two heavy cream horns that sweep back and hook up, each with three golden rings.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

-- The rings are loose: they hop up the horn when she lands and ring as they fall back; the awakening makes them climb.
local function rings(side: number): any
	local along = V(0.42 * side, 0.5, 0.16).Unit
	return {
		if side > 0 then "right" else "left",
		V(1.24 * side, 1, 0.24),
		function(s, own)
			local up = Act.spring(own, side, math.clamp(math.abs(s.jolt.Y) * 0.0014, 0, 0.12), 17, 0.14, s.dt)
			up += s.lift * (0.1 + 0.04 * math.sin(s.time * 11 + side))
			local fast = math.clamp((s.speed - 14) / 20, 0, 1)
			local shake = Act.spring(own, "t" .. side, math.clamp(s.jolt.X * 0.05, -8, 8), 21, 0.12, s.dt)
			return CFrame.new(along * math.clamp(up, -0.03, 0.17))
				* CFrame.Angles(math.rad(fast * 3 * math.sin(s.time * 29 + side)), 0, math.rad(shake))
		end,
	}
end
local ACTS = { rings(1), rings(-1) }

return {
	id = "crownhorn",
	slot = "horns",
	name = "Ringed Dragon Horns",
	set = "dragonlord",
	tier = 3,
	channels = { "accent", "metal" },
	live = require(Live.Horns),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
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
		for side = 1, -1, -2 do
			w:Spot("horn", "neck", head + V(0.88 * side, 2.2, 0.16))
		end
		local rings = w.Shape.new()
		for i, t in { 0.3, 0.38, 0.46 } do
			local at, r = tube.at(t)
			local lean = CFrame.Angles(math.rad(({ 6, -5, 4 })[i]), 0, math.rad(({ -4, 7, 13 })[i]))
			rings:Add(
				Small.ring(w, r + 0.05, 0.075, c.metal, { sides = 13, around = 5 }), -- round, as on the sheet
				at * lean
			)
		end
		w:Put(rings, {
			name = "horn rings",
			bind = if w.far
				then "neck"
				else function(x, y, z, out)
					return (if x > 0 then act.right else act.left)(x, y, z, out)
				end,
			home = "neck",
			pair = true,
			finish = "gold",
			line = 0.02,
			far = false,
		})
	end,
}

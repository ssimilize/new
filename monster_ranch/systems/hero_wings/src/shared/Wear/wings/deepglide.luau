--!native
--[[
	Deep Glide: the wings of a manta ray, broad where they begin and pointed where they end, dark like deep water, with
	lights along the edge. One slow wave goes through them and is gone.
]]
local Build = script.Parent.Parent.Parent.Build
local Panel = require(Build.Panel)
local Tint = require(Build.Tint)

local V = Vector3.new

local SPOTS = {}
for n = 0, 16 do
	SPOTS[n + 1] = {
		0.35 + 2.1 * ((n * 0.618034) % 1),
		-0.62 + 0.95 * ((n * 0.754877 + 0.2) % 1),
		0.03 + 0.035 * ((n * 3) % 4) / 3,
	}
end

return {
	id = "deepglide",
	slot = "wings",
	name = "Deep Glide",
	tier = 3,
	channels = { "main", "glow", "accent" },
	make = function(w)
		local c, mix, soft = w.colours, w.Shape.Colour.mix, w.Bind.soft
		local deep = if Tint.bright(c.main) > 0.3 then mix(w.Cut.shade(c.main, 1), 0x10244E, 0.72) else c.main
		local sea = mix(deep, c.glow, 0.42)
		Panel.put(w, {
			name = "manta",
			root = V(0.22, 2.74, 0.72),
			way = V(1.9, 0.62, 0.86),
			top = {
				{ 0, 0.02 },
				{ 0.25, 0.4 },
				{ 0.8, 0.56 },
				{ 1.5, 0.52 },
				{ 2.3, 0.26 },
				{ 3.0, -0.12 },
				{ 3.5, -0.62 },
			},
			bottom = {
				{ 0, -0.02 },
				{ 0.2, -0.62 },
				{ 0.7, -0.96 },
				{ 1.4, -0.86 },
				{ 2.2, -0.66 },
				{ 2.9, -0.62 },
				{ 3.5, -0.62 },
			},
			bow = 0.24,
			thick = if w.far then 0.1 else 0.13,
			cells = { 14, 4 },
			finish = "shine",
			line = 0.034,
			tones = { depth = 0.4, level = 0 },
			colour = function(a, b)
				return mix(deep, sea, soft(0.4, 3.2, a + math.max(0, -b) * 0.6))
			end,
			paint = function(shape, flat, rim)
				-- A pale belly line, the lit edge, and lights like plankton.
				w.Cut.split(shape, function(x, y, z)
					local a, b = flat(x, y, z)
					local ribs = math.abs((a * 0.9 + b * 0.55) % 0.42 - 0.21)
					return math.min(0.02 - ribs, b + 0.62, 0.02 - b + 0.14 * a, 1.7 - a, a - 0.35)
				end, mix(deep, c.glow, 0.6))
				w.Cut.split(shape, function(x, y, z)
					local a, b = flat(x, y, z)
					return 0.05 + 0.035 * soft(0.6, 3, a) - rim(a, b)
				end, c.glow)
				w.Cut.split(shape, function(x, y, z)
					local a, b = flat(x, y, z)
					local best = -1
					for _, one in SPOTS do
						local dx, dy = a - one[1], b - one[2]
						best = math.max(best, one[3] - math.sqrt(dx * dx + dy * dy))
					end
					return best
				end, mix(c.glow, 0xFFFFFF, 0.6))
			end,
			move = Panel.fly(w, {
				phase = 0,
				tilt = 58,
				spread = 4,
				up = -3,
				clap = 20,
				beat = 26,
				slow = 11,
				fold = 22,
				seed = 0,
			}),
		})
	end,
}

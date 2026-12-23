--!native
-- Half an eggshell that never quite came off: broken along its edge, tilted over one ear, a curl of down out of its top.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Shell = require(Build.Shell)

-- The broken edge: heights at the corners of the teeth, all the way around; no two are alike.
local TEETH = {
	0.2,
	-0.2,
	0.23,
	-0.2,
	0.2,
	-0.21,
	0.17,
	-0.2,
	0.21,
	-0.22,
	0.17,
	-0.18,
	0.17,
	-0.22,
	0.22,
	-0.16,
	0.24,
	-0.24,
	0.21,
	-0.21,
	0.17,
	-0.16,
}

return {
	id = "eggcap",
	slot = "hat",
	name = "Still in the Shell",
	set = "hatched",
	tier = 2,
	channels = { "main", "second" },
	make = function(w)
		Painted(w)
		local c, head = w.colours, w.M.head
		local mix = w.Colour.mix
		local form = w.Field.egg(0.12, 0.32, 0.08, 1.62, 1.54, 1.56)
		local many = #TEETH
		local function line(turn: number): number
			local f = (turn % 360) / 360 * many
			local i, s = math.floor(f), f % 1
			local jag = TEETH[i % many + 1] * (1 - s) + TEETH[(i + 1) % many + 1] * s
			local a = math.rad(turn)
			-- Lower behind and over her right ear.
			return 0.62 + 0.26 * math.cos(a) - 0.4 * math.sin(a) + jag
		end
		Press(w, function(a, b, z)
			-- Hair just under the edge is drawn in with it.
			local free = math.max(line(Shell.turn(a, z)) + 0.06 - b, 0)
			return if free > 0.34 then -1 else form(a, b, z) + 0.1 - free * 0.45
		end)
		local shell = Shell.make(w, {
			form = form,
			line = line,
			edge = 0.045,
			thin = 0.85,
			soft = 0.1,
			step = 180 / many,
			back = 180 / many,
			rows = 6,
			wall = 0.13,
		})
		local shade = mix(c.main, 0xB9A6E4, 0.62)
		Shell.put(w, shell, {
			name = "shell",
			finish = "matt",
			colour = c.main,
			ink = 0.034,
			tones = false,
			shapes = {
				{
					-- One big shadow on the low side, its edge as round as the egg.
					field = function(a, b, z)
						local x, y, k = a - 0.12, b - 0.32, z - 0.08
						return (0.72 * x - 0.46 * y + 0.24 * k - 0.82) * 0.8
					end,
					colour = shade,
				},
				{
					-- A light where the lamp stands.
					field = function(a, b, z)
						return 0.17
							- math.sqrt(
								((a + 0.42) * 0.8 + (b - 1.62) * 0.5) ^ 2 * 0.34
									+ ((b - 1.62) * 0.9 - (a + 0.42) * 0.3) ^ 2 * 1.6
									+ math.max(z + 0.2, 0) ^ 2
							)
					end,
					colour = 0xFFFFFF,
				},
				{
					-- How thick the shell is, seen from below.
					field = function(a, b, z)
						return math.min(0.045 - (b - line(Shell.turn(a, z))), -0.05 - form(a, b, z))
					end,
					colour = mix(shade, 0x6E5AA8, 0.35),
				},
				{
					-- The broken edge, drawn: hair lies so close under it that no outline would show.
					field = function(a, b, z)
						return math.min(0.045 - (b - line(Shell.turn(a, z))), form(a, b, z) + 0.05)
					end,
					colour = 0x2B1D3C,
				},
			},
		})
		-- The curl of down.
		local gold, deep = c.second, mix(c.second, 0xE59F08, 0.75)
		local top = head + V(-0.1, 1.82, 0.08)
		local shape = w.Lock.make({
			path = {
				top,
				top + V(-0.06, 0.3, 0),
				top + V(-0.34, 0.56, 0),
				top + V(-0.72, 0.56, 0),
				top + V(-0.98, 0.26, 0),
			},
			wide = { 0.05, 0.2, 0.26, 0.22, 0 },
			thick = 0.62,
			flat = true,
			out = V(0, 0, -1),
			rings = 12,
			colour = function()
				return gold
			end,
		})
		w.Cut.split(shape, function(_, _, _, nx, ny)
			return -0.12 - 0.8 * ny - 0.35 * nx
		end, deep)
		w:Put(shape, {
			name = "curl",
			bind = "neck",
			home = "neck",
			finish = "matt",
			line = 0.03,
			far = true,
			tones = false,
		})
	end,
}

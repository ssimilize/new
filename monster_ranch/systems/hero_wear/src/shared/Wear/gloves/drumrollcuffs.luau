--!native
-- Drum Roll Cuffs: wide cuffs turned back, a cream band with golden diamonds over turquoise with a round button. Her hands are bare.
-- All places are read off the sheet (tools/cells.py windup grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "drumrollcuffs",
	slot = "gloves",
	name = "Drum Roll Cuffs",
	set = "windup",
	tier = 2,
	channels = { "main", "second", "glow", "metal" },
	make = function(w)
		local Cut, mix = w.Cut, w.Colour.mix
		local c = w.colours
		local cloth, gold = c.main, mix(c.metal, c.glow, 0.5)
		local cream = mix(c.second, c.glow, 0.34)
		local Z = -0.035
		-- (Ten corners from afar: a little wider, or her wrist comes through the flats.)
		local wide = if w.far then 1.08 else 1
		local cuff = w.Loft.make({
			{ -1.17, 0.15 * wide, 0.18 * wide, 0.17 * wide, 0, Z },
			{ -1.245, 0.195 * wide, 0.245 * wide, 0.235 * wide, 0, Z },
			{ -1.262, 0.201 * wide, 0.256 * wide, 0.246 * wide, 0, Z },
			{ -1.24, 0.21 * wide, 0.266 * wide, 0.256 * wide, 0, Z },
			{ -1.1, 0.21 * wide, 0.266 * wide, 0.256 * wide, 0, Z },
			{ -0.95, 0.205 * wide, 0.261 * wide, 0.251 * wide, 0, Z },
			{ -0.81, 0.2 * wide, 0.257 * wide, 0.247 * wide, 0, Z },
			{ -0.795, 0.185 * wide, 0.24 * wide, 0.23 * wide, 0, Z },
			{ -0.82, 0.155 * wide, 0.19 * wide, 0.18 * wide, 0, Z },
		}, {
			sides = if w.far then 10 else 24,
			bottom = false,
			top = false,
			crisp = 60,
			colour = {
				Lay.tone(cloth),
				cloth,
				cloth,
				cloth,
				cream,
				cream,
				cream,
				cream,
			},
		})
		Cut.split(cuff, function(_, y)
			return -1.095 - y
		end, cloth)
		if not w.far then
			Cut.line(cuff, function(_, y)
				return y + 1.095
			end, INK * 0.8, w.ink)
			-- Two diamonds and a button at the outer side: u around the arm to the front.
			local function round(x: number, z: number): number
				return math.atan2(-(z - Z), x) * 0.24
			end
			local function diamonds(x: number, y: number, z: number): number
				local u = math.abs(round(x, z) - 0.06) - 0.105
				return (0.062 - math.abs(u) * 1.1 - math.abs(y + 0.955) * 0.85) * 0.75
			end
			local function button(x: number, y: number, z: number): number
				return 0.047 - math.sqrt((round(x, z) - 0.06) ^ 2 + (y + 1.18) ^ 2)
			end
			Lay.on(w, cuff, diamonds, gold, 0.018)
			Lay.on(w, cuff, button, gold, 0.022)
			Cut.split(cuff, function(x, y, z)
				return 0.014 - math.sqrt((round(x, z) - 0.07) ^ 2 + (y + 1.167) ^ 2)
			end, mix(gold, 0xFFFFFF, 0.6))
		end
		w:Put(cuff, {
			name = "cuff",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x: number, y: number, z: number): number
					return math.max(-x - 0.11 + 0.2 * z, if y < -1.095 then y + 1.13 else -1, -1.225 - y)
				end),
			},
		})
	end,
}

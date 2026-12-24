--!native
-- Hot Mitts: tin mittens with a rolled cuff. For everything that comes out of a slot. The mitten is her whole hand.
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local V = Vector3.new
local INK = 0.036

return {
	id = "hotmitts",
	slot = "gloves",
	name = "Hot Mitts",
	set = "toasted",
	tier = 1,
	channels = { "main" },
	make = function(w, look)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local tin = w.colours.main
		local pale = w.Colour.mix(tin, 0xFFFFFF, 0.88)
		local THUMB = Field.rod({ -0.13, -1.3, -0.26 }, { -0.2, -1.53, -0.33 }, 0.12, 0.13)
		local mitt = Loft.make({
			{ -1.86, 0.07, 0.09, 0.09, 0.03 },
			{ -1.83, 0.16, 0.19, 0.19, 0.03 },
			{ -1.75, 0.235, 0.28, 0.28, 0.02 },
			{ -1.62, 0.28, 0.335, 0.33, 0.01 },
			{ -1.46, 0.285, 0.345, 0.335, 0 },
			{ -1.27, 0.23, 0.275, 0.275, 0 },
			-- the cuff
			{ -1.265, 0.26, 0.305, 0.305, 0 },
			{ -1.235, 0.28, 0.325, 0.325, 0 },
			{ -1.13, 0.28, 0.325, 0.325, 0 },
			{ -1.1, 0.26, 0.305, 0.305, 0 },
			{ -1.1, 0.2, 0.24, 0.24, 0 },
		}, {
			sides = if w.far then 6 else 13,
			top = false,
			crisp = 60,
			colour = tin,
		})
		local function own(field: any): any
			return Lay.own(w, "arm", field)
		end
		if not w.far then
			Cut.split(mitt, function(_, y)
				return 0.014 - math.abs(y + 1.258)
			end, w.ink)
			Cut.split(mitt, function(x, y, z)
				return if y > -1.3 then -0.1 else 0.024 - math.abs(THUMB(x, y, z) - 0.008)
			end, w.ink)
		end
		Cut.split(mitt, function(x, y, z)
			-- Two lights: a window on the back of the hand, a dash on the cuff.
			local u = x * 0.62 + z * 0.78
			if x - z < 0 then
				return -0.3
			end
			return math.max(
				math.min(0.065 - math.abs(u - 0.02 + (y + 1.5) * 0.18), 0.115 - math.abs(y + 1.5)),
				math.min(0.09 - math.abs(u), 0.022 - math.abs(y + 1.175))
			)
		end, pale)
		w:Put(mitt, {
			name = "mitt",
			on = "arm",
			bind = "limb",
			line = INK,
			thin = false,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = own(function(x, y, z)
					return math.max(-1.7 + 0.3 * z * z - y + 0.1 * x, -x - 0.2)
				end),
			},
		})
		if not w.far then
			w:Put(
				Egg.make(w, {
					{
						at = V(-0.17, -1.42, -0.28),
						r = { 0.125, 0.2, 0.14 },
						turn = CFrame.Angles(math.rad(14), 0, math.rad(-12)),
					},
				}, { colour = tin, sides = if w.far then 5 else 8, rings = if w.far then 3 else 6 }),
				{
					name = "thumb",
					on = "arm",
					bind = "limb",
					line = INK,
					tones = {
						tint = Lay.tone,
						drawn = own(function(_, y)
							return -1.56 - y
						end),
					},
				}
			)
		end
		w:Cover(
			Field.pair(
				Field.put(
					Field.column({ { -1.9, 0.34, 0.4, 0.4 }, { -1.1, 0.28, 0.34, 0.34 } }, 0.02),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		look.body = look.body or {}
		look.body.gloves = true -- last: a pair that failed leaves her hands
	end,
}

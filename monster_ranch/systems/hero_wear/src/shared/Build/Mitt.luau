--!native
--[[
	Mitt: a stuffed mitten that is her whole hand: one round paw, a thumb of its own, a thick roll at the wrist. For space suits,
	heroes, ovens and snowball fights.

		Mitt.put(w, look, { colour, roll = colour of the roll, wide = 1 })     look.body.gloves is set last: when the piece fails, her
		                                                                        hands are still there
]]
local Egg = require(script.Parent.Egg)
local Lay = require(script.Parent.Lay)
local V = Vector3.new

local INK = 0.036
local ROLL = -1.068 -- where the roll begins, in the space of the arm

local Mitt = {}

function Mitt.put(w: any, look: any, o: any)
	local Field, Cut, Loft = w.Field, w.Cut, w.Loft
	local colour, roll = o.colour, o.roll or o.colour
	local k = o.wide or 1
	local thumb = Field.rod(
		{ -0.12 * k, -1.18, -0.24 * k },
		{ -0.19 * k, -1.42, -0.31 * k },
		0.12 * k,
		0.13 * k
	)
	local rows = {
		{ -1.73, 0.08, 0.1, 0.1, 0.03 },
		{ -1.69, 0.175, 0.21, 0.21, 0.02 },
		{ -1.58, 0.245, 0.3, 0.3, 0.02 },
		{ -1.42, 0.275, 0.335, 0.33, 0.01 },
		{ -1.24, 0.26, 0.31, 0.31, 0 },
		{ -1.085, 0.225, 0.275, 0.275, 0 },
		{ -1.07, 0.275, 0.335, 0.335, 0 },
		{ -1.0, 0.3, 0.36, 0.36, 0 },
		{ -0.88, 0.295, 0.355, 0.355, 0 },
		{ -0.815, 0.25, 0.31, 0.31, 0 },
		{ -0.81, 0.18, 0.24, 0.24, 0 },
	}
	for _, row in rows do
		for n = 2, 5 do
			row[n] *= k
		end
	end
	local paw = Loft.make(rows, {
		sides = if w.far then 6 else 14,
		top = false,
		crisp = 60,
		colour = colour,
	})
	if roll ~= colour then
		Lay.on(w, paw, function(_, y)
			return y - ROLL
		end, roll, 0.03)
	else
		Cut.split(paw, function(_, y)
			return 0.02 - math.abs(y - ROLL)
		end, w.ink)
	end
	if not w.far then
		Cut.split(paw, function(x, y, z)
			return if y > -1.16 then -0.1 else 0.022 - math.abs(thumb(x, y, z) - 0.008)
		end, w.ink)
	end
	local function own(field: any): any
		return Lay.own(w, "arm", field)
	end
	w:Put(paw, {
		name = "mitt",
		on = "arm",
		bind = "limb",
		line = INK,
		thin = false,
		far = true,
		tones = {
			tint = Lay.tone,
			drawn = own(function(x, y, z)
				if y > ROLL then
					return math.max(-0.99 - y, -x - 0.2)
				end
				return math.max(-1.6 + 0.3 * z * z - y + 0.1 * x, -x - 0.2, y + 1.13)
			end),
		},
	})
	if not w.far then
		w:Put(
			Egg.make(w, {
				{
					at = V(-0.16 * k, -1.3, -0.27 * k),
					r = { 0.125 * k, 0.2, 0.14 * k },
					turn = CFrame.Angles(math.rad(14), 0, math.rad(-12)),
				},
			}, { colour = colour, sides = 8, rings = 6 }),
			{
				name = "thumb",
				on = "arm",
				bind = "limb",
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = own(function(_, y)
						return -1.43 - y
					end),
				},
			}
		)
	end
	w:Cover(
		Field.pair(
			Field.put(
				Field.column(
					{ { -1.8, 0.34 * k, 0.4 * k, 0.4 * k }, { -0.9, 0.28 * k, 0.34 * k, 0.34 * k } },
					0.02
				),
				w.Figure.bind("rightshoulder")
			)
		)
	)
	look.body = look.body or {}
	look.body.gloves = true
end

return Mitt

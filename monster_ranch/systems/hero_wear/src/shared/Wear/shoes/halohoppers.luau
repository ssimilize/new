--!native
-- Halo Hoppers: golden sandals on a thick sole, one broad strap over the foot and a small one around the heel.
-- All places are read off the sheet (tools/cells.py sixwings grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "halohoppers",
	slot = "shoes",
	name = "Halo Hoppers",
	set = "sixwings",
	tier = 2,
	channels = { "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local gold = c.metal
		local bright = w.Colour.mix(gold, c.glow, 0.4)
		local X = 0.32
		local function tint(colour: number): number
			return if colour == bright
				then gold
				elseif colour == c.skin then Cut.skin(colour)
				else Lay.tone(colour)
		end
		local worn = {
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
		}
		local function put(shape: any, name: string, line: any, drawn: any)
			local o: any = table.clone(worn)
			o.name, o.line, o.tones = name, line, { tint = tint, drawn = drawn }
			w:Put(shape, o)
		end

		local foot = Field.column({
			{ 0.22, 0.22, 0.48, 0.3, X, 0, 2.3 },
			{ 0.29, 0.262, 0.53, 0.335, X, 0, 2.5 },
			{ 0.36, 0.27, 0.535, 0.34, X, 0, 2.5 },
			{ 0.43, 0.266, 0.5, 0.332, X, 0, 2.4 },
			{ 0.51, 0.258, 0.43, 0.318, X, 0, 2.3 },
			{ 0.6, 0.246, 0.32, 0.295, X },
			{ 0.69, 0.23, 0.245, 0.262, X - 0.005 },
			{ 0.78, 0.2, 0.21, 0.215, X - 0.015 },
		}, 0.04)
		-- The broad strap lies between two slanting planes; the small one runs from it up around the heel.
		local function rear(y: number, z: number): number
			return -0.946 * (z - 0.04) - 0.324 * (y - 0.27)
		end
		local function broad(x: number, y: number, z: number): number
			-- (Over the instep it ends in a low bow, or it would climb up her shin.)
			local bow = 0.67 - y - 1.2 * (x - X) ^ 2
			return math.min(rear(y, z), 0.894 * (z + 0.25) + 0.447 * (y - 0.25), bow)
		end
		local function heel(_: number, y: number, z: number): number
			return math.min(-rear(y, z), 0.055 - 0.93 * math.abs(y - 0.635 + 0.4 * (0.28 - z)))
		end
		local form = w.Skin.over(
			Lay.swell(w, Lay.swell(w, foot, broad, 0.035), heel, 0.02),
			{ X - 0.36, 0.2, -0.62, X + 0.36, 0.84, 0.46 },
			0.1,
			{ colour = c.skin }
		)
		-- The toes.
		if not w.far then
			local rose = Cut.shade(Cut.skin(c.skin), 0.35)
			for i, off in { -0.055, 0.035, 0.115 } do
				Cut.split(form, function(x, y, z)
					return if z < -0.3
						then math.min(0.013 - math.abs(x - X - off + 0.12 * (y - 0.3)), 0.36 - 0.015 * i - y)
						else -0.3
				end, rose)
			end
		end
		Lay.on(w, form, heel, bright, INK * 0.7)
		Lay.on(w, form, broad, bright, INK)
		-- Where the foot stands on the sole.
		Cut.split(form, function(_, y, _)
			return 0.278 - y
		end, w.ink)
		-- Above the straps skin goes into skin, without a line.
		put(form, "foot", function(_, y, z)
			local top = if z < 0 then 0.67 else 0.68
			return INK * math.clamp((top + 0.06 - y) / 0.06, 0, 1)
		end, function(x: number, y: number, z: number): number
			local strap = broad(x, y, z)
			if strap > 0 then
				-- Deeper along its rear edge and at its feet.
				return math.max(0.35 - y, 0.045 - rear(y, z), X - 0.15 - x)
			end
			return math.max(
				broad(x, y + 0.02, z + 0.05),
				broad(x, y + 0.05, z - 0.02),
				if y < 0.6 and z > 0.1 then heel(x, y + 0.045, z) else -1,
				0.315 - y
			)
		end)

		local sole = Loft.make({
			{ 0.0, 0.24, 0.5, 0.32, X, 0, 2.8 },
			{ 0.035, 0.295, 0.57, 0.385, X, 0, 2.8 },
			{ 0.09, 0.312, 0.6, 0.405, X, 0, 2.8 },
			{ 0.245, 0.312, 0.6, 0.405, X, 0, 2.8 },
			{ 0.27, 0.295, 0.58, 0.385, X, 0, 2.8 },
		}, { sides = if w.far then 12 else 20, crisp = 50, colour = bright })
		put(sole, "sole", INK, function(_: number, y: number, _: number): number
			return 0.17 - y
		end)
		w:Cover(Field.both(0, Field.pair(Field.grow(foot, 0.09)), Field.plane(0, 1, 0, 0.64)))
	end,
}

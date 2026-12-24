--!native
--[[
	Tights: what is under a gown. One looks up there when she flies or jumps, so it is clothes from hip to boot: a pair of short
	trousers and two stockings of one cloth, in one pattern, and nothing of her own shorts or skin between them.

		Tights.put(w, { colour, stripe?, every = 0.235, share = 0.45, paint = fn(shape)?, top = 2.08, low = 0.16, cell? })
			stripe   the second colour: rings, `every` studs apart, that share of them wide
			paint    called with each of the two shapes: patterns of your own (Cut)
		-> leg     the Field of one leg, for what lies on it
]]
local Lay = require(script.Parent.Lay)
type Any = any

local Tights = {}
local X, L = 0.315, 0.3 -- the middle of a thigh, of a calf

function Tights.put(w: Any, o: Any): Any
	local Field, Cut = w.Field, w.Cut
	local top, low = o.top or 2.08, o.low or 0.16
	local hips = Field.column({
		{ 1.42, 0.36, 0.33, 0.33 },
		{ 1.6, 0.46, 0.375, 0.4 },
		{ 1.8, 0.52, 0.385, 0.42 },
		{ 2.0, 0.47, 0.37, 0.38 },
		{ top, 0.43, 0.345, 0.35 },
	}, 0.08)
	local thigh = Field.column({
		{ 1.36, 0.285, 0.3, 0.3, X },
		{ 1.6, 0.28, 0.3, 0.3, X },
		{ 1.8, 0.2, 0.26, 0.26, X },
	}, 0.04)
	local every, half = o.every or 0.235, (o.every or 0.235) * (o.share or 0.45) / 2
	local function dress(shape: Any)
		if o.stripe then
			Cut.split(shape, function(_, y)
				return half - math.abs((y - 0.06) % every - every / 2)
			end, o.stripe)
			-- (Each ring with a line: the drawing of cloth, and in no colour is it skin.)
			Cut.split(shape, function(_, y)
				return 0.0105 - math.abs(half - math.abs((y - 0.06) % every - every / 2))
			end, w.ink)
		end
		if o.paint then
			o.paint(shape)
		end
	end
	local shorts = w.Skin.over(
		Field.both(0.02, Field.join(0.08, hips, thigh), Field.plane(-1, 0, 0, 0.002)),
		{ -0.05, 1.3, -0.5, 0.8, top + 0.04, 0.5 },
		o.cell or 0.19,
		{ colour = o.colour }
	)
	dress(shorts)
	w:Put(shorts, {
		name = "trousers",
		pair = true,
		bind = "half",
		line = 0.034,
		tones = {
			tint = Lay.tone,
			drawn = function(x: number, y: number, _: number): number
				return math.max(y - 1.62, 0.12 - x)
			end,
		},
	})
	w:Cover(Field.grow(Field.join(0.08, hips, Field.pair(thigh)), 0.09))
	-- (Her own shorts reach down there and are wide.)
	w:Cover(Field.pair(Field.column({ { 0.98, 0.42, 0.42, 0.42, X }, { 1.5, 0.42, 0.42, 0.42, X } }, 0.02)))

	local leg = Field.column({
		{ low, 0.2, 0.21, 0.215, L },
		{ 0.42, 0.212, 0.222, 0.23, L },
		{ 0.7, 0.238, 0.245, 0.27, L },
		{ 0.95, 0.256, 0.264, 0.282, L },
		{ 1.12, 0.268, 0.276, 0.284, L },
		{ 1.4, 0.272, 0.286, 0.29, L },
	}, 0.03)
	local stocking = w.Skin.over(
		leg,
		{ L - 0.4, low - 0.06, -0.4, L + 0.4, 1.48, 0.4 },
		o.cell or 0.17,
		{ colour = o.colour }
	)
	dress(stocking)
	w:Put(stocking, {
		name = "stocking",
		pair = true,
		on = "leg",
		at = w.Figure.bind("righthip"):Inverse(),
		bind = "limb",
		line = 0.034,
		tones = {
			tint = Lay.tone,
			drawn = function(x: number, _: number, _: number): number
				return 0.16 - x
			end,
		},
	})
	w:Cover(Field.pair(Field.grow(leg, 0.03)))
	return leg
end

return Tights

--[[
	Mouths. Mouths.Looks: what the looks of the hero use (smile, open, laugh ...), function(b, c).
	Mouths.Rows: how the mouth is when nothing happens: name, tier, set?, draw(b, c); and what stays in every look:
	line = true for a plain line (lipstick takes its place), lip = colour of the line, teeth = "one", "two" or "gap" for the open mouths, over(b, c, look) painted on top of any mouth.
	(0, 0) is the middle of the mouth.
]]
local Brush = require(script.Parent.Parent.Brush)
local Shape = require(script.Parent.Parent.Parent.Shape)
local Shapes = require(script.Parent.Shapes)

type Any = any

local Mouths = {}
local mix = Shape.Colour.mix
local smooth, oval = Brush.smooth, Brush.oval

local LIPS = 0x7A2440
Mouths.LINE = LIPS
local MOUTH = 0x9E2B48
local TONGUE = 0xFF7F92
local TEETH = 0xFFFFFF
local MU, MV = 0, -0.56

local function at(points: { Any }): { Any }
	local out = {}
	for i, p in points do
		out[i] = { p[1] + MU, p[2] + MV }
	end
	return out
end

local function at2(flat: { number }): { number }
	local out = {}
	for i = 1, #flat, 2 do
		out[i], out[i + 1] = flat[i] + MU, flat[i + 1] + MV
	end
	return out
end

local function line(b: Any, c: Any, points: { Any }, widths: any, colour: number?)
	b:Stroke(at(points), widths, colour or c.lip or LIPS)
end

-- A small tooth that peeps out under the line.
local function tooth(b: Any, c: Any, u: number, v: number, lean: number?)
	local k = lean or 1
	b:Fill(
		smooth(
			at({ { u - 0.024 * k, v }, { u + 0.022 * k, v + 0.018 }, { u + 0.002 * k, v - 0.034 } }),
			true,
			4
		),
		TEETH
	)
	b:Stroke(
		at({ { u - 0.022 * k, v - 0.004 }, { u, v - 0.036 }, { u + 0.022 * k, v + 0.014 } }),
		{ 0.008, 0.012, 0.008 },
		c.lip or LIPS
	)
end

local function open(b: Any, c: Any, shape: any, tongue: Any?, teeth: number?, fang: number?)
	local path = if type(shape[1]) == "number" then at2(shape) else smooth(at(shape), true, 8)
	local inside = b:Fill(path, c.mouthDark or MOUTH)
	if tongue then
		b:Fill(oval(MU + tongue[1], MV + tongue[2], tongue[3], tongue[4]), TONGUE, { inside = inside })
	end
	if teeth then
		b:Fill(
			{ MU - 0.4, MV + 0.3, MU + 0.4, MV + 0.3, MU + 0.4, MV + teeth, MU - 0.4, MV + teeth },
			TEETH,
			{ inside = inside }
		)
	end
	local kind = c.teeth
	if kind == "gap" and teeth then
		-- Two big ones in front.
		for s = -1, 1, 2 do
			b:Fill(oval(MU + s * 0.031, MV + teeth, 0.027, 0.032, 0, 4), TEETH, { inside = inside })
		end
		b:Stroke(at({ { 0, 0.05 }, { 0, teeth - 0.03 } }), 0.01, c.lip or LIPS, { inside = inside })
	end
	if fang then
		for s = if kind == "two" then -1 else 1, 1, 2 do
			local u = MU + s * (fang + 0.026)
			b:Fill({ u - 0.026, MV + 0.2, u + 0.026, MV + 0.2, u, MV - 0.045 }, TEETH, { inside = inside })
		end
	end
	b:Fill(Brush.ring(path, 0.022), c.lip or LIPS)
end

local SMILE = { { -0.115, 0.022 }, { -0.055, -0.018 }, { 0, -0.026 }, { 0.055, -0.018 }, { 0.115, 0.022 } }
local SMILE_WIDE = { 0.014, 0.022, 0.024, 0.022, 0.014 }

local function smile(b: Any, c: Any)
	line(b, c, SMILE, SMILE_WIDE)
end

Mouths.Looks = {
	smile = function(b, c)
		smile(b, c)
		-- One small tooth peeps out, unless face.tooth = false.
		if c.tooth ~= false then
			b:Fill(smooth(at({ { 0.045, -0.02 }, { 0.09, 0.0 }, { 0.07, -0.05 } }), true, 4), TEETH)
			b:Stroke(
				at({ { 0.047, -0.022 }, { 0.068, -0.052 }, { 0.09, -0.002 } }),
				{ 0.008, 0.012, 0.008 },
				c.lip or LIPS
			)
		end
	end,
	open = function(b, c)
		open(b, c, {
			{ -0.15, 0.05 },
			{ 0, 0.028 },
			{ 0.15, 0.05 },
			{ 0.105, -0.075 },
			{ 0, -0.125 },
			{ -0.105, -0.075 },
		}, { 0.0, -0.13, 0.085, 0.062 }, 0.008, if c.teeth == "two" then 0.052 else nil)
	end,
	laugh = function(b, c)
		open(
			b,
			c,
			{ { -0.2, 0.08 }, { 0, 0.05 }, { 0.2, 0.08 }, { 0.15, -0.09 }, { 0, -0.17 }, { -0.15, -0.09 } },
			{ 0.0, -0.165, 0.115, 0.085 },
			0.022,
			if c.teeth == "two" then 0.07 else nil
		)
	end,
	smirk = function(b, c)
		b:Stroke(
			at({ { -0.09, -0.02 }, { 0.0, -0.022 }, { 0.09, 0.012 }, { 0.135, 0.05 } }),
			{ 0.014, 0.024, 0.026, 0.012 },
			c.lip or LIPS
		)
		if c.tooth == false then
			return
		end
		b:Fill(at2({ 0.03, -0.018, 0.085, 0.004, 0.068, -0.052 }), TEETH)
		b:Stroke(
			at({ { 0.032, -0.02 }, { 0.066, -0.056 }, { 0.086, 0.004 } }),
			{ 0.008, 0.012, 0.008 },
			c.lip or LIPS
		)
	end,
	o = function(b, c)
		open(b, c, oval(0, -0.03, 0.062, 0.085), { 0, -0.115, 0.05, 0.045 })
	end,
	tease = function(b, c)
		b:Stroke(
			at({ { -0.125, 0.03 }, { -0.06, -0.018 }, { 0, -0.024 }, { 0.07, -0.012 }, { 0.13, 0.04 } }),
			{ 0.014, 0.022, 0.024, 0.022, 0.014 },
			c.lip or LIPS
		)
		b:Fill(
			smooth(
				at({
					{ 0.012, -0.022 },
					{ 0.098, -0.006 },
					{ 0.1, -0.07 },
					{ 0.06, -0.105 },
					{ 0.022, -0.075 },
				}),
				true,
				6
			),
			TONGUE
		)
		b:Stroke(
			at({ { 0.012, -0.024 }, { 0.022, -0.078 }, { 0.06, -0.108 }, { 0.1, -0.07 }, { 0.1, -0.006 } }),
			{ 0.012, 0.018, 0.018, 0.018, 0.012 },
			c.lip or LIPS
		)
		b:Stroke(at({ { 0.056, -0.03 }, { 0.06, -0.072 } }), { 0.012, 0.006 }, 0xE0546E)
	end,
	sad = function(b, c)
		b:Stroke(
			at({ { -0.09, -0.045 }, { -0.045, -0.008 }, { 0, -0.016 }, { 0.045, -0.008 }, { 0.09, -0.045 } }),
			{ 0.012, 0.022, 0.024, 0.022, 0.012 },
			c.lip or LIPS
		)
	end,
	yawn = function(b, c)
		open(b, c, oval(0, -0.02, 0.046, 0.058), { 0, -0.085, 0.04, 0.035 })
		b:Fill(
			smooth(at({ { 0.062, -0.045 }, { 0.092, -0.1 }, { 0.068, -0.13 }, { 0.042, -0.1 } }), true, 5),
			0xBFEBFF
		)
	end,
	wobble = function(b, c)
		b:Stroke(
			at({
				{ -0.15, 0.0 },
				{ -0.1, 0.032 },
				{ -0.05, -0.02 },
				{ 0, 0.03 },
				{ 0.05, -0.02 },
				{ 0.1, 0.032 },
				{ 0.15, 0.0 },
			}),
			{ 0.012, 0.022, 0.024, 0.024, 0.024, 0.022, 0.012 },
			c.lip or LIPS
		)
	end,
	shout = function(b, c)
		open(
			b,
			c,
			{ { -0.14, 0.07 }, { 0, 0.05 }, { 0.14, 0.07 }, { 0.15, -0.07 }, { 0, -0.135 }, { -0.15, -0.07 } },
			{ 0.0, -0.13, 0.1, 0.06 },
			0.024,
			0.062
		)
	end,
	-- A wide smile with closed lips, a dimple at both ends.
	beam = function(b, c)
		line(
			b,
			c,
			{ { -0.15, 0.036 }, { -0.076, -0.02 }, { 0, -0.036 }, { 0.076, -0.02 }, { 0.15, 0.036 } },
			{ 0.016, 0.024, 0.026, 0.024, 0.016 }
		)
		for s = -1, 1, 2 do
			line(
				b,
				c,
				{ { 0.134 * s, 0.056 }, { 0.158 * s, 0.044 }, { 0.168 * s, 0.018 } },
				{ 0.004, 0.016, 0.004 }
			)
		end
	end,
	-- As wide as it goes, the head thrown back.
	yawning = function(b, c)
		open(b, c, {
			{ -0.09, 0.066 },
			{ 0, 0.088 },
			{ 0.09, 0.066 },
			{ 0.118, -0.05 },
			{ 0.07, -0.16 },
			{ 0, -0.184 },
			{ -0.07, -0.16 },
			{ -0.118, -0.05 },
		}, { 0, -0.17, 0.085, 0.085 }, 0.052, if c.teeth == "two" then 0.03 else nil)
	end,
	-- The wind of a dive gets in: two moments, the lips beat between them.
	gale = function(b, c)
		open(b, c, {
			{ -0.256, 0.039 },
			{ -0.159, 0.101 },
			{ -0.049, 0.065 },
			{ 0.073, 0.107 },
			{ 0.183, 0.068 },
			{ 0.256, 0.086 },
			{ 0.244, -0.065 },
			{ 0.122, -0.127 },
			{ 0.0, -0.086 },
			{ -0.122, -0.146 },
			{ -0.232, -0.073 },
		}, { 0.03, -0.118, 0.1, 0.055 }, 0.02)
	end,
	gale2 = function(b, c)
		open(b, c, {
			{ -0.256, 0.091 },
			{ -0.171, 0.062 },
			{ -0.061, 0.112 },
			{ 0.061, 0.065 },
			{ 0.171, 0.104 },
			{ 0.256, 0.036 },
			{ 0.232, -0.078 },
			{ 0.122, -0.15 },
			{ 0.0, -0.109 },
			{ -0.122, -0.117 },
			{ -0.244, -0.052 },
		}, { -0.03, -0.124, 0.1, 0.055 }, 0.02)
	end,
	-- Two sounds: with the smile between them she talks.
	ah = function(b, c)
		open(b, c, {
			{ -0.092, 0.028 },
			{ 0, 0.034 },
			{ 0.092, 0.028 },
			{ 0.07, -0.062 },
			{ 0, -0.09 },
			{ -0.07, -0.062 },
		}, { 0, -0.1, 0.055, 0.044 }, 0.008)
	end,
	eh = function(b, c)
		open(b, c, {
			{ -0.108, 0.022 },
			{ 0, 0.006 },
			{ 0.108, 0.022 },
			{ 0.074, -0.034 },
			{ 0, -0.05 },
			{ -0.074, -0.034 },
		}, nil, -0.012)
	end,
	-- Teeth clenched: every ounce of her.
	grit = function(b, c)
		local path = smooth(
			at({
				{ -0.13, 0.04 },
				{ 0, 0.05 },
				{ 0.13, 0.04 },
				{ 0.14, -0.05 },
				{ 0, -0.06 },
				{ -0.14, -0.05 },
			}),
			true,
			8
		)
		local inside = b:Fill(path, TEETH)
		local thin = mix(c.lip or LIPS, TEETH, 0.35)
		b:Stroke(at({ { -0.15, -0.004 }, { 0, 0.0 }, { 0.15, -0.004 } }), 0.012, thin, { inside = inside })
		for i = -2, 2 do
			b:Stroke(at({ { i * 0.05, 0.06 }, { i * 0.05, -0.07 } }), 0.01, thin, { inside = inside })
		end
		b:Fill(Brush.ring(path, 0.022), c.lip or LIPS)
	end,
	wail = function(b, c)
		open(b, c, {
			{ -0.1, 0.03 },
			{ 0, 0.06 },
			{ 0.1, 0.03 },
			{ 0.16, -0.08 },
			{ 0.08, -0.108 },
			{ 0.0, -0.088 },
			{ -0.08, -0.108 },
			{ -0.16, -0.08 },
		}, { 0, -0.106, 0.09, 0.05 }, 0.03)
	end,
	-- Lips pursed for a kiss, or for a whistle.
	kiss = function(b, c)
		line(
			b,
			c,
			{ { -0.016, 0.034 }, { 0.036, 0.02 }, { 0.002, -0.012 }, { 0.036, -0.044 }, { -0.016, -0.062 } },
			{ 0.012, 0.024, 0.02, 0.024, 0.012 }
		)
	end,
	shy = function(b, c)
		line(b, c, {
			{ -0.07, -0.012 },
			{ -0.036, 0.006 },
			{ 0, -0.02 },
			{ 0.036, 0.006 },
			{ 0.07, -0.012 },
		}, { 0.012, 0.022, 0.022, 0.022, 0.012 })
	end,
	pout = function(b, c)
		Mouths.Rows.pout.draw(b, c)
	end,
}

Mouths.Rows = {
	fang = { name = "Little Fang", tier = 1, line = true, draw = Mouths.Looks.smile, tooth = true },
	smile = { name = "Smile", tier = 1, line = true, draw = smile, tooth = false },
	cat = {
		name = "Cat Mouth",
		tier = 1,
		tooth = false,
		draw = function(b, c)
			for s = -1, 1, 2 do
				line(b, c, {
					{ 0, 0.02 },
					{ 0.022 * s, -0.026 },
					{ 0.066 * s, -0.036 },
					{ 0.106 * s, -0.012 },
					{ 0.12 * s, 0.024 },
				}, { 0.018, 0.024, 0.024, 0.022, 0.012 })
			end
		end,
	},
	grin = {
		name = "Big Grin",
		tier = 1,
		tooth = false,
		draw = function(b, c)
			open(b, c, {
				{ -0.17, 0.052 },
				{ 0, 0.026 },
				{ 0.17, 0.052 },
				{ 0.12, -0.056 },
				{ 0, -0.086 },
				{ -0.12, -0.056 },
			}, nil, -0.2)
		end,
	},
	laugh = { name = "Laughing", tier = 1, draw = Mouths.Looks.open, tooth = false },
	smirk = {
		name = "Half a Smile",
		tier = 1,
		tooth = false,
		draw = function(b, c)
			line(
				b,
				c,
				{ { -0.1, -0.022 }, { -0.02, -0.03 }, { 0.07, -0.004 }, { 0.13, 0.05 } },
				{ 0.014, 0.024, 0.026, 0.016 }
			)
			line(b, c, { { 0.116, 0.062 }, { 0.142, 0.056 }, { 0.15, 0.034 } }, { 0.006, 0.016, 0.006 })
		end,
	},
	tongue = { name = "Bleh", tier = 1, draw = Mouths.Looks.tease, tooth = false },
	oh = {
		name = "Oh",
		tier = 1,
		tooth = false,
		draw = function(b, c)
			open(b, c, oval(0, -0.02, 0.04, 0.052), { 0, -0.074, 0.034, 0.03 })
		end,
	},
	flat = {
		name = "Not Impressed",
		tier = 1,
		tooth = false,
		draw = function(b, c)
			line(
				b,
				c,
				{ { -0.115, 0.012 }, { -0.06, -0.008 }, { 0.05, -0.01 }, { 0.115, 0.002 } },
				{ 0.014, 0.022, 0.024, 0.014 }
			)
		end,
	},
	pout = {
		name = "Pout",
		tier = 1,
		tooth = false,
		draw = function(b, c)
			line(
				b,
				c,
				{ { -0.062, -0.034 }, { -0.03, -0.004 }, { 0.006, 0.0 }, { 0.04, -0.012 }, { 0.062, -0.042 } },
				{ 0.012, 0.024, 0.026, 0.022, 0.012 }
			)
			line(b, c, { { -0.024, -0.068 }, { 0.004, -0.076 }, { 0.03, -0.068 } }, { 0.004, 0.014, 0.004 })
		end,
	},
	fangs = {
		name = "Two Fangs",
		tier = 2,
		teeth = "two",
		tooth = false,
		draw = function(b, c)
			tooth(b, c, 0.088, -0.012)
			tooth(b, c, -0.088, -0.012, -1)
			line(
				b,
				c,
				{ { -0.14, 0.026 }, { -0.07, -0.01 }, { 0, -0.018 }, { 0.07, -0.01 }, { 0.14, 0.026 } },
				SMILE_WIDE
			)
		end,
	},
	gap = {
		name = "Gap Teeth",
		tier = 2,
		teeth = "gap",
		tooth = false,
		draw = function(b, c)
			open(b, c, {
				{ -0.14, 0.036 },
				{ 0, 0.012 },
				{ 0.14, 0.036 },
				{ 0.1, -0.056 },
				{ 0, -0.09 },
				{ -0.1, -0.056 },
			}, { 0, -0.1, 0.07, 0.034 }, 0.006)
		end,
	},
	wavy = {
		name = "Wobbly",
		tier = 2,
		tooth = false,
		draw = function(b, c)
			line(b, c, {
				{ -0.13, -0.01 },
				{ -0.085, 0.014 },
				{ -0.04, -0.022 },
				{ 0.005, 0.014 },
				{ 0.05, -0.022 },
				{ 0.092, 0.012 },
				{ 0.13, -0.006 },
			}, { 0.012, 0.022, 0.024, 0.024, 0.024, 0.022, 0.012 })
		end,
	},
	puffed = {
		name = "Cheeks Full",
		tier = 2,
		tooth = false,
		draw = function(b, c)
			line(b, c, { { -0.085, -0.006 }, { 0, -0.018 }, { 0.085, -0.006 } }, { 0.02, 0.024, 0.02 })
			for s = -1, 1, 2 do
				line(
					b,
					c,
					{ { 0.076 * s, 0.05 }, { 0.112 * s, 0.022 }, { 0.112 * s, -0.03 }, { 0.076 * s, -0.062 } },
					{ 0.006, 0.022, 0.022, 0.006 }
				)
			end
		end,
	},
	dimple = {
		name = "Dimples",
		tier = 2,
		tooth = false,
		draw = function(b, c)
			line(
				b,
				c,
				{ { -0.13, 0.018 }, { -0.065, -0.03 }, { 0, -0.042 }, { 0.065, -0.03 }, { 0.13, 0.018 } },
				SMILE_WIDE
			)
			for s = -1, 1, 2 do
				line(
					b,
					c,
					{ { 0.128 * s, 0.05 }, { 0.156 * s, 0.026 }, { 0.156 * s, -0.012 } },
					{ 0.004, 0.018, 0.004 }
				)
			end
		end,
	},
	beak = {
		name = "Little Beak",
		tier = 3,
		tooth = false,
		draw = function(b, c)
			local ink = c.lash
			b:Fill(at2({ 0.0, 0.101, -0.119, 0.0, 0.0, -0.111, 0.119, 0.0 }), ink)
			b:Fill(at2({ 0.0, 0.068, -0.084, 0.005, 0.084, 0.005 }), 0xFFC247)
			b:Fill(at2({ -0.076, -0.014, 0.076, -0.014, 0.0, -0.076 }), 0xF08A2C)
			b:Fill(at2({ -0.005, 0.049, -0.043, 0.019, -0.008, 0.019 }), 0xFFEBB0)
		end,
	},
	lips = {
		name = "Painted Lips",
		tier = 2,
		tooth = false,
		lip = 0xB32B52,
		draw = function(b, c)
			local main = c.lipColour or 0xF0607C
			local shape = Shapes.wound(smooth(
				at({
					{ -0.15, 0.005 },
					{ -0.047, 0.06 },
					{ 0.0, 0.039 },
					{ 0.047, 0.06 },
					{ 0.15, 0.005 },
					{ 0.065, -0.068 },
					{ -0.065, -0.068 },
				}),
				true,
				6
			))
			local inside = b:Fill(shape, {
				colours = { mix(main, 0x5A1030, 0.2), main, mix(main, 0xFFFFFF, 0.12) },
				from = MV + 0.05,
				to = MV - 0.05,
			})
			line(
				b,
				c,
				{ { -0.14, 0.005 }, { -0.052, -0.005 }, { 0.0, -0.013 }, { 0.052, -0.005 }, { 0.14, 0.005 } },
				{ 0.006, 0.015, 0.016, 0.015, 0.006 },
				mix(main, 0x3A0820, 0.65)
			)
			b:Fill(oval(MU - 0.036, MV - 0.042, 0.034, 0.013, 6), 0xFFFFFF, { inside = inside, alpha = 0.75 })
		end,
	},
	bubble = {
		name = "Bubblegum",
		tier = 3,
		tooth = false,
		draw = function(b, c)
			local u, v, r = MU + 0.01, MV - 0.062, 0.15
			b:Fill(oval(u, v, r, r), mix(0xFF7FB6, c.lash, 0.55))
			local inside = b:Fill(
				oval(u, v, r - 0.016, r - 0.016),
				{ colours = { 0xFFC2DE, 0xFF9ACA, 0xF56FAE }, from = v + r, to = v - r }
			)
			b:Fill(oval(u - 0.056, v + 0.06, 0.036, 0.022, 38), 0xFFFFFF, { inside = inside, alpha = 0.95 })
			b:Fill(oval(u - 0.088, v + 0.01, 0.012, 0.012), 0xFFFFFF, { inside = inside, alpha = 0.85 })
			b:Stroke(
				{ { u - 0.03, v - 0.108 }, { u + 0.05, v - 0.096 }, { u + 0.1, v - 0.04 } },
				{ 0.004, 0.02, 0.004 },
				0xFFD6EA,
				{ inside = inside, alpha = 0.8 }
			)
		end,
	},
	moustache = {
		name = "Moustache",
		tier = 3,
		tooth = false,
		draw = smile,
		over = function(b, c)
			-- Two swung halves under the nose, their ends curled up.
			for s = -1, 1, 2 do
				b:Stroke(
					at({
						{ 0.0, 0.086 },
						{ 0.052 * s, 0.092 },
						{ 0.116 * s, 0.062 },
						{ 0.176 * s, 0.056 },
						{ 0.216 * s, 0.094 },
						{ 0.2 * s, 0.136 },
						{ 0.166 * s, 0.124 },
					}),
					{ 0.03, 0.068, 0.056, 0.036, 0.026, 0.022, 0.012 },
					c.brow
				)
			end
		end,
	},
	stitched = {
		name = "Stitched",
		tier = 3,
		tooth = false,
		draw = function(b, c)
			line(
				b,
				c,
				{ { -0.19, 0.036 }, { -0.095, -0.014 }, { 0, -0.03 }, { 0.095, -0.014 }, { 0.19, 0.036 } },
				{ 0.012, 0.022, 0.024, 0.022, 0.012 }
			)
			for i = -2, 2 do
				local u = i * 0.07
				local v = -0.03 + 0.068 * (u / 0.19) ^ 2
				local lean = u * 0.35
				line(b, c, { { u - lean * 0.5, v + 0.034 }, { u + lean * 0.5, v - 0.034 } }, { 0.016, 0.016 })
			end
		end,
	},
}

return Mouths

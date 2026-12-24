--!native
--!optimize 2
--[[
	Suit: the T-shirt and the shorts every hero wears under everything. This is a game for children: nobody is ever seen
	undressed, not while a piece is still being made, not when one fails, not from afar. There is no option to leave them out.

		Suit.SHIRT, Suit.SHORTS       their colours: no skin, of this world or another, comes near them (hero/suit.spec)
		Suit.paint(w, body)           paints both on the skin itself, so nothing bare can come through between two meshes
		Suit.make(w)                  the cloth over it, with sleeves, legs and hems, where no other piece lies

	Sleeves to the middle of the upper arm, a round collar, legs to just above the knee.
]]

local Cut = require(script.Parent.Cut)
local Field = require(script.Parent.Field)
local Figure = require(script.Parent.Figure)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Suit = {}
local M = Figure.M
local V3 = Vector3.new
local abs, min, max = math.abs, math.min, math.max

Suit.SHIRT = 0x4E7CA6
Suit.SHORTS = 0x27306B

local SLEEVE = M.upper * 0.56 -- how far down the arm
local LEG = M.thigh - 0.09 -- how far down the leg
local HEM = 1.9 -- where the shirt ends over the shorts

local arm, leg = Figure.bind("rightshoulder"):Inverse(), Figure.bind("righthip"):Inverse()
local function along(at: CFrame, x: number, y: number, z: number): number
	return -(at * V3(abs(x), y, z)).Y
end
-- The collar: what a flat ball around the neck leaves out. Above 0 on the shirt.
local function collar(x: number, y: number, z: number): number
	return (math.sqrt((x / 0.37) ^ 2 + ((y - 3.07) / 0.2) ^ 2 + ((z + 0.03) / 0.4) ^ 2) - 1) * 0.22
end

-- How far down the arm a place lies, and nothing of the trunk.
local function sleeve(x: number, y: number, z: number): number
	return if abs(x) > 0.5 then along(arm, x, y, z) else -1
end

function Suit.paint(w: Any, body: Any)
	w.Cut.split(body, function(x, y, z)
		-- From afar the net is wide and its neck stands out of the collar's ball: there blue ends at the neck itself, and
		-- the shoulders are covered up to it.
		local top = if w.far
			then max(2.94 - y, math.sqrt(x * x + (z - 0.02) ^ 2) - 0.3)
			else min(collar(x, y, z), 3.04 - y)
		return min(top, SLEEVE + 0.02 - sleeve(x, y, z), y - 1.7)
	end, Suit.SHIRT)
	w.Cut.split(body, function(x, y, z)
		return if abs(x) > 0.72 then -1 else min(HEM - 0.02 - y, LEG + 0.02 - along(leg, x, y, z))
	end, Suit.SHORTS)
	if not w.far then
		-- What the cloth throws on the skin at its hems.
		w.Cut.split(body, function(x, y, z)
			local far = sleeve(x, y, z)
			return if far > 0.1 then min(far - SLEEVE + 0.05, SLEEVE + 0.02 - far) else -1
		end, Cut.shade(Suit.SHIRT, 1.3))
		w.Cut.split(body, function(x, y, z)
			local far = along(leg, x, y, z)
			return if abs(x) > 0.72 then -1 else min(far - LEG + 0.05, LEG + 0.02 - far)
		end, Cut.shade(Suit.SHORTS, 1.3))
	end
end

local trunk = Field.column({
	{ 1.78, 0.6, 0.45, 0.49 },
	{ 1.98, 0.555, 0.425, 0.455 },
	{ 2.16, 0.515, 0.4, 0.41 },
	{ 2.45, 0.525, 0.405, 0.395 },
	{ 2.68, 0.525, 0.395, 0.39 },
	{ 2.84, 0.44, 0.35, 0.355 },
	{ 2.98, 0.36, 0.31, 0.325 },
	{ 3.06, 0.33, 0.29, 0.3 },
}, 0.12)
local right = Field.put(
	Field.both(
		0.02,
		Field.rod({ 0, 0.02, 0 }, { 0, -SLEEVE - 0.2, 0 }, M.arm + 0.05, M.arm + 0.1),
		Field.plane(0, -1, 0, SLEEVE)
	),
	Figure.bind("rightshoulder")
)
local shirt = Field.both(
	0.02,
	Field.join(0.1, trunk, right, Field.flip(right)),
	Field.plane(0, -1, 0, -HEM),
	function(x, y, z)
		return -collar(x, y, z)
	end
)

local hips = Field.column({
	{ 1.6, 0.47, 0.4, 0.42 },
	{ 1.8, 0.57, 0.42, 0.465 },
	{ 1.98, 0.52, 0.39, 0.42 },
}, 0.1)
local short = Field.put(
	Field.both(
		0.02,
		Field.rod({ 0.03, 0, 0 }, { 0.05, -LEG - 0.2, 0 }, M.leg + 0.04, M.leg + 0.09),
		Field.plane(0, -1, 0, LEG)
	),
	Figure.bind("righthip")
)
-- One leg at a time: one net for both would hang together like a skirt.
local half = Field.both(0.02, Field.join(0.07, hips, short), Field.plane(-1, 0, 0, 0.0))
Suit.fields = { shirt = shirt, half = half }

function Suit.make(w: Any)
	if w.far then
		return -- from there the paint is enough
	end
	local covers = w.covers
	local function keep(x: number, y: number, z: number): boolean
		for _, cover in covers do
			if cover(x, y, z) < 0.07 then
				return false
			end
		end
		return true
	end
	local function under(shape: Any, line: (number, number, number) -> number, colour: number)
		-- What looks down out of a sleeve or a leg lies in the shade, and a seam runs over the hem.
		w.Cut.split(shape, function(x, y, z)
			return 0.012 - line(x, y, z)
		end, Cut.shade(colour, 1.3))
		w.Cut.line(shape, function(x, y, z)
			return line(x, y, z) - 0.075
		end, 0.013, Cut.shade(colour, 1.25))
	end

	local low = w.Skin.over(
		half,
		{ -0.05, 1.8 - LEG - 0.1, -0.55, 0.85, 2.1, 0.58 },
		0.13,
		{ colour = Suit.SHORTS, keep = keep }
	)
	under(low, function(x, y, z)
		return LEG - along(leg, x, y, z)
	end, Suit.SHORTS)
	w:Put(low, {
		name = "shorts",
		pair = true,
		bind = "half",
		finish = "matt",
		tones = {
			drawn = function(x: number, y: number, z: number): number
				-- The shirt over them, and down the inside of the leg.
				return max(y - HEM + 0.05, if y < 1.62 then 0.1 + 0.05 * z - x else -1)
			end,
		},
	})

	local top = w.Skin.over(
		shirt,
		{ -1.2, HEM - 0.1, -0.6, 1.2, 3.1, 0.6 },
		0.13,
		{ colour = Suit.SHIRT, keep = keep }
	)
	under(top, function(x, y, z)
		local far = sleeve(x, y, z)
		return if far > 0.1 then SLEEVE - far else max(y - HEM, 0)
	end, Suit.SHIRT)
	w.Cut.line(top, function(x, y, z)
		return if y > 2.7 then collar(x, y, z) - 0.03 else 1
	end, 0.075, Shape.Colour.mix(Suit.SHIRT, 0xFFFFFF, 0.55))
	w:Put(top, {
		name = "shirt",
		finish = "matt",
		tones = {
			drawn = function(x: number, y: number, z: number): number
				-- The head throws its shade on the collar; under the arms the light does not come.
				local throat = min(y - 2.88 - 0.1 * z, 0.42 - abs(x))
				-- Along her left side, where the light does not come from, and a fold from each armpit.
				local side = if y < 2.6 then 0.03 * (y - 2.0) - 0.49 - x - 0.06 * z else -1
				return max(throat, side)
			end,
		},
	})
end

return Suit

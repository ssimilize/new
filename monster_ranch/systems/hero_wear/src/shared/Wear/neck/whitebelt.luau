--!native
--[[
	Moon Sash: the pale yellow cloth that also holds her sheath, wound round the jacket and tied flat in front; two short ends hang from
	the knot. Only front and sides are there: the coat hides the rest. The part over the coat: hero_wings cape/sashend.
	(It was a white belt with a buckle; with the buttons of the jacket that was the uniform of a known show.)
]]
local Haori = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Haori)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.034
local KNOT = V(-0.04, 1.985, -0.47)

return {
	id = "whitebelt",
	slot = "neck",
	name = "Moon Sash",
	set = "moonpatrol",
	tier = 2,
	channels = { "accent" },
	make = function(w)
		local Cut, Field, Loft, mix = w.Cut, w.Field, w.Loft, w.Colour.mix
		local abs, max, min = math.abs, math.max, math.min
		local yellow = mix(w.colours.accent, 0xFFFFFF, 0.12)
		local fold = mix(Lay.tone(yellow), w.ink, 0.55)
		local band = Loft.make({
			{ 1.85, 0.44, 0.4, 0.38 },
			{ 1.86, 0.468, 0.432, 0.4 },
			{ 1.99, 0.478, 0.452, 0.41 },
			{ 2.13, 0.462, 0.437, 0.4 },
			{ 2.14, 0.43, 0.405, 0.38 },
		}, {
			sides = if w.far then 6 else 14,
			from = -86,
			to = 86,
			bottom = false,
			top = false,
			crisp = 60,
			colour = yellow,
		})
		if not w.far then
			-- Folds that run round it and are drawn together at the knot.
			Cut.split(band, function(x, y)
				local near = min(abs(x - KNOT.X) / 0.3, 1)
				local best = -0.1
				for n, one in { 0.075, 0.005, -0.07 } do
					best = max(
						best,
						0.0075 * near - abs(y - KNOT.Y - one * near - 0.01 * math.sin(x * 9 + n * 2))
					)
				end
				return best
			end, fold)
		end
		w:Put(band, {
			name = "sash",
			bind = Torso.bind(w),
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(1.905 + 0.012 * math.sin(x * 14) - y, abs(x + 0.02) - 0.215)
				end,
			},
		})
		-- The two short ends, over the trousers, cut aslant.
		for n, side in { 1, -1 } do
			local low = if n == 1 then 1.56 else 1.64
			local x = KNOT.X + 0.012
			local tail = Loft.make({
				{ low, 0.062, 0.014, 0.014, x + 0.085 * side, -0.535, 6 },
				{ low + 0.13, 0.06, 0.014, 0.014, x + 0.066 * side, -0.53, 6 },
				{ 1.86, 0.048, 0.014, 0.014, x + 0.035 * side, -0.505, 6 },
				{ 1.95, 0.036, 0.014, 0.014, x + 0.02 * side, -0.47, 6 },
			}, {
				sides = if w.far then 4 else 8,
				crisp = 50,
				colour = yellow,
				lift = function(degrees, row)
					return if row == 1 then 0.035 * side * math.sin(math.rad(degrees)) else 0
				end,
			})
			w:Put(tail, {
				name = "end",
				bind = Haori.hang(w),
				line = 0.03,
				far = false,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = function(px: number, y: number): number
						return max(y - 1.85, x + (0.075 * side - 0.03) - px)
					end,
				},
			})
		end
		-- The flat knot.
		local knot = if w.far
			then w.Shape.new():Add(
				Loft.make(
					{ { -0.09, 0.05, 0.05 }, { 0, 0.115, 0.07 }, { 0.09, 0.05, 0.05 } },
					{ sides = 6, colour = yellow }
				),
				CFrame.new(KNOT)
			)
			else w.Skin.over(
				Field.join(
					0.03,
					Field.egg(KNOT.X, KNOT.Y, KNOT.Z, 0.085, 0.125, 0.075),
					Field.egg(KNOT.X - 0.085, KNOT.Y + 0.035, KNOT.Z + 0.02, 0.09, 0.07, 0.05),
					Field.egg(KNOT.X + 0.085, KNOT.Y + 0.02, KNOT.Z + 0.02, 0.09, 0.07, 0.05)
				),
				{ KNOT.X - 0.22, KNOT.Y - 0.17, KNOT.Z - 0.12, KNOT.X + 0.22, KNOT.Y + 0.17, KNOT.Z + 0.12 },
				0.075,
				{ colour = yellow }
			)
		if not w.far then
			local crease = Cut.strokes({
				{
					{ V(-0.07, 0.1, 0), V(-0.05, 0.01, 0), V(-0.065, -0.1, 0) },
					{ 0.005, 0.0115, 0.004 },
					true,
				},
				{ { V(0.07, 0.1, 0), V(0.055, 0.0, 0), V(0.07, -0.1, 0) }, { 0.005, 0.0115, 0.004 }, true },
				{ { V(0.0, 0.08, 0), V(0.01, 0.01, 0), V(0.0, -0.05, 0) }, { 0.002, 0.008, 0.002 }, true },
			})
			Cut.split(knot, function(x, y, z)
				return if z > KNOT.Z + 0.03 then -0.2 else crease(x - KNOT.X, y - KNOT.Y, 0)
			end, w.ink)
		end
		w:Put(knot, {
			name = "knot",
			bind = Torso.bind(w),
			line = if w.far then false else 0.03,
			far = true,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(KNOT.Y - 0.065 - y, KNOT.X - 0.115 - x)
				end,
			},
		})
	end,
}

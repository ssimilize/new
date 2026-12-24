--!native
-- Collar Ring: a hard high ring round the neck, closed, for a helmet that has gone on holiday with the rest of the robot. A slate groove runs
-- round it, in the groove a line of mint light, and on each side sits a golden catch. It stands free of her chin and stays with the
-- shoulders, so her head turns in it. Measures: design/hero/anime/pilotzero.md.
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Pilot = require(Build.Pilot)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)

local INK = 0.034
local rad, sin, cos = math.rad, math.sin, math.cos
local CATCH = 62 -- degrees from the front

return {
	id = "collarring",
	slot = "neck",
	name = "Collar Ring",
	set = "pilotzero",
	tier = 2,
	channels = { "main", "second", "metal", "glow" },
	make = function(w)
		local Loft = w.Loft
		local far = w.far
		local p, done = Pilot.paint(w)
		local tint = Pilot.tint(w)
		-- (Lower in front than behind: her chin comes down there.)
		local function lift(degrees: number): number
			return -0.05 * cos(rad(degrees))
		end
		local ROWS = {
			{ 2.95, 0.335, 0.3, 0.325 },
			{ 2.89, 0.4, 0.372, 0.39 },
			{ 2.915, 0.458, 0.432, 0.442 },
			{ 2.965, 0.466, 0.44, 0.45 },
			{ 3.085, 0.454, 0.43, 0.44 },
			{ 3.125, 0.425, 0.4, 0.412 },
			{ 3.125, 0.375, 0.345, 0.36 },
			{ 3.095, 0.36, 0.33, 0.345 },
			{ 3.055, 0.355, 0.325, 0.34 },
			{ 2.95, 0.335, 0.3, 0.325 },
		}
		local colours =
			{ p.lilac, p.lilac, p.lilac, p.cream, p.cream, p.cream, p.cream, p.cream, Lay.tone(p.cream) }
		if far then
			ROWS = { ROWS[1], ROWS[3], ROWS[5], ROWS[7], ROWS[10] }
			colours = { p.lilac, p.cream, p.cream, p.cream }
		end
		local sides = if far then 9 else 22
		local ring = Loft.make(ROWS, {
			sides = sides,
			bottom = false,
			top = false,
			crisp = 60,
			colour = colours,
			lift = lift,
		})
		-- The groove and the light in it, on its outside.
		local function groove(half: number): any
			return function(x: number, y: number, z: number): number
				local r = math.sqrt((x / 0.45) ^ 2 + (z / 0.43) ^ 2)
				return if r < 0.95 then -0.3 else half - math.abs(y - 3.022 - 0.05 * z / 0.44)
			end
		end
		w.Cut.split(ring, groove(if far then 0.05 else 0.043), p.slate)
		w.Cut.split(ring, groove(if far then 0.026 else 0.02), p.mint)
		w:Put(ring, {
			name = "ring",
			bind = "waist",
			finish = "satin",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				drawn = function(_: number, y: number, z: number): number
					return 2.95 + 0.05 * z / 0.44 - y
				end,
			},
		})
		-- The line of light, inside below the upper edge too: it shows from above, and as a gleam round her neck.
		w:Put(
			Loft.make({ { 3.06, 0.352, 0.322, 0.337 }, { 3.088, 0.354, 0.324, 0.339 } }, {
				sides = if far then 9 else 18,
				bottom = false,
				top = false,
				colour = p.mint,
				lift = lift,
			}):Flip(),
			{ name = "light", bind = "waist", finish = "glow", line = false, far = true, thin = false }
		)
		-- A golden catch on each side.
		local s, c = sin(rad(CATCH)), cos(rad(CATCH))
		local catch = Loft.make({
			{ -0.075, 0.04, 0.03, 0.03, 0, 0, 4 },
			{ -0.062, 0.05, 0.042, 0.042, 0, 0, 4 },
			{ 0.062, 0.05, 0.042, 0.042, 0, 0, 4 },
			{ 0.075, 0.04, 0.03, 0.03, 0, 0, 4 },
		}, { sides = if far then 6 else 8, crisp = 60, colour = p.gold })
		w:Put(Puff.at(catch, CFrame.new(0.452 * s, 2.985, -0.43 * c) * CFrame.Angles(0, rad(-CATCH), 0)), {
			name = "catch",
			pair = true,
			bind = "waist",
			finish = "gold",
			line = if far then false else 0.026,
			far = true,
			thin = false,
			tones = {
				drawn = function(_: number, y: number): number
					return 2.94 - y
				end,
			},
		})
		done()
	end,
}

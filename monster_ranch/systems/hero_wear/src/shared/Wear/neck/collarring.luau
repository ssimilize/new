--!native
-- Collar Ring: a hard high ring round the neck, open in front by a hand's breadth; there two golden catches wait for a helmet that has gone on
-- holiday with the rest of the robot. Inside its upper edge runs a line of mint light. It stands free of her chin and stays with the
-- shoulders, so her head turns in it. Measures: design/hero/anime/pilotzero.md.
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Pilot = require(Build.Pilot)
local Puff = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Puff)

local INK = 0.034
local rad, sin, cos, max = math.rad, math.sin, math.cos, math.max
local OPEN = 19 -- degrees on each side of the front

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
			return -0.03 * cos(rad(degrees))
		end
		local ROWS = {
			{ 2.95, 0.335, 0.3, 0.325 },
			{ 2.895, 0.385, 0.342, 0.375 },
			{ 2.925, 0.437, 0.405, 0.42 },
			{ 2.965, 0.442, 0.41, 0.425 },
			{ 3.09, 0.43, 0.4, 0.415 },
			{ 3.125, 0.41, 0.38, 0.395 },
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
			from = OPEN,
			to = 360 - OPEN,
			bottom = false,
			top = false,
			crisp = 60,
			colour = colours,
			lift = lift,
		})
		if not far then
			w.Cut.split(ring, function(x, y, z)
				local r = math.sqrt((x / 0.42) ^ 2 + (z / 0.4) ^ 2)
				return if r < 0.95 then -0.3 else 0.0115 - math.abs(y - 2.968 - 0.03 * z / 0.41)
			end, w.ink)
		end
		w:Put(ring, {
			name = "ring",
			bind = "waist",
			finish = "satin",
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					return max(2.945 + 0.03 * z / 0.41 - y, -x - 0.33 + 0.4 * (y - 3.0))
				end,
			},
		})
		-- The line of light, inside below the upper edge: it shows from above, and as a gleam round her neck.
		w:Put(
			Loft.make({ { 3.06, 0.352, 0.322, 0.337 }, { 3.088, 0.354, 0.324, 0.339 } }, {
				sides = if far then 9 else 18,
				from = OPEN + 4,
				to = 356 - OPEN,
				bottom = false,
				top = false,
				colour = p.mint,
				lift = lift,
			}):Flip(),
			{ name = "light", bind = "waist", finish = "glow", line = false, far = true, thin = false }
		)
		-- The two ends of the ring, closed by a golden catch each.
		local s, c = sin(rad(OPEN)), cos(rad(OPEN))
		local catch = Loft.make({
			{ -0.115, 0.03, 0.045, 0.045, 0, 0, 4 },
			{ -0.1, 0.04, 0.056, 0.056, 0, 0, 4 },
			{ 0.1, 0.04, 0.056, 0.056, 0, 0, 4 },
			{ 0.115, 0.03, 0.045, 0.045, 0, 0, 4 },
		}, { sides = if far then 6 else 8, crisp = 60, colour = p.gold })
		w:Put(Puff.at(catch, CFrame.new(0.41 * s, 2.99, -0.388 * c) * CFrame.Angles(0, rad(-OPEN), 0)), {
			name = "catch",
			pair = true,
			bind = "waist",
			finish = "gold",
			line = if far then false else 0.026,
			far = true,
			thin = false,
			tones = {
				drawn = function(_: number, y: number): number
					return 2.915 - y
				end,
			},
		})
		done()
	end,
}

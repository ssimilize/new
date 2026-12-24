--!native
--[[
	Pilot: what the pieces of set pilotzero share: the suit of somebody who steers a giant robot, and the two hands that are left of it.

		local p, done = Pilot.paint(w)     { cream, lilac, deep, slate, gold, mint, pale }: plates, padded cloth, the same for her back (darker: the cream
		                                   hands lie before it), sides and joints, switches, lights, a paler cream for glints. done() at the end of the piece (Lay.night)
		Pilot.tint(w) -> tint              for `tones`: Lay.tone, and slate keeps its colour in the shade
		Pilot.hinge(w, { at, axis, out, half, r, sides }, colour) -> Shape     the drum of a joint: flat at both ends
		Pilot.palm(w, r) -> { ring, sand, sea, trunk, leaves }     rules of two numbers (u, v), above 0 inside: the sticker of the holiday,
		                                   a palm tree on an island, in a round field of radius r
		Pilot.dash(y, { { from, to }, ... }) -> number     the lights of a runway: above 0 between two heights; for Cut
		Pilot.pad(u, v, a, b, round) -> number             a rectangle with round corners, half as wide as a and half as high as b
]]
local Lay = require(script.Parent.Lay)

local V = Vector3.new
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt

local Pilot = {}

function Pilot.paint(w: any): (any, () -> ())
	local c, mix = w.colours, w.Colour.mix
	local cream, one = Lay.night(w, c.main)
	return {
		cream = cream,
		lilac = c.second,
		deep = w.Colour.rich(mix(c.second, w.ink, 0.36), 0.55),
		slate = c.accent,
		gold = c.metal,
		mint = c.glow,
		pale = mix(cream, 0xFFFFFF, 0.75),
	},
		one
end

function Pilot.tint(w: any): (number) -> number
	local slate, mix = w.colours.accent, w.Colour.mix
	return function(colour)
		return if colour == slate then mix(colour, w.Cut.shade(colour, 1), 0.5) else Lay.tone(colour)
	end
end

function Pilot.hinge(w: any, o: any, colour: number): any
	local h, r = o.half, o.r
	local y = o.axis.Unit
	local x = (o.out - y * o.out:Dot(y)).Unit
	local drum = w.Loft.make({ { -h, r }, { h, r } }, { sides = o.sides or 10, crisp = 45, colour = colour })
	local shape = w.Shape.new():Add(drum, CFrame.fromMatrix(o.at, x, y, x:Cross(y)))
	shape:Touch()
	return shape
end

-- The leaves: five bows out of the top of the trunk, each a thick line that ends in a point.
function Pilot.palm(w: any, r: number): any
	local function s(x: number, y: number): Vector3
		return V(x * r, y * r, 0)
	end
	local T = { 0.1, 0.34 }
	local leaves = {}
	for _, one in
		{
			{ -0.62, 0.2, 0.3 },
			{ -0.5, 0.62, 0.22 },
			{ 0.12, 0.8, 0.0 },
			{ 0.68, 0.58, 0.2 },
			{ 0.7, 0.14, 0.32 },
		}
	do
		table.insert(leaves, {
			{ s(T[1], T[2]), s((T[1] + one[1]) / 2, (T[2] + one[2]) / 2 + one[3] * 0.62), s(one[1], one[2]) },
			{ 0.08 * r, 0.12 * r, 0.02 * r },
		})
	end
	local green = w.Cut.strokes(leaves)
	local trunk = w.Cut.strokes({
		{ { s(-0.1, -0.5), s(-0.08, -0.05), s(T[1], T[2]) }, { 0.1 * r, 0.075 * r, 0.06 * r } },
	})
	return {
		ring = function(u: number, v: number): number
			return r - sqrt(u * u + v * v)
		end,
		sand = function(u: number, v: number): number
			return (1 - sqrt((u / (0.66 * r)) ^ 2 + ((v + 0.62 * r) / (0.27 * r)) ^ 2)) * 0.27 * r
		end,
		sea = function(_: number, v: number): number
			return -0.52 * r - v
		end,
		trunk = function(u: number, v: number): number
			return trunk(u, v, 0)
		end,
		leaves = function(u: number, v: number): number
			return green(u, v, 0)
		end,
	}
end

function Pilot.dash(y: number, list: { { number } }): number
	local best = -0.3
	for _, one in list do
		best = max(best, min(y - one[1], one[2] - y))
	end
	return best
end

-- A round rectangle around the middle, above 0 inside.
function Pilot.pad(u: number, v: number, a: number, b: number, round: number): number
	local x, y = abs(u) - a + round, abs(v) - b + round
	local s, t = max(x, 0), max(y, 0)
	return round - sqrt(s * s + t * t) - min(max(x, y), 0)
end

return Pilot

--!native
--[[
	Mech: what the plates of a small robot have in common, whichever piece they belong to.

		local paint, done = Mech.paint(w)     { plate, deep, joint, stripe, light, steel }: the plates, the deep plates, the dark cloth of
		                                      the joints between them, the stripes, what glows, the rim around it. On dark joints and
		                                      black plates the ink is darker (Lay.night): done() at the end of the piece
		Mech.box(u0, v0, a, b, round) -> field(u, v)     a rounded rectangle, a and b half its size: above 0 inside, studs
]]
local Lay = require(script.Parent.Lay)

local Mech = {}

function Mech.paint(w: any): (any, () -> ())
	local c, bright, mix = w.colours, w.Colour.bright, w.Colour.mix
	local plate, one = Lay.night(w, c.main)
	local joint, two = c.metal, nil
	if bright(joint) < 0.22 then
		local _, back = Lay.night(w, joint)
		joint, two = mix(joint, 0x8478AE, 0.2), back
	end
	return {
		plate = plate,
		deep = c.second,
		joint = joint,
		stripe = c.accent,
		light = c.glow,
		steel = mix(c.metal, c.glow, 0.34),
	}, function()
		if two then
			two()
		end
		one()
	end
end

function Mech.box(u0: number, v0: number, a: number, b: number, round: number): (number, number) -> number
	local p, q = a - round, b - round
	return function(u, v)
		local x, y = math.abs(u - u0) - p, math.abs(v - v0) - q
		local s, t = math.max(x, 0), math.max(y, 0)
		return round - math.sqrt(s * s + t * t) - math.min(math.max(x, y), 0)
	end
end

return Mech

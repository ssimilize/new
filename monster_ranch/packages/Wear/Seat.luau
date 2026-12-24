--!native
--!optimize 2
--[[
	Seat: trousers read as clothes from behind, in every colour. In the flight one looks at her from behind and below all the
	time, and players choose the colours: plain cream there would look like bare skin. So whenever trousers are put on
	(w:Put, name "trousers", in a piece of the slot bottom), the colour of the seat is asked. If it comes near any skin, a
	belt line, the seam under it and two back pockets are drawn in ink; if not, the piece stays as it was drawn.

		Seat.on(w, shape, base?)     what w:Put calls; true: something was drawn. base: the colours of a painted shape
		                             (a picture from Blender), see Sheet:Chart
		Seat.near(colour)            whether somebody could take it for skin
		Seat.colour(shape, base, i, a, b, c)   what the painted shape shows at its corner i (normal a, b, c)
		Seat.SKINS                   every skin of the hero studio (hero/seat.spec compares both lists)
	A piece that draws pockets of its own says seat = "own"; the spec looks at those too.
]]

local Shape = require(script.Parent.Parent.Shape)
local Cut = require(script.Parent.Cut)

type Any = any

local Seat = {}
local abs, min = math.abs, math.min
local Colour = Shape.Colour

Seat.SKINS = {
	0xFFE9DA,
	0xFFE0C8,
	0xFFD3B0,
	0xF3C6A0,
	0xE3AC80,
	0xCF9264,
	0xB3754A,
	0x935A38,
	0x74432A,
	0x563022,
	0xCDEBC0,
	0xBFE3FF,
	0xD9CCFF,
	0xFFC7DD,
	0xAFA8C9,
	0xFFE58F,
}
Seat.APART = 25 -- CIE Lab: nobody mixes such two colours up

local function line(v: number): number
	v /= 255
	return if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
end
local function root(v: number): number
	return if v > 0.008856 then v ^ (1 / 3) else 7.787 * v + 16 / 116
end
local function lab(colour: number): (number, number, number)
	local r, g, b = line(colour // 65536), line(colour // 256 % 256), line(colour % 256)
	local x = root((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.9505)
	local y = root(0.2126 * r + 0.7152 * g + 0.0722 * b)
	local z = root((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.089)
	return 116 * y - 16, 500 * (x - y), 200 * (y - z)
end

local LABS: { { number } } = {}
for i, skin in Seat.SKINS do
	LABS[i] = { lab(skin) }
end
local known: { [number]: boolean } = {}
function Seat.near(colour: number): boolean
	local found = known[colour]
	if found == nil then
		local l, a, b = lab(colour)
		found = false
		for _, one in LABS do
			if (l - one[1]) ^ 2 + (a - one[2]) ^ 2 + (b - one[3]) ^ 2 < Seat.APART ^ 2 then
				found = true
				break
			end
		end
		known[colour] = found
	end
	return found
end

local function painted(with: any, colour: number, ...): number
	return if with == nil then colour elseif type(with) == "function" then with(...) else with
end

local NONE = {}
function Seat.colour(shape: Any, base: any, i: number, a: number, b: number, c: number): number
	local n = shape.f[i]
	local x, y, z = shape.x[n], shape.y[n], shape.z[n]
	local p, q, h = (shape.p or NONE)[n], (shape.q or NONE)[n], (shape.h or NONE)[n]
	local colour = if base then base(p, q, h) else shape.c[i]
	for _, rule in shape.rules or NONE do
		local value = rule.field(x, y, z, a, b, c, p, q, h)
		local inside = if rule.half then abs(value) <= rule.half else value > 0
		if inside and rule.only and not rule.only(x, y, z) then
			continue
		end
		colour =
			painted(if inside then rule.inside else rule.outside, colour, x, y, z, a, b, c, colour, p, q, h)
	end
	return colour
end

-- What one looks at from behind: between the belt and the thighs.
function Seat.at(x: number, y: number, z: number): boolean
	return z > 0.2 and y > 1.2 and y < 1.92 and abs(x) < 0.5
end

-- As low as this because jackets and tunics hang over the waist: what shows in the flight is the part below their hem.
local WAIST, YOKE = 1.93, 1.66
local POCKET = { x = 0.27, top = 1.55, low = 1.24, wide = 0.135 }

-- Above 0 on the pocket: straight at its top, a flat point below.
local function pocket(x: number, y: number, z: number): number
	if z < 0.1 then
		return -1
	end
	local off = abs(abs(x) - POCKET.x)
	return min(POCKET.wide - off, POCKET.top - y, (y - POCKET.low) - 0.38 * off)
end
-- The seam under the belt: lower in the middle, as on every pair of jeans.
local function yoke(x: number, y: number, z: number): number
	return if z < 0 then 1 else y - YOKE - 0.12 * min(abs(x), 0.4)
end

function Seat.on(w: Any, shape: Any, base: any?): boolean
	local all, pale = 0, 0
	local f = shape.f
	for i = 1, #f do
		local n = f[i]
		if Seat.at(shape.x[n], shape.y[n], shape.z[n]) then
			all += 1
			if Seat.near(Seat.colour(shape, base, i, 0, 0, 1)) then
				pale += 1
			end
		end
	end
	Shape.Rest()
	-- What another fabric makes of the colour nobody knows here: then the seat is drawn in any case.
	if not w.stuff and (pale == 0 or pale < all * 0.1) then
		return false
	end
	local ink = w.ink
	local wide = if w.far then 0.034 else 0.02
	local function darker(_, _, _, _, _, _, colour: number): number
		return Cut.shade(colour, 0.55)
	end
	Cut.record.split(shape, pocket, darker)
	Cut.record.line(shape, pocket, wide, ink)
	Cut.record.line(shape, yoke, wide * 0.8, ink)
	Cut.record.line(shape, function(_, y)
		return y - WAIST
	end, wide, ink)
	if not w.far then
		-- The hem of the pocket, stitched.
		Cut.record.line(shape, function(x, y, z)
			return if pocket(x, y, z) > 0.012 then y - POCKET.top + 0.045 else 1
		end, 0.011, Colour.mix(ink, w.colours.second or 0xFFFFFF, 0.45))
	end
	return true
end

return Seat

--[[
	Apart: what she wears on her body never has the colour of her skin: a cream shirt on her was no shirt from ten studs away (one first
	look in seven). The smallest step away that one sees, in the direction the cloth lies already, so a cream shirt stays a cream shirt.

		Apart.from(colour, skin) -> colour          0xRRGGBB
		Apart.far(colour, colour) -> number         0 = the same; from Apart.ENOUGH on one sees cloth and skin
		Apart.of(colours) -> colours                main and second of a look or of a painted piece; the same table when nothing is too near
]]

local Apart = { ENOUGH = 0.12 }

local TINT = 2 -- a difference of tint counts so much more than one of brightness: light and shade change that anyway

local function linear(x: number): number
	x /= 255
	return if x > 0.04045 then ((x + 0.055) / 1.055) ^ 2.4 else x / 12.92
end
local function shown(x: number): number
	x = math.clamp(x, 0, 1)
	return math.floor((if x > 0.0031308 then 1.055 * x ^ (1 / 2.4) - 0.055 else x * 12.92) * 255 + 0.5)
end

-- Björn Ottosson's Oklab: brightness, green to red, blue to yellow.
local function lab(value: number): (number, number, number)
	local r, g, b = linear(value // 65536), linear(value // 256 % 256), linear(value % 256)
	local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
	local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
	local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
	return 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
end
local function colour(light: number, a: number, b: number): number
	local l = (light + 0.3963377774 * a + 0.2158037573 * b) ^ 3
	local m = (light - 0.1055613458 * a - 0.0638541728 * b) ^ 3
	local s = (light - 0.0894841775 * a - 1.291485548 * b) ^ 3
	return shown(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s) * 65536
		+ shown(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s) * 256
		+ shown(-0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s)
end

function Apart.far(one: number, other: number): number
	local l1, a1, b1 = lab(one)
	local l2, a2, b2 = lab(other)
	return math.sqrt((l1 - l2) ^ 2 + (TINT * (a1 - a2)) ^ 2 + (TINT * (b1 - b2)) ^ 2)
end

function Apart.from(cloth: number, skin: number): number
	local far = Apart.far(cloth, skin)
	if far >= Apart.ENOUGH then
		return cloth
	end
	local l1, a1, b1 = lab(cloth)
	local l2, a2, b2 = lab(skin)
	local best = cloth
	if far > 0.01 then
		local more = Apart.ENOUGH / far
		best = colour(l2 + (l1 - l2) * more, a2 + (a1 - a2) * more, b2 + (b1 - b2) * more)
	end
	-- White cannot be whiter: then it is the tint that tells them apart, a cool white beside warm skin and a warm one beside blue skin.
	local cool, step = if b2 > 0 then -0.012 else 0.012, 0
	while Apart.far(best, skin) < Apart.ENOUGH * 0.95 and step < 12 do
		step += 1
		best = colour(l1, a1 * (1 - step / 12), b1 + cool * step)
	end
	return best
end

function Apart.of(colours: any): any
	local skin, out = colours.skin, colours
	if type(skin) ~= "number" then
		return colours
	end
	for _, part in { "main", "second" } do
		local now = colours[part]
		local other = if type(now) == "number" then Apart.from(now, skin) else now
		if other ~= now then
			out = if out == colours then table.clone(colours) else out
			out[part] = other
		end
	end
	return out
end

return Apart

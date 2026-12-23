--!native
--!optimize 2
--[[
	Colour: colours as whole numbers, 0xRRGGBB, because a mesh has thousands of them and a Color3 is slow to
	make. Every function takes a number or a Color3 and gives a number.

		Colour.of(Color3 or number)      Colour.rgb(255, 90, 95)      Colour.color3(number)
		Colour.mix(a, b, 0.3)            30 % on the way from a to b
		Colour.light(c, 0.2)             nearer to a warm white
		Colour.strong(c, 0.2)            brighter without turning pale
		Colour.rich(c, 0.3)              the same brightness, less grey in it (negative: more)
		Colour.dark(c, 0.3, warm)        darker the way paint is: deeper and more violet, never grey; warm = 1: browner
		Colour.vary(c, u, amount)        a neighbour of c; u from -1 to 1 (a stroke, a tuft, a shingle)
		Colour.grey(c)                   how bright it looks, as a grey
]]

local Colour = {}

type Any = any

local function of(value: Any): number
	if type(value) == "number" then
		return value
	end
	return math.floor(value.R * 255 + 0.5) * 65536
		+ math.floor(value.G * 255 + 0.5) * 256
		+ math.floor(value.B * 255 + 0.5)
end
Colour.of = of

local function split(value: number): (number, number, number)
	return value // 65536, value // 256 % 256, value % 256
end
Colour.split = split

local function join(r: number, g: number, b: number): number
	r = if r < 0 then 0 elseif r > 255 then 255 else r
	g = if g < 0 then 0 elseif g > 255 then 255 else g
	b = if b < 0 then 0 elseif b > 255 then 255 else b
	return (r + 0.5) // 1 * 65536 + (g + 0.5) // 1 * 256 + (b + 0.5) // 1
end
Colour.rgb = join

function Colour.color3(value: Any): Color3
	local r, g, b = split(of(value))
	return Color3.fromRGB(r, g, b)
end

local function mix(a: Any, b: Any, share: number): number
	local r, g, l = split(of(a))
	local r2, g2, l2 = split(of(b))
	return join(r + (r2 - r) * share, g + (g2 - g) * share, l + (l2 - l) * share)
end
Colour.mix = mix

-- Brighter without turning pale: every channel by the same share, for colours that only the sky lights.
function Colour.strong(colour: number, share: number): number
	local r, g, b = Colour.split(colour)
	return Colour.rgb(
		math.min(255, r * (1 + share)),
		math.min(255, g * (1 + share)),
		math.min(255, b * (1 + share))
	)
end

function Colour.rich(value: Any, share: number): number
	local r, g, b = split(of(value))
	local grey = r * 0.3 + g * 0.59 + b * 0.11
	return join(r + (r - grey) * share, g + (g - grey) * share, b + (b - grey) * share)
end

function Colour.light(value: Any, amount: number): number
	return mix(value, 0xFFFBEE, amount)
end

-- Multiplies towards a deep violet, or with warm = 1 towards a red brown (clay, wood by a fire).
function Colour.dark(value: Any, amount: number, warm: number?): number
	local r, g, b = split(of(value))
	local w = warm or 0
	return join(r * (1 - amount * (0.92 - 0.32 * w)), g * (1 - amount), b * (1 - amount * (0.55 + 0.5 * w)))
end

function Colour.vary(value: Any, u: number, amount: number): number
	local r, g, b = split(of(value))
	local light = 1 + u * amount
	local turn = u * amount * 40 -- a light one is also warmer
	return join(r * light + turn, g * light + turn * 0.3, b * light - turn * 0.8)
end

function Colour.bright(value: Any): number
	local r, g, b = split(of(value))
	return (r * 0.3 + g * 0.59 + b * 0.11) / 255
end

function Colour.grey(value: Any): number
	local level = Colour.bright(value) * 255
	return join(level, level, level * 0.98)
end

return Colour

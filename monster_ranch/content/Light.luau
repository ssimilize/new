--!strict
--[[
	Light: what THE LIGHT looks like, the golden one called Big, wherever it is drawn: in the grass, around a rider, on the ladder of
	the screen, in a bag, over the home. A drop of honey with the sun in it: white-hot inside, warm gold, a dark honey rim that holds it
	together in bright sunshine, and a soft glow with slow rays around it.

		Light.CORE, HOT, GOLD, AMBER, RIM, HALO    the colours from the inside to the outside
		Light.HANDS                                { false = gold, colours }: the glow of the first hand in a thing, the second ..
		Light.CORE_WIDE, RIM_WIDE, HALO_WIDE       shares of the diameter of the light
		Light.BREATH                               seconds of one breath; Light.TURN degrees a second of the rays
		Light.falls(sun) -> share                  how much of its shine one sees on the grass under a sun of this strength (Stage.Light.Now.bright)
		Light.orb(x, y) -> r, g, b, alpha          the light itself in a square from -1 to 1, y up; its edge is a circle of radius ORB
		Light.glow(x, y) -> r, g, b, alpha         what shines around it; the edge of the light is a circle of radius 1 / HALO_WIDE

	In the world: ctx:Get("Big"):Glow(size) (systems/big/src/client/Glow.luau). Colours are 0 to 1 there and in the pictures.
]]

local atan2, clamp, cos, exp, max, sqrt = math.atan2, math.clamp, math.cos, math.exp, math.max, math.sqrt

local Light = {}

Light.CORE = Color3.fromRGB(255, 255, 246)
Light.HOT = Color3.fromRGB(255, 240, 158)
Light.GOLD = Color3.fromRGB(255, 200, 52)
Light.AMBER = Color3.fromRGB(255, 168, 26)
Light.RIM = Color3.fromRGB(222, 112, 6)
Light.HALO = Color3.fromRGB(255, 186, 60)

-- Several hands in one thing: whoever came first has gold, the next ones a glow of their own around the same golden light.
Light.HANDS = {
	false,
	Color3.fromRGB(255, 96, 158),
	Color3.fromRGB(72, 188, 255),
	Color3.fromRGB(116, 232, 128),
	Color3.fromRGB(186, 128, 255),
} :: { any }

Light.CORE_WIDE = 0.55
Light.RIM_WIDE = 0.06
Light.HALO_WIDE = 3.2
Light.BREATH = 2.6
Light.TURN = 14
Light.ORB = 0.9 -- the rest of the picture is its soft edge

local function mix(a: number, b: number, k: number): number
	return a + (b - a) * k
end

local function smooth(from: number, to: number, x: number): number
	local k = clamp((x - from) / (to - from), 0, 1)
	return k * k * (3 - 2 * k)
end

-- From morning to evening (3.3 to 4.5) a fifth: more burns the lawn to a neon green.
-- At dusk half, under the moon (2.5), in a thunderstorm (2) and in a cave all of it.
function Light.falls(sun: number): number
	return 1 - 0.8 * smooth(2.6, 3.2, sun)
end

function Light.orb(x: number, y: number): (number, number, number, number)
	x, y = x / Light.ORB, y / Light.ORB
	local far = sqrt(x * x + y * y)
	if far > 1.1 then
		return Light.AMBER.R, Light.AMBER.G, Light.AMBER.B, 0
	end
	local r, g, b = Light.HOT.R, Light.HOT.G, Light.HOT.B
	local function over(colour: Color3, k: number)
		r, g, b = mix(r, colour.R, k), mix(g, colour.G, k), mix(b, colour.B, k)
	end
	-- the heart sits a little high, so the light has a top and a bottom: a ball, no disc
	local heart = sqrt((x + 0.05) ^ 2 + (y - 0.12) ^ 2)
	over(Light.GOLD, smooth(0.36, 0.86, heart))
	over(Light.AMBER, smooth(0.7, 1.15, heart) * 0.9)
	over(Light.CORE, exp(-(heart / Light.CORE_WIDE) ^ 2 * 1.9))
	-- the rim, thicker below; just inside it the light comes back once more, as in a drop of honey
	local low = 0.5 - 0.5 * y / max(far, 0.05)
	local wide = Light.RIM_WIDE * 2 * (0.75 + 0.9 * low)
	over(Light.HOT, exp(-((far - (1 - wide * 1.55)) / 0.055) ^ 2) * low * low * 0.85)
	over(Light.RIM, smooth(1 - wide * 1.2, 1 - wide * 0.2, far) * 0.9)
	-- a window of sky on its shoulder
	local u, v = (x + 0.42) * 0.79 + (y - 0.52) * 0.61, (y - 0.52) * 0.79 - (x + 0.42) * 0.61
	over(Light.CORE, clamp(1.25 - (u / 0.2) ^ 2 - (v / 0.095) ^ 2, 0, 1) * 0.95)
	return r, g, b, smooth(1.05, 0.97, far)
end

local RAYS = 4
function Light.glow(x: number, y: number): (number, number, number, number)
	local far = sqrt(x * x + y * y)
	local out = clamp(1 - far, 0, 1)
	local edge = max(far * Light.HALO_WIDE - 1, 0) -- from the edge of the light on, in its radii
	local a = atan2(y, x)
	-- a crown of light close by, a wide soft glow, and broad rays that are nowhere sharp: long ones and short ones in turn
	local crown = 0.9 * exp(-edge * 2.6)
	local wide = 0.55 * out * out
	local long = (0.5 + 0.5 * cos(a * RAYS)) ^ (3 + 9 * far) * smooth(1, 0.2, far)
	local short = (0.5 - 0.5 * cos(a * RAYS)) ^ (4 + 14 * far) * smooth(0.7, 0.2, far)
	local ray = (long * 0.34 + short * 0.26) * out ^ 0.5
	local alpha = 1 - (1 - crown) * (1 - wide) * (1 - ray)
	local k = clamp(1.05 - edge * 0.75, 0, 1) -- hot near the light, honey outside
	return mix(Light.HALO.R, Light.HOT.R, k),
		mix(Light.HALO.G, Light.HOT.G, k),
		mix(Light.HALO.B, Light.HOT.B, k),
		alpha * smooth(0, 0.12, out)
end

-- Pixels of one of them, RGBA; `between` is called after every row and may yield.
function Light.draw(
	paint: (number, number) -> (number, number, number, number),
	side: number,
	between: (() -> ())?
): buffer
	local out = buffer.create(side * side * 4)
	local function byte(at: number, value: number)
		buffer.writeu8(out, at, math.round(clamp(value, 0, 1) * 255))
	end
	for row = 0, side - 1 do
		for column = 0, side - 1 do
			local r, g, b, alpha = paint((column + 0.5) / side * 2 - 1, 1 - (row + 0.5) / side * 2)
			local at = (row * side + column) * 4
			byte(at, r)
			byte(at + 1, g)
			byte(at + 2, b)
			byte(at + 3, alpha)
		end
		if between then
			between()
		end
	end
	return out
end

return Light

--[[
	Looks: the light of the nine worlds, made from content/Worlds and tuned by eye. Light.luau blends between them: every
	number and colour runs from one look to the next.

	  clock, latitude   where the sun stands       bright, exposure    strength of the sun, of the picture
	  shade, indoor     colour of shadows outside, under a roof        shift  tint on what the sun hits
	  soft              softness of shadows        mirror              how much sky the shiny things show
	  air               colour far things fade into                    dense, offset, clear   (Atmosphere). Its Haze stays 0:
	                    the smallest bit of it would cover the painted sky
	  bloom, bloomSize, bloomFrom                  rays                sunbeams
	  light, contrast, colour, tint                colour correction (colour = saturation)
	  blurFar, blurNear, focus, sharp              depth of field
	  top, high, low, ground                       the air: overhead, above the horizon, at it, below it. The painters of
	                    Sky/ begin with them; wash (0 to 1) is how much of them lies over the painted sky
	  stars             0 to 1, painted in         sun, sunGlow   the light around the sun     sunSize   0 = it has gone
	  shades            1 = the sun wears its sunglasses
	  clouds, cloudColour                          drift               share of the slow day (0 = the sun stands still)
	  grain, vignette                              the old film

	Looks.deep(look, zone) is the same place higher up: colours turned further with every zone, darker, starry.
	Looks.Changes are laid over any look with Light:Push(name): only the numbers they name, by their share.
]]

local Worlds = require(game:GetService("ReplicatedStorage").Content.Worlds)

local Looks = {}

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
local WHITE = Color3.new(1, 1, 1)

local BASE = {
	clock = 14,
	latitude = 25,
	bright = 2.6,
	exposure = 0,
	soft = 0.3,
	mirror = 0.5,
	dense = 0.26,
	offset = 0.1,
	clear = 120,
	bloom = 0.35,
	bloomSize = 22,
	bloomFrom = 1.4,
	rays = 0.03,
	light = 0,
	contrast = 0.05,
	colour = 0.05,
	tint = WHITE,
	blurFar = 0,
	blurNear = 0,
	focus = 60,
	sharp = 60,
	stars = 0,
	wash = 0,
	shades = 0,
	sunSize = 1,
	sunGlow = 0.5,
	clouds = 0,
	cloudColour = WHITE,
	drift = 0,
	grain = 0,
	vignette = 0,
}

local OWN: { [string]: any } = {
	-- Crisp and loud: hard clear air, strong colour, big flat sun.
	toon = {
		clock = 13.6,
		bright = 2,
		contrast = 0.1,
		colour = 0.04,
		dense = 0.2,
		clear = 260,
		sunGlow = 0.35,
		shade = rgb(0x8FA6D8),
		drift = 1,
	},
	-- Light from everywhere, as inside a sweet: pink shadows, wet shine, a big bloom.
	jelly = {
		clock = 15.4,
		bright = 1.9,
		mirror = 1,
		bloom = 0.7,
		bloomSize = 34,
		bloomFrom = 1.15,
		colour = 0.1,
		shade = rgb(0xC79BE6),
		shift = rgb(0xFFC9E8),
		sunGlow = 0.9,
	},
	-- A lamp on a modelling table: low warm sun, long soft shadows, no shine.
	clay = {
		clock = 16.6,
		latitude = 12,
		bright = 3.1,
		mirror = 0.15,
		soft = 0.5,
		contrast = 0.08,
		colour = 0.02,
		shade = rgb(0xB08A86),
		shift = rgb(0xFFD3A0),
		dense = 0.34,
		bloom = 0.15,
	},
	-- Nursery light: high, milky, nothing dark anywhere.
	plush = {
		clock = 12.6,
		bright = 2,
		mirror = 0.1,
		soft = 0.8,
		light = 0.03,
		contrast = -0.04,
		colour = 0.08,
		shade = rgb(0xC3B3DA),
		dense = 0.36,
		clear = 60,
		bloom = 0.45,
		bloomFrom = 1.2,
	},
	-- A fair at night: dark, everything that shines blooms, spotlights in the haze.
	foil = {
		clock = 16.6,
		latitude = 35,
		bright = 2,
		mirror = 1,
		exposure = 0.1,
		contrast = 0.2,
		colour = 0.25,
		shade = rgb(0x8466C8),
		shift = rgb(0xFF9AD6),
		dense = 0.32,
		bloom = 1.1,
		bloomSize = 40,
		bloomFrom = 0.95,
		stars = 0.5,
		sunGlow = 1,
	},
	-- Late sun through leaves on wet paint.
	painted = {
		clock = 16.1,
		latitude = 40,
		bright = 2.7,
		mirror = 0.7,
		contrast = 0.1,
		colour = 0.18,
		shade = rgb(0x5F8C97),
		shift = rgb(0xFFE08A),
		dense = 0.34,
		rays = 0.14,
		sunGlow = 0.8,
	},
	-- A film of 1930: no colour, strong light, grain, dark corners.
	film = {
		clock = 14.2,
		latitude = 30,
		bright = 2.7,
		mirror = 0.2,
		soft = 0.15,
		contrast = 0.24,
		colour = -0.92,
		light = 0.02,
		tint = rgb(0xFFF6E3),
		shade = rgb(0x6E6E74),
		dense = 0.36,
		clear = 60,
		bloom = 0.5,
		bloomFrom = 1.1,
		grain = 0.45,
		vignette = 0.42,
		sunGlow = 0.25,
		exposure = 0.5,
	},
	-- Morning above the clouds: soft, everything far melts away.
	fluff = {
		clock = 9.4,
		latitude = 20,
		bright = 1.35,
		mirror = 0.2,
		soft = 1,
		light = 0.02,
		contrast = -0.02,
		colour = 0.1,
		shade = rgb(0xB9B4EA),
		shift = rgb(0xFFD9C2),
		dense = 0.44,
		clear = 30,
		offset = 0.3,
		bloom = 0.6,
		bloomFrom = 1.2,
		bloomSize = 40,
		blurFar = 0.35,
		sharp = 110,
		sunGlow = 0.9,
		exposure = -0.08,
	},
	-- No air: black sky, one white lamp, shadows cut with a knife.
	moon = {
		clock = 14.6,
		latitude = 50,
		bright = 2.9,
		mirror = 0.3,
		soft = 0,
		contrast = 0.18,
		colour = 0.05,
		shade = rgb(0x2C3560),
		indoor = rgb(0x1A2044),
		dense = 0,
		bloom = 0.8,
		bloomFrom = 1.2,
		stars = 1,
		sunGlow = 0.7,
		exposure = -0.05,
	},
}

for _, world in Worlds.List do
	local sky = world.sky
	local look: any = table.clone(BASE)
	look.id = world.id
	look.shade = sky.top:Lerp(sky.haze, 0.45)
	look.shift = sky.sun
	look.air = sky.haze
	look.top = sky.top:Lerp(Color3.new(), 0.12)
	look.high = sky.top:Lerp(sky.horizon, 0.4)
	look.low = sky.horizon
	look.ground = sky.haze:Lerp(sky.horizon, 0.3)
	look.sun = sky.sun
	for key, value in OWN[world.id] or {} do
		look[key] = value
	end
	look.indoor = look.indoor or look.shade:Lerp(Color3.new(), 0.25)
	look.paint = world.colours -- for the painters; never mixed
	Looks[world.id] = look
end

local COLOURS = { "shade", "indoor", "shift", "air", "top", "high", "low", "ground", "sun" }

local made: { [string]: any } = {}
function Looks.deep(id: string, zone: number): any
	local key = id .. zone
	if made[key] then
		return made[key]
	end
	local look = table.clone(Looks[id])
	local turn = (0.13 + zone * 0.17) % 1
	local function turned(colour: Color3, light: number): Color3
		local h, s, v = colour:ToHSV()
		-- Greys take on the colour too, or the film would look the same up there.
		return Color3.fromHSV((h + turn) % 1, math.clamp(s * 0.8 + 0.28, 0, 0.9), v * light)
	end
	for _, name in COLOURS do
		local sky = name == "top" or name == "high" or name == "low" or name == "ground"
		look[name] = turned(look[name], if sky then 0.42 else 0.85)
	end
	look.paint = {}
	for name, colour in Looks[id].paint do
		look.paint[name] = turned(colour, 0.85)
	end
	look.id = key
	look.top = look.top:Lerp(rgb(0x05060F), 0.55)
	look.stars = 0.9
	look.colour = math.max(look.colour, -0.25)
	look.tint = look.tint:Lerp(Color3.fromHSV((0.6 + turn) % 1, 0.45, 1), 0.6) -- the whole place changes its colour
	look.bright *= 0.85
	look.bloom = math.max(look.bloom, 0.7)
	look.bloomFrom = math.min(look.bloomFrom, 1.1)
	look.sunGlow = 1
	look.drift = 0
	made[key] = look
	return look
end

Looks.Changes = {
	-- Ten rings in a row: the world turns gold.
	fever = {
		tint = rgb(0xFFF0C4),
		colour = 0.4,
		contrast = 0.14,
		bloom = 1.2,
		bloomFrom = 0.95,
		air = rgb(0xFFD24A),
		top = rgb(0xFF9A1F),
		high = rgb(0xFFC23D),
		low = rgb(0xFFF0A8),
		ground = rgb(0xFFD978),
		shift = rgb(0xFFD24A),
		wash = 0.6,
		shades = 1,
		sunGlow = 1,
		rays = 0.12,
	},
	storm = {
		bright = 1,
		exposure = -0.25,
		colour = -0.35,
		contrast = 0.12,
		tint = rgb(0xD2DCF5),
		dense = 0.5,
		air = rgb(0x5C6785),
		wash = 0.85,
		top = rgb(0x2B3148),
		high = rgb(0x465070),
		low = rgb(0x7D89A8),
		ground = rgb(0x5C6785),
		sunGlow = 0,
		sunSize = 0,
		shade = rgb(0x6D7894),
	},
	-- A pet leaves for the stars: the day steps back.
	birth = {
		exposure = -0.7,
		bright = 0.8,
		stars = 1,
		bloom = 1.6,
		bloomFrom = 0.8,
		tint = rgb(0xDCD6FF),
		top = rgb(0x090A26),
		high = rgb(0x1D1B4E),
		low = rgb(0x4B3D8C),
		ground = rgb(0x2A2458),
		wash = 1,
		sunGlow = 0,
		sunSize = 0,
	},
	-- First visit of the day: low warm sun.
	morning = {
		clock = 7.2,
		shift = rgb(0xFFC27A),
		tint = rgb(0xFFF1DC),
		dense = 0.36,
		air = rgb(0xFFE3BF),
		wash = 0.45,
		high = rgb(0x9CD3FF),
		low = rgb(0xFFE0B0),
		rays = 0.12,
		sunGlow = 0.9,
	},
	-- Everything around a rare thing goes dark.
	dark = {
		exposure = -1.1,
		bright = 1,
		colour = -0.3,
		vignette = 0.8,
		sunGlow = 0,
	},
}

return Looks

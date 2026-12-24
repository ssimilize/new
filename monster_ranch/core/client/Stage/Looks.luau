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
	  rich              how much of the strength of colour that Measure adds to every look comes into this one (film: 0)
	  blurFar, blurNear, focus, sharp              depth of field. blurFar stays 0 in every look: it smears the painted
	                    sky, which is always the farthest thing. For a close-up only, with Light:Push
	  top, high, low, ground                       the air: overhead, above the horizon, at it, below it. The painters of
	                    Sky/ begin with them; wash (0 to 1) is how much of them lies over the painted sky
	  stars             0 to 1, painted in         sun, sunGlow   the light around the sun     sunSize   0 = it has gone
	  shades            1 = the sun wears its sunglasses
	  clouds, cloudColour                          drift               share of the slow day (0 = the sun stands still)
	  grain, vignette                              the old film

	These numbers are written against each other, not for the engine: Measure.luau turns them into what Lighting gets, and
	keeps white from burning out and matt things from mirroring the sky.

	Looks.Deep(look, zone) is the same place high up in the Deep Sky, under the rule of that zone (content/SkyRules): the
	rule decides about air, light and shadows, the world about shapes. look.rule = its id, for Sky/Signs. (Whatever is not a
	world begins with a capital here: a dream is called "deep".)
	Looks.Changes are laid over any look with Light:Push(name): only the numbers they name, by their share.
]]

local Content = game:GetService("ReplicatedStorage").Content
local Dreams = require(Content.Dreams)
local SkyRules = require(Content.SkyRules)
local Worlds = require(Content.Worlds)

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
	rich = 1,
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
		shade = rgb(0xCEC6CE), -- a blue shade made yellow fur olive (seen in Studio)
		-- A blue one can see down to the hills: nearly white there, everything far away was a pale band.
		low = rgb(0xA9E2FF),
		ground = rgb(0xC0ECFF),
		air = rgb(0xBCE8FF),
		drift = 1,
	},
	-- Light from everywhere, as inside a sweet: pink shadows, wet shine, a big bloom.
	jelly = {
		clock = 15.4,
		bright = 2.1,
		mirror = 1,
		bloom = 0.5,
		bloomSize = 34,
		bloomFrom = 1.5,
		contrast = 0.08,
		colour = 0.14,
		shade = rgb(0xDCC6EE), -- cream and white must stay white: a deeper violet here made every cake lilac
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
		shade = rgb(0xDCCDB4), -- light and warm enough that cream stays cream where the lamp does not reach
		shift = rgb(0xFFD9AE),
		dense = 0.24,
		bloom = 0.15,
	},
	-- A nursery in the morning: a warm lamp from the upper left, clear air, soft shadows of rose. The haze stays thin, or
	-- everything has one and the same pale colour.
	plush = {
		clock = 9.4,
		latitude = 28,
		bright = 2.2,
		mirror = 0.1,
		soft = 0.7,
		light = 0,
		contrast = 0.08,
		colour = 0.14,
		shade = rgb(0xDCC6CE),
		shift = rgb(0xFFEBCF),
		dense = 0.16,
		clear = 200,
		bloom = 0.15,
		bloomFrom = 1.6,
	},
	-- A fair at night: dark, everything that shines blooms, spotlights in the haze.
	foil = {
		clock = 16.6,
		latitude = 35,
		bright = 2,
		mirror = 1,
		exposure = 0.04,
		contrast = 0.16,
		colour = 0.16,
		shade = rgb(0xA89ECC),
		shift = rgb(0xDCE6FF), -- a cool white lamp from the upper right; gold and pink bring the warmth themselves
		dense = 0.14,
		bloom = 0.6,
		bloomSize = 40,
		bloomFrom = 1.6,
		stars = 0.5,
		sunGlow = 1,
	},
	-- Late sun through leaves on wet paint.
	painted = {
		clock = 9.6,
		latitude = 24,
		bright = 2.1,
		mirror = 0.4,
		soft = 0.6,
		light = 0,
		contrast = 0.12,
		colour = 0.2,
		exposure = 0.06,
		shade = rgb(0xE8DAD8), -- one flies towards undersides: a deep green here made linen look like putty
		shift = rgb(0xFFE08A),
		dense = 0.16,
		clear = 220,
		offset = 0.3,
		bloom = 0.4,
		bloomFrom = 1.6,
		rays = 0.1,
		sunGlow = 0.6,
	},
	-- A film of 1930: no colour, strong light, grain, dark corners.
	film = {
		clock = 14.2,
		latitude = 30,
		bright = 2.2,
		mirror = 0.2,
		soft = 0.15,
		contrast = 0.24,
		colour = -0.92,
		rich = 0,
		light = 0.02,
		tint = rgb(0xFFF6E3),
		shade = rgb(0x6E6E74),
		-- Night, and clear: with the grey haze of the world's row in front of it all black turned to milk.
		air = rgb(0x35332F),
		ground = rgb(0x2B2927),
		low = rgb(0x77726A),
		dense = 0.2,
		clear = 160,
		bloom = 0.4,
		bloomFrom = 1.7,
		grain = 0.45,
		vignette = 0.42,
		sunGlow = 0.25,
		exposure = 0.12,
	},
	-- Morning in the wool: a low warm lamp and blue shade, far things a little paler.
	fluff = {
		clock = 9.4,
		latitude = 20,
		bright = 2,
		mirror = 0.2,
		soft = 0.8,
		light = 0,
		contrast = 0.1,
		colour = 0.16,
		shade = rgb(0xD0CCF0),
		shift = rgb(0xFFD9C2),
		-- Deep where the coat is deep, warm at its edge: all pastel it was a white picture.
		top = rgb(0x5468E0),
		high = rgb(0x8C9BFA),
		low = rgb(0xFFC09C),
		ground = rgb(0xA99AEC),
		dense = 0.17,
		clear = 200,
		offset = 0.3,
		bloom = 0.45,
		bloomFrom = 1.6,
		bloomSize = 36,
		sunGlow = 0.5,
		exposure = 0.06,
	},
	-- No air: black sky, one white lamp, shadows cut with a knife, but blue: the ground shines back into them, and a
	-- climber sees nothing but undersides.
	moon = {
		clock = 14.6,
		latitude = 50,
		bright = 2.2,
		mirror = 0.3,
		soft = 0,
		contrast = 0.18,
		colour = 0.05,
		shade = rgb(0x8590D6),
		indoor = rgb(0x626DB4),
		dense = 0,
		bloom = 0.6,
		bloomFrom = 1.6,
		stars = 1,
		sunGlow = 0.7,
		exposure = -0.05,
	},
}

local function lookOf(world: any)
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
	for key, value in OWN[world.id] or world.light or {} do
		look[key] = value
	end
	look.indoor = look.indoor or look.shade:Lerp(Color3.new(), 0.25)
	look.paint = world.colours -- for the painters; never mixed
	Looks[world.id] = look
end
for _, list in { Worlds.List, Dreams.All } :: { any } do -- a dream brings its light in its row
	for _, world in list do
		lookOf(world)
	end
end

-- The painted night over the wide lands (Sky/Painters/night): only a sky, never a look of its own. Light:Hours names it with over = "Night".
Looks.Night = {
	id = "night",
	top = rgb(0x2C2858),
	high = rgb(0x474A8A),
	low = rgb(0x6FA8AE),
	ground = rgb(0x3F6078),
	stars = 0,
	paint = {},
}

-- What a sky rule makes of any place: its own air, light and shadows. The world whose art stands there only keeps its
-- shapes and a part of its colours (`keep`). Painted signs: Sky/Signs.luau. Tint of the things: content/SkyRules.
local RULES: { [string]: any } = {
	-- Nothing but what the lamp on the scarf reaches; everything further off sinks into black.
	night = {
		top = rgb(0x010207),
		high = rgb(0x060B1F),
		low = rgb(0x101C42),
		ground = rgb(0x03050E),
		air = rgb(0x03050F),
		shade = rgb(0x4658A6),
		indoor = rgb(0x323F7E),
		shift = rgb(0x7E97E8),
		sun = rgb(0xC8D6FF),
		keep = 0.35,
		clock = 22.6,
		bright = 1.2,
		exposure = 0.05,
		dense = 0.62,
		clear = 60,
		offset = 0,
		bloom = 1.3,
		bloomFrom = 0.75,
		contrast = 0.12,
		sunSize = 0,
		sunGlow = 0,
		vignette = 0.5,
	},
	-- Silver and lilac, as if all light came twice.
	mirror = {
		top = rgb(0x3B2184),
		high = rgb(0xA37FE6),
		low = rgb(0xFFEAF7),
		ground = rgb(0x6E62C4),
		air = rgb(0xE6D3FF),
		shade = rgb(0xB9A2EC),
		shift = rgb(0xFFE3F4),
		sun = rgb(0xFFF2FB),
		keep = 0.6,
		clock = 9,
		latitude = 0,
		bright = 2.1,
		exposure = -0.02,
		mirror = 1,
		dense = 0.24,
		bloom = 0.7,
		bloomFrom = 1.15,
		contrast = 0.06,
	},
	-- Honey: one warm low light through something thick.
	thick = {
		top = rgb(0xB0500A),
		high = rgb(0xF2951A),
		low = rgb(0xFFD873),
		ground = rgb(0x9A3E05),
		air = rgb(0xF7A928),
		shade = rgb(0xC27A34),
		shift = rgb(0xFFC04A),
		sun = rgb(0xFFF0B0),
		keep = 0.55,
		clock = 16.2,
		latitude = 10,
		bright = 2.2,
		exposure = 0.02,
		mirror = 0.9,
		dense = 0.52,
		clear = 40,
		soft = 0.9,
		bloom = 0.8,
		bloomFrom = 1.1,
		tint = rgb(0xFFEBC4),
	},
	-- Violet lid, a strip of yellow under it, no shadows but in the flash.
	storm = {
		top = rgb(0x14122E),
		high = rgb(0x4A4378),
		low = rgb(0xE6CF62),
		ground = rgb(0x2A2550),
		air = rgb(0x6A6096),
		shade = rgb(0x6F68A2),
		shift = rgb(0xFFF08A),
		sun = rgb(0xFFF3B0),
		keep = 0.4,
		clock = 17,
		bright = 1.3,
		exposure = 0,
		mirror = 0.8,
		dense = 0.46,
		clear = 70,
		soft = 1,
		colour = -0.1,
		contrast = 0.16,
		bloom = 1,
		bloomFrom = 1,
		sunSize = 0,
		sunGlow = 0,
		vignette = 0.3,
	},
	-- Everything pulled upwards into light.
	endless = {
		top = rgb(0xFFF6DC),
		high = rgb(0xFF63B8),
		low = rgb(0xB01E93),
		ground = rgb(0x3A0B6E),
		air = rgb(0xFF7CC4),
		shade = rgb(0xB0479E),
		shift = rgb(0xFFE2B0),
		sun = rgb(0xFFFFFF),
		keep = 0.55,
		clock = 12.1,
		latitude = 0,
		bright = 2.6,
		exposure = 0,
		dense = 0.3,
		bloom = 1.2,
		bloomSize = 40,
		bloomFrom = 1.05,
		sunSize = 0,
		rays = 0.1,
	},
	-- Rose light from one side, blue shade on the other: every thing is two.
	twins = {
		top = rgb(0x5A2F7A),
		high = rgb(0xC58BC9),
		low = rgb(0xFFF0DC),
		ground = rgb(0x3F6FA0),
		air = rgb(0xE9C6DF),
		shade = rgb(0x4CB9D6),
		shift = rgb(0xFF8E74),
		sun = rgb(0xFFF0DC),
		keep = 0.7,
		clock = 8.2,
		latitude = 0,
		bright = 2.7,
		exposure = -0.05,
		dense = 0.24,
		contrast = 0.1,
		bloom = 0.6,
		bloomFrom = 1.15,
		sunSize = 0,
	},
	-- A clear small morning, as if in a picture book.
	planet = {
		top = rgb(0x0B2F6B),
		high = rgb(0x27A6BE),
		low = rgb(0xFFF3C4),
		ground = rgb(0x4FC477),
		air = rgb(0xBDF3E6),
		shade = rgb(0x7FC6C4),
		shift = rgb(0xFFF1C0),
		sun = rgb(0xFFF1B8),
		keep = 0.8,
		clock = 10.4,
		bright = 2.4,
		exposure = 0,
		dense = 0.18,
		clear = 200,
		colour = 0.12,
		bloom = 0.45,
		bloomFrom = 1.3,
	},
	-- Under water without water: green light from the moon, foam white.
	tide = {
		top = rgb(0x052B46),
		high = rgb(0x12768C),
		low = rgb(0xB5FCE6),
		ground = rgb(0x06344F),
		air = rgb(0x5FCFC8),
		shade = rgb(0x2E93A6),
		shift = rgb(0xDDFFF0),
		sun = rgb(0xEFFFF6),
		keep = 0.5,
		clock = 9.8,
		latitude = 45,
		bright = 1.9,
		exposure = 0,
		mirror = 1,
		dense = 0.4,
		clear = 90,
		bloom = 0.8,
		bloomFrom = 1.05,
		tint = rgb(0xE2FFF6),
		sunSize = 0,
	},
}

local made: { [string]: any } = {}
function Looks.Deep(id: string, zone: number): any
	local key = id .. zone
	if made[key] then
		return made[key]
	end
	local rule = SkyRules.ofZone(math.max(1, zone)) :: any
	local own = RULES[rule.id]
	local look = table.clone(Looks[id])
	look.stars, look.grain, look.vignette, look.drift = 0, 0, 0, 0
	look.tint, look.colour, look.light, look.blurFar = WHITE, 0.06, 0, 0
	look.sunSize, look.sunGlow, look.rays = 1, 0.8, 0.03
	for name, value in own do
		look[name] = value
	end
	look.indoor = own.indoor or own.shade:Lerp(Color3.new(), 0.25)
	-- The same rule comes again eight zones later, a little further round the circle of colours.
	local turn = ((zone - 1) // #SkyRules.List * 0.045 + 0.5) % 0.12 - 0.02
	look.paint = {}
	for name, colour in Looks[id].paint do
		local h, s, v = colour:ToHSV()
		local lit = own.low:Lerp(own.high, 1 - v)
		look.paint[name] = lit:Lerp(Color3.fromHSV((h + turn) % 1, s, v), look.keep)
	end
	look.keep = nil
	look.id = key
	look.rule = rule.id
	made[key] = look
	return look
end

Looks.Changes = {
	-- Ten rings in a row: the world turns gold.
	fever = {
		tint = rgb(0xFFF0C4),
		colour = 0.3,
		contrast = 0.14,
		bloom = 1.2,
		bloomFrom = 0.95,
		air = rgb(0xFFC23D),
		top = rgb(0xFF8C1A),
		high = rgb(0xFFAE2B),
		low = rgb(0xFFD23F),
		ground = rgb(0xFFB52E),
		shift = rgb(0xFFD24A),
		wash = 1, -- the whole sky: three quarters of gold over blue were a pale green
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

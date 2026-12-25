--[[
	Air: the hour and the weather, as pure rules: the same on every server and every screen, because both only follow the clock.

		Air.weather(land, now) -> coat id | "clear"      spells of four hours (four minutes); the chances stand in the pages, chapter 9
		Air.fits(land, coat, hour) -> boolean            may this weather be in the sky at this hour? A golden evening is none at ten
		Air.light(base, hour, coat?, share?) -> look     what the light of a land (Stage/Looks) is at this hour, under this weather
		Air.dark(hour) -> 0..1                           0 by day, 1 at night: for lamps, windows, eyes
		Air.golden(hour) -> 0..1                         1 when the sun stands low

	A day: dawn at 5, gold until 8, the light of the land itself from 9 to 16, gold again, dusk at 19, night from 20. The sun goes
	down and the moon comes up in the same minute, at 19.8, when neither shines. A night is blue and never black: one plays in it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)

local Air = {}

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local SPELL = 4 -- hours
local START = 1 -- the first spell of a day begins at 1: 1, 5, 9, 13, 17, 21

-- { coat, chance, the spells in which it may be (by the hour they begin; none: any) }
local WEATHER: { [string]: { any } } = {
	toon = { { "rainbow", 0.14 }, { "golden", 0.5, { 17 } }, { "thunder", 0.1 } },
	jelly = { { "candy", 0.18 }, { "thunder", 0.12 }, { "rainbow", 0.08 } },
	clay = { { "rainbow", 0.14 }, { "ember", 0.14 }, { "golden", 0.5, { 17 } } },
	plush = { { "frost", 0.18 }, { "rainbow", 0.12 }, { "aurora", 0.35, { 21, 1 } } },
	foil = { { "comet", 0.3, { 21, 1 } }, { "candy", 0.12 }, { "prism", 0.14 } },
	painted = { { "rainbow", 0.2 }, { "golden", 0.4, { 17 } }, { "prism", 0.3, { 17 } } },
	film = { { "thunder", 0.2 }, { "shadow", 0.5, { 9 } }, { "golden", 0.4, { 17 } } },
	fluff = { { "frost", 0.22 }, { "aurora", 0.4, { 21, 1 } }, { "candy", 0.08 } },
	moon = { { "comet", 0.2 }, { "shadow", 0.1 }, { "aurora", 0.4, { 21, 1 } } },
}

local function roll(land: string, spell: number): string
	local begins = (spell * SPELL + START) % 24
	local dice = Rng.new(Rng.hash("weather " .. land .. " " .. spell)):Next()
	for _, row in WEATHER[land] do
		if not row[3] or table.find(row[3], begins) then
			dice -= row[2]
			if dice < 0 then
				return row[1]
			end
		end
	end
	return "clear"
end

function Air.fits(land: string, coat: string, hour: number): boolean
	for _, row in WEATHER[land] do
		if row[1] == coat and row[3] then
			for _, begins in row[3] do
				if (hour - begins + 0.5) % 24 < SPELL + 1 then -- half an hour before and after
					return true
				end
			end
			return false
		end
	end
	return true
end

function Air.weather(land: string, now: number): string
	local spell = math.floor((now / Lands.DAY * 24 - START) / SPELL)
	local coat = roll(land, spell)
	-- After a storm the sun comes out, if the land knows the bow.
	if coat ~= "thunder" and roll(land, spell - 1) == "thunder" then
		for _, row in WEATHER[land] do
			if row[1] == "rainbow" then
				return "rainbow"
			end
		end
	end
	return coat
end

-- ─── Light ───────────────────────────────────────────────────────────────────────────

-- What an hour does to the light of a land. sun, dense, bloom: times. exposure, colour, contrast: added. The colours pull theirs to
-- themselves by `pull` (sky), `cast` (shade and tint of the sun). wash: how much of the painted sky they cover. water, glass: the colour of
-- the water and how much it mirrors; its colour is multiplied with the shade, so by night it has to be paler than it shall look.
type Hour = { [string]: any }
-- Violet above, teal at the horizon, never pure blue: what is blue AND saturated glows like neon as soon as the grade adds colour (first
-- film in Studio, 24 Dec 2026: water of 0, 40, 215). So a night takes colour out of the picture, and its lamps bring the gold.
local NIGHT: Hour = {
	sun = 0.62,
	exposure = 0,
	colour = -0.41,
	contrast = 0,
	dense = 0.9,
	pull = 1,
	cast = 1,
	wash = 0.12,
	stars = 1,
	sunSize = 1,
	sunGlow = 0.55,
	tint = rgb(0xE8F2FF),
	shade = rgb(0x8490BC), -- with 7378B2 the meadow was nearly black under a bright sky (14, 42, 20): green light is what it lives on
	shift = rgb(0xC4DCFF),
	top = rgb(0x34335E),
	high = rgb(0x4B4F8C),
	low = rgb(0x6A9AA6),
	ground = rgb(0x4A6C84),
	air = rgb(0x587A96),
	water = rgb(0x7CB8A4),
	glass = 0.3,
	bloom = 2,
	from = 1.1,
}
local DAWN: Hour = {
	sun = 0.75,
	exposure = 0,
	colour = -0.04,
	contrast = 0.03,
	dense = 1.25,
	pull = 1,
	cast = 0.7,
	wash = 0.82,
	stars = 0.15,
	sunSize = 1,
	sunGlow = 0.9,
	tint = rgb(0xFFF0F0),
	shade = rgb(0xB3A2E4),
	shift = rgb(0xFFC7B0),
	top = rgb(0x5B7FE0),
	high = rgb(0xF59BC0),
	low = rgb(0xFFD49A),
	ground = rgb(0xDDA6C0),
	air = rgb(0xFFC4C4),
	water = rgb(0x5FA6C8),
	glass = 0.2,
	bloom = 1.4,
	from = 1.4,
}
local GOLD: Hour = {
	sun = 1,
	exposure = 0.02,
	colour = 0.02,
	contrast = 0.03,
	dense = 1.1,
	pull = 0.75,
	cast = 0.55,
	wash = 0.5,
	stars = 0,
	sunSize = 1,
	sunGlow = 0.8,
	tint = rgb(0xFFF5E6),
	shade = rgb(0xC3B2E0),
	shift = rgb(0xFFCE8C),
	top = rgb(0x5E9BEE),
	high = rgb(0xA6CFF6),
	low = rgb(0xFFE2A6),
	ground = rgb(0xF0C89C),
	air = rgb(0xFFE0B0),
	water = rgb(0x35ACD2),
	glass = 0.15,
	bloom = 1.2,
	from = 1.6,
}
local DAY: Hour = {
	sun = 1,
	exposure = 0,
	colour = 0,
	contrast = 0,
	dense = 1,
	pull = 0,
	cast = 0,
	wash = 0,
	stars = 0,
	sunSize = 1,
	sunGlow = 0.4,
	tint = Color3.new(1, 1, 1),
	shade = GOLD.shade,
	shift = GOLD.shift,
	top = GOLD.top,
	high = GOLD.high,
	low = GOLD.low,
	ground = GOLD.ground,
	air = GOLD.air,
	water = rgb(0x26B0E0),
	glass = 0.12,
	bloom = 1,
	from = 1.8,
}
local DUSK: Hour = {
	sun = 0.7,
	exposure = 0,
	colour = -0.06,
	contrast = 0.05,
	dense = 1.2,
	pull = 1,
	cast = 0.75,
	wash = 0.88,
	stars = 0.3,
	sunSize = 1,
	sunGlow = 1,
	tint = rgb(0xFFEDF0),
	shade = rgb(0xAA9CDE), -- 9A86DE took the green out of every meadow (16, 54, 26)
	shift = rgb(0xFFA988),
	top = rgb(0x3A47B4),
	high = rgb(0xD268B8),
	low = rgb(0xFFAE6E),
	ground = rgb(0xB06CA8),
	air = rgb(0xF59AA8),
	water = rgb(0x84D8A4), -- 6A8FBE was seen as 63, 37, 216 (first play in Studio): the violet shade takes the green away and leaves the blue
	glass = 0.25,
	bloom = 1.6,
	from = 1.3,
}
local function without(hour: Hour, sun: number): Hour
	local copy = table.clone(hour)
	copy.sun, copy.sunSize = sun, 0
	-- Nobody shines now: there is only the shade, and a meadow in it was nearly black.
	copy.shade = hour.shade:Lerp(Color3.new(1, 1, 1), 0.22)
	copy.exposure += 0.1
	return copy
end
local CHANGE = { 4.8, 19.8 } -- sun and moon change places
local HOURS: { { any } } = {
	{ 0, NIGHT },
	{ 4.2, NIGHT },
	{ 4.8, without(DAWN, 0.05) },
	{ 5.6, DAWN },
	{ 7.2, GOLD },
	{ 9, DAY },
	{ 15.8, DAY },
	{ 17.4, GOLD },
	{ 19, DUSK },
	{ 19.8, without(DUSK, 0.05) },
	{ 20.8, NIGHT },
	{ 24, NIGHT },
}

local function mix(a: any, b: any, u: number): any
	return if typeof(a) == "Color3" then a:Lerp(b, u) else a + (b - a) * u
end

local function between(hour: number): (Hour, Hour, number)
	for i = 2, #HOURS do
		if hour <= HOURS[i][1] then
			local from, to = HOURS[i - 1], HOURS[i]
			local u = (hour - from[1]) / (to[1] - from[1])
			return from[2], to[2], u * u * (3 - 2 * u)
		end
	end
	return NIGHT, NIGHT, 0
end

-- 1 while the sun stands low, in the morning and in the evening.
function Air.golden(hour: number): number
	local from, to, u = between(hour % 24)
	return math.clamp((mix(from.sunGlow, to.sunGlow, u) - DAY.sunGlow) / 0.4, 0, 1) * (1 - Air.dark(hour))
end

-- How dark it is under this weather, as far as a lamp cares: with the shadow it is night at noon, and in the rain people light theirs.
local GLOOM: { [string]: number } = { shadow = 1, thunder = 0.62 }
function Air.gloom(hour: number, coat: string?, share: number?): number
	return math.max(Air.dark(hour), (coat and GLOOM[coat] or 0) * (share or 1))
end

function Air.dark(hour: number): number
	local from, to, u = between(hour % 24)
	return math.clamp((mix(from.stars, to.stars, u) - 0.15) / 0.6, 0, 1)
end

-- Where the lamp in the sky stands. The engine sets the sun at 18 and has the moon opposite.
local function clock(hour: number): number
	if hour >= CHANGE[1] and hour <= CHANGE[2] then
		return 6.6 + (hour - CHANGE[1]) / (CHANGE[2] - CHANGE[1]) * 10.8
	end
	local night = (hour - CHANGE[2]) % 24 / (24 - CHANGE[2] + CHANGE[1])
	return (20 + night * 8) % 24
end

-- share: how much of the sky it covers with `sky`, a colour of the day: at night the same cloud is dark. sunset: it is a light of the sun
-- and goes down with it (golden light over a night was a brown one). wet: 1 = everything mirrors a little.
-- Rain makes a picture darker, deeper in colour and shiny, never paler: a grey veil over a coloured world is the one thing it must not be.
local SKIES: { [string]: any } = {
	thunder = {
		share = 0.88,
		sky = rgb(0x3557A6),
		low = rgb(0x86C6E4),
		sun = 0.5,
		cold = 0.1,
		sunSize = 0,
		sunGlow = 0,
		colour = 0.12,
		contrast = 0.1,
		dense = 0.8,
		exposure = -0.12,
		wet = 1,
	},
	frost = {
		share = 0.8,
		sky = rgb(0xA9C8EE),
		low = rgb(0xEAF4FF),
		sun = 0.8,
		tint = rgb(0xEAF4FF),
		dense = 1.6,
		ice = 1, -- the water stands still (client/Sky, Frozen)
	},
	rainbow = {
		share = 0.25,
		sky = rgb(0x6EC4F8),
		low = rgb(0xE8FBFF),
		sun = 1.05,
		colour = 0.05,
		sunGlow = 0.7,
	},
	golden = {
		share = 0.7,
		sky = rgb(0xFFBE7A),
		low = rgb(0xFFDE8C),
		sun = 1.1,
		tint = rgb(0xFFEFCB),
		sunGlow = 1,
		bloom = 1.6,
		sunset = true,
	},
	shadow = {
		share = 0.96,
		sky = rgb(0x232A6C),
		low = rgb(0x8E6AD8),
		sun = 0.35,
		sunSize = 0, -- the moon stands before it (client/Signs)
		sunGlow = 1,
		stars = 1,
		tint = rgb(0xD9D2FF),
		cold = 0.8,
		bloom = 1.8,
	},
	candy = {
		share = 0.65,
		sky = rgb(0xF7A6DC),
		low = rgb(0xFFDDEF),
		sun = 0.95,
		tint = rgb(0xFFEFF8),
		bloom = 1.3,
	},
	comet = { share = 0.2, sky = rgb(0x3B49B8), low = rgb(0x7FA0FF), sun = 1, stars = 1, bloom = 1.4 },
	aurora = {
		share = 0.7,
		sky = rgb(0x5BD8C0),
		low = rgb(0xA6FFD8),
		sun = 1,
		stars = 1,
		tint = rgb(0xDDFFF4),
		bloom = 1.5,
	},
	ember = {
		share = 0.75,
		sky = rgb(0xD98A78),
		low = rgb(0xFFBE86),
		sun = 0.85,
		tint = rgb(0xFFE8D8),
		dense = 1.5,
		sunGlow = 0.8,
	},
	prism = {
		share = 0.6,
		sky = rgb(0xC9B8FF),
		low = rgb(0xFFE4F6),
		sun = 1.05,
		tint = rgb(0xFFF2FF),
		sunGlow = 1,
		bloom = 1.5,
	},
}
Air.SKIES = SKIES

-- The air of a wide land. A look brings the one of a scene of 200 studs (a tenth of this): here it must leave the next hill its
-- colours and still turn the last one blue. No air where the land has none (the moon).
-- The moon stands lower than the sun, so that one sees her without looking up, her light comes from the side and her way lies long on
-- the water.
local WIDE = { dense = 0.6, clear = 220, latitude = 38, moon = 60 }
local MOON = rgb(0xE9F0E2) -- the shine around her
-- Outdoors the sun makes the shapes. The looks were written for a small stage with things seen from the front: nearly all of their
-- light comes from everywhere, and in Studio a hill as large as a village was a flat spot (24 Dec 2026). So here the sun is about
-- twice as strong and never overhead, and the shade is no lighter than SHADE, a little to the blue.
local SHADE = 0.52
local ICE = rgb(0xD3E8F8)
local function outdoors(shade: Color3): Color3
	local k = math.min(1, SHADE / (0.3 * shade.R + 0.59 * shade.G + 0.11 * shade.B))
	return if k == 1
		then shade
		else Color3.new(shade.R * k * 0.98, shade.G * k, math.min(1, shade.B * k * 1.12))
end
local OWN = { moon = { wash = 0, dense = 0 } } -- its painted sky is a night with stars already

function Air.light(base: any, hour: number, coat: string?, share: number?): any
	local now = table.clone(base)
	hour %= 24
	local from, to, u = between(hour)
	local function at(key: string): any
		return mix(from[key], to[key], u)
	end
	local own: any = OWN[base.id] or {}
	local pull, cast = at("pull"), at("cast")
	now.clock = clock(hour)
	now.bright = (3.4 + 0.35 * base.bright) * at("sun")
	local night = hour < CHANGE[1] or hour > CHANGE[2]
	now.latitude = if night then WIDE.moon else WIDE.latitude
	if night and not own.wash then -- a land with a night of its own keeps it
		now.over = "Night" -- the painted sky of Stage/Looks
		now.sun = MOON
	end
	now.exposure = base.exposure + at("exposure")
	now.contrast = base.contrast + at("contrast")
	now.colour = base.colour + at("colour") * base.rich
	now.bloom = base.bloom * at("bloom")
	now.bloomFrom = math.min(base.bloomFrom, at("from"))
	now.stars = math.max(base.stars, at("stars"))
	now.sunSize = base.sunSize * at("sunSize")
	now.sunGlow = mix(base.sunGlow, at("sunGlow"), pull)
	now.tint = mix(base.tint, at("tint"), pull)
	for _, key in { "shade", "indoor", "shift" } do
		local own = if key == "shift" then base[key] else outdoors(base[key])
		now[key] = mix(own, if key == "indoor" then at("shade") else at(key), cast)
	end
	for _, key in { "top", "high", "low", "ground", "air" } do
		now[key] = mix(base[key], at(key), pull)
	end
	now.water, now.glass = at("water"), at("glass")
	now.wash = own.wash or math.max(base.wash, at("wash"))
	now.dense = own.dense or WIDE.dense * at("dense")
	now.clear = WIDE.clear

	local sky = coat and SKIES[coat]
	local much = if sky then share or 1 else 0
	if sky and sky.sunset then
		much *= 1 - 0.95 * Air.dark(hour)
	end
	if sky and much > 0 then
		local dark = 1 - 0.68 * Air.dark(hour)
		local function lit(colour: Color3): Color3
			return Color3.new(
				colour.R * dark,
				colour.G * dark,
				math.min(1, colour.B * (dark + (1 - dark) * 0.25))
			)
		end
		local cover = sky.share * much
		local high, low = lit(sky.sky), lit(sky.low)
		now.top = now.top:Lerp(high:Lerp(Color3.new(), 0.2), cover)
		now.high = now.high:Lerp(high, cover)
		now.low = now.low:Lerp(low, cover)
		now.ground = now.ground:Lerp(high:Lerp(low, 0.4), cover)
		now.air = now.air:Lerp(high:Lerp(low, 0.5), cover)
		now.wash = if own.wash then 0 else math.max(now.wash, cover)
		now.bright *= mix(1, sky.sun, much)
		now.dense *= mix(1, sky.dense or 1, much)
		now.bloom *= mix(1, sky.bloom or 1, much)
		now.shade = now.shade:Lerp(NIGHT.shade, (sky.cold or 0) * much)
		now.indoor = now.indoor:Lerp(NIGHT.shade, (sky.cold or 0) * much)
		now.tint = now.tint:Lerp(sky.tint or now.tint, much)
		now.water = now.water:Lerp(high:Lerp(low, 0.5), cover * 0.35)
		now.colour += (sky.colour or 0) * much
		now.contrast += (sky.contrast or 0) * much
		now.exposure += (sky.exposure or 0) * much
		if sky.ice then
			now.ice = sky.ice * much
			now.water = now.water:Lerp(ICE:Lerp(NIGHT.shade, 0.55 * Air.dark(hour)), now.ice)
			now.glass = mix(now.glass, 0.05, now.ice)
		end
		if sky.wet then
			now.mirror = math.max(base.mirror, 0.92 * sky.wet * much)
			now.glass = math.max(now.glass, 0.3 * sky.wet * much)
		end
		for _, key in { "sunSize", "sunGlow", "stars" } do
			if sky[key] then
				now[key] = mix(now[key], sky[key], much)
			end
		end
	end
	return now
end

return Air

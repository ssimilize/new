--!strict
--[[
	Measure: what a look (Looks, and whatever Light:Push lays over it) becomes in the engine. The one place where that is
	decided: looks are written against each other, and so are the evening, the storm and every moment of a system.

		Measure.of(look) -> { clock, latitude, bright, shade, indoor, mirror, dense, offset, contrast, colour, bloom, bloomFrom }

	The owner, 24 December 2026: "the lighting in the studio its making everything look washed out". Measured on the lawn of
	Toon Meadows: painted 74DB4C, seen AEEC82; near the camera even D7F4A1. The causes, in the order of their weight:
	  the sky was mirrored in every matt thing, most of all in ground seen at a flat angle (EnvironmentSpecularScale)
	  sun and shade together gave far more than one, so every pale colour burnt out
	  the air lay on everything behind the fence
	No SunRaysEffect any more (24 December, first play in Studio): whoever looked towards the sun of Plush Hills had a white veil over
	half the picture, and four pictures from one spot showed that the rays alone made it (strength 0.10; air and bloom had no part in
	it). Without them the painted sun has his face back. previews/film/studio_night_1/light_1_as_is.jpg, light_2_no_sunrays.jpg.
	What looks at the camera mostly lies in the shade: the sun stands behind the things. So the shade is nearly as strong as it
	is written and the sun less than half as strong; with a deep shade the pets had dull faces and white fences were grey.
	Measured with a board of painted squares (labs/pitch/board.luau), four hours, 24 December 2026.
]]

local Measure = {}

-- Bus 5: at noon the lawn gave back all of its paint and more (0.56; painted 0.55) and lay there like neon. SUN and DEEP bring it to
-- 0.42, with the shadows on it as deep as before.
local SUN = 0.34
local DEEP = 0.24

-- The shade of a night is dark enough, the shade of a day is a little too light.
local function deeper(shade: Color3): Color3
	local light = 0.3 * shade.R + 0.59 * shade.G + 0.11 * shade.B
	local share = 1 - DEEP * math.clamp((light - 0.4) / 0.38, 0, 1)
	return Color3.new(shade.R * share, shade.G * share, shade.B * share)
end

-- Roblox fades a painted sky out while the sun is down: behind every night stood plain black (film of bus 4, 24 December). So
-- at night the sun himself stands where the moon would, and shines as weakly as she does. MOON: her share of his light.
local MOON = 0.126 / SUN

-- The sun at the edge of the land lights the air before it: a white veil over half the picture (18.2 h of the same bus). So the
-- lower he stands, the less air there is, down to half.
local LOW = 1.5 -- hours

function Measure.of(look: any): { [string]: any }
	local night = look.clock < 6 or look.clock > 18
	local up = math.min(math.abs(look.clock - 6), math.abs(look.clock - 18)) / LOW
	local thin = if night then 1 else 0.5 + 0.5 * math.min(up, 1)
	return {
		clock = if night then (look.clock + 12) % 24 else look.clock,
		latitude = if night then 47 - look.latitude else look.latitude, -- so the light comes from where she stood
		bright = look.bright * SUN * (if night then MOON else 1),
		shade = deeper(look.shade),
		indoor = deeper(look.indoor),
		mirror = 0.35 * look.mirror ^ 3, -- foil and jelly (1) keep a shine, plastic (0.5) and below have next to none
		dense = look.dense * 0.3 * thin,
		offset = 0,
		contrast = look.contrast + 0.05,
		colour = look.colour + 0.17 * look.rich, -- the old film has none, and what comes into it brings its own
		bloom = look.bloom * 0.6,
		bloomFrom = math.max(look.bloomFrom, 1.8),
	}
end

return Measure

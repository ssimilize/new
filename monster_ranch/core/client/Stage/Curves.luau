--[[
	Curves: how the size and the opacity of a particle go over its life; for the recipes in Effects and Crafts.
]]

local POP = { { 0, 0.3 }, { 0.12, 1 }, { 0.6, 0.8 }, { 1, 0 } } -- there at once, gone at the end
local GROW = { { 0, 0.25 }, { 0.3, 0.8 }, { 1, 1 } }
local SHRINK = { { 0, 1 }, { 1, 0 } }
local SWELL = { { 0, 0 }, { 0.5, 1 }, { 1, 0 } }

local function scaled(curve: { { number } }, by: number): { { number } }
	local out = {}
	for index, key in curve do
		out[index] = { key[1], key[2] * by }
	end
	return out
end
local function pop(by: number)
	return scaled(POP, by)
end
local function grow(by: number)
	return scaled(GROW, by)
end
local function shrink(by: number)
	return scaled(SHRINK, by)
end
local function swell(by: number)
	return scaled(SWELL, by)
end

local FADE = { { 0, 0.9 }, { 0.5, 0.7 }, { 1, 0 } }
local DRAWN = { { 0, 0 }, { 0.15, 1 }, { 0.85, 1 }, { 1, 0 } } -- light that runs to the middle
local FLASH = { { 0, 1 }, { 0.35, 0.7 }, { 1, 0 } }

return {
	pop = pop,
	grow = grow,
	shrink = shrink,
	swell = swell,
	FADE = FADE,
	DRAWN = DRAWN,
	FLASH = FLASH,
}

--!strict
--[[
	Giggle: she holds it back, and it runs through the quilt under one's own feet: one wave from her feet to her pillow. The server sends only when
	it began; its height is the same for everybody.

	  Giggle.lift(began, now, x, z) -> studs         0 where it is not; x, z from the middle of the land
	  Giggle.crest(began, now) -> x | nil            where it is highest just now
	  Giggle.throws(began, before, now, x, z, size) -> up, along | nil     it has gone through under her since `before`: small ones are
	                                                 thrown up and taken along to the west, a house only sways
]]

local GIGGLE = require(script.Parent.Config).GIGGLE

local Giggle = {}

function Giggle.crest(began: number, now: number): number?
	local t = (now - began) / GIGGLE.seconds
	if t < 0 or t > 1 then
		return nil
	end
	return GIGGLE.from + (GIGGLE.to - GIGGLE.from) * t
end

-- It grows out of her feet, dies away at the pillow and at the seams.
local function strength(x: number, z: number): number
	local along = math.clamp((GIGGLE.from - x) / 90, 0, 1) * math.clamp((x - GIGGLE.to) / 90, 0, 1)
	return along * math.clamp((GIGGLE.side - math.abs(z)) / 120, 0, 1)
end

function Giggle.lift(began: number, now: number, x: number, z: number): number
	local crest = Giggle.crest(began, now)
	if not crest then
		return 0
	end
	local far = math.abs(x - crest) / GIGGLE.wide
	if far >= 1 then
		return 0
	end
	return GIGGLE.high * (0.5 + 0.5 * math.cos(far * math.pi)) * strength(x, z)
end

function Giggle.throws(
	began: number,
	before: number,
	now: number,
	x: number,
	z: number,
	size: number
): (number?, number?)
	local was, is = Giggle.crest(began, before), Giggle.crest(began, now)
	local row = GIGGLE.throws[size + 1]
	if not was or not is or not row or not (x <= was and x > is) then
		return nil, nil
	end
	local much = strength(x, z)
	if much < 0.3 then
		return nil, nil
	end
	return row[1] * much, row[2] * much
end

return Giggle

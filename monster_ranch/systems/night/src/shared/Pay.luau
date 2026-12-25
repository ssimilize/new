--!strict
--[[
	Pay: what a wave of Suction Night is worth (NUMBERS.md 17.4). The first FULL waves of a real day pay all of it, the next HALF one half, then a
	night is there for toys and fun. Only who has moved a light during the wave is paid. The day is the game's (content/Calendar, 05:00 UTC).
	A parcel is part of what its wave pays: whoever takes one has had that wave, also when she stops the night before it is over.

	  Pay.wave(save, day, moved) -> stars       save = { day, waves }, changed here
	  Pay.left(save, day) -> full, half         waves that still pay today
]]

local Pay = { STARS = 75, FULL = 15, HALF = 15 }

type Save = { day: number, waves: number }

local function today(save: Save, day: number): number
	return if save.day == day then save.waves else 0
end

function Pay.left(save: Save, day: number): (number, number)
	local n = today(save, day)
	return math.max(0, Pay.FULL - n), math.min(Pay.HALF, math.max(0, Pay.FULL + Pay.HALF - n))
end

function Pay.wave(save: Save, day: number, moved: boolean): number
	if not moved then
		return 0
	end
	local full, half = Pay.left(save, day)
	if full + half == 0 then
		return 0 -- the count ends with the day's pay
	end
	save.waves = today(save, day) + 1
	save.day = day
	return if full > 0 then Pay.STARS else math.floor(Pay.STARS / 2)
end

return Pay

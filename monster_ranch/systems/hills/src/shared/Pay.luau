--[[
	Pay: the stars of the great things of a server (D165). The first of a real day is worth a lot, each one after it a little, however much
	somebody has done; whoever has helped has helped. Pure.

		Pay.stars(kind, days, day) -> n         kind = "gong" | "wonder" | key of a Hill that has been called
		                                        days = { [kind] = Calendar.day of the last first one }: what the save keeps; day = today. A clock
		                                        that jumps back over the change of day does not make a second first one
		Pay.take(kind, days, day) -> n, new     the same, and writes it down; new = days has changed
]]

local Pay = {
	FIRST = { gong = 500, wonder = 500, called = 600 },
	MORE = 150,
}

function Pay.stars(kind: string, days: { [string]: number }, day: number): number
	return if (days[kind] or -math.huge) >= day then Pay.MORE else Pay.FIRST[kind] or Pay.FIRST.called
end

function Pay.take(kind: string, days: { [string]: number }, day: number): (number, boolean)
	local stars, new = Pay.stars(kind, days, day), (days[kind] or -math.huge) < day
	if new then
		days[kind] = day
	end
	return stars, new
end

return Pay

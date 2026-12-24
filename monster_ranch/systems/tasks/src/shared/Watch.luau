--!strict
--[[
	Watch: does this player have something of every length and mood around her? If not, which place should wake up?

		Watch.missing(near) -> { "short" | "middle" | "long" | "calm" | "wild" }     near = { { length, mood } } what is open around her
		Watch.wake(near, asleep) -> { id }     asleep = { { id, length, mood, since } }: as few as can be, who has slept longest first
	What nobody could wake is not asked for: a land without a long one simply has none.
]]
local Watch = {}

Watch.EVERY = 20 -- seconds between two looks
Watch.REACH = 400 -- studs around a player

export type Row = { id: string?, length: string, mood: string, since: number? }

local WANTED = { "short", "middle", "long", "calm", "wild" }

local function has(rows: { Row }, want: string): boolean
	for _, row in rows do
		if row.length == want or row.mood == want then
			return true
		end
	end
	return false
end

function Watch.missing(near: { Row }): { string }
	local list = {}
	for _, want in WANTED do
		if not has(near, want) then
			table.insert(list, want)
		end
	end
	return list
end

function Watch.wake(near: { Row }, asleep: { Row }): { string }
	local awake, left, ids = table.clone(near), table.clone(asleep), {}
	while true do
		local missing, best, most = Watch.missing(awake), nil :: number?, 0
		for index, row in left do
			local worth = 0
			for _, want in missing do
				worth += if row.length == want or row.mood == want then 1 else 0
			end
			local before = best and left[best]
			if
				worth > most
				or worth == most and worth > 0 and before and (row.since or 0) < (before.since or 0)
			then
				best, most = index, worth
			end
		end
		if not best then
			return ids
		end
		local row = table.remove(left, best) :: Row
		table.insert(awake, row)
		table.insert(ids, row.id :: string)
	end
end

return Watch

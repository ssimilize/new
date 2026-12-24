--[[
	Clock: when the great things of a server happen. Pure, from the time alone: every server and every client gets the same answer.

	A row: { id, every = seconds, first = seconds after midnight UTC, long = seconds at most, rank }. Whoever has the higher rank keeps his
	time; what would fall into it, or closer than QUIET to it, waits until after. Whatever has waited past its own next turn is left out.

		Clock.rows                          the gong; a dusk giant, the wonder of the day and the patch are more rows, nothing else
		Clock.plan(rows, from, till) -> { { id, n, at, till } }       in order of time; n = how often it has come since 1970
		Clock.next(id, now, rows?) -> { id, n, at, till } | nil       the first that begins after now
		Clock.pricks(comes, row, left) -> boolean       are the ears of this one up, `left` seconds before the gong wakes `comes`?
]]

local Config = require(script.Parent.Config)

export type Row = { id: string, every: number, first: number, long: number, rank: number }
export type Turn = { id: string, n: number, at: number, till: number }

local Clock = {}

local QUIET = 120

Clock.QUIET = QUIET
Clock.rows = { { id = "gong", every = Config.EVERY, first = 0, long = 420, rank = 1 } } :: { Row }

function Clock.plan(rows: { Row }, from: number, till: number): { Turn }
	local order = table.clone(rows)
	table.sort(order, function(a, b)
		return a.rank > b.rank
	end)
	-- Begins early enough that what waits from before `from` is known.
	local early = 0
	for _, row in rows do
		early = math.max(early, row.every, row.long + QUIET)
	end
	local list: { Turn } = {}
	for _, row in order do
		local n = math.floor((from - early * 2 - row.first) / row.every)
		while n * row.every + row.first < till do
			local due = n * row.every + row.first
			local at, moved = due, true
			while moved do
				moved = false
				for _, other in list do
					if at < other.till + QUIET and at + row.long + QUIET > other.at then
						at, moved = other.till + QUIET, true
					end
				end
			end
			if at < due + row.every then
				table.insert(list, { id = row.id, n = n, at = at, till = at + row.long })
			end
			n += 1
		end
	end
	table.sort(list, function(a, b)
		return a.at < b.at
	end)
	local out = {}
	for _, turn in list do
		if turn.at >= from and turn.at < till then
			table.insert(out, turn)
		end
	end
	return out
end

function Clock.next(id: string, now: number, rows: { Row }?): Turn?
	local all = rows or Clock.rows
	local far = 0
	for _, row in all do
		if row.id == id then
			far = row.every * 3
		end
	end
	for _, turn in Clock.plan(all, now + 0.001, now + far) do
		if turn.id == id then
			return turn
		end
	end
	return nil
end

-- It runs over the skyline like a wind: a second and a half for a whole land.
function Clock.pricks(comes: any, row: any, left: number): boolean
	if not comes or left <= 0 or left > Config.WARN then
		return false
	end
	local far = math.sqrt((comes.x - row.x) ^ 2 + (comes.z - row.z) ^ 2)
	return Config.WARN - left > far / 500
end

return Clock

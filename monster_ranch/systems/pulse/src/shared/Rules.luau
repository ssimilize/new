--[[
	Pulse: pure rules. No service, no state of its own.

	  Rules.span(steps, n) -> "<1" | "1-3" | ... | "60+"          in which step of a ladder a number lies
	  Rules.word(value, private?) -> string                      what may stand in a field: "none", "other", "yes", "no" or a word
	  Rules.matches(when, payload) -> boolean
	  Rules.fields(specs, payload, now) -> { string }            now = { land, size, sizes = { id }, private = { name } }
	  Rules.purse() / Rules.take(purse, now, limit) -> boolean   at most `limit` calls in any 60 seconds
	  Rules.limit(purse config, players, rank) -> number
	  Rules.box() / Rules.put(box, item, most) / Rules.due(box, now, player?) -> { item } / Rules.remove(box, item)
	      what waits to be sent: items with the same key are one, with the sum as value
]]

local Rules = {}

-- Never read from a payload, whatever a row says: these name somebody, or one thing of somebody.
Rules.PRIVATE = {
	user = true,
	users = true,
	userId = true,
	owner = true,
	name = true,
	displayName = true,
	text = true,
	key = true,
	with = true,
	on = true,
	other = true,
	crew = true,
	by = true,
}

local LONGEST = 24

function Rules.span(steps: { number }, n: number): string
	if n < steps[1] then
		return "<" .. steps[1]
	end
	for i = 1, #steps - 1 do
		if n < steps[i + 1] then
			return steps[i] .. "-" .. steps[i + 1]
		end
	end
	return steps[#steps] .. "+"
end

-- Letters and underscores only: every id of a player, a body or a slot has a digit in it.
function Rules.word(value: any, private: { string }?): string
	if value == nil then
		return "none"
	elseif type(value) == "boolean" then
		return if value then "yes" else "no"
	elseif type(value) ~= "string" or #value > LONGEST or not string.match(value, "^%a[%a_]*$") then
		return "other"
	end
	for _, name in private or {} do
		if string.lower(value) == string.lower(name) then
			return "other"
		end
	end
	return value
end

function Rules.matches(when: { [string]: any }?, payload: { [string]: any }): boolean
	for key, value in when or {} do
		if payload[key] ~= value then
			return false
		end
	end
	return true
end

function Rules.fields(specs: { string }, payload: { [string]: any }, now: any): { string }
	local out = {}
	for i = 1, math.min(3, #specs) do
		local spec = specs[i]
		local first = string.sub(spec, 1, 1)
		if first == "=" then
			out[i] = string.sub(spec, 2)
		elseif spec == "@land" then
			out[i] = Rules.word(payload.land or now.land, now.private)
		elseif first == "#" then
			local size = payload[string.sub(spec, 2)]
			out[i] = type(size) == "number" and now.sizes[size + 1] or "none"
		elseif Rules.PRIVATE[spec] then
			out[i] = "other"
		else
			out[i] = Rules.word(payload[spec], now.private)
		end
	end
	return out
end

-- ─── The purse ───────────────────────────────────────────────────────────────────────

function Rules.purse(): { number }
	return {}
end

function Rules.take(purse: { number }, now: number, limit: number): boolean
	while purse[1] and purse[1] <= now - 60 do
		table.remove(purse, 1)
	end
	if #purse >= limit then
		return false
	end
	table.insert(purse, now)
	return true
end

function Rules.limit(purse: any, players: number, rank: number): number
	local all = purse.base + purse.perPlayer * players
	return if rank > purse.urgent then all - purse.reserve else all
end

-- ─── What waits ──────────────────────────────────────────────────────────────────────

function Rules.box(): any
	return { list = {}, keys = {}, seq = 0, dropped = 0 }
end

function Rules.remove(box: any, item: any)
	local at = table.find(box.list, item)
	if at then
		table.remove(box.list, at)
		if item.key then
			box.keys[item.key] = nil
		end
	end
end

-- item = { rank, due, value, key?, ... }. Over `most`, the least important goes first, of those the newest.
function Rules.put(box: any, item: any, most: number)
	local same = item.key and box.keys[item.key]
	if same then
		same.value += item.value
		return
	end
	box.seq += 1
	item.seq = box.seq
	table.insert(box.list, item)
	if item.key then
		box.keys[item.key] = item
	end
	if #box.list > most then
		local worst = box.list[1]
		for _, other in box.list do
			if other.rank > worst.rank or other.rank == worst.rank and other.seq > worst.seq then
				worst = other
			end
		end
		Rules.remove(box, worst)
		box.dropped += 1
	end
end

-- The most important first. With a player: everything of hers, due or not.
function Rules.due(box: any, now: number, player: any?): { any }
	local list = {}
	for _, item in box.list do
		if if player then item.player == player else item.due <= now then
			table.insert(list, item)
		end
	end
	table.sort(list, function(a, b)
		if a.rank ~= b.rank then
			return a.rank < b.rank
		end
		return a.seq < b.seq
	end)
	return list
end

return Rules

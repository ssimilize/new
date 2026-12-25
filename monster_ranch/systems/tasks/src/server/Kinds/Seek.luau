--[[
	Any-size hide and seek, server: somebody lays the blindfold over her eyes, they hide, and whoever touches one as large as it is has
	it. All who are there seek together. Nothing says where they are but the things themselves: one too many.

	With somebody else at the stump one counts longer, and the others may hide too: whoever stands still beside a thing as large as she
	is becomes a second one of it, and one of the five sits down again for her. When she moves or changes her size she is herself, and
	can be a thing again twice. She is found like the five: by somebody of her size who touches her, thing or not. Nobody has to: who
	is no thing when the counting is over seeks. The last one for whom they look in vain for Plan.LAST seconds has won.

	open[task].now = { seed, at = 0 | when they began to hide, count = seconds, by = user who counts, may = { [u<id>] = true } who can hide,
		found = { [h<n>] = user id | 0 = sat down for a player }, who = { [u<id>] = how many },
		hid = { [u<id>] = { user, mask, turns, found = false | user id, won?, and a row of Plan.twin } }, last = false | since when }
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Seek)

local Seek = {}

local told: { [string]: { [any]: any } } = {} -- [task][player] = the one that has laughed at her size
local still: { [string]: { [any]: any } } = {} -- [task][player] = { x, z, size, since }

function Seek.Open(_shelf: any, place: any, seed: number): any
	told[place.id], still[place.id] = {}, {}
	return { seed = seed, at = 0, count = Plan.COUNT, found = {}, who = {}, may = {}, hid = {}, last = false }
end

local function id(player: any): string
	return "u" .. player.UserId
end

function Seek.Begin(shelf: any, place: any, now: any, player: any): any
	if now.at > 0 then
		shelf.Fail("They hide already.")
	end
	now.at, now.by = shelf.Now(), player.UserId
	now.who[id(player)] = 0
	for _, other in shelf.Mount:Within(place.x, place.z, Plan.CROWD) do
		if other ~= player and not shelf.Mount:Busy(other) then
			now.may[id(other)], now.count = true, Plan.LONG
		end
	end
	shelf.Show(place.id)
	return {}
end

-- She stands still beside something like herself: from now on she is one of them.
local function settle(shelf: any, place: any, now: any, player: any): boolean
	local at, size, time = shelf.Mount:Where(player), shelf.Size(player), shelf.Now()
	local was = still[place.id][player]
	if not at or shelf.Mount:Busy(player) then
		still[place.id][player] = nil
		return false
	elseif not was or was.size ~= size or math.abs(at.x - was.x) + math.abs(at.z - was.z) > Plan.STEP / 2 then
		still[place.id][player] = { x = at.x, z = at.z, size = size, since = time }
		return false
	elseif time - was.since < Plan.STILL then
		return false
	end
	local row: any = Plan.twin(place, at.x, at.z, size)
	if not row then
		return false
	end
	local before = now.hid[id(player)]
	row.user, row.mask, row.found = player.UserId, true, false
	row.turns = if before then before.turns else Plan.TURNS
	now.hid[id(player)] = row
	return true
end

-- Who hides, whose cover is gone, and who has left the game or run away from it.
local function hiders(shelf: any, place: any, now: any, counting: boolean): boolean
	local changed = false
	if counting then
		local n = 0
		for _ in now.hid do
			n += 1
		end
		for who in now.may do
			local player = shelf.Player(tonumber(string.sub(who, 2)))
			if player and not now.hid[who] and n < Plan.MOST and settle(shelf, place, now, player) then
				n, changed = n + 1, true
			end
		end
	end
	for who, row in now.hid do
		local player = shelf.Player(row.user)
		if row.found then
			continue
		elseif not player or not shelf.Mount:Near(player, place.x, place.z, Plan.FAR + 40) then
			now.hid[who], changed = nil, true
		elseif row.mask then
			local at = shelf.Mount:Where(player)
			if (at.x - row.x) ^ 2 + (at.z - row.z) ^ 2 > Plan.STEP ^ 2 or shelf.Size(player) ~= row.size then
				row.mask, changed = false, true
				row.turns -= if counting then 0 else 1
				still[place.id][player] = nil
			end
		elseif row.turns >= 0 and settle(shelf, place, now, player) then
			changed = true
		end
	end
	return changed
end

-- Is somebody there who touches it in its own size? row = where and how large it is, name = for whom she has been told already.
local function touched(shelf: any, place: any, now: any, row: any, name: any): any
	for _, player in shelf.Mount:Within(row.x, row.z, Plan.reach(row, 3)) do
		local size, own = shelf.Size(player), now.hid[id(player)]
		if own and not own.found or not shelf.Mount:Near(player, row.x, row.z, Plan.reach(row, size)) then
			continue
		elseif size == row.size then
			return player
		elseif told[place.id][player] ~= name then
			told[place.id][player] = name
			shelf.Oops(player, place.id, if size < row.size then "small" else "large")
		end
	end
	return nil
end

local function counts(now: any, player: any)
	now.who[id(player)] = (now.who[id(player)] or 0) + 1
end

function Seek.Tick(shelf: any, place: any, now: any)
	if now.at == 0 then
		return
	end
	local time = shelf.Now() - now.at
	local changed = hiders(shelf, place, now, time < now.count)
	if time < now.count then
		if changed then
			shelf.Show(place.id)
		end
		return
	elseif time > now.count + Plan.TIME then
		for _, row in now.hid do
			if not row.found then
				shelf.Finish(shelf.Player(row.user), place.id) -- nobody has found her
			end
		end
		shelf.Again(place.id) -- they come out by themselves
		return
	end
	if not now.sought then
		now.sought, changed = true, true
		local n = 0
		for _ in now.hid do
			n += 1
			now.found["h" .. Plan.OUT[n]] = 0
		end
	end
	local left = 0
	for n, row in Plan.make(now.seed, place) do
		if not now.found["h" .. n] then
			local player = touched(shelf, place, now, row, n)
			if player then
				now.found["h" .. n], changed = player.UserId, true
				counts(now, player)
			else
				left += 1
			end
		end
	end
	local hidden = 0
	for who, row in now.hid do
		if row.found then
			continue
		end
		local target = row
		if not row.mask then
			local him = shelf.Player(row.user)
			local at = shelf.Mount:Where(him)
			target = { x = at.x, z = at.z, wide = 0, size = shelf.Size(him) }
		end
		local player = touched(shelf, place, now, target, who)
		if player then
			row.found, row.mask, changed = player.UserId, false, true
			row.x, row.z = target.x, target.z
			counts(now, player)
			now.who[who] = now.who[who] or 0
		else
			hidden += 1
		end
	end
	if left == 0 and hidden > 0 then
		if not now.last then
			now.last, changed = shelf.Now(), true
		elseif shelf.Now() - now.last > Plan.LAST then
			hidden = 0
			for who, row in now.hid do
				if not row.found then
					row.won, now.who[who] = true, now.who[who] or 0
				end
			end
		end
	end
	if changed then
		shelf.Show(place.id)
	end
	if left + hidden == 0 then
		local paid = {}
		for _, player in shelf.Mount:Within(place.x, place.z, Plan.FAR + 80) do
			if now.who[id(player)] then
				table.insert(paid, player)
			end
		end
		shelf.Solve(place.id, paid)
	end
end

function Seek.Idle(shelf: any, place: any, now: any)
	if now.at > 0 then
		shelf.Again(place.id)
	end
end

-- A good place for her: where one of the five would hide in another round, not beside one of this round.
local function nook(place: any, now: any, player: any): any
	local rows = Plan.make(now.seed, place)
	for try = 1, 6 do
		for _, spot in Plan.make(now.seed + player.UserId % 97 + try, place) do
			local free = true
			for _, row in rows do
				free = free and (row.x - spot.x) ^ 2 + (row.z - spot.z) ^ 2 > 50 * 50
			end
			if free and Plan.twin(place, spot.x, spot.z, spot.size) then
				return { x = spot.x, z = spot.z, size = spot.size }
			end
		end
	end
	return nil
end

function Seek.Hint(shelf: any, place: any, now: any, player: any): any
	if now.at == 0 then
		return { x = place.x, z = place.z }
	end
	local own = player and now.hid[id(player)]
	if own and not own.found then
		if own.mask then
			return { x = own.x, z = own.z, size = own.size } -- she holds still
		end
		return if own.turns >= 0 then nook(place, now, player) else nil -- somewhere else, as another thing; or only away
	elseif player and now.may[id(player)] and shelf.Now() - now.at < now.count then
		local spot = nook(place, now, player)
		if spot then
			return spot
		end
	end
	for n, row in Plan.make(now.seed, place) do
		if not now.found["h" .. n] then
			return { x = row.x, z = row.z, size = row.size }
		end
	end
	for _, row in now.hid do
		if not row.found and row ~= own then
			local him = not row.mask and shelf.Player(row.user)
			local at = him and shelf.Mount:Where(him)
			return if at
				then { x = at.x, z = at.z, size = shelf.Size(him) }
				else { x = row.x, z = row.z, size = row.size }
		end
	end
	return { x = place.x, z = place.z }
end

return Seek

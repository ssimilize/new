--[[
	Duel, server: see shared/Duel. Kinds/Sumo hands the pan over when two stand on it, and gets it back when Tick says false.

		Duel.On(shelf, place) -> { player }         who stands on the pancake and fits onto it
		Duel.Begin(shelf, place, now)
		Duel.Tick(shelf, place, now) -> boolean     false: it is over, he pushes again himself
		Duel.Hint(shelf, place, now, player) -> hint
	Cheat     where everybody is and how fast comes from Mount; a round in which nobody has pushed anybody counts for nobody, so stepping
	          off twice wins nothing. Both are paid when it is won, once a game day like everything
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Sumo = require(Shared.Kinds.Sumo)
local Plan = require(Shared.Duel)

local Duel = {}

local last: { [string]: { [any]: any } } = {} -- [task][player] = { x, z, vx, vz, t }
local calm: { [string]: { [string]: number } } = {} -- [task][pair] = when they may meet again

local function id(player: any): string
	return "u" .. player.UserId
end

function Duel.On(shelf: any, place: any): { any }
	local list = {}
	for _, player in shelf.Mount:Within(place.x, place.z, Sumo.wide(1) + 1) do
		if
			shelf.Size(player) <= Plan.LARGEST
			and not shelf.Mount:Busy(player)
			and not shelf.Behind(player)
		then
			table.insert(list, player)
		end
	end
	return list
end

local function round(shelf: any, place: any, now: any)
	local duel = now.duel
	duel.n += 1
	duel.at, duel.inn, duel.met, duel.over, duel.hit = shelf.Now() + Plan.READY, {}, false, false, false
	last[place.id], calm[place.id] = {}, {}
	shelf.Show(place.id)
end

function Duel.Begin(shelf: any, place: any, now: any)
	now.n, now.x, now.z, now.far, now.fell, now.won, now.lost = 0, 0, 0, 0, false, 0, 0
	now.duel = { n = 0, points = {}, draws = 0, count = 0 }
	round(shelf, place, now)
end

local function over(shelf: any, place: any, now: any, user: number)
	local duel = now.duel
	duel.over = { user = user, at = shelf.Now() }
	if user == 0 then
		duel.draws += 1
	else
		duel.draws, duel.points["u" .. user] = 0, (duel.points["u" .. user] or 0) + 1
	end
	shelf.Show(place.id)
	if user ~= 0 and duel.points["u" .. user] >= Plan.WIN then
		local paid = {}
		for _, player in shelf.Mount:Within(place.x, place.z, 200) do
			if duel.points[id(player)] then
				table.insert(paid, player)
			end
		end
		now.won = Sumo.WIN
		shelf.Solve(place.id, paid)
	end
end

local function who(shelf: any, place: any, player: any): any
	local at, time, list = shelf.Mount:Where(player), shelf.Now(), last[place.id]
	local x, z, was = at.x - place.x, at.z - place.z, list[player]
	local row = { x = x, z = z, y = at.y or 0, vx = 0, vz = 0, t = time, size = shelf.Size(player) }
	if was and time > was.t then
		row.vx, row.vz = (x - was.x) / (time - was.t), (z - was.z) / (time - was.t)
	end
	list[player] = row
	return row
end

local function pushes(shelf: any, place: any, now: any, a: any, b: any, one: any, two: any)
	local pair = if a.UserId < b.UserId then a.UserId .. "_" .. b.UserId else b.UserId .. "_" .. a.UserId
	local time = shelf.Now()
	if
		(calm[place.id][pair] or 0) > time
		or math.abs(one.y - two.y) > Big.SIZES[math.max(one.size, two.size) + 1].studs
	then
		return
	end
	local hit = Plan.meet(one, two)
	if not hit then
		return
	end
	calm[place.id][pair] = time + Plan.AGAIN
	local duel, by, to = now.duel, if hit.by == 1 then a else b, if hit.by == 1 then b else a
	duel.met = true
	duel.count += 1
	duel.hit = {
		n = duel.count,
		at = time,
		by = by.UserId,
		to = to.UserId,
		what = hit.what,
		dx = hit.dx,
		dz = hit.dz,
		x = (one.x + two.x) / 2,
		z = (one.z + two.z) / 2,
	}
	for _, player in { by, to } do
		if Plan.throws(hit.what, player == by) then
			shelf.Mount:Lend(player, { studs = Sumo.SPEED * 1.4 }, 2.5)
		end
	end
	if hit.what == "flies" then
		shelf.Slip(to, place.id)
	end
	shelf.Show(place.id)
end

function Duel.Tick(shelf: any, place: any, now: any): boolean
	local duel, time = now.duel, shelf.Now()
	if duel.over then
		if time > duel.over.at + Plan.PAUSE then
			if duel.draws >= Plan.DRAWS then
				return false
			end
			round(shelf, place, now)
		end
		return true
	elseif time < duel.at then
		return true
	elseif next(duel.inn) == nil then
		local list = Duel.On(shelf, place)
		if #list < 2 then
			return time < duel.at + Plan.LATE
		end
		for _, player in list do
			duel.inn[id(player)] = true
			duel.points[id(player)] = duel.points[id(player)] or 0
		end
		duel.at = time
		shelf.Show(place.id)
	end
	-- who is still on it
	local wide, list, rows, changed = Plan.wide(time - duel.at), {}, {}, false
	for name in duel.inn do
		local player = shelf.Player(tonumber(string.sub(name, 2)))
		if
			player
			and shelf.Mount:Near(player, place.x, place.z, wide + 1)
			and shelf.Size(player) <= Plan.LARGEST
			and not shelf.Mount:Busy(player)
		then
			table.insert(list, player)
		else
			duel.inn[name], changed = nil, true
		end
	end
	table.sort(list, function(a, b)
		return a.UserId < b.UserId
	end)
	if #list < 2 then
		over(shelf, place, now, if duel.met and list[1] then list[1].UserId else 0)
		return true
	elseif time > duel.at + Plan.LONG then
		over(shelf, place, now, 0)
		return true
	end
	for n, player in list do
		rows[n] = who(shelf, place, player)
	end
	for n = 1, #list do
		for m = n + 1, #list do
			pushes(shelf, place, now, list[n], list[m], rows[n], rows[m])
		end
	end
	if changed then
		shelf.Show(place.id)
	end
	return true
end

-- The nearest one is looked at: one larger than her runs at her; before a house one is small and lets it slide.
function Duel.Hint(shelf: any, place: any, now: any, player: any): any
	local duel, at = now.duel, shelf.Mount:Where(player)
	local best, least = nil, math.huge
	for name in duel.inn do
		local other = shelf.Player(tonumber(string.sub(name, 2)))
		local there = other and other ~= player and shelf.Mount:Where(other)
		if there and at then
			local far = (there.x - at.x) ^ 2 + (there.z - at.z) ^ 2
			if far < least then
				best, least = other, far
			end
		end
	end
	if duel.over or not best or shelf.Now() < duel.at then
		local side = if player.UserId % 2 == 0 then 1 else -1
		return { x = place.x + 15 * side, z = place.z, size = 1 }
	end
	local most, there = shelf.Size(player), shelf.Mount:Where(best)
	local lights = shelf.Big:Free(player) + Big.SIZES[most + 1].cost
	for size = most + 1, Plan.LARGEST do
		most = if Big.SIZES[size + 1].cost <= lights then size else most
	end
	local size, runs = Plan.answer(shelf.Size(best), most)
	if runs then
		return { x = there.x, z = there.z, size = size }
	end
	return { x = place.x, z = place.z, size = size }
end

return Duel

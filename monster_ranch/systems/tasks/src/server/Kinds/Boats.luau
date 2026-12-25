--[[
	Washed away, server. It begins when somebody comes near. Rules: shared/Kinds/Boats.

	open[task].now = see shared; who = { [u<id>] = true } has caught one
	Oops "knock": the boat was too large for her, she flies off the stone        Oops "wave": she was too large
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Boats)

local Boats = {}

local STARTS, AROUND = 34, 60
local GENTLE = 0.4 -- seconds earlier and later for who has asked for more time
local paws: { [any]: { size: number, since: number } } = setmetatable({}, { __mode = "k" }) :: any

function Boats.Open(_shelf: any, _place: any, seed: number): any
	return { seed = seed, since = false, run = {}, next = 1, ends = {}, saved = 0, who = {} }
end

local function begin(now: any, time: number)
	now.since = time
	local at = time + Plan.FIRST
	for n = 1, Plan.MANY do
		now.run[n] = { n, at }
		at += Plan.gap(n)
	end
end

function Boats.Tick(shelf: any, place: any, now: any, _seconds: number)
	local time, id = shelf.Now(), place.id
	if not now.since then
		if #shelf.Mount:Within(place.x, place.z, STARTS) > 0 then
			begin(now, time)
			shelf.Show(id)
		end
		return
	end
	local here = shelf.Mount:Within(place.x, place.z, Plan.REACH)
	local more = if shelf.Gentle(here) then GENTLE else 0
	for _, player in here do
		local paw, own = paws[player], shelf.Size(player)
		if not paw or paw.size ~= own then
			paws[player] = { size = own, since = time }
		end
	end
	local row = now.run[now.next]
	if not row or time < row[2] - Plan.EARLY - more then
		return
	end
	local size, biggest, best = Plan.make(now.seed).boats[row[1]], -1, nil
	local what = "by"
	for _, player in here do
		local own = shelf.Size(player)
		if own == size and time - paws[player].since >= Plan.OUT then
			what, best = "caught", player -- one of the right size among them is enough
		end
		biggest = math.max(biggest, own)
	end
	if what ~= "caught" then
		if time < row[2] + Plan.LATE + more then
			return
		end
		-- the right one, but only this very moment: it slips through her paw
		what = if biggest == size then "by" else Plan.catch(size, biggest)
	end
	now.ends[now.next] = what
	now.next += 1
	if what == "caught" then
		now.saved += 1
		now.who["u" .. best.UserId] = true
	else
		-- it walks up again, and comes after all the others
		local last = now.run[#now.run]
		table.insert(now.run, { row[1], math.max(last[2], time + 1.2) + Plan.gap(now.saved) })
		if what ~= "by" then
			for _, player in here do
				shelf.Oops(player, id, what)
			end
		end
	end
	if now.saved >= Plan.MANY then
		local helped = {}
		for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
			if now.who["u" .. player.UserId] then
				table.insert(helped, player)
			end
		end
		shelf.Solve(id, helped)
	end
	shelf.Show(id)
end

function Boats.Idle(shelf: any, place: any, now: any)
	if now.since then
		shelf.Again(place.id)
	end
end

function Boats.Hint(_shelf: any, place: any, now: any, _player: any): any
	local row = now.run[now.next]
	return { x = place.x, z = place.z, size = if row then Plan.make(now.seed).boats[row[1]] else 0 }
end

return Boats

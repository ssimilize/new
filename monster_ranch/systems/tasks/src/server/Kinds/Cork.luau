--[[
	The cork, server: it knows his breath and who has a hand on the rope. Rules: shared/Kinds/Cork.

	open[task].now = { seed, at, out = notches, rope = { [u<id>] = { slot, on, size } }, who = { [u<id>] = true: has helped }, tickled }

	Begin          takes the rope, in any size -> {}
	Act "hold"     finger down        Act "loose"   finger up
	All who pull while he breathes out count together (LIGHTS); one notch a breath, two while a kitten tickles his nose behind the hill.
	Whoever still pulls when he breathes in is bumped, and he slides back one notch: always pulling comes to nothing.
	Whoever does nothing goes free: after IDLE seconds without a hand on the rope, and after THROUGH whole breaths without letting go.
	Way "cork": behind him sits somebody who could not get out for a week.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Tasks
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Cork)

local Cork = {}

local mind: { [string]: any } = {} -- [task] = { breath, work, done = this breath has given its notch, slipped }

function Cork.Open(shelf: any, place: any, seed: number): any
	mind[place.id] = { breath = 0, work = 0 }
	return { seed = seed, at = shelf.Now(), out = 0, rope = {}, who = {}, tickled = false }
end

local function off(shelf: any, place: any, now: any, player: any)
	local mine = now.rope["u" .. player.UserId]
	if mine then
		now.rope["u" .. player.UserId] = nil
		shelf.Free(player)
		local x, z = Plan.slot(mine.slot)
		x, z = Fit.out(place, x, z + 6)
		shelf.Mount:Put(player, x, shelf.Height(x, z), z, "cork")
		shelf.Show(place.id)
	end
end

function Cork.Begin(shelf: any, place: any, now: any, player: any): any
	local taken = {}
	for _, one in now.rope do
		taken[one.slot] = true
	end
	local slot = 1
	while taken[slot] do
		slot += 1
	end
	if slot > Plan.MOST then
		shelf.Fail("The rope is full.")
	end
	shelf.Join(player, place, { idle = shelf.Now() }, true)
	local right, ahead = Plan.slot(slot)
	local x, z = Fit.out(place, right, ahead)
	shelf.Mount:Put(player, x, shelf.Height(x, z), z, "cork")
	now.rope["u" .. player.UserId] = { slot = slot, on = false, size = shelf.Size(player) }
	shelf.Show(place.id)
	return {}
end

function Cork.Act(shelf: any, place: any, now: any, player: any, what: string)
	local mine = now.rope["u" .. player.UserId]
	if not mine or (what ~= "hold" and what ~= "loose") then
		shelf.Fail("Not just now.")
	end
	mine.on = what == "hold"
	local this = shelf.Mine(player)
	this.idle, this.through = shelf.Now(), 0
	shelf.Show(place.id)
end

-- A kitten behind the hill, where his nose looks out: a friend set down there, or another player.
local function tickled(shelf: any, place: any, now: any): boolean
	local x, z = Fit.out(place, 0, Plan.HILL - 24)
	for _, player in shelf.Mount:Within(place.x, place.z, 200) do
		if
			not now.rope["u" .. player.UserId]
			and shelf.Size(player) == 0
			and shelf.Mount:Near(player, x, z, Plan.BACK)
		then
			return true
		end
		for _, row in if shelf.Friends.Out then shelf.Friends:Out(player) else {} do
			if shelf.Big:Size(row.key) == 0 and (row.x - x) ^ 2 + (row.z - z) ^ 2 < Plan.BACK ^ 2 then
				return true
			end
		end
	end
	return false
end

local function notch(shelf: any, place: any, now: any)
	now.out += if now.tickled then 2 else 1
	for name, one in now.rope do
		if one.on then
			now.who[name] = true
		end
	end
	shelf.Show(place.id)
	if now.out < Plan.NOTCHES then
		return
	end
	local helped = {}
	for name in now.who do
		local player = shelf.Player(tonumber(string.sub(name, 2)))
		if player then
			table.insert(helped, player)
		end
	end
	for name in table.clone(now.rope) do
		local player = shelf.Player(tonumber(string.sub(name, 2)))
		if player then
			off(shelf, place, now, player)
		end
	end
	shelf.Solve(place.id, helped)
	for _, player in helped do
		shelf.Ways.Give(player, "cork", 0)
	end
end

function Cork.Tick(shelf: any, place: any, now: any, seconds: number)
	local plan, my, time = Plan.make(now.seed), mind[place.id], shelf.Now()
	local breath, out, share = Plan.at(plan, time - now.at)
	if breath ~= my.breath then
		my.breath, my.work, my.done, my.slipped = breath, 0, false, false
		for name, one in table.clone(now.rope) do
			local player = one.on and shelf.Player(tonumber(string.sub(name, 2)))
			local this = player and shelf.Mine(player)
			if this then
				this.through = (this.through or 0) + 1 -- the first one may have been only half a breath
				if this.through > Plan.THROUGH then
					off(shelf, place, now, player)
				end
			end
		end
	end
	local tickles = next(now.rope) ~= nil and tickled(shelf, place, now)
	if tickles ~= now.tickled then
		now.tickled = tickles
		shelf.Show(place.id)
	end
	local lights = 0
	for name, one in table.clone(now.rope) do
		local player = shelf.Player(tonumber(string.sub(name, 2)))
		if not player then
			now.rope[name] = nil
			shelf.Show(place.id)
			continue
		end
		local size = shelf.Size(player)
		if size ~= one.size then
			one.size = size
			shelf.Show(place.id)
		end
		if one.on then
			lights += Big.cost(size)
		elseif time - shelf.Mine(player).idle > Plan.IDLE then
			off(shelf, place, now, player)
		end
	end
	if out then
		if lights >= Plan.LIGHTS and not my.done then
			my.work += seconds
			if my.work >= Plan.WORK then
				my.done = true
				notch(shelf, place, now)
			end
		end
		return
	end
	local into = plan.breaths[(breath - 1) % #plan.breaths + 1].into * share
	if into > Plan.GRACE and not my.slipped and lights >= Plan.LIGHTS then
		my.slipped = true
		now.out = math.max(0, now.out - 1)
		for name, one in now.rope do
			local player = one.on and shelf.Player(tonumber(string.sub(name, 2)))
			if player then
				one.on = false
				shelf.Oops(player, place.id, "bump")
			end
		end
		shelf.Show(place.id)
	end
end

-- Nobody within sight: he sits as deep as ever.
function Cork.Idle(shelf: any, place: any, now: any)
	if now.out > 0 then
		shelf.Again(place.id)
	end
end

function Cork.Left(shelf: any, place: any, now: any, player: any)
	if now.rope["u" .. player.UserId] then
		now.rope["u" .. player.UserId] = nil
		shelf.Show(place.id)
	end
end

function Cork.Hint(shelf: any, place: any, now: any, player: any): any
	local mine = now.rope["u" .. player.UserId]
	if not mine then
		local x, z = Fit.out(place, 0, Plan.STAND)
		return { x = x, z = z, size = 2 }
	end
	local _, out, share = Plan.at(Plan.make(now.seed), shelf.Now() - now.at)
	local pull = out and share < 0.85
	return if pull ~= mine.on then { what = if pull then "hold" else "loose" } else nil
end

return Cork

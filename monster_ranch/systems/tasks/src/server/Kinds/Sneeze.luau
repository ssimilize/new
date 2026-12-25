--[[
	Sneeze, server. The nose is that of a Hill asleep (place.hill): while somebody tickles it no gong takes it (Hills:Keep), and when it is up
	or away nothing happens here. When it will not (its Hollow is open, it gets up soon), now.shut = until when: it turns its nose away,
	the feather is gone, and it is not on the shelf (Tasks:Open). Rules: shared/Kinds/Sneeze.

	Paid is who tickled, who flew and who stood firm. A treat, once a game day: for whoever stood firm, and for whoever came down on the print.
	Cheat: standing there does not tickle, her way is measured here from where Mount has her; where she lands as well.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Bodies = require(script.Parent.Parent.Bodies)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Sneeze)

local Sneeze = {}

local AROUND = 130
local KEEP = 25 -- seconds
local SHUT = 45 -- seconds until one may ask it again
local was: { [string]: { [any]: { x: number, z: number } } } = {} -- [task][player] = where she was a moment ago
local full: { [string]: number } = {} -- [task] = how much of this breath is tickled, 0 to 1

function Sneeze.Open(shelf: any, place: any, seed: number): any
	was[place.id], full[place.id] = {}, 0
	return {
		seed = seed,
		step = 0,
		fill = 0,
		since = shelf.Now(),
		at = false,
		ends = false,
		landed = {},
		who = {},
	}
end

local function frame(place: any, x: number, z: number): (number, number)
	return Fit.into(place, x, z)
end

-- Does it lie here, and will it go on doing so for a while?
local function sleeps(shelf: any, place: any): boolean
	local Hills = shelf.Hills
	return not Hills or Hills:Keep(place.hill, shelf.Now() + KEEP)
end

local function tickle(shelf: any, place: any, seconds: number): { any }
	local before, here, list = was[place.id], {}, {}
	for _, player in shelf.Mount:Within(place.x, place.z, Plan.REACH) do
		local at = shelf.Mount:Where(player)
		local last = before[player]
		here[player] = { x = at.x, z = at.z }
		if last and shelf.Size(player) == 0 then
			local way = math.sqrt((at.x - last.x) ^ 2 + (at.z - last.z) ^ 2)
			if way >= Plan.RUN * seconds then
				table.insert(list, player)
			end
		end
	end
	was[place.id] = here
	return list
end

local function blow(shelf: any, place: any, now: any)
	local bodies = Bodies.at(shelf, place, Plan.FAR + 20, AROUND + 10)
	for _, body in bodies do
		body.x, body.z = frame(place, body.x + place.x, body.z + place.z)
	end
	local what, back = Plan.judge(bodies)
	now.ends = { at = shelf.Now(), who = {}, back = back }
	for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
		local key = shelf.Mount:Lead(player)
		local mine = key and what[key]
		if mine and not shelf.Mount:Busy(player) then
			local name = "u" .. player.UserId
			now.ends.who[name] = mine
			if mine == "fly" then
				shelf.Mount:Lend(player, { studs = 300 }, 6)
			elseif mine == "roll" then
				shelf.Mount:Lend(player, { studs = 90 }, 2)
			end
			if mine ~= "safe" then
				now.who[name] = true
			end
		end
	end
	shelf.Show(place.id)
end

local function over(shelf: any, place: any, now: any)
	local helped = {}
	for _, player in shelf.Mount:Within(place.x, place.z, 420) do
		if now.who["u" .. player.UserId] then
			table.insert(helped, player)
		end
	end
	local paid = shelf.Solve(place.id, helped)
	for player in paid do
		local name = "u" .. player.UserId
		if now.landed[name] or now.ends.who[name] == "stand" then
			shelf.Treat(player, place.land, now.seed, "sneeze")
		end
	end
end

function Sneeze.Tick(shelf: any, place: any, now: any, seconds: number)
	local time, id = shelf.Now(), place.id
	if now.ends then
		local right, ahead = Plan.land(now.seed)
		local x, z = Fit.out(place, right, ahead)
		for _, player in shelf.Mount:Within(x, z, Plan.PRINT) do
			local name = "u" .. player.UserId
			if now.ends.who[name] == "fly" and not now.landed[name] then
				now.landed[name] = true
				shelf.Show(id)
			end
		end
		if time - now.ends.at >= Plan.AFTER then
			over(shelf, place, now)
		end
		return
	elseif now.at then
		if time >= now.at then
			blow(shelf, place, now)
		end
		return
	end
	if now.shut and time < now.shut then
		return
	end
	local list = tickle(shelf, place, seconds)
	if #list == 0 or Plan.breath(now.step, time - now.since) ~= "in" then
		return
	elseif not sleeps(shelf, place) then
		full[id] = 0
		now.step, now.fill, now.who, now.since, now.shut = 0, 0, {}, time, time + SHUT
		shelf.Show(id)
		return
	end
	for _, player in list do
		now.who["u" .. player.UserId] = true
	end
	full[id] += seconds * math.min(2, #list) / Plan.TICKLE
	if full[id] >= 1 then
		full[id] = 0
		now.step, now.fill, now.since = now.step + 1, 0, time
		if now.step >= Plan.STEPS then
			now.at = time + Plan.WARN
		end
		shelf.Show(id)
	elseif math.floor(full[id] * 4) ~= now.fill then
		now.fill = math.floor(full[id] * 4)
		shelf.Show(id)
	end
end

function Sneeze.Idle(shelf: any, place: any, now: any)
	if now.ends then
		if shelf.Now() - now.ends.at >= Plan.AFTER then -- they have all flown away
			over(shelf, place, now)
		end
	elseif now.step > 0 or now.fill > 0 or next(now.who) then
		shelf.Again(place.id)
	end
end

function Sneeze.Close(_shelf: any, place: any, _now: any)
	was[place.id], full[place.id] = nil, nil
end

-- To and fro under the nose as a kitten; a kitten she stays, and then to the print.
function Sneeze.Hint(shelf: any, place: any, now: any, _player: any): any
	if now.ends then
		local x, z = Fit.out(place, Plan.land(now.seed))
		return { x = x, z = z, near = 6 }
	end
	local side = if now.at then 0 elseif math.floor(shelf.Now() / 0.6) % 2 == 0 then -8 else 8
	local x, z = Fit.out(place, side, 4)
	return { x = x, z = z, size = 0, near = 2 }
end

return Sneeze

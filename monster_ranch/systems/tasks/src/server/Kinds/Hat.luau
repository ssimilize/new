--[[
	The hat thief, server. Nobody has to begin, nobody is held: it listens to whoever is there. Rules: shared/Kinds/Hat.

	open[task].now = see shared; last = after so many hats it gives up, settled by who takes the first; who = { [u<id>] = true } has been near it or has taken a hat from it
	Oops "seen": it has seen her        Oops "heard": it has heard her
	Way "hat": it goes along with everybody who was there when the last hat flew, and for whom the way is open.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Hat)

local Hat = {}

local AROUND = 80 -- studs from the hill within which one belongs to it
local NEAR = 16
local last: { [string]: { [any]: any } } = {} -- [task][player] = { x, z, size, grew }: how she was a moment ago

function Hat.Open(shelf: any, place: any, seed: number): any
	last[place.id] = {}
	return {
		seed = seed,
		n = 0,
		a = seed % 7,
		turn = 0,
		at = shelf.Now(),
		caught = 0,
		bald = false,
		who = {},
	}
end

local function run(shelf: any, place: any, now: any, turn: number)
	local a = Plan.at(now, shelf.Now())
	now.a, now.turn, now.at, now.bald = a % (2 * math.pi), turn, shelf.Now(), false
	now.n += 1
	shelf.Show(place.id)
end

local function takes(shelf: any, place: any, now: any, player: any)
	local a = Plan.at(now, shelf.Now())
	now.a, now.turn, now.at, now.bald = a % (2 * math.pi), 0, shelf.Now(), shelf.Now()
	now.caught += 1
	if now.caught == 1 then
		now.last = if shelf.Knows(player, "hat") then Plan.SHORT else Plan.THINGS
	end
	now.who["u" .. player.UserId] = true
	shelf.Show(place.id)
	if now.caught < now.last then
		return
	end
	local all = {}
	for _, one in shelf.Mount:Within(place.x, place.z, AROUND) do
		if now.who["u" .. one.UserId] then
			table.insert(all, one)
		end
	end
	shelf.Solve(place.id, all)
	for _, one in all do
		shelf.Ways.Give(one, "hat", 0)
	end
end

function Hat.Tick(shelf: any, place: any, now: any, seconds: number)
	local time, before, here = shelf.Now(), last[place.id], {}
	local list = shelf.Mount:Within(place.x, place.z, AROUND)
	local _, runs, hx, hz = Plan.at(now, time)
	local _, sees = Plan.looks(now, time)
	local loud, why, best = nil, nil, math.huge
	for _, player in list do
		local at = shelf.Mount:Where(player)
		local x, z = at.x - place.x, at.z - place.z
		local was = before[player]
		local size = shelf.Size(player)
		here[player] = {
			x = x,
			z = z,
			size = size,
			grew = if was and size > was.size then time elseif was and size == was.size then was.grew else 0,
		}
		if now.bald then
			continue
		end
		local far = math.sqrt((x - hx) ^ 2 + (z - hz) ^ 2)
		local moves = was ~= nil
			and math.sqrt((x - was.x) ^ 2 + (z - was.z) ^ 2) > Plan.MOVES * math.max(seconds, 0.05)
		if far < NEAR then
			now.who["u" .. player.UserId] = true
		end
		if not runs and far <= Plan.reach(size) and time - here[player].grew <= Plan.POUNCE then
			last[place.id] = here
			takes(shelf, place, now, player)
			return
		end
		local what = if moves and far < Plan.hears(size)
			then "heard"
			elseif sees and far < Plan.SEES and (moves or size > 0) then "seen"
			else nil
		if what and far < best then
			loud, why, best = player, what, far
		end
	end
	last[place.id] = here
	if now.bald then
		if time - now.bald >= Plan.BALD then
			run(shelf, place, now, Plan.next(now)) -- and there it has the next hat on
		end
	elseif loud and not runs then
		local at = here[loud]
		shelf.Oops(loud, place.id, why)
		run(shelf, place, now, Plan.flees(now, time, at.x, at.z))
	end
end

function Hat.Idle(shelf: any, place: any, now: any)
	last[place.id] = {}
	if now.caught > 0 then
		now.caught, now.bald, now.who = 0, false, {}
		shelf.Show(place.id)
	end
end

function Hat.Close(_shelf: any, place: any, _now: any)
	last[place.id] = nil
end

function Hat.Hint(shelf: any, place: any, now: any, player: any): any
	local _, runs, hx, hz = Plan.at(now, shelf.Now())
	local lift = Plan.looks(now, shelf.Now())
	local at = shelf.Mount:Where(player)
	if not at then
		return { x = place.x + hx, z = place.z + hz, size = 0 }
	end
	local x, z = place.x + hx - at.x, place.z + hz - at.z
	local far = math.sqrt(x * x + z * z)
	if far <= Plan.reach(1) - 0.5 and not now.bald then
		return { x = at.x, z = at.z, size = 1 }
	elseif lift > 0 or runs or now.bald or far < 1 then
		return { x = at.x, z = at.z, size = 0 }
	end
	local step = math.min(3.6, far) -- as fast as a kitten walks in one look
	return { x = at.x + x / far * step, z = at.z + z / far * step, size = 0 }
end

return Hat

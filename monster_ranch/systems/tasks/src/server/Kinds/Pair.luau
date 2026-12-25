--[[
	Two at once (kinds zip and mould), server. Nobody begins it: whoever stands in a print counts. Rules: shared/Kinds/Pair.

	open[task].now = see shared; last = the last step (who gets the first one right settles it)       Oops "flies": the pudding has slid off the tray (it hops up again)
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Bodies = require(script.Parent.Parent.Bodies)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Pair)

local Pair = {}

local late: { [string]: number } = {} -- [task] = seconds two have stood there and it was wrong

function Pair.Open(_shelf: any, place: any, seed: number): any
	late[place.id] = 0
	return { seed = seed, n = 1, a = false, b = false, lean = 0, at = false, flop = 0 }
end

local function stand(shelf: any, place: any): ({ any }, { any }, { any })
	local bodies, here = Bodies.at(shelf, place, 60)
	local spots = Plan.spots(place.kind)
	local a, b = {}, {}
	for _, body in bodies do
		local x, z = Fit.into(place, body.x + place.x, body.z + place.z)
		for n, list in { a, b } do
			local spot = spots[n]
			if (x - spot.x) ^ 2 + (z - spot.z) ^ 2 <= spot.reach ^ 2 then
				table.insert(list, body)
			end
		end
	end
	return a, b, here
end

local function sizes(bodies: { any }): { number }
	local list = {}
	for n, body in bodies do
		list[n] = body.size
	end
	return list
end

function Pair.Tick(shelf: any, place: any, now: any, seconds: number)
	local steps, id = Plan.make(now.seed, place.kind), place.id
	local a, b, near = stand(shelf, place)
	local right, both, lean, one, two = Plan.state(place.kind, steps[now.n], sizes(a), sizes(b))
	if one ~= now.a or two ~= now.b or lean ~= now.lean or right ~= (now.at ~= false) then
		now.a, now.b, now.lean = one, two, lean
		now.at = right and (now.at or shelf.Now())
		shelf.Show(id)
	end
	if right then
		late[id] = 0
		if shelf.Now() - now.at < Plan.HOLD[place.kind] then
			return
		end
		now.at = false
		Bodies.thank(shelf, a)
		Bodies.thank(shelf, b)
		if now.n == 1 then
			local short = place.kind == "mould" and near[1] and shelf.Knows(near[1], "mould")
			now.last = if short then Plan.SHORT else #steps
		end
		if now.n < now.last then
			now.n += 1
			now.a, now.b = false, false
			shelf.Show(id)
			return
		end
		shelf.Solve(id, near)
		return
	end
	late[id] = if both then late[id] + seconds else 0
	if late[id] > Plan.LATE then
		late[id] = 0
		now.flop += 1
		for _, player in near do
			if place.kind == "mould" then
				shelf.Oops(player, id, "flies")
			else
				shelf.Slip(player, id)
			end
		end
		shelf.Show(id)
	end
end

-- A friend goes into the first print, she into the second; `set` = here she gets off and leaves it standing.
function Pair.Hint(shelf: any, place: any, now: any, player: any): any
	local want, spots = Plan.make(now.seed, place.kind)[now.n], Plan.spots(place.kind)
	local ax, az = Fit.out(place, spots[1].x, spots[1].z)
	local bx, bz = Fit.out(place, spots[2].x, spots[2].z)
	if player.UserId ~= 0 then
		local lead, mine = shelf.Mount:Lead(player), {}
		for _, row in if shelf.Friends.Out then shelf.Friends:Out(player) else {} do
			mine[row.key] = true
		end
		local first = stand(shelf, place)
		for _, body in first do
			if body.key ~= lead then
				local hint = { x = bx, z = bz, size = want[2], near = 4 } :: any
				-- whoever has to shrink goes first: there are only so many lights
				local waits = body.size < want[1] and shelf.Size(player) > want[2]
				if mine[body.key] and body.size ~= want[1] and not waits then
					hint.key, hint.to = body.key, want[1]
				end
				return hint
			end
		end
	end
	return { x = ax, z = az, size = want[1], near = 4, set = true }
end

return Pair

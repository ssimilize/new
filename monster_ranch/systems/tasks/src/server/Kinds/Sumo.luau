--[[
	Pancake sumo, server: he pushes by the clock (shared/Kinds/Sumo), and whoever is in his way is judged when he passes her, by the size
	she has at that moment. No prompt: he begins when somebody steps onto the pancake. When a second player stands on it before a match
	has a point, he steps aside: they push each other (server/Duel).

	open[task].now = see shared; duel = see shared/Duel; who = { [u<id>] = true } has been on the pancake in this match
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Plan = require(Shared.Kinds.Sumo)
local Duel = require(script.Parent.Parent.Duel)

local Sumo = {}

local FORGETS = 12 -- seconds with nobody on it, and the match is over
local swept: { [string]: number } = {} -- [task] = when the push began that has ended: from then on he passes nobody
local met: { [string]: { [any]: number } } = {} -- [task][player] = when the push began that has passed her

function Sumo.Open(_shelf: any, place: any, seed: number): any
	met[place.id], swept[place.id] = {}, nil
	return {
		seed = seed,
		n = 0,
		at = 0,
		x = 0,
		z = 0,
		dx = 0,
		dz = 1,
		far = 0,
		size = 1,
		won = 0,
		lost = 0,
		fell = false,
		duel = false,
		who = {},
	}
end

local function round(now: any): number
	return now.won + now.lost + 1
end

local function on(shelf: any, place: any, now: any): { any }
	return shelf.Mount:Within(place.x, place.z, Plan.wide(round(now)) + 1)
end

local function rest(shelf: any, place: any, now: any)
	now.n, now.at, now.x, now.z, now.far, now.fell, now.size = 0, shelf.Now(), 0, 0, 0, false, 1
	shelf.Show(place.id)
end

-- He looks for the nearest one, and from now on everybody sees where he will go.
local function push(shelf: any, place: any, now: any, x: number, z: number, wait: number)
	local list = on(shelf, place, now)
	if #list == 0 then
		rest(shelf, place, now)
		return
	elseif now.won + now.lost == 0 and #Duel.On(shelf, place) > 1 then
		Duel.Begin(shelf, place, now)
		return
	end
	local dx, dz, best = 0, 1, math.huge
	for _, player in list do
		local at = shelf.Mount:Where(player)
		local ax, az = at.x - place.x - x, at.z - place.z - z
		local far = math.sqrt(ax * ax + az * az)
		if far < best then
			best = far
			if far > 1 then
				dx, dz = ax / far, az / far
			end
		end
		now.who["u" .. player.UserId] = true
	end
	local plan = Plan.make(now.seed)
	now.n += 1
	now.size = plan.sizes[(now.won * 3 + now.lost * 5 + now.n - 1) % #plan.sizes + 1]
	now.at, now.x, now.z, now.dx, now.dz, now.fell = shelf.Now() + wait, x, z, dx, dz, false
	now.far = Plan.far(plan, x, z, dx, dz, Plan.wide(round(now)))
	shelf.Show(place.id)
end

local function flies(shelf: any, place: any, now: any, player: any)
	shelf.Mount:Lend(player, { studs = Plan.SPEED * 1.4 }, 2.5)
	shelf.Oops(player, place.id, "flies")
	now.lost += 1
	if now.lost >= Plan.WIN then
		-- he bows to everybody, and it begins from the start
		now.won, now.lost = 0, 0
		rest(shelf, place, now)
	else
		local x, z = Plan.at(now, shelf.Now())
		push(shelf, place, now, x, z, Plan.GREET)
	end
end

local function tips(shelf: any, place: any, now: any)
	now.won += 1
	now.fell = shelf.Now()
	shelf.Show(place.id)
	if now.won >= Plan.WIN then
		local paid = {}
		for _, player in shelf.Mount:Within(place.x, place.z, 200) do
			if now.who["u" .. player.UserId] then
				table.insert(paid, player)
			end
		end
		shelf.Solve(place.id, paid)
	end
end

local function passes(shelf: any, place: any, now: any, time: number)
	local wind = Plan.clock(round(now))
	local gone = math.min(now.far, (time - now.at - wind) * Plan.SPEED)
	for _, player in on(shelf, place, now) do
		if met[place.id][player] == now.at or shelf.Behind(player) then
			continue
		end
		local at = shelf.Mount:Where(player)
		local ax, az = at.x - place.x - now.x, at.z - place.z - now.z
		local ahead, side = ax * now.dx + az * now.dz, math.abs(ax * now.dz - az * now.dx)
		local size = shelf.Size(player)
		local mine = Big.SIZES[size + 1].studs * 0.3
		if ahead < -mine or ahead > gone + 2 then
			continue
		end
		met[place.id][player] = now.at -- once each push
		if side > Plan.BODY[now.size + 1] + mine then
			continue
		end
		local what = Plan.meets(size, now.size)
		if what == "flies" then
			flies(shelf, place, now, player)
			return
		elseif what == "wall" then
			now.far = math.clamp(ahead - mine, 0, now.far) -- he ends here, and sees stars
			shelf.Oops(player, place.id, "wall")
			shelf.Show(place.id)
			return
		elseif what == "bump" then
			shelf.Oops(player, place.id, "bump")
			local x, z = now.x + now.dx * math.max(0, ahead - 8), now.z + now.dz * math.max(0, ahead - 8)
			push(shelf, place, now, x, z, 0.6)
			return
		else
			shelf.Oops(player, place.id, "under")
		end
	end
end

function Sumo.Tick(shelf: any, place: any, now: any)
	local time = shelf.Now()
	if now.duel then
		if not Duel.Tick(shelf, place, now) then
			now.duel = false
			rest(shelf, place, now)
		end
		return
	elseif now.n == 0 then
		if time > now.at + 2 and #on(shelf, place, now) > 0 then
			push(shelf, place, now, now.x, now.z, Plan.GREET)
		elseif time > now.at + FORGETS and next(now.who) then
			now.won, now.lost, now.who = 0, 0, {}
			shelf.Show(place.id)
		end
		return
	end
	if now.fell then
		if time > now.fell + Plan.FALL then
			push(shelf, place, now, 0, 0, 0.4)
		end
		return
	end
	local x, z, phase, share = Plan.at(now, time)
	if phase == "slide" or phase == "dizzy" and swept[place.id] ~= now.at then
		local n = now.n
		passes(shelf, place, now, time)
		if now.n ~= n or now.n == 0 then
			return
		end
		swept[place.id] = if phase == "dizzy" then now.at else nil
	end
	if phase == "dizzy" then
		for _, player in on(shelf, place, now) do
			local reach = 5 + Plan.BODY[now.size + 1] + Big.SIZES[shelf.Size(player) + 1].studs * 0.3
			if shelf.Mount:Near(player, place.x + x, place.z + z, reach) and time > now.at + 0.3 then
				tips(shelf, place, now)
				return
			end
		end
		if share >= 1 then
			push(shelf, place, now, x, z, 0)
		end
	end
end

function Sumo.Idle(shelf: any, place: any, now: any)
	if now.n > 0 or now.won > 0 or now.lost > 0 or now.duel then
		now.won, now.lost, now.who, now.duel = 0, 0, {}, false
		rest(shelf, place, now)
	end
end

function Sumo.Hint(shelf: any, place: any, now: any, player: any): any
	if now.duel and player then
		return Duel.Hint(shelf, place, now, player)
	end
	local x, z, phase = Plan.at(now, shelf.Now())
	if phase == "wind" or phase == "slide" then
		-- beside his way, on the side of the middle
		local ex, ez = now.x + now.dx * now.far, now.z + now.dz * now.far
		local s = if ex * now.dz - ez * now.dx > 0 then -1 else 1
		local off = Plan.BODY[now.size + 1] + 7
		return {
			x = place.x + ex * 0.5 + now.dz * off * s,
			z = place.z + ez * 0.5 - now.dx * off * s,
			size = 0,
		}
	elseif phase == "dizzy" then
		return { x = place.x + x, z = place.z + z, size = 1 }
	end
	return { x = place.x, z = place.z, size = 0 }
end

return Sumo

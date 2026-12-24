--[[
	The pudding, server. Nobody has to begin: whoever is on the skin is weighed, whoever is large and touches a sweet shoves it. Rules:
	shared/Kinds/Pudding.

	open[task].now = see shared; who = { [u<id>] = true } has shoved something
	Oops "dip": it broke under her
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Plan = require(Shared.Kinds.Pudding)

local Pudding = {}

local AROUND = 90
local UP = 5 -- studs: who jumps so high is not on the skin
local last: { [string]: { [any]: any } } = {} -- [task][player] = { x, z, load }: how she was a moment ago
local shoved: { [string]: { number } } = {} -- [task][n] = when

function Pudding.Open(shelf: any, place: any, seed: number): any
	last[place.id], shoved[place.id] = {}, {}
	local plan, sweets = Plan.make(seed), {}
	for n, row in plan.sweets do
		sweets[n] = {
			x = row.x,
			z = row.z,
			kind = row.kind,
			vx = 0,
			vz = 0,
			since = shelf.Now(),
			dips = 0,
			out = false,
		}
	end
	return { seed = seed, sweets = sweets, holes = plan.holes, broke = #plan.holes, who = {} }
end

-- What she touches on her way from there to here, if she is large: it rolls off, away from her and the way she goes.
local function shoves(
	place: any,
	now: any,
	player: any,
	size: number,
	was: any,
	x: number,
	z: number,
	time: number
): boolean
	local mx, mz = x - was.x, z - was.z
	local long = math.sqrt(mx * mx + mz * mz)
	local reach = Plan.BALL + Big.SIZES[size + 1].studs * 0.3
	for n, sweet in now.sweets do
		if sweet.out or time < sweet.since or time - (shoved[place.id][n] or 0) < Plan.AGAIN then
			continue
		end
		local bx, bz = Plan.at(sweet, time)
		local share = if long > 0.1
			then math.clamp(((bx - was.x) * mx + (bz - was.z) * mz) / (long * long), 0, 1)
			else 1
		local px, pz = was.x + mx * share, was.z + mz * share
		if (bx - px) ^ 2 + (bz - pz) ^ 2 > reach * reach then
			continue
		end
		local dx, dz = bx - was.x, bz - was.z
		local far = math.max(0.1, math.sqrt(dx * dx + dz * dz))
		dx, dz = dx / far, dz / far
		if long > 1 then
			dx, dz = dx + mx / long, dz + mz / long
		end
		local whole = math.sqrt(dx * dx + dz * dz)
		if whole < 0.1 then
			dx, dz, whole = mx, mz, long
		end
		local speed = Plan.shove(sweet.kind, size)
		sweet.x, sweet.z, sweet.vx, sweet.vz = bx, bz, dx / whole * speed, dz / whole * speed
		sweet.since, shoved[place.id][n] = time, time
		now.who["u" .. player.UserId] = true
		return true
	end
	return false
end

local function breaks(shelf: any, place: any, now: any, player: any, x: number, z: number)
	now.broke += 1
	table.insert(now.holes, { x = x, z = z, id = now.broke })
	if #now.holes > Plan.HOLES then
		table.remove(now.holes, 1)
	end
	shelf.Mount:Lend(player, { studs = 90 }, 2.5)
	shelf.Oops(player, place.id, "dip")
end

local function rolls(now: any, time: number): boolean
	local news = false
	for n, sweet in now.sweets do
		if sweet.out or time < sweet.since then
			continue
		end
		local x, z = Plan.at(sweet, time)
		if x * x + z * z >= Plan.WIDE * Plan.WIDE then
			sweet.out, news = time, true
			continue
		end
		for _, hole in now.holes do
			if (hole.x - x) ^ 2 + (hole.z - z) ^ 2 < Plan.HOLE * Plan.HOLE then
				sweet.x, sweet.z = Plan.free(now.holes, n)
				sweet.vx, sweet.vz, sweet.since = 0, 0, time + Plan.SINKS
				sweet.dips += 1
				news = true
				break
			end
		end
	end
	return news
end

function Pudding.Tick(shelf: any, place: any, now: any, seconds: number)
	local time, before, here = shelf.Now(), last[place.id], {}
	local news = false
	for _, player in shelf.Mount:Within(place.x, place.z, Plan.RIM + 12) do
		local at, size = shelf.Mount:Where(player), shelf.Size(player)
		local x, z = at.x - place.x, at.z - place.z
		local was = before[player] or { x = x, z = z, load = 0 }
		local on = x * x + z * z < Plan.WIDE * Plan.WIDE and at.y - shelf.Height(at.x, at.z) < UP
		local load = Plan.cracks(was.load, if on then size else 0, seconds)
		if size > 0 and shoves(place, now, player, size, was, x, z, time) then
			news = true
			load += if on then Plan.STAMP[size] else 0
		end
		if load >= 1 then
			breaks(shelf, place, now, player, x, z)
			load, news = 0, true
		end
		here[player] = { x = x, z = z, load = load }
	end
	last[place.id] = here
	news = rolls(now, time) or news
	if news then
		shelf.Show(place.id)
	end
	for _, sweet in now.sweets do
		if not sweet.out then
			return
		end
	end
	local all = {}
	for _, player in shelf.Mount:Within(place.x, place.z, AROUND) do
		if now.who["u" .. player.UserId] then
			table.insert(all, player)
		end
	end
	shelf.Solve(place.id, all)
end

function Pudding.Idle(shelf: any, place: any, now: any)
	last[place.id] = {}
	if next(now.who) or now.broke > #Plan.make(now.seed).holes then
		shelf.Again(place.id)
	end
end

function Pudding.Close(_shelf: any, place: any, _now: any)
	last[place.id], shoved[place.id] = nil, nil
end

function Pudding.Hint(shelf: any, place: any, now: any, player: any): any
	local at, time = shelf.Mount:Where(player), shelf.Now()
	if not at then
		return { x = place.x, z = place.z, size = 0 }
	end
	local x, z = at.x - place.x, at.z - place.z
	local mine = last[place.id][player]
	local best, least = nil, math.huge
	for _, sweet in now.sweets do
		if not sweet.out and time >= sweet.since then
			local sx, sz, speed = Plan.at(sweet, time)
			local dx, dz, blocked = Plan.lane({ x = sx, z = sz }, now.holes)
			local need = Plan.BALL + 1.5
			local tx, tz = sx - dx * need, sz - dz * need
			local far = math.sqrt((tx - x) ^ 2 + (tz - z) ^ 2) + (if blocked then 100 else 0) + speed
			if far < least then
				best, least = { x = tx, z = tz, speed = speed, sx = sx, sz = sz }, far
			end
		end
	end
	local load = if mine then mine.load else 0
	if not best or load > 0.6 or best.speed > 6 then
		return { x = at.x, z = at.z, size = 0 }
	end
	local far = math.sqrt((best.x - x) ^ 2 + (best.z - z) ^ 2)
	if far < 0.7 then
		return { x = at.x, z = at.z, size = if load < 0.2 then 1 else 0 }
	end
	-- not through the sweet itself: round it
	local tx, tz = best.x, best.z
	local ux, uz, wx, wz = x - best.sx, z - best.sz, best.x - best.sx, best.z - best.sz
	local from, there = math.atan2(ux, uz), math.atan2(wx, wz)
	local turn = (there - from + math.pi) % (2 * math.pi) - math.pi
	if math.abs(turn) > 0.5 and ux * ux + uz * uz < 144 then
		local a = from + math.clamp(turn, -0.6, 0.6)
		tx, tz = best.sx + math.sin(a) * 7.5, best.sz + math.cos(a) * 7.5
	end
	local dx, dz = tx - x, tz - z
	local long = math.max(0.1, math.sqrt(dx * dx + dz * dz))
	local step = math.min(4, long)
	return { x = at.x + dx / long * step, z = at.z + dz / long * step, size = 0, near = 0.4 }
end

return Pudding

--[[
	Hitch, server: counts how long she has only ridden; then somebody waits by her way, rides along with a wish, and gets off where there is
	something to do. Nobody else sees him. Rules: shared/Hitch.

		Hitch.Of(player) -> nil | what session Tasks.hitch shows
		Save  hitch = { day, n }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Plan = require(ReplicatedStorage.Systems.Tasks.Hitch)
local Rules = require(ReplicatedStorage.Systems.Tasks.Rules)

local EVERY = 0.5
local WET = 0.6 -- studs of water in which nobody stands and waits

local Server = {}

local ctx: any
local shelf: any
local rides: { [any]: any } = {} -- [player] = { x, z, rode, still, after, at, had }

function Server.Of(player: any): any
	local session = ctx:Session(player)
	return session and session.hitch or nil
end

local function show(player: any, hitch: any)
	ctx:Session(player).hitch = hitch
	ctx:DirtySession(player, "hitch")
end

-- Up to a house: nobody gives all her lights for a view.
local function most(player: any, size: number): number
	local id = string.match(shelf.Mount:Lead(player) or "", "^m_%-?%d+_(.+)$")
	local holds = if id and shelf.Friends.Holds then shelf.Friends:Holds(player, id) else 3
	local can = size
	while can < math.min(2, holds) and Big.cost(can + 1) - Big.cost(size) <= shelf.Big:Free(player) do
		can += 1
	end
	return can
end

local function dry(x: number, z: number): boolean
	return shelf.Land:Water(x, z) - shelf.Height(x, z) < WET
end

local function start(player: any, ride: any, at: any, dx: number, dz: number)
	local seed = math.floor(ctx:Exact()) % 100000 + player.UserId % 97
	for _, side in if seed % 2 == 0 then { 1, -1 } else { -1, 1 } do
		local x, z = Plan.spot(at.x, at.z, dx, dz, side)
		local land = Lands.at(x, z)
		if land and dry(x, z) then
			ride.at = ctx:Exact()
			show(player, { seed = seed, land = land, x = x, z = z, act = "waits", wish = 0 })
			return
		end
	end
end

-- Where there is something to do that is awake for her, the nearest; nil: nothing far and wide.
local function next_(player: any, at: any): any
	local best, near = nil, Plan.SEE
	for _, row in ctx:GetSystem("Tasks"):Open(Lands.at(at.x, at.z) or "", player) do
		local far = math.sqrt((row.x - at.x) ^ 2 + (row.z - at.z) ^ 2)
		if not row.till and far < near then
			best, near = { x = row.x, z = row.z }, far
		end
	end
	return best
end

local function pay(player: any, hitch: any)
	local day, mine = Rules.day(shelf.Now()), ctx:Section(player).hitch
	if mine.day ~= day then
		mine.day, mine.n = day, 0
	end
	if mine.n < Plan.TIMES then
		mine.n += 1
		ctx:Dirty(player, "hitch")
		ctx:GetSystem("Bag"):Add(player, "star", "all", Plan.STARS, "hitch")
		shelf.Treat(player, hitch.land, hitch.seed, "hitch")
	end
end

local function off(player: any, ride: any, at: any)
	local hitch = Server.Of(player)
	hitch.act, hitch.x, hitch.z, hitch.to = "off", at.x, at.z, next_(player, at)
	ride.at, ride.after, ride.rode = ctx:Exact(), ctx:Exact() + Plan.AGAIN, 0
	show(player, hitch)
	if hitch.glad then
		pay(player, hitch)
	end
end

local function look(player: any)
	local at, hitch, now = shelf.Mount:Where(player), Server.Of(player), ctx:Exact()
	if not at or hitch == nil and not ctx:Session(player) then
		return
	end
	local ride = rides[player]
	if not ride then
		ride = { x = at.x, z = at.z, rode = 0, still = 0, after = 0, at = 0, had = 0 }
		rides[player] = ride
	end
	local dx, dz = at.x - ride.x, at.z - ride.z
	local far = math.sqrt(dx * dx + dz * dz)
	ride.x, ride.z = at.x, at.z
	local busy = shelf.Mine(player) or shelf.Mount:Busy(player) or far > 200 * EVERY -- she has been set down elsewhere
	local rides_ = not busy and far > Plan.SLOW * EVERY
	ride.still = if rides_ then 0 else ride.still + EVERY
	if busy or ride.still > Plan.HOP * 8 then
		ride.rode = 0
	elseif rides_ then
		ride.rode += EVERY
	end

	if not hitch then
		-- in a mouse hole or a Hollow nobody waits by the way
		if
			rides_
			and ride.rode >= Plan.WAIT
			and now >= ride.after
			and at.y > shelf.Height(at.x, at.z) - 8
		then
			start(player, ride, at, dx / far, dz / far)
		end
	elseif hitch.act == "waits" then
		local to = math.sqrt((hitch.x - at.x) ^ 2 + (hitch.z - at.z) ^ 2)
		if not busy and to < Plan.reach(shelf.Size(player)) then
			local size = shelf.Size(player)
			hitch.act, hitch.wish = "rides", Plan.wish(hitch.seed, size, most(player, size))
			ride.at, ride.had = now, 0
			show(player, hitch)
		elseif to > Plan.LOST then
			ride.after, ride.rode = now + Plan.WAIT, 0
			show(player, false)
		end
	elseif hitch.act == "rides" then
		if shelf.Size(player) == hitch.wish then
			ride.had += EVERY
			if not hitch.glad and ride.had >= 1 then
				hitch.glad = true
				show(player, hitch)
			end
		end
		if busy or ride.still > Plan.STILL or ride.had >= Plan.GLAD or now - ride.at > Plan.LONG then
			off(player, ride, at)
		end
	elseif now - ride.at > Plan.OFF then
		show(player, false)
	end
end

function Server.Gone(player: any)
	rides[player] = nil
end

function Server.Init(context: any, itsShelf: any)
	ctx, shelf = context, itsShelf
	table.clear(rides)
	ctx:Every(EVERY, function()
		for _, player in ctx:Players() do
			look(player)
		end
	end)
end

return Server

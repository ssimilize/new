--[[
	Tail, server: fishing without a rod. Whoever stands still at his rim has her tail in the water; something pulls after a few seconds, and a hop
	gets it out. What it is depends on how large she is (shared/Catch). A whale pulls all of them along for a minute.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Shared = ReplicatedStorage.Systems.Raft
local Body = require(Shared.Body)
local Catch = require(Shared.Catch)
local Config = require(Shared.Config)
local Swim = require(Shared.Swim)

local Tail = {}

local shelf: any
local rng: any
local whaled = -math.huge
local count = 0

local function name(player: any): string
	return "u" .. player.UserId
end

local function drop(who: string)
	local lines = shelf.ctx:Global().lines
	if lines[who] then
		lines[who] = nil
		shelf.ctx:DirtyGlobal("lines", who)
	end
end

local function sits(player: any): boolean
	local x, z = shelf.On(player)
	if not x then
		return false
	end
	local wide = ({ 0, 1, 4, 12 })[shelf.Size(player) + 1]
	return Body.out(x, z) > -(Config.RIM + wide) and Swim.dry(shelf.ctx:Exact()) < 0.3
end

-- The next one, after what one has just got or missed.
local function throws(player: any, now: number, wait: number?)
	local lines = shelf.ctx:Global().lines
	local was = lines[name(player)]
	local size = shelf.Size(player)
	lines[name(player)] = {
		at = was and was.at or now,
		bites = now + (wait or rng:Float(Config.BITES[1], Config.BITES[2])),
		size = size,
		n = (was and was.n or 0) + 1,
	}
	shelf.ctx:DirtyGlobal("lines", name(player))
end

local function line(player: any, args: any): any
	if not args.on then
		drop(name(player))
	elseif sits(player) and not shelf.ctx:Global().lines[name(player)] then
		throws(player, shelf.ctx:Exact())
	end
	return {}
end

local function keep(id: string, player: any)
	local global = shelf.ctx:Global()
	count += 1
	table.insert(global.shelf, { id = id, user = player.UserId, n = count })
	if #global.shelf > Config.KEEPS_CATCH then
		table.remove(global.shelf, 1)
	end
	shelf.ctx:DirtyGlobal("shelf")
end

local function pull(player: any): any
	local ctx = shelf.ctx
	local now, mine = ctx:Exact(), ctx:Global().lines[name(player)]
	if not mine then
		return { got = false }
	end
	local how = Catch.pulls(mine, now, Config.LATE)
	if how ~= "now" or not sits(player) then
		throws(player, now)
		return { got = false }
	end
	local whale = ctx:Global().whale
	local size = math.min(mine.size, shelf.Size(player)) -- the bait that hung there, not what she is since a moment
	local id =
		Catch.of(size, rng:Float(0, 1), now - whaled > Config.WHALES and not (whale and whale.till > now))
	if id == "whale" then
		whaled = now
		ctx:Global().whale = { at = now, till = now + Config.HAULS, user = player.UserId }
		ctx:DirtyGlobal("whale")
		for _, one in shelf.ctx:Players() do
			if shelf.On(one) then
				shelf.Pay(one, "whale", "whale")
			end
		end
	else
		keep(id, player)
		shelf.Pay(player, "catch", "catch")
	end
	throws(player, now)
	shelf.Tell({ what = "catch", user = player.UserId, id = id })
	ctx.Bus:Publish("Caught", player, { id = id, size = size })
	return { got = id }
end

function Tail.Look(now: number)
	local ctx = shelf.ctx
	local global = ctx:Global()
	for who, one in table.clone(global.lines) do
		local player = ctx:PlayerByUserId(tonumber(string.sub(who, 2)) or 0)
		if not player or not sits(player) then
			drop(who)
		elseif now > one.bites + Config.PULLS + Config.LATE or one.size ~= shelf.Size(player) then
			throws(player, now) -- it got away, or the bait is another one now: the next is on its way
		end
	end
	if global.whale and global.whale.till <= now then
		global.whale = false
		ctx:DirtyGlobal("whale")
	end
	local day = now // Lands.DAY
	if day ~= shelf.day then
		shelf.day = day
		if #global.shelf > 0 then
			global.shelf = {}
			ctx:DirtyGlobal("shelf")
		end
	end
end

function Tail.Forget(player: any)
	drop(name(player))
end

function Tail.Init(given: any)
	shelf = given
	whaled, count = -math.huge, 0
	local ctx = shelf.ctx
	rng = Rng.new(Rng.seed("raft.tail", ctx:Now()))
	local global = ctx:Global()
	global.lines, global.shelf, global.whale = {}, {}, false
	shelf.day = ctx:Now() // Lands.DAY
	ctx.Net:Handle("Line", line)
	ctx.Net:Handle("Pull", pull)
end

return Tail

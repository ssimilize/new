--[[
	Hold, server: after the fight it sits in your hands. How it wants to be held is played on her screen (shared/Touch); here are
	the hearts, the lights that go back, and who comes along. Four who won together hold it each for himself.

	Session   now = false | { key = false | key, line, stuff, coat, size, game, at, lights, done, first, hearts, need, seed }
	                 lights = how many of its lights fly around her now      first = this one still gives hearts today
	                 done = the touch game is over                          hearts, need = what its family thinks of her
	Hears     Ring.Over

	API
	  Hold:Offer(player, row) -> boolean
	      row = { key?, line, stuff, coat?, size, way, hearts?, lights?, first? }
	      hearts = true: full trust for the other 29 ways; it comes along whatever happens, even if she leaves in the middle
	  Hold:Now(player) -> now | nil
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Hold.Config)
local TRUST = require(ReplicatedStorage.Systems.Friends.Config).HEARTS

local Hold = {
	Name = "Hold",
	Dependencies = { "Big", "Friends", "Mount", "Bag" },
	OptionalDependencies = { "Wild", "Ring" },
}

local ctx: any
local Big: any, Friends: any, Mount: any, Bag: any
local hands: { [any]: any } = {} -- [player] = { row, now }
local shared: { [string]: any } = {} -- [key] = { n = how many hold it, home = somebody took it home }

local function Wild(): any
	return ctx:GetSystem("Wild")
end

function Hold:Now(player: any): any
	local mine = hands[player]
	return mine and mine.now or nil
end

function Hold:Offer(player: any, row: any): boolean
	if hands[player] or not Lines.ById[row.line] or not Mount:Take(player, "hold") then
		return false
	end
	local key = row.key
	if key and Wild() then
		local one = shared[key]
		if one then
			one.n += 1
		elseif Wild():Hold(key, "hold") then
			shared[key] = { n = 1, home = false }
		else
			key = nil
		end
	end
	local hearts = Friends:Trust(player, row.line, 0)
	local now = {
		key = row.key or false,
		line = row.line,
		stuff = row.stuff,
		coat = row.coat or false,
		size = row.size,
		game = Config.game(row.line),
		at = ctx:Exact(),
		lights = row.lights or 0,
		done = false,
		first = row.first ~= false,
		hearts = hearts,
		need = TRUST[Lines.ById[row.line].rarity],
		seed = ctx.Rng:Int(1, 1e6),
	}
	local mine = { row = row, now = now, stands = key }
	hands[player] = mine
	ctx:Session(player).now = now
	ctx:DirtySession(player, "now")
	ctx:After(Config.MOST, function()
		if hands[player] == mine then
			Hold._over(player, false)
		end
	end)
	return true
end

-- It hops down, or it comes along.
function Hold._over(player: any, back: boolean): string | false
	local mine = hands[player]
	local row, now = mine.row, mine.now
	hands[player] = nil
	local joined = nil
	local trusts = now.done and now.hearts >= now.need and (back or now.lights == 0)
	if row.hearts or trusts then
		Friends:Trust(player, row.line, now.need)
		joined = Friends:Join(player, {
			line = row.line,
			stuff = row.stuff,
			coat = row.coat or nil,
			way = row.way or "giveBack",
			start = row.size,
		})
		if joined then
			for _, id in Friends:Team(player) do
				if id ~= joined then
					Friends:Remember(player, "friend", id)
				end
			end
		end
	end
	local key = mine.stands
	if key then
		local one = shared[key]
		one.n -= 1
		one.home = one.home or joined ~= nil
		if one.n == 0 then
			shared[key] = nil
			if one.home then
				Wild():Remove(key, "friend")
			else
				Wild():Free(key)
			end
		end
	end
	ctx:Session(player).now = false
	ctx:DirtySession(player, "now")
	Mount:Give(player, "hold")
	return joined or false
end

local function trust(player: any, now: any, n: number)
	if now.first then
		now.hearts = Friends:Trust(player, now.line, n)
	end
end

local function answer(player: any, now: any, over: boolean, back: boolean): any
	local joined: string | false = false
	if over then
		joined = Hold._over(player, back)
	else
		ctx:DirtySession(player, "now")
	end
	return { hearts = now.hearts, need = now.need, over = over, joined = joined }
end

-- Nothing is left to decide: no lights to give back, and nothing in the basket that would please it.
local function idle(player: any, now: any): boolean
	if now.lights > 0 then
		return false
	end
	return now.hearts >= now.need
		or not now.first
		or now.fed
		or Bag:Count(player, "treat", Config.favourite(now.line)) == 0
end

function Hold.Init(context)
	ctx = context
	Big, Friends = ctx:GetSystem("Big"), ctx:GetSystem("Friends")
	Mount, Bag = ctx:GetSystem("Mount"), ctx:GetSystem("Bag")

	local function mine(player: any): any
		local one = hands[player]
		return if one then one.now else ctx:Fail("Your hands are empty.")
	end

	ctx.Net:Handle("Done", function(player, args)
		local now = mine(player)
		if now.done or ctx:Exact() - now.at < Config.LEAST then
			ctx:Fail("It has only just sat down.")
		end
		now.done = true
		if args.share > 0 then -- it is certain, however it was held; only never touching it is nothing
			trust(player, now, 1)
		end
		ctx.Bus:Publish(
			"Held",
			player,
			{ key = now.key, line = now.line, right = args.share >= Config.RIGHT }
		)
		return answer(player, now, hands[player].row.hearts and now.lights == 0 or idle(player, now), false)
	end)

	ctx.Net:Handle("Give", function(player, args)
		local now = mine(player)
		if args.back then
			if not now.done or now.lights == 0 then
				ctx:Fail("There is nothing to give back yet.")
			end
			local n = if now.key then Big:GiveBack(player, now.key) else 0
			trust(player, now, 1)
			ctx.Bus:Publish("Given", player, { key = now.key, lights = n })
		end
		return answer(player, now, true, args.back)
	end)

	ctx.Net:Handle("Treat", function(player, args)
		local id = args.id
		if id then
			local friend = Friends:Get(player, id)
			if not friend or not Bag:Take(player, "treat", args.food, 1, "snack") then
				ctx:Fail("Your basket has none of these.")
			end
			local love = Config.favourite(friend.line) == args.food
			if love then
				Friends:Remember(player, "snack", id)
			end
			return { love = love }
		end
		local now = mine(player)
		local love = Config.favourite(now.line) == args.food
		if not now.done or now.fed or not love then
			ctx:Fail("It shakes its head.") -- and she keeps it
		elseif not Bag:Take(player, "treat", args.food, 1, "treat") then
			ctx:Fail("Your basket has none of these.")
		end
		now.fed = true
		trust(player, now, 1)
		local said = answer(player, now, idle(player, now), false)
		said.love = true
		return said
	end)

	ctx.Bus:Subscribe("Ring.Over", function(player, what)
		if what.won and what.kind == "wild" then
			local foe = what.foe
			Hold:Offer(player, {
				key = foe.key or nil,
				line = foe.line,
				stuff = foe.stuff,
				coat = foe.coat or nil,
				size = foe.size,
				way = "giveBack",
				lights = what.lights,
				first = what.first,
			})
		end
	end)
end

function Hold.PlayerRemoving(player)
	if hands[player] then
		Hold._over(player, false)
	end
end

return Hold

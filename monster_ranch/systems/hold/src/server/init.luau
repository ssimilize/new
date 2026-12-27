--[[
	Hold, server: after the fight it sits in your hands. How it wants to be held is played on her screen (shared/Touch); here are
	the hearts, the lights that go back, and who comes along. Four who won together hold it each for himself.

	Session   now = false | { key = false | key, line, stuff, coat, size, game, at, lights, done, first, hearts, need, seed }
	                 lights = how many of its lights fly around her now      first = this one still gives hearts today
	                 done = the touch game is over                          hearts, need = what its family thinks of her
	                 left = so many hearts this meeting can still give      pleased = its second heart is given (a loved pop, or its
	                 Big given back: one of the two)     gift = it will drop one of its favourite treats as it leaves
	                 spare = a second reason still brings that treat today
	                 eager = every pop of it was the one it loves: it
	                 jumps into her hands by itself, half content already   own = the first friend of all
	                 sure = she has won it: it is only stroked, its lights hop back by themselves, and it stays. So it is
	                 with every one whose last missing heart this meeting gives; only the rare ones ask for more meetings
	Save      beaten = { day, [line] = n }: real defeats of today       comfort = the week in which she was comforted last
	          treated = the real day of the last treat for a second reason (NUMBERS.md 22.35)
	Hears     Ring.Over: won = she holds it; the third real defeat by one family on one day = it brings her a heart
	          (NUMBERS.md 17.7), once a week, and never the last one: losing is no way to a friend

	API
	  Hold:Offer(player, row) -> boolean
	      row = { key?, line, stuff, coat?, size, way, hearts?, lights?, first?, loves?, eager?, own? }
	      loves = pops in the body it loves (Ring.Over): the first is a heart, a second one a treat
	      hearts = true: full trust for the other 29 ways; it comes along whatever happens, even if she leaves in the middle
	  Hold:Now(player) -> now | nil
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Hold.Config)
local TRUST = require(ReplicatedStorage.Systems.Friends.Config).HEARTS

local Hold = {
	Name = "Hold",
	Dependencies = { "Big", "Friends", "Mount", "Bag" },
	OptionalDependencies = { "Clouds", "Land", "Ring", "Wild" },
	Profile = {
		Version = 1,
		Default = function()
			return { beaten = { day = 0 }, comfort = 0 }
		end,
	},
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

-- What one meeting is worth (D165): a heart for the holding, one more for a loved pop OR its Big given back, one for its favourite
-- treat. Who has read it well may keep the Big and loses nothing; who does both, or has read it well twice, is given a treat, once a
-- real day.
local function trust(player: any, now: any, n: number)
	local more = math.min(n, now.left)
	if now.first and more > 0 then
		now.left -= more
		now.hearts = Friends:Trust(player, now.line, more)
	end
end

local function please(player: any, now: any)
	if now.pleased then
		now.gift = now.first and now.spare
	else
		now.pleased = true
		trust(player, now, 1)
	end
end

function Hold:Offer(player: any, row: any): boolean
	if hands[player] or not Lines.ById[row.line] then
		return false
	elseif Friends:Full(player) then
		ctx:Notify(player, "Your ranch is full of friends.")
		return false
	elseif not Mount:Take(player, "hold") then
		return false
	end
	local key = if Wild() then row.key else nil
	if key then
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
	local need, first = TRUST[Lines.ById[row.line].rarity], row.first ~= false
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
		first = first,
		hearts = hearts,
		need = need,
		left = Config.HEARTS,
		eager = row.eager == true,
		own = row.own == true,
		sure = false,
		pleased = false,
		gift = false,
		spare = ctx:Section(player).treated ~= Calendar.day(ctx:Now()),
		seed = ctx.Rng:Int(1, 1e6),
	}
	for _ = 1, math.min(row.loves or 0, 2) do
		please(player, now)
	end
	-- Whoever has won it has it: nothing she does in the hands, and nothing she lets be, can lose it again.
	now.sure = now.own
		or row.hearts == true
		or now.hearts + (if first then math.min(now.left, 1) else 0) >= need
	if now.sure and not row.hearts then
		row = table.clone(row)
		row.hearts = true
	end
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
	if now.gift and now.done then
		ctx:Section(player).treated = Calendar.day(ctx:Now())
		Bag:Add(player, "treat", Config.favourite(now.line), 1, "hold")
	end
	local joined = nil
	local trusts = now.done and now.hearts >= now.need and (back or now.lights == 0)
	if row.hearts or trusts then
		now.hearts = Friends:Trust(player, row.line, now.need)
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

-- Its Big goes back into it.
local function give(player: any, now: any)
	local n = if now.key then Big:GiveBack(player, now.key) else 0
	ctx.Bus:Publish("Given", player, { key = now.key, lights = n })
end

local function answer(player: any, now: any, over: boolean, back: boolean): any
	local joined: string | false = false
	if not over and now.done and now.hearts >= now.need then -- its last heart: there is nothing left to choose
		if now.lights > 0 then
			give(player, now)
		end
		over, back = true, true
	end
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
		or now.left == 0
		or Bag:Count(player, "treat", Config.favourite(now.line)) == 0
end

local function comfort(player: any, foe: any)
	local save = ctx:Section(player)
	local day = Calendar.day(ctx:Now())
	if save.beaten.day ~= day then
		save.beaten = { day = day }
	end
	local n = (save.beaten[foe.line] or 0) + 1
	save.beaten[foe.line] = n
	local week = Calendar.week(ctx:Now())
	if n < Config.COMFORT or save.comfort == week then
		return
	end
	local need = TRUST[Lines.ById[foe.line].rarity]
	if Friends:Trust(player, foe.line, 0) + 1 >= need then
		return
	end
	save.comfort = week
	local hearts = Friends:Trust(player, foe.line, 1)
	ctx.Net:Fire(player, "Comfort", { key = foe.key or false, line = foe.line, hearts = hearts, need = need })
end

-- Is this its favourite? Under a sky of candy every treat is (NUMBERS.md 21.2). look: she has not given it yet.
local function likes(player: any, line: string, food: string, look: boolean?): boolean
	if Config.favourite(line) == food then
		return true
	end
	local Land, at = ctx:GetSystem("Land"), Mount:Where(player)
	if not Land or not at or Land:WeatherAt(at.x, at.z) ~= "candy" then
		return false
	end
	local Clouds = ctx:GetSystem("Clouds")
	if Clouds and not look then
		Clouds:Use(player, "candy")
	end
	return true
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
		if now.sure then
			if now.lights > 0 then
				give(player, now)
			end
			return answer(player, now, true, true)
		end
		return answer(player, now, idle(player, now), false)
	end)

	ctx.Net:Handle("Give", function(player, args)
		local now = mine(player)
		if args.back then
			if not now.done or now.lights == 0 then
				ctx:Fail("There is nothing to give back yet.")
			end
			please(player, now)
			give(player, now)
		elseif now.sure then -- she has seen it often enough: it is hers all the same, and has its lights back
			if now.lights > 0 then
				give(player, now)
			end
		elseif not now.done and now.first then
			Bag:Add(player, "star", "all", Config.EARLY, "hold") -- she has let it go early: no hard feelings (HANDS.md 4)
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
			local love = likes(player, friend.line, args.food)
			if love then
				Friends:Remember(player, "snack", id)
			end
			return { love = love }
		end
		local now = mine(player)
		if not now.done or now.fed or not likes(player, now.line, args.food, true) then
			ctx:Fail("It shakes its head.") -- and she keeps it
		elseif not Bag:Take(player, "treat", args.food, 1, "treat") then
			ctx:Fail("Your basket has none of these.")
		end
		now.fed = true
		likes(player, now.line, args.food)
		trust(player, now, 1)

		local said = answer(player, now, idle(player, now), false)
		said.love = true
		return said
	end)

	ctx.Bus:Subscribe("Ring.Over", function(player, what)
		if what.kind ~= "wild" then
			return
		elseif not what.won then
			if what.real and not what.draw then
				comfort(player, what.foe)
			end
		elseif what.helped ~= false then -- whoever has only watched has nothing to hold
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
				loves = what.hearts,
				eager = what.loved,
				own = what.own,
				hearts = what.own,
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

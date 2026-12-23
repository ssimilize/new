--[[
	Season, server: who has walked how far on which road, and what was taken.
	Save      { now = id, walks = { [id] = { points, more, took = { free1 = true, more1 = true } } } }
	Session   { open = { id } }: the seasons that have begun
	Actions   Take, Walk     Events    Reached, Opened     Topic     Reached
	A step comes with each flight that lands, and with each wish. A finished road hands its steps to the next one.
]]

local replicated = game:GetService("ReplicatedStorage")
local Rules = require(replicated.Systems.Season.Rules)
local Seasons = require(replicated.Content.Seasons)

local LOOK = 60 -- seconds between two looks at the calendar

local Server = {
	Name = "Season",
	Dependencies = { "Toys", "Decor" },
	OptionalDependencies = { "Flight", "Ranch" },
	Profile = {
		Version = 1,
		Default = function()
			return { now = Seasons.List[1].id, walks = {} }
		end,
	},
}

local ctx, Toys, Decor

local function walk(player, id: string): Rules.Walk
	local walks = ctx:Section(player).walks
	if not walks[id] then
		walks[id] = Rules.new()
		ctx:Dirty(player, "walks", id)
	end
	return walks[id]
end

-- Steps for something she did. Used by the topics below; other systems may give some too.
function Server:Step(player, count: number?)
	local save = ctx:Section(player)
	if not save then
		return
	end
	for _ = 1, math.clamp(math.floor(count or 1), 0, 100) do
		local id = Rules.next(save.walks, Rules.open(ctx:Now()), save.now)
		if not id then
			return
		end
		if id ~= save.now then
			save.now = id
			ctx:Dirty(player, "now")
		end
		local mine, season = walk(player, id), Seasons.ById[id]
		local before = Rules.stop(season, mine.points)
		mine.points += 1
		ctx:Dirty(player, "walks", id, "points")
		local after = Rules.stop(season, mine.points)
		if after > before then
			ctx.Net:Fire(player, "Reached", { season = id, stop = after })
			ctx.Bus:Publish("Reached", player, { season = id, stop = after })
		end
	end
end

-- The second side of a road, for ever. Everything already passed can be taken at once.
function Server:Unlock(player, id: string, _why: string?): boolean
	if not ctx:Section(player) or not Seasons.ById[id] then
		return false
	end
	local mine = walk(player, id)
	if not mine.more then
		mine.more = true
		ctx:Dirty(player, "walks", id, "more")
		ctx.Net:Fire(player, "Opened", { season = id })
	end
	return true
end

function Server:Begun(id: string): boolean
	return Seasons.ById[id] ~= nil and ctx:Now() >= Seasons.ById[id].startsAt
end

function Server:Opened(player, id: string): boolean
	local save = ctx:Section(player)
	local mine = save and save.walks[id]
	return mine ~= nil and mine.more
end

local function begun(id: string)
	if not Server:Begun(id) then
		ctx:Fail("This season has not begun yet.")
	end
end

local function take(player, args)
	local season = Seasons.ById[args.season]
	local stop = season.stops[args.stop]
	if not stop then
		ctx:Fail("The road ends before that.")
	end
	begun(args.season)
	local mine = walk(player, args.season)
	local id, key = stop[args.side], Rules.key(args.side, args.stop)
	if mine.took[key] then
		return { id = id } -- taken already, the answer got lost
	end
	if args.side == "more" and not mine.more then
		ctx:Fail("That is on the second side of the road.")
	end
	if mine.points < stop.at then
		ctx:Fail("A few more flights and wishes.")
	end
	mine.took[key] = true
	ctx:Dirty(player, "walks", args.season, "took", key)
	if not Toys:Give(player, id, "season") then
		Decor:Give(player, id, 1, "season")
	end
	return { id = id }
end

local function choose(player, args)
	begun(args.season)
	local save = ctx:Section(player)
	save.now = args.season
	ctx:Dirty(player, "now")
	return { season = args.season }
end

local function calendar(player)
	local session = ctx:Session(player)
	local open = Rules.open(ctx:Now())
	if not session.open or #session.open ~= #open then
		session.open = open
		ctx:DirtySession(player, "open")
	end
end

function Server.Init(context)
	ctx = context
	Toys, Decor = ctx:GetSystem("Toys"), ctx:GetSystem("Decor")
	ctx.Net:Handle("Take", take)
	ctx.Net:Handle("Walk", choose)
	ctx.Bus:Subscribe("Flight.Landed", function(player, result)
		if not result.left then
			Server:Step(player, 1)
		end
	end)
	ctx.Bus:Subscribe("Ranch.WishGranted", function(player)
		Server:Step(player, 1)
	end)
	ctx:Every(LOOK, function()
		for _, player in ctx:Players() do
			calendar(player)
		end
	end)
end

function Server.PlayerAdded(player)
	local save = ctx:Section(player)
	if not Seasons.ById[save.now] then
		save.now = Seasons.List[1].id
	end
	calendar(player)
end

return Server

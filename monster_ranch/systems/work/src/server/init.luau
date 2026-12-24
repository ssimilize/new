--[[
	Work, server: a monster does what it was shown, also while you are away. Messages: shared/Contract.luau.

	Save      places = { [work id] = { id, size, since } }, store = { [good] = units }, at = unix the store was counted
	Session   rates, room, at: enough for the phone to count along
	Global    crews, heaps: who works where on every ranch, and how high the heaps are (0..5)
	Hears     Friends.Team, Friends.Joined, Big.Sized, Home.Moved pieces (every few seconds)

	API
	  Work:Rate(player, place) -> number      units an hour now
	  Work:Store(player) -> { [good]: number }      what lies there now
	  Work:Busy(player, id) -> string?        the workplace of this monster, also while it is out with you
	  Work:Works(player, place) -> boolean    somebody is at it just now

	Whoever walks in the team does not work: its place waits, and goes on when you leave the game or let it go again. The speed is the
	same whether you are there or not, until the store is full.

	The laziest cheats: showing from afar or a monster one does not ride (Mount says), a clock that runs fast (only the server's), fetching
	twice (the store is empty then). Gain: nothing.
]]

local replicated = game:GetService("ReplicatedStorage")
local Coats = require(replicated.Content.Coats)
local Decor = require(replicated.Content.Decor)
local Foods = require(replicated.Content.Foods)
local HomeConfig = require(replicated.Systems.Home.Config)
local Lands = require(replicated.Content.Lands)
local Lines = require(replicated.Content.Lines)
local Powers = require(replicated.Content.Powers)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Rules)

local Work = {
	Name = "Work",
	Dependencies = { "Home", "Friends", "Bag", "Big", "Mount" },
	Profile = {
		Version = 1,
		Default = function()
			return { places = {}, store = {}, at = 0, given = 0 }
		end,
	},
}

local ctx: any
local Home: any, Friends: any, Bag: any, Big: any, Mount: any

local powers: { [string]: string } = {} -- [work] = power
for _, power in Powers.List do
	powers[power.work] = power.id
end

local function recipe(place: string): string
	return "work_" .. place
end

-- ─── Who works, and how quickly ──────────────────────────────────────────────────────

local function spots(player: any): { [string]: any }
	local list = {}
	for _, piece in Home:Pieces(player) do
		local place = string.match(piece.recipe, "^work_(%l+)$")
		if place then
			list[place] = { x = piece.x, z = piece.z }
		end
	end
	return list
end

-- everybody = also those who walk in the team: so it is while the player is away
local function crew(player: any, everybody: boolean): { [string]: any }
	local list, team = {}, if everybody then {} else Friends:Team(player)
	for place, row in ctx:Section(player).places do
		local monster = Friends:Get(player, row.id)
		if monster and not table.find(team, row.id) then
			list[place] = { size = row.size, own = Lines.ById[monster.line].trick == powers[place] }
		end
	end
	return list
end

local function room(player: any): (number, number)
	local step = HomeConfig.STEPS[Home:Step(player)]
	return step.hours, step.places
end

-- Counts what was made since the last time, with the speeds that were true until now.
local function settle(player: any, rates: { [string]: number })
	local save, now = ctx:Section(player), ctx:Now()
	local hours = room(player)
	if save.at > 0 then
		Rules.run(save.store, rates, (now - save.at) / 3600, hours)
	end
	save.at = now
	for good, n in save.store do
		save.store[good] = if n < 0.001 then nil else math.round(n * 1000) / 1000
	end
end

local function heaps(player: any)
	local save, session = ctx:Section(player), ctx:Session(player)
	local list, hours = {}, room(player)
	for _, row in Config.List do
		if row.makes and (save.store[row.makes] or 0) > 0 then
			list[row.makes] = math.ceil(5 * Rules.share(save.store, session.rates, row.makes, hours) - 0.01)
		end
	end
	local all, name = ctx:Global().heaps, "u" .. player.UserId
	local was = all[name]
	for good, n in list do
		if not was or was[good] ~= n then
			was = nil
			break
		end
	end
	if was then
		for good in was do
			if not list[good] then
				was = nil
				break
			end
		end
	end
	if not was then
		all[name] = list
		ctx:DirtyGlobal("heaps", name)
	end
end

local function refresh(player: any)
	local session, save = ctx:Session(player), ctx:Section(player)
	if not session or not session.rates then
		return -- she is only just arriving: PlayerAdded counts the time she was away first
	end
	settle(player, session.rates)
	local hours, most = room(player)
	session.rates = Rules.rates(crew(player, false), spots(player), most)
	session.room, session.at = hours, save.at
	ctx:Dirty(player, "store")
	ctx:Dirty(player, "at")
	ctx:DirtySession(player)
	local team, list = Friends:Team(player), {}
	for place, row in save.places do
		local monster = Friends:Get(player, row.id)
		if monster then
			list[place] = {
				id = row.id,
				line = monster.line,
				stuff = monster.stuff,
				coat = monster.coat,
				hat = monster.hat,
				name = monster.name,
				size = row.size,
				away = if table.find(team, row.id) then true else nil,
			}
		end
	end
	local name = "u" .. player.UserId
	ctx:Global().crews[name] = list
	ctx:DirtyGlobal("crews", name)
	heaps(player)
end

function Work:Rate(player: any, place: string): number
	return ctx:Session(player).rates[place] or 0
end

function Work:Store(player: any): { [string]: number }
	local save = ctx:Section(player)
	local now = table.clone(save.store)
	Rules.run(now, ctx:Session(player).rates or {}, (ctx:Now() - save.at) / 3600, (room(player)))
	return now
end

function Work:Busy(player: any, id: string): string?
	for place, row in ctx:Section(player).places do
		if row.id == id then
			return place
		end
	end
	return nil
end

function Work:Works(player: any, place: string): boolean
	return crew(player, false)[place] ~= nil
end

-- ─── What a player does ──────────────────────────────────────────────────────────────

local function count(player: any): number
	local n = 0
	for _ in spots(player) do
		n += 1
	end
	return n
end

local function build(player: any, args: any): any
	local have = count(player)
	local slot = Home:Find(player, recipe(args.place))
	if slot then
		return { slot = slot } -- it stands already
	elseif have ~= args.have then
		ctx:Fail("Not just now.")
	end
	local _, most = room(player)
	if have >= most then
		ctx:Fail("Your home has to grow first.")
	end
	local price = Config.PRICE * have
	if Bag:Count(player, "star", "all") < price then
		ctx:Fail("Not enough for that yet.")
	end
	slot = Home:Add(player, recipe(args.place), 0, 0)
	if not slot then
		ctx:Fail("The hill is full. Put something away first.")
	end
	Bag:Take(player, "star", "all", price, "workplace")
	refresh(player)
	return { slot = slot }
end

local function show(player: any, args: any): any
	local save, monster = ctx:Section(player), Friends:Get(player, args.id)
	local _, piece = Home:Find(player, recipe(args.place))
	if not monster then
		ctx:Fail("That is not your friend yet.")
	elseif not piece then
		ctx:Fail("There is no such place here.")
	elseif Mount:Lead(player) ~= Friends:Key(player, args.id) then
		ctx:Fail("Ride it there first.")
	end
	local x, z = Home:Spot(player, piece.x, piece.z)
	if not Mount:Near(player, x, z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	end
	refresh(player) -- what was made until now was made by the one before
	local was = Work:Busy(player, args.id)
	if was then
		save.places[was] = nil
	end
	save.places[args.place] =
		{ id = args.id, size = Big:Size(Friends:Key(player, args.id)), since = ctx:Now() }
	ctx:Dirty(player, "places")
	if Friends.Leave then -- it stays; the next one of the team is the lead now
		Friends:Leave(player, args.id)
	end
	refresh(player)
	ctx.Bus:Publish("Shown", player, { place = args.place, id = args.id })
	ctx:RequestSave(player)
	return { rate = Work:Rate(player, args.place) }
end

local function rest(player: any, args: any): any
	local save = ctx:Section(player)
	if save.places[args.place] then
		refresh(player)
		save.places[args.place] = nil
		ctx:Dirty(player, "places")
		refresh(player)
	end
	return {}
end

-- Lands whose stuff she has touched: what she fetches, bakes and presses comes from there.
local function known(player: any): { any }
	local list = {}
	for _, land in Lands.List do
		if land.id == "toon" or Bag:Count(player, "stuff", land.stuff) > 0 then
			table.insert(list, land)
		end
	end
	return list
end

local GIVE: { [string]: (any, any, number, () -> number) -> (number, number) } = {
	-- (player, lands, units, next) -> units used, things given
	treat = function(player, lands, units, next)
		local given = 0
		for _ = 1, math.min(units, Bag:Room(player, "treat")) do
			local land, index = lands[next() % #lands + 1], next() % 3 + 1
			for _, food in Foods.List do
				if food.world == land.id then
					index -= 1
					if index == 0 then
						given += Bag:Add(player, "treat", food.id, 1, "work")
					end
				end
			end
		end
		return given, given
	end,
	star = function(player, _, units)
		Bag:Add(player, "star", "all", units * Config.BAG.star, "work")
		return units, units * Config.BAG.star
	end,
	bale = function(player, lands, units, next)
		local given = 0
		for _ = 1, math.min(units, 200) do
			given += Bag:Add(player, "stuff", lands[next() % #lands + 1].stuff, Config.BAG.bale, "work")
		end
		return math.min(units, 200), given
	end,
	block = function(player, lands, units, next)
		local given = 0
		for _ = 1, math.min(units // Config.BAG.block, Bag:Room(player, "thing")) do
			local land, toys = lands[next() % #lands + 1], {}
			for _, row in Decor.List do
				if row.world == land.id then
					table.insert(toys, row.id)
				end
			end
			if #toys > 0 then
				given += Bag:Add(player, "thing", toys[next() % #toys + 1], 1, "work")
			end
		end
		return given * Config.BAG.block, given
	end,
	dye = function(player, _, units, next)
		local given = 0
		for _ = 1, math.min(units // Config.BAG.dye, Bag:Room(player, "dye")) do
			given += Bag:Add(player, "dye", Coats.List[next() % #Coats.List + 1].id, 1, "work")
		end
		return given * Config.BAG.dye, given
	end,
	letter = function(player, _, units, next)
		local given = 0
		for _ = 1, math.min(units // Config.BAG.letter, Bag:Room(player, "thing")) do
			given += Bag:Add(player, "thing", Decor.Season[next() % #Decor.Season + 1].id, 1, "work")
		end
		return given * Config.BAG.letter, given
	end,
}

local function fetch(player: any): any
	refresh(player)
	local save, goods, any = ctx:Section(player), {}, false
	local lands = known(player)
	-- Which one comes next is a row of numbers of this player, so asking again changes nothing.
	local function next(): number
		save.given += 1
		return (save.given * 7919 + player.UserId % 9973) // 3 % 100003
	end
	for good, give in GIVE do
		local units = math.floor((save.store[good] or 0) + 1e-6)
		if good == "bale" and (save.places.press or save.places.dye) then
			units = 0 -- somebody here needs them
		end
		if units > 0 then
			local used, given = give(player, lands, units, next)
			if used > 0 then
				save.store[good] -= used
				goods[good], any = given, true
			end
		end
	end
	if any then
		ctx:Dirty(player, "given")
		refresh(player)
		ctx.Bus:Publish("Fetched", player, { goods = goods })
	end
	return { goods = goods }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Work.Init(context)
	ctx = context
	Home, Friends, Bag = ctx:GetSystem("Home"), ctx:GetSystem("Friends"), ctx:GetSystem("Bag")
	Big, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Mount")
	ctx:Global().crews, ctx:Global().heaps = {}, {}
	-- Whoever works at home is large with the lights of the home, wherever its player is.
	if Friends.RegisterPost then
		Friends:RegisterPost("work", function(player, id)
			return Work:Busy(player, id) ~= nil
		end)
	end
	Home:RegisterPost("work", function(player, id)
		return Work:Busy(player, id) ~= nil
	end)
	Home:RegisterCalls("work", function(player)
		return Work:Works(player, "tower")
	end)
	ctx.Net:Handle("Build", build)
	ctx.Net:Handle("Show", show)
	ctx.Net:Handle("Rest", rest)
	ctx.Net:Handle("Fetch", fetch)
	ctx.Bus:Subscribe("Friends.Team", function(player)
		refresh(player)
	end)
	ctx.Bus:Subscribe("Home.Stepped", function(player)
		refresh(player)
	end)
	-- Its size is what it was shown with, or what somebody gave it afterwards. While it walks with her that is another matter.
	ctx.Bus:Subscribe("Big.Sized", function(_, news)
		local user, id = Friends:Of(news.key)
		local player = user and ctx:PlayerByUserId(user)
		local place = player and id and Work:Busy(player, id)
		if place and not table.find(Friends:Team(player), id) then
			refresh(player)
			ctx:Section(player).places[place].size = news.size
			ctx:Dirty(player, "places")
			refresh(player)
		end
	end)
	ctx:Every(30, function() -- places may have been moved beside each other; and the heaps grow
		for _, player in ctx:Players() do
			refresh(player)
		end
	end)
end

function Work.PlayerAdded(player)
	-- While she was away everybody was at work.
	local _, most = room(player)
	settle(player, Rules.rates(crew(player, true), spots(player), most))
	ctx:Session(player).rates = {}
	refresh(player)
	ctx:Dirty(player)
end

function Work.PlayerRemoving(player)
	settle(player, ctx:Session(player).rates or {})
	ctx:Dirty(player)
	local name = "u" .. player.UserId
	ctx:Global().crews[name], ctx:Global().heaps[name] = nil, nil
	ctx:DirtyGlobal("crews", name)
	ctx:DirtyGlobal("heaps", name)
end

return Work

--[[
	Work, server: a monster does what it was shown, also while you are away. One place makes one work each time, and how large its
	worker is decides which one (content/Works, shared/Tables). Messages: shared/Contract.luau. Save, session and global: Day.luau.

	Hears     Friends.Team, Friends.Joined, Big.Sized, Home.Stepped, Home.Changed, Tasks.Done
	Besides   Party.luau (the cake), Uses.luau (from the line, out in the land), Press.luau (medal, dominoes, bridge), Fetching.luau (egg
	          cap, cart), Dye.luau (colour, war paint, paint fountain, the hill's colour), Tower.luau (shell, fanfares, dinner bell,
	          horn), Post.luau (invitation, parcels, chest, camp), Rain.luau (dew, cans, bath cloud, weather), Collector.luau (button, stardust, net), Dynamo.luau (glow-worm, lamps,
	          thunder ball), Copier.luau (paper you, three of a kind, mirror, glass ball): each with its own save

	API
	  Work:Busy(player, id) -> string?        the workplace of this monster, also while it is out with you
	  Work:Works(player, place) -> boolean    somebody is at it just now
	  Work:Line(player) -> { [work id] = uses }        what hangs on the washing line      Work:Use(player, work id) -> boolean
	  Work:Stones(player) -> n                          whole stones the press has stacked up, as last counted: cheap, asked every second
	  Work:Pay(player, n) -> boolean                    that many of them are built in: all or none (the next step of a home). Start gives
	                                                    home both (Home:RegisterStones), and the bag the room of a cart

	Whoever walks in the team does not work: its place waits, and goes on when you leave the game or let it go again.

	The laziest cheats: showing from afar or a monster one does not ride (Mount says), a clock that runs fast (only the server's), a kitten
	that grows into a hill in the last minute (its hours count, not how far it was), fetching twice (the table is empty then).
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Foods = require(replicated.Content.Foods)
local Lands = require(replicated.Content.Lands)
local Config = require(replicated.Systems.Work.Config)
local Rounds = require(replicated.Systems.Work.Rounds)
local Tables = require(replicated.Systems.Work.Tables)
local Collector = require(script.Collector)
local Copier = require(script.Copier)
local Day = require(script.Day)
local Dye = require(script.Dye)
local Dynamo = require(script.Dynamo)
local Fetching = require(script.Fetching)
local Great = require(script.Great)
local Party = require(script.Party)
local Post = require(script.Post)
local Press = require(script.Press)
local Rain = require(script.Rain)
local Tower = require(script.Tower)
local Uses = require(script.Uses)

local Work = {
	Name = "Work",
	Dependencies = { "Home", "Friends", "Bag", "Big", "Mount" },
	OptionalDependencies = {
		"Wild",
		"Dew",
		"Land",
		"Nests",
		"Ring",
		"Hills",
		"Dreams",
		"Clouds",
		"Tasks",
		"Powers",
	},
	Profile = {
		Version = 2,
		Default = function()
			return { places = {}, played = {}, crate = {}, line = {}, at = 0, first = true, soon = true }
		end,
		-- 1 had units an hour and heaps: who works where stays, the heaps become crates.
		Migrate = function(save)
			local places = {}
			for place, row in save.places or {} do
				places[place] = { id = row.id, size = row.size, since = row.since, work = 0 }
			end
			local store = save.store or {}
			return {
				places = places,
				crate = { fruit = store.crop, flour = store.flour, bale = store.bale },
				line = {},
				at = save.at or 0,
				first = true,
				soon = next(places) == nil,
			}
		end,
	},
}

local ctx: any
local Home: any, Friends: any, Bag: any, Mount: any
local day: any
local uses: any
local party: any
local press: any
local fetching: any
local dye: any
local tower: any
local post: any
local rain: any
local collector: any
local dynamo: any
local copier: any

local OF_PRESS = { medal = true, dominoes = true, bridge = true }
local OF_FETCH = { cap = true, cart = true }
local OF_DYE = { dye = true, paint = true, fountain = true, hillcolour = true }
local OF_TOWER = { shell = true, fanfares = true, dinnerbell = true, horn = true }
local OF_POST = { invitation = true, parcels = true, chest = true, camp = true }
local OF_RAIN = { dew = true, cans = true, bathcloud = true, weather = true }
local OF_COLLECTOR = { button = true, stardust = true, net = true }
local OF_DYNAMO = { glowworm = true, lamps = true, thunder = true }
local OF_COPIER = { paper = true, triple = true, mirror = true, globe = true }

local function recipe(place: string): string
	return "work_" .. place
end

function Work:Busy(player: any, id: string): string?
	return day:Where(player, id)
end

function Work:Works(player: any, place: string): boolean
	return day:Works(player, place)
end

function Work:Line(player: any): { [string]: number }
	return ctx:Section(player).line
end

-- The crates are counted anew at least every 20 seconds.
function Work:Stones(player: any): number
	return math.floor(ctx:Section(player).crate.stone or 0)
end

function Work:Pay(player: any, n: number): boolean
	day:Again(player) -- what the press has made until now
	if n % 1 ~= 0 or n < 0 or Work:Stones(player) < n then
		return false
	end
	local crate = ctx:Section(player).crate
	crate.stone = (crate.stone or 0) - n
	day:Again(player)
	return true
end

-- For scenes in Studio: she goes, so many seconds pass, she comes back.
function Work:_night(player: any, seconds: number)
	day:Go(player)
	local save = ctx:Section(player)
	save.at -= seconds
	day:Come(player)
	ctx:Dirty(player)
	ctx:DirtySession(player)
end

function Work:Use(player: any, work: string): boolean
	local line = ctx:Section(player).line
	if (line[work] or 0) < 1 then
		return false
	end
	line[work] = if line[work] > 1 then line[work] - 1 else nil
	ctx:Dirty(player, "line")
	day:Line(player)
	return true
end

-- ─── What a player does ──────────────────────────────────────────────────────────────

local function count(player: any): number
	local n = 0
	for _, piece in Home:Pieces(player) do
		if string.match(piece.recipe, "^work_%l+$") then
			n += 1
		end
	end
	return n
end

local function build(player: any, args: any): any
	local have = count(player)
	local slot = Home:Find(player, recipe(args.place))
	if slot then
		return { slot = slot } -- it stands already
	elseif have ~= args.have or not Config.OPEN[args.place] then
		ctx:Fail("Not just now.")
	end
	local price = Config.PRICE[args.place]
	if Bag:Count(player, "star", "all") < price then
		ctx:Fail("Not enough for that yet.")
	end
	slot = Home:Add(player, recipe(args.place), 0, 0)
	if not slot then
		ctx:Fail("The hill is full. Put something away first.")
	end
	Bag:Take(player, "star", "all", price, "workplace")
	day:Again(player)
	return { slot = slot }
end

local function show(player: any, args: any): any
	local monster = Friends:Get(player, args.id)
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
	day:Show(player, args.place, args.id)
	ctx.Bus:Publish("Shown", player, { place = args.place, id = args.id })
	ctx:RequestSave(player)
	local size = ctx:Section(player).places[args.place].size
	return { size = size, hours = Tables.TIME[size + 1] }
end

-- She stands at a place of hers where somebody works just now.
local function beside(player: any, place: string)
	local _, piece = Home:Find(player, recipe(place))
	local row = ctx:Section(player).places[place]
	if not Rounds.OPEN[place] or not piece or not row or row.on then
		ctx:Fail("Not just now.")
	elseif table.find(Friends:Team(player), row.id) then
		ctx:Fail("Nobody is there just now.")
	end
	local x, z = Home:Spot(player, piece.x, piece.z)
	if not Mount:Near(player, x, z, Rounds.NEAR) then
		ctx:Fail("It is too far away.")
	end
end

-- It hops down and comes along, at the end of the team; with three already it stays at home.
local function rest(player: any, args: any): any
	local _, piece = Home:Find(player, recipe(args.place))
	local row = ctx:Section(player).places[args.place]
	if not piece or not row then
		ctx:Fail("Not just now.")
	end
	local x, z = Home:Spot(player, piece.x, piece.z)
	if not Mount:Near(player, x, z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	end
	day:Rest(player, args.place)
	local team = Friends:Team(player)
	if not table.find(team, row.id) then
		table.insert(team, row.id)
		Friends:Order(player, team)
	end
	ctx:RequestSave(player)
	return {}
end

-- A basket is unpacked at once: fruit is for the hand. The land it lies in gives it, and lands she has been to.
local function basket(player: any)
	while Work:Use(player, "fruit") do
		for _ = 1, Config.FRUIT do
			local save = ctx:Section(player)
			save.given = (save.given or 0) + 1
			local foods = {}
			for _, food in Foods.List do
				if food.world == "toon" or Bag:Count(player, "stuff", Lands.ById[food.world].stuff) > 0 then
					table.insert(foods, food.id)
				end
			end
			Bag:Add(player, "treat", foods[(save.given * 7 + player.UserId) % #foods + 1], 1, "work")
		end
	end
	ctx:Dirty(player, "given")
end

local function fetch(player: any): any
	local works = day:Take(player)
	if #works > 0 then
		basket(player)
		ctx.Bus:Publish("Fetched", player, { works = works })
	end
	return { works = works }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Work.Init(context)
	ctx = context
	Home, Friends, Bag, Mount =
		ctx:GetSystem("Home"), ctx:GetSystem("Friends"), ctx:GetSystem("Bag"), ctx:GetSystem("Mount")
	ctx:Global().crews, ctx:Global().heaps, ctx:Global().lines = {}, {}, {}
	day = Day.new(ctx, {
		Home = Home,
		Friends = Friends,
		Big = ctx:GetSystem("Big"),
		Land = ctx:GetSystem("Land"),
	})
	party = Party.new(ctx, { Home = Home, Mount = Mount, Big = ctx:GetSystem("Big") })
	press = Press.new(ctx, {
		Mount = Mount,
		Friends = Friends,
		Home = Home,
		Big = ctx:GetSystem("Big"),
		Bag = Bag,
		Stamping = function(player)
			local row = ctx:Section(player).places.press
			return row ~= nil and not row.on and (row.done or 0) < 2 and day:Works(player, "press")
		end,
		Stack = function(player, n)
			local crate = ctx:Section(player).crate
			crate.stone = (crate.stone or 0) + n
			day:Again(player)
		end,
		Height = function(x, z)
			local Land = ctx:GetSystem("Land")
			return if Land and Land.Height then Land:Height(x, z) else nil
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	fetching = Fetching.new(ctx, {
		Mount = Mount,
		Nests = function()
			return ctx:GetSystem("Nests")
		end,
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	dye = Dye.new(ctx, {
		Mount = Mount,
		Friends = Friends,
		Home = Home,
		Big = ctx:GetSystem("Big"),
		Wild = function()
			return ctx:GetSystem("Wild")
		end,
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	-- A system that is not there is nil, and what needed it says so.
	local function other(name)
		return function()
			return ctx:GetSystem(name)
		end
	end
	tower = Tower.new(ctx, {
		Mount = Mount,
		Friends = Friends,
		Home = Home,
		Big = ctx:GetSystem("Big"),
		Wild = other("Wild"),
		Ring = other("Ring"),
		Hills = other("Hills"),
		Dreams = other("Dreams"),
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	post = Post.new(ctx, {
		Mount = Mount,
		Friends = Friends,
		Home = Home,
		Bag = Bag,
		Big = ctx:GetSystem("Big"),
		Wild = other("Wild"),
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	local great = Great.new(ctx, { Mount = Mount, Home = Home, Big = ctx:GetSystem("Big") })
	rain = Rain.new(ctx, {
		great = great,
		Friends = Friends,
		Home = Home,
		Mount = Mount,
		Clouds = other("Clouds"),
		Tasks = other("Tasks"),
		Again = function(player)
			day:Again(player)
		end,
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	collector = Collector.new(ctx, {
		great = great,
		Home = Home,
		Mount = Mount,
		Tasks = other("Tasks"),
		Powers = other("Powers"),
		Fetch = function(player)
			return #fetch(player).works
		end,
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	dynamo = Dynamo.new(ctx, {
		great = great,
		Friends = Friends,
		Again = function(player)
			day:Again(player)
		end,
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	copier = Copier.new(ctx, {
		great = great,
		Friends = Friends,
		Home = Home,
		Mount = Mount,
		Bag = Bag,
		Big = ctx:GetSystem("Big"),
		Wild = other("Wild"),
		Ring = other("Ring"),
		Have = function(player, id)
			return (Work:Line(player)[id] or 0) > 0
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
	})
	-- What makes places quicker for a while. Never for the hours she is away.
	function day.Boost(player, place)
		return rain:Boost(player, place) * dynamo:Boost(player, place)
	end
	-- Heard only if there is a ring: it may start after us, so nothing is asked of it here.
	ctx.Bus:Subscribe("Ring.Began", function(player)
		tower:Fight(player)
	end)
	ctx.Bus:Subscribe("Ring.Over", function(player)
		tower:Over(player)
	end)
	function day.Fresh(player, work)
		if work == "party" then
			party:Fresh(player)
		elseif work == "bridge" then
			press:Fresh(player)
		elseif work == "hillcolour" then
			dye:Fresh(player)
		else
			tower:Fresh(player, work)
			post:Fresh(player, work)
			rain:Fresh(player, work)
			collector:Fresh(player, work)
			dynamo:Fresh(player, work)
		end
	end
	ctx:Global().out = {}
	uses = Uses.new(ctx, {
		Mount = Mount,
		Wild = function()
			return ctx:GetSystem("Wild")
		end,
		Use = function(player, id)
			return Work:Use(player, id)
		end,
		Tall = function(size)
			return Big.SIZES[size + 1].studs
		end,
		Wide = function(player)
			local key = Mount:Lead(player)
			return if key then Big.SIZES[ctx:GetSystem("Big"):Size(key) + 1].studs else 0
		end,
	})
	ctx.Net:Handle("Use", function(player, args)
		local ok, news
		if OF_PRESS[args.what] then
			ok, news = press:Do(player, args.what)
		elseif OF_FETCH[args.what] then
			ok, news = fetching:Do(player, args.what, args.key)
		elseif OF_DYE[args.what] then
			ok, news = dye:Do(player, args.what)
		elseif OF_TOWER[args.what] then
			ok, news = tower:Do(player, args.what, args.key)
		elseif OF_POST[args.what] then
			ok, news = post:Do(player, args.what, args.key)
		elseif OF_RAIN[args.what] then
			ok, news = rain:Do(player, args.what)
		elseif OF_COLLECTOR[args.what] then
			ok, news = collector:Do(player, args.what)
		elseif OF_DYNAMO[args.what] then
			ok, news = dynamo:Do(player, args.what)
		elseif OF_COPIER[args.what] then
			ok, news = copier:Do(player, args.what)
		else
			ok, news = uses:Do(player, args.what, args.key)
		end
		if not ok then
			ctx:Fail(news)
		end
		return news
	end)
	ctx.Net:Handle("Stone", function(player)
		local ok, news = press:Stone(player)
		if not ok then
			ctx:Fail(news)
		end
		return news
	end)
	ctx.Net:Handle("Party", function(player)
		local ok, news = party:Light(player)
		if not ok then
			ctx:Fail(news)
		end
		return news
	end)
	ctx:Every(1, function()
		uses:Step()
		party:Step()
		press:Step()
		fetching:Step()
		dye:Step()
		tower:Step()
		post:Step()
		rain:Step()
		collector:Step()
		dynamo:Step()
		copier:Step()
	end)
	-- Whoever works at home is large with the lights of the home, wherever its player is.
	local function post(player, id)
		return day:Where(player, id) ~= nil
	end
	if Friends.RegisterPost then
		Friends:RegisterPost("work", post)
	end
	Home:RegisterPost("work", post)
	Home:RegisterCalls("work", function(player)
		return day:Works(player, "tower")
	end)
	ctx.Net:Handle("Build", build)
	ctx.Net:Handle("Show", show)
	ctx.Net:Handle("Rest", rest)
	ctx.Net:Handle("Join", function(player, args)
		beside(player, args.place)
		ctx:Session(player).round = { place = args.place, at = ctx:Exact() }
		return {}
	end)
	ctx.Net:Handle("Joined", function(player, args)
		local session = ctx:Session(player)
		local round = session.round
		session.round = nil
		beside(player, args.place)
		if not round or round.place ~= args.place or ctx:Exact() - round.at < Rounds.LEAST then
			ctx:Fail("Not just now.")
		end
		Friends:Remember(player, "work")
		local Dew = ctx:GetSystem("Dew")
		if Dew then
			Dew:Take(player, "work")
		end
		return { gave = day:Round(player, args.place) }
	end)
	ctx.Net:Handle("Fetch", fetch)
	ctx.Net:Handle("Tonight", function(player, args)
		local ok, why = day:Tonight(player, args.place, args.size)
		if not ok then
			ctx:Fail(why or "Not just now.")
		end
		return { size = ctx:Section(player).places[args.place].size }
	end)
	ctx.Net:Handle("Woken", function(player)
		local save, session = ctx:Section(player), ctx:Session(player)
		if session.morning then
			session.morning, save.woke = false, nil
			save.mornings = math.min(99, (save.mornings or 0) + 1)
			ctx:Dirty(player, "mornings")
			ctx:DirtySession(player)
		end
		return {}
	end)
	ctx.Bus:Subscribe("Friends.Team", function(player)
		day:Again(player)
	end)
	ctx.Bus:Subscribe("Home.Stepped", function(player)
		day:Again(player)
	end)
	ctx.Bus:Subscribe("Home.Changed", function(player)
		day:Stands(player)
	end)
	-- The pinwheel has shown where something was: it has flown away with the wind.
	ctx.Bus:Subscribe("Tasks.Done", function(player, news)
		if news.paid then
			Work:Use(player, "pinwheel")
		end
	end)
	-- Somebody gave her another size at her place. While she walks with her player that is another matter.
	ctx.Bus:Subscribe("Big.Sized", function(_, news)
		local user, id = Friends:Of(news.key)
		local player = user and ctx:PlayerByUserId(user)
		local place = player and id and day:Where(player, id)
		if place then
			day:Sized(player, place, news.size)
		end
	end)
	ctx:Every(20, function()
		for _, player in ctx:Players() do
			day:Again(player)
		end
	end)
end

function Work.Start()
	Home:RegisterStones("work", function(player)
		return Work:Stones(player)
	end, function(player, n)
		return Work:Pay(player, n)
	end)
	Bag:RegisterRoom("Work", function(player, kind)
		return fetching:Room(player, kind) + post:Room(player, kind)
	end)
end

function Work.PlayerAdded(player)
	day:Come(player)
	press:Come(player)
	fetching:Come(player)
	dye:Come(player)
	tower:Come(player)
	post:Come(player)
	rain:Come(player)
	collector:Come(player)
	dynamo:Come(player)
	copier:Come(player)
	ctx:Dirty(player)
end

function Work.PlayerRemoving(player)
	day:Go(player)
	uses:Go(player)
	party:Go(player)
	press:Go(player)
	fetching:Go(player)
	dye:Go(player)
	tower:Go(player)
	post:Go(player)
	dynamo:Go(player)
	copier:Go(player)
end

return Work

--[[
	Night, server: rings the bell, plays the night (shared/Play) on a copy of the ranch and tells everybody in sight. Messages: shared/Contract.

	Save      best = the last night won, set = { [slot] = size }: how the table stood, laughs = { [kind] = n }, count = nights played,
	          pay = { day, waves } (shared/Pay), helped = game day of the last stuffs she got as a guest
	          homes = { [user id as text] = night }: whose homes she has saved, wall = { { user, night } }: the last nights won with somebody, on both
	          walls, newest first (home may hang them up)
	Session   night = false | user id: in whose night she is
	Global    open = { [u<user>] = { user, site, x, z, night, traits, machine, phase = "table" | "on" | "dawn", wave, of, till, won } }

	API
	  Night:Of(player) -> row | nil            the night she is in
	  Night:Best(player) -> n                  the last night she has won
	Asks      content/Opening: from when on there is a bell (a day of the release, a step of her home); guests need neither
	          Home: Step Site Pieces Lights Hush    Mount: Where Near Lead Busy    Big: Size    Bag: Add    Chain, shared Verbs: the act of a thing

	It never writes into the ranch: sizes at night live in the book (shared/Light). A server that stops in the middle leaves the ranch as it was.

	The laziest cheats: a light from nowhere (the book's sum never changes), a hand faster than one can be (Rules.HAND), a bump from afar
	(Mount says where she is), a night in every ranch at once (a player is in one), knocking until somebody says yes (Config.QUIET, one question at a time), light moved to and fro for the pay of a wave: that is the game.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Table = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Verbs = require(ReplicatedStorage.Systems.Chain.Verbs)
local HomeRules = require(ReplicatedStorage.Systems.Home.Rules)
local Shared = ReplicatedStorage.Systems.Night
local Config = require(Shared.Config)
local Crowd = require(Shared.Crowd)
local Field = require(Shared.Field)
local Light = require(Shared.Light)
local Pay = require(Shared.Pay)
local Play = require(Shared.Play)
local Rules = require(Shared.Rules)
local Waves = require(Shared.Waves)

local Night = {
	Name = "Night",
	Dependencies = { "Big", "Home", "Mount", "Bag" },
	OptionalDependencies = { "Caps", "Folk", "Hud" }, -- Hud and Folk: who may knock, asked only while the game runs
	Profile = {
		Version = 1,
		Default = function()
			return {
				best = 0,
				set = {},
				laughs = {},
				count = 0,
				pay = { day = -1, waves = 0 },
				helped = -1,
				homes = {},
				wall = {},
			}
		end,
	},
}

local ctx, Home, Mount, Big, Bag
-- [user id of the ranch] = { row, owner, frame, riders = { [player] = { brought, off } }, knows = { [player] = true }, making, field, book,
--                            play, told = { [thing] = text }, hands, next, stars, parcels, paid }
local live: { [number]: any } = {}
local asks: { [any]: any } = {} -- [owner] = { user, till }: who stands at her bell
local quiet: { [any]: { [number]: number } } = {} -- [owner] = { [user id] = until then this one may not ask }
local noes: { [any]: { [number]: any } } = {} -- [owner] = { [user id] = { day, n } }: three no, and it is quiet for this day

local function name(user: number): string
	return "u" .. user
end

local function dirty(at: any, ...: string)
	ctx:DirtyGlobal("open", name(at.row.user), ...)
end

local function day(): number
	return Calendar.day(ctx:Now())
end

local function act(recipe: string): string
	return Verbs.of(recipe).act
end

local function stuffOf(row: any): string
	return Lands.ById[Lands.at(row.x, row.z)].stuff
end

-- Where a player is, in the frame of the ranch.
local function inside(at: any, player: any): (number?, number?)
	local here = Mount:Where(player)
	if not here then
		return nil, nil
	end
	local spot = at.frame:PointToObjectSpace(Vector3.new(here.x, 0, here.z))
	return spot.X, spot.Z
end

local function tell(at: any, news: any)
	news.user, news.t = at.row.user, at.play and at.play.t or 0
	for player in at.knows do
		ctx.Net:Fire(player, "News", news)
	end
end

function Night:Of(player: any): any
	local session = ctx:Session(player)
	local at = session and session.night and live[session.night]
	return at and at.row or nil
end

function Night:Best(player: any): number
	return ctx:Section(player).best
end

-- ─── Who is there ────────────────────────────────────────────────────────────────────

local function into(player: any, user: number | false)
	local session = ctx:Session(player)
	if session and session.night ~= user then
		session.night = user
		ctx:DirtySession(player, "night")
	end
end

-- May she be here at all? The gate of the home says so, every time anew. It may have to ask Roblox whether the two are friends: until it
-- knows, she may not, and nobody waits for it here.
local function open(at: any, player: any): boolean
	if player == at.owner then
		return true
	elseif at.asking[player] then
		return false
	end
	local yes = false
	at.asking[player] = true
	ctx.Services.Spawn(function()
		yes = Home:Open(player, at.owner) == true
		at.asking[player] = nil
	end)
	return yes
end

local function join(at: any, player: any)
	local owner = player == at.owner
	at.riders[player] = { brought = if owner then 0 else Rules.GUEST, off = 0, moved = false }
	into(player, at.row.user)
	if at.book and not owner then
		at.book:Join(player.UserId, Rules.GUEST) -- she hangs her lantern on the fence
	end
end

local function leave(at: any, player: any)
	local rider = at.riders[player]
	at.riders[player] = nil
	into(player, false)
	if at.play and rider and player ~= at.owner then
		at.book:Leave(player.UserId, rider.brought, at.owner.UserId)
		at.play.riders[player.UserId] = nil
	end
end

local function riders(at: any, dt: number)
	local count = 0
	for player, rider in at.riders do
		local x, z = inside(at, player)
		if not open(at, player) then
			leave(at, player) -- the gate has closed for her: at once
			continue
		end
		local far = if player == at.owner then Config.OUT else Config.PUT
		if not x or not z or x * x + z * z > far ^ 2 then
			rider.off += dt
			-- Her own ranch she may look at from outside; a night without its owner is still a night.
			if rider.off > Config.GONE and player ~= at.owner then
				leave(at, player)
				continue
			end
		else
			rider.off = 0
			if at.play then
				local mine = at.play.riders[player.UserId] or {}
				mine.x, mine.z = x, z
				at.play.riders[player.UserId] = mine
			end
		end
		count += 1
	end
	if at.row.phase == "dawn" then
		return
	end
	for _, player in ctx:Players() do
		if count >= Rules.RIDERS then
			break
		end
		if not at.riders[player] and ctx:IsReady(player) and not ctx:Session(player).night then
			local x, z = inside(at, player)
			if x and z and x * x + z * z < Config.IN ^ 2 and open(at, player) then
				join(at, player)
				count += 1
			end
		end
	end
end

-- ─── What one hears of it ────────────────────────────────────────────────────────────

local function thingOf(at: any, id: string): any
	local thing, play = at.book.things[id], at.play
	return {
		size = thing.size,
		lights = thing.lights,
		coming = thing.coming,
		awake = thing.awake,
		by = thing.by or false,
		hot = play.hot[id] or false,
		ready = math.max(0, play.ready[id]),
	}
end

local function sign(one: any): string
	return string.format(
		"%d %d %d %s %s %s %.1f",
		one.size,
		one.lights,
		one.coming,
		tostring(one.awake),
		tostring(one.by),
		tostring(one.hot),
		one.ready
	)
end

-- What has changed since the last time, of things and hands.
local function changes(at: any): (any, any)
	local things, hands
	for id in at.book.things do
		local one = thingOf(at, id)
		local text = sign(one)
		if at.told[id] ~= text then
			at.told[id] = text
			things = things or {}
			things[id] = one
		end
	end
	local text = ""
	local now = {}
	for user, lights in at.book.hands do
		now["u" .. user] = lights
	end
	local names = {}
	for user in now do
		table.insert(names, user)
	end
	table.sort(names)
	for _, user in names do
		text ..= user .. "=" .. now[user] .. " "
	end
	if text ~= at.hands then
		at.hands, hands = text, now
	end
	return things, hands
end

local function look(player: any, args: any): any
	local at = live[args.user]
	if not at or not at.play then
		return { night = false }
	end
	local x, z = inside(at, player)
	if not x or not z or x * x + z * z > Config.SEES ^ 2 then
		return { night = false }
	end
	at.knows[player] = true
	local things, crowd, hands = {}, {}, {}
	for id, thing in at.book.things do
		local one = thingOf(at, id)
		one.x, one.z = at.field.places[id].x, at.field.places[id].z
		one.act, one.natural, one.cap = at.field.acts[id], thing.natural, thing.cap
		one.recipe = at.field.lent[id] and at.field.lent[id].recipe or nil
		things[id] = one
	end
	for who, one in at.play.crowd do
		table.insert(crowd, {
			who = who,
			kind = one.kind.id,
			size = one.size,
			way = one.way,
			trick = one.trick,
			x = one.x,
			z = one.z,
		})
	end
	for user, lights in at.book.hands do
		hands["u" .. user] = lights
	end
	return {
		night = at.row.night,
		t = at.play.t,
		bell = at.field.bell,
		gates = at.field.gates,
		ways = at.ways,
		things = things,
		crowd = crowd,
		hands = hands,
		ask = at.play.asks and at.play.asks[1] or false,
	}
end

-- ─── The night ───────────────────────────────────────────────────────────────────────

local function close(at: any)
	live[at.row.user] = nil
	for player in at.riders do
		into(player, false)
	end
	if ctx:IsReady(at.owner) then
		Home:Hush(at.owner, false)
	end
	ctx:Global().open[name(at.row.user)] = nil
	ctx:DirtyGlobal("open", name(at.row.user))
end

-- Bit by bit, a piece in each step of the server: laying the ways takes a phone's whole frame and more.
local function make(at: any)
	local guests = 0
	for player in at.riders do
		guests += if player ~= at.owner then 1 else 0
	end
	local save, plan = ctx:Section(at.owner), Waves.of(at.row.night, guests)
	if at.short then -- the small bell: three waves of a night one knows
		plan.waves = { plan.waves[1], plan.waves[2], plan.waves[5] }
	end
	local field = Field.new({ pieces = Home:Pieces(at.owner), plan = plan, act = act }, coroutine.yield)
	-- The guests' light comes with them; the hill's is one more for each step of the way.
	local hands = { [at.owner.UserId] = Light.awake(Home:Lights(at.owner), 0, at.row.night) }
	for player, rider in at.riders do
		if player ~= at.owner then
			hands[player.UserId] = rider.brought
		end
	end
	local book = Light.new({ hands = hands, things = field.things })
	local play = Play.new({
		plan = plan,
		yard = field.yard,
		book = book,
		acts = field.acts,
		places = field.places,
		start = Config.TABLE,
	})
	Field.table(field, play, at.owner.UserId, save.set)
	local ways = {}
	for index, way in field.yard do
		ways[index] =
			{ small = way.small.points, large = way.large.points, knocks = way.small.knocks or false }
	end
	at.field, at.book, at.play, at.ways = field, book, play, ways
	at.row.of, at.row.till = #plan.waves, ctx:Exact() + Config.TABLE
	at.row.phase = "table"
	dirty(at)
end

-- Why there can be no night at her ranch just now, or its site.
local function ready(player: any): (any, string?)
	local site = Home:Site(player)
	if not site then
		return nil, "You have no ranch yet."
	elseif not Opening.open("night", ctx:Now(), { step = Home:Step(player) }) then
		return nil, "There is no bell here yet."
	elseif live[player.UserId] or ctx:Session(player).night then
		return nil, "It is night already."
	elseif Mount:Busy(player) then
		return nil, "Not just now."
	end
	local count = 0
	for _ in live do
		count += 1
	end
	if count >= Config.OPEN then
		return nil, "The Baron is somewhere else tonight. Try again in a minute."
	end
	return site
end

local function atBell(player: any, owner: any): boolean
	local x, z = Home:Spot(owner, Field.bell(Home:Pieces(owner)))
	return x ~= nil and Mount:Near(player, x, z, Config.REACH)
end

-- One of the two does not want to see the other (PEOPLE.md 1).
local function hidden(player: any, other: any): boolean
	local Hud = ctx:GetSystem("Hud")
	return Hud ~= nil and Hud:Hidden(player, other)
end

-- Friends who have won enough hear the bell. Asking Roblox takes a moment.
local function call(owner: any)
	ctx.Services.Spawn(function()
		for _, other in ctx:Players() do
			if
				other ~= owner
				and ctx:IsReady(other)
				and ctx:Section(other).best >= Config.CALLED
				and not hidden(other, owner)
				and ctx.Services.Players.IsFriendsWith(other, owner.UserId)
				and ctx:IsReady(other)
				and not ctx:Session(other).night
			then
				ctx.Net:Fire(other, "Calls", { user = owner.UserId })
			end
		end
	end)
end

local function begin(player: any, site: any, night: number, short: boolean): any
	local save = ctx:Section(player)
	local plan = Waves.of(night)
	local row = {
		user = player.UserId,
		site = site.id,
		x = site.x,
		z = site.z,
		night = night,
		traits = plan.traits,
		machine = plan.machine.id,
		phase = "table",
		wave = 0,
		of = 5,
		till = ctx:Exact() + Config.TABLE + 1,
		won = false,
	}
	local at: any = {
		row = row,
		owner = player,
		frame = HomeRules.frame(site),
		short = short,
		riders = {},
		asking = {},
		knows = {},
		told = {},
		paid = {},
		laughs = {},
		had = {}, -- [user id] = { wave, stars }: what the wave she is in is worth to her
		next = 0,
		parcels = 0,
	}
	live[player.UserId], asks[player] = at, nil
	ctx:Global().open[name(player.UserId)] = row
	Home:Hush(player, true)
	join(at, player)
	riders(at, 0)
	at.making = coroutine.create(make)
	save.count += 1
	ctx:Dirty(player, "count")
	dirty(at)
	ctx.Bus:Publish("Rang", player, { night = night })
	call(player)
	return { night = night }
end

local function ring(player: any, args: any): any
	local site, why = ready(player)
	if not site then
		ctx:Fail(why)
	elseif not atBell(player, player) then
		ctx:Fail("Come to the bell.")
	end
	local best = ctx:Section(player).best
	local night = best + 1
	if args.bell == 0 then
		night = math.max(best, 1)
	elseif args.bell == 2 then
		night = best + Config.AHEAD
	end
	return begin(player, site, night, args.bell == 0 and night > 1)
end

-- ─── At somebody else's bell ─────────────────────────────────────────────────────────

local function ownDay(player: any): number
	return Calendar.day(ctx:Now()) - Calendar.day(ctx:Meta(player).created)
end

-- May she ask at all? Whoever is refused here is told nothing, and it costs nobody her quiet time.
local function may(player: any, owner: any): boolean
	local no, Folk = (noes[owner] or {})[player.UserId], ctx:GetSystem("Folk")
	if hidden(player, owner) or no and no.day == Calendar.day(ctx:Now()) and no.n >= Config.NOES then
		return false
	end
	return Folk == nil or Folk:MayAsk(player, owner) == true -- her setting, the first day, the hammer in her hand
end

local function knock(player: any, args: any): any
	local owner, now = ctx:PlayerByUserId(args.user), ctx:Now()
	if not owner or owner == player or not ctx:IsReady(owner) then
		ctx:Fail("Nobody is at home here.")
	end
	local function check()
		if not ctx:IsReady(owner) or not ctx:IsReady(player) then
			ctx:Fail("Nobody is at home here.")
		end
		local site, why = ready(owner)
		if not site then
			ctx:Fail(why)
		elseif not atBell(player, owner) then
			ctx:Fail("Come to the bell.")
		elseif not Mount:Near(owner, site.x, site.z, Config.IN) then
			ctx:Fail("Nobody is at home here.")
		elseif
			ctx:Session(player).night
			or Mount:Busy(player)
			or asks[owner] and asks[owner].till > now
			or ((quiet[owner] or {})[player.UserId] or 0) > now
		then
			ctx:Fail("Not just now.")
		end
	end
	check()
	if ctx:Section(player).best < Config.CALLED then
		ctx:Fail("Win three nights at your own home first.")
	elseif ownDay(player) < Config.STRANGERS then
		if not ctx.Services.Players.IsFriendsWith(player, owner.UserId) then
			ctx:Fail("Only friends open the door to you yet.")
		end
	end
	if not may(player, owner) then
		ctx:Fail("Not just now.")
	end
	check() -- Roblox took a moment to answer
	quiet[owner] = quiet[owner] or {}
	quiet[owner][player.UserId] = now + Config.QUIET
	asks[owner] = { user = player.UserId, till = now + Config.ASK }
	ctx.Net:Fire(owner, "Knocks", { user = player.UserId, till = now + Config.ASK })
	return { till = now + Config.ASK }
end

local function answer(owner: any, args: any): any
	local ask = asks[owner]
	if not ask or ask.user ~= args.user then
		ctx:Fail("Not just now.")
	end
	asks[owner] = nil
	local guest = ctx:PlayerByUserId(args.user)
	if not guest or not ctx:IsReady(guest) or ask.till < ctx:Now() then
		ctx:Fail("Nobody is there any more.")
	end
	if args.yes then
		local site, why = ready(owner)
		if not site then
			ctx:Fail(why)
		elseif not Mount:Near(owner, site.x, site.z, Config.IN) then
			quiet[owner][args.user] = nil -- that was no no: the guest may ask again at once
			ctx:Fail("Come home first.")
		end
		-- Whoever has come further brings a harder night along.
		local best = ctx:Section(owner).best
		begin(owner, site, best + math.clamp(ctx:Section(guest).best - best, 1, Config.AHEAD), false)
	end
	if args.yes or args.later then
		quiet[owner][args.user] = nil
	else
		local mine, today = noes[owner] or {}, Calendar.day(ctx:Now())
		noes[owner] = mine
		if not mine[args.user] or mine[args.user].day ~= today then
			mine[args.user] = { day = today, n = 0 }
		end
		mine[args.user].n += 1
	end
	ctx.Net:Fire(guest, "Answered", { user = owner.UserId, yes = args.yes })
	return {}
end

-- A night won together hangs on both walls.
local function hang(player: any, user: number, night: number)
	local save = ctx:Section(player)
	save.wall = save.wall or {}
	table.insert(save.wall, 1, { user = user, night = night })
	save.wall[Config.WALL + 1] = nil
	ctx:Dirty(player, "wall")
end

-- Has she saved this home for the first time?
local function saved(player: any, row: any): boolean
	local save, key, count = ctx:Section(player), tostring(row.user), 0
	save.homes = save.homes or {}
	for _ in save.homes do
		count += 1
	end
	local new = save.homes[key] == nil
	if new and count >= Config.HOMES then
		return false
	end
	save.homes[key] = math.max(save.homes[key] or 0, row.night)
	ctx:Dirty(player, "homes")
	return new
end

-- What this wave is worth to her. From the first question on it is one of the waves of her day: a parcel out of it counts like its end.
local function worth(at: any, player: any): number
	local had = at.had[player.UserId]
	if not had or had.wave ~= at.row.wave then
		had = { wave = at.row.wave, stars = Pay.wave(ctx:Section(player).pay, day(), true) }
		at.had[player.UserId] = had
		ctx:Dirty(player, "pay")
	end
	return had.stars
end

-- A wave is past: whoever has moved a light in it is paid.
local function paid(at: any, news: any)
	for player in at.riders do
		if news.moved[player.UserId] then
			local stars = worth(at, player)
			stars = if at.short then stars // 2 else stars
			if stars > 0 then
				Bag:Add(player, "star", "all", stars, "night")
				at.paid[player] = (at.paid[player] or 0) + stars
			end
			at.riders[player].moved = true
			ctx.Bus:Publish("Waved", player, { night = at.row.night, stars = stars })
		end
	end
end

local function dawn(at: any, over: any)
	local row = at.row
	row.phase, row.won, row.till = "dawn", over.won, ctx:Exact() + Config.DAWN
	dirty(at)
	for player, rider in at.riders do
		local save = ctx:Section(player)
		local own, stuffs = player == at.owner, 0
		local first = own and over.won and row.night > save.best
		local new = not own and over.won and rider.moved and saved(player, row)
		if not own and over.won and rider.moved then
			hang(player, row.user, row.night)
			hang(at.owner, player.UserId, row.night)
		end
		if first then
			save.best = row.night
			ctx:Dirty(player, "best")
			stuffs = Config.STUFFS
		elseif not own and over.won and rider.moved and (new or save.helped ~= day()) then
			save.helped = day()
			ctx:Dirty(player, "helped")
			stuffs = Config.STUFFS
		end
		if stuffs > 0 then
			Bag:Add(player, "stuff", stuffOf(row), stuffs, "night")
		end
		if own then
			save.set = at.kept or save.set
			ctx:Dirty(player, "set")
		end
		ctx.Net:Fire(player, "Dawn", {
			night = row.night,
			won = over.won,
			first = first,
			waves = row.wave,
			stars = at.paid[player] or 0,
			stuffs = stuffs,
			laughs = at.laughs[player] or 0,
			home = if new then at.owner.DisplayName else nil,
		})
		if over.won then
			ctx.Bus:Publish("Won", player, { night = row.night, first = first, owner = row.user, new = new })
		end
	end
	Home:Hush(at.owner, false)
end

-- What the play says that is more than a picture.
local function matters(at: any, news: any)
	local row = at.row
	if news.what == "call" then
		if news.n == 1 then
			at.kept = Field.keep(at.field, at.book) -- the table as she has set it
			row.phase = "on"
		end
		row.wave = news.n
		dirty(at)
	elseif news.what == "wave" then
		paid(at, news)
	elseif news.what == "roll" then
		local player = news.user and ctx:PlayerByUserId(news.user)
		if player and at.riders[player] then
			local save = ctx:Section(player)
			save.laughs[news.kind] = (save.laughs[news.kind] or 0) + 1
			ctx:Dirty(player, "laughs")
			at.laughs[player] = (at.laughs[player] or 0) + 1
			ctx.Bus:Publish("Laughed", player, { kind = news.kind, trick = news.trick or false })
		end
	elseif news.what == "parcel" then
		local player = news.user and ctx:PlayerByUserId(news.user)
		if player and at.riders[player] and worth(at, player) > 0 then
			Bag:Add(player, "stuff", stuffOf(row), Config.PARCEL, "night")
		end
	elseif news.what == "over" then
		dawn(at, news)
	end
end

local function step(at: any, dt: number)
	local row = at.row
	if not ctx:IsReady(at.owner) then
		close(at)
		return
	end
	if at.making then
		local ok, why = coroutine.resume(at.making, at)
		if not ok then
			warn("[Night] " .. tostring(why))
			close(at)
			return
		elseif coroutine.status(at.making) == "dead" then
			at.making = nil
		end
		return
	end
	riders(at, dt)
	if row.phase == "dawn" then
		if ctx:Exact() >= row.till then
			close(at)
		end
		return
	end
	local list = at.play:Step(dt)
	for _, news in list do
		matters(at, news)
	end
	if not live[row.user] then
		return
	end
	local things, hands = changes(at)
	if #list > 0 or things or hands then
		tell(at, { list = list, things = things, hands = hands })
	end
	at.next -= dt
	if at.next <= 0 then
		at.next = Config.CROWD
		local data = Crowd.write(row.user, at.play)
		for player in at.knows do
			local x, z = inside(at, player)
			if not x or not z or x * x + z * z > (Config.SEES + 40) ^ 2 then
				at.knows[player] = nil
			elseif data then
				ctx.Net:Stream(player, "Crowd", data, Crowd.ROW)
			end
		end
	end
end

-- ─── Hands ───────────────────────────────────────────────────────────────────────────

local function mine(player: any, user: number): any
	local at = live[user]
	if at and at.riders[player] and not open(at, player) then
		leave(at, player)
	end
	if not at or not at.play or not at.riders[player] then
		ctx:Fail("You are not in this night.")
	end
	if player ~= at.owner then
		local x, z = inside(at, player)
		if not x or not z or x * x + z * z > Config.PUT ^ 2 then
			ctx:Fail("You are not in this night.")
		end
	end
	-- Whoever may build here may move the light of others as well. A stranger helps with her own.
	at.book:Strange(player.UserId, not Home:May(player, at.owner))
	return at
end

local function draw(player: any, args: any): any
	local at = mine(player, args.user)
	local rider, now = at.riders[player], ctx:Exact()
	if now - (rider.hand or 0) < Rules.HAND * 0.8 then
		return { why = "hand" }
	end
	rider.hand = now
	local flight, why = at.play:Draw(player.UserId, args.from, args.to, args.size)
	return if flight then { ok = true } else { why = why }
end

function Night.Init(context)
	ctx = context
	Big, Home, Mount, Bag =
		ctx:GetSystem("Big"), ctx:GetSystem("Home"), ctx:GetSystem("Mount"), ctx:GetSystem("Bag")
	ctx:Global().open = {}
	ctx.Net:Handle("Ring", ring)
	ctx.Net:Handle("Knock", knock)
	ctx.Net:Handle("Answer", answer)
	ctx.Net:Handle("Look", look)
	ctx.Net:Handle("Draw", draw)
	ctx.Net:Handle("Shrink", function(player, args)
		return { ok = mine(player, args.user).play:Shrink(player.UserId, args.id) }
	end)
	ctx.Net:Handle("Bump", function(player, args)
		local at = mine(player, args.user)
		local one = at.play.crowd[args.who]
		if args.who == 0 then
			local gate, M = at.field.gates[1], Rules.MACHINE
			one = { x = gate.x + M.x, z = gate.z + M.z }
		end
		local x, z = inside(at, player)
		if not one or not x or not z then
			return { what = false }
		end
		local size = Big:Size(Mount:Lead(player) or "")
		local reach = Config.BUMP + Table.SIZES[size + 1].studs / 2
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 > reach * reach then
			return { what = false }
		end
		if args.who == 0 then
			return { what = at.play:Poke(player.UserId, size) and "laugh" }
		end
		return { what = at.play:Bump(player.UserId, args.who, size) or false }
	end)
	ctx.Net:Handle("Stop", function(player)
		local at = live[player.UserId]
		if at and at.play and at.row.phase ~= "dawn" then
			dawn(at, { won = false })
		end
		return {}
	end)
	ctx.Bus:Subscribe("Home.Moved", function(player)
		if player and live[player.UserId] then
			close(live[player.UserId]) -- the ranch walks away under the night
		end
	end)
	-- Hiding ends a question that waits.
	ctx.Bus:Subscribe("Hud.Hid", function(row)
		for owner, ask in asks do
			if
				row.on
				and (ask.user == row.by or ask.user == row.who)
				and (owner.UserId == row.by or owner.UserId == row.who)
			then
				asks[owner] = nil
			end
		end
	end)
	ctx:Every(Config.STEP, function()
		for _, at in table.clone(live) do
			step(at, Config.STEP)
		end
	end)
end

-- The sleeper with the cap of the first night (system caps) lies beside her own bell.
function Night.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps then
		Caps:Register("night", function(player)
			local x, z = Home:Spot(player, Field.bell(Home:Pieces(player)))
			return if x and z then { x = x + Config.CAP, z = z } else nil
		end)
	end
end

-- For specs: this night is won, and she has moved a light in it.
function Night._dawn(user: number, player: any)
	local at = live[user]
	at.riders[player].moved = true
	dawn(at, { won = true })
end

function Night.PlayerAdded(player)
	ctx:Session(player).night = false -- in nobody's night
end

function Night.PlayerRemoving(player)
	asks[player], quiet[player], noes[player] = nil, nil, nil
	local own = live[player.UserId]
	if own then
		close(own)
	end
	for _, at in live do
		at.knows[player] = nil
		if at.riders[player] then
			leave(at, player)
		end
	end
end

return Night

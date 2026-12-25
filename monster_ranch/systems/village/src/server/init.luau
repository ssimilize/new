--[[
	Village, server: whoever visits a ranch brings a wish, a picture over the head: make that one fit. When it fits for ten seconds it
	happens, whoever made it fit. Rows: shared/Wishes, what fits: shared/Fits. Messages: shared/Contract.luau.

	Save      asks = { [name] = { wish, g, who? | line?, stuff?, wants? = land } }     who still waits: f1 = one of the folk (Callers), g<n> = a guest of home
	          thanks = { [wish] = true }     met once           past = { wish }     the last nine, newest last
	          owed = { { what, id, n } }: presents that had no room yet, they come later
	          came = period of six hours of the last caller     visit = how many so far
	Global    wishes = { u<user id> = { [name] = { wish, g, who?, line?, stuff?, thing?, slot?, pal?, size?, wait?, since?, met? } } }
	            slot, size = this thing has to become that large; lack = so many of the lights for it she has in other things;
	            less = it has to become smaller: only friends of the house may do that; wait = only the moment is missing; since = it fits since then;
	            met = it has happened, at this time: everybody sees the joy, then the row goes
	Hears     Big.Sized (whose light it was; how large a monster was just before)

	API
	  Village:Call(player) -> name | nil       one of the folk comes now, whatever the hour (first evening, scenes)
	  Village:Asks(player) -> { [name] = row } what is wished at her ranch, as in Global
	  Village:RegisterLive(name, fn(player, live))      what only another system knows: live.up, live.land, live.seek (walk)

	The laziest cheats: making it fit from afar (Mount says where she is; big asks it), more light than was wished (the size comes from
	here), being paid twice (the ask is gone before anything is given), a size that only flashes by (ten seconds in one piece).
]]

local replicated = game:GetService("ReplicatedStorage")
local BigRules = require(replicated.Content.Big)
local Decor = require(replicated.Content.Decor)
local Foods = require(replicated.Content.Foods)
local Lands = require(replicated.Content.Lands)
local Lines = require(replicated.Content.Lines)
local Providers = require(replicated.Packages.Providers)
local HomeConfig = require(replicated.Systems.Home.Config)
local HomeRules = require(replicated.Systems.Home.Rules)
local WalkRules = require(replicated.Systems.Walk.Walk)
local Callers = require(replicated.Systems.Village.Callers)
local Config = require(replicated.Systems.Village.Config)
local Fits = require(replicated.Systems.Village.Fits)
local Wishes = require(replicated.Systems.Village.Wishes)

local Village = {
	Name = "Village",
	Dependencies = { "Big", "Home", "Bag", "Mount", "Friends" },
	OptionalDependencies = { "Work", "Walk" },
	Profile = {
		Version = 1,
		Default = function()
			return { asks = {}, thanks = {}, past = {}, came = 0, visit = 0, owed = {} }
		end,
	},
}

local ctx: any
local Big: any, Home: any, Bag: any, Mount: any, Friends: any
local moments = Providers.new("Village.Live")
local grown: { [string]: any } = {} -- [key of a monster] = { was, at }: what it was a moment ago
local hands: { [number]: { [string]: number } } = {} -- [owner][name] = who gave the light
local TURNS = 10 -- so many steps share the look at all ranches
local KEEPS = 5
local kept: { [any]: any } = {} -- see keeps
local due: { [any]: number } = {} -- when the look at her ranch is next
local lent: { [number]: { [string]: { n: number, till: number, key: string, size: number } } } = {} -- [who has them][why]: lights of a neighbour, for a wish
local stuck: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- whose ranch could not be looked at: said once
local FOLK = "f1"
local NAMES = { "stuff", "treat", "star", "thing", "seed" }

local function key(player: any): string
	return "u" .. player.UserId
end

local function ranch(player: any): any
	return ctx:Global().wishes[key(player)]
end

-- ─── What only the moment knows ──────────────────────────────────────────────────────

local function near(owner: any): { any }
	local x, z = Home:Spot(owner, 0, 0) -- where the ranch is just now
	local list = {}
	for _, player in ctx:Players() do
		local at = x and Mount:Where(player)
		if at and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= Config.REACH ^ 2 then
			table.insert(list, { player = player, at = at })
		end
	end
	return list
end

-- What seldom changes about a ranch and takes long to count: her monsters, what they work at, the lights of the home. Kept until
-- something happens to it (Init: `stale`), and never for more than KEEPS seconds: what nobody announces is seen then.
local function keeps(owner: any, now: number, home: boolean): any
	local old = kept[owner]
	if old and old.home == home and now < old.till then
		return old
	end
	local pals, seen = {}, {}
	local function add(id: string)
		local body = "m_" .. owner.UserId .. "_" .. string.sub(id, 2)
		if not seen[body] then
			seen[body] = true
			table.insert(pals, { id = id, body = body, size = Big:Size(body) })
		end
	end
	if home then
		for _, id in Friends:Team(owner) do
			add(id)
		end
	end
	for id in Home:Pals(owner) do
		add(id)
	end
	table.sort(pals, function(a, b)
		return if #a.id ~= #b.id then #a.id < #b.id else a.id < b.id
	end)
	local Work = ctx:GetSystem("Work")
	local works = {}
	if Work then
		for _, piece in Home:Pieces(owner) do
			local place = string.match(piece.recipe, "^work_(.+)$")
			if place and Work:Works(owner, place) then
				works[piece.recipe] = true
			end
		end
	end
	local row = { till = now + KEEPS, home = home, pals = pals, works = works, lights = Home:Lights(owner) }
	kept[owner] = row
	return row
end

local function lives(owner: any, now: number): any
	local here, home, looks = near(owner), false, 0
	for _, one in here do
		looks += if Mount:Lead(one.player) then 2 else 1 -- her monster looks too
		home = home or one.player == owner
	end
	local row = keeps(owner, now, home)
	for _, pal in row.pals do
		local before = grown[pal.body]
		pal.was = if before and now - before.at <= Config.WAS then before.was else nil
	end
	local count = 0
	for _ in ctx:Section(owner).asks do
		count += 1
	end
	local live: any = { pals = row.pals, guests = count, looks = looks, works = row.works, here = here }
	-- Nobody asks for more than she can make with all her lights, wherever they are just now.
	live.hand = Big:Pool(owner)
	live.lights = row.lights + live.hand
	live.may = function(slot, size)
		local seen = Big:Look(HomeRules.key(owner.UserId, slot), owner)
		return seen ~= nil
			and size <= seen.cap
			and BigRules.cost(size) - BigRules.cost(seen.natural) <= live.lights
	end
	-- The one underneath: on his feet with her on his back, or asleep in some land.
	local Walk = ctx:GetSystem("Walk")
	if Walk then
		local row = Walk:Row(owner)
		local walking = row and WalkRules.up(row, now)
		live.up = walking and table.find(Walk:On(owner), owner) ~= nil
		live.land = if walking then nil else Walk:Land(owner)
	end
	moments:List(owner, live)
	return live
end

-- Does everybody look away from this thing? Whoever is not there does not peep.
local function turned(owner: any, slot: string?, here: { any }): boolean
	local piece = slot and Home:Pieces(owner)[slot]
	if not piece then
		return false
	end
	local x, z = Home:Spot(owner, piece.x, piece.z)
	for _, one in here do
		local r = one.at.r or 0
		if (x - one.at.x) * -math.sin(r) + (z - one.at.z) * -math.cos(r) > 0 then
			return false
		end
	end
	return true
end

-- ─── Who comes ───────────────────────────────────────────────────────────────────────

local function choose(player: any, name: string, g: number, first: string?): string?
	local save = ctx:Section(player)
	local pieces, live = Home:Pieces(player), lives(player, ctx:Exact())
	local function good(wish: string): boolean
		return not Config.SOON[wish]
			and not (Config.RIDES[wish] and (not live.land or Home:Giant(player) < 3))
	end
	if first and not table.find(save.past, first) then
		local answer = Fits.now(first, g, pieces, live)
		if answer and not answer.met then
			return first
		end
	end
	-- What cannot happen yet is passed over; the next number is another wish.
	for try = 0, 5 do
		local index = if name == FOLK then save.visit + try else (tonumber(string.sub(name, 2)) or 1) + try
		local wish = Fits.pick(player.UserId, save.visit + try * 97, index, g, pieces, live, save.past)
		if wish and good(wish) then
			return wish
		end
	end
	return nil
end

-- Which land it would like to see: an open one in which he does not lie now.
local function elsewhere(player: any, wish: string): string?
	local Walk = ctx:GetSystem("Walk")
	if Wishes.ById[wish].live ~= "land" or not Walk then
		return nil
	end
	local list = {}
	for _, land in Lands.List do
		if Lands.open(land.id) and land.id ~= Walk:Land(player) then
			table.insert(list, land.id)
		end
	end
	return list[ctx:Section(player).visit % math.max(1, #list) + 1]
end

local function ask(player: any, name: string, row: any)
	ctx:Section(player).asks[name] = row
	ctx:Dirty(player, "asks")
end

function Village:Call(player: any): string?
	local save = ctx:Section(player)
	if save.asks[FOLK] or not Home:Site(player) then
		return nil
	end
	local caller = Callers.pick(player.UserId, save.visit + 1)
	local wish = choose(player, FOLK, 0, caller.first)
	if not wish then
		return nil
	end
	save.visit += 1
	save.came = ctx:Now() // (Config.EVERY * 3600)
	ctx:Dirty(player, "visit")
	ctx:Dirty(player, "came")
	ask(player, FOLK, { wish = wish, g = 0, who = caller.id, wants = elsewhere(player, wish) })
	return FOLK
end

-- The guests of home each bring one; whoever has gone takes it along.
local function guests(player: any)
	local save, there = ctx:Section(player), Home:Guests(player)
	for name, row in table.clone(save.asks) do
		if name ~= FOLK and (not there[name] or there[name].line ~= row.line) then
			save.asks[name] = nil
			ctx:Dirty(player, "asks")
		end
	end
	for name, guest in there do
		if not save.asks[name] and not guest.wished then
			local wish = choose(player, name, guest.body or 0)
			if wish then
				ask(player, name, {
					wish = wish,
					g = guest.body or 0,
					line = guest.line,
					stuff = guest.stuff,
					wants = elsewhere(player, wish),
				})
			end
		end
	end
end

-- ─── It fits ─────────────────────────────────────────────────────────────────────────

-- What had no room in the bag. Nothing that was given is ever eaten: a thing goes to the ranch, the rest waits here.
local function owe(player: any, what: string, id: string, n: number)
	local save = ctx:Section(player)
	save.owed = save.owed or {}
	while what == "thing" and id ~= HomeConfig.SEED.id and n > 0 and Home:Add(player, id, 0, -20) do
		n -= 1
	end
	if n <= 0 then
		return
	end
	for _, row in save.owed do
		if row.what == what and row.id == id then
			row.n += n
			n = 0
		end
	end
	if n > 0 then
		table.insert(save.owed, { what = what, id = id, n = n })
	end
	ctx:Dirty(player, "owed")
end

local function late(player: any)
	local owed = ctx:Section(player).owed or {}
	for index = #owed, 1, -1 do
		local row = owed[index]
		local got = Bag:Add(player, row.what, row.id, row.n, "wish")
		row.n -= got
		if row.n <= 0 then
			table.remove(owed, index)
		end
		if got > 0 then
			ctx:Dirty(player, "owed")
		end
	end
end

local function pay(player: any, gives: { [string]: number }, world: string): { [string]: number }
	local got = {}
	for _, kind in NAMES do
		local n = gives[kind]
		if n then
			local id, what = "all", kind
			if kind == "stuff" then
				id = Lands.ById[world].stuff
			elseif kind == "treat" then
				for _, food in Foods.List do
					if food.world == world then
						id = food.id
						break
					end
				end
			elseif kind == "thing" then
				id = Decor.Season[(ctx:Section(player).visit * 7 + player.UserId) % #Decor.Season + 1].id
			elseif kind == "seed" then
				what, id = "thing", HomeConfig.SEED.id
			end
			got[kind] = n -- it is hers, also when it comes later
			local more = n - Bag:Add(player, what, id, n, "wish")
			if more > 0 then
				owe(player, what, id, more)
			end
		end
	end
	return got
end

-- So many lights are missing in the hand of `player` for this thing of `owner`: they lie in other things just now.
local function lacks(player: any, owner: any, slot: string, size: number): number?
	local id = HomeRules.key(owner.UserId, slot)
	local seen = Big:Look(id, player)
	if not seen then
		return nil
	end
	local function price(of: number): number
		return math.max(0, BigRules.cost(of) - BigRules.cost(seen.natural))
	end
	local own = if seen.may then math.max(Big:Free(owner, "home"), 0) else 0
	local n = price(size) - price(Big:Size(id)) - own - math.max(Big:Free(player), 0)
	return if n > 0 then n else nil
end

local function back(player: any, why: string)
	local mine = lent[player.UserId]
	local row = mine and mine[why]
	if row then
		mine[why] = nil
		if row.till > ctx:Exact() then
			ctx.Net:Fire(player, "Lent", { n = -row.n })
			Big:Shine(player, 0, why)
		end
	end
end

local function met(owner: any, name: string, row: any, seen: any)
	local save, wish = ctx:Section(owner), Wishes.ById[row.wish]
	-- Gone before anything is given.
	save.asks[name] = nil
	local first = not save.thanks[row.wish]
	save.thanks[row.wish] = true
	table.insert(save.past, row.wish)
	while #save.past > Config.PAST do
		table.remove(save.past, 1)
	end
	for _, path in { "asks", "thanks", "past" } do
		ctx:Dirty(owner, path)
	end
	seen.met, seen.wait, seen.size = ctx:Exact(), nil, nil
	ctx:DirtyGlobal("wishes", key(owner), name)

	local world = if row.line then Lines.ById[row.line].world else "toon"
	local leaves = Wishes.leaves(wish, first)
	local by = hands[owner.UserId] and hands[owner.UserId][name]
	local helper = by and ctx:PlayerByUserId(by)
	if hands[owner.UserId] then
		hands[owner.UserId][name] = nil
	end
	if leaves.photo then
		Friends:Remember(owner, "photo")
	end
	if row.line then
		Home:Wished(owner, name) -- one wish a visit
		for _ = 1, 1 + (leaves.like or 0) do
			if Home:Guests(owner)[name] then -- the third time it stays, and is no guest any more
				Home:Like(owner, name)
			end
		end
	end
	ctx.Net:Fire(owner, "Fitted", {
		user = owner.UserId,
		name = name,
		wish = row.wish,
		first = first,
		gives = pay(owner, leaves, world),
		helped = false,
	})
	ctx.Bus:Publish(
		"Fitted",
		owner,
		{ owner = owner.UserId, by = by or false, wish = row.wish, first = first }
	)
	-- What a neighbour has lent flies home: first out of the thing, then out of the hand.
	local loan = "wish_" .. owner.UserId .. "_" .. name
	for _, player in { owner, helper or owner } do
		if lent[player.UserId] and lent[player.UserId][loan] then
			if seen.slot then
				Big:GiveBack(player, HomeRules.key(owner.UserId, seen.slot))
			end
			back(player, loan)
		end
	end
	if helper and helper ~= owner then
		if seen.slot then
			Big:GiveBack(helper, HomeRules.key(owner.UserId, seen.slot))
		end
		ctx.Net:Fire(helper, "Fitted", {
			user = owner.UserId,
			name = name,
			wish = row.wish,
			first = first,
			gives = pay(helper, Config.HELPER, world),
			helped = true,
		})
		ctx.Bus:Publish("Fitted", helper, { owner = owner.UserId, by = by, wish = row.wish, first = first })
	end
end

local function put(owner: any, name: string, row: any)
	local all = ctx:Global().wishes
	all[key(owner)] = all[key(owner)] or {}
	local was = all[key(owner)][name]
	if was then
		local same = true
		for _, field in
			{
				"wish",
				"g",
				"who",
				"line",
				"thing",
				"slot",
				"pal",
				"size",
				"lack",
				"less",
				"wait",
				"since",
				"wants",
			}
		do
			same = same and was[field] == row[field]
		end
		if same then
			return was
		end
	end
	all[key(owner)][name] = row
	ctx:DirtyGlobal("wishes", key(owner), name)
	return row
end

local function look(owner: any)
	local now, save = ctx:Exact(), ctx:Section(owner)
	local shown = ranch(owner)
	for name, row in shown or {} do
		if row.met and now - row.met > Config.JOY or not row.met and not save.asks[name] then
			shown[name] = nil
			ctx:DirtyGlobal("wishes", key(owner), name)
		end
	end
	if next(save.asks) == nil then
		return
	end
	local live, pieces = lives(owner, now), Home:Pieces(owner)
	for name, ask in table.clone(save.asks) do
		local was = shown and shown[name]
		if was and was.met then
			continue -- the one before is still glad
		end
		live.wants = ask.wants
		local answer: any = Fits.now(ask.wish, ask.g, pieces, live)
		if not answer and not Fits.fair(ask.wish, ask.g, live) then
			-- She has fewer lights than when it was asked: it thinks of something else.
			local other = choose(owner, name, ask.g)
			if not other and not Wishes.ById[ask.wish] then
				save.asks[name] = nil -- it is not in the game any more, and just now nothing else comes to its mind
				ctx:Dirty(owner, "asks")
				continue
			end
			if other then
				ask.wish, ask.wants = other, elsewhere(owner, other)
				ctx:Dirty(owner, "asks")
				live.wants = ask.wants
				answer = Fits.now(other, ask.g, pieces, live)
			end
		end
		if answer and answer.wait == "turn" and turned(owner, answer.slot, live.here) then
			answer = { met = true, slot = answer.slot }
		end
		answer = answer or {}
		local piece = answer.slot and pieces[answer.slot]
		local seen = put(owner, name, {
			wish = ask.wish,
			g = ask.g,
			who = ask.who,
			line = ask.line,
			stuff = ask.stuff,
			wants = ask.wants,
			thing = piece and piece.recipe,
			slot = answer.slot,
			pal = answer.pal,
			size = answer.size,
			lack = answer.slot and answer.size and lacks(owner, owner, answer.slot, answer.size) or nil,
			less = answer.slot and answer.size and answer.size < Big:Size(
				HomeRules.key(owner.UserId, answer.slot)
			) or nil,
			wait = answer.wait,
			since = if answer.met then was and was.wish == ask.wish and was.since or now else nil, -- the seconds are those of this wish
		})
		if seen.since and now - seen.since >= Config.SECONDS then
			met(owner, name, ask, seen)
		end
	end
end

-- The light of somebody who passes by. Only what is wished, only as large as it was wished.
local function fit(player: any, args: any): any
	local owner = ctx:PlayerByUserId(args.user)
	local all = owner and ranch(owner)
	local row = all and all[args.name]
	if not row or row.met then
		ctx:Fail("It is not there any more.")
	elseif row.since then
		return { size = Big:Size(HomeRules.key(owner.UserId, row.slot)) } -- it fits already, somebody was quicker
	elseif not row.slot or not row.size then
		ctx:Fail("Not just now.")
	end
	-- A wish is never refused for want of light: a neighbour lends the rest, until it is met or 90 seconds are over.
	local lack = lacks(player, owner, row.slot, row.size)
	local thing = HomeRules.key(owner.UserId, row.slot)
	local undo: (() -> ())? = nil
	if lack then
		local why = "wish_" .. owner.UserId .. "_" .. args.name
		local mine = lent[player.UserId] or {}
		lent[player.UserId] = mine
		-- What was lent before for the same wish has come home by itself when its time was over.
		local before = mine[why]
		if before and before.till <= ctx:Exact() then
			before = nil
		end
		-- Never more than the thing itself costs, whatever she has done with those of a moment ago.
		local n = lack + (if before then before.n else 0)
		if before and before.key == thing then
			n = math.min(n, BigRules.cost(row.size))
		end
		mine[why] = { n = n, till = ctx:Exact() + Config.HAND + 2, key = thing, size = row.size }
		Big:Shine(player, n, why, Config.HAND + 2) -- the hand lets go of the thing first
		undo = function()
			mine[why] = before
			Big:Shine(
				player,
				if before then before.n else 0,
				why,
				if before then before.till - ctx:Exact() else nil
			)
		end
	end
	local ok, why = Big:SetSize(player, thing, row.size, true)
	if not ok then
		if undo then
			undo() -- nobody is lent anything for what does not happen, from afar for example
		end
		ctx:Fail(why or "Not just now.")
	elseif undo then
		ctx.Net:Fire(player, "Lent", { n = lack })
	end
	if player ~= owner then
		hands[owner.UserId] = hands[owner.UserId] or {}
		hands[owner.UserId][args.name] = player.UserId
	end
	look(owner)
	return { size = row.size }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Village:Asks(player: any): { [string]: any }
	return ranch(player) or {}
end

function Village:RegisterLive(name: string, fn: (any, any) -> ())
	return moments:Register(name, fn)
end

function Village.Init(context)
	ctx = context
	Big, Home, Bag = ctx:GetSystem("Big"), ctx:GetSystem("Home"), ctx:GetSystem("Bag")
	Mount, Friends = ctx:GetSystem("Mount"), ctx:GetSystem("Friends")
	ctx:Global().wishes = {}

	-- The hand of a stranger opens for the wished thing alone, and only up to the wished size.
	Home:RegisterHand("village", function(_player, owner, slot)
		for _, row in ranch(owner) or {} do
			if row.slot == slot and row.size and not row.met then
				return row.size
			end
		end
		return nil
	end)
	local function stale(player: any?)
		if player then
			kept[player] = nil
		end
	end
	for _, topic in { "Friends.Team", "Friends.Out", "Friends.Joined", "Home.Stepped" } do
		ctx.Bus:Subscribe(topic, stale)
	end
	ctx.Bus:Subscribe("Home.Changed", function(player, news)
		stale(ctx:PlayerByUserId(news.owner) or player)
	end)
	ctx.Bus:Subscribe("Big.Sized", function(player, news)
		local whose = tonumber(string.match(news.key, "^%a_(%d+)_"))
		stale(whose and ctx:PlayerByUserId(whose))
		if string.sub(news.key, 1, 2) == "m_" then
			grown[news.key] = { was = news.was, at = ctx:Exact() }
		end
		-- What was lent for a thing is for that thing: when it is made smaller again, the light flies home and is no hill for a monster.
		for borrower, mine in lent do
			for why, row in table.clone(mine) do
				local who = row.key == news.key and news.size < row.size and ctx:PlayerByUserId(borrower)
				if who then
					back(who, why)
				end
			end
		end
		-- With the ladder instead of the button: it was her light as well.
		local user, slot = HomeRules.of(news.key)
		local owner = user and ctx:PlayerByUserId(user)
		if owner and player and player ~= owner then
			for name, row in ranch(owner) or {} do
				if row.slot == slot and row.size == news.size then
					hands[user] = hands[user] or {}
					hands[user][name] = player.UserId
				end
			end
		end
	end)
	ctx.Net:Handle("Fit", fit)
	-- She wakes at home, and somebody stands at the gate.
	Home:Morning("village", function(player)
		local x, z = Home:Spot(player, Config.STAND.x, Config.STAND.z)
		return if x and ctx:Section(player).asks[FOLK] then { x = x, z = z, act = "wave" } else nil
	end)

	-- Each ranch once a second, but not all in the same step: twenty of them at once were the longest step of the server (full_server.md 1).
	-- By the clock and not by the count of steps: a server that is late looks at everybody all the same.
	local turn = 0
	ctx:Every(1 / TURNS, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			local at = due[player]
			if not at then
				turn = (turn + 1) % TURNS
				at = now + turn / TURNS
			end
			if now < at then
				due[player] = at
				continue
			end
			due[player] = at + math.floor(now - at) + 1 -- her place in the second stays hers
			if Home:Site(player) then
				-- A ranch that cannot be looked at (a save from before an update) stops nobody else's.
				local ok, why = pcall(look, player)
				if not ok and not stuck[player] then
					stuck[player] = true
					warn("[Village] " .. tostring(player.UserId) .. ": " .. tostring(why))
				end
			end
		end
	end)
	ctx:Every(15, function()
		local period = ctx:Now() // (Config.EVERY * 3600)
		for _, player in ctx:Players() do
			late(player)
			if Home:Site(player) then
				guests(player)
				if ctx:Section(player).came ~= period then
					Village:Call(player)
				end
			end
		end
		for body, row in grown do
			if ctx:Exact() - row.at > Config.WAS then
				grown[body] = nil
			end
		end
	end)
end

function Village.PlayerRemoving(player: any)
	-- Big has forgotten what was lent her, so it is forgotten here as well.
	hands[player.UserId], lent[player.UserId], due[player] = nil, nil, nil
	kept[player] = nil
	if ctx:Global().wishes[key(player)] then
		ctx:Global().wishes[key(player)] = nil
		ctx:DirtyGlobal("wishes", key(player))
	end
end

return Village

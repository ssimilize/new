--[[
	Together, server: guests on a ramp, the Great Launch, the course of the week, visits, waves and high fives.

	Save      week = { n, points, share, medal, tries, way }; chain = { n, best }; hearts (wait for a pet);
	          stickers = { { s, u, n } }; given = { day, users }; got = { day, n }; helps, fives, great
	Session   helping = false | user; along = false | user; friends[u<id>] = { user, name, best, week, points, way }
	Global    offers[u<owner>] = { { user, name, line } }: the first one jumps next
	          great = { at, riders[u<id>] = { user, name, line, kg, state = "in" | "up" | "home" | "off", order } }
	          photo = false | { at, riders }; wall = { { user, name, value } }; tower, tag: Play.luau
	Actions, events, topics: Contract.luau          API and every rule: README.md

	Nobody can hold anybody back: a guest is one of several in a row, a rider who does not tap stays on the ground alone,
	and what a player gets for others is counted from flights the judge has seen, never from what a phone says.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local shared = replicated.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local SeesawRules = require(replicated.Systems.Seesaw.Rules)

local Play = require(script.Play)

local Together = {
	Name = "Together",
	Dependencies = { "Pets", "Worlds", "Flight", "Seesaw", "Ranch" },
	Profile = {
		Version = 1,
		Default = function()
			return {
				week = { n = 0, points = 0, share = 0, medal = 0, tries = 0, way = "" },
				chain = { n = 0, best = 0 },
				hearts = 0,
				stickers = {},
				given = { day = 0, users = {} },
				got = { day = 0, n = 0 },
				helps = 0,
				fives = 0,
				great = 0,
			}
		end,
	},
}

type Offer = { helper: any, line: string, since: number }
type Rider = {
	player: any,
	line: string,
	kg: number,
	state: string,
	order: number,
	rings: { number },
	side: any,
	metres: number,
	run: number,
}

local ctx, Pets, Worlds, Flight, Seesaw, Ranch
local play: any
local offers: { [any]: { Offer } } = {} -- by owner
local helping: { [any]: any } = {} -- helper -> owner
local thrown: { [any]: { id: number, helper: any, line: string } } = {} -- owner in the air with a guest's push
local again: { [string]: number } = {} -- "helper>owner" -> second from which she may ask again
local along: { [any]: { owner: any, since: number } } = {}
local great: { at: number, last: number, gone: boolean, riders: { [any]: Rider }, landed: number }? = nil
local trying: { [any]: number } = {} -- week of the course in the air
local fresh: { [any]: boolean } = {} -- a new best whose way may be sent
local hands: { [any]: { to: any, at: number } } = {}
local cards: { [number]: any } = {} -- of players who are here
local stale: { [any]: boolean } = {} -- card changed since it was saved
local queue: { { player: any, user: number } } = {} -- cards of friends to fetch

local function key(player): string
	return "u" .. player.UserId
end

local function here(player): boolean
	return ctx:IsReady(player)
end

local function other(player, user: number): any
	local found = ctx:PlayerByUserId(user)
	if not found or not here(found) or found == player then
		ctx:Fail("They just left.")
	end
	return found
end

local function set(player, name: string, value: any)
	ctx:Session(player)[name] = value
	ctx:DirtySession(player, name)
end

local function tellAll(name: string, payload: any, but: any?)
	for _, player in ctx:Players() do
		if player ~= but and here(player) then
			ctx.Net:Fire(player, name, payload)
		end
	end
end

-- ─── A guest on the ramp ─────────────────────────────────────────────────────────────

local function tellOffers(owner)
	local rows = {}
	for _, offer in offers[owner] or {} do
		table.insert(rows, { user = offer.helper.UserId, name = offer.helper.DisplayName, line = offer.line })
	end
	ctx:Global().offers[key(owner)] = if #rows > 0 then rows else nil
	ctx:DirtyGlobal("offers", key(owner))
	Seesaw:Refresh(owner)
end

-- The guest goes home. Harmless when there is none.
local function callBack(helper)
	local owner = helping[helper]
	if not owner then
		return
	end
	helping[helper] = nil
	local list = offers[owner] or {}
	for index, offer in list do
		if offer.helper == helper then
			table.remove(list, index)
			break
		end
	end
	if #list == 0 then
		offers[owner] = nil
	end
	if here(helper) then
		set(helper, "helping", false)
	end
	if here(owner) then
		tellOffers(owner)
	end
end

local function help(player, args)
	if not args.user then
		callBack(player)
		return
	end
	local owner = other(player, args.user)
	local line = Pets:Heaviest(player)
	if helping[player] == owner then
		return
	elseif not line then
		ctx:Fail("Hatch a pet first.")
	elseif Worlds:Highest(owner) < Config.HELP_PLACE then
		ctx:Fail("They are still getting to know their seesaw.")
	elseif Seesaw:Busy(player) then
		ctx:Fail("Land first, then help.")
	elseif (again[key(player) .. ">" .. key(owner)] or 0) > ctx:Exact() then
		ctx:Fail("They want to jump alone for a moment.")
	elseif #(offers[owner] or {}) >= Config.HELP_QUEUE then
		ctx:Fail("There is a long line already.")
	end
	callBack(player)
	offers[owner] = offers[owner] or {}
	table.insert(offers[owner], { helper = player, line = line :: string, since = ctx:Exact() })
	helping[player] = owner
	set(player, "helping", owner.UserId)
	tellOffers(owner)
end

local function decline(player, args)
	local helper = ctx:PlayerByUserId(args.user)
	if helper and helping[helper] == player then
		again[key(helper) .. ">" .. key(player)] = ctx:Exact() + Config.HELP_AGAIN
		callBack(helper)
	end
end

local function pay(helper, stars: number, detail: any)
	local got = Pets:AddStars(
		helper,
		math.floor(Config.HELP_SHARE * stars * Worlds:StarValue(helper, Worlds:Highest(helper)) + 1e-6),
		"help"
	)
	local save = ctx:Section(helper)
	save.helps += 1
	ctx:Dirty(helper, "helps")
	detail.stars, detail.mine = got, true
	ctx.Net:Fire(helper, "Helped", detail)
	ctx.Bus:Publish("Helped", helper, { owner = detail.user, stars = got })
	ctx:RequestSave(helper)
	return got
end

local function launched(player, launch)
	if launch.by ~= "great" then
		callBack(player) -- her giant is needed at home
	end
	if launch.by ~= "jump" then
		return
	end
	for _, jumper in launch.jumpers do
		if jumper.guest then
			for _, offer in offers[player] or {} do
				if offer.line == jumper.line and offer.helper.DisplayName == jumper.guest then
					thrown[player] = { id = launch.id, helper = offer.helper, line = offer.line }
					callBack(offer.helper)
					break
				end
			end
		end
	end
end

local function helped(player, result)
	local row = thrown[player]
	if not row or row.id ~= result.id then
		return
	end
	thrown[player] = nil
	if here(row.helper) then
		pay(row.helper, result.caught, {
			user = player.UserId,
			name = player.DisplayName,
			line = row.line,
			metres = result.metres,
		})
	end
	if not result.left then
		ctx.Net:Fire(player, "Helped", {
			user = row.helper.UserId,
			name = row.helper.DisplayName,
			line = row.line,
			metres = result.metres,
			stars = result.stars,
			mine = false,
		})
	end
end

-- ─── The Great Launch ────────────────────────────────────────────────────────────────

local function tellRider(player, rider: Rider?)
	local list = ctx:Global().great.riders
	if rider then
		if rider.state == "in" then
			local line, kg = Pets:Heaviest(player)
			rider.line, rider.kg = line :: string, kg
		end
		list[key(player)] = {
			user = player.UserId,
			name = player.DisplayName,
			line = rider.line,
			kg = rider.kg,
			state = rider.state,
			order = rider.order,
		}
	else
		list[key(player)] = nil
	end
	ctx:DirtyGlobal("great", "riders", key(player))
end

local function tellGreat(at: number)
	ctx:Global().great = { at = at, riders = {} }
	ctx:DirtyGlobal("great")
end

local function join(player, args)
	local now = ctx:Exact()
	local run = great
	if args.off then
		if run and not run.gone and run.riders[player] then
			run.riders[player] = nil
			tellRider(player, nil)
		end
		return { at = Rules.great(now) }
	end
	if run and run.gone then
		ctx:Fail("They are in the air. The next one is yours!")
	elseif not Rules.joining(now) then
		ctx:Fail("The pad opens shortly before the launch.")
	elseif not Pets:Heaviest(player) then
		ctx:Fail("Hatch a pet first.")
	elseif Worlds:Highest(player) < Config.GREAT_PLACE then
		ctx:Fail("Fly to the second world first.")
	end
	local at = Rules.great(now)
	if not run then
		run = { at = at, last = 0, gone = false, riders = {}, landed = 0 }
		great = run
		tellGreat(at)
	end
	if not run.riders[player] then
		run.riders[player] = {
			player = player,
			line = "",
			kg = 0,
			state = "in",
			order = 0,
			rings = {},
			side = false,
			metres = 0,
			run = 0,
		}
		tellRider(player, run.riders[player])
	end
	return { at = run.at }
end

-- Everybody's giants, the lightest first, so it gets louder and louder.
local function giants(run): { any }
	local rows = {}
	for player in run.riders do
		local line, kg = Pets:Heaviest(player)
		table.insert(rows, { player = player, line = line, kg = kg, fall = Lines.ById[line :: string].fall })
	end
	table.sort(rows, function(a, b)
		return if a.kg ~= b.kg then a.kg < b.kg else a.player.UserId < b.player.UserId
	end)
	return rows
end

local function go()
	local run = great :: any
	run.gone = true
	-- Who is somewhere else in this second stays here; the giants of the others do not wait.
	for player in table.clone(run.riders) do
		if not here(player) or not Flight:Clear(player) or Seesaw:Busy(player) then
			run.riders[player] = nil
			if here(player) then
				tellRider(player, nil)
			end
		end
	end
	local rows, shown, falls = giants(run), {}, {}
	for index, row in rows do
		falls[index] = row.fall
		shown[index] =
			{ user = row.player.UserId, name = row.player.DisplayName, line = row.line, kg = row.kg }
	end
	if #rows == 0 then
		great = nil
		tellGreat(0)
		return
	end
	run.last = SeesawRules.timetable(falls).last
	local seed = Rules.greatSeed(run.at)
	for _, me in rows do
		local jumpers = {}
		for index, row in rows do
			jumpers[index] = {
				line = row.line,
				fall = row.fall,
				kg = row.kg,
				guest = if row == me then nil else row.player.DisplayName,
			}
		end
		local launch = Seesaw:Launch(me.player, {
			by = "great",
			jumpers = jumpers,
			crew = table.clone(Pets:Team(me.player).fly),
			ruler = Rules.greatRuler(Worlds:Best(me.player)),
			flight = {
				seed = seed,
				factor = Config.GREAT_STARS,
				opens = false,
				seconds = { climb = Config.GREAT_CLIMB },
			},
		})
		if launch then
			ctx.Net:Fire(me.player, "Go", { launch = launch, riders = shown, at = run.at })
		end
	end
end

-- Everybody is home: the last one is cheered the loudest, and there is a picture of all of them.
local function over()
	local run = great :: any
	great = nil
	local rows, last = {}, nil
	for player, rider in run.riders do
		if rider.state == "home" then
			table.insert(rows, rider)
			if here(player) and (not last or rider.order > last.order) then
				last = rider
			end
		elseif here(player) then
			tellRider(player, nil)
		end
	end
	if not last then
		tellGreat(0)
		return
	end
	table.sort(rows, function(a, b)
		return a.order < b.order
	end)
	local photo = {}
	for index, rider in rows do
		photo[index] = {
			user = rider.player.UserId,
			name = rider.player.DisplayName,
			line = rider.line,
			kg = rider.kg,
			metres = rider.metres,
			run = rider.run,
		}
	end
	ctx:Global().photo = { at = run.at, riders = photo }
	ctx:DirtyGlobal("photo")
	tellAll("Cheer", { user = last.player.UserId, name = last.player.DisplayName, riders = #rows })
	for _, rider in rows do
		if here(rider.player) then
			ctx.Bus:Publish("GreatOver", rider.player, {
				riders = #rows,
				order = rider.order,
				last = rider == last,
			})
		end
	end
	tellGreat(0)
end

local function greatHome(player, result)
	local run = great
	local rider = run and run.riders[player]
	if not run or not rider or rider.state ~= "up" then
		return
	end
	run.landed += 1
	rider.state, rider.order = "home", run.landed
	rider.metres, rider.run = math.floor(result.metres), result.run
	tellRider(player, rider)

	-- A ring that somebody else passed at the same moment. Never more than the judge has seen of this flight.
	local others = {}
	for mate, row in run.riders do
		if mate ~= player then
			table.insert(others, row.rings)
		end
	end
	local rings = math.min(Rules.together(rider.rings, others), result.rings, Config.RINGS)
	local more = Pets:AddStars(player, math.floor(result.stars * Config.RING_SHARE * rings), "together")
	local save = ctx:Section(player)
	save.great += 1
	ctx:Dirty(player, "great")
	if not result.left then
		ctx.Net:Fire(player, "Together", { rings = rings, stars = more })
	end
end

local function side(player, args)
	local rider = great and great.riders[player]
	if not rider or rider.state ~= "up" then
		return
	end
	rider.side = { t = args.t, x = args.x, y = args.y }
	for _, at in args.rings or {} do
		if #rider.rings < 60 then
			table.insert(rider.rings, at)
		end
	end
end

local function tellSides()
	if not great or not great.gone then
		return
	end
	local all, count = {}, 0
	for player, rider in great.riders do
		if rider.side then
			all[key(player)] = rider.side
			rider.side = false
			count += 1
		end
	end
	if count == 0 then
		return
	end
	for player, rider in great.riders do
		if rider.state == "up" and here(player) and (count > 1 or not all[key(player)]) then
			ctx.Net:Fire(player, "Sides", all)
		end
	end
end

local function watchGreat()
	local run, now = great, ctx:Exact()
	if not run then
		return
	elseif not run.gone then
		if now >= run.at then
			go()
		end
		return
	end
	local waiting = 0
	for _, rider in run.riders do
		if rider.state == "in" and now > run.at + run.last + Config.GREAT_WAIT then
			rider.state = "off"
		end
		if rider.state == "in" or rider.state == "up" then
			waiting += 1
		end
	end
	if waiting == 0 or now > run.at + Config.GREAT_LONGEST then
		over()
	end
end

-- ─── The course of the week ──────────────────────────────────────────────────────────

local function weekOf(player): any
	local save, n = ctx:Section(player), Rules.week(ctx:Now())
	if save.week.n ~= n then
		save.week = { n = n, points = 0, share = 0, medal = 0, tries = 0, way = "" }
		ctx:Dirty(player, "week")
	end
	return save.week
end

local function touchCard(player)
	stale[player] = true
end

local function course(player)
	if Worlds:Highest(player) < Config.WEEK_PLACE then
		ctx:Fail("The course waits for you in the fourth world.")
	elseif not Flight:Clear(player) then
		ctx:Fail("You are still in the air.")
	elseif Seesaw:Busy(player) then
		ctx:Fail("They are already on their way.")
	end
	local week = weekOf(player)
	local now = Rules.course(week.n)
	local plan, why = Flight:Fly(player, {
		by = "weekly",
		base = now.base,
		id = Flight:Spend(player).id,
		seed = now.seed,
		crew = now.crew,
		shine = {},
		opens = false,
		egg = false,
		pay = 0,
		seconds = { climb = Config.WEEK_CLIMB, top = Config.WEEK_TOP, dive = Config.WEEK_DIVE },
	})
	if not plan then
		ctx:Fail(why)
	end
	callBack(player)
	trying[player] = week.n
	fresh[player] = nil
	week.tries += 1
	ctx:Dirty(player, "week", "tries")
	return { week = week.n, plan = plan }
end

local function courseHome(player, result)
	local n = trying[player]
	trying[player] = nil
	local week = weekOf(player)
	if n ~= week.n then
		return -- it began on Saturday at 14:59
	end
	local share = if result.of > 0 then math.min(1, result.caught / result.of) else 0
	local points = result.caught + result.rings
	local medal = Rules.medal(share)
	local best, new = points > week.points, math.max(0, medal - week.medal)
	if best then
		week.points = points
		fresh[player] = true
		touchCard(player)
		local board = "course_" .. n
		ctx.Services.Spawn(function()
			ctx.Services.Leaderboards.Submit(board, player.UserId, points)
		end)
	end
	week.share, week.medal = math.max(week.share, share), math.max(week.medal, medal)
	ctx:Dirty(player, "week")
	if new > 0 then
		local save = ctx:Section(player)
		save.hearts += new
		ctx:Dirty(player, "hearts")
	end
	local detail = { week = n, points = points, share = share, medal = medal, new = new }
	ctx.Bus:Publish("CourseDone", player, table.clone(detail))
	if not result.left then
		local more: any = detail
		more.best, more.hearts = best, new
		ctx.Net:Fire(player, "CourseDone", more)
	end
	ctx:RequestSave(player)
end

local function way(player, args)
	local week = weekOf(player)
	if fresh[player] and Rules.isWay(args.way) then
		fresh[player] = nil
		week.way = args.way
		ctx:Dirty(player, "week", "way")
		touchCard(player)
	end
end

-- ─── Cards of friends, the wall ──────────────────────────────────────────────────────

local function cardOf(player): any
	local week = ctx:Section(player).week
	return {
		name = player.DisplayName,
		best = math.floor(Worlds:Best(player)),
		week = week.n,
		points = week.points,
		way = week.way,
	}
end

local function saveCard(player)
	if not stale[player] or not ctx.Services.Ranches then
		return
	end
	stale[player] = nil
	local card, user = cardOf(player), player.UserId
	cards[user] = card
	ctx.Services.Spawn(function()
		ctx.Services.Ranches.Save(user, { v = 1, together = card })
	end)
end

local function whole(value: any, most: number): number
	return if type(value) == "number" and value == value then math.clamp(math.floor(value), 0, most) else 0
end

-- What a card says is only shown, and only when it looks like one.
local function showCard(player, user: number, card: any)
	if type(card) ~= "table" or type(card.name) ~= "string" then
		return
	end
	local friends = ctx:Session(player).friends
	friends["u" .. user] = {
		user = user,
		name = string.sub(card.name, 1, 40),
		best = whole(card.best, 1e15),
		week = whole(card.week, 1e6),
		points = whole(card.points, 1e4),
		way = if Rules.isWay(card.way) then card.way else "",
	}
	ctx:DirtySession(player, "friends", "u" .. user)
end

local function askFriends(player)
	ctx.Services.Spawn(function()
		local list = ctx.Services.Players.FriendsOf(player.UserId, 200)
		if not here(player) then
			return
		end
		ctx.Rng:Shuffle(list)
		for index = 1, math.min(#list, Config.FRIEND_CARDS) do
			table.insert(queue, { player = player, user = list[index] })
		end
	end)
end

local function nextCard()
	local row = table.remove(queue, 1)
	while row and not here(row.player) do
		row = table.remove(queue, 1)
	end
	if not row then
		return
	end
	if cards[row.user] then
		showCard(row.player, row.user, cards[row.user])
	elseif ctx.Services.Ranches then
		ctx.Services.Spawn(function()
			local ok, snap = ctx.Services.Ranches.Load(row.user)
			if ok and type(snap) == "table" and here(row.player) then
				showCard(row.player, row.user, snap.together)
			end
		end)
	end
end

local function chain(player, result)
	local save, n = ctx:Section(player), Rules.week(ctx:Now())
	if save.chain.n ~= n then
		save.chain = { n = n, best = 0 }
	end
	if result.run > save.chain.best then
		save.chain.best = result.run
		ctx:Dirty(player, "chain")
		ctx.Services.Spawn(function()
			ctx.Services.Leaderboards.Submit("chain_" .. n, player.UserId, result.run)
		end)
	end
end

local function readWall()
	if #ctx:Players() == 0 then
		return
	end
	ctx.Services.Spawn(function()
		local rows = ctx.Services.Leaderboards.Top("chain_" .. Rules.week(ctx:Now()), Config.WALL)
		if not rows then
			return -- the old wall stays
		end
		local wall = {}
		for _, row in rows do
			local name = ctx.Services.Players.NameOf(row.userId)
			local player = ctx:PlayerByUserId(row.userId)
			table.insert(wall, {
				user = row.userId,
				name = if player then player.DisplayName else name or "",
				value = row.value,
			})
		end
		ctx:Global().wall = wall
		ctx:DirtyGlobal("wall")
	end)
end

-- ─── Visits ──────────────────────────────────────────────────────────────────────────

local function sticker(player, args)
	local owner = other(player, args.user)
	if not table.find(Config.STICKERS, args.sticker) then
		ctx:Fail("That sticker is not in the box.")
	elseif args.line and not Pets:Has(player, args.line) then
		ctx:Fail("Choose one of your own pets.")
	end
	local save, day = ctx:Section(player), ctx:Day()
	if save.given.day ~= day then
		save.given = { day = day, users = {} }
	end
	if table.find(save.given.users, key(owner)) then
		ctx:Fail("Your sticker for today is already here.")
	end
	table.insert(save.given.users, key(owner))
	ctx:Dirty(player, "given")
	local line = args.line or Pets:Heaviest(player)
	if line then
		Pets:AddHearts(player, line, 1)
	end

	local theirs = ctx:Section(owner)
	table.insert(theirs.stickers, { s = args.sticker, u = player.UserId, n = player.DisplayName })
	while #theirs.stickers > Config.STICKERS_KEPT do
		table.remove(theirs.stickers, 1)
	end
	ctx:Dirty(owner, "stickers")
	if theirs.got.day ~= day then
		theirs.got = { day = day, n = 0 }
	end
	local heart = theirs.got.n < Config.HEARTS_A_DAY
	if heart then
		theirs.got.n += 1
		theirs.hearts += 1
		ctx:Dirty(owner, "hearts")
	end
	ctx.Net:Fire(owner, "Stuck", {
		user = player.UserId,
		name = player.DisplayName,
		sticker = args.sticker,
		heart = heart,
	})
	ctx.Bus:Publish("StickerLeft", player, { owner = owner.UserId, sticker = args.sticker })
	ctx:RequestSave(player)
	ctx:RequestSave(owner)
	return { line = line }
end

local function heart(player, args)
	local save = ctx:Section(player)
	if save.hearts < 1 then
		ctx:Fail("No hearts are waiting right now.")
	elseif not Pets:Has(player, args.line) then
		ctx:Fail("Choose one of your own pets.")
	end
	save.hearts -= 1
	ctx:Dirty(player, "hearts")
	Pets:AddHearts(player, args.line, 1)
	ctx:RequestSave(player)
	return { hearts = save.hearts }
end

function Together:Hearts(player): number
	local save = ctx:Section(player)
	return if save then save.hearts else 0
end

local function stay(player)
	if along[player] then
		along[player] = nil
		if here(player) then
			set(player, "along", false)
		end
	end
end

local function ride(player, args)
	if not args.user then
		stay(player)
		return
	end
	local owner = other(player, args.user)
	if Seesaw:Busy(player) then
		ctx:Fail("You are still in the air.")
	end
	along[player] = { owner = owner, since = ctx:Exact() }
	set(player, "along", owner.UserId)
end

-- The owner is away: whoever wanted to come is thrown just as high, on a sky of their own.
local function started(player, flight)
	local run = great
	local rider = run and run.riders[player]
	if flight.by == "great" and rider then
		rider.state = "up"
		tellRider(player, rider)
	elseif rider and run and not run.gone then
		run.riders[player] = nil
		tellRider(player, nil)
	end
	if flight.by ~= "along" then
		stay(player)
	end
	if flight.by ~= "jump" then
		return
	end
	for visitor, row in table.clone(along) do
		if row.owner == player then
			stay(visitor)
			if here(visitor) and not Seesaw:Busy(visitor) then
				callBack(visitor)
				local plan = Flight:Fly(visitor, {
					by = "along",
					base = flight.base,
					opens = false,
					egg = false,
					pay = 0,
				})
				if plan then
					ctx.Net:Fire(visitor, "Aboard", { user = player.UserId, plan = plan })
				end
			end
		end
	end
end

local function alongHome(player, result)
	local stars = math.floor(
		Config.HELP_SHARE * result.caught * Worlds:StarValue(player, Worlds:Highest(player)) + 1e-6
	)
	Pets:AddStars(player, stars, "along")
end

-- ─── Hello ───────────────────────────────────────────────────────────────────────────

local function wave(player, args)
	tellAll("Waved", { user = player.UserId, kind = args.kind }, player)
end

local function five(player, args)
	local mate, now = other(player, args.user), ctx:Exact()
	local theirs = hands[mate]
	if theirs and theirs.to == player and now - theirs.at <= Config.FIVE_WITHIN then
		hands[mate], hands[player] = nil, nil
		for _, one in { player, mate } do
			local save = ctx:Section(one)
			save.fives += 1
			ctx:Dirty(one, "fives")
		end
		tellAll("Clap", { a = mate.UserId, b = player.UserId })
		return { clap = true }
	end
	hands[player] = { to = mate, at = now }
	tellAll("Hand", { user = player.UserId, to = mate.UserId }, player)
	return { clap = false }
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

local function landed(player, result)
	helped(player, result)
	chain(player, result)
	if result.by == "great" then
		greatHome(player, result)
	elseif result.by == "weekly" then
		courseHome(player, result)
	elseif result.by == "along" then
		alongHome(player, result)
	end
	if result.record then
		touchCard(player)
	end
end

local function leaving(player)
	for owner, row in table.clone(thrown) do
		if row.helper == player and owner ~= player then
			thrown[owner] = nil
			pay(player, Config.HELP_LEFT, {
				user = owner.UserId,
				name = owner.DisplayName,
				line = row.line,
				metres = 0,
			})
		end
	end
	callBack(player)
	for _, offer in table.clone(offers[player] or {}) do
		callBack(offer.helper)
	end
	for visitor, row in table.clone(along) do
		if row.owner == player then
			stay(visitor)
		end
	end
	saveCard(player)
end

function Together.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Worlds = ctx:GetSystem("Worlds")
	Flight = ctx:GetSystem("Flight")
	Seesaw = ctx:GetSystem("Seesaw")
	Ranch = ctx:GetSystem("Ranch")
	local global = ctx:Global()
	global.offers, global.great, global.photo, global.wall = {}, { at = 0, riders = {} }, false, {}

	for name, fn in
		{
			Help = help,
			Decline = decline,
			Join = join,
			Side = side,
			Course = course,
			Way = way,
			Wave = wave,
			Five = five,
			Sticker = sticker,
			Heart = heart,
			Along = ride,
		}
	do
		ctx.Net:Handle(name, fn)
	end

	play = Play(ctx, Pets, Flight)
	for _, name in { "Stack", "Tag", "Pass" } do
		ctx.Net:Handle(name, play[name])
	end

	Seesaw:RegisterGuest("Together", function(player)
		local first = (offers[player] or {})[1]
		return first and { line = first.line, name = first.helper.DisplayName, userId = first.helper.UserId }
	end)
	Ranch:RegisterVisitorView("together", function(player)
		local all, out = ctx:Section(player).stickers, {}
		for index = math.max(1, #all - Config.STICKERS_SHOWN + 1), #all do
			table.insert(out, { s = all[index].s, n = all[index].n })
		end
		return { stickers = out }
	end)

	ctx.Bus:Subscribe("Seesaw.Launched", launched)
	ctx.Bus:Subscribe("Flight.Started", started)
	ctx.Bus:Subscribe("Flight.Started", play.Up)
	ctx.Bus:Subscribe("Flight.Landed", landed)
	ctx.Bus:Subscribe("Kernel.PlayerReady", askFriends)
	-- After the flight system, which settles a flight on the same topic: the stars of the last landing count.
	ctx.Bus:Subscribe("Kernel.PlayerLeaving", leaving)

	ctx:Every(0.25, watchGreat)
	ctx:Every(0.5, tellSides)
	ctx:Every(3, nextCard)
	ctx:Every(Config.CARD_EVERY, function()
		for player in table.clone(stale) do
			if here(player) then
				saveCard(player)
			end
		end
	end)
	ctx:Every(Config.WALL_EVERY, readWall)
	ctx:Every(5, function()
		local now = ctx:Exact()
		for helper, owner in table.clone(helping) do
			for _, offer in offers[owner] or {} do
				if offer.helper == helper and now - offer.since > Config.HELP_LASTS then
					callBack(helper)
					break
				end
			end
		end
		for visitor, row in table.clone(along) do
			if now - row.since > Config.ALONG_LASTS then
				stay(visitor)
			end
		end
		for pair, from in again do
			if from <= now then
				again[pair] = nil
			end
		end
	end)
end

function Together.PlayerAdded(player)
	local session = ctx:Session(player)
	session.helping, session.along, session.friends = false, false, {}
	weekOf(player)
	local save = ctx:Section(player)
	for index = #save.stickers, 1, -1 do -- one that is no longer in the box
		if not table.find(Config.STICKERS, save.stickers[index].s) then
			table.remove(save.stickers, index)
		end
	end
	local first = next(cards) == nil
	cards[player.UserId] = cardOf(player)
	if first then
		readWall()
	end
end

function Together.PlayerRemoving(player)
	play.Gone(player)
	local run = great
	if run and run.riders[player] then
		local rider = run.riders[player]
		if rider.state ~= "home" then -- who is home stays in the picture
			run.riders[player] = nil
		end
		ctx:Global().great.riders[key(player)] = nil
		ctx:DirtyGlobal("great", "riders", key(player))
	end
	for _, all in { offers, helping, thrown, along, trying, fresh, hands, stale } :: { any } do
		all[player] = nil
	end
	for mate, row in table.clone(hands) do
		if row.to == player then
			hands[mate] = nil
		end
	end
	cards[player.UserId] = nil
	ctx:Global().offers[key(player)] = nil
	ctx:DirtyGlobal("offers", key(player))
end

return Together

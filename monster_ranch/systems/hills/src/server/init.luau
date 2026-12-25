--[[
	Hills, server: every 20 minutes one of the old ones wakes, for the whole server. What happens then stands in shared/Event (pure);
	this file knows who is there with what body, tells everybody, and thanks.

	Save      egg = { [key] = day }: under which one she found the lost egg last, one a real day; paid = { gong, wonder, [key] = day }: when the
	          first of a day was paid (shared/Pay); helped = { [key] = n }, friends = { [land] = true }, owed = { { line, stuff } }: cubs whose hands were full, three at most
	          art = { w1..w6 = kind }: her drawings in the pictures of Blot's Hollow, which have their colours since then; hung = how many ever
	Global    next = unix of the gong, coming = key it will wake,
	          awake = false | what Event.new says (`see`) and hands = { [u<id>] = true }: who pulls just now
	          hollow = false | { key, till }: the door in its flank is open; shut five seconds before the next one wakes
	          waits = false | { key }: these have heard their chord and get up one after the other as soon as the place is free, before any gong
	          free = unix: the first of them is up by then at the latest
	          drawn = { [u<id>] = { kind, till } }: a drawing from Blot's Hollow goes after her, until she gets it wet, or a cloud from Mizzle's
	          beat = { [key] = true }: won in the ring against a wild one of its family and stuff, as tall as a hill; paws = { [key] = { [family] = true } }:
	          with one monster that stood there alone (NUMBERS 22.17)
	          rounds = { [land] = unix }: since then the friend Hill of the land goes its round (server/Rounds)
	          pulls, treats: the cord of a land (server/Marvel)
	Session   hollow = false | key of the Hill she is under, shy = { [n] = true }: whom she has met there
	Hears     Ring.Over, Dusk.Came. Else it asks Mount and Big five times a second, and only while one is awake

	Wonders   server/Marvel.luau: once a week each land does something itself; no gong falls into it

	Topics    Woke at the gong, Up when phase 2 begins and it gets up, Popped at each size, Over for each who helped (Contract.luau)

	API
	  Hills:Awake() -> any                        the row awake, or nil
	  Hills:Wake(key, called?) -> boolean         g_<land>_<n>; called = it has less Big; false = one is awake already
	  Hills:Friend(player, land) -> boolean       the Hill of this land is hers
	  Hills:Knows(player, key) -> boolean         she has helped it once, or beaten one like it
	  Hills:Next() -> { land, hill, at }          what the coming gong will wake
	  Hills:Want(player, land, hill, within) -> at     story: the gong due within that time wakes this one; if none is due it turns over
	                                              for her alone, soon, as if called; if it was awake just now, another Hill of its land
	  Hills:Round(land) -> unix                   scenes: its friend Hill gets up now for its walk at sunset
	  Hills:Claim(from, long, who?, how?) -> at   dusk, a train ...: the first time from then on that is free; gongs and wonders keep out of it.
	                                              One booking a name: asking again moves it, long = 0 gives it back
	                                              how = { first = true }: before everybody who has not called yet; they move behind her
	                                              how = { moves = fn(at), told = seconds }: it may be moved like that until so long before
	                                              its time, and is told the new one; without `moves` a booking stays where it is
	  Hills:Keep(key, till) -> boolean            until then no gong, chord or walk takes this one: another of its land wakes, a chord waits.
	                                              till = 0 frees it; false = it is up, on its way or its Hollow is open
	  Hills:Come(player, x, z) -> boolean         the next gong wakes the one nearest to this gate, and as a house and a horse it runs to the gate
	                                              every second time; false = one is up, or another one is about to wake
	  Hills:Stats() -> { ms, most, steps }

	Cheat     Pull is worth no more seconds than have gone by since the last one; Itch counts only where the right body is (Event);
	          who stands about gets nothing. Paid is once, at the end, by what he did.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Costs = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Shared = ReplicatedStorage.Systems.Hills
local Clock = require(Shared.Clock)
local Cords = require(Shared.Cords)
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Calendar = require(game:GetService("ReplicatedStorage").Content.Calendar)
local Config = require(Shared.Config)
local Event = require(Shared.Event)
local Form = require(Shared.Form)
local Forms = require(Shared.Forms)
local Hollow = require(Shared.Hollow)
local Lie = require(Shared.Lie)
local Marvel = require(script.Marvel)
local Pay = require(Shared.Pay)
local Round = require(Shared.Round)
local Rounds = require(script.Rounds)
local Sketch = require(Shared.Sketch)

local Hills = {
	Name = "Hills",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Hold", "Bag", "Story", "Nests" },
	OptionalDependencies = { "Caps", "Clouds", "Dew", "HeroStudio", "Hud" },
	Profile = {
		Version = 1,
		Default = function()
			return {
				helped = {},
				friends = {},
				owed = {},
				egg = {},
				wonders = {},
				art = {},
				hung = 0,
				beat = {},
				paws = {},
				pulls = {},
				treats = { day = 0, n = 0 },
				paid = {},
			}
		end,
	},
}

local FIELDS = { "size", "phase", "lights", "people", "mood", "at", "till", "pulled", "caught", "leg" }

local ctx, Big, Land, Mount, Friends, Hold, Bag, Story, Nests
local event: any = nil
local told: any = {}
local folk: { [any]: any } = {} -- [player] = { x, z, tap, pull, held = when the last Pull came }
local last = 0
local slept: { [string]: number } = {} -- when each one was awake last
local wrings: any = nil -- { row, at }: when the one that got up wrings out its cloud
local turning: any = nil -- { key, at }: it turns over for one player
local heard: { string } = {} -- whoever has heard its chord and not had its turn yet, in that order
local stats = { ms = 0, most = 0, steps = 0 }
local planned, chosen = 0, false -- the how manieth gong comes next; has it been settled which one it wakes
local kept: { [string]: number } = {} -- until then somebody looks after it
local gate: any = nil -- { key, x, z }: when this one wakes it comes to somebody's gate
local due = 0 -- when that gong comes by the clock alone, before a wonder pushes it back
local giants: any = nil -- { till, who = { [player] = true } }: who is as large as he likes for the picture
local LIGHTS = 8
local marvel: any -- the wonders of the lands
local rounds: any -- their walks at sunset
local king = { land = "", till = 0 } -- where the giant of the dusk sits, and until when at most
local drew: { [any]: string } = {} -- [player] = what got up last, while she is in there
local woke = 0 -- when the one that is awake heard the gong
local LONG = Clock.rows[1].long
local WAITS = 5 -- seconds more at a time for whoever is on her way

function Hills:Awake(): any
	return ctx:Global().awake or nil
end

function Hills:Next(): any
	local row = Config.ByKey[ctx:Global().coming]
	return { land = row.land, hill = row.n, at = ctx:Global().next }
end

function Hills:Friend(player: any, land: string): boolean
	local save = ctx:Section(player)
	return save ~= nil and save.friends[land] == true
end

function Hills:Knows(player: any, key: string): boolean
	local save = ctx:Section(player)
	return save.beat[key] == true or (save.helped[key] or 0) > 0
end

function Hills:Stats(): any
	return stats
end

-- ─── Who is there ────────────────────────────────────────────────────────────────────

local function person(player: any): any
	local me = folk[player]
	if not me then
		me = { tap = 0, pull = 0, held = 0, user = player.UserId }
		folk[player] = me
	end
	return me
end

local function gather(): { any }
	local list = {}
	for _, player in ctx:Players() do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if at and key then
			local me = person(player)
			me.moved = if me.x then math.sqrt((at.x - me.x) ^ 2 + (at.z - me.z) ^ 2) else 0
			me.x, me.z, me.size = at.x, at.z, Big:Size(key)
			me.lights, me.owns = Costs.cost(me.size), Big:Pool(player)
			me.team, me.pals = #Friends:Team(player), Friends:Out(player)
			for _, pal in me.pals do
				pal.lights = Costs.cost(pal.size)
			end
			table.insert(list, me)
		end
	end
	return list
end

-- Nobody stands where a mountain gets up or lies down: he is put beside it, softly.
local function clear(row: any, keep: ((number, number) -> boolean)?)
	local form = Forms[row.form]
	for _, player in ctx:Players() do
		local at = not Mount:Behind(player) and Mount:Where(player) -- who sits behind somebody is carried along
		if at then
			local x, z = Lie.into(row, at.x, at.z)
			if Form.feet(form, x, z) > 0 and not (keep and keep(at.x, at.z)) then
				local fx, fz = Lie.beside(row, form, x, z, 10)
				Mount:Put(player, fx, Land:Height(fx, fz), fz, "hill")
			end
		end
		for _, pal in Friends:Out(player) do
			local x, z = Lie.into(row, pal.x, pal.z)
			if Form.feet(form, x, z) > 0 then
				Friends:Whistle(player, pal.id)
			end
		end
	end
end

-- ─── Telling ─────────────────────────────────────────────────────────────────────────

local function tell()
	local see = event.see
	for _, field in FIELDS do
		if told[field] ~= see[field] then
			told[field] = see[field]
			ctx:DirtyGlobal("awake", field)
		end
	end
	local spots = ""
	for _, done in see.spots do
		spots ..= tostring(done) .. " "
	end
	if told.spots ~= spots then
		told.spots = spots
		ctx:DirtyGlobal("awake", "spots")
	end
end

local function hands(now: number)
	local see = event.see
	local pulling = see.mood == "laugh" or see.mood == "feast"
	for _, player in ctx:Players() do
		local me = folk[player]
		local on = pulling and me ~= nil and now - me.held < 0.8 or nil
		local id = "u" .. player.UserId
		if see.hands[id] ~= on then
			see.hands[id] = on
			ctx:DirtyGlobal("awake", "hands", id) -- only who took or let go
		end
	end
end

-- ─── Thanks ──────────────────────────────────────────────────────────────────────────

-- A friend she does not have yet; after that the same once more in the weather of its Hill; after that none: it only plays with her in the
-- Hollow. true = nothing waits for her any more.
local function cub(player: any, one: any): boolean
	local coat = nil
	if Friends:Has(player, one.line) then
		for _, row in Config.Rows do
			if row.line == one.line and Lands.ById[row.land].stuff == one.stuff then
				coat = row.coat
			end
		end
		if not coat or Friends:Worn(player, one.line, coat) then
			return true
		end
	end
	return Hold:Offer(player, {
		line = one.line,
		stuff = one.stuff,
		coat = coat,
		size = 0,
		way = "cub",
		hearts = true,
	})
end

-- Six hearts for the first land, one more for each that is sewn; ten until the story says so itself.
local function needed(player: any, land: string): number
	return if Story.Needed then Story:Needed(player, land) else Config.CHORD
end

-- After the last pull everybody who helped is as large as he likes, for the picture: giants round one kitten. Equal lights, no loan.
local function photo(now: number)
	if event and event.see.mood == "feast" then
		giants = giants or { till = 0, who = {} }
		giants.till = event.see.at + Config.PHOTO -- also when somebody has been busy since the last one
		for _, player in ctx:Players() do
			if not giants.who[player] and Event.helped(event, player.UserId) and not Mount:Busy(player) then
				giants.who[player] = true
				Big:Play(player, LIGHTS, "hill")
			end
		end
	end
	if giants and now >= giants.till then
		-- Whoever is in a ring or holds something just now gives them back afterwards.
		for player in table.clone(giants.who) do
			if not Mount:Busy(player) then
				giants.who[player] = nil
				Big:Play(player, nil, "stay") -- nobody changes under herself in the door of the Hollow
			end
		end
		if next(giants.who) == nil then
			giants = nil
		end
	end
end

-- leaves: her game ends now. The cub waits in the save, and coming back pays nothing twice.
local function thank(player: any, leaves: boolean?)
	if event.paid[player.UserId] then
		return
	end
	event.paid[player.UserId] = true
	local row, share = event.row, Event.share(event, player.UserId)
	local save = ctx:Section(player)
	save.helped[row.key] = (save.helped[row.key] or 0) + 1
	ctx:Dirty(player, "helped", row.key)
	local called = event.see.called == true
	local stars = Pay.take(if called then row.key else "gong", save.paid, Calendar.day(ctx:Exact()))
	ctx:Dirty(player, "paid")
	stars = Bag:Add(player, "star", "all", stars, "hill")
	local Dew = ctx:GetSystem("Dew")
	if Dew then
		Dew:Take(player, "hill")
	end
	Story:Sew(player, row.land, "hill")
	if called and row.friend then
		Story:Sew(player, row.land, "ride") -- its own Hill, called
	end
	Friends:Remember(player, "hill")
	-- Its own light comes only from one that has been called, whoever did it: the three stones are the way to it, no gong is.
	if
		called
		and row.friend
		and not save.friends[row.land]
		and Story:Hearts(player, row.land) >= needed(player, row.land)
	then
		save.friends[row.land] = true
		ctx:Dirty(player, "friends", row.land)
		Big:Grant(player, row.land)
	end
	local one = { line = row.line, stuff = Lands.ById[row.land].stuff }
	if (leaves or not cub(player, one)) and #save.owed < 3 then
		table.insert(save.owed, one) -- his hands are full: it waits for him
		ctx:Dirty(player, "owed")
	end
	ctx.Net:Fire(player, "Thanks", { key = row.key, share = share, stars = stars, line = row.line })
	ctx.Bus:Publish("Over", player, { key = row.key, land = row.land, share = share })
	ctx:RequestSave(player)
end

local function waiting()
	for _, player in ctx:Players() do
		local owed = ctx:Section(player).owed
		if owed[1] and cub(player, owed[1]) then
			table.remove(owed, 1)
			ctx:Dirty(player, "owed")
		end
	end
end

-- ─── The Hollow ──────────────────────────────────────────────────────────────────────

local function out(player: any)
	local row = Config.ByKey[ctx:Session(player).hollow]
	if drew[player] then
		local id = "u" .. player.UserId
		ctx:Global().drawn[id] = { kind = drew[player], till = ctx:Exact() + Sketch.LASTS }
		ctx:DirtyGlobal("drawn", id)
		drew[player] = nil
	end
	ctx:Session(player).hollow = false
	ctx:DirtySession(player, "hollow")
	local x, z = Hollow.outside(row)
	local _, _, turn = Hollow.door(row)
	Mount:Put(player, x, Land:Height(x, z), z, "hollow", turn + math.pi)
	ctx.Net:FireAll("Fact", { what = "sneeze", key = row.key, user = player.UserId })
end

local function shut()
	if ctx:Global().hollow then
		for _, player in ctx:Players() do
			if ctx:Session(player).hollow then
				out(player)
			end
		end
		ctx:Global().hollow = false
		ctx:DirtyGlobal("hollow")
	end
end

-- Ink and water.
local function runs(now: number)
	local drawn = ctx:Global().drawn
	for _, player in ctx:Players() do
		local id = "u" .. player.UserId
		local one, at = drawn[id], Mount:Where(player)
		if
			one
			and (
				now >= one.till
				or table.find(Sketch.KINDS, one.kind)
					and at
					and at.y < Land:Water(at.x, at.z) - 1
					and not ctx:Session(player).hollow
			)
		then
			drawn[id] = nil
			ctx:DirtyGlobal("drawn", id)
		end
	end
end

-- Out for a walk, or somebody is looking after it (`Keep`).
local function away(key: string): boolean
	return rounds:On(key) or (kept[key] or 0) > ctx:Exact()
end

-- May one of them turn over now, or is somebody still under another one?
local function free(now: number): boolean
	local hollow = ctx:Global().hollow
	if hollow and now < hollow.till then
		for _, player in ctx:Players() do
			if ctx:Session(player).hollow then
				return false
			end
		end
	end
	return true
end

local function open(row: any)
	local global = ctx:Global()
	local till = math.min(ctx:Exact() + Config.HOLLOW, global.next - 5)
	global.hollow = { key = row.key, till = till }
	ctx:DirtyGlobal("hollow")
	for _, player in ctx:Players() do
		ctx:Session(player).shy = {}
		ctx:DirtySession(player, "shy")
	end
end

local function enter(player: any): any
	local session = ctx:Session(player)
	local at = Mount:Where(player)
	if session.hollow then
		if at and Hollow.leaves(Config.ByKey[session.hollow], at.x, at.z) then
			out(player)
		end
		return { inside = session.hollow ~= false }
	end
	local hollow = ctx:Global().hollow
	local row = hollow and Config.ByKey[hollow.key]
	local key = Mount:Lead(player)
	if not row or ctx:Exact() >= hollow.till then
		ctx:Fail("The way down is closed.")
	elseif
		not Mount:Near(player, row.door[1], row.door[2], 16)
		or Mount:Busy(player)
		or Mount:Behind(player)
	then
		ctx:Fail("The door is over there.")
	elseif key and Big:Size(key) > 1 then
		ctx:Fail("You do not fit through this door.")
	end
	session.hollow = row.key
	ctx:DirtySession(player, "hollow")
	local x, y, z, turn = Hollow.inside(row)
	Mount:Put(player, x, y, z, "hollow", turn)
	Friends:Remember(player, "hollow")
	-- One lost egg a day, under the first of them she goes into; it hops after whoever finds it.
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	local found = false
	for _, day in save.egg do
		found = found or day == today
	end
	if not found then
		save.egg = { [row.key] = today }
		ctx:Dirty(player, "egg")
		Nests:Give(player, { line = row.line, way = "lostEgg" })
		ctx:RequestSave(player)
	end
	return { inside = true }
end

local function shy(player: any, n: number)
	local session = ctx:Session(player)
	local row, at, key = Config.ByKey[session.hollow], Mount:Where(player), Mount:Lead(player)
	if not row or not at or not key or session.shy[n] then
		return
	end
	local u, v = Hollow.into(row, at.x, at.z)
	local place = Hollow.shy(row)[n]
	if Big:Size(key) == 0 and (u - place.x) ^ 2 + (v - place.z) ^ 2 <= 12 * 12 then
		-- Whom she has at home it only plays with; its weather comes from the gong.
		if
			Friends:Has(player, row.line)
			or cub(player, { line = row.line, stuff = Lands.ById[row.land].stuff })
		then
			session.shy[n] = true
			ctx:DirtySession(player, "shy", n)
		end
	end
end

-- ─── While it is awake ───────────────────────────────────────────────────────────────

-- Which stones go on shining.
local function waits()
	ctx:Global().waits = if heard[1] then table.clone(heard) else false
	ctx:DirtyGlobal("waits")
end

function Hills:Wake(key: string, called: boolean?): boolean
	local row = Config.ByKey[key]
	if not row or event or away(key) then
		return false
	end
	shut()
	local now = ctx:Exact()
	woke = now
	event = Event.new(row, now, ctx.Rng, called)
	if gate and gate.key == key then
		event.gate, gate = gate, nil
	end
	event.see.hands, event.paid = {}, {}
	local mine = table.find(heard, key)
	if mine then
		table.remove(heard, mine)
		waits()
	end
	told, last = {}, now
	for _, me in folk do
		me.tap, me.pull = 0, 0
	end
	ctx:Global().awake = event.see
	ctx:DirtyGlobal("awake")
	ctx.Bus:Publish("Woke", nil, { key = key, land = row.land, line = row.line, called = called == true })
	return true
end

local function fact(one: any)
	if one.what == "pop" then
		ctx.Bus:Publish("Popped", nil, { key = event.row.key, size = one.size })
		if one.size == 2 then -- phase 2: up it gets, as a house, and off it runs
			local row = event.row
			ctx.Bus:Publish("Up", nil, { key = row.key, land = row.land, called = event.see.called == true })
			wrings = { row = row, at = ctx:Exact() + Config.RAIN.after }
		end
	elseif one.what == "over" and not one.alone then
		for user in event.help do
			local player = ctx:PlayerByUserId(user)
			if player and Event.helped(event, user) then
				thank(player)
			end
		end
	end
	ctx.Net:FireAll("Fact", one)
end

local function step()
	if not event then
		return
	end
	local began = os.clock()
	local now = ctx:Exact()
	local dt = math.clamp(now - last, 0, 1)
	last = now
	local see = event.see
	-- Nobody has come yet, but somebody runs to it (Caps:Coming, 90 seconds at the most): it scratches itself a little longer.
	-- Two minutes are quiet behind it, so it runs into nobody else.
	if Event.lonely(event, now) then
		local Caps = ctx:GetSystem("Caps")
		local x, z = Event.at(see.leg, now)
		if
			Caps
			and Caps.Coming
			and Caps:Coming("hill " .. event.row.key .. " " .. math.floor(woke), x, z)
		then
			Event.wait(event, WAITS)
		end
	end
	for _, one in Event.step(event, now, dt, gather()) do
		fact(one)
	end
	for _, me in folk do
		me.tap, me.pull = 0, 0
	end
	-- It gets up, it lies down again, it comes home: each time the ground there changes.
	local lies = Lie.lies(see, now)
	local home = see.mood == "home" and now > see.till - 2.5
	if told.lies ~= nil and lies ~= told.lies or home and not told.home then
		clear(event.row)
	end
	told.lies, told.home = lies, home
	if event.over then
		slept[event.row.key] = now
		local global = ctx:Global()
		if global.next < now + Clock.QUIET then -- it was up when the gong was due: first a rest
			due = now + Clock.QUIET
			global.next = marvel:Free(due, LONG)
			ctx:DirtyGlobal("next")
		end
		if next(event.help) then
			open(event.row)
		end
		event = nil
		ctx:Global().awake = false
		ctx:DirtyGlobal("awake")
	else
		hands(now)
		tell()
	end
	local ms = (os.clock() - began) * 1000
	stats.steps += 1
	stats.ms += (ms - stats.ms) / math.min(stats.steps, 200)
	stats.most = math.max(stats.most, ms)
end

-- ─── The gong ────────────────────────────────────────────────────────────────────────

-- Nobody wakes who is away: then another one of its land does.
local function rests(key: string): string
	if away(key) then
		for _, row in Config.Rows do
			if row.land == Config.ByKey[key].land and not away(row.key) then
				return row.key
			end
		end
	end
	return key
end

-- Which one it will be: for whoever is here now, and where they are.
local function choose()
	local global, list = ctx:Global(), {}
	for _, player in ctx:Players() do
		local at = Mount:Where(player)
		if at then
			table.insert(list, { land = Lands.at(at.x, at.z), helped = ctx:Section(player).helped })
		end
	end
	local key = Event.choose(Config.Rows, planned, #list, function(row)
		local n = 0
		for _, one in list do
			n += if one.land == row.land and not one.helped[row.key] then 1 else 0
		end
		return n
	end).key
	key = rests(key)
	if global.coming ~= key then
		global.coming = key
		ctx:DirtyGlobal("coming")
	end
end

local function plan(now: number)
	local global = ctx:Global()
	local turn = Clock.next("gong", now) :: any
	global.next = marvel:Free(turn.at, LONG)
	planned, chosen, due = turn.n, false, turn.at
	global.coming = rests(Event.pick(Config.Rows, turn.n).key)
	ctx:DirtyGlobal("next")
	ctx:DirtyGlobal("coming")
end

-- Somebody called has just got up. A gong that would have fallen into it, or right behind it, was his: the next one is a whole turn later, and
-- whoever was to wake with it sleeps on and is the first of that one.
local function takes(key: string, now: number)
	local global = ctx:Global()
	if global.next - now >= Config.CALL_LAST then
		return
	end
	local first = global.coming
	repeat -- a wonder may have pushed that gong back: then the next one is too near as well
		plan(math.max(now, due))
	until global.next - now >= Config.CALL_LAST
	if first ~= key then
		global.coming, chosen = rests(first), true
	end
end

-- When the one that waits first will be up at the latest, for the marker over it.
local function freeAt(now: number): number
	local hollow, at = ctx:Global().hollow, now
	if event then
		at = event.ends + 4
	elseif turning then
		at = turning.at + LONG
	elseif hollow and not free(now) then
		at = hollow.till
	end
	return marvel:Free(math.max(at, now), LONG)
end

-- Four minutes of its own weather for the whole land, awake still or asleep again. When a player has just
-- made a weather there, hers stays and the Hill keeps its own.
local function rain(now: number)
	if wrings and not wrings.told and now >= wrings.at - Config.RAIN.ahead then
		wrings.told = true -- the phones paint every wild one in that look now, so that all change in one frame
		ctx.Net:FireAll("Fact", { what = "cloud", key = wrings.row.key, coat = wrings.row.coat })
	end
	if wrings and now >= wrings.at then
		local row = wrings.row
		wrings = nil
		local Clouds, at = ctx:GetSystem("Clouds"), { x = row.x, z = row.z }
		if event and event.row == row then
			at.x, at.z = Event.at(event.see.leg, now)
		end
		if Clouds then
			if not Clouds:Rain(row.land, row.coat, nil, Config.RAIN.long, at) then
				return
			end
		else
			Land:SetWeather(row.land, row.coat, Config.RAIN.long)
		end
		ctx.Net:FireAll("Fact", { what = "rain", key = row.key, coat = row.coat })
	end
end

local function gong()
	local global, now = ctx:Global(), ctx:Exact()
	marvel:Step(now)
	rounds:Step(now)
	photo(now)
	rain(now)
	runs(now)
	if global.hollow and now >= global.hollow.till then
		shut()
	end
	local first = nil -- of those who have been called and are not away
	for _, key in heard do
		first = first or not away(key) and key or nil
	end
	-- One at a time: while one is awake, whoever has been called keeps on listening.
	if turning and not event then
		if now >= turning.at and free(now) then
			turning.at = marvel:Free(now, LONG)
			if turning.at <= now then
				local key = turning.key
				turning = nil
				Hills:Wake(key, true)
			end
		end
	elseif first and not event and (now >= global.next or free(now) and marvel:Free(now, LONG) <= now) then
		Hills:Wake(first, true)
		takes(first, now)
	end
	if heard[1] then
		local at = freeAt(now)
		if math.abs(at - (global.free or 0)) > 2 then
			global.free = at
			ctx:DirtyGlobal("free")
		end
	end
	if not chosen and global.next - now < Config.WARN + 5 then -- before it sleeps badly
		chosen = true
		choose()
	end
	if now >= global.next and not event then -- one that is still awake is not talked over: the gong comes after it
		Hills:Wake(global.coming)
		plan(now)
	end
end

function Hills:Want(_player: any, land: string, hill: number, within: number): number
	local global, now = ctx:Global(), ctx:Exact()
	if event then
		return now -- somebody is awake: there is enough to do
	elseif turning then
		return turning.at
	end
	local key = "g_" .. land .. "_" .. hill
	if now - (slept[key] or -math.huge) < Config.TIRED then
		for _, row in Config.Rows do
			if row.land == land and now - (slept[row.key] or -math.huge) >= Config.TIRED then
				key = row.key
				break
			end
		end
	end
	if not Config.ByKey[key] then
		return global.next
	end
	key = rests(key)
	if global.next - now <= within then
		global.coming, chosen = key, true
		ctx:DirtyGlobal("coming")
		return global.next
	end
	turning = { key = key, at = marvel:Free(now + Config.TURNS, LONG) }
	return turning.at
end

local function call(player: any, land: string)
	local row
	for _, one in Config.Rows do
		if one.land == land and one.friend then
			row = one
		end
	end
	if not row or Story:Hearts(player, land) < needed(player, land) then
		ctx:Fail("You do not know its chord yet.")
	elseif
		not Mount:Near(player, row.x, row.z, Config.CALL_FROM)
		and not (row.song and Mount:Near(player, row.song.x, row.song.z, row.song.r))
	then
		ctx:Fail("It cannot hear you from here.")
	end
	-- It always hears: at once when nobody else is up, however near the gong is; else it waits for its turn and the stones go on shining.
	if event and event.row == row and (event.see.called or ctx:Section(player).friends[land]) then
		return -- it is up already, that is what they wanted; woken by a gong it gives no light, so it comes once more
	end
	if not table.find(heard, row.key) then
		table.insert(heard, row.key)
		waits()
		gong()
	end
end

-- The cord of a land: each hand lights the threads of the hearts she has, ten different ones wake the land, once a real day for each of them.
local function cord(player: any, land: string): any
	local row = Cords.ById[land]
	if not row or not Wonders.ready(land) or marvel:Lit(player, land) == 0 then
		ctx:Fail("You do not know its chord yet.")
	elseif not Mount:Near(player, row.x, row.z, Cords.NEAR) then
		ctx:Fail("It cannot hear you from here.")
	elseif ctx:Section(player).pulls[land] == Calendar.day(ctx:Exact()) then
		ctx:Fail("This cord comes back tomorrow.")
	end
	local at, sure = marvel:Pull(player, land)
	local Hud = ctx:GetSystem("Hud")
	if Hud then
		Hud:Come(player, "cord") -- her friends hear it, also those who are somewhere else
	end
	return if sure then { at = at } else { rest = at }
end

function Hills:Round(land: string): number
	return rounds:Start(land)
end

function Hills:Keep(key: string, till: number): boolean
	local global, now = ctx:Global(), ctx:Exact()
	if till <= now then
		kept[key] = nil
		return true
	elseif
		not Config.ByKey[key]
		or event and event.row.key == key
		or turning and turning.key == key
		or gate and gate.key == key
		or global.hollow and global.hollow.key == key
		or rounds:On(key)
		or global.coming == key and global.next - now < Config.WARN + 5 -- it sleeps badly already
	then
		return false
	end
	kept[key] = till
	if global.coming == key then
		global.coming = rests(key)
		ctx:DirtyGlobal("coming")
	end
	return true
end

function Hills:Come(_player: any, x: number, z: number): boolean
	local global, best, far = ctx:Global(), nil :: any, math.huge
	for _, row in Config.Rows do
		local d = (row.x - x) ^ 2 + (row.z - z) ^ 2
		if row.land == Lands.at(x, z) and d < far and not away(row.key) then
			best, far = row, d
		end
	end
	if not best or event or turning or gate then
		return false
	elseif global.next - ctx:Exact() < Config.WARN + 5 and global.coming ~= best.key then
		return false -- another one sleeps badly already
	end
	gate = { key = best.key, x = x, z = z }
	global.coming, chosen = best.key, true
	ctx:DirtyGlobal("coming")
	return true
end

function Hills:Claim(from: number, long: number, who: string?, how: any?): number
	return marvel:Claim(from, long, who, how)
end

function Hills.Init(context)
	ctx = context
	Big, Land, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	Friends, Hold = ctx:GetSystem("Friends"), ctx:GetSystem("Hold")
	Bag, Story, Nests = ctx:GetSystem("Bag"), ctx:GetSystem("Story"), ctx:GetSystem("Nests")
	event, turning, heard, folk, told, slept, drew = nil, nil, {}, {}, {}, {}, {}
	kept, gate = {}, nil
	stats = { ms = 0, most = 0, steps = 0 }
	local global = ctx:Global()
	global.awake, global.hollow, global.waits, global.free, global.drawn = false, false, false, 0, {}
	marvel = Marvel.new(ctx, {
		Mount = Mount,
		Story = Story,
		busy = function()
			return if event then event.ends + 4 else nil -- woke + Config.MOST, or later when it has waited for somebody
		end,
		-- The same, also when it has only called: the stone trembles, or one turns over already.
		calls = function()
			local now, next = ctx:Exact(), ctx:Global().next
			if event then
				return event.ends + 4
			elseif turning and turning.at - now < Config.WARN + 5 then
				return math.max(turning.at, now) + LONG
			elseif next - now < Config.WARN + 5 then
				return math.max(next, now) + LONG
			end
			return nil
		end,
		-- What was in the way has moved or is new: from its own time on. One that comes back does not come without its warning.
		quiet = function()
			local at, soon = marvel:Free(due, LONG), ctx:Exact() + Config.WARN
			if at < global.next and at < soon then
				at = marvel:Free(math.min(soon, global.next), LONG)
			end
			if at ~= global.next then
				global.next = at
				ctx:DirtyGlobal("next")
			end
		end,
		walks = function(land)
			local row, at = Round.ById[land], global.rounds and global.rounds[land]
			return if row and at then Round.till(row, at) else nil
		end,
	})
	rounds = Rounds.new(ctx, {
		Mount = Mount,
		Story = Story,
		clear = clear,
		ground = function(x, z)
			return math.max(Land:Height(x, z), Land:Water(x, z))
		end,
		-- Not while somebody wants something else of it, and not into what is great in this land.
		may = function(land, key, till)
			return not (event and event.row.key == key)
				and not (turning and turning.key == key)
				and not table.find(heard, key)
				and not away(key)
				and not (gate and gate.key == key)
				and not (global.hollow and global.hollow.key == key)
				and not (global.coming == key and global.next < till + Clock.QUIET)
				and not marvel:Near(land, till)
				and not (king.land == land and ctx:Exact() < king.till)
		end,
	})
	plan(ctx:Exact())

	Big:RegisterKind("g", {
		Look = function(key)
			local row = Config.ByKey[key]
			local size = if event and event.row == row then event.see.size else 3
			return row and { natural = size, cap = size, owner = false, may = false, x = row.x, z = row.z }
		end,
	})
	for _, row in Config.Rows do
		row.y = Land:Floor(row.x, row.z)
	end
	local function walks(key)
		return rounds:On(key)
	end
	for _, row in Config.Rows do
		Land:RegisterTop("hill_" .. row.key, function(x, z)
			return Lie.over(row, global.awake, ctx:Exact(), x, z, walks)
		end, row.x, row.z, Lie.FAR)
	end

	ctx.Net:Handle("Itch", function(player, args)
		local me = person(player)
		me.tap = math.min(me.tap + 1, 2)
		me.spot = args.spot
		return {}
	end)
	ctx.Net:Handle("Pull", function(player, args)
		local me, now = person(player), ctx:Exact()
		me.pull = math.min(me.pull + math.min(args.ms / 1000, now - me.held), 1)
		me.held = now
		return {}
	end)
	ctx.Net:Handle("Call", function(player, args)
		call(player, args.land)
		return {}
	end)
	ctx.Net:Handle("Cord", function(player, args)
		return cord(player, args.land)
	end)
	ctx.Net:Handle("Enter", enter)
	ctx.Net:Handle("Shy", function(player, args)
		shy(player, args.n)
		return {}
	end)

	ctx.Net:Handle("Draw", function(player, args)
		local row = Config.ByKey[ctx:Session(player).hollow]
		local den = row and Hollow.DENS[row.key]
		if den and den.KINDS and table.find(den.KINDS, args.kind) then
			-- Only one can follow her: a drawing before it has found a picture to live in, for good (client/Blot); a cloud goes back to its peg.
			if drew[player] and den == Sketch then
				local save = ctx:Section(player)
				local wall = "w" .. save.hung % 6 + 1
				save.art[wall], save.hung = drew[player], save.hung + 1
				ctx:Dirty(player, "art", wall)
				ctx:Dirty(player, "hung")
			end
			drew[player] = args.kind
		end
		return {}
	end)

	-- A fight with a wild one as tall as these: from then on the old one of its family knows her.
	ctx.Bus:Subscribe("Dusk.Came", function(_, what)
		king = { land = what.land, till = what.at + LONG * 2 }
	end)
	ctx.Bus:Subscribe("Ring.Over", function(player, what)
		if not player or not what.won or what.kind ~= "wild" or what.foe.size ~= 3 then
			return
		end
		local save = ctx:Section(player)
		for _, row in if save then Config.Rows else {} do
			if row.line == what.foe.line and Lands.ById[row.land].stuff == what.foe.stuff then
				if not save.beat[row.key] then
					save.beat[row.key] = true
					ctx:Dirty(player, "beat", row.key)
				end
				local paws = save.paws[row.key] or {}
				if what.alone and not paws[what.alone] then
					paws[what.alone] = true
					save.paws[row.key] = paws
					ctx:Dirty(player, "paws", row.key)
				end
			end
		end
	end)

	ctx.Bus:Subscribe("Story.Heart", function(player)
		if player then
			marvel:Sewn(player)
		end
	end)

	ctx:Every(0.2, step)
	ctx:Every(1, gong)
	ctx:Every(5, waiting)
end

function Hills.PlayerAdded(player)
	marvel:Joined(player)
	local session = ctx:Session(player)
	session.hollow, session.shy = false, {}
	ctx:DirtySession(player, "hollow")
	ctx:DirtySession(player, "shy")
end

function Hills.PlayerRemoving(player)
	marvel:Gone(player)
	folk[player], drew[player] = nil, nil
	if ctx:Global().drawn["u" .. player.UserId] then
		ctx:Global().drawn["u" .. player.UserId] = nil
		ctx:DirtyGlobal("drawn", "u" .. player.UserId)
	end
	if giants then
		giants.who[player] = nil
	end
	-- Whoever has helped has earned it, also when she has to go before the end.
	if event and Event.helped(event, player.UserId) then
		thank(player, true)
	end
end

return Hills

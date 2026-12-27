--[[
	Caps, server: whose cap hangs now, who has woken, what still sleeps, and which large thing calls her. The rows and their order: content/Firsts,
	content/Opening. A new row needs nothing here. After five minutes without anything new the next one does not wait for the sun. When nobody sleeps any more, the cap goes on for ever: over what is most worthwhile for her
	today (Wants says what there is, shared/News which of it). One of those hangs in the sky with each sunrise; between two of them she only finds one
	where she walks (up.near).

	Save      woken = { [id] = own day }       done for the first time on that day of hers: its cap hangs on her line
	          last = { [id] = own day }        done for the last time, once it was more than once: what is long ago may come again
	          been = { [id] = true }           she came to its cap
	          up = false | { id, land, x, z, cap?, key?, near? }  the one that hangs now; it waits, also over night. id = a row of Firsts, or
	                "news <kind> <what>" (shared/News): then cap = the row whose cap it wears, key = the wild one it hangs over; forgotten when she
	                joins, for another server counts them anew; near = one that is found: small, not to be seen from afar, gone when she goes on
	          shown = { "<kind> <what>" }      the last News.KEEPS of those, newest last
	          stood = { day, n }               so many of today hung over something that is used up once (News.STANDS)
	          knows = { ["wonder <land>"] = true, ["gold <recipe>"] = true, ["fire <land>"] = real day,
	                ["giant <id>"] = true, ["need <hill>_<kind>"] = true, ["body <recipe>_<size>"] = true, ["love <line>"] = true }     what nobody else writes down
	          stripes = { [place of Tasks] = bits }      the great weathers (content/Coats) in which she has won there
	          calls = { [id] = own day }       the large things (content/Opening) that have called her; lands also when she went there by herself
	          call = false | { id, day, x?, z? }     the one that calls just now, until she is there or the next one calls; where it is
	          cups = { n, day }                evenings with a small cup, the last one: the great cup asks for three
	          asked = the last real day (Calendar.day) on which it was asked who calls
	          sun = the last sunrise (Firsts.sun) that has had its turn; 0: the very first cap has not flown yet. One ahead: the next one
	                brings nobody, because its cap flew this morning already or somebody was stamped awake
	          day = the last real day (Calendar.day) that has had its first cap
	Hears     every topic that a row of Firsts names

	API
	  Caps:Awake(player, kind) -> boolean      false: this kind of play sleeps for her. Everything that is no sleeper is always awake
	  Caps:Wake(player, kind) -> boolean       stamped awake, or she joins somebody who is playing it; true if it was asleep until now
	  Caps:Up(player) -> { id, land, x, z } | nil
	  Caps:Place(player, id) -> { id, land, x, z } | nil       where this row would hang for her now, whether she may have it or not
	  Caps:Register(id, fn(player, land | nil) -> { x, z } | nil) -> stop
	                                           where this row is just now: in this land if it can be, with nil anywhere. Ask for me in Start,
	                                           not in Init. Kinds of tasks need none; a row without a place is skipped
	  Caps:RegisterNews(kind, fn(player) -> { { what, x, z, worth? } }) -> stop      something else to hang over; the kind has a WORTH in shared/News
	  Caps:Call(player) -> { id, day, x?, z? } | nil         the large thing that calls her. Never one without a cap
	                                           (a row of content/Firsts with opens = its id, and a place just now), except a new land
	  Caps:Coming(id, x, z) -> boolean         ask this before something that calls ends or moves: true = somebody is on her way to it, keep it.
	                                           90 seconds more, once for each id; id = this thing this time (server/Heading)
	Topics    Rose { id, land, x, z }          Woke { id, n }          Called { id, day, x?, z? }

	Cheat     there is no action; place, size and time are known here
	Cost      once a second one distance for each player; choosing only at a sunrise, on a new day and when a place is lost; ONCE players at
	          most in one second, for the sun rises for all of them at once
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Providers = require(ReplicatedStorage.Packages.Providers)
local News = require(ReplicatedStorage.Systems.Caps.News)
local Rules = require(ReplicatedStorage.Systems.Caps.Rules)
local Heading = require(script.Heading)
local Places = require(script.Places)
local Wants = require(script.Wants)

local ASKS = 5 -- seconds between two questions where it is now
local LOST = 6 -- so many times nobody knows: it is gone, and the sunrise gives another one
local MOVED = 6 -- studs
local JUMPS = 45 -- studs: farther than a wild one walks between two questions
local SIDE = 650 -- studs from the middle of a land to its seams
local DEEP = -100 -- studs: lower than this is a train, a dream, a hollow; Mount:Near looks at x and z only
local QUIET = 300 -- seconds without anything new, and the next one does not wait for the sun
local STAYS = 120 -- seconds she has at least for what she has just come to
local AGAIN = 20 -- seconds until somebody looks again when there was nothing
local ONCE = 12 -- players for whom a cap is chosen in one second
local SLEEPS = Firsts.kinds() -- the kinds of tasks that sleep until their cap has hung
local OPENS: { [string]: any } = {} -- [id of content/Opening] = the row of Firsts that is its cap
for _, row in Firsts.List do
	if row.opens and row.built then
		OPENS[row.opens] = OPENS[row.opens] or row
	end
end

local Caps = {
	Name = "Caps",
	Dependencies = { "Mount" },
	-- What she has, and (Places) where everything is. None of them has to be there.
	OptionalDependencies = {
		"Big",
		"Care",
		"Chain",
		"Chords",
		"Clouds",
		"Dreams",
		"Dusk",
		"Folk",
		"Friends",
		"Hills",
		"Home",
		"Jelly",
		"Land",
		"Leap",
		"Nests",
		"Night",
		"Odd",
		"Plush",
		"Ring",
		"Stowaway",
		"Story",
		"Tasks",
		"Toon",
		"Village",
		"Wild",
	},
	Profile = {
		Version = 1,
		Default = function()
			return {
				woken = {},
				last = {},
				been = {},
				up = false,
				sun = 0,
				day = 0,
				shown = {},
				stood = { day = 0, n = 0 },
				knows = {},
				stripes = {},
				calls = {},
				call = false,
				cups = { n = 0, day = 0 },
				asked = 0,
			}
		end,
	},
}

local ctx: any, Mount: any
local wheres: { [string]: any } = {} -- [id] = Providers: who says where it is
local known: { [string]: (any, string?) -> any } = {} -- Places: for those whose system has said nothing
local places: { any } = {} -- every place of Tasks in an open land
local moments: { [string]: (any) -> boolean } = {} -- Places.now
local rests: { [any]: number } = {} -- until when she has time for one she has found, also when the sun rose meanwhile
local dry: { [any]: number } = {} -- so many times in a row there was nothing for her; then the daily limit does not hold
local tried: { [any]: number } = {} -- when it was asked in vain who calls her
local fresh: { [any]: number } = {} -- when something was new to her for the last time
local heading: any = nil -- who is on her way to what
local wants: any = nil -- what there is when nobody sleeps
local chosen = 0 -- so many caps have been chosen in this second
local stands: { [any]: number } = {} -- from when on the very first cap may fly: her house has stood long enough
local lost: { [any]: number } = {} -- so many times nobody has known where the one that hangs is

-- ─── What she has ────────────────────────────────────────────────────────────────────

local function own(player: any, now: number): number
	return Calendar.day(now) - Calendar.day(ctx:Meta(player).created or now)
end

local function housed(player: any): boolean
	local Story, Home = ctx:GetSystem("Story"), ctx:GetSystem("Home")
	if Story then
		-- Not before the beginning is over: until then one thing after the other is said, and no cap hangs there as well.
		return Story:Did(player, "place") and (Story:Did(player, "team") or Story:Did(player, "hill"))
	end
	return Home == nil or next(Home:Pieces(player)) ~= nil
end

local function out(player: any, at: any): boolean
	local Home = ctx:GetSystem("Home")
	return Home == nil or Home:Owner(at.x, at.z, at.y) ~= player
end

local function hearts(player: any): number
	local Story, most = ctx:GetSystem("Story"), 0
	for _, land in if Story then Lands.List else {} do
		most = math.max(most, Story:Hearts(player, land.id))
	end
	return most
end

-- ─── Where ───────────────────────────────────────────────────────────────────────────

-- Where it is in this land; nil = anywhere. What its own system says counts, else what Places knows.
local function asked(row: any, player: any, land: string?): any
	local at
	if moments[row.id] and wheres[row.id] and not moments[row.id](player) then
		return nil
	elseif wheres[row.id] then
		at = wheres[row.id]:List(player, land)[1]
	elseif known[row.id] then
		at = known[row.id](player, land)
	end
	local there = at and Lands.at(at.x, at.z)
	return if there and Lands.open(there) then { id = row.id, land = there, x = at.x, z = at.z } else nil
end

-- Its place just now, seen from x, z: in the land the row wants, else in the nearest one that has it.
local function where(row: any, player: any, x: number, z: number): any
	local kind = row.when == "Tasks.Done" and row.with and row.with.kind
	if kind and not wheres[row.id] then
		local place = Rules.nearest(places, kind, x, z, row.land)
		return if place then { id = row.id, land = place.land, x = place.x, z = place.z } else nil
	end
	for _, land in Rules.lands(Lands.List, x, z, row.land) do
		local at = Lands.open(land) and asked(row, player, land)
		if at then
			return at
		end
	end
	return asked(row, player)
end

-- ─── Up and down ─────────────────────────────────────────────────────────────────────

local function hang(player: any, up: any)
	ctx:Section(player).up = up
	ctx:Dirty(player, "up")
	lost[player] = nil
end

-- What she is as far as content/Opening asks: own day, step of her home, friends who have won a fight.
local function grown(player: any, now: number): (any, number)
	local Friends, Home = ctx:GetSystem("Friends"), ctx:GetSystem("Home")
	local friends, winners = if Friends then Friends:List(player) else {}, 0
	for _, id in friends do
		local one = Friends:Get(player, id)
		winners += if one and one.memories and one.memories.fight then 1 else 0
	end
	local mine = {
		day = own(player, now),
		step = if Home then Home:Step(player) else 0,
		winners = winners,
		small_cups = ctx:Section(player).cups.n,
	}
	return mine, #friends
end

-- All that decides about a row, for Firsts.lacks. found = where those that were asked are.
local function weigh(player: any, at: any, now: number): (any, { [string]: any })
	local save, found = ctx:Section(player), {}
	local Big = ctx:GetSystem("Big")
	local mine, friends = grown(player, now)
	return {
		day = mine.day,
		done = save.woken,
		been = save.been,
		pool = if Big then Big:Pool(player) else 0,
		friends = friends,
		step = mine.step,
		hearts = hearts(player),
		others = #ctx:Players() > 1,
		-- One large thing at a time: its cap waits until it has called her.
		open = function(id)
			return save.calls[id] ~= nil and Opening.open(id, now, mine)
		end,
		there = function(one)
			found[one.id] = found[one.id] or where(one, player, at.x, at.z)
			return found[one.id] ~= nil
		end,
	},
		found
end

-- What she has had today of what is used up once.
local function today(save: any, now: number): any
	local day = Calendar.day(now)
	if save.stood.day ~= day then
		save.stood = { day = day, n = 0 }
	end
	return save.stood
end

-- far = it may hang in the sky for all to see; else one of the endless row only where she is. -> has one flown, and was it a found one?
local function fly(player: any, at: any, now: number, far: boolean): (boolean, boolean)
	local save = ctx:Section(player)
	local state, found = weigh(player, at, now)
	-- What calls her goes before all sleepers, once; then those in the order of the list whom she has not met.
	local row = save.call and OPENS[save.call.id]
	if not row or save.been[row.id] or Firsts.lacks(row, state) then
		row = Firsts.next(state)
	end
	local up
	if row and not save.been[row.id] then
		up = found[row.id]
	else
		local seed, stood = player.UserId .. " " .. Firsts.sun(now), today(save, now)
		local looks = if far then 0 else dry[player] or 0 -- so many looks round that found nothing
		state.loose = looks > 0
		local list = wants:List(player, at, save, state)
		local full = stood.n >= News.daily(state.day) and looks < News.DRY
		if not far then
			list = News.near(list, at.x, at.z, full, if looks > 0 then News.SEES else News.FINDS)
		end
		local item = News.pick(list, save.shown, seed, full)
		if item and not far and looks == 0 and News.same(item, save.shown) then
			item = nil
		end
		if item then
			if News.STANDS[item.kind] then
				stood.n += 1
				ctx:Dirty(player, "stood")
			end
			News.show(save.shown, News.key(item))
			ctx:Dirty(player, "shown")
			up = {
				id = News.id(item),
				land = item.land,
				x = item.x,
				z = item.z,
				cap = item.cap,
				key = item.key,
				near = if far then nil else true,
			}
		end
	end
	if up then
		hang(player, up)
		fresh[player] = now
		ctx.Bus:Publish("Rose", player, table.clone(up))
	end
	return up ~= nil, up ~= nil and up.near == true
end

-- She has gone to what called her.
local function answered(player: any, id: string?)
	local save = ctx:Section(player)
	if id and save.call and save.call.id == id then
		save.call = false
		ctx:Dirty(player, "call")
	end
end

local function came(player: any, id: string)
	local save, row, now = ctx:Section(player), Firsts.ById[id], ctx:Now()
	fresh[player] = math.max(fresh[player] or 0, now - QUIET + STAYS)
	if row then
		save.been[id] = true
		ctx:Dirty(player, "been", id)
		answered(player, row.opens)
	end
	if save.up and save.up.id == id then
		if save.up.near then
			rests[player] = now + STAYS
		end
		hang(player, false)
	end
end

-- Is what this cap hangs over there just now? A giant, a train or a kitten comes and goes; whoever was too late has not been there.
local function there(player: any, up: any): boolean
	local row = Firsts.ById[up.id]
	return not row or not row.opens or where(row, player, up.x, up.z) ~= nil
end

-- She is on her way to it: whatever has become of it, her cap stays where it is until she is there (90 seconds at most, once).
local function comes(player: any, up: any): boolean
	if Mount:Near(player, up.x, up.z, Rules.NEAR) then
		return false -- she is there, and there is nothing (there)
	end
	local id = string.format("cap %d %s %d", player.UserId, up.id, ctx:Section(player).sun)
	return heading:Keep(id, up.x, up.z, { player }, ctx:Now())
end

-- It hangs where its thing is. True: there is nothing under it any more.
local function follow(player: any, up: any, at: any): boolean
	if not Lands.open(up.land) then
		return true
	end
	if up.near and (up.x - at.x) ^ 2 + (up.z - at.z) ^ 2 > News.LEAVES ^ 2 then
		return true -- she has walked past; another day
	end
	local row = Firsts.ById[up.id]
	local now
	if row then
		now = row.built and where(row, player, up.x, up.z)
	else
		now = wants:Stays(player, up, ctx:Section(player), (weigh(player, at, ctx:Now())))
	end
	if now then
		lost[player] = nil
		local moved = (now.x - up.x) ^ 2 + (now.z - up.z) ^ 2
		if moved > JUMPS ^ 2 and comes(player, up) then
			return false -- another one of its kind, somewhere else: not while she runs to this one
		elseif moved > MOVED ^ 2 then
			local new = table.clone(up)
			new.land, new.x, new.z, new.key = now.land, now.x, now.z, now.key
			hang(player, new)
		end
		return false
	end
	lost[player] = (lost[player] or 0) + 1
	return lost[player] >= LOST and not comes(player, up)
end

-- The next sunrise has had its turn already.
local function skip(save: any, player: any, sun: number)
	save.sun = sun + 1
	ctx:Dirty(player, "sun")
end

-- Where a large thing is, for whoever shows her the way: under its cap, or for a new land on the seam that leads there.
local function lies(player: any, id: string, at: any): any
	if OPENS[id] then
		return where(OPENS[id], player, at.x, at.z)
	end
	local best, far = nil, math.huge
	for _, seam in Lands.SEAMS do
		local other = if seam.a == id then seam.b elseif seam.b == id then seam.a else nil
		local d = (seam.x - at.x) ^ 2 + (seam.z - at.z) ^ 2
		if other and Lands.open(other) and d < far then
			best, far = seam, d
		end
	end
	return best
end

-- Once a real day, when she is out or the sun rises: does a large thing call her today (NUMBERS.md 22.25)? What she has done by herself is ticked off.
-- What is nowhere just now does not call: it is asked again every AGAIN seconds. True: its cap flies now, and another one has come down for it.
local function invite(player: any, save: any, at: any, now: number): boolean
	if now - (tried[player] or -math.huge) < AGAIN then
		return false
	end
	tried[player] = now
	local mine: any = grown(player, now)
	mine.began = table.clone(save.calls)
	for id, row in OPENS do
		mine.began[id] = mine.began[id] or save.woken[row.id]
	end
	local spots, waits = {}, false
	mine.there = function(id)
		if Opening.ById[id].land and not Lands.open(id) then
			return false
		end
		spots[id] = lies(player, id, at)
		waits = waits or OPENS[id] ~= nil and not spots[id] and Opening.open(id, now, mine)
		return spots[id] ~= nil
	end
	local id, room = Opening.invite(now, mine), false
	if id or not waits then
		save.asked = Calendar.day(now)
		ctx:Dirty(player, "asked")
	end
	if id then
		save.calls[id] = mine.day
		save.call = { id = id, day = mine.day, x = spots[id].x, z = spots[id].z }
		ctx:Dirty(player, "calls", id)
		ctx:Dirty(player, "call")
		if OPENS[id] and not (save.up and save.up.id == OPENS[id].id) then
			if save.up then
				hang(player, false) -- one she has not gone to makes room, and hangs again another day
			end
			room = true
		end
		ctx.Bus:Publish("Called", player, table.clone(save.call))
	end
	return room
end

-- From down there she sees no cap and is near none: her quiet stands still, second by second (look), and goes on up here. It does not begin
-- again: seven seconds in every mouse hole put off the cap that ends a long quiet for as long as she likes mouse holes.
local function still(player: any, now: number)
	fresh[player] = math.min(now, (fresh[player] or now) + 1)
end

-- She stands in one of the later lands: whether it had called her or not, now she knows it.
local function visits(player: any, save: any, at: any, now: number)
	local land = Lands.at(at.x, at.z)
	local row, world = Opening.ById[land], Lands.ById[land]
	if math.max(math.abs(at.x - world.x), math.abs(at.z - world.z)) > SIDE then
		still(player, now) -- in a dream, far outside of the map: the nearest land is no visit, and no cap is seen from there
		return
	elseif not row or not Lands.open(land) then
		return -- one foot over the edge of a land that is still folded
	end
	if not save.calls[land] then
		save.calls[land] = own(player, now)
		ctx:Dirty(player, "calls", land)
	end
	answered(player, land)
end

local function turn(player: any, save: any, at: any, now: number)
	if save.sun == 0 then
		if not stands[player] and housed(player) then
			stands[player] = now + Firsts.AFTER_HOUSE
		end
		if now < (stands[player] or math.huge) then
			return
		end
	end
	local sun, day = Firsts.sun(now), Calendar.day(now)
	local away = (day > save.day or day > save.asked) and out(player, at)
	local sunrise, morning = Rules.due(save, sun, day, away)
	local room = day > save.asked
		and (away or sunrise)
		and not (save.up and comes(player, save.up))
		and invite(player, save, at, now)
	if save.up and save.up.near or now < (rests[player] or 0) and not room then
		return -- the one she has just found first; the sun waits
	end
	-- Nothing new for QUIET seconds: the cap of the next sunrise flies at once. Like her stamping it is never more than one ahead of the sun.
	local quiet = not save.up and now - (fresh[player] or now) >= QUIET
	if not sunrise and not morning and not quiet and not room then
		return
	elseif not save.up then
		if chosen >= ONCE then
			return -- her turn comes in the next second
		end
		chosen += 1
	end
	if sunrise then
		save.sun = sun
		ctx:Dirty(player, "sun")
	end
	if save.day ~= day and (morning or not save.up) then
		save.day = day
		ctx:Dirty(player, "day")
	end
	if save.up then
		return
	end
	local flown, found = fly(player, at, now, sunrise or morning or room)
	dry[player] = if flown then nil else (dry[player] or 0) + 1
	if not flown then
		fresh[player] = now - QUIET + AGAIN -- there is nothing just now
	elseif not sunrise and not found then
		skip(save, player, sun) -- the first of a new day is the one of the next sunrise, only earlier
	end
end

local ticks = 0
local function look()
	ticks += 1
	chosen = 0
	local now = ctx:Now()
	for _, player in ctx:Players() do
		local save, at = ctx:Section(player), Mount:Where(player)
		heading:Step(player, if at and at.y >= DEEP then at else nil, now)
		if not save or not at then
			continue
		elseif at.y < DEEP then
			still(player, now)
			continue
		end
		local up = save.up
		if up and Mount:Near(player, up.x, up.z, Rules.NEAR) and there(player, up) then
			came(player, up.id)
		elseif up and ticks % ASKS == 0 and follow(player, up, at) then
			hang(player, false)
			fly(player, at, now, not up.near) -- the sunrise is not lost
		end
		visits(player, save, at, now)
		turn(player, save, at, now)
	end
end

local function done(player: any, row: any)
	local save = player and ctx:Section(player)
	if not save then
		return
	end
	answered(player, row.opens)
	if save.woken[row.id] then
		local day = own(player, ctx:Now())
		if save.last[row.id] ~= day and save.woken[row.id] ~= day then
			save.last[row.id] = day
			ctx:Dirty(player, "last", row.id)
		end
		if save.up and save.up.id == row.id then
			hang(player, false) -- a way to a friend that hung a second time
		end
		return
	end
	fresh[player] = ctx:Now()
	save.woken[row.id] = own(player, ctx:Now())
	ctx:Dirty(player, "woken", row.id)
	if save.up and save.up.id == row.id then
		hang(player, false)
	end
	local n = 0
	for _ in save.woken do
		n += 1
	end
	ctx.Bus:Publish("Woke", player, { id = row.id, n = n })
end

-- She has won at a place, and a great weather hung over it.
local function striped(player: any, id: string?)
	local save = player and id and ctx:Section(player)
	local bit = if save then wants:Stripe(id) else 0
	if bit == 0 then
		return
	end
	if bit32.band(save.stripes[id] or 0, bit) == 0 then
		save.stripes[id] = bit32.bor(save.stripes[id] or 0, bit)
		ctx:Dirty(player, "stripes", id)
	end
	if save.up and string.find(save.up.id, "news stripe " .. id .. "_", 1, true) == 1 then
		hang(player, false)
	end
end

-- Something of shared/News is done, wherever she was.
local KEPT: { [string]: boolean } =
	{ wonder = true, gold = true, fire = true, giant = true, need = true, body = true, love = true }
local function proved(player: any, key: string?)
	local save = player and key and ctx:Section(player)
	if not save then
		return
	end
	if save.up and save.up.id == "news " .. key then
		hang(player, false)
	end
	local kind = string.match(key, "^%S+")
	local value: any = if kind == "fire" then Calendar.day(ctx:Now()) else true -- a fire burns again tomorrow
	if KEPT[kind] and save.knows[key] ~= value then
		save.knows[key] = value
		ctx:Dirty(player, "knows", key)
	end
end

-- ─── What everybody else may ask ─────────────────────────────────────────────────────

function Caps:Awake(player: any, kind: string): boolean
	local row, save = SLEEPS[kind], ctx:Section(player)
	return row == nil or save ~= nil and (save.been[kind] or save.woken[kind] ~= nil) == true
end

function Caps:Wake(player: any, kind: string): boolean
	local save = ctx:Section(player)
	if not save or Caps:Awake(player, kind) then
		return false
	end
	came(player, kind)
	if save.sun > 0 then -- the very first cap flies all the same
		skip(save, player, Firsts.sun(ctx:Now()))
	end
	return true
end

function Caps:Up(player: any): any
	local save = ctx:Section(player)
	return save and save.up or nil
end

function Caps:Place(player: any, id: string): any
	local row, at = Firsts.ById[id], Mount:Where(player)
	return row and where(row, player, if at then at.x else 0, if at then at.z else 0)
end

function Caps:Coming(id: string, x: number, z: number): boolean
	return heading:Keep(id, x, z, ctx:Players(), ctx:Now())
end

function Caps:Call(player: any): any
	local save = ctx:Section(player)
	return save and save.call or nil
end

function Caps:RegisterNews(kind: string, fn: (any) -> { any }): () -> ()
	return wants:Register(kind, fn)
end

function Caps:Register(id: string, fn: (any, string?) -> any): () -> ()
	assert(Firsts.ById[id], "no such row in content/Firsts: " .. tostring(id))
	wheres[id] = wheres[id] or Providers.new("Caps." .. id)
	return wheres[id]:Register("where", fn)
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Caps.Init(context)
	ctx = context
	Mount = ctx:GetSystem("Mount")
	table.clear(wheres)
	heading = Heading.new()
	known, moments = Places.new(ctx), Places.now(ctx)
	table.clear(fresh)
	table.clear(tried)
	table.clear(rests)
	table.clear(dry)
	table.clear(stands)
	table.clear(lost)
	wants = Wants.new(ctx, {
		row = function(player, id)
			local at = Mount:Where(player)
			return at and where(Firsts.ById[id], player, at.x, at.z)
		end,
		places = function()
			return places
		end,
		awake = function(player, kind)
			return Caps:Awake(player, kind)
		end,
	})
	local topics: { [string]: { any } } = {}
	for _, row in Firsts.List do
		if row.built then
			topics[row.when] = topics[row.when] or {}
			table.insert(topics[row.when], row)
		end
	end
	for topic, rows in topics do
		ctx.Bus:Subscribe(topic, function(player, news)
			for _, row in rows do
				if Rules.proves(row, news) then
					done(player, row)
				end
			end
		end)
	end
	for _, topic in News.TOPICS do
		ctx.Bus:Subscribe(topic, function(player, news)
			for _, key in { News.proof(topic, news) } do
				proved(player, key)
			end
			if topic == "Tasks.Done" and news then
				striped(player, news.task)
			end
		end)
	end
	ctx.Bus:Subscribe("Folk.Cup", function(player, news)
		local cups, today = ctx:Section(player).cups, Calendar.day(ctx:Now())
		if news.cup == 3 and cups.day ~= today then
			cups.n, cups.day = cups.n + 1, today
			ctx:Dirty(player, "cups")
		end
	end)
	for _, topic in News.NEW do
		ctx.Bus:Subscribe(topic, function(player, news)
			if player and News.fresh(topic, news) then
				fresh[player] = ctx:Now()
			end
		end)
	end
	ctx:Every(1, look)
end

function Caps.Start()
	places = if ctx:GetSystem("Tasks")
		then require(ReplicatedStorage.Systems:FindFirstChild("Tasks").Rules).places()
		else {}
end

function Caps.PlayerAdded(player: any)
	local save, now = ctx:Section(player), ctx:Now()
	fresh[player] = now
	if save.up and save.up.key then
		save.up.key = nil
		ctx:Dirty(player, "up")
	end
	local Tasks = ctx:GetSystem("Tasks")
	for kind in if Tasks and Tasks.Ever then SLEEPS else {} do
		if not save.woken[kind] and Tasks:Ever(player, kind) then
			save.woken[kind] = own(player, now) -- she played it before there were caps
		end
	end
	if save.sun == 0 then
		stands[player] = if housed(player) then now else nil
	elseif Calendar.day(now) > save.day then
		-- The sunrises she has slept through are over; today's first cap waits until she leaves her ranch and can see it fly.
		save.sun = math.max(save.sun, Firsts.sun(now))
	end
end

function Caps.PlayerRemoving(player: any)
	heading:Forget(player)
	stands[player], lost[player], fresh[player] = nil, nil, nil
	tried[player], rests[player], dry[player] = nil, nil, nil
end

return Caps

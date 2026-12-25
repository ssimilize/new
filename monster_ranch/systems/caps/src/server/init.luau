--[[
	Caps, server: whose cap hangs now, who has woken, what still sleeps. The rows and their order: content/Firsts. A new row needs nothing here.

	Save      woken = { [id] = own day }       done for the first time on that day of hers: its cap hangs on her line
	          been = { [id] = true }           she came to its cap
	          up = false | { id, land, x, z }  the one that hangs now; it waits, also over night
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
	Topics    Rose { id, land, x, z }          Woke { id, n }

	Cheat     there is no action; place, size and time are known here
	Cost      once a second one distance for each player; choosing only at a sunrise, on a new day and when a place is lost
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Providers = require(ReplicatedStorage.Packages.Providers)
local Rules = require(ReplicatedStorage.Systems.Caps.Rules)
local Places = require(script.Places)

local ASKS = 5 -- seconds between two questions where it is now
local LOST = 6 -- so many times nobody knows: it is gone, and the sunrise gives another one
local MOVED = 6 -- studs
local SLEEPS = Firsts.kinds() -- the kinds of tasks that sleep until their cap has hung

local Caps = {
	Name = "Caps",
	Dependencies = { "Mount" },
	-- What she has, and (Places) where everything is. None of them has to be there.
	OptionalDependencies = {
		"Big",
		"Clouds",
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
		"Plush",
		"Story",
		"Tasks",
		"Toon",
	},
	Profile = {
		Version = 1,
		Default = function()
			return { woken = {}, been = {}, up = false, sun = 0, day = 0 }
		end,
	},
}

local ctx: any, Mount: any
local wheres: { [string]: any } = {} -- [id] = Providers: who says where it is
local known: { [string]: (any, string?) -> any } = {} -- Places: for those whose system has said nothing
local places: { any } = {} -- every place of Tasks in an open land
local stands: { [any]: number } = {} -- from when on the very first cap may fly: her house has stood long enough
local began: { [any]: number } = {} -- the real day on which something newly opened went first for her
local lost: { [any]: number } = {} -- so many times nobody has known where the one that hangs is

-- ─── What she has ────────────────────────────────────────────────────────────────────

local function own(player: any, now: number): number
	return Calendar.day(now) - Calendar.day(ctx:Meta(player).created or now)
end

local function housed(player: any): boolean
	local Story, Home = ctx:GetSystem("Story"), ctx:GetSystem("Home")
	if Story then
		return Story:Did(player, "place")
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
	if wheres[row.id] then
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

local function fly(player: any, at: any, now: number): boolean
	local save, found = ctx:Section(player), {}
	local Big, Friends, Home = ctx:GetSystem("Big"), ctx:GetSystem("Friends"), ctx:GetSystem("Home")
	local friends = if Friends then Friends:List(player) else {}
	local winners = 0
	for _, id in friends do
		local one = Friends:Get(player, id)
		winners += if one and one.memories and one.memories.fight then 1 else 0
	end
	local step = if Home then Home:Step(player) else 0
	local mine = { day = own(player, now), step = step, winners = winners }
	local state = {
		done = save.woken,
		been = save.been,
		pool = if Big then Big:Pool(player) else 0,
		friends = #friends,
		step = step,
		hearts = hearts(player),
		others = #ctx:Players() > 1,
		open = function(id)
			return Opening.open(id, now, mine)
		end,
		there = function(one)
			found[one.id] = where(one, player, at.x, at.z)
			return found[one.id] ~= nil
		end,
	}
	-- What opens while she plays is the first of its day; of two that open on one day the second waits until tomorrow. Whoever comes after
	-- it had opened meets it in its place in the list: her very first cap is the race.
	local today, came = Calendar.day(now), ctx:Meta(player).created or now
	local row = if began[player] == today
		then nil
		else Rules.opened(Firsts.List, state, Firsts.lacks, function(one)
			return not Opening.open(one.opens, came, { day = 0, step = math.huge, winners = math.huge })
		end)
	if row then
		began[player] = today
	end
	row = row or Firsts.next(state)
	if row then
		local up = found[row.id]
		hang(player, up)
		ctx.Bus:Publish("Rose", player, table.clone(up))
	end
	return row ~= nil
end

local function came(player: any, id: string)
	local save = ctx:Section(player)
	save.been[id] = true
	ctx:Dirty(player, "been", id)
	if save.up and save.up.id == id then
		hang(player, false)
	end
end

-- It hangs where its thing is. True: there is nothing under it any more.
local function follow(player: any, up: any): boolean
	if not Lands.open(up.land) then
		return true
	end
	local row = Firsts.ById[up.id]
	local now = row and row.built and where(row, player, up.x, up.z)
	if now then
		lost[player] = nil
		if (now.x - up.x) ^ 2 + (now.z - up.z) ^ 2 > MOVED ^ 2 then
			hang(player, now)
		end
		return false
	end
	lost[player] = (lost[player] or 0) + 1
	return lost[player] >= LOST
end

-- The next sunrise has had its turn already.
local function skip(save: any, player: any, sun: number)
	save.sun = sun + 1
	ctx:Dirty(player, "sun")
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
	local sunrise, morning = Rules.due(save, sun, day, day > save.day and out(player, at))
	if not sunrise and not morning then
		return
	end
	if sunrise then
		save.sun = sun
		ctx:Dirty(player, "sun")
	end
	if save.day ~= day and (morning or not save.up) then
		save.day = day
		ctx:Dirty(player, "day")
	end
	if not save.up and fly(player, at, now) and not sunrise then
		skip(save, player, sun) -- the first of a new day is the one of the next sunrise, only earlier
	end
end

local ticks = 0
local function look()
	ticks += 1
	local now = ctx:Now()
	for _, player in ctx:Players() do
		local save, at = ctx:Section(player), Mount:Where(player)
		if not save or not at then
			continue
		end
		local up = save.up
		if up and Mount:Near(player, up.x, up.z, Rules.NEAR) then
			came(player, up.id)
		elseif up and ticks % ASKS == 0 and follow(player, up) then
			hang(player, false)
			fly(player, at, now) -- the sunrise is not lost
		end
		turn(player, save, at, now)
	end
end

local function done(player: any, row: any)
	local save = player and ctx:Section(player)
	if not save or save.woken[row.id] then
		return
	end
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
	known = Places.new(ctx)
	table.clear(stands)
	table.clear(lost)
	table.clear(began)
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
	ctx:Every(1, look)
end

function Caps.Start()
	places = if ctx:GetSystem("Tasks")
		then require(ReplicatedStorage.Systems:FindFirstChild("Tasks").Rules).places()
		else {}
end

function Caps.PlayerAdded(player: any)
	local save, now = ctx:Section(player), ctx:Now()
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
	stands[player], lost[player], began[player] = nil, nil, nil
end

return Caps

--[[
	Kites, server: when the wind blows on a hill, who holds a rope there, what has hung on, and what stays on the line.
	The flight itself is shared/Flight; here it runs with the sizes the server knows. A picture may be ahead of it, never right against it.

	Save      days = { [hill] = { day, n = minutes that were paid } }
	Global    hills = { [hill] = false | { seed, from, till, why = "breeze" | "storm", kites = { [key] = kite } } }
	          kite = { user = id | false, line = of a child's one | false, size, place = 1..8, x = studs beside its peg, since,
	                   tail = { number of Spot.KINDS }, n = all of them, sheep, gone = false | when the rope tore, hay = 1..3, took = { ids, the last six } }
	                   key = "u<user id>", or "f1", "f2": children of the village who fly theirs as long as few are here
	          lines = { [hill] = { sun = the sunrise it hangs since, things = { number of Spot.KINDS } } }
	Hears     Hud.Hid (nothing to do: nobody's name stands anywhere)

	API
	  Kites:Blow(hill, seconds?, why?, seed?) -> wind      now (scenes, specs, a power); otherwise once a day of the land at Config.HILLS.hour, and
	                                                 whenever a storm is over the hill
	  Kites:Hold(player, hill?, place?) -> boolean   she has the rope (she stood at a peg); false: no wind, no place, or somebody else has her
	  Kites:Let(player, why)                         the end for her: tail on the line, lights back, stars
	  Kites:Of(player) -> kite, hill | nil           Kites:Now(hill) -> wind | nil       Kites:Lines(hill) -> { sun, things }

	Cheats    A client says where she stands, 10 studs to either side at most. Size, touch, rope and sheep are the server's. Whoever holds a rope and
	          does nothing gets no star: a minute counts only when something has hung on in it and she herself has changed her size or walked
	          in it (a horse left alone hangs in the middle lane, and things touch it by themselves). FULL of them a day on each hill,
	          every further one a tenth (Config.AFTER).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Config = require(ReplicatedStorage.Systems.Kites.Config)
local Flight = require(ReplicatedStorage.Systems.Kites.Flight)
local Spot = require(ReplicatedStorage.Systems.Kites.Spot)
local Wind = require(ReplicatedStorage.Systems.Kites.Wind)
local Folk = require(script.Folk)

local WHY = "kites"
local TICK = 0.1
local NEAR = 520 -- studs: with nobody so near the children stay at home

local Kites = {
	Name = "Kites",
	Dependencies = { "Bag", "Big", "Land", "Mount" },
	OptionalDependencies = { "Caps", "Hud" },
	Profile = {
		Version = 1,
		Default = function()
			return { days = {} }
		end,
	},
}

local ctx: any, Bag: any, Big: any, Land: any, Mount: any
-- [hill] = { gusts, long, kites = { [key] = { flight, items, at = next item, player?, size, minutes, does, sheeps, tick, hill = when it sat down } }, blew = day,
--            rest = when the next one may come, stood = { [player] = since }, left = { [player] = true }, met = { [pair] = when } }
local winds: { [string]: any } = {}
local holds: { [any]: { hill: string, key: string } } = {}

local function row(id: string): any
	return ctx:Global().hills[id] or nil
end

local function dirty(id: string, key: string, field: string?)
	if field then
		ctx:DirtyGlobal("hills", id, "kites", key, field)
	else
		ctx:DirtyGlobal("hills", id, "kites", key)
	end
end

function Kites:Of(player: any): (any, string?)
	local held = holds[player]
	local wind = held and row(held.hill)
	if held and wind then
		return wind.kites[held.key], held.hill
	end
	return nil, nil
end

function Kites:Now(id: string): any
	return row(id)
end

function Kites:Lines(id: string): any
	return ctx:Global().lines[id]
end

-- ─── The wind ────────────────────────────────────────────────────────────────────────

function Kites:Blow(id: string, seconds: number?, why: string?, seed: number?): any
	local wind = winds[id]
	assert(wind, "no such hill: " .. id)
	if row(id) then
		return row(id)
	end
	local from = ctx:Exact()
	local long = seconds or Config.LONG
	local see = {
		seed = seed or ctx.Rng:Int(1, 1e6),
		from = from,
		till = from + long,
		why = why or "breeze",
		kites = {},
	}
	wind.gusts, wind.long, wind.kites = Wind.gusts(see.seed, long), long, {}
	wind.met = {}
	ctx:Global().hills[id] = see
	ctx:DirtyGlobal("hills", id)
	return see
end

local function calm(id: string)
	for player, held in table.clone(holds) do
		if held.hill == id then
			Kites:Let(player, "calm")
		end
	end
	winds[id].kites = {}
	winds[id].rest = ctx:Exact() + Config.REST
	ctx:Global().hills[id] = false
	ctx:DirtyGlobal("hills", id)
end

-- Once a day of the land at its hour, and when a storm is over the hill.
local function blows(id: string, now: number)
	local hill, wind = Config.HILLS[id], winds[id]
	if not Lands.open(hill.land) or not Opening.open("kites", now) or now < wind.rest then
		return
	end
	local day, since = now // Lands.DAY, Land:Hour() - hill.hour
	if since >= 0 and since < 1 and wind.blew ~= day then
		wind.blew = day
		Kites:Blow(id)
	elseif Land:WeatherAt(hill.x, hill.z) == "thunder" then
		Kites:Blow(id, Config.STORM, "storm")
	end
end

-- ─── Whoever holds a rope ────────────────────────────────────────────────────────────

local function free(id: string, place: number): (boolean, string?)
	for key, kite in row(id).kites do
		if kite.place == place then
			return kite.user == false, key
		end
	end
	return true, nil
end

local function add(id: string, key: string, place: number, more: any): any
	local wind, see = winds[id], row(id)
	local now = ctx:Exact()
	local t = now - see.from
	local kite = {
		user = false,
		line = false,
		size = 1,
		place = place,
		x = 0,
		since = now,
		tail = {},
		n = 0,
		sheep = false,
		gone = false,
		hay = 1,
		took = {},
	}
	for name, value in more do
		kite[name] = value
	end
	see.kites[key] = kite
	wind.kites[key] = {
		flight = Flight.new(t, Flight.phase(place)),
		items = Wind.stream(see.seed, place, wind.gusts, wind.long),
		at = 1,
		size = kite.size,
		minutes = {}, -- [minute] = true: something has hung on
		does = {}, -- [minute] = true: she did something
		sheeps = 0,
	}
	dirty(id, key)
	return kite
end

local function remove(id: string, key: string)
	winds[id].kites[key] = nil
	local see = row(id)
	if see then
		see.kites[key] = nil
		dirty(id, key)
	end
end

function Kites:Hold(player: any, id: string?, place: number?): boolean
	local hill = id or "toon"
	local see = row(hill)
	if not see or holds[player] or not Mount:Lead(player) or see.till - ctx:Exact() < 8 then
		return false
	elseif not Big:Givers(player) then
		return false -- a round of something else has her lights: a peg does not take her out of it
	end
	local n = place
	if not n then
		for one = 1, Config.PLACES do
			if free(hill, one) then
				n = one
				break
			end
		end
	end
	local open, child = free(hill, n or 1)
	if not n or not open or not Mount:Take(player, WHY) then
		return false
	end
	if child then
		remove(hill, child) -- the child runs to another peg
	end
	local spot = Config.HILLS[hill]
	local x, z = Spot.place(spot, n)
	Mount:Put(player, x, Land:Floor(x, z), z, WHY, Spot.turn(spot))
	Big:Play(player, Config.LIGHTS, WHY)
	local lead = Mount:Lead(player)
	if Big:Size(lead) == 3 then
		Big:SetSize(player, lead, 1) -- a mountain would only sit there; every other size is hers, she may have chosen it just now
	end
	local key = "u" .. player.UserId
	holds[player] = { hill = hill, key = key }
	add(hill, key, n, { user = player.UserId, size = Big:Size(lead) })
	winds[hill].kites[key].player = player
	return true
end

local function hang(id: string, tail: { number })
	local lines = ctx:Global().lines
	local line = lines[id]
	for _, kind in tail do
		table.insert(line.things, kind)
	end
	while #line.things > Config.HANGS do
		table.remove(line.things, 1)
	end
	ctx:DirtyGlobal("lines", id)
end

local function pay(player: any, id: string, live: any): number
	local save = ctx:Section(player)
	if not save then
		return 0
	end
	local today = ctx:Exact() // Lands.DAY
	local day = save.days[id]
	if not day or day.day ~= today then
		day = { day = today, n = 0 }
		save.days[id] = day
	end
	local count = 0
	for minute in live.minutes do
		count += if live.does[minute] then 1 else 0
	end
	if count == 0 then
		return 0
	end
	local full = math.clamp(Config.FULL - day.n, 0, count)
	if full > 0 then
		day.n += full
		ctx:Dirty(player, "days", id)
	end
	local stars = math.floor(Config.STARS * (full + (count - full) * Config.AFTER) + 0.5)
	return Bag:Add(player, "star", "all", stars, WHY)
end

function Kites:Let(player: any, _why: string?)
	local held = holds[player]
	if not held then
		return
	end
	holds[player] = nil
	local id, key = held.hill, held.key
	local see, live = row(id), winds[id].kites[key]
	local kite = see and see.kites[key]
	winds[id].left[player] = true
	remove(id, key)
	Big:Play(player, nil, WHY)
	for _, other in live and live.noses or {} do
		Big:Shine(player, 1, "kite_" .. other, Config.NOSES) -- while she held the rope her hand had what everybody has
	end
	local hers = Mount:Busy(player) == WHY
	Mount:Give(player, WHY)
	if kite and hers then
		-- She stands beside her reel, not under the clouds where it flew just now.
		local hill = Config.HILLS[id]
		local x, z = Spot.at(hill, Spot.offset(kite.place) + math.clamp(kite.x, -4, 4), -3)
		Mount:Put(player, x, Land:Floor(x, z), z, WHY, Spot.turn(hill))
	end
	if not kite or not live then
		return
	end
	if kite.n > 0 then
		hang(id, kite.tail)
	end
	local stars = pay(player, id, live)
	ctx.Net:Fire(player, "Done", { n = kite.n, stars = stars })
	if kite.n > 0 then
		ctx.Bus:Publish("Flown", player, { land = Config.HILLS[id].land, n = kite.n, sheep = live.sheeps })
	end
end

-- Whoever stands at a free peg has the rope. Once she has let go she has to walk off before that happens again.
local function comes(id: string, now: number)
	local hill, wind = Config.HILLS[id], winds[id]
	for _, player in Mount:Within(hill.x, hill.z, 5 * Config.APART) do
		if not holds[player] and not Mount:Busy(player) then
			local at, best, far = Mount:Where(player), nil, math.huge
			for n = 1, Config.PLACES do
				local x, z = Spot.place(hill, n)
				local d = math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2)
				if d < far and (free(id, n)) then
					best, far = n, d
				end
			end
			if far > Config.AGAIN then
				wind.left[player] = nil
			end
			if best and far < Config.STEP and not wind.left[player] then
				wind.stood[player] = wind.stood[player] or now
				if now - wind.stood[player] >= Config.STANDS then
					wind.stood[player] = nil
					Kites:Hold(player, id, best)
				end
			else
				wind.stood[player] = nil
			end
		end
	end
end

-- ─── In the air ──────────────────────────────────────────────────────────────────────

local function took(kite: any, item: any): boolean
	return table.find(kite.took, item.id) ~= nil
end

local function touch(id: string, key: string, live: any, t: number, size: number)
	local kite = row(id).kites[key]
	while live.items[live.at] and live.items[live.at].at < t - Config.SEEN / Config.SPEED do
		live.at += 1
	end
	for n = live.at, #live.items do
		local item = live.items[n]
		local x, y = Wind.item(item, t)
		if not x then
			break
		end
		local sheep = item.kind == "sheep"
		if
			not took(kite, item)
			and not (sheep and kite.sheep)
			and Flight.touches(live.flight, size, x, y, 0.8)
		then
			table.insert(kite.took, item.id)
			if #kite.took > 6 then
				table.remove(kite.took, 1)
			end
			if sheep then
				kite.sheep = true
				live.flight.sheep, live.flight.fell = true, 0
			else
				table.insert(kite.tail, Spot.KIND[item.kind])
				if #kite.tail > Config.SHOWN then
					table.remove(kite.tail, 1)
				end
				kite.n += 1
				live.flight.tail = kite.n
			end
			live.minutes[math.floor(t / 60)] = true
			dirty(id, key)
			if live.player then
				ctx.Net:Fire(live.player, "Caught", { id = item.id, kind = item.kind })
			end
		end
	end
end

local function fly(id: string, key: string, live: any, t: number, dt: number)
	local see, wind = row(id), winds[id]
	local kite, flight = see.kites[key], live.flight
	local size
	if live.player then
		size = Big:Size(Mount:Lead(live.player))
	else
		size = Folk.size(live, t, wind.gusts)
	end
	if size ~= kite.size then
		kite.size = size -- the others see her fly with it
		live.does[math.floor(t / 60)] = true
		dirty(id, key, "size")
	end
	live.size = size
	if Flight.step(flight, dt, t, size, kite.x, wind.gusts, Config.LAG, Wind.feast(t, wind.long)) >= 1 then
		kite.hay = Spot.near(kite.place)
		kite.gone, kite.sheep, flight.sheep = ctx:Exact(), false, false
		Flight.snap(flight, t, { Spot.hay(kite.place, kite.hay) })
		dirty(id, key)
	elseif kite.gone and Flight.flies(flight) then
		kite.gone = false
		dirty(id, key, "gone")
	end
	touch(id, key, live, t, size)
	local laid = kite.sheep and Flight.laid(flight, size)
	if laid then
		kite.sheep, flight.sheep = false, false
		live.sheeps += if laid == "gently" then 1 else 0
		dirty(id, key, "sheep")
		if live.player then
			ctx.Net:Fire(live.player, "Sheep", { gently = laid == "gently" })
		end
	end
end

-- What the hill makes of her size is not her doing.
local function made(id: string, key: string, live: any)
	local kite, size = row(id).kites[key], Big:Size(Mount:Lead(live.player))
	if kite.size ~= size then
		kite.size = size
		dirty(id, key, "size")
	end
end

-- There is room for one mountain on a mountain, and not for long.
local function mountains(id: string, now: number)
	local sits = nil
	for key, live in winds[id].kites do
		if live.player and live.size == 3 then
			live.sat = live.sat or now
			if now - live.sat > Config.SITS then
				Big:SetSize(live.player, Mount:Lead(live.player), 2)
				made(id, key, live)
				live.sat = nil
			else
				sits = live
			end
		else
			live.sat = nil
		end
	end
	for key, live in winds[id].kites do
		local lights = if sits and sits ~= live then Config.LESS else Config.LIGHTS
		if live.player and live.lights ~= lights then
			live.lights = lights
			Big:Play(live.player, lights, WHY)
			made(id, key, live)
		end
	end
end

-- Two who have hidden each other do not meet.
local function apart(a: any, b: any): boolean
	local Hud = ctx:GetSystem("Hud")
	return a.player ~= nil and b.player ~= nil and Hud ~= nil and Hud:Hidden(a.player, b.player)
end

local function noses(id: string, now: number)
	local see, wind = row(id), winds[id]
	local list = {}
	for key, live in wind.kites do
		if Flight.flies(live.flight) and live.size < 3 then
			table.insert(
				list,
				{ key = key, live = live, x = Spot.offset(see.kites[key].place) + live.flight.x }
			)
		end
	end
	for i, a in list do
		for j = i + 1, #list do
			local b = list[j]
			local reach = Config.CLOSE
				* (Config.SIZES[a.live.size + 1].studs + Config.SIZES[b.live.size + 1].studs)
			local one, two = a.live.flight, b.live.flight
			local far = math.sqrt((a.x - b.x) ^ 2 + (one.y - two.y) ^ 2 + (one.out - two.out) ^ 2)
			local pair = if a.key < b.key then a.key .. b.key else b.key .. a.key
			if
				far < math.min(reach, Config.CLOSEST)
				and now - (wind.met[pair] or -1e9) > Config.NOSES
				and not apart(a.live, b.live)
			then
				wind.met[pair] = now
				for _, both in { { a, b }, { b, a } } do
					local me, other = both[1], both[2]
					if me.live.player then
						me.live.noses = me.live.noses or {}
						if #me.live.noses < 2 then
							table.insert(me.live.noses, other.key)
						end
						ctx.Bus:Publish("Nosed", me.live.player, { other = other.key })
					end
				end
				ctx.Net:FireAll("Nosed", { hill = id, a = a.key, b = b.key })
			end
		end
	end
end

local function children(id: string)
	local hill, see = Config.HILLS[id], row(id)
	local players, count = 0, 0
	for _, kite in see.kites do
		if kite.user then
			players += 1
		else
			count += 1
		end
	end
	local want = if players >= 3 or #Mount:Within(hill.x, hill.z, NEAR) == 0 then 0 else Config.FOLK
	for n = 1, Config.FOLK do
		local key = "f" .. n
		local there = see.kites[key] ~= nil
		if there and count > want then
			remove(id, key)
			count -= 1
		elseif not there and count < want then
			for place = 2, Config.PLACES do -- the middle is for her
				local open, by = free(id, place)
				if open and not by then
					add(id, key, place, { line = Folk.LINES[id][n] })
					count += 1
					break
				end
			end
		end
	end
end

local ticks = 0
local function step()
	local now = ctx:Exact()
	ticks += 1
	local slow = ticks % 10 == 0
	for id, wind in winds do
		local line = ctx:Global().lines[id]
		if slow and line.sun ~= Spot.sun(now) then
			line.sun, line.things = Spot.sun(now), {}
			ctx:DirtyGlobal("lines", id)
		end
		local see = row(id)
		if not see then
			if slow then
				blows(id, now)
			end
			continue
		elseif now >= see.till then
			calm(id)
			continue
		end
		if slow then
			children(id)
			mountains(id, now)
		end
		if ticks % 2 == 0 then
			comes(id, now)
			noses(id, now)
		end
		local t = now - see.from
		local dt = math.clamp(t - (wind.last or t), 0, 0.5)
		wind.last = t
		for key, live in table.clone(wind.kites) do
			if live.player and Mount:Busy(live.player) ~= WHY then
				Kites:Let(live.player, "taken")
			else
				fly(id, key, live, t, dt)
			end
		end
	end
end

-- ─── ───────────────────────────────────────────────────────────────────────────────

function Kites.Init(context)
	ctx = context
	Bag, Big = ctx:GetSystem("Bag"), ctx:GetSystem("Big")
	Land, Mount = ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	table.clear(holds)
	table.clear(winds)
	local global = ctx:Global()
	global.hills, global.lines = {}, {}
	for id in Config.HILLS do
		winds[id] = { kites = {}, rest = 0, stood = {}, left = {}, met = {} }
		global.hills[id] = false
		global.lines[id] = { sun = Spot.sun(ctx:Exact()), things = {} }
	end
	ctx.Net:Handle("Stand", function(player, args)
		local kite, id = Kites:Of(player)
		if not kite then
			return {}
		elseif args.off then
			Kites:Let(player, "off")
			return {}
		end
		local x = math.clamp(math.round(args.x * 2) / 2, -Config.FAR, Config.FAR)
		if x ~= kite.x and x == x then
			kite.x = x
			local live = winds[id :: string].kites["u" .. player.UserId]
			live.does[math.floor((ctx:Exact() - row(id :: string).from) / 60)] = true
			dirty(id :: string, "u" .. player.UserId, "x")
		end
		return {}
	end)
	ctx:Every(TICK, step)
end

-- Her cap hangs over the hill on which the wind blows just now.
function Kites.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps then
		Caps:Register("kites", function(_player, land)
			for id, hill in Config.HILLS do
				if row(id) and (not land or hill.land == land) then
					return { x = hill.x, z = hill.z }
				end
			end
			return nil
		end)
	end
end

function Kites.PlayerRemoving(player)
	Kites:Let(player, "gone")
	for _, wind in winds do
		wind.stood[player], wind.left[player] = nil, nil
	end
end

return Kites

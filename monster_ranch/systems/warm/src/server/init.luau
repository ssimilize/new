--[[
	Warm, server: the hour of the small cold kitten. What happens stands in shared/Hour, where she and everybody is in shared/Ride.

	Save      day, glows, stars = what she has been thanked for today; trip = the day of her last ride; helped = lights in all
	Session   free = unix when her hand may again, back = unix when her light is home
	Global    now = false | Hour.see
	          rides = { [u<id>] = { n, of, kind = "rise" | "up" | "down", at, x, y, z, tx, tz } }     who is carried just now (Ride.path)
	          caught = { [s<k>] = unix }                stars that are out of the shoal until then
	          star = false | { land, x, z, points, till }     over the land where she was large, as many points as hands

	API
	  Warm:Now() -> see | nil
	  Warm:Come(land?, warm?) -> see            scenes and specs: she sits there now. Otherwise by the clock (Hour.at)

	Cheat     her client says "a light" and "this star"; where she is, how large and whether the light is hers says the server.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Opening = require(ReplicatedStorage.Content.Opening)
local Config = require(ReplicatedStorage.Systems.Warm.Config)
local Hour = require(ReplicatedStorage.Systems.Warm.Hour)
local Ride = require(ReplicatedStorage.Systems.Warm.Ride)

local Warm = {
	Name = "Warm",
	Dependencies = { "Bag", "Big", "Hills", "Land", "Mount" },
	OptionalDependencies = { "Caps" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, glows = 0, stars = 0, trip = 0, helped = 0 }
		end,
	},
}

local ctx, Bag, Big, Hills, Land, Mount
local hour: any = nil
local done = -1 -- the last hour that has been
local left = 0 -- so warm she has fallen asleep
local out: { [any]: number } = {} -- [player] = unix when her light flies home
local lent = 0
local waits = false -- a giant was up when she looked last

local function floor(x: number, z: number): number
	return Land:Floor(x, z)
end

function Warm:Now(): any
	return ctx:Global().now or nil
end

local function tell()
	ctx:Global().now = if hour then hour.see else false
	ctx:DirtyGlobal("now")
end

local function today(player: any): any
	local save, day = ctx:Section(player), ctx:Exact() // Lands.DAY
	if save.day ~= day then
		save.day, save.glows, save.stars = day, 0, 0
		ctx:Dirty(player, "day")
		ctx:Dirty(player, "glows")
		ctx:Dirty(player, "stars")
	end
	return save
end

local function pay(player: any, stars: number, why: string)
	stars = Bag:Add(player, "star", "all", stars, "warm")
	ctx.Net:Fire(player, "Thanks", { stars = stars, why = why })
end

function Warm:Come(land: string?, warm: number?): any
	local n = Hour.at(ctx:Exact())
	local open = {}
	for _, row in Lands.List do
		if Lands.open(row.id) and Config.STANDS[row.id] then
			table.insert(open, row.id)
		end
	end
	local where = land or Hour.land(n, open)
	hour = Hour.new(where, Config.STANDS[where], ctx:Exact(), warm or left)
	left = 0
	tell()
	return hour.see
end

-- ─── Who is carried ─────────────────────────────────────────────────────────────────

local function rides(): any
	return ctx:Global().rides
end

local function lift(player: any, kind: string, n: number, of: number, tx: number?, tz: number?): boolean
	local here = Mount:Where(player)
	if not here or not Mount:Take(player, "warm") then
		return false -- a fight, a dream: she stays where she is
	end
	rides()["u" .. player.UserId] = {
		n = n,
		of = of,
		kind = kind,
		at = ctx:Exact(),
		x = here.x,
		y = here.y,
		z = here.z,
		tx = tx,
		tz = tz,
	}
	ctx:DirtyGlobal("rides", "u" .. player.UserId)
	return true
end

local function arrive(player: any)
	local id = "u" .. player.UserId
	local row = rides()[id]
	if not row then
		return
	end
	rides()[id] = nil
	ctx:DirtyGlobal("rides", id)
	local at = if hour then Ride.path(hour.see, row, ctx:Exact(), floor) else nil
	Mount:Give(player, "warm")
	if at then
		Mount:Put(player, at.X, at.Y + 0.5, at.Z, "warm")
	end
	if row.kind ~= "down" then
		local save, day = today(player), ctx:Exact() // Lands.DAY
		ctx.Bus:Publish("Rode", player, { land = hour.see.land })
		if save.trip ~= day then
			save.trip = day
			ctx:Dirty(player, "trip")
			pay(player, Config.PAY.trip, "trip")
		end
	end
end

-- Is she on the head, or on a cloud beside it?
local function up(player: any): (boolean, number, number, number)
	local here = Mount:Where(player)
	if not here or not hour or hour.see.phase ~= "up" and hour.see.phase ~= "down" then
		return false, 0, 0, 0
	end
	local p = Ride.head(hour.see, if hour.see.phase == "up" then ctx:Exact() else hour.see.since, floor)
		:PointToObjectSpace(Vector3.new(here.x, here.y, here.z))
	local room = Ride.ROOM
	return math.max(math.abs(p.X), math.abs(p.Z)) <= room.half and p.Y >= room.low and p.Y <= room.high,
		p.X,
		p.Y,
		p.Z
end

local function rise()
	local see = hour.see
	-- Only who has given her something or has a hand on her now: whoever merely stands there is not asked, so he is not taken. He has the paw.
	local list = {}
	for _, player in Mount:Within(see.x, see.z, Config.HANDS) do
		if hour.helped[player.UserId] then
			table.insert(list, player)
		end
	end
	for n, player in list do
		lift(player, "rise", n, #list)
	end
	hour.first = #list
end

local function down()
	local see, list = hour.see, {}
	for _, player in ctx:Players() do
		if rides()["u" .. player.UserId] then
			arrive(player) -- she was still on her way up
		end
		if up(player) then
			table.insert(list, player)
		end
	end
	for n, player in list do
		local a = n / #list * 2 * math.pi
		lift(player, "down", n, #list, see.x + math.sin(a) * 34, see.z + math.cos(a) * 34)
	end
end

-- ─── Her hour ───────────────────────────────────────────────────────────────────────

local function people(): number
	return #ctx:Players()
end

-- She comes first: nobody awake and nobody called, and she calls at once, all else moves behind her ride. Otherwise she is the next.
local function claims(now: number)
	local long = Config.CALL + Config.RISE + Config.UP + Config.DOWN + Config.NAP
	Hour.claim(hour, Hills:Claim(now + 2, long, "warm", { first = true }))
end

local function heard(facts: { any }, now: number)
	local see = hour.see
	for _, fact in facts do
		if fact.what == "warm" then
			claims(now)
		elseif fact.what == "call" then
			ctx.Bus:Publish("Called", nil, { land = see.land, at = now })
		elseif fact.what == "rise" then
			rise()
		elseif fact.what == "up" then
			local points = 0
			for _ in hour.helped do
				points += 1
			end
			for _, player in ctx:Players() do
				arrive(player)
				if out[player] then -- up there everybody has all his lights
					out[player] = 0
				end
			end
			ctx:Global().star = {
				land = see.land,
				x = see.x,
				z = see.z,
				points = math.max(points, 1),
				till = now + Config.STAR,
			}
			ctx:DirtyGlobal("star")
		elseif fact.what == "down" then
			down()
		elseif fact.what == "sleepy" then
			left = see.warm
		elseif fact.what == "over" then
			hour = nil
		end
		ctx.Net:FireAll("Fact", fact)
	end
end

local function step()
	local now = ctx:Exact()
	for player, back in out do
		if now >= back then
			out[player] = nil
			Big:Leave(player, 0, "warm")
		end
	end
	local star = ctx:Global().star
	if star and now >= star.till then
		ctx:Global().star = false
		ctx:DirtyGlobal("star")
	end
	for _, player in ctx:Players() do
		local row = rides()["u" .. player.UserId]
		if row and row.kind ~= "rise" and now >= row.at + Ride.LONG[row.kind] then
			arrive(player)
		end
	end
	if not hour then
		local n, at = Hour.at(now)
		if n > done and now >= at and Opening.open("warm", at) then
			done = n
			Warm:Come()
			hour.see.till = at + Config.LONG
		end
		return
	end
	local see = hour.see
	-- He has gone home, perhaps early: she asks again. Only then, for whoever asks gives up the place that he had.
	local giant = Hills:Awake() ~= nil
	if waits and not giant and see.phase == "soon" and see.call - now > 7 then
		claims(now)
		tell()
	end
	waits = giant
	local warm = see.warm
	local facts = Hour.step(hour, now, people())
	heard(facts, now)
	if #facts > 0 or hour.see.warm ~= warm then
		tell()
	end
	if hour and hour.see.phase == "up" and now - lent > 1 then
		lent = now
		for _, player in ctx:Players() do -- tufts, slides and clouds are fast
			if up(player) then
				Mount:Lend(player, { studs = 150 }, 3)
			end
		end
	end
end

-- ─── What a client may ask ──────────────────────────────────────────────────────────

local function glow(player: any): any
	if not hour then
		return ctx:Fail("over")
	end
	local see, now = hour.see, ctx:Exact()
	if not Mount:Near(player, see.x, see.z, Config.REACH) then
		return ctx:Fail("far")
	elseif Mount:Busy(player) then
		return ctx:Fail("busy")
	end
	local costs = see.phase ~= "call"
	if costs and Hour.free(hour, player.UserId, now) > 0 then
		return ctx:Fail("rest")
	elseif costs and Big:Free(player) < 1 then
		return ctx:Fail("light")
	end
	local why = Hour.give(hour, player.UserId, now, people())
	if why then
		return ctx:Fail(why)
	end
	if costs then
		local session, save = ctx:Session(player), today(player)
		out[player] = now + Config.BACK
		Big:Leave(player, 1, "warm")
		session.back, session.free = now + Config.BACK, now + Config.REST
		ctx:DirtySession(player, "back")
		ctx:DirtySession(player, "free")
		save.helped += 1
		ctx:Dirty(player, "helped")
		if save.glows < Config.PAY.glows then
			save.glows += 1
			ctx:Dirty(player, "glows")
			pay(player, Config.PAY.glow, "glow")
		end
		ctx.Bus:Publish("Glowed", player, { land = see.land, glows = see.glows })
	end
	tell()
	ctx.Net:FireAll("Fact", { what = "glow", user = player.UserId })
	return { back = now + Config.BACK }
end

local function climb(player: any): any
	if not hour or hour.see.phase ~= "up" then
		return ctx:Fail("over")
	end
	local see = hour.see
	if see.since + Config.UP - ctx:Exact() < 8 then
		return ctx:Fail("over")
	elseif up(player) or not Mount:Near(player, see.x, see.z, Config.HANDS) then
		return ctx:Fail("far")
	end
	local seat = (hour.late or 0) + 1 -- each of them a place of his own, behind those who went with her
	if not lift(player, "up", ((hour.first or 0) + seat - 1) % 20 + 1, 1) then
		return ctx:Fail("busy")
	end
	hour.late = seat
	return {}
end

local function look(player: any, args: any): any
	local row = rides()["u" .. player.UserId]
	if not row or row.kind ~= "down" or ctx:Exact() - row.at > 2.5 or row.chosen then
		return ctx:Fail("late")
	end
	local see = hour.see
	-- Within the land and on dry ground; else she comes down beside the kitten.
	if
		(args.x - see.x) ^ 2 + (args.z - see.z) ^ 2 > Config.WIDE ^ 2
		or Lands.at and Lands.at(args.x, args.z) ~= see.land
		or Land:Water(args.x, args.z) > Land:Height(args.x, args.z)
	then
		return ctx:Fail("far")
	end
	row.tx, row.tz, row.chosen = args.x, args.z, true
	ctx:DirtyGlobal("rides", "u" .. player.UserId)
	return {}
end

local function catch(player: any, args: any): any
	local on, x, y, z = up(player)
	if not on or hour.see.phase ~= "up" then
		return ctx:Fail("over")
	end
	local now, id = ctx:Exact(), "s" .. args.k
	local caught = ctx:Global().caught
	if caught[id] and now < caught[id] then
		return ctx:Fail("gone")
	end
	local key = Mount:Lead(player)
	local size = if key then Big:Size(key) else 0
	local sx, sy, sz, kind = Ride.star(args.k, now - 0.15)
	local reach = Config.TAIL[size + 1] * 1.25 + 8 -- the line is late, she was a step further
	if (sx - x) ^ 2 + (sy - y) ^ 2 + (sz - z) ^ 2 > reach * reach then
		return ctx:Fail("far")
	end
	caught[id] = now + Config.AGAIN
	ctx:DirtyGlobal("caught", id)
	local save, worth = today(player), kind + 1
	local paid = math.min(worth, Config.PAY.stars - save.stars)
	if paid > 0 then
		save.stars += paid
		ctx:Dirty(player, "stars")
		pay(player, Config.PAY.star * paid, "star")
	end
	ctx.Net:FireAll("Fact", { what = "caught", user = player.UserId, k = args.k })
	return { worth = worth }
end

function Warm.Init(context)
	ctx = context
	Bag, Big, Hills, Land, Mount =
		ctx:GetSystem("Bag"),
		ctx:GetSystem("Big"),
		ctx:GetSystem("Hills"),
		ctx:GetSystem("Land"),
		ctx:GetSystem("Mount")
	hour, done, left, out, lent, waits = nil, -1, 0, {}, 0, false
	local global = ctx:Global()
	global.now, global.rides, global.caught, global.star = false, {}, {}, false
	Mount:Frames("warm_head", function(now)
		return if hour and hour.see.phase == "up" then Ride.head(hour.see, now, floor) else nil
	end, { half = Ride.ROOM.half, low = Ride.ROOM.low, high = Ride.ROOM.high, ground = Ride.back })
	ctx.Net:Handle("Glow", glow)
	ctx.Net:Handle("Up", climb)
	ctx.Net:Handle("Down", look)
	ctx.Net:Handle("Catch", catch)
	ctx:Every(0.25, step)
end

function Warm.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps and Firsts.ById.warm then -- her nightcap hangs over her, while she sits somewhere
		Caps:Register("warm", function(_player, land)
			local see = hour and hour.see
			local here = see
				and (see.phase == "cold" or see.phase == "soon")
				and (not land or see.land == land)
			return if here then { x = see.x, z = see.z } else nil
		end)
	end
end

function Warm.PlayerRemoving(player)
	out[player] = nil
	local id = "u" .. player.UserId
	if rides()[id] then
		rides()[id] = nil
		ctx:DirtyGlobal("rides", id)
	end
end

return Warm

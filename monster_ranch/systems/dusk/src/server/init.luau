--[[
	Dusk, server: when the giant comes, who is there with what body, and the thanks. What happens stands in shared/Visit.

	Save      met = { [giant] = how often she has helped him }
	Global    now = false | Visit.see

	API
	  Dusk:Now() -> see | nil
	  Dusk:Come(land?, at?, giant?, n?) -> see      scenes and specs: now, or at that time. Otherwise he comes by himself (Visit.due); Hills:Claim keeps
	                                    gongs and wonders out of his way

	Cheat     he sends nothing: where somebody is and how large says the server itself.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Costs = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Config = require(ReplicatedStorage.Systems.Dusk.Config)
local Visit = require(ReplicatedStorage.Systems.Dusk.Visit)
local Wishes = require(ReplicatedStorage.Systems.Dusk.Wishes)

local Dusk = {
	Name = "Dusk",
	Dependencies = { "Bag", "Big", "Hills", "Land", "Mount" },
	OptionalDependencies = { "Caps", "Friends" },
	Profile = {
		Version = 1,
		Default = function()
			return { met = {} }
		end,
	},
}

local JUMP = 30 -- seconds between two steps: then somebody has turned the clock
local DEEP = -100 -- studs: lower than that nobody is beside him

local ctx, Bag, Big, Hills, Land, Mount
local visit: any = nil
local last = 0
local met: string? = nil -- who has been here last
local come: { at: number, n: number, due: number }? = nil -- booked, not yet told
local beat, day = 0, 0 -- the last step
local away = -1 -- the evening on which he stays away
local places: { [any]: { number } } = {}

function Dusk:Now(): any
	return ctx:Global().now or nil
end

local function tell()
	ctx:Global().now = if visit then visit.see else false
	ctx:DirtyGlobal("now")
end

-- In which land the n-th one stands.
local function landOf(n: number): string
	local open = {}
	for _, row in Lands.List do
		if Lands.open(row.id) and Config.Stands[row.id] then
			table.insert(open, row.id)
		end
	end
	return open[n % #open + 1]
end

-- Where somebody finds a giant now or in a few minutes; else the meadow is empty and nothing hangs over it.
local function there(): any
	if visit then
		return if visit.see.mood == "goes" then nil else visit.see
	end
	local now = ctx:Exact()
	local due, n = Visit.due(now)
	if come then
		due, n = come.at, come.n
	elseif n == away or not Opening.open("dusk", due) then
		return nil
	end
	local land = landOf(n)
	return if due - now < Config.SOON
		then { land = land, x = Config.Stands[land].x, z = Config.Stands[land].z }
		else nil
end

-- nth: the how manieth it is. Counted when he was booked: the Hills may have put him off past his own time, and then `due` is the next one.
function Dusk:Come(land: string?, at: number?, who: string?, nth: number?): any
	local due, n = Visit.due(ctx:Exact())
	n = nth or n
	local known = {}
	for _, row in Config.Giants do
		if Opening.open(row.opens, at or due) then
			table.insert(known, row)
		end
	end
	local giant = who and Config.ById[who]
		or Visit.who(n, if #known > 0 then known else { Config.Giants[1] }, met)
	met = giant.id
	visit = Visit.new(giant.id, land or landOf(n), at or ctx:Exact(), ctx.Rng)
	last = ctx:Exact()
	tell()
	ctx.Bus:Publish("Came", nil, { giant = giant.id, land = visit.see.land, at = visit.see.at })
	return visit.see, due
end

local function gather(): { any }
	local list, Friends = {}, ctx:GetSystem("Friends")
	for _, player in ctx:Players() do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if at and at.y < DEEP then
			places[player] = nil -- she rides in the train far below the meadow: that is nowhere, and coming up again is no running
		elseif at and key then
			local size, was = Big:Size(key), places[player] or { at.x, at.z }
			table.insert(list, {
				user = player.UserId,
				x = at.x,
				z = at.z,
				up = at.y - Land:Floor(at.x, at.z),
				size = size,
				lights = Costs.cost(size),
				pool = Big:Pool(player),
				moved = math.sqrt((at.x - was[1]) ^ 2 + (at.z - was[2]) ^ 2),
				pals = if Friends then Friends:Out(player) else nil,
			})
			places[player] = { at.x, at.z }
		end
	end
	return list
end

local function thank(player: any)
	local share = Visit.share(visit, player.UserId)
	if share <= 0 or visit.paid and visit.paid[player.UserId] then
		return
	end
	visit.paid = visit.paid or {}
	visit.paid[player.UserId] = true -- by user: whoever comes back in the middle is somebody new, but has been thanked
	local see, save = visit.see, ctx:Section(player)
	local met = (save.met[see.giant] or 0) + 1
	save.met[see.giant] = met
	ctx:Dirty(player, "met", see.giant)
	local stars = Config.STARS[1] + (Config.STARS[2] - Config.STARS[1]) * share
	stars = Bag:Add(player, "star", "all", math.floor(stars / 10 + 0.5) * 10, "dusk")
	local gifts = Config.ById[see.giant].gifts
	local gift = gifts[(met - 1) % #gifts + 1]
	if Bag:Add(player, "thing", gift, 1, "dusk") <= 0 then
		gift = nil
	end
	ctx.Net:Fire(player, "Thanks", { share = share, stars = stars, gift = gift })
	ctx.Bus:Publish("Gone", player, { giant = see.giant, land = see.land, share = share })
	ctx:RequestSave(player)
end

-- He asks for his time once, long before he is due, and keeps out of gongs, wonders, the train and the hour of the cold kitten.
local function book(now: number)
	local due, n = Visit.due(now)
	if come and now >= come.at - Config.TOLD then
		local at, nth = come.at, come.n
		come = nil
		Dusk:Come(nil, at, nil, nth)
	elseif not come and n ~= away and due - now < Config.BOOKS and Opening.open("dusk", due) then
		-- Until he is told he may be moved: the cold kitten goes first as soon as she is warm (systems/warm).
		local at = Hills:Claim(due, Config.LONG, "dusk", {
			told = Config.TOLD,
			moves = function(later: number)
				if come then
					come.at = later
				end
			end,
		})
		if at - due < Config.LATE then
			come = { at = at, n = n, due = due }
		else
			away = n
			Hills:Claim(due, 0, "dusk") -- gives the time back
		end
	end
end

local function step()
	local now = ctx:Exact()
	local today, jumped = Calendar.day(now), beat ~= 0 and math.abs(now - beat) > JUMP
	-- The clock of the server was put right, or a new day has other lands and wonders: what was booked is given back and asked for anew.
	if jumped or today ~= day and come and now < come.due then
		if come or visit then
			Hills:Claim(now, 0, "dusk")
		end
		come, away = nil, -1
		if visit and (now < visit.see.at - Config.BOOKS or now > visit.see.at + Config.LONG) then
			visit = nil
			tell()
		end
	end
	beat, day = now, today
	if not visit then
		book(now)
		return
	end
	local dt = math.clamp(now - last, 0, 1)
	last = now
	if now < visit.see.at then
		return
	end
	local share, spot = visit.see.share, visit.see.spot
	visit.moved = false
	local facts = Visit.step(visit, now, dt, gather())
	for _, fact in facts do
		if fact.what == "joy" then
			for _, player in ctx:Players() do
				thank(player)
			end
		end
		ctx.Net:FireAll("Fact", fact)
	end
	if visit.over then
		visit = nil
		Hills:Claim(now, 0, "dusk") -- he has gone home early: the rest of his time is free again
		tell()
	elseif #facts > 0 or visit.moved or math.abs(visit.see.share - share) > 0 or visit.see.spot ~= spot then
		tell()
	end
end

function Dusk.Init(context)
	ctx = context
	Bag, Big, Hills, Mount =
		ctx:GetSystem("Bag"), ctx:GetSystem("Big"), ctx:GetSystem("Hills"), ctx:GetSystem("Mount")
	visit, come, met, away, places = nil, nil, nil, -1, {}
	beat, day = 0, 0
	ctx:Global().now = false
	-- The wafers of his tower are ground: whoever stands on one is lifted.
	Land = ctx:GetSystem("Land")
	Land:RegisterTop("dusk", function(x, z)
		local up = visit and Wishes.top(visit.see, x, z, ctx:Exact())
		return if up then Land:Floor(x, z) + up else nil
	end)
	ctx:Every(0.25, step)
end

function Dusk.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps then
		Caps:Register("dusk", function(_player, land)
			local at = there()
			return if at and (not land or at.land == land) then { x = at.x, z = at.z } else nil
		end)
	end
end

function Dusk.PlayerRemoving(player)
	places[player] = nil
	if visit then
		thank(player) -- whoever has to go before the end has earned it, too
	end
end

return Dusk

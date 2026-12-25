--[[
	Chords, server: six ways to a new friend in which several of you together make it right (design/wild/WAYS.md 8, 10, 20, 21, 29, 30).
	Each way is a module beside this file; here is what they share: for whom one is open, where friends stand, and the end of a way.

	Save      open = { [way] = true }        a cap has hung over it: from then on it is open, whatever she has
	          met = { [way] = true }         she has had it at least once
	          guest = false | {}             shared/Exchange
	Session   open = { [way] = true }        open for her and rested: her phone shows its pin only then
	Global    yawns                          shared/Yawn
	          shows                          shared/Braggart
	          soaked                         shared/Eared
	          twins                          shared/Twin
	          notes                          shared/Note
	          camps, guests                  shared/Exchange
	Actions   Dare { id }                    a ring against the braggart
	Hears     Friends.Joined, Big.Pool, Caps.Rose, Clouds.Soaked, Ring.Over, and what a guest can see (shared/Exchange TOPICS)

	API
	  Chords:Open(player, way) -> boolean
	  Chords:Place(player, way, land?) -> { x, z } | nil      where one is, or will be today: there its cap hangs
	  Chords:Begin(player, way, at?) -> id | nil       one is there now (specs, scenes, story)

	Cheats: an action only says what she touches; place, size and time are known by the server. A way that has
	given somebody a friend rests for her (Wild:Rest), also when she only helps.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Chords.Config)
local ExchangeRules = require(ReplicatedStorage.Systems.Chords.Exchange)
local Sites = require(script.Sites)

local WAYS = {
	yawn = require(script.Yawn),
	braggart = require(script.Braggart),
	earedCloud = require(script.Eared),
	twinEgg = require(script.Twin),
	missingNote = require(script.Note),
	exchange = require(script.Exchange),
}

local Chords = {
	Name = "Chords",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Wild" },
	OptionalDependencies = { "Caps", "Clouds", "Nests", "Ring" },
	Profile = {
		Version = 1,
		Default = function()
			return { open = {}, met = {}, guest = false }
		end,
	},
}

local ctx: any
local Big: any, Land: any, Mount: any, Friends: any, Wild: any
local ways: { [string]: any } = {}
local due: { [any]: number } = {} -- player -> when time alone may open something for her
local env: any

-- ─── For whom ────────────────────────────────────────────────────────────────────────

function Chords:Open(player: any, way: string): boolean
	local row, save = Config.OPEN[way], ctx:Section(player)
	return save ~= nil
		and (
			save.open[way] == true
			or #Friends:List(player) >= row.friends
			or row.pool ~= nil and Big:Pool(player) >= row.pool
			or Wild:Played(player) > row.late * 3600
		)
end

-- Open and rested, as `look` has found it: the ways ask this many times a second, and Open goes through the whole list of friends.
local function wants(player: any, way: string): boolean
	local session = ctx:Session(player)
	return session ~= nil and session.open ~= nil and session.open[way] == true
end

-- What is open for her changes when a friend or a light comes, when a cap has flown and when a way was hers. Two things come with time
-- alone, a rest that is over and her hours of play: `due` is when to look for them again.
local function look(player: any)
	local session, now = ctx:Session(player), {}
	if not due[player] or not session or not ctx:Section(player) then
		return -- she is not in yet
	end
	local new, resting, late = false, false, math.huge
	local played = Wild:Played(player)
	for way in ways do
		local open = Chords:Open(player, way)
		if not open then
			late = math.min(late, Config.OPEN[way].late * 3600 - played)
		elseif not Wild:Ready(player, way) then
			open, resting = false, true
		end
		now[way] = open or nil
		new = new or (session.open[way] == true) ~= open
	end
	due[player] = ctx:Exact() + (if resting then math.min(late + 1, Config.RESTS) else late + 1)
	if new then
		session.open = now
		ctx:DirtySession(player, "open")
	end
end

-- ─── Friends who were set down ───────────────────────────────────────────────────────

local function stand(key: string): any
	local user = Friends:Of(key)
	local owner = user and ctx:PlayerByUserId(user)
	for _, row in if owner then Friends:Out(owner) else {} do
		if row.key == key then
			return { key = key, x = row.x, z = row.z, size = row.size, owner = owner }
		end
	end
	return nil
end

local function stands(x: number, z: number, reach: number): { any }
	local list = {}
	for _, key in Friends:By(x, z, reach) do
		local one = stand(key)
		if one then
			table.insert(list, one)
		end
	end
	return list
end

-- ─── The end of a way ────────────────────────────────────────────────────────────────

-- true: she has it, on her list, in her paws, as an egg or as a heart. What broke is written in the log and is no yes.
-- The first of these families she lacks; else its egg, in the weather of this very moment; else a heart (WAYS.md 1, rule 4).
local function give(
	player: any,
	way: string,
	lines: { string },
	land: string,
	size: number,
	coat: string?
): boolean
	local save, Nests = ctx:Section(player), ctx:GetSystem("Nests")
	local wish = Friends:Wish(player, lines, land)
	local egg, heart = false, false
	local before = #Friends:List(player)
	Wild:Rest(player, way) -- before Give: when her ranch is full, that opens the way again
	local fine, why = pcall(function()
		if wish then
			wish.coat = coat
			Wild:Give(player, way, wish, size)
			return
		end
		local sky = coat or Land:Weather(land)
		egg = Nests ~= nil
			and Nests:Give(
					player,
					{ line = lines[1], coat = if sky ~= "clear" then sky else nil, way = way }
				)
				~= nil
		if not egg then
			heart = true
			Wild:Give(player, way, { line = lines[1], known = true }, size)
		end
	end)
	if not fine then
		ctx:Log("the gift of %s broke: %s", way, tostring(why))
		if #Friends:List(player) == before then
			look(player)
			return false
		end
	end
	if not save.met[way] then
		save.met[way] = true
		ctx:Dirty(player, "met", way)
	end
	local told = {
		way = way,
		line = if wish then wish.line else lines[1],
		stuff = if wish then wish.stuff else Lands.ById[land].stuff,
	}
	ctx.Bus:Publish("Met", player, table.clone(told))
	told.egg, told.heart = egg, heart
	ctx.Net:Fire(player, "Met", told)
	look(player)
	return true
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Chords:Place(player: any, way: string, land: string?): any
	return ways[way]:Where(player, land)
end

function Chords:Begin(player: any, way: string, at: any?): string?
	return ways[way]:Begin(player, at)
end

function Chords.Init(context)
	ctx = context
	Big, Land, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	Friends, Wild = ctx:GetSystem("Friends"), ctx:GetSystem("Wild")
	local sites = Sites.new(ctx, Land)
	env = {
		ctx = ctx,
		Big = Big,
		Land = Land,
		Mount = Mount,
		Friends = Friends,
		Wild = Wild,
		Sites = sites,
		Wants = wants,
		Give = give,
		Stand = stand,
		Stands = stands,
		Near = Sites.far,
		-- A cap has sent her, and she has not had it yet.
		Sent = function(player, way)
			local save = ctx:Section(player)
			return save.open[way] == true and not save.met[way]
		end,
		-- The largest size her own lights carry.
		Most = function(player)
			return BigRules.sizeOf(Big:Pool(player))
		end,
		Studs = function(size)
			return BigRules.SIZES[size + 1].studs
		end,
		-- Whoever is most at home there.
		Home = function(land)
			local row = Lands.ById[land]
			return { line = row.homes[1], stuff = row.stuff }
		end,
		Unseen = function(line)
			for _, at in line do
				if #Mount:Within(at.x, at.z, Config.HIDDEN) > 0 then
					return false
				end
			end
			return true
		end,
	}
	local global = ctx:Global()
	for _, name in { "yawns", "shows", "soaked", "twins", "notes", "camps", "guests" } do
		global[name] = {}
	end
	table.clear(ways)
	table.clear(due)
	for id, way in WAYS do
		local one = way.new(env)
		ways[id] = one
		Wild:RegisterWay(id, function(now)
			one:Look(now)
		end)
	end
	ctx:Every(0.2, function()
		local now = ctx:Exact()
		for _, way in ways do
			if way.Step then
				way:Step(now)
			end
		end
	end)
	ctx:Every(1, function()
		local now = ctx:Exact()
		for player, at in due do
			if now >= at then
				look(player)
			end
		end
	end)
	for _, topic in { "Friends.Joined", "Big.Pool" } do
		ctx.Bus:Subscribe(topic, function(player)
			if player then
				look(player)
			end
		end)
	end
	ctx.Net:Handle("Dare", function(player, args)
		return ways.braggart:Dare(player, args.id)
	end)
	ctx.Bus:Subscribe("Ring.Over", function(player, told)
		if told.kind == "rival" then
			ways.braggart:Over(player, told)
		end
	end)
	ctx.Bus:Subscribe("Clouds.Soaked", function(_, told)
		ways.earedCloud:Soaked(told)
	end)
	for topic in ExchangeRules.TOPICS do
		ctx.Bus:Subscribe(topic, function(player, payload)
			local deed = player and ExchangeRules.deed(topic, payload)
			if deed then
				ways.exchange:Did(player, deed)
			end
		end)
	end
	ctx.Bus:Subscribe("Caps.Rose", function(player, up)
		local save = player and ctx:Section(player)
		if save and ways[up.id] and not save.open[up.id] then
			save.open[up.id] = true
			ctx:Dirty(player, "open", up.id)
			look(player)
		end
	end)
end

function Chords.Start()
	local Caps = ctx:GetSystem("Caps")
	for id in if Caps then ways else {} do
		Caps:Register(id, function(player, land)
			return Chords:Place(player, id, land)
		end)
	end
end

function Chords.PlayerAdded(player: any)
	ctx:Session(player).open = {}
	ctx:DirtySession(player, "open")
	due[player] = 0
	look(player)
end

function Chords.PlayerRemoving(player: any)
	due[player] = nil
	ways.exchange:Gone(player)
end

return Chords

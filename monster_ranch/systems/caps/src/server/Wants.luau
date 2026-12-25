--[[
	Wants: what there is for her today when nobody sleeps any more. One source for each kind of shared/News; each names only what she can do now,
	in a land that is open, with the lights she has. Everything is read from the API of its system; what is not in this release is silent.

	  local wants = Wants.new(ctx, { row = fn(player, id) -> { land, x, z } | nil, places = { place of Tasks }, awake = fn(player, kind) })
	  wants:List(player, at, save, state) -> { item }        state as for Firsts.lacks (pool, friends, step ..) and day; not what lies under her feet
	  wants:Stays(player, up, save) -> { land, x, z } | nil  where the one that hangs is now; nil = there is nothing under it any more
	  wants:Stripe(id of a place) -> bit | 0                 the great weather over it just now, as a bit of save.stripes[id]
	  wants:Register(kind, fn(player) -> { { what, x, z, worth? } })      somebody else knows one more: a kind of its own, with a WORTH in News

	Cost: who is out there is written down once every five seconds for all players together, the golden things of a land once for ever.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Coats = require(ReplicatedStorage.Content.Coats)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Loves = require(ReplicatedStorage.Content.Loves)
local Memories = require(ReplicatedStorage.Content.Memories)
local Ways = require(ReplicatedStorage.Content.Ways)
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Providers = require(ReplicatedStorage.Packages.Providers)
local News = require(ReplicatedStorage.Systems.Caps.News)

local FRESH = 5 -- seconds one list of the wild ones is good for
local ROUND = 925 -- studs from the middle of a land to its corners
local HERE = 100 -- studs: what is so near she has before her eyes
local LONG = 3 -- own days
local WELL, CLEAN = 2, 4 -- the second and the third flag (systems/tasks server/Flags)

-- First times that happen at the place of a row of Firsts. Those of tasks say it themselves (KINDS memory).
local MEMORY = {
	bath = "bath",
	seesaw = "seesaw",
	hollow = "hollow",
	rival = "rival",
	cup = "cup",
	dream = "dream",
	egg = "pair",
	duet = "duet",
}

local ways: { [string]: boolean } = {}
for _, way in Ways.List do
	ways[way.id] = true
end

local bitOf: { [string]: number } = {} -- the place in the list is in every save, as in the book of Friends
for index, coat in Coats.List do
	bitOf[coat.id] = 2 ^ (index - 1)
end

local Wants = {}
Wants.__index = Wants

function Wants.new(ctx: any, env: any): any
	return setmetatable({
		ctx = ctx,
		env = env,
		wild = { at = -math.huge, list = {} },
		gold = {}, -- [land] = { [recipe] = { row } }
		more = {}, -- [kind] = Providers
	}, Wants)
end

function Wants:Register(kind: string, fn: (any) -> { any }): () -> ()
	assert(News.WORTH[kind], "caps: this kind has no worth in shared/News: " .. tostring(kind))
	self.more[kind] = self.more[kind] or Providers.new("Caps news " .. kind)
	return self.more[kind]:Register("where", fn)
end

-- The shared half of a system that runs.
function Wants:_of(system: string, module: string): any
	local folder = self.ctx:GetSystem(system) and ReplicatedStorage.Systems:FindFirstChild(system)
	local it = folder and folder:FindFirstChild(module)
	return it and require(it)
end

-- ─── The sources ─────────────────────────────────────────────────────────────────────

function Wants:_wild(): { any }
	local Wild, now = self.ctx:GetSystem("Wild"), self.ctx:Now()
	if now - self.wild.at >= FRESH then
		local list = {}
		for _, land in if Wild and Wild.Near then Lands.List else {} do
			for _, row in if Lands.open(land.id) then Wild:Near(land.x, land.z, ROUND) else {} do
				if row.size <= 2 and not row.way and not row.only and Lands.at(row.x, row.z) == land.id then
					table.insert(list, row)
				end
			end
		end
		self.wild = { at = now, list = list }
	end
	return self.wild.list
end

-- The same for families and pages: the nearest wild one of each `what`. of(row) -> what | nil
function Wants:_herd(player: any, at: any, state: any, kind: string, of: (any) -> string?): { any }
	local Wild = self.ctx:GetSystem("Wild")
	local best: { [string]: any }, far = {}, {} :: { [string]: number }
	for _, row in self:_wild() do
		local what = of(row)
		local d = (row.x - at.x) ^ 2 + (row.z - at.z) ^ 2
		if what and d < (far[what] or math.huge) and Big.cost(row.size) <= state.pool then
			if not Wild:Waits(player, row.key) then
				best[what] = { kind = kind, what = what, x = row.x, z = row.z, key = row.key }
				far[what] = d
			end
		end
	end
	local list = {}
	for _, item in best do
		table.insert(list, item)
	end
	return list
end

local SOURCES: { [string]: (any, any, any, any, any) -> { any } } = {}

function SOURCES.family(self, player, at, _, state)
	local Friends, Wild = self.ctx:GetSystem("Friends"), self.ctx:GetSystem("Wild")
	if not Friends or not Friends.Has or not Wild then
		return {}
	end
	local has: { [string]: boolean } = {}
	local function known(line: string): boolean
		if has[line] == nil then
			has[line] = Friends:Has(player, line)
		end
		return has[line]
	end
	local list = self:_herd(player, at, state, "family", function(row)
		return if known(row.line) then nil else row.line
	end)
	-- Who is not out there may come by one of the ways, once that way has rested.
	local lacks = false
	for _, line in Lines.List do
		lacks = lacks or not known(line.id)
	end
	for _, way in if lacks and Wild.Ready then Ways.List else {} do
		local row = Firsts.ById[way.id]
		if row and state.done[way.id] and Wild:Ready(player, way.id) then
			local there = self.env.row(player, way.id)
			if there then
				table.insert(list, {
					kind = "family",
					what = "way_" .. way.id,
					id = way.id,
					x = there.x,
					z = there.z,
				})
			end
		end
	end
	return list
end

function SOURCES.page(self, player, at, _, state)
	local Friends = self.ctx:GetSystem("Friends")
	if not Friends or not Friends.Has then
		return {}
	end
	local mine: { [string]: boolean } = {}
	for _, id in if Friends.HasPage then {} else Friends:List(player) do
		local one = Friends:Get(player, id)
		if one then
			mine[one.line .. "_" .. one.stuff] = true
		end
	end
	return self:_herd(player, at, state, "page", function(row)
		local page = row.line .. "_" .. row.stuff
		if mine[page] == nil then
			mine[page] = not Friends:Has(player, row.line) -- a family she lacks is more than a page
				or Friends.HasPage ~= nil and Friends:HasPage(player, row.line, row.stuff)
		end
		return if mine[page] then nil else page
	end)
end

function SOURCES.look(self, player, at, _, state)
	local Friends, Land = self.ctx:GetSystem("Friends"), self.ctx:GetSystem("Land")
	if not Friends or not Friends.Worn or not Land or not Land.WeatherAt then
		return {}
	end
	local worn: { [string]: boolean } = {}
	return self:_herd(player, at, state, "look", function(row)
		local coat = row.coat or Land:WeatherAt(row.x, row.z)
		if coat == "clear" then
			return nil
		end
		local look = row.line .. "_" .. coat
		if worn[look] == nil then
			worn[look] = not Friends:Has(player, row.line) or Friends:Worn(player, row.line, coat)
		end
		return if worn[look] then nil else look
	end)
end

-- A page she has, by somebody who stands now in a weather that this page has never seen.
function SOURCES.coat(self, player, at, _, state)
	local Friends, Land = self.ctx:GetSystem("Friends"), self.ctx:GetSystem("Land")
	if not Friends or not Friends.Worn or not Friends.HasPage or not Land or not Land.WeatherAt then
		return {}
	end
	local known: { [string]: boolean } = {}
	return self:_herd(player, at, state, "coat", function(row)
		local coat = row.coat or Land:WeatherAt(row.x, row.z)
		if not bitOf[coat] then
			return nil
		end
		local page = row.line .. "_" .. row.stuff .. "_" .. coat
		if known[page] == nil then -- a page she lacks, or a look nobody of this family wore, is more than this
			known[page] = not Friends:HasPage(player, row.line, row.stuff)
				or not Friends:Worn(player, row.line, coat)
				or Friends:HasPage(player, row.line, row.stuff, coat)
		end
		return if known[page] then nil else page
	end)
end

-- A family she knows, never beaten in the body it loves; and she can be that.
function SOURCES.love(self, player, at, save, state)
	local Friends = self.ctx:GetSystem("Friends")
	if not self.ctx:GetSystem("Ring") or not Friends or not Friends.Has then
		return {}
	end
	return self:_herd(player, at, state, "love", function(row)
		local body = Loves[row.line]
		local new = body
			and not save.knows["love " .. row.line]
			and Big.cost(body) <= state.pool
			and Friends:Has(player, row.line)
		return if new then row.line else nil
	end)
end

function SOURCES.champion(self, player, _, _, state)
	local Folk, Story, Cast =
		self.ctx:GetSystem("Folk"), self.ctx:GetSystem("Story"), self:_of("Folk", "Cast")
	local list = {}
	for who, one in if Folk and Folk.Beaten and Folk.Where and Story and Cast then Cast.Champions else {} do
		if
			Lands.open(one.land)
			and not Folk:Beaten(player, who)
			and state.friends >= #one.team
			and state.pool >= Big.cost(one.size)
			and Story:Hearts(player, one.land) >= one.hearts
		then
			local x, z = Folk:Where(who)
			if x then
				table.insert(list, { kind = "champion", what = who, x = x, z = z })
			end
		end
	end
	return list
end

-- Once a day at each fire; whom she finds there is somebody else tomorrow.
function SOURCES.fire(self, _, _, save, state)
	local Folk, list = self.ctx:GetSystem("Folk"), {}
	for _, land in if Folk and Folk.Camp and state.friends >= 3 then Lands.List else {} do
		local there = Lands.open(land.id)
			and save.knows["fire " .. land.id] ~= Calendar.day(self.ctx:Now())
			and Folk:Camp(land.id)
		if there then
			table.insert(list, { kind = "fire", what = land.id, x = there.x, z = there.z })
		end
	end
	return list
end

function SOURCES.wonder(self, _, _, save)
	local list = {}
	for _, land in if self.ctx:GetSystem("Hills") then Wonders.of(Calendar.day(self.ctx:Now())) else {} do
		if not save.knows["wonder " .. land] then
			local world, row = Lands.ById[land], Wonders.ById[land]
			table.insert(list, { kind = "wonder", what = land, x = world.x + row.x, z = world.z + row.z })
		end
	end
	return list
end

function SOURCES.hill(self, player)
	local Hills, Config = self.ctx:GetSystem("Hills"), self:_of("Hills", "Config")
	if not Hills or not Hills.Next or not Config then
		return {}
	end
	local next = Hills:Next()
	local key = next and "g_" .. next.land .. "_" .. next.hill
	local row = key and Config.ByKey[key]
	if not row or Hills:Knows(player, key) then
		return {}
	end
	return { { kind = "hill", what = key, x = row.x, z = row.z } }
end

-- Of all golden things those for which want(recipe) says a `what`, each the nearest one she does not stand at.
function Wants:_golden(at: any, kind: string, want: (string) -> string?): { any }
	local Land, Twelve = self.ctx:GetSystem("Land"), self:_of("Land", "Twelve")
	local list = {}
	for _, land in if Land and Land.All and Twelve then Lands.List else {} do
		if not Lands.open(land.id) or not Twelve[land.id] then
			continue
		end
		local kinds = self.gold[land.id]
		if not kinds then
			kinds = {}
			for _, row in Land:All(land.id) do
				if row.natural and Twelve.has(row.recipe) then
					kinds[row.recipe] = kinds[row.recipe] or {}
					table.insert(kinds[row.recipe], row)
				end
			end
			self.gold[land.id] = kinds
		end
		for recipe, rows in kinds do
			local what = want(recipe)
			if what then
				local best, far = nil, math.huge
				for _, row in rows do
					local d = (row.x - at.x) ^ 2 + (row.z - at.z) ^ 2
					if d < far and d > HERE ^ 2 then
						best, far = row, d
					end
				end
				if best then
					table.insert(list, { kind = kind, what = what, x = best.x, z = best.z })
				end
			end
		end
	end
	return list
end

function SOURCES.gold(self, _, at, save)
	return self:_golden(at, "gold", function(recipe)
		return if save.knows["gold " .. recipe] then nil else recipe
	end)
end

-- One she has touched, in the smallest body she can be and has not been there.
function SOURCES.body(self, _, at, save, state)
	return self:_golden(at, "body", function(recipe)
		for size = 0, if save.knows["gold " .. recipe] then 3 else -1 do
			local what = recipe .. "_" .. size
			if Big.cost(size) <= state.pool and not save.knows["body " .. what] then
				return what
			end
		end
		return nil
	end)
end

function SOURCES.flag(self, player, _, _, state)
	local Tasks, Config = self.ctx:GetSystem("Tasks"), self:_of("Tasks", "Config")
	local flags = if Tasks and Tasks.Flags then Tasks:Flags(player) else {}
	local list = {}
	for _, place in if Config then self.env.places() else {} do
		local kind = Config.KINDS[place.kind]
		local won = flags[place.id] and flags[place.id].won or 0
		local lacks = (if bit32.band(won, WELL) == 0 then 1 else 0)
			+ (if bit32.band(won, CLEAN) == 0 then 1 else 0)
		if
			kind
			and kind.well
			and lacks > 0
			and not place.later
			and Lands.open(place.land)
			and not (kind.bodies and (state.friends < 2 or state.pool < 4))
			and self.env.awake(player, place.kind)
		then
			table.insert(list, {
				kind = "flag",
				what = place.id,
				x = place.x,
				z = place.z,
				cap = Firsts.ById[place.kind] and place.kind or nil,
				worth = if won == 0 then 1 elseif lacks == 1 then 0.7 else 0.4,
			})
		end
	end
	return list
end

-- A place she has won before, under a great weather she has never won it in.
function SOURCES.stripe(self, player, _, save, state)
	local Tasks, Config, Land =
		self.ctx:GetSystem("Tasks"), self:_of("Tasks", "Config"), self.ctx:GetSystem("Land")
	local flags = if Tasks and Tasks.Flags and Land and Land.WeatherAt then Tasks:Flags(player) else {}
	local list = {}
	for _, place in if Config then self.env.places() else {} do
		local kind = Config.KINDS[place.kind]
		if
			flags[place.id]
			and kind
			and not place.later
			and Lands.open(place.land)
			and not (kind.bodies and (state.friends < 2 or state.pool < 4))
			and self.env.awake(player, place.kind)
		then
			local coat = Land:WeatherAt(place.x, place.z)
			if bitOf[coat] and bit32.band(save.stripes[place.id] or 0, bitOf[coat]) == 0 then
				table.insert(
					list,
					{ kind = "stripe", what = place.id .. "_" .. coat, x = place.x, z = place.z }
				)
			end
		end
	end
	return list
end

function Wants:Stripe(id: string): number
	local Land = self.ctx:GetSystem("Land")
	for _, place in if Land and Land.WeatherAt then self.env.places() else {} do
		if place.id == id then
			return bitOf[Land:WeatherAt(place.x, place.z)] or 0
		end
	end
	return 0
end

-- Tonight's giant and this morning's Hill, once she knows from their first cap how that goes.
function SOURCES.giant(self, player, _, save, state)
	local Dusk = self.ctx:GetSystem("Dusk")
	local now = Dusk and state.done.dusk and state.pool >= 3 and Dusk:Now()
	local there = now and not save.knows["giant " .. now.giant] and self.env.row(player, "dusk")
	return if there then { { kind = "giant", what = now.giant, x = there.x, z = there.z } } else {}
end

function SOURCES.need(self, _, _, save, state)
	local Care, Config = self.ctx:GetSystem("Care"), self:_of("Hills", "Config")
	local list = {}
	for _, land in if Care and Config and state.done.care and state.pool >= 3 then Lands.List else {} do
		local now = Lands.open(land.id) and Care:Now(land.id)
		local what = now and now.stage ~= "shines" and now.key .. "_" .. now.kind
		local row = what and not save.knows["need " .. what] and Config.ByKey[now.key]
		if row then
			table.insert(list, { kind = "need", what = what, x = row.x, z = row.z })
		end
	end
	return list
end

-- The cups have another rule every week; the first ring won under it sews its patch on her belt.
function SOURCES.patch(self, player, _, _, state)
	local Folk = self.ctx:GetSystem("Folk")
	local rule = Folk and Folk.Rule and state.done.cup and state.friends >= 3 and Folk:Rule(player)
	local there = rule and self.env.row(player, "cup")
	return if there then { { kind = "patch", what = "r" .. rule, x = there.x, z = there.z } } else {}
end

-- At home: something she has all for and has never built (home says what), and the places hers would dream of.
function SOURCES.toy(self, player)
	local Home = self.ctx:GetSystem("Home")
	local recipe = Home and Home.Unbuilt and Home:Unbuilt(player)
	local x, z
	if recipe then
		x, z = Home:Spot(player, 0, 0)
	end
	return if x then { { kind = "toy", what = recipe, x = x, z = z } } else {}
end

function SOURCES.dream(self, player, _, _, state)
	local Dreams = self.ctx:GetSystem("Dreams")
	local there = Dreams and Dreams.Fresh and state.done.dream and self.env.row(player, "dream")
	local list = {}
	for _, place in if there then Dreams:Fresh(player) else {} do
		table.insert(list, { kind = "dream", what = place, x = there.x, z = there.z })
	end
	return list
end

function SOURCES.memory(self, player, at, _, state)
	local Friends, Config = self.ctx:GetSystem("Friends"), self:_of("Tasks", "Config")
	if not Friends or not Friends.Team then
		return {}
	end
	local lacks: { [string]: number } = {}
	for _, id in Friends:Team(player) do
		local one = Friends:Get(player, id)
		for _, memory in Memories.List do
			if one and one.memories and not one.memories[memory.id] then
				lacks[memory.id] = (lacks[memory.id] or 0) + 1
			end
		end
	end
	local list = {}
	for kind, n in lacks do
		local there
		local row = MEMORY[kind] and Firsts.ById[MEMORY[kind]]
		if row then
			-- She has been let in there before: a first time of a friend must not run ahead of hers.
			there = state.done[row.id]
				and Firsts.lacks(row, setmetatable({ done = {} }, { __index = state })) == nil
				and self.env.row(player, row.id)
		elseif Config then
			local far = math.huge
			for _, place in self.env.places() do
				local d = (place.x - at.x) ^ 2 + (place.z - at.z) ^ 2
				if
					Config.KINDS[place.kind].memory == kind
					and not place.later
					and d < far
					and Lands.open(place.land)
					and self.env.awake(player, place.kind)
				then
					there, far = place, d
				end
			end
		end
		if there then
			table.insert(list, {
				kind = "memory",
				what = kind,
				x = there.x,
				z = there.z,
				worth = n / 3,
			})
		end
	end
	return list
end

function SOURCES.wish(self, player, _, _, state)
	local Village, Home = self.ctx:GetSystem("Village"), self.ctx:GetSystem("Home")
	local list = {}
	for _, ask in if Village and Village.Asks and Home and Home.Spot then Village:Asks(player) else {} do
		if not ask.met and not ask.wait and Big.cost(ask.size or 0) <= state.pool then
			local piece = ask.slot and Home:Pieces(player)[ask.slot]
			local x, z = Home:Spot(player, if piece then piece.x else 0, if piece then piece.z else 0)
			if x then
				table.insert(list, { kind = "wish", what = ask.wish, x = x, z = z })
			end
		end
	end
	return list
end

-- The sleepers she has walked past, and what she has not done for LONG (state.loose: not today). Not the ways to a friend: they come when they have rested (family).
function SOURCES.again(self, player, _, save, state)
	local list = {}
	for _, row in Firsts.List do
		local woken = save.last[row.id] or save.woken[row.id]
		local seen = if woken then { __index = state } else nil
		if
			(
				if woken
					then state.day - woken >= (if state.loose then 1 else LONG) and not ways[row.id]
					else save.been[row.id]
			) and Firsts.lacks(row, if seen then setmetatable({ done = {} }, seen) else state) == nil
		then
			local there = self.env.row(player, row.id)
			if there then
				table.insert(list, {
					kind = "again",
					what = row.id,
					id = row.id,
					x = there.x,
					z = there.z,
					worth = if woken then 0 else 1,
				})
			end
		end
	end
	return list
end

-- ─── What others ask ─────────────────────────────────────────────────────────────────

function Wants:_ask(kind: string, player: any, at: any, save: any, state: any): { any }
	local list = {}
	if SOURCES[kind] then
		local ok, said = xpcall(SOURCES[kind], debug.traceback, self, player, at, save, state)
		if ok then
			list = said
		elseif not self.broken then
			self.broken = true
			warn("[Caps] " .. kind .. ": " .. tostring(said)) -- one neighbour that breaks takes nothing from the others
		end
	end
	for _, more in if self.more[kind] then self.more[kind]:List(player) else {} do
		for _, item in more do
			table.insert(list, { kind = kind, what = item.what, x = item.x, z = item.z, worth = item.worth })
		end
	end
	return list
end

function Wants:List(player: any, at: any, save: any, state: any): { any }
	local list = {}
	for kind in News.WORTH do
		for _, item in self:_ask(kind, player, at, save, state) do
			item.land = Lands.at(item.x, item.z)
			if Lands.open(item.land) and (item.x - at.x) ^ 2 + (item.z - at.z) ^ 2 > HERE ^ 2 then
				table.insert(list, item)
			end
		end
	end
	table.sort(list, function(a, b) -- the seed decides between equals, never the order in a table
		return News.key(a) < News.key(b)
	end)
	return list
end

-- Is this wild one still what the cap has promised? The rain may be over, and its number may belong to somebody else.
function Wants:_is(kind: string, what: string, row: any): boolean
	if kind == "family" or kind == "love" then
		return row.line == what
	elseif kind == "page" then
		return row.line .. "_" .. row.stuff == what
	elseif kind == "look" or kind == "coat" then
		local Land = self.ctx:GetSystem("Land")
		local coat = row.coat or Land and Land:WeatherAt(row.x, row.z) or "clear"
		return row.line .. (if kind == "coat" then "_" .. row.stuff else "") .. "_" .. coat == what
	end
	return true
end

function Wants:Stays(player: any, up: any, save: any, state: any): any
	local kind, what = string.match(up.id, "^news (%S+) (.+)$")
	if not kind then
		return nil
	end
	if up.key then -- one that walks about
		local Wild = self.ctx:GetSystem("Wild")
		local row = Wild and Wild:Get(up.key)
		if row and self:_is(kind, what, row) then
			return { land = Lands.at(row.x, row.z), x = row.x, z = row.z, key = up.key }
		end
	elseif kind == "gold" or kind == "body" or kind == "flag" then
		return up -- what never moves
	elseif kind == "hill" then
		local Hills = self.ctx:GetSystem("Hills")
		local awake = Hills and Hills:Awake()
		if awake and awake.key == what then
			return up
		end
	end
	for _, item in self:_ask(kind, player, up, save, state) do
		if item.what == what then
			return { land = Lands.at(item.x, item.z), x = item.x, z = item.z, key = item.key }
		end
	end
	return nil
end

return Wants

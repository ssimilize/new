--[[
	Friends, server: the monsters a player owns, what each of them can hold, and what each family thinks of her.

	Save      monsters = { [m<n>] = { line, stuff, coat = false | id, hat = false | id, name = "", way, at, start = 0..3,
	                                  memories = { [kind] = "<land> <size> <day>" } } },        where it was, how large, which day (unix / 86400)
	          next, team = { id }, trust = { [line] = hearts }, book = { [line .. "_" .. stuff] = bits },
	                    a page: bit 0 = in its plain coat, then the ten looks in the order of content/Coats
	          wardrobe = { ["coat_" .. id | "hat_" .. id] = true }
	          named = when she last gave a name (all of them share one clock), in a monster also given = a name that waits for the filter
	          grown = true: her three have grown once by themselves, the evening her twelfth light came (server/Abreast)
	Global    out = { [key] = { x, z, r } }          the ones that were set down
	          packs = { [u<id>] = { { key, line, stuff, coat, hat } } }     the other two of every player's team: everybody sees them;
	          where they run is up to each screen

	Every player has Big Mama from the first minute. A new friend walks along at once while there is room in the team.

	API
	  Friends:Join(player, { line, stuff, coat?, way, start?, hat?, tell? }) -> id | nil
	      tell = true: nothing else on her screen says so, a label does
	      start = what it can hold from the first day: a wild one its size, a hatched one 0, Big Mama 3
	  Friends:Get(player, id) -> row in monsters | nil          Friends:List(player) -> { id }
	  Friends:Team(player) -> { id }                            one to three, the first is the lead        Friends:Lead(player) -> id
	  Friends:Key(player, id) -> m_<user>_<n>                   Friends:Of(key) -> user id, id
	  Friends:Holds(player, id) -> 0..3                         what it holds for good; larger it gets dizzy (Big)
	  Friends:Remember(player, kind, id?) -> count              without id the whole team; each kind (content/Memories) once for each monster
	  Friends:Trust(player, line, hearts) -> hearts, full       Friends:Knows(player, line) -> boolean
	  Friends:Wish(player, { line }, land) -> { line, stuff } | nil      who comes to her by a way (WAYS.md 1, rule 4): the first of
	                                                            these families she lacks, else one she lacks in the stuff of this land
	  Friends:Page(player, line, stuff, look?) -> new, first    it is in her book now, in this look (a coat's id); first = the page is new
	  Friends:Families(player) -> n                             of how many families she has had a friend; only those whose own land is open
	  Friends:Looks(player) -> { [coat] = true }                the looks in her book        Friends:Full(player) -> boolean   no room at home
	  Friends:Has(player, line) -> boolean                      a page of this family, in any stuff
	  Friends:Worn(player, line, coat) -> boolean               this family has been in her book in this look, in any stuff
	  Friends:MayMove(from, id, to, swap?) -> boolean, why           what Move would say, without moving
	  Friends:Kin(player, stuff) -> n                           of how many in this stuff; 12, 24 and 36 sew silver into its land
	  Friends:HasPage(player, line, stuff, look?) -> boolean    her book knows this family in this stuff; with a look (a coat's id): in this look
	  Friends:Own(player, "coat" | "hat", id)                   from now on she may dress them in it
	  Friends:Out(player) -> { { id, key, x, z, size } }        Friends:By(x, z, reach) -> { key }: who stands there
	  Friends:Order(player, { id }) -> boolean, why             who goes along, the first is the lead: the action Team for systems
	  Friends:Whistle(player, id?)                              it comes back, its lights too
	  Friends:Leave(player, id) -> boolean                      out of the team, still hers; never the last one
	  Friends:Move(from, id, to) -> new id | nil, why           for good, both saves or none (ctx.Handover); yields. why: "mama" "last"
	      "team" "full" "away" "busy" "store" "later" (settled within minutes); instead of the id true: it waits in the other save
	      it takes along its first times and what it wears, not its given name; the coat stays on it and is not in the new wardrobe
	  Friends:Swap(a, id of a, b, id of b) -> new id at b, new id at a | nil, nil, why       both at once, else as Move
	  Friends:RegisterPost(name, fn(player, id) -> boolean)     true = it works at home: its lights come from the purse "home"
	  Friends:RegisterBlock(name, fn(player, what) -> boolean)  true = the team stays as it is now (what: "team" "set")
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Memories = require(ReplicatedStorage.Content.Memories)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Toys = require(ReplicatedStorage.Content.Toys)
local Ways = require(ReplicatedStorage.Content.Ways)
local Providers = require(ReplicatedStorage.Packages.Providers)
local Config = require(ReplicatedStorage.Systems.Friends.Config)
local Abreast = require(script.Abreast)
local Firsts = require(script.Firsts)

-- Which bit of a page a look has. The place in the list is in every save: a new coat goes to its end, never between.
local bitOf: { [string]: number } = {}
for index, coat in Coats.List do
	bitOf[coat.id] = 2 ^ index
end
-- Who is here, from its own PlayerAdded on. The kernel's PlayerByUserId knows somebody only after all of them have run, and whoever asks
-- how large a friend may be in between (Big, when Work puts it back to its place) must not hear "nobody's".
local owners: { [number]: any } = {}

local Friends = {
	Name = "Friends",
	Dependencies = { "Big" },
	OptionalDependencies = { "Bag", "Clouds", "Land", "Story", "Mount" },
	Profile = {
		Version = 2,
		Migrate = function(old)
			for page in old.book do
				old.book[page] = 1 -- it only said that it was there: in its plain coat
			end
			return old
		end,
		Default = function()
			return {
				monsters = {},
				next = 1,
				team = {},
				trust = {},
				book = {},
				wardrobe = {},
				under = {},
				lost = {},
				wise = {},
				named = 0,
				grown = false,
			}
		end,
	},
}

local ctx: any
local Big: any
local blocks: any
local posts: any
local homeward: string? = nil -- the body whose lights go home just now

local function save(player: any): any
	return ctx:Section(player)
end

local function key(player: any, id: string): string
	return "m_" .. player.UserId .. "_" .. string.sub(id, 2)
end

-- Where the player stands. Others' positions come with their figure, so this is the one the engine knows.
-- Mount knows it better: its place is checked, the figure belongs to the client.
local function where(player: any): (number?, number, number)
	local Mount = ctx:GetSystem("Mount")
	local at = Mount and Mount.Where and Mount:Where(player)
	if at then
		return at.x, at.z, at.r or 0
	end
	local body = player.Character
	local root = body and body:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil, 0, 0
	end
	local place = root.CFrame
	return place.X, place.Z, math.atan2(-place.LookVector.X, -place.LookVector.Z)
end

function Friends:RegisterBlock(name: string, fn)
	return blocks:Register(name, fn)
end

function Friends:RegisterPost(name: string, fn)
	return posts:Register(name, fn)
end

local function works(player: any, id: string): boolean
	if table.find(save(player).team, id) then
		return false
	end
	for _, yes in posts:List(player, id) do
		if yes then
			return true
		end
	end
	return false
end

-- The other two, for everybody to see.
local function pack(player: any)
	local list = {}
	for i, id in save(player).team do
		local one = save(player).monsters[id]
		if i > 1 and one then
			table.insert(list, {
				key = key(player, id),
				line = one.line,
				stuff = one.stuff,
				coat = one.coat,
				hat = one.hat, -- its given name is hers alone (PEOPLE.md 4): others read that of its family
			})
		end
	end
	local name = "u" .. player.UserId
	ctx:Global().packs[name] = list
	ctx:DirtyGlobal("packs", name)
end

local function changed(player: any)
	pack(player)
	ctx.Bus:Publish("Team", player, {})
end

-- In the ring all three may take part, and nobody else comes along or goes.
local function fights(player: any): boolean
	local Mount = ctx:GetSystem("Mount")
	return Mount ~= nil and Mount.Busy ~= nil and Mount:Busy(player) == "ring" -- stand-ins in specs may lack it
end

local function blocked(player: any, what: string): boolean
	if fights(player) then
		return true
	end
	for _, no in blocks:List(player, what) do
		if no then
			return true
		end
	end
	return false
end

-- ─── Who is there ────────────────────────────────────────────────────────────────────

function Friends:Get(player: any, id: string): any
	local mine = save(player)
	return mine and mine.monsters[id]
end

function Friends:List(player: any): { string }
	local list = {}
	for id in save(player).monsters do
		table.insert(list, id)
	end
	table.sort(list, function(a, b)
		return (tonumber(string.sub(a, 2)) or 0) < (tonumber(string.sub(b, 2)) or 0)
	end)
	return list
end

function Friends:Team(player: any): { string }
	return table.clone(save(player).team)
end

function Friends:Lead(player: any): string?
	return save(player).team[1]
end

function Friends:Key(player: any, id: string): string
	return key(player, id)
end

function Friends:Of(body: string): (number?, string?)
	local user, n = string.match(body, "^m_(%-?%d+)_(%d+)$")
	if user then
		return tonumber(user), "m" .. n
	end
	return nil, nil
end

local function count(monster: any): number
	local n = 0
	for _ in monster.memories do
		n += 1
	end
	return n
end

function Friends:Holds(player: any, id: string): number
	local monster = Friends:Get(player, id)
	return if monster then Rules.holds(count(monster), monster.start) else 0
end

function Friends:Full(player: any): boolean
	return #Friends:List(player) >= Config.MOST
end

-- Won in a great weather, in a look her book does not have: a quarter of a heart for the patch of the land where she stands, eight
-- times at most in each (NUMBERS.md 19.1). What came out of an egg or from a friend sews nothing.
local GIVEN = { mama = true, nest = true, lostEgg = true, twinEgg = true, exchange = true }
local function rain(player: any, way: string)
	local Story = ctx:GetSystem("Story")
	local x, z = where(player)
	if GIVEN[way] or not x or not Story or not Story.Sewn then
		return
	end
	local land = Lands.at(x, z)
	for n = 1, Config.RAINS do
		if not Story:Sewn(player, land, "rain" .. n) then
			Story:Sew(player, land, "rain" .. n)
			return
		end
	end
end

-- Somebody made this weather: both get their heart (clouds).
local function thank(player: any)
	local Clouds = ctx:GetSystem("Clouds")
	local x, z = where(player)
	local maker = if Clouds and x then Clouds:Maker(Lands.at(x, z)) else nil
	if maker then
		Clouds:Thank(maker, player)
	end
end

function Friends:Join(player: any, new: any): string?
	local mine = save(player)
	-- A coat this version does not know (an old egg, an old gift) is none: nothing below may stumble after the friend is in the save.
	if new.coat and not bitOf[new.coat] then
		new = table.clone(new)
		new.coat = nil
	end
	assert(Lines.ById[new.line] and Stuffs.ById[new.stuff], "Friends:Join: no such line or stuff")
	assert(not new.hat or Toys.HatById[new.hat], "Friends:Join: no such hat: " .. tostring(new.hat))
	assert(new.way == "mama" or Ways.ById[new.way], "Friends:Join: no such way: " .. tostring(new.way))
	if Friends:Full(player) then
		return nil
	end
	local id = "m" .. mine.next
	mine.next += 1
	mine.monsters[id] = {
		line = new.line,
		stuff = new.stuff,
		coat = new.coat or false,
		hat = new.hat or false,
		name = "",
		way = new.way,
		at = ctx:Now(),
		start = math.clamp(new.start or 0, 0, 3),
		memories = {},
	}
	if new.coat then
		mine.wardrobe["coat_" .. new.coat] = true
	end
	if new.hat then -- what it came with is hers
		mine.wardrobe["hat_" .. new.hat] = true
	end
	local along = #mine.team < Config.TEAM
	if along then
		table.insert(mine.team, id)
	end
	ctx:Dirty(player)
	if new.way ~= "mama" then
		local row = { id = id, line = new.line, stuff = new.stuff, way = new.way, tell = new.tell }
		ctx.Bus:Publish("Joined", player, row)
		ctx.Net:Fire(player, "Joined", row)
		ctx:RequestSave(player)
	end
	if along then
		changed(player)
	end
	if new.coat then
		if not Friends:Worn(player, new.line, new.coat) then
			rain(player, new.way)
		end
		thank(player)
	end
	Friends:Page(player, new.line, new.stuff, new.coat or nil)
	return id
end

-- ─── What they have seen ─────────────────────────────────────────────────────────────

local function remember(player: any, kind: string, id: string): number
	local monster = Friends:Get(player, id)
	if not monster then
		return 0
	elseif monster.memories[kind] then
		return count(monster)
	end
	local x, z = where(player)
	local before = Friends:Holds(player, id)
	monster.memories[kind] = string.format(
		"%s %d %d",
		if x then Lands.at(x, z) else "toon",
		Big:Size(key(player, id)),
		ctx:Now() // 86400
	)
	local holds = Friends:Holds(player, id)
	ctx:Dirty(player, "monsters", id)
	ctx.Bus:Publish("Remembered", player, { id = id, kind = kind })
	ctx.Net:Fire(player, "Remembered", { id = id, kind = kind, holds = holds, grew = holds > before })
	return count(monster)
end

function Friends:Remember(player: any, kind: string, id: string?): number
	assert(Memories.ById[kind], "Friends:Remember: content/Memories has no " .. tostring(kind))
	if id then
		return remember(player, kind, id)
	end
	local most = 0
	for _, one in Friends:Team(player) do
		most = math.max(most, remember(player, kind, one))
	end
	return most
end

-- ─── What their families think ───────────────────────────────────────────────────────

local function need(line: string): number
	return Config.HEARTS[Lines.ById[line].rarity]
end

function Friends:Trust(player: any, line: string, hearts: number): (number, boolean)
	local trust = save(player).trust
	local was, most = trust[line] or 0, need(line)
	local now = math.clamp(was + hearts, 0, most)
	if now ~= was then
		trust[line] = now
		ctx:Dirty(player, "trust", line)
		ctx.Bus:Publish("Trusted", player, { line = line, hearts = now, full = now >= most })
	end
	return now, now >= most
end

function Friends:Knows(player: any, line: string): boolean
	return (save(player).trust[line] or 0) >= need(line)
end

-- ─── The book ────────────────────────────────────────────────────────────────────────

-- Families she has a friend of whose own land is open. A guest from under the cloud walks along, fights and works like any other, but
-- its light is still at home; it comes when its land unfolds (NUMBERS.md 17.2).
local function families(player: any): { [string]: boolean }
	local seen = {}
	for page in save(player).book do
		local line = string.match(page, "^(.+)_")
		if line and Lines.ById[line] and Lands.open(Lines.ById[line].world) then
			seen[line] = true
		end
	end
	return seen
end

function Friends:Families(player: any): number
	local count = 0
	for _ in families(player) do
		count += 1
	end
	return count
end

function Friends:Kin(player: any, stuff: string): number
	local count = 0
	for page in save(player).book do
		if string.match(page, "_([^_]+)$") == stuff then
			count += 1
		end
	end
	return count
end

function Friends:HasPage(player: any, line: string, stuff: string, look: string?): boolean
	local page = save(player).book[line .. "_" .. stuff]
	local bit = if look then bitOf[look] else nil
	assert(bit or not look, "Friends:HasPage: no such look: " .. tostring(look))
	return page ~= nil and (bit == nil or bit32.band(page, bit) ~= 0)
end

-- Silver for the patch of a land. Story takes it only when the patch is full in thread, so it is asked again then.
local function silver(player: any, land: string)
	local Story, kin = ctx:GetSystem("Story"), Friends:Kin(player, Lands.ById[land].stuff)
	for _, most in Config.KIN do
		if Story and kin >= most then
			Story:Sew(player, land, "kin" .. most)
		end
	end
end

function Friends:Page(player: any, line: string, stuff: string, look: string?): (boolean, boolean)
	local book, page = save(player).book, line .. "_" .. stuff
	local bit = if look then bitOf[look] else 1
	assert(bit, "Friends:Page: no such look: " .. tostring(look))
	local was = book[page]
	if bit32.band(was or 0, bit) ~= 0 then
		return false, false
	end
	book[page] = (was or 0) + bit
	ctx:Dirty(player, "book", page)
	local first = was == nil
	ctx.Bus:Publish("Page", player, { line = line, stuff = stuff, look = look or false, first = first })
	if first then
		-- Lights for pages, each once: Big keeps which.
		local pages = 0
		for _ in book do
			pages += 1
		end
		for _, most in Config.PAGES do
			if pages >= most then
				Big:Grant(player, "pages_" .. most)
			end
		end
		silver(player, Stuffs.ById[stuff].land)
		if not Lands.open(Lines.ById[line].world) then
			save(player).under[line] = true
			ctx:Dirty(player, "under")
		end
	end
	return true, first
end

-- Whether her book has a page of this family, in any stuff.
function Friends:Has(player: any, line: string): boolean
	for _, stuff in Stuffs.List do
		if save(player).book[line .. "_" .. stuff.id] then
			return true
		end
	end
	return false
end

-- Whether her book has this family in this look, in any stuff: golden budling and golden staticat are two (NUMBERS.md 19.1).
function Friends:Worn(player: any, line: string, coat: string): boolean
	for _, stuff in Stuffs.List do
		if bit32.band(save(player).book[line .. "_" .. stuff.id] or 0, bitOf[coat]) ~= 0 then
			return true
		end
	end
	return false
end

-- Which looks her book has, of any family: { [coat] = true }.
function Friends:Looks(player: any): { [string]: boolean }
	local looks = {}
	for _, bits in save(player).book do
		if bits > 1 then
			for coat, bit in bitOf do
				if bit32.band(bits, bit) ~= 0 then
					looks[coat] = true
				end
			end
		end
	end
	return looks
end

-- Those who came from another player and have stayed the night: twelve hours of the clock and a change of day. Old saves have the number
-- of a day there.
local HOURS = 12 * 3600
local function overnight(player: any)
	local now = ctx:Now()
	for id, one in save(player).monsters do
		if one.paged and one.paged <= (if one.paged < 1e6 then Calendar.day(now) else now) then
			one.paged = nil
			ctx:Dirty(player, "monsters", id)
			Friends:Page(player, one.line, one.stuff, if bitOf[one.coat or ""] then one.coat else nil)
		end
	end
end

-- Lands have opened since she was here: the lights of the guests from there come flying home, all at once.
local function unfolded(player: any)
	local under, came = save(player).under, {}
	for _, row in Lines.List do
		if under[row.id] and Lands.open(row.world) then
			under[row.id] = nil
			table.insert(came, row.id)
		end
	end
	if #came > 0 then
		ctx:Dirty(player, "under")
		ctx.Bus:Publish("Home", player, { families = came })
	end
end

function Friends:Wish(player: any, lines: { string }, land: string): any
	local book, stuff = save(player).book, Lands.ById[land].stuff
	for _, line in lines do
		local known = false
		for _, one in Stuffs.List do
			known = known or book[line .. "_" .. one.id] ~= nil
		end
		if not known then
			return { line = line, stuff = stuff }
		end
	end
	for _, line in lines do
		if not book[line .. "_" .. stuff] then
			return { line = line, stuff = stuff }
		end
	end
	return nil
end

function Friends:Own(player: any, what: string, id: string)
	local wardrobe = save(player).wardrobe
	local name = what .. "_" .. id
	if not wardrobe[name] then
		wardrobe[name] = true
		ctx:Dirty(player, "wardrobe", name)
	end
end

-- ─── Set down, whistled back ─────────────────────────────────────────────────────────

function Friends:Out(player: any): { any }
	local list, out = {}, ctx:Global().out
	for _, id in Friends:Team(player) do
		local body = key(player, id)
		local row = out[body]
		if row then
			table.insert(list, { id = id, key = body, x = row.x, z = row.z, size = Big:Size(body) })
		end
	end
	return list
end

function Friends:By(x: number, z: number, reach: number): { string }
	local list = {}
	for body, row in ctx:Global().out do
		if (row.x - x) ^ 2 + (row.z - z) ^ 2 < reach * reach then
			table.insert(list, body)
		end
	end
	table.sort(list)
	return list
end

-- What is not the lead and not set down runs behind as a kitten and holds no lights.
local function small(player: any, id: string)
	local body = key(player, id)
	if Big:Size(body) > 0 then
		homeward = body -- nobody asks for it: it may, whoever leads now
		Big:SetSize(player, body, 0)
		homeward = nil
	end
end

local function back(player: any, id: string)
	local body = key(player, id)
	if ctx:Global().out[body] then
		ctx:Global().out[body] = nil
		ctx:DirtyGlobal("out", body)
		if Friends:Lead(player) ~= id then
			small(player, id)
		end
		ctx.Bus:Publish("Out", player, { key = body, on = false })
	end
end

function Friends:Whistle(player: any, id: string?)
	for _, one in Friends:Team(player) do
		if id == nil or one == id then
			back(player, one)
		end
	end
end

local function put(player: any, id: string, x: number, z: number, r: number): string
	local body = key(player, id)
	ctx:Global().out[body] =
		{ x = math.round(x * 10) / 10, z = math.round(z * 10) / 10, r = math.round(r * 100) / 100 }
	ctx:DirtyGlobal("out", body)
	ctx.Bus:Publish("Out", player, { key = body, on = true })
	return body
end

local function set(player: any, args: any): any
	local place = table.find(save(player).team, args.id)
	local x, z, r = where(player)
	if not place then
		ctx:Fail("It does not walk with you.")
	elseif place == 1 then
		ctx:Fail("You are riding this one.")
	elseif not x or blocked(player, "set") then
		ctx:Fail("Not just now.")
	end
	return { key = put(player, args.id, x, z, r) }
end

-- ─── Who goes ───────────────────────────────────────────────────────────────────────

local function without(player: any, id: string)
	local mine = save(player)
	local place = table.find(mine.team, id)
	if place then
		back(player, id)
		small(player, id)
		table.remove(mine.team, place)
		ctx:Dirty(player, "team")
		changed(player)
	end
end

function Friends:Leave(player: any, id: string): boolean
	local team = save(player).team
	if not table.find(team, id) or #team < 2 or blocked(player, "team") then
		return false
	end
	without(player, id)
	return true
end

-- Whether it could go now, without moving anything: a swap asks this for both directions before the first one goes.
-- swap = one comes back for it, so a full ranch has room.
function Friends:MayMove(from: any, id: string, to: any, swap: boolean?): (boolean, string?)
	local giver, taker = save(from), save(to)
	if not giver or not taker or from == to then
		return false, "away"
	end
	local monster = giver.monsters[id]
	if not monster then
		return false, "away"
	elseif monster.way == "mama" then
		return false, "mama"
	elseif #Friends:List(from) < 2 or #giver.team < 2 and giver.team[1] == id then
		return false, "last"
	elseif
		ctx:Global().out[key(from, id)]
		or blocked(from, "team")
		or works(from, id)
		or fights(to) -- she could not give it back either
	then
		return false, "team"
	elseif not swap and Friends:Full(to) then
		return false, "full"
	end
	return true, nil
end

-- How a friend passes from one save to another: never in both, never in none, whenever the server dies (ctx.Handover). None of the three
-- may yield, and each asks before it writes.
local hand = {}

function hand.leave(player: any, id: string): (any, string?)
	local mine = save(player)
	local monster = mine.monsters[id]
	if not monster then
		return nil, "away"
	end
	without(player, id)
	mine.monsters[id] = nil
	ctx:Dirty(player)
	return { id = id, monster = monster }
end

local function enter(player: any, id: string, monster: any)
	local mine = save(player)
	mine.monsters[id] = monster
	ctx:Dirty(player)
	if #mine.team < Config.TEAM and not blocked(player, "team") then
		table.insert(mine.team, id)
		changed(player)
	end
end

function hand.take(player: any, what: any): any
	local monster = what.monster
	if Friends:Full(player) or not Lines.ById[monster.line] or not Stuffs.ById[monster.stuff] then
		return false -- it waits in her save
	end
	local mine = save(player)
	local id = "m" .. mine.next
	mine.next += 1
	-- Its page is written when it is still here tomorrow, twelve hours from now or later. Else two friends could pass a whole book
	-- through in one evening, or in the minute in which the day changes.
	local now = ctx:Now()
	monster.paged = now + HOURS
	monster.name, monster.given = "", nil -- no words of one child reach another (PEOPLE.md 4)
	while Calendar.day(monster.paged) == Calendar.day(now) do
		monster.paged += 3600
	end
	enter(player, id, monster)
	return id
end

function hand.back(player: any, what: any): boolean
	if save(player).monsters[what.id] then
		return false
	end
	enter(player, what.id, what.monster)
	return true
end

function Friends:Move(from: any, id: string, to: any): (any, string?)
	local may, why = Friends:MayMove(from, id, to)
	if not may then
		return nil, why
	end
	return ctx.Handover:Give("friend", from, id, to)
end

function Friends:Swap(a: any, idA: string, b: any, idB: string): (any, any, string?)
	for _, way in { { a, idA, b }, { b, idB, a } } do
		local may, why = Friends:MayMove(way[1], way[2], way[3], true)
		if not may then
			return nil, nil, why
		end
	end
	return ctx.Handover:Swap("friend", a, idA, b, idB)
end

-- ─── What she asks for ───────────────────────────────────────────────────────────────

-- Who goes along, the first is the lead. Not possible: false and why.
function Friends:Order(player: any, ids: { string }): (boolean, string?)
	local mine = save(player)
	local seen = {}
	for _, id in ids do
		if not mine.monsters[id] or seen[id] then
			return false, "That is not your friend yet."
		end
		seen[id] = true
	end
	if #ids < 1 or #ids > 3 or blocked(player, "team") then
		return false, "Not just now."
	end
	local was = mine.team
	for _, id in was do
		if not seen[id] then
			back(player, id)
		end
	end
	back(player, ids[1]) -- whom she rides cannot stand somewhere else
	-- Who comes from its place at home comes as a kitten: the light of the home stays there.
	for _, id in ids do
		if not table.find(was, id) then
			small(player, id)
		end
	end
	mine.team = table.clone(ids)
	for _, id in was do
		if id ~= ids[1] and not ctx:Global().out[key(player, id)] then
			small(player, id) -- its lights go back into her hand
		end
	end
	ctx:Dirty(player, "team")
	changed(player)
	return true
end

local function team(player: any, args: any): any
	local ok, why = Friends:Order(player, args.ids)
	if not ok then
		ctx:Fail(why :: string)
	end
	return { team = save(player).team }
end

local function name(player: any, args: any): any
	local monster = Friends:Get(player, args.id)
	if not monster then
		ctx:Fail("That is not your friend yet.")
	end
	local text = string.gsub(string.match(args.name, "^%s*(.-)%s*$") or "", "%s+", " ")
	if text ~= "" and text ~= monster.name then
		-- One text a minute, for all her monsters together, also over leaving and coming back (PEOPLE.md 4, a rule of Roblox).
		local mine, now = save(player), ctx:Now()
		if now - (mine.named or 0) < Config.NAMING then
			ctx:Fail("Not just now.")
		end
		mine.named = now
		ctx:Dirty(player, "named")
		local clean = ctx.Services.Text.Filter(text, player.UserId)
		if not clean then
			ctx:Fail("Not just now.")
		elseif clean ~= text then
			ctx:Fail("That name is not possible. Try another one.")
		end
		-- The filter has asked Roblox, and that takes its time: meanwhile it may have gone to somebody else.
		if Friends:Get(player, args.id) ~= monster then
			ctx:Fail("That is not your friend yet.")
		end
	end
	monster.name, monster.given = text, nil
	ctx:Dirty(player, "monsters", args.id)
	changed(player)
	return { name = text }
end

-- A stored name goes through the filter again when she comes, and stands there only when that has said yes. Silent: asked again a minute
-- later, until then the family's name stands there.
local asking: { [any]: boolean } = {}
local function clean(player: any)
	if asking[player] then
		return
	end
	local list = {}
	for id, one in save(player).monsters do
		if one.given then
			table.insert(list, id)
		end
	end
	if #list == 0 then
		return
	end
	asking[player] = true
	ctx.Services.Spawn(function()
		for _, id in list do
			local one = owners[player.UserId] == player and Friends:Get(player, id)
			if one and one.given then
				local text = one.given
				local fine = ctx.Services.Text.Filter(text, player.UserId)
				if owners[player.UserId] ~= player then
					break
				elseif Friends:Get(player, id) == one and one.given == text and fine then
					one.name, one.given = if fine == text then text else "", nil
					ctx:Dirty(player, "monsters", id)
				end
			end
		end
		asking[player] = nil
	end)
end

local function dress(player: any, args: any): any
	local mine = save(player)
	local monster = mine.monsters[args.id]
	if not monster then
		ctx:Fail("That is not your friend yet.")
	end
	for _, what in { "coat", "hat" } do
		local wish = args[what]
		if wish and wish ~= "none" and not mine.wardrobe[what .. "_" .. wish] then
			ctx:Fail("You do not have that yet.")
		end
	end
	for _, what in { "coat", "hat" } do
		if args[what] then
			monster[what] = if args[what] == "none" then false else args[what]
		end
	end
	ctx:Dirty(player, "monsters", args.id)
	changed(player)
	return { coat = monster.coat, hat = monster.hat }
end

-- All nine tricks known: the page glows, and a sock theatre to play them on comes home (NUMBERS.md 20.9). Without room for it: next time.
local function wise(player: any, stuff: string?)
	local mine, Bag = save(player), ctx:GetSystem("Bag")
	if stuff then
		mine.wise[stuff] = true
		ctx:Dirty(player, "wise")
	end
	if mine.wise.paid or not Bag then
		return
	end
	for _, row in Stuffs.List do
		if not mine.wise[row.id] then
			return
		end
	end
	if Bag:Add(player, "thing", Config.WISE, 1, "tricks") > 0 then
		mine.wise.paid = true
		ctx:Dirty(player, "wise")
	end
end

function Friends.Init(context)
	ctx = context
	Big = ctx:GetSystem("Big")
	blocks, posts = Providers.new("Friends.Block"), Providers.new("Friends.Post")
	ctx.Handover:Kind("friend", hand)
	ctx:Global().out, ctx:Global().packs = {}, {}
	ctx.Bus:Subscribe("Story.Heart", function(player, told)
		silver(player, told.land)
	end)
	Big:RegisterKind("m", {
		Look = function(body, player)
			local user, id = Friends:Of(body)
			local owner = user and (owners[user] or ctx:PlayerByUserId(user))
			local monster = owner and id and Friends:Get(owner, id)
			if not monster then
				return nil
			end
			local row = ctx:Global().out[body]
			local x, z = where(owner)
			local lead = Friends:Lead(owner) == id
			local home = works(owner, id)
			local hops = fights(owner) and table.find(save(owner).team, id) ~= nil
			return {
				natural = 0,
				cap = 3, -- lights alone decide (NUMBERS.md 21.9)
				holds = Friends:Holds(owner, id), -- beyond this it gets dizzy (Big)
				owner = user,
				purse = if home then "home" else "hand",
				-- A kitten that runs behind her holds no lights: she sets it down first, or it hops into the ring (then only the ring
				-- may ask, see the block below). A system (no wish) may ask without a player.
				may = player == nil
					or player == owner and (lead or row ~= nil or home or hops or homeward == body),
				x = if row then row.x else x,
				z = if row then row.z else z,
			}
		end,
	})
	Big:RegisterBlock("friends", function(player, body, wish)
		if not wish or not fights(player) then
			return false
		end
		local user, id = Friends:Of(body)
		return user == player.UserId
			and id ~= Friends:Lead(player)
			and table.find(save(player).team, id) ~= nil
	end)
	ctx.Net:Handle("Team", team)
	ctx.Net:Handle("Name", name)
	ctx.Net:Handle("Dress", dress)
	ctx.Net:Handle("Set", set)
	ctx.Net:Handle("Whistle", function(player, args)
		if fights(player) then -- the second one may be answering as a house just now
			ctx:Fail("Not just now.")
		end
		Friends:Whistle(player, args.id)
		return {}
	end)
	ctx.Bus:Subscribe("Kernel.PlayerReady", function(player)
		unfolded(player)
		overnight(player)
		wise(player)
		clean(player)
	end)
	ctx.Bus:Subscribe("Ring.Trick", function(player, told)
		wise(player, told.stuff)
	end)
	ctx:Every(60, function()
		for _, player in ctx:Players() do
			overnight(player)
			clean(player)
		end
	end)
	ctx:Every(1, function()
		for _, player in ctx:Players() do
			local x, z = where(player)
			if x then
				for _, row in Friends:Out(player) do
					if (row.x - x) ^ 2 + (row.z - z) ^ 2 > Config.AWAY ^ 2 then
						back(player, row.id)
					end
				end
			end
		end
	end)
end

-- Land and Mount begin after this one: whoever asks for them in Init gets nothing.
function Friends.Start()
	local Land, Mount = ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	if Land and Mount then
		Firsts.start({ ctx = ctx, Friends = Friends, Big = Big, Land = Land, Mount = Mount })
		Abreast.start({
			ctx = ctx,
			Friends = Friends,
			Big = Big,
			Land = Land,
			Mount = Mount,
			Put = put,
			Free = function(player)
				return not blocked(player, "set")
					and not blocked(player, "team")
					and Mount:Busy(player) == nil
			end,
		})
	end
end

function Friends.PlayerAdded(player)
	owners[player.UserId] = player
	local mine = save(player)
	-- A family or a stuff that this version does not know: it is laid aside, not lost, and nobody stumbles over it.
	for id, one in mine.monsters do
		if not Lines.ById[one.line] or not Stuffs.ById[one.stuff] then
			mine.lost[id], mine.monsters[id] = one, nil
			ctx:Dirty(player)
		end
	end
	for id, one in mine.lost do
		if Lines.ById[one.line] and Stuffs.ById[one.stuff] then
			mine.lost[id], mine.monsters[id] = nil, one
			ctx:Dirty(player)
		end
	end
	for _, one in mine.monsters do
		if one.name ~= "" then
			one.name, one.given = "", one.name
		end
	end
	if next(mine.monsters) == nil then
		Friends:Join(player, Config.MAMA)
	end
	-- A team never holds a stranger, whatever an old save says.
	for i = #mine.team, 1, -1 do
		if not mine.monsters[mine.team[i]] then
			table.remove(mine.team, i)
		end
	end
	if #mine.team == 0 then
		mine.team = { Friends:List(player)[1] }
		ctx:Dirty(player, "team")
	end
	pack(player)
end

function Friends.PlayerRemoving(player)
	Friends:Whistle(player)
	owners[player.UserId] = nil
	ctx:Global().packs["u" .. player.UserId] = nil
	ctx:DirtyGlobal("packs", "u" .. player.UserId)
end

return Friends

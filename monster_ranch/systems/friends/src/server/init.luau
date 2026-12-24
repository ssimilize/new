--[[
	Friends, server: the monsters a player owns, what each of them can hold, and what each family thinks of her.

	Save      monsters = { [m<n>] = { line, stuff, coat = false | id, hat = false | id, name = "", way, at, start = 0..3,
	                                  memories = { [kind] = "<land> <size> <day>" } } },        where it was, how large, which day (unix / 86400)
	          next, team = { id }, trust = { [line] = hearts }, book = { [line .. "_" .. stuff] = true },
	          wardrobe = { ["coat_" .. id | "hat_" .. id] = true }
	Global    out = { [key] = { x, z, r } }          the ones that were set down
	          packs = { [u<id>] = { { key, line, stuff, coat, hat, name } } }     the other two of every player's team: everybody sees them;
	          where they run is up to each screen

	Every player has Big Mama from the first minute. A new friend walks along at once while there is room in the team.

	API
	  Friends:Join(player, { line, stuff, coat?, way, start? }) -> id | nil
	      start = what it can hold from the first day: a wild one its size, a hatched one 0, Big Mama 3
	  Friends:Get(player, id) -> row in monsters | nil          Friends:List(player) -> { id }
	  Friends:Team(player) -> { id }                            one to three, the first is the lead        Friends:Lead(player) -> id
	  Friends:Key(player, id) -> m_<user>_<n>                   Friends:Of(key) -> user id, id
	  Friends:Holds(player, id) -> 0..3                         content/Big.holds(memories, start)
	  Friends:Remember(player, kind, id?) -> count              without id the whole team; each kind (content/Memories) once for each monster
	  Friends:Trust(player, line, hearts) -> hearts, full       Friends:Knows(player, line) -> boolean
	  Friends:Wish(player, { line }, land) -> { line, stuff } | nil      who comes to her by a way (WAYS.md 1, rule 4): the first of
	                                                            these families she lacks, else one she lacks in the stuff of this land
	  Friends:Own(player, "coat" | "hat", id)                   from now on she may dress them in it
	  Friends:Out(player) -> { { id, key, x, z, size } }        Friends:By(x, z, reach) -> { key }: who stands there
	  Friends:Whistle(player, id?)                              it comes back, its lights too
	  Friends:Leave(player, id) -> boolean                      out of the team, still hers; never the last one
	  Friends:Move(from, id, to) -> new id | nil, why           for good, in one go: both saves or none. why: "mama" "last" "team" "full" "away"
	      it takes along its name, its first times and what it wears; the coat stays on it and is not in the new wardrobe
	  Friends:RegisterPost(name, fn(player, id) -> boolean)     true = it works at home: its lights come from the purse "home"
	  Friends:RegisterBlock(name, fn(player, what) -> boolean)  true = the team stays as it is now (what: "team" "set")
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Memories = require(ReplicatedStorage.Content.Memories)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Ways = require(ReplicatedStorage.Content.Ways)
local Providers = require(ReplicatedStorage.Packages.Providers)
local Config = require(ReplicatedStorage.Systems.Friends.Config)

local Friends = {
	Name = "Friends",
	Dependencies = { "Big" },
	Profile = {
		Version = 1,
		Default = function()
			return { monsters = {}, next = 1, team = {}, trust = {}, book = {}, wardrobe = {} }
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
local function where(player: any): (number?, number, number)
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
				hat = one.hat,
				name = one.name,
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

local function blocked(player: any, what: string): boolean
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

function Friends:Join(player: any, new: any): string?
	local mine = save(player)
	assert(Lines.ById[new.line] and Stuffs.ById[new.stuff], "Friends:Join: no such line or stuff")
	assert(new.way == "mama" or Ways.ById[new.way], "Friends:Join: no such way: " .. tostring(new.way))
	if #Friends:List(player) >= Config.MOST then
		return nil
	end
	local id = "m" .. mine.next
	mine.next += 1
	mine.monsters[id] = {
		line = new.line,
		stuff = new.stuff,
		coat = new.coat or false,
		hat = false,
		name = "",
		way = new.way,
		at = ctx:Now(),
		start = math.clamp(new.start or 0, 0, 3),
		memories = {},
	}
	mine.book[new.line .. "_" .. new.stuff] = true
	if new.coat then
		mine.wardrobe["coat_" .. new.coat] = true
	end
	local along = #mine.team < Config.TEAM
	if along then
		table.insert(mine.team, id)
	end
	ctx:Dirty(player)
	if new.way ~= "mama" then
		local row = { id = id, line = new.line, stuff = new.stuff, way = new.way }
		ctx.Bus:Publish("Joined", player, row)
		ctx.Net:Fire(player, "Joined", row)
		ctx:RequestSave(player)
	end
	if along then
		changed(player)
	end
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

function Friends:Wish(player: any, lines: { string }, land: string): any
	local book, stuff = save(player).book, Lands.ById[land].stuff
	for _, line in lines do
		local known = false
		for _, one in Stuffs.List do
			known = known or book[line .. "_" .. one.id] == true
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
	local body = key(player, args.id)
	ctx:Global().out[body] =
		{ x = math.round(x * 10) / 10, z = math.round(z * 10) / 10, r = math.round(r * 100) / 100 }
	ctx:DirtyGlobal("out", body)
	ctx.Bus:Publish("Out", player, { key = body, on = true })
	return { key = body }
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

function Friends:Move(from: any, id: string, to: any): (string?, string?)
	local giver, taker = save(from), save(to)
	if not giver or not taker or from == to then
		return nil, "away"
	end
	local monster = giver.monsters[id]
	if not monster then
		return nil, "away"
	elseif monster.way == "mama" then
		return nil, "mama"
	elseif #Friends:List(from) < 2 or #giver.team < 2 and giver.team[1] == id then
		return nil, "last"
	elseif ctx:Global().out[key(from, id)] or blocked(from, "team") or works(from, id) then
		return nil, "team"
	elseif #Friends:List(to) >= Config.MOST then
		return nil, "full"
	end
	without(from, id)
	giver.monsters[id] = nil
	local new = "m" .. taker.next
	taker.next += 1
	taker.monsters[new] = monster
	taker.book[monster.line .. "_" .. monster.stuff] = true
	ctx:Dirty(from)
	ctx:Dirty(to)
	if #taker.team < Config.TEAM and not blocked(to, "team") then
		table.insert(taker.team, new)
		changed(to)
	end
	ctx:RequestSave(from)
	ctx:RequestSave(to)
	return new
end

-- ─── What she asks for ───────────────────────────────────────────────────────────────

local function team(player: any, args: any): any
	local mine = save(player)
	local seen = {}
	for _, id in args.ids do
		if not mine.monsters[id] or seen[id] then
			ctx:Fail("That is not your friend yet.")
		end
		seen[id] = true
	end
	if blocked(player, "team") then
		ctx:Fail("Not just now.")
	end
	local was = mine.team
	for _, id in was do
		if not seen[id] then
			back(player, id)
		end
	end
	back(player, args.ids[1]) -- whom she rides cannot stand somewhere else
	mine.team = table.clone(args.ids)
	for _, id in was do
		if id ~= args.ids[1] and not ctx:Global().out[key(player, id)] then
			small(player, id) -- its lights go back into her hand
		end
	end
	ctx:Dirty(player, "team")
	changed(player)
	return { team = mine.team }
end

local function name(player: any, args: any): any
	local monster = Friends:Get(player, args.id)
	if not monster then
		ctx:Fail("That is not your friend yet.")
	end
	local text = string.gsub(string.match(args.name, "^%s*(.-)%s*$") or "", "%s+", " ")
	if text ~= "" then
		local clean = ctx.Services.Text.Filter(text, player.UserId)
		if not clean then
			ctx:Fail("Not just now.")
		elseif clean ~= text then
			ctx:Fail("That name is not possible. Try another one.")
		end
	end
	monster.name = text
	ctx:Dirty(player, "monsters", args.id)
	changed(player)
	return { name = text }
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

function Friends.Init(context)
	ctx = context
	Big = ctx:GetSystem("Big")
	blocks, posts = Providers.new("Friends.Block"), Providers.new("Friends.Post")
	ctx:Global().out, ctx:Global().packs = {}, {}
	Big:RegisterKind("m", {
		Look = function(body, player)
			local user, id = Friends:Of(body)
			local owner = user and ctx:PlayerByUserId(user)
			local monster = owner and id and Friends:Get(owner, id)
			if not monster then
				return nil
			end
			local row = ctx:Global().out[body]
			local x, z = where(owner)
			local lead = Friends:Lead(owner) == id
			local home = works(owner, id)
			return {
				natural = 0,
				cap = Friends:Holds(owner, id),
				owner = user,
				purse = if home then "home" else "hand",
				-- A kitten that runs behind her holds no lights: she sets it down first. A system (no wish) may ask without a player.
				may = player == nil or player == owner and (lead or row ~= nil or home or homeward == body),
				x = if row then row.x else x,
				z = if row then row.z else z,
			}
		end,
	})
	ctx.Net:Handle("Team", team)
	ctx.Net:Handle("Name", name)
	ctx.Net:Handle("Dress", dress)
	ctx.Net:Handle("Set", set)
	ctx.Net:Handle("Whistle", function(player, args)
		Friends:Whistle(player, args.id)
		return {}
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

function Friends.PlayerAdded(player)
	local mine = save(player)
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
	ctx:Global().packs["u" .. player.UserId] = nil
	ctx:DirtyGlobal("packs", "u" .. player.UserId)
end

return Friends

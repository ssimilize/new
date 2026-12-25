--!strict
--[[
	News: over what the sunrise hangs a cap when nobody sleeps any more (content/Firsts has no row left that she can do). Pure: what there is for
	her says server/Wants, here is only which of it. The rules, in this order:

	  1. never the kind of the last one, as long as there is any other. What she does AGAIN is each time another game: only never the same one
	  2. a kind counts for its WORTH, and one more for each cap since it last hung (WAITS at most): so every kind has its turn
	  3. what has hung among the last KEEPS counts STALE less: first what she has not been shown
	  4. inside a kind the one with the most worth, then the seed (her and the sunrise): two players side by side see different ones

	  5. what stands there for ever is used up once (STANDS): at most News.daily(own day) of it a real day, then what comes by itself or
	     grows again. Whoever plays for two hours would else have seen all of it after a month (tests/year)
	  6. it is never a list of chores: one of them hangs in the sky from far away, that of the sunrise. All others are found: they are over
	     something within FINDS studs of her, and gone when she is more than LEAVES away (server)

	  News.pick(list, shown, seed, full?) -> item | nil       full = she has had her News.daily(own day) today
	      list = { { kind, what, x, z, land, worth = 0..1, id?, cap? } }      what she could do today; id = a row of content/Firsts, cap =
	             the row whose cap it wears
	      shown = { "kind what" }, the newest last
	  News.same(item, shown) -> boolean     it is of the kind of the last one (rule 1)
	  News.key(item) -> "kind what"         News.id(item) -> the id of its cap: that of a row of content/Firsts, or "news kind what"
	  News.show(shown, key)                 it hangs now: into the list, the oldest one out
	  News.daily(day) -> n                  so many of what is used up
	  News.near(list, x, z, full?, reach?) -> list  what she can find from there; full = nothing that is used up once; reach = FINDS
	  News.proof(topic, news) -> key | nil, ..  this has just been done, wherever she was. TOPICS = those to listen to
	  News.fresh(topic, news) -> boolean    this was something she had never seen: the quiet begins anew (NEW = those to listen to)
	  News.cap(up) -> { cap = { cloth, trim, pattern } }       how a cap that hangs looks (up = profile.Caps.up): the one of its row, or of its kind
]]

local Firsts = require(game:GetService("ReplicatedStorage").Content.Firsts)

export type Item = {
	kind: string,
	what: string,
	x: number,
	z: number,
	land: string?,
	worth: number?,
	id: string?,
	cap: string?,
}

local News = {}

News.WAITS = 24 -- with twenty-one kinds each has had its turn after at most so many
News.STALE = 5
News.KEEPS = 30
-- Before this own day so many a day, however long she plays. There are some 420 of them in three lands: seven a day would be gone by day 90.
News.DAILY = { { before = 30, n = 2 }, { before = math.huge, n = 1 } }
-- When nothing is there she looks round again after 20 seconds. After one look without anything the next takes what she has not done today and what she can just see (SEES),
-- also of the kind of the last one; after DRY of them the daily limit does not hold either. So it is never longer than six minutes (tests/year).
News.DRY = 2
News.FINDS, News.SEES, News.LEAVES = 300, 400, 480 -- studs
News.STANDS = {
	champion = true,
	family = true,
	flag = true,
	page = true,
	gold = true,
	stripe = true,
	body = true,
	love = true,
	toy = true,
	dream = true,
} :: { [string]: boolean }

-- What passes by itself comes first (a guest waits, a wonder is there today), then who becomes a friend, then what always stands there.
News.WORTH = {
	wish = 5, -- a guest at her gate wants something
	wonder = 5, -- of a land whose wonder she has not seen, and today is its day
	hill = 4, -- the next gong wakes one she has never helped
	look = 4, -- a great weather hangs over a land, and somebody there wears a look her book does not have of this family
	champion = 4, -- one of the nine whom she may ask into the ring, and has not beaten
	family = 4, -- somebody of a family she has no friend from, or a way to one
	giant = 4, -- who comes over the horizon tonight has never met her
	need = 4, -- a Hill needs something this morning that she has never done for this one
	patch = 4, -- the rule of the cups this week, and its patch is not on her belt
	love = 3, -- a family she has never beaten in the body it loves (content/Loves)
	toy = 3, -- she has all that it needs, and it has never stood at her home
	dream = 3, -- one of hers would dream of a place where she has never been
	stripe = 3, -- a great weather hangs over a place she knows, and she has never won there in it
	flag = 3, -- a place with a clock or a score, and one of its three flags is not hers
	memory = 3, -- a first time that one of her three has not had
	page = 2, -- a family she knows, in a stuff her book does not have
	gold = 2, -- a thing with a golden rim that she has never touched
	body = 2, -- one that she knows, and has never touched in this size: it does something else
	coat = 2, -- a page she has, and never in the weather that hangs over it now
	fire = 1, -- the camp fire of a land: the three of a real person, other ones every day. There is always one
	again = 1, -- a sleeper she has walked past, or something she has not done for days
} :: { [string]: number }

local LOOK: { [string]: { any } } = {
	wish = { 0x9CCC65, 0xFFFFFF, "checks" },
	wonder = { 0x1A237E, 0xFFFFFF, "stars" },
	hill = { 0x2E7D5B, 0xFFE082, "hills" },
	family = { 0xFF7FA6, 0xFFF3DC, "hearts" },
	look = { 0x7E57C2, 0xFFEB3B, "bolts" },
	champion = { 0xC62828, 0xFFD700, "crowns" },
	fire = { 0xFF7043, 0xFFF3DC, "flames" },
	giant = { 0x8E24AA, 0xFFB74D, "moons" },
	need = { 0x8A4B2A, 0xF6C65B, "bubbles" },
	stripe = { 0x26A69A, 0xFFF3DC, "rain" },
	flag = { 0xE8483F, 0xFFD54F, "steps" },
	memory = { 0x4FC3F7, 0xFFD54F, "paws" },
	page = { 0x8E5AC8, 0xFFD9EC, "patches" },
	gold = { 0xFFC12E, 0xFFF8D6, "suns" },
	again = { 0xF28C28, 0x6B3FA0, "stripes" },
	body = { 0xFFB300, 0x5D4037, "toes" },
	coat = { 0x5C6BC0, 0xFFE0F0, "zips" },
	love = { 0xF06292, 0xFFFFFF, "petals" },
	patch = { 0xAD1457, 0xFFE57F, "diamonds" },
	toy = { 0x43A047, 0xFFF8E1, "bricks" },
	dream = { 0x7E6BC4, 0xF3E5F5, "clouds" },
}

function News.key(item: any): string
	return item.kind .. " " .. item.what
end

function News.id(item: any): string
	return item.id or "news " .. News.key(item)
end

-- A number from 0 to 1 that is always the same for the same words.
local function chance(words: string): number
	local n = 5381
	for i = 1, #words do
		n = (n * 33 + string.byte(words, i)) % 4294967296
	end
	for _ = 1, 4 do -- words that differ in one letter must not lie side by side
		n = bit32.bxor(n, bit32.rshift(n, 13)) * 48271 % 4294967296
	end
	return n / 4294967296
end

local function kindOf(key: string): string
	return string.match(key, "^%S+") or key
end

function News.same(item: any, shown: { string }): boolean
	return #shown > 0 and item.kind ~= "again" and kindOf(shown[#shown]) == item.kind
end

function News.pick(list: { any }, shown: { string }, seed: any, full: boolean?): any
	local last = if #shown > 0 then kindOf(shown[#shown]) else nil
	if full then
		local rest, other = {}, false
		for _, item in list do
			if not News.STANDS[item.kind] then
				table.insert(rest, item)
				other = other or item.kind ~= last or last == "again" and News.key(item) ~= shown[#shown]
			end
		end
		list = if other then rest else list -- rule 1 comes before this one
	end
	local since, stale = {} :: { [string]: number }, {} :: { [string]: boolean }
	for i, key in shown do
		since[kindOf(key)] = #shown - i -- 0: the last one
		stale[key] = true
	end
	local best, most, only = nil, -math.huge, true
	for _, item in list do
		local same = item.kind == last and (last ~= "again" or News.key(item) == shown[#shown])
		if same and not only then
			continue
		end
		local key = News.key(item)
		local worth = (News.WORTH[item.kind] or 0)
			+ math.min(since[item.kind] or News.WAITS, News.WAITS)
			- (if stale[key] then News.STALE else 0)
			+ (item.worth or 0)
			+ chance(tostring(seed) .. " " .. key) * 0.9 -- a whole step of worth stays more than luck
		if only and not same then -- the first of another kind: whatever was found of the same one is out
			best, most, only = item, worth, false
		elseif worth > most then
			best, most = item, worth
		end
	end
	return best
end

function News.daily(day: number): number
	for _, row in News.DAILY do
		if day < row.before then
			return row.n
		end
	end
	return 1
end

function News.near(list: { any }, x: number, z: number, full: boolean?, reach: number?): { any }
	local near, far = {}, reach or News.FINDS
	for _, item in list do
		local may = not full or not News.STANDS[item.kind]
		if may and (item.x - x) ^ 2 + (item.z - z) ^ 2 <= far ^ 2 then
			table.insert(near, item)
		end
	end
	return near
end

function News.show(shown: { string }, key: string)
	local at = table.find(shown, key)
	if at then
		table.remove(shown, at)
	end
	table.insert(shown, key)
	while #shown > News.KEEPS do
		table.remove(shown, 1)
	end
end

local PROOFS: { [string]: (any) -> (string?, string?) } = {
	["Tasks.Done"] = function(news)
		return news.task and "flag " .. news.task
	end,
	["Hills.WonderSeen"] = function(news)
		return news.land and "wonder " .. news.land
	end,
	["Hills.Over"] = function(news)
		return news.key and "hill " .. news.key
	end,
	["Friends.Remembered"] = function(news)
		return news.kind and "memory " .. news.kind
	end,
	["Land.Touched"] = function(news)
		if not news.recipe then
			return nil
		end
		return "gold " .. news.recipe, if news.size then "body " .. news.recipe .. "_" .. news.size else nil
	end,
	["Ring.Over"] = function(news)
		return news.won and news.loved and news.kind == "wild" and news.foe and "love " .. news.foe.line
			or nil
	end,
	["Folk.Patch"] = function(news)
		return news.law and "patch r" .. news.law
	end,
	["Home.Placed"] = function(news)
		return news.recipe and "toy " .. news.recipe
	end,
	["Dreams.Began"] = function(news)
		return news.place and "dream " .. news.place
	end,
	["Folk.Beaten"] = function(news)
		return news.who and "champion " .. news.who
	end,
	["Folk.Camp"] = function(news)
		return news.land and "fire " .. news.land
	end,
	["Dusk.Gone"] = function(news)
		return news.giant and "giant " .. news.giant
	end,
	["Care.Done"] = function(news)
		return news.key and news.kind and "need " .. news.key .. "_" .. news.kind
	end,
	["Village.Fitted"] = function(news)
		return news.wish and "wish " .. news.wish
	end,
}
News.TOPICS = {} :: { string }
for topic in PROOFS do
	table.insert(News.TOPICS, topic)
end
table.insert(News.TOPICS, "Friends.Page")
table.sort(News.TOPICS)

-- A page is up to four things at once: the family, the family in this stuff, in this look, and both.
function News.proof(topic: string, news: any): (string?, string?, string?, string?)
	if not news then
		return nil
	elseif topic == "Friends.Page" then
		local line = tostring(news.line)
		return "family " .. line,
			"page " .. line .. "_" .. tostring(news.stuff),
			if news.look then "look " .. line .. "_" .. news.look else nil,
			if news.look then "coat " .. line .. "_" .. tostring(news.stuff) .. "_" .. news.look else nil
	elseif PROOFS[topic] then
		return PROOFS[topic](news)
	end
	return nil
end

-- Somebody, something or somewhere she had never met. A row of content/Firsts that is done for the first time counts as well (server).
local NEW: { [string]: (any) -> boolean } = {
	["Friends.Page"] = function()
		return true
	end,
	["Folk.Beaten"] = function(news)
		return news.kind == "champion"
	end,
	["Hills.Over"] = function()
		return true
	end,
	["Hills.WonderSeen"] = function(news)
		return news.first == true
	end,
	["Ring.Over"] = function(news)
		return news.won == true and news.first == true
	end,
	["Story.Heart"] = function()
		return true
	end,
	["Story.Step"] = function()
		return true
	end,
}
News.NEW = {} :: { string }
for topic in NEW do
	table.insert(News.NEW, topic)
end
table.sort(News.NEW)

function News.fresh(topic: string, news: any): boolean
	return NEW[topic] ~= nil and NEW[topic](news or {})
end

function News.cap(up: any): any
	-- A place wears the cap its sleeper had (up.cap): she knows it from there.
	local row = Firsts.ById[up.cap or up.id]
	return row or { id = up.id, cap = LOOK[string.match(up.id, "^news (%S+)") or ""] or LOOK.again }
end

return News

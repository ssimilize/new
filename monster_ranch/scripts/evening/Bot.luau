--[[
	The hands of the bot (scripts/evening.luau): joining, walking, asking, waiting, fighting, holding; and the nonsense.

	bot:Stuck(system, why)                ends the step: it is this system's turn
	bot:Need(value, system, why) -> value
	bot:Ask(action, args) -> data         a refusal is "stuck at the system of the action"
	bot:Try(action, args) -> ok, data | reason
	bot:Walk(x, z, near?)                 with the speed of the body she rides, five steps a second
	bot:Wait(seconds, done?) -> boolean   until done() says yes
	bot:Heard(topic) -> { detail }        what the servers told each other about this player since the step began
	bot:Help(what, fn)                    gives what an earlier step should have brought; the report says so
	bot:Doing(what)                       for the diary (scripts/evening/Diary): what she does now; Walk and the ring say it themselves
	bot:Fight()                           answers beat after beat until it is over -> won
	bot:Toward(x, z) -> studs left        one fifth of a second of the way; for what runs away
	bot:Hill(row, most)                   plays a Hill as somebody who knows it: true when it is over, or what it did last

	No step may take longer than LONG seconds of real time: then it says where it hangs and what it did last, and the next one goes on.
]]

local fs = require("@lune/fs")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")
local Layout = require("../lib/layout")
local Diary = require("./Diary")

local Bot = {}
Bot.__index = Bot

local TOPICS = {
	"Big.Sized",
	"Big.Pool",
	"Ring.Began",
	"Ring.Over",
	"Hold.Held",
	"Hold.Given",
	"Friends.Joined",
	"Friends.Remembered",
	"Friends.Trusted",
	"Tasks.Done",
	"Bag.Got",
	"Home.Placed",
	"Work.Shown",
	"Hills.Woke",
	"Hills.Popped",
	"Hills.Over",
	"Story.Step",
	"Story.Heart",
	"Mount.Crossed",
	"Leap.Landed",
	"Clouds.Made",
	"Friends.Page",
	"Caps.Rose",
	"Caps.Woke",
	"Folk.Beaten",
	"Hills.WonderSeen",
	"Dreams.Woke",
	"Plays.Done",
	"HeroStudio.Got",
}
-- One of many of a kind, each with a face or a picture of its own: what it is called in the diary.
local NAMED: { [string]: (any) -> string? } = {
	["Friends.Page"] = function(detail)
		return if detail.first then "page " .. detail.line .. "@" .. detail.stuff else nil
	end,
	["Caps.Woke"] = function(detail)
		return "sleeper " .. detail.id
	end,
	["Folk.Beaten"] = function(detail)
		return detail.who and "champion " .. detail.who
	end,
	["HeroStudio.Got"] = function(detail) -- only what she has chosen and paid herself
		return if detail.why == "tailor" or detail.why == "shop" then "coat " .. detail.path else nil
	end,
	["Hills.Over"] = function(detail)
		return "the Hill " .. detail.key
	end,
	-- As systems/caps/shared/News has it, so that the cap that flies early and this report mean the same quiet.
	["Ring.Over"] = function(detail)
		local foe = detail.won and detail.first and detail.foe
		return if foe then "first won against " .. tostring(foe.line) .. " " .. tostring(foe.stuff) else nil
	end,
	["Hills.WonderSeen"] = function(detail)
		return "wonder " .. detail.land
	end,
	["Dreams.Woke"] = function(detail)
		return "dream " .. detail.dream
	end,
}

-- The first line of a mistake, without the way to it.
local function short(problem: any, most: number): string
	local line = string.gsub(tostring(problem), "\n.*", "")
	return string.sub(string.gsub(line, "^.-/systems/", ""), 1, most)
end

-- What a step left behind: the store of the servers, the clock, the diary, and the rows of the table so far. The next step can begin
-- from it, as if she had left the game after this one and come back at once: she stands where everybody arrives.
local SAVES = "build/evening"
local LONG = 90

local function kept(options: any, id: string): string
	return string.format(
		"%s/%s%s%s%s.json",
		SAVES,
		id,
		if options.away ~= 16 and id ~= "bed" then "-" .. options.away .. "h" else "",
		if options.nonsense > 0 then "-nonsense" else "",
		if options.seed ~= 1 then "-" .. options.seed else ""
	)
end

function Bot:_keep(options: any, id: string, rows: { any })
	for _, dir in { "build", SAVES } do
		if not fs.isDir(dir) then
			fs.writeDir(dir)
		end
	end
	if options.phone then
		return -- the next step goes on from what the quick run has left
	end
	if not self.asleep then
		self.h.kernel:SaveAll(false)
	end
	fs.writeFile(
		kept(options, id),
		serde.encode("json", {
			store = self.h.adapters.store,
			unix = self.h.adapters.Clock.Unix(),
			start = self.start,
			before = self.before, -- seconds played on the evenings before
			diary = self.diary:Save(),
			rows = rows,
		})
	)
end

function Bot.new(t, options)
	local from = options.after and serde.decode("json", fs.readFile(kept(options, options.after)))
	local self = setmetatable(
		{ t = t, helped = {}, heard = {}, failed = {}, last = {}, diary = Diary.new() },
		Bot
	) :: any
	local Release = t.Loader.get("Content.Release")
	Release.choose("wild")
	local ids = {}
	for _, entry in fs.readDir("systems") do
		local name = Layout.pascal(entry)
		-- As the game itself does: also what runs in both games, her wardrobe above all.
		if not Release.Off[name] and fs.isFile("systems/" .. entry .. "/src/server/init.luau") then
			table.insert(ids, entry)
		end
	end
	table.sort(ids)
	self.systems = ids
	local time = if from then from.unix else 86400 * 20000 + 17 * 3600 + options.seed * 977
	local morning = from and options.day == 2 and options.first == 1 -- she was away since then
	if morning then
		time += options.away * 3600
	end
	local adapters = t.MockAdapters.new({ startTime = time })
	if from then
		for _, one in from.store do
			one.lock = nil -- the server that held it is gone
			if type(one.data) == "table" and one.data._meta then
				one.data._meta.playSeconds = (from.before or 0) + from.unix - from.start -- as if she had left properly
			end
		end
		adapters.store = from.store
		self.diary, self.rows = Diary.from(from.diary), from.rows
		self.before = from.before or 0
		if morning then
			self.before += from.unix - from.start
			self.handed = self.rows -- for whoever plays more than one evening (Small)
			self.diary, self.rows, from.start = Diary.after(self.diary), nil, time
		end
	end
	self.h = t.TestKernel.new({ systems = ids, mayFail = true, adapters = adapters })
	for _, id in ids do
		local name = Layout.pascal(id)
		if self.h.kernel:SystemState(name) ~= "ready" then
			self.failed[id] = short(self.h.kernel._systems[name].error, 200)
		end
	end
	self:_arrive(options.seed, if from then from.start else time, options.user)
	self:Wait(1)
	return self
end

-- How her fights ended, and the ones she did not win: against whom, as large as what, after how many beats.
function Bot.fought(bot: any): string
	local n, list, again = { won = 0, draw = 0, lost = 0, again = 0 }, {}, {}
	for _, one in bot.bouts or {} do
		n[one.won] += 1
		if one.won ~= "won" then
			table.insert(
				list,
				string.format(
					"%d:%02d %s %s %s of %s after %s",
					one.at // 60,
					one.at % 60,
					one.won,
					tostring(one.kind),
					tostring(one.line),
					tostring(one.size),
					tostring(one.beats)
				)
			)
		elseif not one.first then
			n.again += 1 -- won, but she had beaten him today already: no light, nobody to hold
			table.insert(
				again,
				string.format(
					"%d:%02d %s %s",
					one.at // 60,
					one.at % 60,
					tostring(one.kind),
					tostring(one.line)
				)
			)
		end
	end
	return string.format(
		"Fights: %d won (%d for nothing%s), %d draws, %d lost%s.",
		n.won,
		n.again,
		if #again > 0 then ": " .. table.concat(again, ", ") else "",
		n.draw,
		n.lost,
		if #list > 0 then ": " .. table.concat(list, "; ") else ""
	)
end

-- Every Hill that got up on this server while she was here: when, and who had called it.
function Bot.gotUp(bot: any): string
	local list = {}
	for _, one in bot.ups or {} do
		table.insert(
			list,
			string.format(
				"%d:%02d %s%s",
				one.at // 60,
				one.at % 60,
				one.id,
				if one.called then " (called)" else ""
			)
		)
	end
	return "Hills that got up: " .. (if #list > 0 then table.concat(list, ", ") else "none") .. "."
end

function Bot:_arrive(seed: number, start: number, user: number?)
	local t = self.t
	for _, topic in TOPICS do
		self.heard[topic] = {}
		self.h.kernel.Bus:Subscribe(topic, function(player, detail)
			if player == nil or self.player and player.UserId == self.player.UserId then
				table.insert(self.heard[topic], detail or {})
				if topic == "Caps.Rose" then
					self.rose = self.rose or {}
					table.insert(self.rose, { at = self:Now(), id = detail.id, land = detail.land })
				end
				if topic == "Ring.Over" then
					self.bouts = self.bouts or {}
					table.insert(self.bouts, {
						at = self:Now(),
						kind = detail.kind,
						line = detail.foe and detail.foe.line,
						size = detail.foe and detail.foe.size,
						won = detail.won and "won" or detail.draw and "draw" or "lost",
						beats = detail.beats,
						first = detail.first,
					})
				end
				if topic == "Hills.Woke" then
					self.ups = self.ups or {}
					table.insert(self.ups, { at = self:Now(), id = detail.key, called = detail.called })
				end
				self:_news(topic, detail or {})
			end
		end)
	end
	self.Big = t.Content("Big")
	self.Lands = t.Content("Lands")
	self.rng = t.Loader.get("Packages.Rng").new(seed)
	self.start = start
	self.player = self.h:Join(user)
end

-- `count` bots on one server, each with a player, hands and a diary of its own. They play at the same time: run(bot) goes on until it
-- waits, then whoever has waited longest goes on. -> { what run gave back }
function Bot.together(first, count: number, run: (any, number) -> any): { any }
	local list, out, said = {}, {}, {}
	for n = 1, count do
		local one = first
		if n > 1 then
			one = setmetatable({
				t = first.t,
				h = first.h,
				systems = first.systems,
				failed = first.failed,
				helped = {},
				heard = {},
				last = {},
				diary = Diary.new(),
			}, Bot) :: any
			one:_arrive(first.rng:Int(1, 1e6), first.start)
		end
		one.crew, one.said = count, said
		table.insert(list, {
			at = first:Unix() + (n - 1) * 1.3,
			go = coroutine.create(function()
				out[n] = run(one, n)
			end),
		})
	end
	while #list > 0 do
		table.sort(list, function(a, b)
			return a.at < b.at
		end)
		local one = list[1]
		local left = one.at - first:Unix()
		if left > 1e-3 then
			first.h:Advance(left)
		end
		local fine, at = coroutine.resume(one.go)
		assert(fine, at)
		for _, line in said do
			stdio.ewrite(line)
		end
		table.clear(said)
		if not at and coroutine.status(one.go) ~= "dead" then
			error("somebody else gave up her turn: " .. debug.traceback(one.go), 0)
		end
		if coroutine.status(one.go) == "dead" then
			table.remove(list, 1)
		else
			one.at = math.ceil(at * 20) / 20
		end
	end
	return out
end

-- Writing waits for the terminal, and that would give up a turn: with several, `together` writes.
function Bot:_say(line: string)
	if self.crew then
		table.insert(self.said, line)
	else
		stdio.ewrite(line)
	end
end

local BED = { system = "-", why = "bedtime" }

function Bot:_pass(seconds: number)
	if self.bedtime and self:Now() >= self.bedtime then
		error(BED, 0) -- evening/Small: she is gone, whatever it was
	end
	if self.crew then
		coroutine.yield(self:Unix() + seconds)
	else
		self.h:Advance(seconds)
	end
	self:_write()
end

-- What is new to her when the servers say this. A second friend of the same family is not.
-- Stars and stuff are the same every time; a piece for her home, a treat, a dye is one she has never had.
local SAME = { star = true, stuff = true }

function Bot:_news(topic: string, detail: any)
	local what: string? = nil
	if topic == "Story.Step" then
		what = "step " .. tostring(detail.step)
	elseif topic == "Story.Heart" then
		what = "heart " .. tostring(detail.piece)
	elseif topic == "Friends.Joined" then
		what = "friend " .. tostring(detail.line or detail.id)
	elseif topic == "Bag.Got" then
		what = "got " .. tostring(detail.kind)
		if not SAME[detail.kind] and detail.id then
			what ..= " " .. tostring(detail.id)
		end
	end
	if what and self.start then
		self.diary:New(self:Now(), what)
	end
	local name = NAMED[topic] and NAMED[topic](detail)
	if name and self.start then
		self.diary:New(self:Now(), name, true)
	end
	if topic == "Bag.Got" and detail.kind == "star" and self.start then
		self.diary:Star(self:Now(), detail.n, detail.why)
	end
	local verb = self.t.Shared("Story", "Pull").verb(topic, detail)
	if verb and self.start then
		self.diary:Trick(self:Now(), verb)
	end
end

function Bot:Doing(what: string)
	self.diary:Does(what)
end

-- Once a second of play: how large she is, and what holds her.
function Bot:_write()
	local now = self:Now()
	if now < (self.wrote or 0) + 1 or not self.player then
		return
	end
	self.wrote = math.floor(now)
	pcall(function()
		local Mount, Big, Ring = self.h:System("Mount"), self.h:System("Big"), self.h:System("Ring")
		local key = Mount and Mount:Lead(self.player)
		local busy = if Ring and Ring:Of(self.player)
			then "fight"
			elseif type(self:Client("session.Hold.now")) == "table" then "hold"
			else Mount and Mount:Busy(self.player)
		local Tasks = self.h:System("Tasks")
		local hitch = not busy and Tasks and Tasks:Hitch(self.player)
		if hitch and hitch.act == "rides" and self.diary.doing == "ride" then
			busy = "a passenger" -- on the way; whatever else she does counts more
		end
		self.diary:Second(self.wrote, if key and Big then Big:Size(key) else 0, busy)
		local at = self:At()
		local land = self.Lands.at(at.x, at.z)
		if self.Lands.open(land) then -- the edge of a folded one is no visit
			self.diary:New(self.wrote, "land " .. land) -- another world under her feet
		end
	end)
end

-- ─── Words ───────────────────────────────────────────────────────────────────────────

function Bot:Stuck(system: string, why: string): never
	error({ system = string.lower(system), why = why }, 0)
end

function Bot:Need(value: any, system: string, why: string): any
	if not value then
		self:Stuck(system, why)
	end
	return value
end

function Bot:Sys(name: string): any
	return self:Need(
		self.h:System(name),
		name,
		"it did not start: " .. tostring(self.failed[string.lower(name)])
	)
end

function Bot:Help(what: string, fn: () -> any)
	table.insert(self.helped, what)
	local fine, why = pcall(fn)
	if not fine then
		table.insert(self.helped, "(even that failed: " .. short(why, 80) .. ")")
	end
end

function Bot:Unix(): number
	return self.h.adapters.Clock.Unix()
end

function Bot:Now(): number
	return self.h.adapters.Clock.Unix() - self.start
end

-- A step that goes round and round costs a processor and says nothing: after LONG seconds it ends here.
function Bot:_long()
	local most = if self.touched then LONG * 12 else LONG * (self.crew or 1)
	if self.since and os.clock() - self.since > most then
		self.since = nil
		self:Stuck(
			self.asked or "?",
			string.format(
				"does not end: %d s of real time, %d s played; last: %s; at %s",
				most,
				self:Now() - self.from,
				table.concat(self.last, ", "),
				short((string.gsub(debug.traceback(nil, 3), "%s*\n%s*", " < ")), 300)
			)
		)
	end
end

function Bot:Wait(seconds: number, done: (() -> boolean)?): boolean
	local till = self:Now() + seconds
	-- What is left can be less than the clock can say (it counts from 1970): then it would never be over.
	while till - self:Now() > 1e-3 do
		if done and done() then
			return true
		end
		self:_long()
		self:_pass(math.min(0.25, till - self:Now()))
	end
	return done ~= nil and done()
end

function Bot:Try(action: string, args: any?): (boolean, any)
	self:_long()
	self.asked = string.lower((string.match(action, "^%w+")) :: string)
	if self.last[#self.last] ~= action then
		table.insert(self.last, action)
		if #self.last > 10 then
			table.remove(self.last, 1)
		end
	end
	for _ = 1, 4 do
		local answer = self.h:Invoke(self.player, action, args)
		if answer.ok then
			return true, answer.data
		elseif answer.err ~= "TooFast" then
			return false, tostring(answer.err)
		end
		self:Wait(0.5)
	end
	return false, "TooFast"
end

function Bot:Ask(action: string, args: any?): any
	local fine, data = self:Try(action, args)
	if not fine then
		self:Stuck((string.match(action, "^%w+")) :: string, action .. " says: " .. tostring(data))
	end
	return data
end

function Bot:Heard(topic: string): { any }
	return self.heard[topic]
end

function Bot:Client(path: string): any
	local node: any = self.h:Client(self.player)
	for part in string.gmatch(path, "[^%.]+") do
		node = type(node) == "table" and node[part] or nil
	end
	return node
end

-- ─── Moving ──────────────────────────────────────────────────────────────────────────

function Bot:Key(): string
	local key = self:Sys("Mount"):Lead(self.player)
	if not key then
		local Friends = self:Sys("Friends")
		local lead =
			self:Need(Friends:Lead(self.player), "friends", "a new player has no Big Mama (Friends:Lead)")
		key = Friends:Key(self.player, lead)
	end
	return key
end

function Bot:Size(): number
	return self:Sys("Big"):Size(self:Key())
end

function Bot:At(): any
	return self:Need(
		self:Sys("Mount"):Where(self.player),
		"mount",
		"Mount:Where does not know where the player is"
	)
end

function Bot:Place(): string
	local at = self:At()
	return string.format("%.0f %.0f %.0f", at.x, at.y, at.z)
end

-- What pulls within so many studs of where the player stands now (systems/story, shared/Pull): three is good.
function Bot:Sight(reach: number): { any }?
	local fine, list = pcall(function()
		return self.t.Shared("Story", "Pull").sight(self:Light(), reach)
	end)
	return if fine then list else nil
end

-- What the light on her shoulder knows (client/init of story asks the same of its own machine).
function Bot:Light(shown: any?): any
	local Story, at, me = self.h:System("Story"), self:At(), self.player
	local save, day = self.h:Section(me, "Story"), math.floor(self.h.adapters.Clock.Unix() / self.Lands.DAY)
	local open, paid, ponds = {}, {}, nil
	local Tasks, Home, Hills = self.h:System("Tasks"), self.h:System("Home"), self.h:System("Hills")
	if Tasks then
		for id, row in self:Client("global.Tasks.open") or {} do
			open[id] = row
		end
		paid = self.h:Section(me, "Tasks").done
		ponds = self.h:Section(me, "Tasks").ponds
	end
	local awake = Hills and Hills:Awake()
	local Big = self.h:System("Big")
	local function Hearts(sewn: any): number
		local n = 0
		for _, bits in sewn do
			n += self.t.Content("Hearts").count(bits)
		end
		return n
	end
	local date = self.t.Content("Calendar").day(self:Unix())
	if date ~= self.date then -- the light counts anew every day (Pull: company, got)
		self.date, self.company, self.had = date, {}, Hearts(save.sewn)
	end
	-- A cap calls so often and no more, until another one flies up (as story client/Guide does it).
	local Caps, cap = self.h:System("Caps"), nil
	if Caps then
		cap = Caps:Up(me) or nil
		if cap and shown and cap.id ~= self.capped then
			self.capped, shown.cap = cap.id, 0
		elseif cap and shown and (shown.cap or 0) >= self.t.Shared("Story", "Config").LEAD.most then
			cap = nil
		end
	end
	-- What waits at her ranch calls until she has come home to it, and so often in ten minutes (Guide).
	local LEAD, site, waits = self.t.Shared("Story", "Config").LEAD, Home and self:Site(), false :: any
	if site then
		self.met = self.met or {}
		local there = (at.x - site.x) ^ 2 + (at.z - site.z) ^ 2 < LEAD.home ^ 2
		for name in
			self.t.Shared("Story", "Pull").waits({
				eggs = self:Client("profile.Nests.eggs"),
				morning = self:Client("session.Work.morning"),
				guests = self:Client("profile.Home.guests"),
				sack = self:Client("profile.Folk.sack"),
			}, self:Unix())
		do
			if there then
				self.met[name] = true
			elseif not self.met[name] and waits ~= true then
				waits = if string.sub(name, 1, 5) == "gift " then name else true
			end
		end
	end
	local door, egged = self.t
		.Shared("Story", "Pull")
		.door(self:Client("global.Hills.hollow"), self:Client("profile.Hills.egg"), self:Unix())
	local land = self.Lands.at(at.x, at.z)
	local able, Friends = {}, self:Sys("Friends")
	for _, id in Friends:List(me) do
		table.insert(able, { line = Friends:Get(me, id).line, holds = Friends:Holds(me, id) })
	end
	local body, left = self.t
		.Shared("Story", "Pull")
		.borrowed(self:Client("session.Big.loans"), Big:Free(me), self:Size(), self:Unix())
	local coats, fetched = self:Coats()
	return {
		seen = save.seen,
		minutes = if type(save.began) == "number" then (self:Unix() - save.began) / 60 else math.huge,
		hearts = Story:Hearts(me, "toon"),
		step = Story:Land(me, "toon").step,
		did = Story:Land(me, "toon").done,
		pants = Big:Size("s_pants", me),
		wind = self.t.Shared("Story", "Pull").blows(able),
		print = save.prints.toon,
		at = at,
		open = open,
		paid = paid,
		ponds = ponds,
		day = day,
		site = site,
		house = self:Client("profile.Home.step"),
		grows = Home and self.t.Shared("Story", "Grows")({
			step = self:Client("profile.Home.step"),
			held = self:Client("session.Home.held"),
			bag = self:Client("profile.Bag"),
			stones = self:Client("session.Home.stones"),
		}) or nil,
		door = door,
		egged = egged,
		gapes = self.t.Shared("Story", "Pull").gapes(self:Client("global.Hills.hollow"), self:Unix()),
		under = self:Client("session.Hills.hollow"),
		waits = waits and (not shown or (shown.home or 0) < LEAD.most) and waits,
		hill = awake and awake.x and awake,
		up = awake and awake.key,
		cap = cap,
		caps = self.h:System("Caps") and self.h:Section(me, "Caps"),
		body = body,
		left = left,
		hands = self:Client("session.Story.hands"),
		sewn = save.sewn,
		need = Story:Needed(me, land),
		friends = Hills and self.h:Section(me, "Hills").friends,
		heard = self:Client("global.Hills.waits") or {},
		shown = shown,
		came = {},
		company = self.company,
		got = Hearts(save.sewn) - (self.had or 0),
		shows = self.t.Shared("Story", "Pull").shows(
			self:Client("global.Hills.wonder"),
			self:Client("profile.Hills.wonders"),
			self:Client("global.Dusk.now"),
			self:Client("profile.Dusk.met")
		),
		lamps = Home and { lit = Home:Lights(me), giant = Home:Giant(me) },
		first = table.move(self:Client("session.Story.first") or {}, 1, 99, #coats + 1, coats),
		fetched = fetched,
		owned = self:Client("profile.HeroStudio.owned"),
		sun = self.t.Content("Firsts").sun(self:Unix()),
		quiet = self.diary:Quiet(self:Now()),
		wild = self:Wild(at, 500),
		book = self.h:Section(me, "Friends").book,
	}
end

-- What the tailors have sewn for her and she could pay (story, shared/Sews).
function Bot:Coats(): ({ any }, any)
	return self.t.Shared("Story", "Sews")({
		save = self:Client("profile.HeroStudio"),
		bag = self:Client("profile.Bag"),
		now = self:Unix(),
		at = self:At(),
	})
end

-- The wild ones as she sees them: whoever is not due yet lies under a blanket for her (wild, Blankets).
function Bot:Wild(at: any, reach: number): { any }
	local Wild, list = self.h:System("Wild"), {}
	for _, row in if Wild then Wild:Near(at.x, at.z, reach) else {} do
		if not Wild:Waits(self.player, row.key) then
			table.insert(list, row)
		end
	end
	return list
end

-- Her ranch: its place, and where it is just now: on the giant's back it goes from land to land.
function Bot:Site(): any
	local Home = self:Sys("Home")
	local site, frame = Home:Site(self.player), Home:Frame(self.player)
	return site
		and { id = site.id, x = if frame then frame.X else site.x, z = if frame then frame.Z else site.z }
end

function Bot:Far(x: number, z: number): number
	local at = self:At()
	return math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2)
end

-- The ground under her next step; in a mouse hole or a Hollow she stays down there.
function Bot:_ground(x: number, z: number, now: number): number
	local y = self:Sys("Land"):Height(x, z)
	return if now < y - 60 then now else y
end

-- This kind of play is awake for her (systems/caps).
function Bot:Awake(kind: string): boolean
	local Caps = self.h:System("Caps")
	return Caps == nil or Caps:Awake(self.player, kind)
end

-- On her own feet since she hopped off (HERO.md 7).
function Bot:Afoot(): boolean
	local Mount = self:Sys("Mount")
	return Mount.Afoot ~= nil and Mount:Afoot(self.player)
end
-- Up again, as holding the stick for two seconds or a tap on it does.
function Bot:Up()
	if self:Afoot() then
		self:Ask("Mount.Foot", { on = false })
		self:Wait(1)
	end
end
function Bot:Pace(): number
	return if self:Afoot() then 18 else self.Big.SIZES[self:Size() + 1].speed
end

function Bot:Toward(x: number, z: number): number
	local at, far = self:At(), self:Far(x, z)
	if far < 0.5 then
		self:Wait(0.2)
		return far
	end
	local step = math.min(far, self:Pace() * 0.2)
	local nx, nz = at.x + (x - at.x) / far * step, at.z + (z - at.z) / far * step
	self:Try("Mount.Walk", {
		x = nx,
		y = self:_ground(nx, nz, at.y),
		z = nz,
		r = math.atan2(x - at.x, z - at.z),
	})
	self:Wait(0.2)
	return self:Far(x, z)
end

-- Somebody hopped onto her head on the way (Tasks:Hitch): three seconds later she has understood which size he would like.
function Bot:_passenger()
	local Tasks = self.h:System("Tasks")
	local hitch = Tasks and Tasks:Hitch(self.player)
	if not hitch or hitch.act ~= "rides" then
		self.carries = nil
		return
	end
	self.carries = self.carries or { since = self:Now() }
	if not self.carries.asked and self:Now() > self.carries.since + 3 and hitch.wish ~= self:Size() then
		self.carries.asked = true
		self:Try("Big.Size", { key = self:Key(), size = hitch.wish })
	end
end

-- till() = true ends the way before she is there.
function Bot:Walk(x: number, z: number, near: number?, till: (() -> boolean)?)
	if self:Far(x, z) > 60 then
		self:Up()
	end
	local tries, late = 0, self:Now() + 20 + self:Far(x, z) / 8
	local nearest = self:Far(x, z) -- a house may throw her out again and again: only what brings her nearer than ever counts
	local goal = near or 6
	while self:Far(x, z) > goal and not (till and till()) do
		if self:Now() > late then
			self:Stuck("mount", string.format("comes no nearer than %.0f to %d, %d", self:Far(x, z), x, z))
		end
		local at, far = self:At(), self:Far(x, z)
		local step = math.min(far, self:Pace() * 0.2)
		local nx, nz = at.x + (x - at.x) / far * step, at.z + (z - at.z) / far * step
		local fine, why = self:Try("Mount.Walk", {
			x = nx,
			y = self:_ground(nx, nz, at.y),
			z = nz,
			r = math.atan2(x - at.x, z - at.z),
		})
		if not fine then
			self:Stuck("mount", "Mount.Walk says: " .. tostring(why))
		end
		self:_passenger()
		self:Wait(0.2)
		if self:Far(x, z) > nearest - step * 0.3 then
			tries += 1
			if tries % 4 == 0 then -- something stands there: a little back, and past it on one side, next time on the other
				local now, side = self:At(), if tries % 8 == 0 then 1 else -1
				local dx, dz = (x - now.x) / far, (z - now.z) / far
				for _ = 1, 3 do
					self:Toward(
						now.x - dx * 14 - dz * side * (20 + tries * 2),
						now.z - dz * 14 + dx * side * (20 + tries * 2)
					)
				end
			end
			if tries > 32 then
				self:Stuck(
					"mount",
					string.format(
						"walks and does not get nearer to %d, %d (busy: %s)",
						x,
						z,
						tostring(self:Sys("Mount"):Busy(self.player))
					)
				)
			end
		else
			tries, nearest = 0, self:Far(x, z)
		end
	end
end

-- Takes the Big of the things around, the nearest first, until there is enough().
function Bot:Borrow(enough: () -> boolean)
	local Big, at = self:Sys("Big"), self:At()
	local list = self:Sys("Land"):Things(at.x, at.z, 420)
	table.sort(list, function(a, b)
		return self:Far(a.x, a.z) < self:Far(b.x, b.z)
	end)
	for _, thing in list do
		if enough() then
			return
		elseif Big:Size(thing.key) > 0 then
			self:Walk(thing.x, thing.z, 20)
			self:Try("Big.Size", { key = thing.key, size = 0 })
		end
	end
end

-- Who runs across a lawn is in the round there, and in a round nobody has a size of her own: out over its rim, and she is herself again.
function Bot:OffLawn()
	local Plays = self.h:System("Plays")
	local land = Plays and Plays:In(self.player)
	if not land then
		return
	end
	local Config = self.t.Shared("Plays", "Config")
	for _, lawn in self.t.Shared("Plays", "Rules").lawns() do
		if lawn.land == land then
			local at = self:At()
			local a, r = math.atan2(at.x - lawn.x, at.z - lawn.z), Config.EDGE + Config.OFF + 14
			pcall(self.Walk, self, lawn.x + math.sin(a) * r, lawn.z + math.cos(a) * r, 6)
			self:Wait(4, function()
				return Plays:In(self.player) == nil
			end)
		end
	end
end

-- A size for what she rides; borrows from the things nearby when the hand is too empty.
function Bot:Be(size: number, borrow: boolean?)
	self:OffLawn()
	local key = self:Key()
	self:Up()
	if self:Size() == size then
		return
	end
	local Big = self:Sys("Big")
	if borrow then
		self:Borrow(function()
			return Big:Free(self.player) + self.Big.cost(self:Size()) >= self.Big.cost(size)
		end)
	end
	local fine, why = self:Try("Big.Size", { key = key, size = size })
	-- Whatever the words are: too few lights at hand, and enough of them hers.
	if
		not fine
		and Big:Free(self.player) + self.Big.cost(self:Size()) < self.Big.cost(size)
		and Big:Pool(self.player) >= self.Big.cost(size)
	then
		-- They are in a friend she has set down: she whistles, and it comes running with them.
		local Friends = self:Sys("Friends")
		if Friends.Out and #Friends:Out(self.player) > 0 then
			self:Try("Friends.Whistle", {})
			self:Wait(1)
		end
		-- Else they are still out somewhere and come home by themselves. How long she has to stand there goes into the report.
		local began, held = self:Now(), {}
		for _, loan in self:Client("session.Big.loans") or {} do
			if loan.n < 0 then
				table.insert(held, string.format("%d in %s", -loan.n, loan.key))
			end
		end
		self:Wait(95, function()
			return Big:Free(self.player) + self.Big.cost(self:Size()) >= self.Big.cost(size)
		end)
		local stood = self:Now() - began
		self.stood = (self.stood or 0) + stood
		if stood > 5 then
			self.held = (if self.held then self.held .. "; " else "")
				.. string.format("%d s: %s", stood, table.concat(held, ", "))
		end
		fine, why = self:Try("Big.Size", { key = key, size = size })
	end
	if not fine then
		local lent = {}
		for _, thing in self:Sys("Land"):Things(self:At().x, self:At().z, 420) do
			local now = Big:Size(thing.key)
			if now ~= thing.natural then
				table.insert(lent, string.format("%s %d to %d", thing.key, thing.natural, now))
			end
		end
		-- What else carries them: loans, and the bodies of her own that are larger than by nature.
		for _, loan in self:Client("session.Big.loans") or {} do
			table.insert(
				lent,
				string.format(
					"loan %d %s %s",
					loan.n,
					tostring(loan.key),
					if loan.back then "" else "for good"
				)
			)
		end
		for body, now in self:Client("global.Big.sizes") or {} do
			if string.find(body, "_" .. self.player.UserId .. "_", 1, true) then
				table.insert(lent, string.format("%s is %d", body, now))
			end
		end
		self:Stuck(
			"big",
			string.format(
				"she cannot be %d: %s (is %d, %d of %d lights free; other things: %s)",
				size,
				tostring(why),
				self:Size(),
				Big:Free(self.player),
				Big:Pool(self.player),
				table.concat(lent, ", ")
			)
		)
	end
	self:Need(self:Size() == size, "big", "asked for size " .. size .. " and got " .. self:Size())
	self:Wait(0.3)
end

-- ─── The ring ────────────────────────────────────────────────────────────────────────

function Bot:FightNow(): (string?, any)
	for id, fight in self:Client("global.Ring.fights") or {} do
		if type(fight) == "table" and fight.sides and fight.sides["u" .. self.player.UserId] then
			return id, fight
		end
	end
	return nil, nil
end

-- Looks at the body of the foe and answers with the best one it may have. `written`: the bodies to give, in order.
function Bot:Fight(): boolean
	local over, before = self:Heard("Ring.Over"), #self:Heard("Ring.Over")
	local last, shoved, till = "", nil, self:Now() + 150
	while #over == before do
		if self:Now() > till then
			self:Stuck("ring", "a fight that does not end in 150 s")
		end
		local id, fight = self:FightNow()
		-- Nose to nose: one tap when the ring has closed.
		local nose = self.h:LastEvent(self.player, "Ring.Nose")
		nose = nose and nose.payload
		if nose and nose.fight == id and nose.beat ~= shoved and self:Unix() >= (tonumber(nose.at) or 0) then
			shoved = nose.beat
			self:Try("Ring.Shove", { fight = id, beat = nose.beat, off = 50 })
		end
		if id and id .. fight.beat ~= last and fight.foe then
			last = id .. fight.beat
			self:Wait(0.4)
			local answers = {}
			for size = 0, 3 do
				local worth = self.Big.clash(size, fight.foe.body)
				table.insert(answers, { size = size, worth = worth })
			end
			table.sort(answers, function(a, b)
				if self.worst then
					a, b = b, a
				end
				return if a.worth ~= b.worth then a.worth > b.worth else a.size < b.size
			end)
			for _, answer in answers do
				local fine = self:Try("Ring.Answer", { fight = id, beat = fight.beat, size = answer.size })
				if fine then
					break
				end
			end
		end
		self:Wait(0.25)
	end
	return over[#over].won == true
end

-- ─── A Hill ──────────────────────────────────────────────────────────────────────────

-- For the diary: what she does while it is in this mood.
local MOODS = {
	itch = "scratch a hill",
	laugh = "pull its hearts",
	feast = "a feast",
	run = "chase a hill",
	hide = "look for a hill",
}

local SEES = 260 -- so near one looks up at him

-- Looks at what everybody sees of it (Hills:Awake) and does what its mood asks for, each time in the body that fits.
function Bot:Hill(row: any, most: number): true | string
	local Hills, Event = self:Sys("Hills"), self.t.Shared("Hills", "Event")
	local over, till, doing, turn = self:Heard("Hills.Over"), self:Now() + most, "nothing yet", 0
	table.clear(over) -- the end of another one, a minute ago, is not his
	local function there(x: number, z: number, near: number): boolean
		if self:Far(x, z) <= near then
			return true
		end
		self:Be(1)
		if self:Far(x, z) > 60 then -- a long way: past whatever stands there, until he is in another mood
			local see = Hills:Awake()
			local mood, size = see and see.mood, see and see.size
			pcall(self.Walk, self, x, z, near, function()
				local now = Hills:Awake()
				return now == nil or now.mood ~= mood or now.size ~= size or mood == "run"
			end)
		end
		self:Toward(x, z)
		return false
	end
	while #over == 0 do
		local see = Hills:Awake()
		if not see or self:Now() > till then
			return doing
		end
		local x, z = Event.at(see.leg, self:Unix())
		if self:Far(x, z) < SEES then
			self.diary:New(self:Now(), "the Hill " .. row.key, true) -- a hill she has never met stands up before her: that is the new thing, not his end
		end
		self:Doing(MOODS[see.mood] or "wake a hill")
		doing = string.format("%s of size %d, %d hearts", see.mood, see.size, see.pulled or 0)
		if see.mood == "itch" then
			local best
			for n, spot in row.spots do
				local done = see.spots[n]
				if done and done < 100 and spot.kind ~= "light" and self.Big.cost(spot.size) <= 3 then
					best = best or n
				end
			end
			if not best then
				self:Wait(0.4)
				continue
			end
			local spot = row.spots[best]
			doing ..= string.format(", spot %s at %d", tostring(spot.id or best), see.spots[best])
			local sx, sz = Event.world(row, spot.x, spot.z)
			if there(sx, sz, spot.r * 0.7) then
				self:Be(spot.size)
				self:Try("Hills.Itch", { spot = best })
				if spot.kind == "run" then -- to and fro along the back
					turn += 1
					self:Toward(sx + (if turn // 4 % 2 == 0 then 1 else -1) * spot.r * 0.6, sz)
				else
					self:Wait(0.4)
				end
			end
		elseif see.mood == "laugh" or see.mood == "feast" then
			if there(x, z, 60) then
				self:Try("Hills.Pull", { ms = 600 })
				self:Wait(0.55)
			end
		elseif see.mood == "run" and see.size == 2 then
			if there(x, z, 90) then -- a house in its way: it wants to hide behind her
				self:Be(2)
				self:Wait(0.4)
			end
		elseif see.mood == "run" then
			self:Be(1)
			self:Toward((x + see.leg.x1) / 2, (z + see.leg.z1) / 2)
		elseif see.mood == "hide" then
			self:Be(1)
			local hide = row.hides[self:Now() // 3 % #row.hides + 1]
			self:Toward(hide[1], hide[2])
		else
			self:Wait(0.4)
		end
	end
	return true
end

-- What sits in her hands: plays its game, gives its Big back.
-- The three stones on a Hill asleep whose land has all its hearts: she calls him, and he gets up now or when it is his turn.
function Bot:Stones(goal: any)
	local C = self.t.Shared("Hills", "Config")
	local row = C.ByKey[goal.key]
	self:Walk(row.x, row.z, C.CALL_FROM * 0.7)
	self:Ask("Hills.Call", { land = goal.land or row.land })
	if self:Wait(8, function()
		local up = self.hands.up()
		return up and up.key == goal.key
	end) then
		self:Hill(row, 480)
	end
end

function Bot:Hold()
	local shown = self:Wait(6, function()
		return type(self:Client("session.Hold.now")) == "table"
	end)
	self:Need(shown, "hold", "nothing sits in her hands after a won fight (session.Hold.now)")
	self:Wait(8)
	local said = self:Ask("Hold.Done", { share = 90 })
	-- What it loves best is in her basket: it gets it, and trusts her one heart more.
	local now = self:Client("session.Hold.now")
	if not said.over and type(now) == "table" and now.first and now.hearts < now.need then
		self:Wait(0.5)
		local fine, more =
			self:Try("Hold.Treat", { food = self.t.Shared("Hold", "Config").favourite(now.line) })
		said = if fine then more else said
	end
	if not said.over then -- one without a light has nothing to be given back: it has hopped down already, or she lets it go
		self:Wait(0.5)
		self:Ask("Hold.Give", { back = type(now) == "table" and now.lights > 0 })
	end
	self:Wait(2)
end

-- ─── Nonsense ────────────────────────────────────────────────────────────────────────

local WORDS = {
	"kitten",
	"none",
	"f1",
	"d1",
	"m1",
	"m2",
	"p1",
	"e1",
	"s1",
	"garden",
	"bolt",
	"toon",
	"toon/cottage",
	"berry",
}
local NUMBERS = { 0, 1, 2, 3, 5, 8, 50, -1, -300, 300, 1000, 0.5 }

-- Arguments an action accepts, found by listening to what it does not like: { [field] = value }, or nil.
function Bot:Guess(action: any): any
	local rng, words, args = self.rng, table.clone(WORDS), {} :: any
	table.insert(words, self:Sys("Friends"):Key(self.player, "m1"))
	for _, row in self:Sys("Land"):Things(0, 0, 300) do
		if #words < 24 then
			table.insert(words, row.key)
		end
	end
	for _ = 1, 60 do
		local fine, why = action.args(args)
		if fine then
			return args
		end
		local extra = string.match(why, "^unexpected field (%w+)")
		local field = string.match(why, "^(%w+): ")
		if extra then
			args[extra] = nil
		elseif field then
			local dice = rng:Int(1, 5)
			args[field] = if dice <= 2
				then rng:Pick(NUMBERS)
				elseif dice <= 4 then rng:Pick(words)
				else rng:Chance(0.5)
		else
			return nil
		end
	end
	return nil
end

-- A player who taps whatever is there, walks off, and now and then leaves in the middle.
function Bot:Nonsense(seconds: number)
	local rng, h, till = self.rng, self.h, self:Now() + seconds
	local names = {}
	for name in h.kernel.Contracts.Actions do
		local system = string.match(name, "^(%w+)%.")
		if system and h.kernel:SystemState(system) == "ready" then
			table.insert(names, name)
		end
	end
	table.sort(names)
	while self:Now() < till do
		local name = rng:Pick(names)
		local args = self:Guess(h.kernel.Contracts.Actions[name])
		self.sent = (self.sent or 0) + 1
		if h:Invoke(self.player, name, args).ok then
			self.nonsense = (self.nonsense or 0) + 1
		end
		if rng:Chance(0.02) then
			self.player = h:Rejoin(self.player, rng:Int(1, 200))
			self.breaks = (self.breaks or 0) + 1
		end
		self:Wait(0.25)
	end
end

-- ─── The evening ─────────────────────────────────────────────────────────────────────

function Bot.play(bot, steps, options)
	local rows = bot.rows or {}
	for i, step in steps do
		if i < options.first or i > options.last then
			continue
		end
		table.clear(bot.helped)
		for _, list in bot.heard do
			table.clear(list)
		end
		if options.nonsense > 0 then
			bot:Nonsense(options.nonsense)
		end
		if bot.crew then
			bot:Doing("looks round")
			bot:Wait(bot.rng:Int(0, 12)) -- nobody is as fast as the other
		end
		if step.before then
			step.before()
		end
		local began, noise = bot:Now(), #bot.t.warnings
		local clock0 = os.clock()
		bot.since, bot.from, bot.stood, bot.tall, bot.held = clock0, began, nil, nil, nil
		bot.note = nil
		table.clear(bot.last)
		bot.step = step.id
		bot:Doing(step.does or step.id)
		if bot.clumsy then
			bot:Begins(step.id)
		end
		local fine, problem = pcall(step.run)
		local again = 0
		while bot.clumsy and not fine and again < 2 do -- a person tries again
			again += 1
			bot:_say(
				string.format(
					"    again %s: %s\n",
					step.id,
					short(if type(problem) == "table" then problem.why else tostring(problem), 160)
				)
			)
			bot:Try("Tasks.Leave")
			bot:Wait(6)
			bot.since = os.clock()
			fine, problem = pcall(step.run)
		end
		local row: any = {
			minute = step.minute,
			id = step.id,
			text = step.text,
			fine = fine,
			at = bot:Now(),
			took = bot:Now() - began,
			helped = table.clone(bot.helped),
			stood = bot.stood,
			held = bot.held,
			tall = bot.tall,
			note = bot.note,
			again = if again > 0 then again else nil,
			sight = bot:Sight(350),
		}
		if not fine then
			if type(problem) == "table" then
				row.system, row.why = problem.system, problem.why
			else
				row.system = string.match(tostring(problem), "systems/([%l_]+)/") or "?"
				row.why = "broke: " .. short(problem, 160)
			end
		end
		bot.since = nil
		row.warned = bot.t.warnings[noise + 1]
		bot:_say(
			string.format(
				"%s%s %s: played %d s, took %d s%s\n",
				if bot.crew then bot.player.Name .. " " else "",
				if fine then "yes" else "NO ",
				step.id,
				row.took,
				os.clock() - clock0,
				if fine then "" else " | " .. tostring(row.system) .. ": " .. tostring(row.why)
			)
		)
		table.insert(rows, row)
		if not bot.crew then
			bot:_keep(options, step.id, rows)
		end
	end
	return rows
end

local function clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- What broke inside is somebody's turn too: each fault once.
function Bot.broke(t: any): string?
	local broke = {}
	for _, text in t.warnings do
		local line = short(text, 220)
		if not broke[line] and #broke < 12 and string.find(line, "^%[[NS]") then
			broke[line] = true
			table.insert(broke, line)
		end
	end
	return if #broke > 0 then "\nBroke inside:\n\n- " .. table.concat(broke, "\n- ") else nil
end

function Bot.report(bot, rows, options): string
	local lines, reached, turns = {}, 0, {}
	for _, row in rows do
		if row.fine then
			reached += 1
		else
			turns[row.system] = turns[row.system] or {}
			table.insert(turns[row.system], row.id)
		end
	end
	table.insert(
		lines,
		string.format(
			"# The %s evening: %d of %d steps reached%s\n",
			if options.day == 2 then "second" else "first",
			reached,
			#rows,
			if options.nonsense > 0
				then string.format(
					", with nonsense (%d of %d calls got through, %d breaks)",
					bot.nonsense or 0,
					bot.sent or 0,
					bot.breaks or 0
				)
				else ""
		)
	)
	table.insert(
		lines,
		"`lune run scripts/evening"
			.. (if options.day == 2 then " -- --day 2 --away " .. options.away else "")
			.. (if options.nonsense > 0 then " -- --nonsense " .. options.nonsense else "")
			.. "`. Time is time played by the bot.\n"
	)
	table.insert(
		lines,
		"| Minute | Step | | Bot | Pulls within 350 | Whose turn, and what it met |\n|---|---|---|---|---|---|"
	)
	for _, row in rows do
		local note = if row.fine then "" else string.format("**%s**: %s", row.system, row.why)
		if #row.helped > 0 then
			note ..= (if note == "" then "" else " ") .. "(helped: " .. table.concat(row.helped, ", ") .. ")"
		end
		if row.note then
			note ..= " (" .. row.note .. ")"
		end
		if row.again then
			note ..= string.format(" (at the %s try)", if row.again == 1 then "second" else "third")
		end
		if row.tall then
			note ..= string.format(" (a hill for %d s)", row.tall)
		end
		if row.stood and row.stood > 3 then
			note ..= string.format(
				" (%d s without a light of her own: %s)",
				row.stood,
				row.held or "short ones"
			)
		end
		if row.warned and not options.brief then
			note ..= " (warned: " .. short(row.warned, 140) .. ")"
		end
		table.insert(
			lines,
			string.format(
				"| %s | %s | %s | %s | %s | %s |",
				tostring(row.minute),
				row.text,
				if row.fine then "yes" else "NO",
				clock(row.at),
				if row.sight
					then tostring(#row.sight) .. (if #row.sight < 3 then " (too few)" else "")
					else "?",
				(string.gsub(note, "|", "/"))
			)
		)
	end
	table.insert(lines, "")
	local names = {}
	for system in turns do
		table.insert(names, system)
	end
	table.sort(names, function(a, b)
		return if #turns[a] ~= #turns[b] then #turns[a] > #turns[b] else a < b
	end)
	for _, system in names do
		table.insert(lines, string.format("- %s: %s", system, table.concat(turns[system], ", ")))
	end
	for id, why in bot.failed do
		table.insert(lines, string.format("- DID NOT START %s: %s", id, why))
	end
	if bot.shrugs and #bot.shrugs > 0 then
		table.insert(lines, "\nShe gave up in free play:\n")
		for _, line in bot.shrugs do
			table.insert(lines, "- " .. short(line, 260))
		end
	end
	if #(bot.calls or {}) > 0 then
		table.insert(
			lines,
			"\nNothing had been new for a minute, and the light went to what she had never done:\n"
		)
		for _, one in bot.calls do
			table.insert(
				lines,
				string.format(
					"- %d:%02d %s, %d studs away; she went to: %s",
					one.at // 60,
					one.at % 60,
					one.what,
					one.far,
					tostring(one.took)
				)
			)
		end
	end
	table.insert(lines, "\n" .. Bot.gotUp(bot))
	table.insert(lines, Bot.broke(bot.t))
	if not options.brief then
		table.insert(lines, "")
		for _, line in bot.diary:Report() do
			table.insert(lines, line)
		end
	else
		table.insert(lines, "")
		for i, line in bot.diary:Report() do
			if i <= 5 then -- the numbers without the minutes
				table.insert(lines, line)
			end
		end
	end
	return table.concat(lines, "\n") .. "\n"
end

-- Several at once: who came how far, what stopped whom, and how wide each evening was. all = { { bot, rows } }
function Bot.crowd(all: { any }, options): string
	local lines = {
		string.format("# The first evening with %d players on one server\n", #all),
		string.format("`lune run scripts/evening -- --players %d --seed %d`\n", #all, options.seed),
	}
	local head, line = "| Step |", "|---|"
	for n in all do
		head ..= " " .. n .. " |"
		line ..= "---|"
	end
	table.insert(lines, head .. "\n" .. line)
	local stopped = {}
	for i, step in all[1].rows do
		local text = "| " .. step.id .. " |"
		for n, one in all do
			local row = one.rows[i]
			text ..= string.format(" %s%s |", if row.fine then "" else "NO ", clock(row.at))
			if not row.fine then
				table.insert(
					stopped,
					string.format("- %d, %s: **%s**: %s", n, row.id, row.system, tostring(row.why))
				)
			end
			if #row.helped > 0 then
				table.insert(
					stopped,
					string.format("- %d, %s: helped: %s", n, row.id, table.concat(row.helped, ", "))
				)
			end
		end
		table.insert(lines, text)
	end
	table.insert(lines, "\n## What stopped whom\n")
	table.insert(lines, if #stopped > 0 then table.concat(stopped, "\n") else "Nobody.")
	for n, one in all do
		table.insert(lines, string.format("\n### Player %d", n))
		for i, text in one.bot.diary:Report() do
			if i <= 5 then
				table.insert(lines, (string.gsub(text, "^## ", "")))
			end
		end
		for _, text in one.bot.shrugs or {} do
			table.insert(lines, "- gave up: " .. short(text, 220))
		end
	end
	return table.concat(lines, "\n") .. "\n"
end

return Bot

--[[
	Tasks, server: the shelf of everything one can do for half a minute to a quarter of an hour. It knows the places, whose turn it is,
	what is solved and what that pays; how each kind is played is in Kinds/<module>.

	Save      done = { [task] = game day }        paid once a game day (24 minutes); playing it for fun is always open
	          boo = { day, n }                    wild ones startled for stars today (Boo)
	          hitch = { day, n }                  rides given for stars today (Hitch)
	          tries = { [way] = n }               ways to a friend that have got away (Ways)
	          ponds = { [task] = { size, at, play, full } }      my footprints that fill with water (Kinds/Pond)
	          eggs = { [land] = real day }        the lost egg in one of its mouse holes has gone with me
	          flags = { [task] = { won, s } }     the flags I have won there, my best seconds (Flags); Global quick = who is quickest
	Session   now = false | { task, kind, at, ... }      what I am in the middle of; a kind adds its own words (a race: gate)
	          ways = { [way] = { line, stuff, tries } }      who waits for me on this shelf (Ways)
	                                                    house: which one breathes for me (House)
	          hitch = false | { seed, land, x, z, act, wish, glad?, to? }     who rides along with me (Hitch)
	          slide = false | { from, to, at }          on my way from hole to hole (shared/Slide; Global slides = who may follow)
	          run = { [task] = unix }                   mouse holes I came through of late; all six of a land within Config.RUN
	                                                    seconds are its silver piece "run"
	Global    open = { [task] = { kind, land, x, z, seed, till = false | unix, now } }
	              till: it is right and everybody is glad until then, then the next one happens here
	              now: whatever its kind shows to everybody
	Hears     Powers.Cast, Big.Sized

	API
	  Tasks:Open(land, player?) -> { { id, kind, land, x, z, till, needs } }     needs = the size that surely does it, nil = any;
	              with a player: without what is still asleep for her (Sleep)
	  Tasks:Ever(player, kind) -> boolean         has she ever finished one of this kind
	  Tasks:Finish(player, task) -> boolean, paid the server saw it solved: pays, once a game day
	  Tasks:Place(task) -> its row in Config.PLACES
	  Tasks:Flags(player) -> { [task] = { won, s } }     her flags (won: 1 done, 2 quick, 4 clean), only to be read
	  Tasks:Water(player) -> boolean              she empties a can into her own footprint, if she stands at one that is not full (work, Rain)
	  Tasks:Dyed() -> { { id, land, x, z, coat } }       the places over which hangs a small weather until the next sunrise (Dyed)
	  Tasks:Hitch(player) -> nil | who rides along with her: { act, x, z, wish, glad? } (Hitch)
	  Tasks:Hint(player, task?) -> nil | { key?, to?, x?, z?, near?, size?, set?, what?, n? }     what somebody who knows the game does next, in
	              this order: make `key` as big as `to`, go to x z (as exactly as `near` studs, 2 is enough without it), be as big as `size`, with `set` get off and leave it there, Act { what, n }. Without task: the one she is in

	Topic Done { task, kind, land, problem, paid }: problem = it was something in the wrong size

	A KIND is a table of functions, all optional; `now` is open[task].now, to be changed freely and then shown with shelf.Show:
	  Open(shelf, place, seed) -> now            a new one begins to wait here        Close(shelf, place, now)   and its time is over
	  Begin(shelf, place, now, player) -> answer      Act(shelf, place, now, player, what, n) -> answer
	  Tick(shelf, place, now, seconds)           five times a second while a player is within Config.LOOK
	  Idle(shelf, place, now)                    instead of Tick while nobody is there
	  Sized(shelf, place, now, player, mine, size)      what she rides has changed its size while she is in it
	  Left(shelf, place, now, player)            she goes away in the middle of it; the shelf has freed her already
	  Hint(shelf, place, now, player, mine)      see Tasks:Hint
	Its shelf: Big Mount Land Friends Wild; All() -> open; Now() Fail(text) Size(player) Height(x, z) Player(user) Stuff(place) Casts(place)
	  Still(player, kind): it sleeps for her (Sleep)
	  Did(player): she has done something        Lost(player) -> boolean: nothing for Config.LOST seconds; before that comes Oops "yawn"
	  Join(player, place, more?, take?)  Free(player)  Mine(player)  In(task) -> { [player] = mine }  Show(task)  ShowMine(player)
	  Piece(place, n, look) -> key, a body that belongs to the task   DropPiece(key)
	  Save(player)  ShowSave(player, key, id)  Played(player) -> seconds
	  Slip(player, task): a bump without a word (Flags)
	  Oops(player, task, what)  Solve(task, players): pays them all and lets the feast begin  Finish(player, task): pays only her
	  Ways: ways to a friend, see Ways.luau
	  Again(task): another one lies here at once        Move(task, x, z): it goes on over there
	Cheat     the server sees every solution by itself; nobody can say "done"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Foods = require(ReplicatedStorage.Content.Foods)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(ReplicatedStorage.Systems.Tasks.Config)
local Rules = require(ReplicatedStorage.Systems.Tasks.Rules)
local Watch = require(ReplicatedStorage.Systems.Tasks.Watch)
local Pond = require(ReplicatedStorage.Systems.Tasks.Kinds.Pond)
local Boo = require(script.Boo)
local Dyed = require(script.Dyed)
local Hitch = require(script.Hitch)
local Flags = require(script.Flags)
local House = require(script.House)
local Sleep = require(script.Sleep)
local Slide = require(script.Slide)
local Ways = require(script.Ways)

local Tasks = {
	Name = "Tasks",
	Dependencies = { "Big", "Mount", "Land", "Bag", "Story", "Friends" },
	OptionalDependencies = { "Wild", "Dew", "Caps", "Nests", "Hills", "Settings", "Clouds" },
	Profile = {
		Version = 1,
		Default = function()
			return {
				done = {},
				boo = { day = 0, n = 0 },
				hitch = { day = 0, n = 0 },
				tries = {},
				ponds = {},
				flags = {},
				eggs = {},
			}
		end,
	},
}

local ctx, Bag, Story
local shelf: any = {}
local kinds: { [string]: any } = {}
local places: { [string]: any } = {} -- [task] = its row, with land
local casts: { any } = {} -- { x, z, power, reach, till, user }
local pieces: { [string]: (any?) -> any } = {} -- [key] = what the ledger wants to know about it
local SLIPS = { flies = true, bump = true, size = true, small = true, large = true, note = true } -- the words of Oops that are a bump
local times: { [string]: number } = {} -- [task] = how often one began here

-- ─── What the kinds are given ────────────────────────────────────────────────────────

function shelf.Still(player: any, kind: string): boolean
	return Sleep.still(player, kind)
end

function shelf.Now(): number
	return ctx:Exact()
end

function shelf.Fail(text: string)
	ctx:Fail(text)
end

function shelf.Player(user: number): any
	return ctx:PlayerByUserId(user)
end

function shelf.Height(x: number, z: number): number
	return shelf.Land:Height(x, z)
end

-- The body she rides; a kitten when nobody carries her.
function shelf.Size(player: any): number
	local key = shelf.Mount:Lead(player)
	return if key then shelf.Big:Size(key) else 0
end

-- The bodies of glass that stand here under a prism sky (clouds): { key, x, z, size, user, player }.
function shelf.Glass(x: number, z: number, reach: number): { any }
	local Clouds = shelf.Clouds
	return if Clouds and Clouds.Glass then Clouds:Glass(x, z, reach) else {}
end

-- A friend who sits behind her: he is where she is, and nobody of his own in a game of bodies.
function shelf.Behind(player: any): boolean
	return shelf.Mount.Behind ~= nil and shelf.Mount:Behind(player) ~= nil
end

-- She has asked for more time (settings), and nobody else plays here with her.
function shelf.Gentle(here: { any }): boolean
	local Settings = if #here == 1 then shelf.Settings else nil
	return Settings ~= nil and Settings.Gentle ~= nil and Settings:Gentle(here[1])
end

-- What this land is made of.
function shelf.Stuff(place: any): string
	return Lands.ById[place.land].stuff
end

function shelf.Mine(player: any): any
	local session = ctx:Session(player)
	return session and session.now or nil
end

function shelf.ShowMine(player: any)
	ctx:DirtySession(player, "now")
end

-- For the few things that outlast the evening. Show what you changed.
function shelf.Save(player: any): any
	return ctx:Section(player)
end

function shelf.ShowSave(player: any, key: string, id: string)
	ctx:Dirty(player, key, id)
end

function shelf.Played(player: any): number
	return if shelf.Wild and shelf.Wild.Played then shelf.Wild:Played(player) else 0
end

-- She has done one of these today: the next one takes half as many steps, nobody wants the same evening twice.
function shelf.Knows(player: any, kind: string): boolean
	local save, day = ctx:Section(player), Rules.day(ctx:Exact())
	for task, when in if save then save.done else {} do
		if when == day and places[task] and places[task].kind == kind then
			return true
		end
	end
	return false
end

function shelf.In(task: string): { [any]: any }
	local list = {}
	for _, player in ctx:Players() do
		local this = shelf.Mine(player)
		if this and this.task == task then
			list[player] = this
		end
	end
	return list
end

function shelf.All(): { [string]: any }
	return ctx:Global().open
end

-- A thing that belongs to a task is a body like any other: key p_<task>_<n>_<which time>. look(player?) says what the ledger asks.
function shelf.Piece(place: any, n: number, look: (any?) -> any): string
	local key = `p_{place.id}_{n}_{(times[place.id] or 0) % 100}`
	pieces[key] = look
	return key
end

function shelf.DropPiece(key: string)
	pieces[key] = nil
	shelf.Big:Forget(key)
end

function shelf.Join(player: any, place: any, more: any?, take: boolean?)
	if take and not shelf.Mount:Take(player, "task") then
		ctx:Fail("Not just now.")
	end
	local this = { task = place.id, kind = place.kind, at = ctx:Exact(), taken = take == true }
	for key, value in more or {} do
		this[key] = value
	end
	Flags.Began(player, place.id, this.at)
	ctx:Session(player).now = this
	shelf.ShowMine(player)
end

function shelf.Free(player: any)
	local session = ctx:Session(player)
	local this = session and session.now
	if this then
		session.now, session.was = false, { task = this.task, at = this.at }
		shelf.ShowMine(player)
		if this.taken then
			shelf.Mount:Give(player, "task")
		end
	end
end

-- Whoever only looks around is not lost: the time counts from the last thing she did.
function shelf.Did(player: any)
	local this = shelf.Mine(player)
	if this then
		this.deed, this.yawned = ctx:Exact(), nil
	end
end

function shelf.Lost(player: any): boolean
	local this = shelf.Mine(player)
	local idle = ctx:Exact() - (this.deed or this.at)
	if idle > Config.LOST - Config.YAWN and not this.yawned then
		this.yawned = true
		shelf.Oops(player, this.task, "yawn")
	end
	return idle > Config.LOST
end

function shelf.Show(task: string)
	ctx:DirtyGlobal("open", task)
end

function shelf.Slip(player: any, task: string)
	Flags.Slip(player, task)
end

function shelf.Oops(player: any, task: string, what: string)
	if SLIPS[what] then
		Flags.Slip(player, task)
	end
	ctx.Net:Fire(player, "Oops", { task = task, what = what })
end

function shelf.Casts(place: any): { any }
	local list = {}
	for _, cast in casts do
		table.insert(list, {
			x = cast.x - place.x,
			z = cast.z - place.z,
			power = cast.power,
			reach = cast.reach,
			user = cast.user,
		})
	end
	return list
end

-- Something to eat, of this land.
function shelf.Treat(player: any, land: string, n: number, why: string)
	local foods = {}
	for _, food in Foods.List do
		if food.world == land then
			table.insert(foods, food.id)
		end
	end
	if #foods > 0 then
		Bag:Add(player, "treat", foods[n % #foods + 1], 1, why)
	end
end

-- Also: did it pay? Whatever else one gets for it (a treat, trust) comes only then, once a game day.
function shelf.Finish(player: any, task: string): (boolean, boolean?)
	return Tasks:Finish(player, task)
end

function shelf.Solve(task: string, players: { any }): { [any]: boolean }
	local state = ctx:Global().open[task]
	if state.till then
		return {}
	end
	state.till = ctx:Exact() + Config.FEAST
	shelf.Show(task)
	local paid = {}
	for _, player in players do
		local _, pays = Tasks:Finish(player, task)
		paid[player] = pays or nil
	end
	return paid
end

-- ─── What everybody else may ask ─────────────────────────────────────────────────────

-- Who rides along with her: nil | { act = "waits" | "rides" | "off", x, z, wish = the size he would like, glad? }
function Tasks:Hitch(player: any): any
	return Hitch.Of(player)
end

-- [task] = { won, s }: read only.
function Tasks:Flags(player: any): { [string]: any }
	local save = ctx:Section(player)
	return if save then save.flags else {}
end

-- With a full can at her own print: the pond is full at once.
function Tasks:Water(player: any): boolean
	local save = ctx:Section(player)
	for id, row in if save then save.ponds else {} do
		local place = places[id]
		if place and row.full < 10 and shelf.Mount:Near(player, place.x, place.z, Pond.R + 12) then
			row.at = math.min(row.at, math.floor(ctx:Exact()) - Pond.WAIT)
			ctx:Dirty(player, "ponds", id)
			return true
		end
	end
	return false
end

function Tasks:Dyed(): { any }
	return Dyed.list()
end

function Tasks:Place(task: string): any
	return places[task]
end

local function needs(place: any): number?
	local hint = kinds[place.kind].Hint
	local said = place.kind ~= "race"
		and hint
		and hint(shelf, place, ctx:Global().open[place.id].now, { UserId = 0 })
	return if place.kind == "hole" then 0 else said and said.size or nil
end

function Tasks:Ever(player: any, kind: string): boolean
	local save = ctx:Section(player)
	for task in if save then save.done else {} do
		if places[task] and places[task].kind == kind then
			return true
		end
	end
	return false
end

-- Two at once is nothing for somebody with one friend, or with lights for one.
local function alone(player: any): boolean
	return shelf.Friends.Team ~= nil and #shelf.Friends:Team(player) < 2 or shelf.Big:Pool(player) < 4
end

-- Its Hill is up and walks, or will not have it just now: there is no nose to tickle.
local function gone(id: string, now: any): boolean
	if now.shut and now.shut > ctx:Exact() then
		return true
	end
	local Hills = places[id].hill and shelf.Hills
	local up = Hills and Hills:Awake()
	return up ~= nil and up ~= false and up.key == places[id].hill
end

function Tasks:Open(land: string, player: any?): { any }
	local list, single = {}, player ~= nil and alone(player)
	for id, row in ctx:Global().open do
		local shut = gone(id, row.now)
			or player and Sleep.still(player, row.kind)
			or single and Config.KINDS[row.kind].bodies
		if row.land == land and not shut then
			table.insert(list, {
				id = id,
				kind = row.kind,
				land = land,
				x = row.x,
				z = row.z,
				till = row.till,
				needs = needs(places[id]),
			})
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

-- The same for what lies on the shelf.
function shelf.Open(land: string, player: any?): { any }
	return Tasks:Open(land, player)
end

function Tasks:Hint(player: any, task: string?): any
	local this = shelf.Mine(player)
	local place = places[if this then this.task else task or ""]
	local hint = place and not ctx:Global().open[place.id].till and kinds[place.kind].Hint
	return hint and hint(shelf, place, ctx:Global().open[place.id].now, player, this) or nil
end

-- A place has one piece of the patch: the hole its own number, something in the wrong size the next of three.
local function sew(player: any, place: any, what: string)
	if what == "hole" then
		local n = 0
		for _, row in Config.PLACES[place.land] do
			if row.kind == "hole" then
				n += 1
				if row.id == place.id and n <= 6 then
					Story:Sew(player, place.land, "hole" .. n)
				end
			end
		end
	elseif what == "wrong" then
		for n = 1, 3 do
			if not Story:Sewn(player, place.land, "wrong" .. n) then
				Story:Sew(player, place.land, "wrong" .. n)
				return
			end
		end
	elseif what ~= "game" or (Config.OWN[place.land] or {})[place.kind] then
		Story:Sew(player, place.land, what)
	end
end

-- All holes of a land in one go. In the save there is nothing: a run is over with the evening.
local function run(player: any, place: any)
	local all, time = ctx:Session(player).run, ctx:Exact()
	all[place.id] = time
	ctx:DirtySession(player, "run")
	for _, row in Config.PLACES[place.land] do
		if row.kind == place.kind and time - (all[row.id] or -math.huge) > Config.RUN then
			return
		end
	end
	Story:Sew(player, place.land, "run")
end

-- Once a real day an egg lies behind the last door of one of the six, another one each day: it hops out after whoever has been there.
local function egg(player: any, place: any)
	local Nests, was = ctx:GetSystem("Nests"), ctx:Session(player).was
	-- the day on which she went in: the clock may strike while she is down there
	local now = if was and was.task == place.id then was.at else ctx:Exact()
	local eggs, today = ctx:Section(player).eggs, Calendar.day(now)
	if not Nests or eggs[place.land] == today or Rules.egg(place.land, now) ~= place.id then
		return
	end
	local homes = Lands.ById[place.land].homes
	local lines = { homes[1 + today % 2], homes[2 - today % 2] }
	local wish = shelf.Friends.Wish and shelf.Friends:Wish(player, lines, place.land)
	if Nests:Give(player, { line = wish and wish.line or lines[1], way = "lostEgg" }) then
		eggs[place.land] = today
		ctx:Dirty(player, "eggs", place.land)
		ctx:RequestSave(player)
	end
end

function Tasks:Finish(player: any, task: string): (boolean, boolean?)
	local place = places[task]
	local kind = place and Config.KINDS[place.kind]
	if not kind or not ctx:Section(player) then
		return false
	end
	local done, day = ctx:Section(player).done, Rules.day(ctx:Exact())
	local pays, new = done[task] ~= day, done[task] == nil
	local stars = 0
	if pays then
		done[task] = day
		ctx:Dirty(player, "done", task)
		stars = kind.stars
		local Dew = ctx:GetSystem("Dew")
		if Dew then
			Dew:Take(player, place.kind)
		end
		Bag:Add(player, "star", "all", stars, place.kind)
		if kind.stuff then
			Bag:Add(player, "stuff", Lands.ById[place.land].stuff, kind.stuff, place.kind)
		end
		if new then
			sew(player, place, kind.sew)
		end
	end
	if kind.sew == "hole" then
		egg(player, place)
		run(player, place)
	end
	if kind.memory then
		shelf.Friends:Remember(player, kind.memory)
	end
	local flags = Flags.Done(player, place, ctx:Global().open[task].now)
	ctx.Net:Fire(player, "Solved", { task = task, kind = place.kind, stars = stars, flags = flags })
	ctx.Bus:Publish("Done", player, {
		task = task,
		kind = place.kind,
		land = place.land,
		problem = kind.problem == true,
		paid = pays,
	})
	return true, pays
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

-- Nobody sees it go, nobody sees it come, and nobody is on her way to it (Caps keeps it for her, ninety seconds at the most).
local function unseen(place: any, n: number): boolean
	local to, Caps = place.all[n], ctx:GetSystem("Caps")
	return #shelf.Mount:Within(place.x, place.z, Config.UNSEEN) == 0
		and #shelf.Mount:Within(to.x, to.z, Config.UNSEEN) == 0
		and not (Caps and Caps:Coming(`task {place.id} {times[place.id]}`, place.x, place.z))
end

-- The next one happens here, or where it stands today.
local function open(place: any)
	Flags.Fresh(place.id)
	local before = ctx:Global().open[place.id]
	if before and kinds[place.kind].Close then
		kinds[place.kind].Close(shelf, place, before.now)
	end
	local spot = Rules.spot(place, Rules.day(ctx:Exact()))
	if spot and spot ~= place.spot and (not place.spot or unseen(place, spot)) then
		Rules.move(place, spot)
	end
	times[place.id] = (times[place.id] or 0) + 1 -- after the move: until then it is still the old one somebody may run to
	local seed = Rng.seed(place.id, Rules.day(ctx:Exact()), times[place.id])
	local kind = kinds[place.kind]
	ctx:Global().open[place.id] = {
		kind = place.kind,
		land = place.land,
		x = place.x,
		z = place.z,
		spot = place.spot,
		seed = seed,
		till = false,
		now = if kind.Open then kind.Open(shelf, place, seed) else {},
	}
	shelf.Show(place.id)
	ctx.Bus:Publish(
		"Opened",
		nil,
		{ task = place.id, kind = place.kind, land = place.land, x = place.x, z = place.z }
	)
end

local function leave(player: any)
	local this = shelf.Mine(player)
	if this then
		local place = places[this.task]
		shelf.Free(player)
		local left = kinds[place.kind].Left
		if left then
			left(shelf, place, ctx:Global().open[place.id].now, player)
		end
	end
end

-- Somebody stands there who has not done it today: what a friend has just solved does not rest before her eyes.
local function waits(id: string, state: any): boolean
	local day = Rules.day(ctx:Exact())
	for _, player in shelf.Mount:Within(state.x, state.z, Config.WAITS) do
		local save = ctx:Section(player)
		if save and save.done[id] ~= day then
			return true
		end
	end
	return false
end

-- It is won: what her hand has put into its things flies home as the reward, and does not stay in the weights until they come again.
local freed: { [string]: number } = {}
local function home(place: any, state: any, time: number)
	local things = kinds[place.kind].Things
	if things and freed[place.id] ~= state.seed and time >= state.till - Config.FEAST + Config.HOME then
		freed[place.id] = state.seed
		for _, key in things(state.now) do
			shelf.Big:Forget(key)
		end
	end
end

-- Where everybody is, asked once in a step: 70 places want to know it, up to four times each, five times a second.
local stand: { any } = {}
local function everybody()
	table.clear(stand)
	for _, player in ctx:Players() do
		local at = shelf.Mount:Where(player)
		if at then
			table.insert(stand, { player = player, x = at.x, z = at.z })
		end
	end
end

local function around(x: number, z: number, reach: number): { any }
	local list = {}
	for _, one in stand do
		if (one.x - x) ^ 2 + (one.z - z) ^ 2 <= reach * reach then
			table.insert(list, one.player)
		end
	end
	return list
end

local function step(seconds: number)
	local time = ctx:Exact()
	everybody()
	for index = #casts, 1, -1 do
		if casts[index].till <= time then
			table.remove(casts, index)
		end
	end
	local busy: { [string]: boolean } = {} -- somebody is in it, however far away she is by now
	for _, player in ctx:Players() do
		local this = shelf.Mine(player)
		if this then
			busy[this.task] = true
		end
	end
	local day = Rules.day(time)
	for id, place in places do
		local spot = place.spot and Rules.spot(place, day)
		if spot and spot ~= place.spot and not busy[id] and unseen(place, spot) then
			open(place) -- a new day: it stands somewhere else
		end
		local state = ctx:Global().open[id]
		local kind = Config.KINDS[place.kind]
		local near = around(state.x, state.z, Config.LOOK)
		Sleep.two(state, place, around)
		if state.till then
			home(place, state, time)
			local rested = time >= state.till + (kind.rest or Config.REST)
			if rested or time >= state.till and waits(id, state) then
				open(place)
			end
		elseif kinds[place.kind].Tick and (busy[id] or #near > 0 and not Sleep.quiet(place, near)) then
			for _, player in if kind.well then near else {} do
				Flags.Near(id, state, player)
			end
			kinds[place.kind].Tick(shelf, place, state.now, seconds)
		elseif kinds[place.kind].Idle then
			kinds[place.kind].Idle(shelf, place, state.now)
		end
	end
end

-- Nobody stands in a land where nothing of some kind is left to do: whoever rests there gets up early.
local function watch()
	local all, time = ctx:Global().open, ctx:Exact()
	for _, player in ctx:Players() do
		local at = shelf.Mount:Where(player)
		local near, asleep = {}, {}
		for id, state in if at then all else {} do
			local close = (state.x - at.x) ^ 2 + (state.z - at.z) ^ 2 <= Watch.REACH ^ 2
			if close and not Sleep.still(player, state.kind) then
				local kind = Config.KINDS[state.kind]
				local row = { id = id, length = kind.length, mood = kind.mood, since = state.till or 0 }
				if not state.till then
					table.insert(near, row)
				elseif time >= state.till then -- not in the middle of its feast
					table.insert(asleep, row)
				end
			end
		end
		for _, id in Watch.wake(near, asleep) do
			open(places[id])
		end
	end
end

-- It goes on somewhere else: from now on this is where one looks for it.
function shelf.Move(task: string, x: number, z: number)
	local state = ctx:Global().open[task]
	state.x, state.z = x, z
	shelf.Show(task)
end

-- The next one at once, without a feast.
function shelf.Again(task: string)
	open(places[task])
end

-- These start after us, some of them not at all: asked for when somebody needs them.
local LATER = { Wild = true, Hills = true, Settings = true, Clouds = true }
setmetatable(shelf, {
	__index = function(_, name)
		return if LATER[name] and ctx then ctx:GetSystem(name) else nil
	end,
})

function Tasks.Init(context)
	ctx = context
	Bag, Story = ctx:GetSystem("Bag"), ctx:GetSystem("Story")
	for _, name in { "Big", "Mount", "Land", "Friends" } do
		shelf[name] = ctx:GetSystem(name)
	end
	for id, row in Config.KINDS do
		kinds[id] =
			require(script.Kinds:FindFirstChild(row.module) or error("Tasks: no module " .. row.module))
	end
	shelf.Big:RegisterKind("p", {
		Look = function(key: string, player: any?): any
			local look = pieces[key]
			return look and look(player)
		end,
	})
	ctx:Global().open = {}
	Flags.Init(ctx, shelf, kinds)
	for _, place in Rules.places() do
		if not place.later then
			places[place.id] = place
			open(place)
		end
	end

	ctx.Bus:Subscribe("Powers.Cast", function(player, cast)
		table.insert(casts, {
			x = cast.tx,
			z = cast.tz,
			power = cast.power,
			reach = if cast.shape == "ring" or cast.shape == "land" then cast.reach else 0,
			till = ctx:Exact() + Config.CAST,
			user = player and player.UserId,
		})
	end)

	ctx.Bus:Subscribe("Big.Sized", function(player, news)
		local this = player and shelf.Mine(player)
		local kind = this and kinds[this.kind]
		if this then
			shelf.Did(player)
		end
		if kind and kind.Sized and news.size ~= news.was and news.key == shelf.Mount:Lead(player) then
			kind.Sized(shelf, places[this.task], ctx:Global().open[this.task].now, player, this, news.size)
		end
	end)

	ctx.Net:Handle("Begin", function(player, args)
		local place = places[args.task]
		local kind = place and kinds[place.kind]
		local state = place and ctx:Global().open[place.id]
		if state and state.till then
			ctx:Fail("Just a moment.") -- they still cheer, or it is already coming back
		elseif not kind or shelf.Mine(player) or shelf.Mount:Busy(player) then
			ctx:Fail("Not just now.")
		elseif not shelf.Mount:Near(player, place.x, place.z, Config.NEAR + (place.wide or 0) / 2) then
			ctx:Fail("Go a little closer.")
		end
		local sleeps = Sleep.ask(player, place)
		if sleeps then
			return sleeps
		elseif not kind.Begin then
			ctx:Fail("Not just now.")
		end
		return kind.Begin(shelf, place, state.now, player)
	end)
	ctx.Net:Handle("Act", function(player, args)
		local place = places[args.task]
		local kind = place and kinds[place.kind]
		local state = place and ctx:Global().open[place.id]
		if not kind or not kind.Act or state.till then
			ctx:Fail("Not just now.")
		end
		return kind.Act(shelf, place, state.now, player, args.what, args.n)
	end)
	ctx.Net:Handle("Leave", function(player)
		leave(player)
	end)

	Boo.Init(ctx, shelf)
	Hitch.Init(ctx, shelf)
	Ways.Init(ctx, shelf, places)
	House.Init(ctx, shelf)
	Sleep.Init(ctx, shelf)
	Slide.Init(ctx, shelf, places)
	Dyed.Init(ctx, shelf, places)

	local last = ctx:Exact()
	ctx:Every(Config.STEP, function()
		local now = ctx:Exact()
		step(math.min(1, now - last)) -- a slow server lets nobody wait longer
		last = now
	end)
	ctx:Every(Watch.EVERY, watch)
end

function Tasks.PlayerAdded(player)
	local session = ctx:Session(player)
	session.now, session.ways, session.run, session.hitch = false, {}, {}, false
	session.slide = false
	shelf.ShowMine(player)
end

function Tasks.PlayerRemoving(player)
	Ways.Gone(player)
	Hitch.Gone(player)
	leave(player)
	Flags.Gone(player)
end

return Tasks

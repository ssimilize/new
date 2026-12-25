--[[
	Home, server: a player's ranch: where it is, what stands there, who may touch it. Messages: shared/Contract.luau.

	Save      step = 1..10, pieces = { [p<n>] = { recipe, x, z, turn, size, by?, glow?, lit? } }, next, invited = { [u<id>] = true },
	          guests = { g1.. = { line, stuff, slot, gift = { kind, id, n } | false } }, likes = { [line] = n }, came = period of the last
	          glow = hours of light a seed has had, lit = until when they are counted
	          on, at, n = what it stands on or in (shared/Stack)
	          cases = { [c<n>] = { pieces, the carrier first; on = index in this list; size, glow, moods = as it was } }     packed with all
	          that was in them
	          moods = { m1..m3 = { [slot] = size } }      only what was not as by nature
	          by = user id of a guest who gave it; whoever puts it away while she is here gets her own things back
	          giant = { at, day = when he opened his eye, dream = seconds of play since }: the one underneath. at = 0 asleep, 1 = eye open and eight lights: he waits for a Hill to get up,
	          2 = he has seen it, or dreamt of it after an hour of play or on another day, and gets up as soon as she is at home, 3 = he has got up (NUMBERS.md 17.6)
	          gave = { day, got = { prank1, prank2, light_<guest> } }: what has paid today (once a day, on whatever server)
	          bricks = false | { x, z }: a present lies there | true: given      spot = { x, z } | false: where she was, for a line that breaks
	          gate = "all" | "friends" | "none": who may come in
	          weekly = { week, got = { [line] = true } }: which guests of this week have given her their piece
	          mail = { { id, user, day } }: lies in the letterbox      posted = { [u<id>] = day }: into whose she has put something today
	          kinds = { [recipe] = true }: what has found its place once: the first time pays Config.KIND stars, once for ever
	          outs = { [u<id>] = day }: walked out of the gate, till the next real day or an invitation
	          hill = true: she has been a hill once; pairs = { user, .. }: with whom, when it was a friend's light: a picture with both faces
	          hangs on both walls (PAIRS at most, the newest first)
	          down = true: she has been inside a Hollow; before that the second step is not offered
	          tucks = { [m<n>] = { user } }: a guest has tucked this sleeper in; until she takes the blanket off
	          asked = false | { line, stuff }: this one is the next to come (Expect), until it is there
	          kept = false | { kind, id, n }: she was away for the second time of Config.MISSED, and somebody has kept this for her; it waits
	          for action Kept as long as it takes, and there is never a second one meanwhile
	          toy = true: she has made a toy; the very first one is a present (Config.FIRST_TOY)
	          tiny = false | { n, day, want = recipe | false, slot? }: who looks for a home under the doorstep (shared/Tiny): a new one each
	          real day at the most, and one that has found nothing yet stays until it has
	Session   site = id | false, lights, free, stones, held = false | why the next step has to wait, morning = { { name, x, z, y?, act? } } (Morning; the one
	          that is told first, the others only get a light), missed = 0..2: how many of the times in Config.MISSED she was away,
	          pranks = { { id, who = { m<n> }, x, z, spot, day, done? } }: what those at home did over night (shared/Pranks), x and z in the frame
	          of the ranch. A new list as well when a real day turns while she plays (as soon as she is not at home, or has helped with all)
	          up = true: she is up, topic Up
	          friends = { [u<id>] = true }: friends on Roblox who are here; they live beside each other, and carry a lantern for each other
	Global    sites = { [s<n>] = false | { user, name, step, rev } }        rev grows with every change of pieces
	          sites[..].left = { { user, till, found? } }: lights guests have left at the gate      .tucks = { [m<n>] = user id }
	Handover  gift: a thing out of her bag into the letterbox of somebody who is here
	Hears     Hud.Hid (PEOPLE.md 1: what is between the two ends), Hold.Held, Big.Sized, Friends.Team, Friends.Home, Friends.Remembered, Hills.Up

	API
	  Home:Site(player) -> { id, x, z } | nil        Home:Owner(x, z, y?) -> player | nil     whose ranch is here
	  Home:Step(player) -> 1..10                     Home:Pieces(player) -> { [slot] = piece }
	  Home:May(player, owner) -> boolean             may change things there: the owner and who is invited
	  Home:Lights(player) -> number                  lights of the home: families whose land is open (Friends:Families, 36 at most) + 2 a step + Big:Over
	                                                 + RegisterLights (purse "home")
	  Home:RegisterLights(name, fn(player) -> more)  a light somebody left burning
	  Home:RegisterPost(name, fn(player, id) -> boolean)    this friend has something to do: it does not laze about at home
	  Home:Pals(player) -> { [id] = { line, stuff, coat, hat, size } }     who does
	  Home:Spot(player, x, z) -> X, Z                from the frame of the ranch into the world, wherever it is just now
	  Home:Frame(player) -> cframe | nil, walks      the ranch: its gate at +z. walks = it is on the way, y = its deck
	  Home:RegisterFrame(name, fn(player, now) -> cframe | nil)     it is not on its hill just now (walk); the phones have the same
	  Home:Add(player, recipe, x, z, turn?) -> slot | nil     a present: stands on the free place nearest to there
	  Home:Find(player, recipe) -> slot, piece       the first one of this kind
	  Home:RegisterCalls(name, fn(player) -> boolean)    true = visitors come twice as often (a call tower somebody works at)
	  Home:Hush(player, on)                          nobody builds, no visitor comes: a Suction Night. What a guest did here goes back only when
	                                                 it is over
	  Home:Giant(player) -> 0..3                     see giant.at; topic Rises when he gets up
	  Home:RegisterStep(name, fn(player, to) -> why | nil)     the next step has to wait (walk: he has not walked yet)
	  Home:RegisterStones(name, count(player) -> n, take(player, n) -> boolean)     stones laid by: in a step each stands for three units of
	                                                 stuff that are missing (Rules.cost, session.Home.stones)
	  Home:Wished(player, name)                      the wish of this visitor came true: it has no other one while it is here (village)
	  Home:Morning(name, fn(player) -> { x, z, y?, act? } | nil)      something happened while she was away: when she wakes at home it says so,
	                                                 in the order of Config.TOLD, four at most; the phones hear cue Tells
	                                                 { name, act, at }
	  Home:Busy(player) -> boolean             she has the hammer out, or a night runs on her ranch
	  Home:Open(player, owner) -> boolean      may she come in (the gate)? The first time for a pair it asks Roblox
	  Home:Expect(player, line, stuff) -> boolean    this one comes with the next visitors, even when all places are taken. Only one at a time;
	                                                 false: another one is asked already, it is here with its present, or it would not come
	                                                 (a legend, a land that is closed, nothing stands here to look at)
	  Home:Unbuilt(player) -> recipe | nil     a toy that has never found its place here and that she could make right now, the cheapest first
	  Home:Call(player)                              visitors come now, whatever the hour (the first evening, a call tower)

	The laziest cheats: placing what one has not (Bag:Take first), placing at somebody's home (only when invited, and it stays a thing
	of the giver), pocketing from afar (Mount says where she is). Gain: nothing.
]]

local replicated = game:GetService("ReplicatedStorage")
local Calendar = require(replicated.Content.Calendar)
local Foods = require(replicated.Content.Foods)
local Table = require(replicated.Content.Big)
local Decor = require(replicated.Content.Decor)
local Lands = require(replicated.Content.Lands)
local Stuffs = require(replicated.Content.Stuffs)
local Providers = require(replicated.Packages.Providers)
local Config = require(replicated.Systems.Home.Config)
local Guests = require(replicated.Systems.Home.Guests)
local Pranks = require(replicated.Systems.Home.Pranks)
local Rules = require(replicated.Systems.Home.Rules)
local Stack = require(replicated.Systems.Home.Stack)
local Things = require(replicated.Systems.Home.Things)
local Tiny = require(replicated.Systems.Home.Tiny)
local Undo = require(replicated.Systems.Home.Undo)

local Home = {
	Name = "Home",
	Dependencies = { "Big", "Land", "Mount", "Friends", "Bag" },
	OptionalDependencies = { "Story", "Dew", "Hud", "Hills" }, -- Story asks here as well: only while the game runs
	Profile = {
		Version = 1,
		Default = function()
			return {
				step = 1,
				pieces = {},
				next = 1,
				invited = {},
				guests = {},
				likes = {},
				came = 0,
				cases = {},
				moods = {},
				giant = { at = 0 },
				bricks = false,
				spot = false,
				gate = "all",
				mail = {},
				weekly = { week = 0, got = {} },
				posted = {},
				tucks = {},
				down = false,
				hill = false,
				pairs = {},
				gave = { day = 0, got = {} },
				kinds = {},
				outs = {},
				asked = false,
				kept = false,
				toy = false,
				tiny = false,
			}
		end,
	},
}

local ctx, Big, Land, Mount, Friends, Bag
local dawns = Providers.new("Home.Morning")
local more, posts, calls, hands, waits, frames =
	Providers.new("Home.Lights"),
	Providers.new("Home.Posts"),
	Providers.new("Home.Calls"),
	Providers.new("Home.Hands"),
	Providers.new("Home.Steps"),
	Providers.new("Home.Frames")
local places: { [string]: any } = {} -- [site id] = row of Lands.SITES
local stills: { [string]: CFrame } = {} -- [site id] = its frame, as long as the ranch is on its hill
local owners: { [number]: any } = {} -- user id -> player; the kernel knows her only when PlayerAdded is over, Big asks before
local hushed: { [number]: boolean } = {}
local quarry: { [string]: { count: (any) -> number, take: (any, number) -> boolean } } = {}
local stood: { [any]: { at: Vector3, goes: boolean } } = {} -- where each ranch was a second ago
local friendly: { [string]: true | number } = {} -- "smaller id_larger id": friends on Roblox, or when Roblox said no
local AGAIN = 60 -- seconds until a no is asked again: they may have become friends here
local tall: { [number]: number } = {} -- user id -> things as large as a hill; nil: count them again
local kept: { [string]: number } = {} -- key -> as large as it was in the save: so large it may be again in a shell that is smaller now
local later: { [number]: { any } } = {} -- user id -> { { user, done } }: what guests did here goes back after the night
local trails: { [string]: any } = {} -- [site id] = what of a ranch is new since when, for the neighbours (traced)
local laid: { [any]: number } = {} -- the day whose scenes she has had
local ups: { [any]: any } = {} -- who is not up yet: { left = seconds, from?, woke }
local UP = { seconds = 25, studs = 3 }
local blooms: { [any]: string } = {} -- the slot of a flower that opened while she was away
local owed: { [number]: { any } } = {} -- guest's user id -> { { owner, kind, id, n } }: her light was found while she was away
local TRAIL = 200 -- so many put away pieces are remembered for the neighbours, then they get everything once
local LINES = 1000 -- more than there are: everybody who would come at all
local wakes: { [any]: any } = {} -- who has just come in: { left = seconds until she stands somewhere, away = seconds she was not here, gone = the
-- same without the kernel's end at seven days }
local ROW = 3 -- so many at once are a row
local DOLL = "doll" -- the scene of a morning on which she was missed: they have built her
local calm: { [any]: number } = {} -- until then the one underneath stays down: she has just come back, and enough speaks to her
local PRANK = "made_cake" -- as much room as this, as large as a horse
local undo = Undo.new()
local shining: { [number]: any } = {} -- guest's user id -> { owner = user id, till }: her light burns at that gate
local visited: { [string]: boolean } = {} -- "guest_owner": today
local visits = 0 -- which day that is
local answers: { [any]: { any } } = {} -- the last answers of each: a question that comes again gets the same one
local ANSWERS = 8
local MINUTE = 20 -- seconds between two looks at visitors, seeds and the one underneath
local LETTER = 30 -- days: after that nobody knows any more who a present was from

-- ─── Where ───────────────────────────────────────────────────────────────────────────

function Home:Site(player: any): any
	local session = ctx:Session(player)
	return session and session.site and places[session.site] or nil
end

function Home:RegisterFrame(name: string, fn: (any, number) -> CFrame?)
	return frames:Register(name, fn)
end

function Home:Frame(player: any): (CFrame?, boolean)
	local site = Home:Site(player)
	if not site then
		return nil, false
	end
	local walks = frames:List(player, ctx:Now())[1]
	return walks or stills[site.id], walks ~= nil
end

-- Under a ranch that walks one is not on it: y says so, where somebody knows it.
function Home:Owner(x: number, z: number, y: number?): any
	-- Asked for everybody over every ranch: where it is first, who she is only for the one that matches.
	local now = ctx:Now()
	for id, row in ctx:Global().sites do
		local owner = row and owners[row.user]
		if owner then
			local walks = frames:List(owner, now)[1]
			local frame = walks or stills[id]
			if
				frame
				and (frame.X - x) ^ 2 + (frame.Z - z) ^ 2 < Config.FENCE ^ 2
				and not (walks and y and y < frame.Y - Config.UNDER)
			then
				local known = ctx:PlayerByUserId(row.user) -- nil while she is still coming in
				if known then
					return known
				end
			end
		end
	end
	return nil
end

-- Is she at this ranch, within `reach` of its middle?
local function near(player: any, owner: any, reach: number): boolean
	local frame = Home:Frame(owner)
	return frame ~= nil and Mount:Near(player, frame.X, frame.Z, reach)
end

function Home:Spot(player: any, x: number, z: number): (number?, number?)
	local frame = Home:Frame(player)
	if not frame then
		return nil, nil
	end
	local at = (frame * CFrame.new(x, 0, z)).Position
	return at.X, at.Z
end

-- Held for the first time this week, a family that is a guest where she stands gives a piece for the home.
local function brings(player: any, news: any)
	local at = ctx:Session(player) and Mount:Where(player)
	local now = ctx:Now()
	local land = at and Calendar.visits(Calendar.day(now), news.line)
	if not land or Lands.at(at.x, at.z) ~= land then
		return
	end
	local save, week = ctx:Section(player).weekly, Calendar.week(now)
	if save.week ~= week then
		save.week, save.got = week, {}
	end
	local recipe = Rules.brings(week, news.line, land)
	if save.got[news.line] or not recipe then
		return
	elseif Bag:Add(player, "thing", recipe, 1, "guest") > 0 or Home:Add(player, recipe, 0, -20) then
		save.got[news.line] = true
		ctx:Dirty(player, "weekly")
		ctx.Net:Fire(player, "Brings", { recipe = recipe, line = news.line })
	end
end

-- Said once, when the ranch sets off or is somewhere else all at once (its frame is walk's; the site stays hers).
local function underway()
	for _, player in ctx:Players() do
		local frame = Home:Frame(player)
		local was = stood[player]
		if frame then
			local goes = was ~= nil and (frame.Position - was.at).Magnitude > 3
			if goes and not was.goes then
				ctx.Bus:Publish("Moved", player, { site = ctx:Session(player).site })
			end
			stood[player] = { at = frame.Position, goes = goes }
		end
	end
end

-- One of the two does not want the other: everything between them says "not now" and nobody learns why.
local function hides(a: any, b: any): boolean
	local Hud = ctx:GetSystem("Hud")
	return Hud ~= nil and Hud.Hidden ~= nil and Hud:Hidden(a, b)
end

-- The save knows ids, never names. Nobody is called by name to whom she does not want to see.
local function nameOf(player: any, user: number?): string?
	local other = user and ctx:PlayerByUserId(user)
	if not user or other and hides(player, other) then
		return nil
	end
	return if other then other.DisplayName else ctx.Services.Players.NameOf(user)
end

-- Friends on Roblox. Asking takes time: a yes is kept as long as both are here, a no for a minute. From the yes on each of the two sees a
-- lantern over the head of the other, and her on the map.
local function befriended(a: any, b: any): boolean
	local pair = math.min(a.UserId, b.UserId) .. "_" .. math.max(a.UserId, b.UserId)
	local known = friendly[pair]
	if known == true then
		return true
	elseif known and ctx:Now() - known < AGAIN then
		return false
	end
	local yes = ctx.Services.Players.IsFriendsWith(a, b.UserId) == true
	if owners[a.UserId] ~= a or owners[b.UserId] ~= b then
		return yes -- one of them has left meanwhile
	end
	friendly[pair] = yes or ctx:Now()
	for me, you in if yes then { [a] = b, [b] = a } else {} do
		local session = ctx:Session(me)
		if session then
			session.friends = session.friends or {}
			session.friends["u" .. you.UserId] = true
			ctx:DirtySession(me, "friends")
		end
	end
	return yes
end

local function greets(player: any)
	for _, other in table.clone(owners) do -- also who is only just coming in
		if other ~= player and owners[player.UserId] == player then
			befriended(player, other)
		end
	end
end

-- Two who become friends while both are here: the oldest no is asked again, one at a time.
local function regreets()
	local pair, since = nil, ctx:Now() - AGAIN
	for name, known in friendly do
		if known ~= true and known <= since then
			pair, since = name, known
		end
	end
	if pair then
		local ids = string.split(pair, "_")
		local a, b = owners[tonumber(ids[1]) :: number], owners[tonumber(ids[2]) :: number]
		ctx.Services.Spawn(befriended, a, b)
		if friendly[pair] == since then
			friendly[pair] = ctx:Now() -- Roblox is still thinking: the others get their turn
		end
	end
end

-- Two who come together live side by side: the free place nearest to a friend who is here already.
local function beside(player: any): string?
	local sites = ctx:Global().sites
	for _, other in ctx:Players() do
		local row = other ~= player and Home:Site(other)
		if row and befriended(player, other) and not hides(player, other) then
			local best, near = nil, math.huge
			for _, site in Lands.SITES do
				local far = (site.x - row.x) ^ 2 + (site.z - row.z) ^ 2
				if not sites[site.id] and far < near then
					best, near = site.id, far
				end
			end
			if best then
				return best
			end
		end
	end
	return nil
end

local function claim(player: any): string | false
	local sites = ctx:Global().sites
	local friend = beside(player)
	if friend then
		return friend
	end
	for _, id in Config.FIRST do
		if places[id] and not sites[id] then
			return id
		end
	end
	for _, site in Lands.SITES do
		if not sites[site.id] then
			return site.id
		end
	end
	return false
end

-- Everybody's picture of this ranch is out of date.
-- To the other systems here: count again.
local function told(player: any, rev: number)
	ctx.Bus:Publish("Changed", player, { owner = player.UserId, rev = rev })
end

-- And to the phones of the neighbours: ask again. (A size comes to them through Big.)
local function changed(player: any)
	local session = ctx:Session(player)
	local row = session and session.site and ctx:Global().sites[session.site]
	if row then
		row.rev += 1
		row.step = Home:Step(player)
		ctx:DirtyGlobal("sites", session.site)
		told(player, row.rev)
	end
end

-- ─── What it has ─────────────────────────────────────────────────────────────────────

function Home:Step(player: any): number
	return ctx:Section(player).step
end

function Home:Pieces(player: any): { [string]: any }
	return ctx:Section(player).pieces
end

function Home:RegisterLights(name: string, fn)
	return more:Register(name, fn)
end

-- Nobody builds here and no visitor comes, as long as it is on: a Suction Night.
-- While the hammer is out or a night runs, the toys here do nothing for guests: the phones read it from the site.
local function rests(player: any)
	local session = ctx:Session(player)
	local row = session and session.site and ctx:Global().sites[session.site]
	local on = Home:Busy(player)
	if row and (row.rests == true) ~= on then
		row.rests = on or nil
		ctx:DirtyGlobal("sites", session.site)
	end
end

local setBack: (owner: any, user: number, done: { any }) -> number

function Home:Hush(player: any, on: boolean)
	hushed[player.UserId] = if on then true else nil
	rests(player)
	local list = later[player.UserId]
	if not on and list then
		later[player.UserId] = nil
		for _, one in list do
			setBack(player, one.user, one.done)
		end
	end
end

-- She builds, or a night runs: nobody asks her for a swap or a game now.
function Home:Busy(player: any): boolean
	local session = ctx:Session(player)
	return hushed[player.UserId] == true or session ~= nil and session.hammer == true
end

local function hammer(player: any, args: any)
	ctx:Session(player).hammer = args.on
	rests(player)
	return {}
end

-- ─── The gate ────────────────────────────────────────────────────────────────────────

-- Everybody, friends (of Roblox, or who builds here), nobody. Asking Roblox takes time: once for each pair.
function Home:Open(player: any, owner: any): boolean
	local save = ctx:Section(owner)
	local who = save.gate
	if player == owner then
		return true
	elseif hides(player, owner) then
		return false -- one of the two hides from the other: that holds at the gate as well
	elseif save.outs["u" .. player.UserId] == Calendar.day(ctx:Now()) then
		return false -- out is out, until tomorrow
	elseif who == "all" then
		return true
	elseif who == "none" then
		return false
	elseif Home:May(player, owner) then
		return true
	end
	return befriended(player, owner)
end

-- Softly outside, looking back at the gate.
local function out(player: any, owner: any): boolean
	local frame, walks = Home:Frame(owner)
	if not frame or walks or Mount:Busy(player) then
		return false
	end
	local at = (frame * CFrame.new(0, 0, Config.GATE.z + 34)).Position
	local back = frame.Position - at
	Mount:Put(player, at.X, Land:Height(at.X, at.Z), at.Z, "home", math.atan2(back.X, back.Z))
	return true
end

local function gate(player: any, args: any)
	ctx:Section(player).gate = args.who
	ctx:Dirty(player, "gate")
	return { who = args.who }
end

local uninvite: (owner: any, user: number) -> number

-- She stays out until the next real day, or until she is invited again (PEOPLE.md 3).
local function lead(player: any, args: any)
	local guest, save = ctx:PlayerByUserId(args.user), ctx:Section(player)
	local at = guest and guest ~= player and Mount:Where(guest)
	if not at or Home:Owner(at.x, at.z, at.y) ~= player then
		ctx:Fail("They are not here just now.")
	end
	local today = Calendar.day(ctx:Now())
	for user, day in save.outs do
		if day ~= today then
			save.outs[user] = nil
		end
	end
	save.outs["u" .. args.user] = today
	ctx:Dirty(player, "outs")
	uninvite(player, args.user)
	out(guest, player) -- busy, or the ranch is on its way: `guests` does it as soon as it can be done
	return {}
end

function Home:RegisterCalls(name: string, fn: (any) -> boolean)
	return calls:Register(name, fn)
end

-- Up to which size somebody who is not invited may fill a thing here out of her own hand: fn(player, owner, slot) -> 0..3 | nil.
function Home:RegisterHand(name: string, fn: (any, any, string) -> number?)
	return hands:Register(name, fn)
end

function Home:RegisterStep(name: string, fn: (any, number) -> string?)
	return waits:Register(name, fn)
end

function Home:RegisterStones(name: string, count: (any) -> number, take: (any, number) -> boolean): () -> ()
	quarry[name] = { count = count, take = take }
	return function()
		quarry[name] = nil
	end
end

function Home:RegisterPost(name: string, fn)
	return posts:Register(name, fn)
end

function Home:Pals(player: any): { [string]: any }
	local team, list = Friends:Team(player), {}
	local out = {}
	for _, one in if Friends.Out then Friends:Out(player) else {} do
		out[one.id] = true
	end
	for _, id in Friends:List(player) do
		local row = Friends:Get(player, id)
		local free = row ~= nil and not out[id] and not table.find(team, id)
		for _, yes in posts:List(player, id) do
			free = free and not yes
		end
		if free then
			list[id] = {
				line = row.line,
				stuff = row.stuff,
				coat = row.coat,
				hat = row.hat,
				size = Big:Size(Friends:Key(player, id)),
			}
		end
	end
	return list
end

-- Families, not friends, and only those whose own land is open: friends knows them. What the own pool cannot hold any more shines here too.
function Home:Lights(player: any): number
	local families = if Friends.Families then Friends:Families(player) else #Friends:List(player) -- stand-ins in specs may lack it
	return math.min(families, Config.FAMILIES)
		+ 2 * Home:Step(player)
		+ (if Big.Over then Big:Over(player) else 0)
		+ more:Sum(player)
end

-- With some steps the giant below hands one of his lights up: it is hers for ever. content/Big says which.
local function gifts(player: any): boolean
	local before = Big:Pool(player) + (if Big.Over then Big:Over(player) else 0)
	for step = 2, Home:Step(player) do
		if Table.GRANTS["step_" .. step] then
			Big:Grant(player, "step_" .. step)
		end
	end
	return Big:Pool(player) + (if Big.Over then Big:Over(player) else 0) > before
end

function Home:May(player: any, owner: any): boolean
	return player == owner
		or ctx:Section(owner).invited["u" .. player.UserId] == true and not hides(player, owner)
end

function Home:Find(player: any, recipe: string): (string?, any)
	for slot, piece in Home:Pieces(player) do
		if piece.recipe == recipe then
			return slot, piece
		end
	end
	return nil, nil
end

-- Why she cannot take this step yet, whatever she has.
local function held(player: any, to: number): string | false
	for _, why in waits:List(player, to) do
		return why
	end
	return false
end

-- What her press has laid by, all presses together.
local function stones(player: any): number
	local sum = 0
	if not ctx:IsReady(player) then
		return 0 -- work may not know her yet
	end
	for _, one in quarry do
		sum += math.max(0, one.count(player))
	end
	return sum
end

local function lay(player: any, n: number): boolean
	if n > stones(player) then
		return false
	end
	for _, one in quarry do
		local some = math.min(n, one.count(player))
		if some > 0 and one.take(player, some) then
			n -= some
		end
	end
	return n == 0
end

local function lights(player: any)
	local session = ctx:Session(player)
	if not session then
		return
	end
	local all, free, wait = Home:Lights(player), Big:Free(player, "home"), held(player, Home:Step(player) + 1)
	local n = stones(player)
	if session.lights ~= all or session.free ~= free or session.held ~= wait or session.stones ~= n then
		session.lights, session.free, session.held, session.stones = all, free, wait, n
		ctx:DirtySession(player)
	end
end

-- ─── Building ────────────────────────────────────────────────────────────────────────

-- The ranch she stands on when she may build there; else her own. `user` = whose she means: a question that is late never touches
-- another one (every ranch has a p1).
local function here(player: any, user: number?): any
	local at = Mount:Where(player)
	local owner = at and Home:Owner(at.x, at.z, at.y)
	if user and (owner or player).UserId ~= user then
		ctx:Fail("It is too far away.")
	end
	if hushed[(owner or player).UserId] then
		ctx:Fail("Not just now.")
	end
	if owner and owner ~= player then
		if not Home:May(player, owner) then
			ctx:Fail("This is somebody's home. Ask for an invitation.")
		end
		return owner
	end
	return player
end

-- on = nil: on the ground, x and z are studs.
type Where = { x: number, z: number, turn: number, on: string?, at: string?, n: number? }

local function stand(piece: any, where: Where)
	local at = if where.on then where.at or "top" else nil
	local inside = at ~= nil and at ~= "top"
	piece.x, piece.z = if inside then 0 else where.x, if inside then 0 else where.z
	piece.turn, piece.on, piece.at = where.turn, where.on, at
	piece.n = if inside then where.n or 1 else nil
end

local function whereof(piece: any): any
	return { x = piece.x, z = piece.z, turn = piece.turn, on = piece.on, at = piece.at, n = piece.n }
end

local function alike(piece: any, where: any): boolean
	for name, value in whereof(piece) do
		if where[name] ~= value then
			return false
		end
	end
	return piece.on == where.on
end

local function note(player: any, owner: any, entry: any)
	if player ~= owner then
		undo:Note(owner.UserId, player.UserId, entry, ctx:Now())
	end
end

local function may(
	save: any,
	slot: string?,
	recipe: string,
	size: number,
	where: Where,
	load: Stack.Load?
): (boolean, string?)
	if where.on then
		return Stack.may(save.pieces, slot, recipe, size, {
			on = where.on,
			at = where.at or "top",
			n = where.n,
			x = where.x,
			z = where.z,
		}, load)
	end
	return (Rules.fits(save.pieces, save.step, recipe, where.x, where.z, size, slot)),
		"Something stands there."
end

local function full(save: any): boolean
	return Rules.count(save.pieces) >= Config.STEPS[save.step].pieces
end

local function put(owner: any, recipe: string, where: Where, by: number?): string
	local save, thing = ctx:Section(owner), Things.get(recipe) :: any
	local slot = "p" .. save.next
	save.next += 1
	local piece = { recipe = recipe, size = thing.natural, by = by }
	stand(piece, where)
	save.pieces[slot] = piece
	tall[owner.UserId] = nil
	ctx:Dirty(owner, "next")
	ctx:Dirty(owner, "pieces", slot)
	changed(owner)
	return slot
end

-- A guest has put these down herself just now: so they stand.
local function gives(player: any, owner: any, slots: { string })
	for _, slot in slots do
		local piece = Home:Pieces(owner)[slot]
		note(player, owner, { how = "put", slot = slot, now = whereof(piece), size = piece.size })
	end
end

-- It stands: the others hear of it, and a kind of thing that finds its place for the first time pays, once for ever.
local function placed(player: any, owner: any, slot: string, recipe: string)
	ctx.Bus:Publish("Placed", player, { slot = slot, recipe = recipe, owner = owner.UserId })
	local kinds, thing = ctx:Section(player).kinds, Things.get(recipe)
	if thing and thing.kind ~= "work" and not kinds[recipe] then
		kinds[recipe] = true
		ctx:Dirty(player, "kinds")
		local stars = Bag:Add(player, "star", "all", Config.KIND, "first")
		ctx.Net:Fire(player, "First", { user = owner.UserId, slot = slot, stars = stars })
	end
end

function Home:Add(player: any, recipe: string, x: number, z: number, turn: number?): string?
	local thing, save = Things.get(recipe), ctx:Section(player)
	if not thing or thing.kind ~= "work" and full(save) then
		return nil -- whoever gives it keeps it for her; only a workplace finds room on a full hill
	end
	local toX, toZ = Rules.near(save.pieces, save.step, recipe, x, z, thing.natural)
	if not toX or not toZ then
		return nil
	end
	local slot = put(player, recipe, { x = toX, z = toZ, turn = turn or 0 })
	placed(player, player, slot, recipe)
	return slot
end

-- A suitcase is called by what lies on top. When an update took that out of the game, the next one that is still in it takes its place.
local function mend(save: any): boolean
	local changed = false
	for _, list in { save.mail, save.tucks } do -- names of other children do not stay in a save
		for _, one in list do
			one.from = nil
		end
	end
	for name, list in save.cases do
		if Things.get(list[1].recipe) then
			continue
		end
		local order, index = {}, {}
		for _, known in { true, false } do
			for at, one in list do
				if (Things.get(one.recipe) ~= nil) == known then
					table.insert(order, one)
					index[at] = #order
				end
			end
		end
		if not Things.get(order[1].recipe) then
			continue -- nothing of it is in the game just now: it waits
		end
		for at, one in order do
			local on = one.on and index[one.on]
			if not on or on >= at then
				one.on, one.at, one.n = nil, nil, nil
			else
				one.on = on
			end
		end
		save.cases[name], changed = order, true
	end
	return changed
end

-- Somebody a stud high comes to the plank with a suitcase and wishes for one of her small things. Nothing small, nobody today.
local function wishes(player: any)
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	local tiny = save.tiny
	if tiny and (tiny.want or tiny.day >= today) then
		return
	end
	local bag = if Bag.List then Bag:List(player, "thing") else {}
	save.tiny = {
		n = tiny and tiny.n or 0,
		day = today,
		want = Tiny.pick(save.pieces, bag, today, player.UserId) or false,
		slot = tiny and tiny.slot or nil,
	}
	ctx:Dirty(player, "tiny")
end

-- The owner has put something down: it moves in, when that is what it wished for.
local function settles(player: any, owner: any)
	local save, tiny = ctx:Section(owner), ctx:Section(owner).tiny
	local slot = player == owner and tiny and tiny.want and Tiny.met(save.pieces, tiny.want)
	if slot then
		tiny.n, tiny.slot, tiny.want, tiny.day = tiny.n + 1, slot, false, Calendar.day(ctx:Now())
		ctx:Dirty(owner, "tiny")
		Bag:Add(owner, "star", "all", Tiny.STARS, "tiny")
	end
end

local function unpack(player: any, owner: any, args: any): any
	local save = ctx:Section(owner)
	local list = save.cases[args.case]
	if not list or list[1].recipe ~= args.recipe then
		ctx:Fail("It is not in your bag.")
	elseif Rules.count(save.pieces) + #list > Config.STEPS[save.step].pieces then
		ctx:Fail("The hill is full. Put something away first.")
	end
	local ok, why =
		may(save, nil, args.recipe, (Things.get(args.recipe) :: any).natural, args, Stack.load(list))
	if not ok then
		ctx:Fail(why)
	end
	save.cases[args.case] = nil
	ctx:Dirty(owner, "cases")
	-- The next suitcase may be called the same: that one is not the one a guest has packed.
	for _, notes in undo.all[owner.UserId] or {} do
		for index = #notes, 1, -1 do
			if notes[index].case == args.case then
				table.remove(notes, index)
			end
		end
	end
	local slots, wanted = {}, {}
	for index, one in list do
		local where: any = if index == 1
			then args
			else { x = one.x, z = one.z, turn = one.turn, on = slots[one.on], at = one.at, n = one.n }
		local thing = Things.get(one.recipe) :: any
		if not thing then
			continue -- an update took it out of the game: the others come out all the same
		elseif index > 1 and not where.on then -- what carried it is gone: beside the house, or into the bag
			local x, z = Rules.near(save.pieces, save.step, one.recipe, args.x, args.z, thing.natural)
			if not x or not z then
				local kind, id = Things.bag(one.recipe)
				Bag:Add(owner, kind, id, 1, "home")
				continue
			end
			where = { x = x, z = z, turn = one.turn }
		end
		slots[index] = put(owner, one.recipe, where, one.by)
		local slot = slots[index]
		if one.size and one.size ~= save.pieces[slot].size then
			local key = Rules.key(owner.UserId, slot)
			wanted[key], kept[key] = one.size, one.size
		end
		save.pieces[slot].glow = one.glow
		for name, size in one.moods or {} do
			if save.moods[name] then
				save.moods[name][slot] = size
				ctx:Dirty(owner, "moods")
			end
		end
	end
	if next(wanted) then
		Big:Sizes(owner, wanted) -- as it was packed, the largest first, as far as the lights reach
		for key in wanted do
			kept[key] = nil
		end
		lights(owner)
	end
	ctx.Bus:Publish("Placed", player, { slot = slots[1], recipe = args.recipe, owner = owner.UserId })
	settles(player, owner)
	return { slot = slots[1] }
end

-- What those who are with her will not forget (content/Memories).
local function remember(player: any, kind: string, id: string?)
	if Friends.Remember then
		Friends:Remember(player, kind, id)
	end
end

-- The first house stands, as large as a house: a present lies beside its door.
local function present(player: any)
	local save = ctx:Section(player)
	if save.bricks then
		return
	end
	for _, piece in save.pieces do
		local thing = Things.get(piece.recipe) :: any
		if thing and thing.kind == "land" and piece.size >= 2 and not piece.on then
			local a, out = math.rad(piece.turn * 45), Things.wide(thing, piece.size) + 5
			local x = piece.x + math.sin(a) * out + math.cos(a) * 5
			local z = piece.z + math.cos(a) * out - math.sin(a) * 5
			local toX, toZ = Rules.near(save.pieces, save.step, "home_brick", x, z, 1)
			if toX and toZ then
				save.bricks = { x = toX, z = toZ }
				ctx:Dirty(player, "bricks")
			end
			return
		end
	end
end

local function unwrap(player: any)
	local save = ctx:Section(player)
	local at = save.bricks
	if type(at) ~= "table" then
		ctx:Fail("It is not there any more.")
	elseif hushed[player.UserId] then
		ctx:Fail("Not just now.")
	elseif not near(player, player, Config.FENCE) then
		ctx:Fail("It is too far away.")
	elseif Rules.count(save.pieces) + #Config.BRICKS > Config.STEPS[save.step].pieces then
		ctx:Fail("The hill is full. Put something away first.")
	end
	local row = Rules.bricks(save.pieces, save.step, at.x, at.z)
	if not row then
		ctx:Fail("They want to stand in a row. Make some room.")
	end
	save.bricks = true
	ctx:Dirty(player, "bricks")
	local slots = {}
	for index, one in row do
		slots[index] = put(player, "home_brick", { x = one.x, z = one.z, turn = one.turn })
		if one.size ~= save.pieces[slots[index]].size then
			Big:SetSize(player, Rules.key(player.UserId, slots[index]), one.size)
		end
		placed(player, player, slots[index], "home_brick")
	end
	return { slots = slots }
end

local sprout: (player: any) -> ()

-- The first go of the day shakes the dew off and warms the egg on her back.
local function dew(player: any, kind: string)
	local Dew = ctx:GetSystem("Dew")
	if Dew then
		Dew:Take(player, kind)
	end
end

local function place(player: any, args: any)
	local owner = here(player, args.user)
	if args.case then
		return unpack(player, owner, args)
	end
	local save, thing = ctx:Section(owner), Things.get(args.recipe)
	local kind, id = Things.bag(args.recipe)
	if not thing or thing.kind == "work" or Bag:Count(player, kind, id) < 1 then
		ctx:Fail("It is not in your bag.")
	elseif full(save) then
		ctx:Fail("The hill is full. Put something away first.")
	end
	local ok, why = may(save, nil, args.recipe, (thing :: any).natural, args)
	if not ok then
		ctx:Fail(why)
	end
	Bag:Take(player, kind, id, 1, "home")
	local by = if owner ~= player then player.UserId else nil
	local slot = put(owner, args.recipe, args, by)
	gives(player, owner, { slot })
	placed(player, owner, slot, args.recipe)
	settles(player, owner)
	dew(player, "build")
	if owner == player then
		remember(player, "house")
	end
	return { slot = slot }
end

local function move(player: any, args: any)
	local owner = here(player, args.user)
	local save = ctx:Section(owner)
	local piece = save.pieces[args.slot]
	if not piece then
		ctx:Fail("It is not there any more.")
	end
	local ok, why = may(save, args.slot, piece.recipe, piece.size, args)
	if not ok then
		ctx:Fail(why)
	end
	local was = whereof(piece)
	stand(piece, args)
	note(player, owner, { how = "move", slot = args.slot, was = was, now = whereof(piece) })
	ctx:Dirty(owner, "pieces", args.slot)
	changed(owner)
	settles(player, owner)
	return { slot = args.slot }
end

local function gone(owner: any, slot: string)
	local save = ctx:Section(owner)
	Big:Forget(Rules.key(owner.UserId, slot))
	save.pieces[slot] = nil
	tall[owner.UserId] = nil
	ctx:Dirty(owner, "pieces", slot)
	for _, mood in save.moods do
		if mood[slot] then
			mood[slot] = nil
			ctx:Dirty(owner, "moods")
		end
	end
end

-- With all that is on and in it.
local function pack(owner: any, slots: { string }): string
	local save = ctx:Section(owner)
	local n = 1
	while save.cases["c" .. n] do
		n += 1
	end
	if n > Config.CASES then
		ctx:Fail("The bag is full.")
	end
	local list, index = {}, {}
	for at, slot in slots do
		local piece = save.pieces[slot]
		index[slot] = at
		local moods
		for name, mood in save.moods do
			if mood[slot] then
				moods = moods or {}
				moods[name] = mood[slot]
			end
		end
		local natural = (Things.get(piece.recipe) or {} :: any).natural
		list[at] = {
			recipe = piece.recipe,
			size = if piece.size ~= natural then piece.size else nil,
			glow = piece.glow,
			moods = moods,
			x = piece.x,
			z = piece.z,
			turn = piece.turn,
			by = piece.by,
			on = if at > 1 then index[piece.on] else nil,
			at = if at > 1 then piece.at else nil,
			n = if at > 1 then piece.n else nil,
		}
	end
	for _, slot in slots do
		gone(owner, slot)
	end
	save.cases["c" .. n] = list
	ctx:Dirty(owner, "cases")
	return "c" .. n
end

local function away(player: any, args: any)
	local owner = here(player, args.user)
	local save = ctx:Section(owner)
	local piece = save.pieces[args.slot]
	if not piece then
		return { slot = args.slot } -- it is away already
	end
	local thing = Things.get(piece.recipe)
	if thing and thing.kind == "work" then
		ctx:Fail("It stays. You can move it.")
	end
	local slots = Stack.all(save.pieces, args.slot)
	sprout(owner) -- the hours of a seed count until now
	piece = save.pieces[args.slot]
	if #slots > 1 or piece.glow then -- a seed keeps the light it has had
		local was, recipe = whereof(piece), piece.recipe
		local case = pack(owner, slots)
		note(player, owner, { how = "away", slot = args.slot, was = was, recipe = recipe, case = case })
		changed(owner)
		lights(owner)
		return { slot = args.slot, case = case }
	end
	local to = if piece.by == player.UserId then player else owner
	local kind, id = Things.bag(piece.recipe)
	if Bag:Add(to, kind, id, 1, "home") < 1 then
		ctx:Fail("The bag is full.")
	end
	if to == owner then
		note(player, owner, {
			how = "away",
			slot = args.slot,
			was = whereof(piece),
			recipe = piece.recipe,
			size = piece.size,
			by = piece.by,
		})
	end
	gone(owner, args.slot)
	changed(owner)
	lights(owner)
	return { slot = args.slot }
end

-- One more: out of the bag, else made of stars and stuff. nil = it cannot be, and why.
local function again(player: any, owner: any, recipe: string, size: number, where: Where): (string?, string?)
	local save = ctx:Section(owner)
	if full(save) then
		return nil, "The hill is full. Put something away first."
	end
	local ok, why = may(save, nil, recipe, size, where)
	if not ok then
		return nil, why
	end
	local kind, id = Things.bag(recipe)
	if Bag:Count(player, kind, id) > 0 then
		Bag:Take(player, kind, id, 1, "home")
	else
		local stars, stuff, n = Rules.again(recipe)
		if not stars then
			return nil, "There is only this one."
		elseif
			Bag:Count(player, "star", "all") < stars
			or n ~= 0 and Bag:Count(player, "stuff", stuff) < (n :: number)
		then
			return nil, "Not enough for that yet."
		end
		Bag:Take(player, "star", "all", stars, "toy")
		if n ~= 0 then
			Bag:Take(player, "stuff", stuff, n, "toy")
		end
	end
	local slot = put(owner, recipe, where, if owner ~= player then player.UserId else nil)
	placed(player, owner, slot, recipe)
	return slot, nil
end

-- As large as those they were made after, as far as the lights of the home reach.
local function sized(owner: any, like: { [string]: string })
	local pieces, wanted = Home:Pieces(owner), {}
	for slot, from in like do
		if pieces[from].size ~= pieces[slot].size then
			wanted[Rules.key(owner.UserId, slot)] = pieces[from].size
		end
	end
	if next(wanted) then
		Big:Sizes(owner, wanted)
	end
end

local function row(player: any, args: any)
	local owner = here(player, args.user)
	local piece = Home:Pieces(owner)[args.slot]
	if not piece then
		ctx:Fail("It is not there any more.")
	end
	local slots, like, why = {}, {}, nil
	for _, to in args.to do
		local slot, no =
			again(player, owner, piece.recipe, piece.size, { x = to.x, z = to.z, turn = to.turn })
		if not slot then
			why = no
			break
		end
		table.insert(slots, slot)
		like[slot] = args.slot
	end
	if #slots == 0 then
		ctx:Fail(why)
	end
	sized(owner, like)
	gives(player, owner, slots)
	if #slots >= ROW then
		dew(player, "row")
	end
	return { slots = slots }
end

local function copy(player: any, args: any)
	local owner = here(player, args.user)
	local save = ctx:Section(owner)
	local pieces = save.pieces
	local piece = pieces[args.slot]
	local thing = piece and Things.get(piece.recipe)
	if not piece or not thing then
		ctx:Fail("It is not there any more.")
	end
	local where: any = piece.on and Stack.free(pieces, piece.recipe, piece.size, piece.on, piece.at)
	if where then
		where.x, where.z, where.turn = where.x or 0, where.z or 0, piece.turn
	else
		local spot = Stack.spot(pieces, args.slot)
		local x, z = Rules.near(
			pieces,
			save.step,
			piece.recipe,
			spot.x + 2 * Things.wide(thing :: any, piece.size) + 1,
			spot.z,
			piece.size
		)
		if not x then
			ctx:Fail("The hill is full. Put something away first.")
		end
		where = { x = x, z = z, turn = piece.turn }
	end
	local old = Stack.all(pieces, args.slot)
	local first, why = again(player, owner, piece.recipe, piece.size, where)
	if not first then
		ctx:Fail(why)
	end
	local new, slots, like = { [args.slot] = first }, { first }, { [first :: string] = args.slot }
	for index = 2, #old do
		local one = pieces[old[index]]
		local on = new[one.on]
		local slot = on
			and again(
				player,
				owner,
				one.recipe,
				one.size,
				{ x = one.x, z = one.z, turn = one.turn, on = on, at = one.at, n = one.n }
			)
		if slot then
			new[old[index]], like[slot] = slot, old[index]
			table.insert(slots, slot)
		end
	end
	sized(owner, like)
	gives(player, owner, slots)
	return { slot = first, slots = slots }
end

-- The whole ranch in one of three ways: everything that shrinks first, then the largest first. What the lights do not reach
-- for stays small.
local function mood(player: any, args: any)
	local save, name = ctx:Section(player), "m" .. args.n
	if hushed[player.UserId] then
		ctx:Fail("Not just now.")
	end
	if args.keep then
		local sizes, count = {}, 0
		for slot, piece in save.pieces do
			local thing = Things.get(piece.recipe)
			if thing and piece.size ~= thing.natural then
				sizes[slot] = piece.size
				count += 1
			end
		end
		save.moods[name] = sizes
		ctx:Dirty(player, "moods")
		return { sizes = count }
	elseif not save.moods[name] then
		ctx:Fail("This lantern is still empty. Hold it to keep the ranch as it is.")
	end
	local wanted, count = {}, 0
	for slot, piece in save.pieces do
		local thing = Things.get(piece.recipe)
		local size = thing and (save.moods[name][slot] or thing.natural)
		if size and size ~= piece.size and (thing :: any).kind ~= "work" then
			wanted[Rules.key(player.UserId, slot)] = size
			count += 1
		end
	end
	if count > 0 then
		Big:Sizes(player, wanted)
	end
	return { sizes = count }
end

local function pocket(player: any, args: any)
	local thing = Land:Thing(args.key)
	if not thing or not Things.get(thing.recipe) then
		ctx:Fail("This one stays here.")
	elseif not Mount:Near(player, thing.x, thing.z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	elseif Bag:Room(player, "thing") < 1 then
		ctx:Fail("The bag is full.")
	end
	local recipe, why = Land:Pocket(args.key)
	if not recipe then
		ctx:Fail(why)
	end
	Bag:Add(player, "thing", recipe, 1, "pocket")
	return { recipe = recipe }
end

-- ─── The letterbox ───────────────────────────────────────────────────────────────────

local function flag(owner: any)
	local site = Home:Site(owner)
	local row = site and ctx:Global().sites[site.id]
	local full = #ctx:Section(owner).mail > 0
	if row and (row.mail == true) ~= full then
		row.mail = full or nil
		ctx:DirtyGlobal("sites", site.id)
	end
end

-- Something small out of my bag for whoever lives there; once a day for each ranch.
local function post(player: any, args: any)
	local site = ctx:Global().sites[args.site]
	local owner = site and ctx:PlayerByUserId(site.user)
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	if not owner or owner == player or Home:Step(owner) < Config.BOX.step then
		ctx:Fail("Nobody lives there.")
	elseif not Home:Open(player, owner) then
		ctx:Fail("Not just now.")
	end
	local x, z = Home:Spot(owner, Config.GATE.x + Config.BOX.x, Config.GATE.z + Config.BOX.z)
	local mail, name = ctx:Section(owner).mail, "u" .. owner.UserId
	if not Mount:Near(player, x, z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	elseif save.posted[name] == today then
		ctx:Fail("One a day for each ranch.")
	elseif #mail >= Config.BOX.most then
		ctx:Fail("The letterbox is full.")
	elseif not Things.get(args.id) or Bag:Count(player, "thing", args.id) < 1 then
		ctx:Fail("It is not in your bag.")
	end
	for user, day in save.posted do
		if day ~= today then
			save.posted[user] = nil
		end
	end
	save.posted[name] = today
	ctx:Dirty(player, "posted") -- before it goes: a second tap meanwhile is the second one of this day
	local got, why = ctx.Handover:Give("gift", player, args.id, owner)
	if not got and why ~= "later" then
		if ctx:Section(player) then
			save.posted[name] = nil
			ctx:Dirty(player, "posted")
		end
		ctx:Fail("Not just now.")
	end
	return {}
end

-- Out of her bag into the letterbox of the other one: never in both, never in none, whenever the server dies.
local letter = {
	leave = function(player: any, id: string): (any, string?)
		if not Bag:Take(player, "thing", id, 1, "post") then
			return nil, "gone"
		end
		return { id = id }
	end,
	take = function(player: any, what: any, from: number): any
		local list = ctx:Section(player).mail
		if #list >= Config.BOX.most + ANSWERS then -- a few may have been on their way at once
			return false
		end
		table.insert(list, { id = what.id, user = from, day = Calendar.day(ctx:Now()) })
		ctx:Dirty(player, "mail")
		flag(player)
		return true
	end,
	back = function(player: any, what: any): boolean
		return Bag:Add(player, "thing", what.id, 1, "post") == 1
	end,
}

local function mail(player: any)
	local save, got = ctx:Section(player), {}
	if #save.mail == 0 then
		return { got = got } -- taken already, the answer got lost
	elseif not near(player, player, Config.FENCE) then
		ctx:Fail("It is too far away.")
	elseif Bag:Room(player, "thing") < 1 then
		ctx:Fail("The bag is full.") -- the rest waits
	end
	while save.mail[1] and Bag:Room(player, "thing") > 0 do
		local one = table.remove(save.mail, 1)
		Bag:Add(player, "thing", one.id, 1, "post")
		table.insert(got, one)
	end
	ctx:Dirty(player, "mail")
	flag(player)
	local today = Calendar.day(ctx:Now())
	for index, one in got do -- asking for a name takes time: everything is in her bag before that
		got[index] =
			{ id = one.id, from = if today - (one.day or 0) <= LETTER then nameOf(player, one.user) else nil }
	end
	return { got = got }
end

local function make(player: any, args: any)
	local count = Bag:Count(player, "thing", args.id)
	if count > args.have then
		return { count = count } -- made already, the answer got lost
	end
	local stars, stuff, n = Rules.price(args.id)
	local save = ctx:Section(player)
	local free = args.id == Config.FIRST_TOY and not save.toy
	if not stars then
		ctx:Fail("Somebody has to find this one.")
	elseif Bag:Room(player, "thing") < 1 then
		ctx:Fail("The bag is full.")
	elseif
		not free
		and (Bag:Count(player, "star", "all") < stars or Bag:Count(player, "stuff", stuff) < (n :: number))
	then
		ctx:Fail("Not enough for that yet.")
	end
	if not free then
		Bag:Take(player, "star", "all", stars, "toy")
		Bag:Take(player, "stuff", stuff, n, "toy")
	end
	if not save.toy then
		save.toy = true
		ctx:Dirty(player, "toy")
	end
	Bag:Add(player, "thing", args.id, 1, "made")
	return { count = count + 1 }
end

-- A toy that has never found its place here and that she could make right now, the cheapest first (caps); nil while somebody builds.
function Home:Unbuilt(player: any): string?
	local save = ctx:Section(player)
	if not save or Home:Busy(player) or Bag:Room(player, "thing") < 1 or full(save) then
		return nil
	elseif not save.toy then
		return Config.FIRST_TOY -- a present
	end
	local stars, best, price = Bag:Count(player, "star", "all"), nil, math.huge
	for _, row in Decor.List do
		local cost, stuff, n = Rules.price(row.id)
		if
			cost
			and cost <= stars
			and (cost < price or cost == price and row.id < best)
			and not save.kinds[row.id]
			and Bag:Count(player, "stuff", stuff) >= (n :: number)
		then
			best, price = row.id, cost
		end
	end
	return best
end

local function step(player: any, args: any)
	local save = ctx:Section(player)
	if args.to <= save.step then
		return { step = save.step }
	elseif args.to > save.step + 1 then
		ctx:Fail("One step after the other.")
	end
	local wait = held(player, args.to)
	if wait then
		ctx:Fail(wait)
	end
	local stuffs = {}
	for _, land in Lands.List do
		stuffs[land.stuff] = Bag:Count(player, "stuff", land.stuff)
	end
	local cost = Rules.cost(args.to, stuffs, stones(player))
	if not cost or Bag:Count(player, "star", "all") < cost.stars then
		ctx:Fail("Not enough for that yet.")
	end
	if not lay(player, (cost :: any).stones) then
		ctx:Fail("Not enough for that yet.")
	end
	Bag:Take(player, "star", "all", (cost :: any).stars, "step")
	for id, n in (cost :: any).stuffs do
		Bag:Take(player, "stuff", id, n, "step")
	end
	save.step = args.to
	ctx:Dirty(player, "step")
	changed(player)
	local light = gifts(player)
	lights(player)
	ctx.Bus:Publish("Stepped", player, { step = save.step })
	ctx:RequestSave(player)
	return { step = save.step, light = light or nil }
end

-- ─── Others ──────────────────────────────────────────────────────────────────────────

-- What a neighbour's phone has not seen yet: at which rev each piece was last another one. Looked at once for each rev somebody asks for.
local function traced(site: string, row: any, owner: any): any
	local seen = trails[site]
	if not seen or seen.row ~= row or seen.many > TRAIL then
		seen = { row = row, base = row.rev, rev = 0, words = {}, at = {}, many = 0 }
		trails[site] = seen
	end
	if seen.rev == row.rev then
		return seen
	end
	local words, pieces = {}, Home:Pieces(owner)
	for slot, piece in pieces do
		words[slot] =
			`{piece.recipe} {piece.x} {piece.z} {piece.turn} {piece.on or ""} {piece.at or ""} {piece.n or ""}`
		if words[slot] ~= seen.words[slot] then
			seen.at[slot] = row.rev
		end
	end
	for slot in seen.words do
		if not words[slot] then
			seen.at[slot] = row.rev
			seen.many += 1
		end
	end
	seen.words, seen.rev = words, row.rev
	return seen
end

local function look(player: any, args: any)
	local row = ctx:Global().sites[args.site]
	local owner = row and owners[row.user] -- also while she is still coming in: her site is told already
	if not owner then
		return { rev = 0, pieces = {}, may = false }
	elseif row.rev == args.rev then
		return { rev = row.rev, may = Home:May(player, owner) }
	end
	local list, gone = {}, {}
	local seen = traced(args.site, row, owner)
	local part = args.rev >= seen.base and args.rev < row.rev -- she has the rest already
	for slot, piece in Home:Pieces(owner) do
		if part and seen.at[slot] <= args.rev then
			continue
		end
		local one = { slot, piece.recipe, piece.x, piece.z, piece.turn }
		if piece.on then
			one[6], one[7], one[8] = piece.on, piece.at, piece.n or 0
		end
		table.insert(list, one)
	end
	if part then
		for slot, rev in seen.at do
			if rev > args.rev and not seen.words[slot] then
				table.insert(gone, slot)
			end
		end
	end
	return {
		rev = row.rev,
		pieces = list,
		gone = if part then gone else nil, -- there: only what is new since the rev she has
		may = Home:May(player, owner),
		guests = ctx:Section(owner).guests,
		pals = Home:Pals(owner),
	}
end

-- What this guest has moved, put down, put away and resized in the last ten minutes goes back, the newest first. What somebody else has
-- touched since stays, and so does what finds its place taken. -> how many
function setBack(owner: any, user: number, notes: { any }): number
	local save, guest = ctx:Section(owner), ctx:PlayerByUserId(user)
	local count, new = 0, {} :: { [string]: string } -- what was put away comes back under another name
	local stays: { [string]: any } = {} -- where she has moved it herself, and the way back is blocked
	for _, one in notes do
		local slot = new[one.slot] or one.slot
		local piece, done = save.pieces[slot], false
		local was = one.was
		if type(was) == "table" then
			was = table.clone(was)
			was.on = was.on and (new[was.on] or was.on)
		end
		if one.how == "move" and piece and alike(piece, one.now) then
			if may(save, slot, piece.recipe, piece.size, was) then
				stand(piece, was)
				ctx:Dirty(owner, "pieces", slot)
				done = true
			else
				stays[slot] = one.now
			end
		elseif one.how == "size" and piece and piece.size == one.size then
			done = (Big:SetSize(owner, Rules.key(owner.UserId, slot), was))
		elseif
			one.how == "put"
			and piece
			and piece.by == user
			and guest
			and not piece.glow
			and piece.size <= one.size
			and alike(piece, stays[slot] or one.now)
		then
			local kind, id = Things.bag(piece.recipe)
			if #Stack.all(save.pieces, slot) == 1 and Bag:Add(guest, kind, id, 1, "home") == 1 then
				gone(owner, slot)
				done = true
			end
		elseif one.how == "away" and not piece then
			if one.case then
				local args = table.clone(was)
				args.case, args.recipe = one.case, one.recipe
				local ok, news = pcall(unpack, owner, owner, args) -- it says no by failing: then it stays in its suitcase
				if ok then
					new[one.slot], done = news.slot, true
				end
			else
				local kind, id = Things.bag(one.recipe)
				local natural = (Things.get(one.recipe) :: any).natural
				if
					Bag:Count(owner, kind, id) > 0
					and not full(save)
					and (may(save, nil, one.recipe, natural, was))
				then
					Bag:Take(owner, kind, id, 1, "home")
					new[one.slot] = put(owner, one.recipe, was)
					save.pieces[new[one.slot]].by = one.by
					if one.size ~= natural then
						Big:SetSize(owner, Rules.key(owner.UserId, new[one.slot]), one.size)
					end
					done = true
				end
			end
		end
		count += if done then 1 else 0
	end
	if count > 0 then
		changed(owner)
		lights(owner)
	end
	return count
end

-- Not hers any more, and what she did here in the last ten minutes goes back -> how much
function uninvite(owner: any, user: number): number
	local invited, name = ctx:Section(owner).invited, "u" .. user
	if not invited[name] then
		return 0
	end
	invited[name] = nil
	ctx:Dirty(owner, "invited", name)
	local done, back = undo:Take(owner.UserId, user, ctx:Now()), 0
	if hushed[owner.UserId] then -- the night plays with its picture of what stands here
		local list = later[owner.UserId] or {}
		later[owner.UserId] = list
		table.insert(list, { user = user, done = done })
	else
		back = setBack(owner, user, done)
	end
	changed(owner) -- she asks again, and hears that she may not
	return back
end

local function invite(player: any, args: any)
	local save, name = ctx:Section(player), "u" .. args.user
	local invited = save.invited
	if not args.on then
		return { on = false, back = uninvite(player, args.user) }
	elseif not invited[name] then
		local other = ctx:PlayerByUserId(args.user)
		if other == player or not other then
			ctx:Fail("They are not here just now.")
		elseif hides(player, other) then
			ctx:Fail("Not just now.")
		elseif Rules.count(invited) >= Config.INVITED then
			ctx:Fail("So many friends! Take one off the list first.")
		end
	end
	invited[name] = true
	ctx:Dirty(player, "invited", name)
	if save.outs[name] then
		save.outs[name] = nil
		ctx:Dirty(player, "outs")
	end
	changed(player) -- she asks again, and hears that she may
	return { on = true, back = 0 }
end

-- ─── What a guest leaves behind ──────────────────────────────────────────────────────

local function rowOf(owner: any): (any, string?)
	local site = Home:Site(owner)
	local row = site and ctx:Global().sites[site.id]
	return row or nil, site and site.id
end

-- The light flies home. What stands there on it sinks back, as with every light that was only lent.
local function flies(user: number)
	local light = shining[user]
	shining[user] = nil
	local guest, owner = ctx:PlayerByUserId(user), light and owners[light.owner]
	if guest and light and Big.Leave then
		Big:Leave(guest, 0, "u" .. light.owner)
	end
	local row, site = nil, nil
	if owner then
		row, site = rowOf(owner)
	end
	if not row or not row.left then
		return
	end
	local least = math.min(0, Big:Free(owner, "home")) -- too little before is not her fault
	for index = #row.left, 1, -1 do
		if row.left[index].user == user then
			table.remove(row.left, index)
		end
	end
	if #row.left == 0 then
		row.left = nil
	end
	ctx:DirtyGlobal("sites", site)
	for _ = 1, 8 do
		if Big:Free(owner, "home") >= least then
			break
		end
		local slot, size = nil, 0
		for other, piece in Home:Pieces(owner) do
			local thing = Things.get(piece.recipe)
			if
				thing
				and piece.size > thing.natural
				and (piece.size > size or piece.size == size and other < slot)
			then
				slot, size = other, piece.size
			end
		end
		if not slot or not Big:SetSize(owner, Rules.key(owner.UserId, slot), size - 1) then
			break
		end
	end
	lights(owner)
end

-- Till six in the morning of the land, and never for less than a few minutes.
local function dawn(): number
	local now = ctx:Now()
	local till = now + (Config.LIGHT.hour / 24 * Lands.DAY - now) % Lands.DAY
	return if till - now < Config.LIGHT.least then till + Lands.DAY else till
end

-- One of her free lights stays at this gate; once more, and she takes it home herself.
local function light(player: any, args: any)
	local owner = owners[args.user]
	local row, site = nil, nil
	if owner and owner ~= player then
		row, site = rowOf(owner)
	end
	if not row then
		ctx:Fail("They are not here just now.")
	end
	local x, z = Home:Spot(owner, Config.GATE.x, Config.GATE.z)
	if not x or not Mount:Near(player, x, z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	end
	local mine = shining[player.UserId]
	if not args.on then
		if mine and mine.owner == args.user then
			flies(player.UserId)
		end
		return { on = false }
	elseif mine and mine.owner == args.user then
		return { on = true } -- the answer got lost
	elseif Mount:Busy(player) or not Home:Open(player, owner) then
		ctx:Fail("Not just now.")
	elseif row.left and #row.left >= Config.LIGHT.most then
		ctx:Fail("Three lights burn here already.")
	end
	if mine then
		flies(player.UserId) -- from the other gate to this one
	end
	if Big:Free(player) < 1 then
		ctx:Fail("You have no free light for that.")
	end
	local till = dawn()
	shining[player.UserId] = { owner = args.user, till = till }
	row.left = row.left or {}
	table.insert(row.left, { user = player.UserId, till = till })
	ctx:DirtyGlobal("sites", site)
	if Big.Leave then
		Big:Leave(player, 1, "u" .. args.user)
	end
	lights(owner)
	return { on = true }
end

-- She has found it: a treat for both, once a day for each pair.
-- What pays once a day pays once, also after ten minutes away and on another server: the day is in the save. take: from now on it has.
-- day: of which day it is, when that is not today; a newer one in the save stays (the same scene is never laid again).
local function gave(player: any, what: string, take: boolean?, day: number?): boolean
	local save, today = ctx:Section(player), Calendar.day(ctx:Now())
	local of = day or today
	local had = save.gave.day == of and save.gave.got[what] == true
	if take and not had and (of == today or save.gave.day <= of) then
		if save.gave.day ~= of then
			save.gave = { day = of, got = {} }
		end
		save.gave.got[what] = true
		ctx:Dirty(player, "gave")
	end
	return had
end

local function found(player: any, args: any)
	local row, site = rowOf(player)
	for _, one in row and row.left or {} do
		if one.user == args.user then
			if one.found then
				return { n = 0 }
			end
			one.found = true
			ctx:DirtyGlobal("sites", site)
			local guest, day = ctx:PlayerByUserId(args.user), Calendar.day(ctx:Now())
			local n = 0
			if not gave(player, "light_" .. args.user, true) then
				local kind, id, many = Pranks.gift(Pranks.ById.pies, day, player.UserId)
				n = Bag:Add(player, kind, id, many, "light")
				if guest and ctx:Section(guest) then
					Bag:Add(guest, kind, id, many, "light")
				else -- she gets hers when she is back
					owed[args.user] = owed[args.user] or {}
					table.insert(owed[args.user], { owner = player.UserId, kind = kind, id = id, n = many })
				end
			end
			if guest then
				ctx.Net:Fire(guest, "Found", { user = player.UserId })
			end
			return { n = n }
		end
	end
	ctx:Fail("It is not there any more.")
	return nil
end

-- The first time she is a hill, and it was a friend's light that made her one: a picture with both faces, on both walls (NUMBERS 22.13).
local function firstHill(player: any, key: string)
	local save = ctx:Section(player)
	if save.hill or Friends:Key(player, "m" .. (string.match(key, "^m_%d+_(.+)$") or "")) ~= key then
		return
	end
	local givers = if Big.Givers then Big:Givers(player) else nil
	if not givers then
		return -- a round: those lights are nobody's
	end
	save.hill = true
	ctx:Dirty(player, "hill")
	local friend = givers[1] and ctx:PlayerByUserId(givers[1])
	if not friend or friend == player or not ctx:Section(friend) then
		return
	end
	local hers = ctx:Section(friend)
	table.insert(save.pairs, 1, friend.UserId)
	table.insert(hers.pairs, 1, player.UserId)
	for one, list in { [player] = save.pairs, [friend] = hers.pairs } do
		list[Config.PAIRS + 1] = nil
		ctx:Dirty(one, "pairs")
		ctx:RequestSave(one)
		ctx.Net:Fire(one, "Picture", { user = if one == player then friend.UserId else player.UserId })
	end
end

local function blankets(owner: any)
	local row, site = rowOf(owner)
	if not row then
		return
	end
	local out = {}
	for name, tuck in ctx:Section(owner).tucks do
		out[name] = tuck.user
	end
	row.tucks = if next(out) then out else nil
	ctx:DirtyGlobal("sites", site)
end

-- A guest pulls a blanket over a sleeper; the owner takes it off and sees whose it was. Whether it sleeps, the phones know: nothing is won.
local function tuck(player: any, args: any)
	local owner = owners[args.user]
	local tucks = owner and ctx:Section(owner).tucks
	if not tucks or not near(player, owner, Config.FENCE) then
		ctx:Fail("It is too far away.")
	end
	local one = tucks[args.name]
	if owner == player then
		tucks[args.name] = nil
		ctx:Dirty(owner, "tucks")
		blankets(owner)
		return { from = one and nameOf(player, one.user), user = one and one.user }
	elseif not Home:Open(player, owner) then
		ctx:Fail("Not just now.")
	elseif one then
		if one.user ~= player.UserId then
			ctx:Fail("Somebody was faster.")
		end
		return {}
	elseif not Home:Pals(owner)[args.name] then
		ctx:Fail("It is not there any more.")
	end
	tucks[args.name] = { user = player.UserId }
	ctx:Dirty(owner, "tucks")
	blankets(owner)
	return {}
end

-- One of the two has hidden the other: what one has at the home of the other goes, both ways. The invitation is taken back only by
-- whoever hides: the other one's list would tell her (May says no to her all the same).
local function parts(by: number, who: number)
	for home, guest in { [by] = who, [who] = by } do
		local owner = owners[home]
		local save = owner and ctx:Section(owner)
		if save then
			if home == by then
				uninvite(owner, guest)
			end
			local some = false
			for name, one in save.tucks do
				if one.user == guest then
					save.tucks[name], some = nil, true
				end
			end
			if some then
				ctx:Dirty(owner, "tucks")
				blankets(owner)
			end
		end
		if shining[guest] and shining[guest].owner == home then
			flies(guest)
		end
	end
end

-- Inside this gate, looking over the ranch, wherever it is.
local function enter(player: any, frame: CFrame, walks: boolean): (number, number)
	local at = (frame * CFrame.new(0, 0, Config.GATE.z - 10)).Position
	local ground = Land:Height(at.X, at.Z)
	local way = at - frame.Position
	Mount:Put(
		player,
		at.X,
		if walks then math.max(at.Y, ground) + 1 else ground,
		at.Z,
		"home",
		math.atan2(way.X, way.Z)
	)
	return at.X, at.Z
end

-- What those who stayed at home have been up to: two scenes near the gate, on free ground. got: one of them is this one (Pranks.pick).
local function prank(player: any, got: string?)
	local save, names = ctx:Section(player), {}
	local today = Calendar.day(ctx:Now())
	for id, pal in Home:Pals(player) do
		if pal.size < 2 and not save.tucks[id] then -- who is tucked in sleeps on
			table.insert(names, id)
		end
	end
	table.sort(names)
	local list, stands = {}, table.clone(save.pieces)
	for index, one in Pranks.pick(today, player.UserId, names, got) do
		if gave(player, "prank" .. index) then
			continue -- she was away for a cup of tea: this one is over for today
		end
		local spot = Pranks.SPOTS[index]
		local x, z = Rules.near(stands, save.step, PRANK, spot.x, spot.z, 1)
		if x and z then
			stands["prank" .. index] = { recipe = PRANK, x = x, z = z, turn = 0, size = 1 }
			table.insert(list, { id = one.id, who = one.who, x = x, z = z, spot = index, day = today })
		end
	end
	laid[player] = today
	ctx:Session(player).pranks = list
	ctx:DirtySession(player, "pranks")
end

-- A real day has turned while she plays: the scenes of the new one, not under her eyes as long as there is one left to help with.
local function turned(player: any)
	local Story = ctx:GetSystem("Story")
	if
		wakes[player]
		or hushed[player.UserId]
		or (laid[player] or math.huge) >= Calendar.day(ctx:Now())
		or not Story
		or not Story:Did(player, "mama")
	then
		return
	end
	local at, left = Mount:Where(player), false
	for _, one in ctx:Session(player).pranks or {} do
		left = left or not one.done
	end
	if not left or not at or Home:Owner(at.x, at.z, at.y) ~= player then
		prank(player)
	end
end

-- She is there: what they had for her, or the one who needed her is free again. Once a day, on whatever server.
local function helped(player: any, args: any)
	local list = ctx:Session(player).pranks
	local one = list and list[args.n]
	if not one then
		ctx:Fail("It is not there any more.")
	elseif one.done then
		return { gift = one.done } -- the answer got lost
	end
	local x, z = Home:Spot(player, one.x, one.z)
	if not x or not Mount:Near(player, x, z, Config.NEAR) then
		ctx:Fail("It is too far away.")
	end
	local kind, id, n = Pranks.gift(Pranks.ById[one.id], one.day, player.UserId)
	if gave(player, "prank" .. one.spot, true, one.day) then
		n = 0
	end
	one.done = { kind = kind, id = id, n = if n > 0 then Bag:Add(player, kind, id, n, "prank") else 0 }
	ctx:DirtySession(player, "pranks")
	return { gift = one.done }
end

-- How many of the times in Config.MISSED she was away. By the save: the kernel's awaySeconds ends at seven days.
local function missing(seconds: number): number
	local n = 0
	for _, since in Config.MISSED do
		n += if seconds >= since then 1 else 0
	end
	return n
end

-- What has happened meanwhile: everybody who knows something has one word. The first is told, the next ones only get a light. When she
-- was missed, those who dance round the one they have built come before all.
local function morning(player: any, missed: number)
	local tells, order = {}, {}
	for _, one in dawns:List(player) do
		if type(one) == "table" and one.x and one.z then
			local tell = { name = one.name, x = one.x, z = one.z, y = one.y, act = one.act }
			local scene = string.match(one.name, "^prank") ~= nil
			table.insert(tells, tell)
			order[tell] = #tells / 1000
				+ if scene
						and missed > 0
						and one.act == DOLL
					then 0
					elseif scene then #Config.TOLD + 2
					else table.find(Config.TOLD, one.name) or #Config.TOLD + 1
		end
	end
	table.sort(tells, function(a, b)
		return order[a] < order[b]
	end)
	for index = #tells, Config.TELLS + 1, -1 do
		tells[index] = nil
	end
	local session = ctx:Session(player)
	session.morning, session.missed = tells, missed
	ctx:DirtySession(player, "morning")
	ctx:DirtySession(player, "missed")
end

-- One thing for the home from a land that is open, of a kind that has not stood here yet, if there is one left.
local function keeps(player: any)
	local save, all, new = ctx:Section(player), {}, {}
	for _, row in Decor.List do
		if Lands.open(row.world) and Rules.price(row.id) then
			table.insert(all, row.id)
			if not save.kinds[row.id] then
				table.insert(new, row.id)
			end
		end
	end
	local list = if #new > 0 then new else all
	if #list > 0 then
		local at = Calendar.day(ctx:Now()) * 211 + player.UserId
		save.kept = { kind = "thing", id = list[at % #list + 1], n = 1 }
		ctx:Dirty(player, "kept")
	end
end

local function takeKept(player: any)
	local save = ctx:Section(player)
	local gift = save.kept
	if not gift then
		ctx:Fail("Not just now.")
	elseif not near(player, player, Config.FENCE) then
		ctx:Fail("It is too far away.")
	elseif Bag:Room(player, gift.kind) < gift.n then
		ctx:Fail("The bag is full.") -- it waits
	end
	save.kept = false
	ctx:Dirty(player, "kept")
	Bag:Add(player, gift.kind, gift.id, gift.n, "kept")
	return { gift = gift }
end

function Home:Morning(name: string, fn: (any) -> any)
	return dawns:Register(name, function(player)
		local one = fn(player)
		return one and { name = name, x = one.x, z = one.z, y = one.y, act = one.act }
	end)
end

-- Whoever comes back wakes at home, and not in the middle of the land; after a few minutes (another server) where she was. The first
-- evening belongs to the story; two seconds, so that walk has laid him where he went to yesterday; and not when she has already gone off.
local function wake(player: any)
	local one = wakes[player]
	if not one then
		return
	elseif one.left > 1 then
		one.left -= 1
		return
	end
	wakes[player] = nil
	local wait = { left = UP.seconds, woke = false }
	ups[player] = wait
	for _, row in owed[player.UserId] or {} do
		Bag:Add(player, row.kind, row.id, row.n, "light")
		ctx.Net:Fire(player, "Found", { user = row.owner })
	end
	owed[player.UserId] = nil
	local Story = ctx:GetSystem("Story")
	local at, frame, walks = Mount:Where(player), Home:Frame(player)
	if
		Story
		and Story:Did(player, "mama")
		and at
		and frame
		and Mount:Fresh(player)
		and not Mount:Busy(player)
	then
		local spot = ctx:Section(player).spot
		local short = one.away < Config.AWAY
		if short and spot then
			Mount:Put(player, spot.x, Land:Height(spot.x, spot.z), spot.z, "home")
		else
			enter(player, frame, walks)
			wait.woke = true
			if not short then
				local missed = missing(one.gone)
				prank(player, if missed > 0 then DOLL else nil)
				morning(player, missed)
			end
		end
	end
end

-- Once each time she comes in: she has taken a step of her own (on a ranch that walks, seen from its deck), or long enough has gone by.
local function up(player: any)
	local wait = ups[player]
	if not wait then
		return
	end
	local at, frame = Mount:Where(player), Home:Frame(player)
	local here: Vector3? = at and Vector3.new(at.x, 0, at.z)
	if here and frame then
		here = frame:PointToObjectSpace(here) * Vector3.new(1, 0, 1)
	end
	if not wait.from or Mount:Busy(player) then
		wait.from = here -- somebody else moves her
	end
	wait.left -= 1
	if wait.left >= 0 and (not here or (here - wait.from).Magnitude < UP.studs) then
		return
	end
	ups[player] = nil
	local session = ctx:Session(player)
	session.up = true
	ctx:DirtySession(player, "up")
	ctx.Bus:Publish("Up", player, { site = session.site, woke = wait.woke })
end

-- Where she is, for a line that breaks: only firm ground of a land counts.
local function remind(player: any)
	local save, at = ctx:Section(player), Mount:Where(player)
	if wakes[player] or not at or not at.y or Mount:Busy(player) then
		return
	end
	local firm = math.abs(at.y - Land:Height(at.x, at.z)) < 3
	save.spot = if firm then { x = math.round(at.x), z = math.round(at.z) } else false
	ctx:Dirty(player, "spot")
end

local function visit(player: any, args: any)
	local site, row = places[args.site], ctx:Global().sites[args.site]
	if not site or not row then
		ctx:Fail("Nobody lives there.")
	elseif Mount:Busy(player) then
		ctx:Fail("Not just now.")
	end
	local owner = owners[row.user]
	local frame, walks = Rules.frame(site), false
	if owner and not Home:Open(player, owner) then
		ctx:Fail("The gate is shut just now.")
	elseif owner then
		frame, walks = Home:Frame(owner)
	end
	local x, z = enter(player, frame, walks)
	return { x = x, z = z }
end

-- ─── Visitors ────────────────────────────────────────────────────────────────────────

-- The one she has asked for, as it would come; nil: it would not.
local function asked(player: any, line: string, stuff: string, period: number): any
	local save = ctx:Section(player)
	local found: any = nil
	for _, guest in Guests.pick(save.pieces, save.likes, player.UserId, period, LINES) :: { any } do
		if guest.line == line then
			found = guest
			break
		end
	end
	found = found or Guests.called(save.pieces, line, player.UserId, period)
	if found then
		found.stuff = stuff
		if found.gift.kind == "stuff" then
			found.gift.id = stuff -- what it is made of itself
		end
	end
	return found
end

function Home:Expect(player: any, line: string, stuff: string): boolean
	local save = ctx:Section(player)
	if not save or save.asked or not Stuffs.ById[stuff] or not asked(player, line, stuff, 0) then
		return false
	end
	for _, guest in save.guests do
		if guest.line == line and guest.gift then
			return false -- it is here
		end
	end
	save.asked = { line = line, stuff = stuff }
	ctx:Dirty(player, "asked")
	ctx:RequestSave(player)
	return true
end

-- Who comes follows from what stands here, the hour and the player, never from chance at the moment of asking: coming in again
-- brings nobody else. Who still holds a present waits with it, however long she is away; the others make room.
local function come(player: any, period: number, extra: number)
	local save = ctx:Section(player)
	local list = Guests.pick(save.pieces, save.likes, player.UserId, period, extra)
	if #list == 0 and not save.asked then
		return -- nothing to look at yet: the first thing she puts down brings the first one at once
	end
	save.came = period
	ctx:Dirty(player, "came")
	local stay, there, count = {}, {}, 0
	for name, guest in save.guests do
		if guest.gift then
			stay[name], there[guest.line] = guest, true
			count += 1
		end
	end
	local most = Config.GUESTS.most + extra
	local want = save.asked and not there[save.asked.line] and save.asked
	local first = want and asked(player, want.line, want.stuff, period)
	if first then -- before all others, and one place more when who holds a present has them all
		table.insert(list, 1, first)
		most = math.max(most, count + 1)
		save.asked = false
		ctx:Dirty(player, "asked")
	end
	for _, guest in list do
		if count < most and not there[guest.line] then
			local index = 1
			while stay["g" .. index] do
				index += 1
			end
			stay["g" .. index], there[guest.line] = guest, true
			count += 1
		end
	end
	save.guests = stay
	ctx:Dirty(player, "guests")
	changed(player)
end

local function visitors(player: any)
	if hushed[player.UserId] then
		return
	end
	-- Counted in halves: where somebody calls them they come twice as often.
	local period = ctx:Now() // (Config.GUESTS.hours * 1800)
	local called = false
	for _, yes in calls:List(player) do
		called = called or yes == true
	end
	if not called then
		period -= period % 2
	end
	if ctx:Section(player).came < period then
		-- A village of small ones is talked about: one more comes.
		come(player, period, if #Rules.village(ctx:Section(player).pieces) >= 4 then 1 else 0)
	end
end

function Home:Call(player: any)
	come(player, ctx:Now() // (Config.GUESTS.hours * 1800), 1)
end

-- ─── The one underneath ──────────────────────────────────────────────────────────────

function Home:Giant(player: any): number
	return ctx:Section(player).giant.at
end

local function stirs(player: any, at: number)
	ctx:Section(player).giant.at = at
	ctx:Dirty(player, "giant")
end

-- As soon as the home has eight lights he wants to get up at the next Hill that does, wherever it is. Who hears no gong for an hour of
-- play, or comes back on another day: he has dreamt of one. `seconds` since the last time he was asked.
local function giant(player: any, seen: boolean, seconds: number?)
	local save = ctx:Section(player).giant
	if save.at == 0 then
		local Story = ctx:GetSystem("Story")
		if Story and Story:Did(player, "eye") and Home:Lights(player) >= Config.GIANT.lights then
			save.day, save.dream = Calendar.day(ctx:Now()), 0
			stirs(player, 1)
		end
	elseif save.at == 1 and seconds then
		save.day = save.day or Calendar.day(ctx:Now())
		save.dream = (save.dream or 0) + seconds
		ctx:Dirty(player, "giant")
		seen = seen or save.dream >= Config.GIANT.dreams or Calendar.day(ctx:Now()) > save.day
	end
	if save.at == 1 and seen then
		stirs(player, 2)
		ctx:RequestSave(player)
	end
	local site = Home:Site(player)
	if
		save.at == 2
		and ctx:Now() >= (calm[player] or 0)
		and ctx:Session(player).up -- not under the film of her morning
		and site
		and not hushed[player.UserId]
		and not Mount:Busy(player)
		and near(player, player, Config.FENCE)
	then
		stirs(player, 3)
		ctx.Net:FireAll("Rises", { user = player.UserId })
		ctx.Bus:Publish("Rises", player, { site = site.id })
		ctx:RequestSave(player)
	end
end

-- Seeds drink light. Counted by the clock, so it is the same whether she is here or away.
function sprout(player: any)
	local save, now = ctx:Section(player), ctx:Now()
	for slot, piece in save.pieces do
		if piece.recipe == Config.SEED.id then
			local light = Config.SEED.light[piece.size + 1]
			if light > 0 and piece.lit then
				piece.glow = (piece.glow or 0) + math.max(0, now - piece.lit) / 3600 * light
				ctx:Dirty(player, "pieces", slot, "glow")
			end
			if piece.lit or light > 0 then
				piece.lit = if light > 0 then now else nil
				ctx:Dirty(player, "pieces", slot, "lit")
			end
			if (piece.glow or 0) >= Config.SEED.hours then
				Big:Forget(Rules.key(player.UserId, slot)) -- and its light is free again
				piece.recipe = Rules.bloom(save.pieces, slot)
				piece.size, piece.glow, piece.lit = (Things.get(piece.recipe) :: any).natural, nil, nil
				tall[player.UserId] = nil
				ctx:Dirty(player, "pieces", slot)
				changed(player)
				lights(player)
				ctx.Bus:Publish("Bloomed", player, { slot = slot, recipe = piece.recipe })
			end
		end
	end
end

-- It likes it here once more; who has liked it often enough stays.
local function liked(player: any, name: string, guest: any): (number, string?)
	local save = ctx:Section(player)
	local likes, joined = math.min(Config.GUESTS.stay, (save.likes[guest.line] or 0) + 1), nil
	if likes >= Config.GUESTS.stay and not guest.gift then -- with a present still in its arms it waits for her
		joined = Friends:Join(player, { line = guest.line, stuff = guest.stuff, way = "visitor" })
		if joined then
			likes, save.guests[name] = 0, nil
		end
	end
	save.likes[guest.line] = if likes > 0 then likes else nil
	ctx:Dirty(player, "guests")
	ctx:Dirty(player, "likes")
	changed(player)
	ctx.Bus:Publish("Greeted", player, { line = guest.line, likes = likes, joined = joined })
	return likes, joined
end

-- For the wishes of visitors (village): who is here, and one more liking.
function Home:Guests(player: any): { [string]: any }
	local list = {}
	for name, guest in ctx:Section(player).guests do
		list[name] = table.clone(guest)
	end
	return list
end

-- It had a wish and it came true: one for each visit.
function Home:Wished(player: any, name: string)
	local guest = ctx:Section(player).guests[name]
	if guest and not guest.wished then
		guest.wished = true
		ctx:Dirty(player, "guests", name)
	end
end

function Home:Like(player: any, name: string): (number?, string?)
	local guest = ctx:Section(player).guests[name]
	if not guest then
		return nil, nil
	end
	return liked(player, name, guest)
end

local function greet(player: any, args: any)
	local save = ctx:Section(player)
	local guest, site = save.guests[args.guest], Home:Site(player)
	if not guest or not site then
		ctx:Fail("It is not there any more.")
	elseif not guest.gift then
		return { likes = save.likes[guest.line] or 0 } -- thanked already, the answer got lost
	elseif not near(player, player, Config.FENCE) then
		ctx:Fail("It is too far away.")
	elseif guest.gift.kind == "thing" and Bag:Room(player, "thing") < 1 then
		ctx:Fail("The bag is full.") -- it waits with its present as long as it takes
	end
	local gift = guest.gift
	local n = Bag:Add(player, gift.kind, gift.id, gift.n, "visitor")
	guest.gift = false
	local likes, joined = liked(player, args.guest, guest)
	remember(player, "visitor")
	return { gift = { kind = gift.kind, id = gift.id, n = n }, likes = likes, joined = joined }
end

-- A treat for a visitor: the kind of which she has most, so the favourites stay in the basket. Once a visit.
local function feed(player: any, args: any)
	local guest, site = ctx:Section(player).guests[args.guest], Home:Site(player)
	if not guest or not site or guest.gift then
		ctx:Fail("Not just now.")
	elseif guest.fed then
		return { likes = ctx:Section(player).likes[guest.line] or 0, food = guest.fed }
	elseif not near(player, player, Config.FENCE) then
		ctx:Fail("It is too far away.")
	end
	local food, most = nil, 0
	for _, row in Foods.List do
		local n = Bag:Count(player, "treat", row.id)
		if n > most then
			food, most = row.id, n
		end
	end
	if not food or not Bag:Take(player, "treat", food, 1, "visitor") then
		ctx:Fail("Your basket is empty.")
	end
	guest.fed = food
	local likes, joined = liked(player, args.guest, guest)
	return { food = food, likes = likes, joined = joined }
end

-- Who walked in somewhere: told once a day for each ranch.
local function guests()
	local today = Calendar.day(ctx:Now())
	if visits ~= today then
		visits = today
		table.clear(visited)
	end
	for _, player in ctx:Players() do
		local at = Mount:Where(player)
		local owner = at and Home:Owner(at.x, at.z, at.y)
		if owner and owner ~= player and not Home:Open(player, owner) then
			if out(player, owner) then
				ctx:Notify(player, "The gate is shut just now.")
			end
		elseif owner and owner ~= player then
			local pair = player.UserId .. "_" .. owner.UserId
			if not visited[pair] then
				visited[pair] = true
				ctx.Bus:Publish("Visited", player, { owner = owner.UserId })
			end
		end
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

-- So far the hand of somebody who is not invited may fill this thing: a visitor wishes for it.
local function wished(player: any, owner: any, slot: string): number?
	local most = 0
	if hides(player, owner) then
		return nil
	end
	for _, size in hands:List(player, owner, slot) do
		most = math.max(most, size)
	end
	return if most > 0 then math.min(most, 3) else nil
end

-- Asked once a second for each thing that is not as by nature: counted only after something has changed.
local function hillsOf(owner: any): number
	local n = tall[owner.UserId]
	if not n then
		n = 0
		for _, piece in ctx:Section(owner).pieces do
			n += if piece.size == 3 then 1 else 0
		end
		tall[owner.UserId] = n
	end
	return n :: number
end

-- Every answer may get lost on the way, and the phone asks again with the same number (`ask`): done once, answered twice.
local function once(fn: (any, any) -> any): (any, any) -> any
	return function(player, args)
		local had = answers[player] or {}
		for _, one in if args.ask then had else {} do
			if one.ask == args.ask then
				for _, slot in one.answer.slots or { one.answer.slot } do
					ctx:Dirty(player, "pieces", slot) -- what came with the lost answer is lost as well
				end
				return one.answer
			end
		end
		local answer = fn(player, args)
		if args.ask then
			table.insert(had, { ask = args.ask, answer = answer })
			if #had > ANSWERS then
				table.remove(had, 1)
			end
			answers[player] = had
		end
		return answer
	end
end

function Home.Init(context)
	ctx = context
	Big, Land = ctx:GetSystem("Big"), ctx:GetSystem("Land")
	Mount, Friends, Bag = ctx:GetSystem("Mount"), ctx:GetSystem("Friends"), ctx:GetSystem("Bag")
	local sites = {}
	for _, site in Lands.SITES do
		places[site.id], stills[site.id], sites[site.id] = site, Rules.frame(site), false
	end
	ctx:Global().sites = sites

	Big:RegisterPurse("home", function(player)
		return Home:Lights(player)
	end)
	Big:RegisterKind("h", {
		Look = function(key, player)
			local user, slot = Rules.of(key)
			local owner = user and owners[user]
			local piece = owner and ctx:Section(owner).pieces[slot]
			local thing = piece and Things.get(piece.recipe)
			if not thing then
				return nil
			end
			local pieces = ctx:Section(owner).pieces
			local base = pieces[(Stack.root(pieces, slot))]
			local x, z = Home:Spot(owner, base.x, base.z)
			local hills = hillsOf(owner) - (if piece.size == 3 then 1 else 0)
			local may = player == nil or Home:May(player, owner)
			local at = player and Mount:Where(player)
			return {
				-- Over the whole lawn, for whoever is on it.
				reach = if at and Home:Owner(at.x, at.z, at.y) == owner then math.huge else nil,
				natural = thing.natural,
				cap = if piece.at and piece.at ~= "top"
					then math.min(
						thing.cap,
						math.max(
							thing.natural,
							Stack.largest(pieces[piece.on].size, piece.at),
							kept[key] or 0
						)
					)
					elseif hills >= Config.HILLS then math.min(thing.cap, 2)
					else thing.cap,
				hand = if not player then nil elseif may then 3 else wished(player, owner, slot),
				owner = user,
				purse = "home",
				may = may,
				x = x,
				z = z,
			}
		end,
	})
	Bag:RegisterRoom("Home", function(player, kind)
		return if kind == "thing" then Config.POCKET[Home:Step(player)] - Config.POCKET[1] else 0
	end)

	ctx.Net:Handle("Pocket", pocket)
	ctx.Net:Handle("Place", once(place))
	ctx.Net:Handle("Move", move)
	ctx.Net:Handle("Away", once(away))
	ctx.Net:Handle("Row", once(row))
	ctx.Net:Handle("Copy", once(copy))
	ctx.Net:Handle("Mood", mood)
	ctx.Net:Handle("Make", make)
	ctx.Net:Handle("Step", step)
	ctx.Net:Handle("Look", look)
	ctx.Net:Handle("Invite", invite)
	ctx.Net:Handle("Visit", visit)
	ctx.Net:Handle("Unwrap", unwrap)
	ctx.Net:Handle("Gate", gate)
	ctx.Net:Handle("Post", post)
	ctx.Net:Handle("Mail", mail)
	ctx.Net:Handle("Out", lead)
	ctx.Net:Handle("Hammer", hammer)
	Home:Morning("visitor", function(player)
		for _, guest in ctx:Section(player).guests do
			if guest.gift then
				local x, z = Home:Spot(player, Config.GATE.x, Config.GATE.z - 8)
				return { x = x, z = z, act = "wave" }
			end
		end
		return nil
	end)
	for n in Pranks.SPOTS do
		Home:Morning("prank" .. n, function(player)
			local list = ctx:Session(player).pranks
			local one = list and list[n]
			if not one then
				return nil
			end
			local x, z = Home:Spot(player, one.x, one.z)
			return { x = x, z = z, act = one.id }
		end)
	end
	Home:Morning("bloom", function(player)
		local spot = blooms[player] and Stack.spot(Home:Pieces(player), blooms[player])
		if not spot then
			return nil
		end
		local x, z = Home:Spot(player, spot.x, spot.z)
		return { x = x, z = z, act = "bloom" }
	end)
	ctx.Net:Handle("Prank", helped)
	ctx.Net:Handle("Kept", takeKept)
	ctx.Net:Handle("Light", light)
	ctx.Net:Handle("Found", found)
	ctx.Net:Handle("Tuck", tuck)
	Home:RegisterLights("left", function(player)
		local row = rowOf(player)
		return if row and row.left then #row.left else 0
	end)
	ctx.Net:Handle("Greet", greet)
	ctx.Net:Handle("Feed", feed)

	ctx.Bus:Subscribe("Friends.Team", function(player)
		if ctx:Session(player) then
			changed(player) -- somebody else stays at home now
		end
	end)
	-- His lid stays shut until she has seen what lies under a Hill (the bible, first evening): else it opens before its minute.
	-- Hills begins later than Home: it is asked for when it is needed.
	Home:RegisterStep("hollow", function(player, to)
		return if to == 2
				and not ctx:Section(player).down
				and ctx:GetSystem("Hills")
			then "First look under a Hill."
			else nil
	end)
	ctx.Bus:Subscribe("Friends.Remembered", function(player, news)
		if news.kind == "hollow" and ctx:Session(player) and not ctx:Section(player).down then
			ctx:Section(player).down = true
			ctx:Dirty(player, "down")
			lights(player)
		end
	end)
	ctx.Handover:Kind("gift", letter)
	ctx.Bus:Subscribe("Hud.Hid", function(news)
		if news.on then
			parts(news.by, news.who)
			guests() -- and whoever stands inside is outside
		end
	end)
	ctx.Bus:Subscribe("Hold.Held", brings)
	ctx.Bus:Subscribe("Hills.Up", function()
		for _, player in ctx:Players() do
			giant(player, true)
		end
	end)
	-- The land of some of her friends has opened: their lights, which were still at home under the wool, come flying.
	ctx.Bus:Subscribe("Friends.Home", function(player, news)
		if ctx:Session(player) then
			lights(player)
			ctx.Net:Fire(player, "Lights", { families = news.families })
		end
	end)
	ctx.Bus:Subscribe("Big.Sized", function(player, news)
		if player and news.size == 3 and news.was < 3 then
			firstHill(player, news.key)
		end
		local user, slot = Rules.of(news.key)
		local owner = user and owners[user]
		local piece = owner and ctx:Section(owner).pieces[slot]
		if piece and piece.size ~= news.size then
			if player and player ~= owner and Home:May(player, owner) then
				note(player, owner, { how = "size", slot = slot, was = piece.size, size = news.size })
			end
			local recipe = piece.recipe
			sprout(owner) -- the hours until now were in the light it had
			if piece.recipe ~= recipe then
				return -- they were full: it has opened, and is as large as a flower
			end
			piece.size = news.size
			tall[owner.UserId] = nil
			ctx:Dirty(owner, "pieces", slot, "size")
			local session = ctx:Session(owner)
			local row = session and session.site and ctx:Global().sites[session.site]
			told(owner, if row then row.rev else 0)
		end
	end)
	ctx:Every(1, function()
		for user, one in table.clone(shining) do
			if ctx:Now() >= one.till then
				flies(user)
			end
		end
		for _, player in ctx:Players() do
			wake(player)
			up(player)
			present(player)
			lights(player) -- also workers and new friends count
		end
	end)
	ctx:Every(1, underway)
	ctx:Every(3, guests)
	ctx:Every(3, regreets)
	ctx:Every(MINUTE, function()
		for _, player in ctx:Players() do
			visitors(player)
			sprout(player)
			remind(player)
			turned(player)
			wishes(player)
			if Land.Hour and (Land:Hour() >= 22 or Land:Hour() < 5) then
				for id in Home:Pals(player) do
					remember(player, "nap", id) -- it sleeps at home for the first time
				end
			end
			giant(player, false, MINUTE)
		end
	end)
end

function Home.PlayerAdded(player, info)
	local save, session = ctx:Section(player), ctx:Session(player)
	owners[player.UserId], wakes[player] =
		player, {
			left = 2,
			away = info.awaySeconds,
			gone = if info.lastSeen > 0 then ctx:Now() - info.lastSeen else 0,
		}
	laid[player] = Calendar.day(if info.lastSeen > 0 then info.lastSeen else ctx:Now())
	if info.lastSeen > 0 and ctx:Now() - info.lastSeen >= Config.GIANT.away then
		calm[player] = ctx:Now() + Config.GIANT.wait
	end
	if not save.down then -- a save that is older than `down`: she has been there when one of hers remembers it
		for _, id in Friends:List(player) do
			local monster = Friends:Get(player, id)
			save.down = save.down
				or monster ~= nil and monster.memories ~= nil and monster.memories.hollow ~= nil
		end
	end
	if mend(save) then
		ctx:Dirty(player, "cases")
	end
	session.site = claim(player)
	if session.site then
		ctx:Global().sites[session.site] = {
			user = player.UserId,
			name = player.DisplayName,
			step = save.step,
			rev = 1,
			mail = #save.mail > 0 or nil,
		}
		ctx:DirtyGlobal("sites", session.site)
	end
	if save.next == 1 then
		for _, row in Config.START do
			put(player, row[1], { x = row[2], z = row[3], turn = row[4] })
		end
	end
	for _, piece in save.pieces do -- what stands here has found its place already
		save.kinds[piece.recipe] = true
	end
	visitors(player)
	-- What was big is big again, the largest first; what the lights do not reach any more stays small.
	local order = {}
	for slot, piece in save.pieces do
		local thing = Things.get(piece.recipe)
		if thing then -- a recipe the game does not know just now stays in the save and is not seen
			table.insert(order, { slot = slot, size = piece.size, natural = thing.natural })
		end
	end
	table.sort(order, function(a, b)
		return if a.size ~= b.size then a.size > b.size else a.slot < b.slot
	end)
	for _, row in order do
		if row.size ~= row.natural then
			-- A light that somebody had lent is gone: as large as her own ones make it.
			local size, key = row.size, Rules.key(player.UserId, row.slot)
			kept[key] = size -- what is tucked in under a small roof comes back as large as it was
			while size ~= row.natural and not Big:SetSize(player, key, size) do
				size = if size > row.natural then size - 1 else row.natural
			end
			save.pieces[row.slot].size, kept[key] = size, nil
			tall[player.UserId] = nil
		end
	end
	if not save.kept and missing(wakes[player].gone) >= #Config.MISSED then
		keeps(player)
	end
	local seeds = {}
	for slot, piece in save.pieces do
		seeds[slot] = piece.recipe == Config.SEED.id or nil
	end
	sprout(player)
	for slot in seeds do
		if save.pieces[slot].recipe ~= Config.SEED.id and (not blooms[player] or slot < blooms[player]) then
			blooms[player] = slot -- of several the same one each time
		end
	end
	wishes(player)
	gifts(player) -- for steps she took before there was such a gift
	ctx:Dirty(player)
	lights(player)
	ctx:DirtySession(player)
	ctx.Services.Spawn(greets, player) -- Roblox takes its time, twenty times: she does not wait for it
	for name in save.tucks do -- who has gone away since takes the blanket along
		if not Home:Pals(player)[name] then
			save.tucks[name] = nil
			ctx:Dirty(player, "tucks")
		end
	end
	blankets(player)
	local mine = shining[player.UserId]
	if mine and Big.Leave then
		Big:Leave(player, 1, "u" .. mine.owner) -- she was away for a moment, her light burns on
	end
end

function Home.PlayerRemoving(player)
	for user, one in table.clone(shining) do
		if one.owner == player.UserId then
			flies(user)
		end
	end
	undo:Forget(player.UserId)
	for pair in table.clone(friendly) do
		if table.find(string.split(pair, "_"), tostring(player.UserId)) then
			friendly[pair] = nil -- they may be friends when she comes back
		end
	end
	for _, other in ctx:Players() do
		local session = other ~= player and ctx:Session(other)
		if session and session.friends and session.friends["u" .. player.UserId] then
			session.friends["u" .. player.UserId] = nil
			ctx:DirtySession(other, "friends")
		end
	end
	for slot in Home:Pieces(player) do
		Big:Forget(Rules.key(player.UserId, slot)) -- the save keeps how large it was
	end
	owners[player.UserId], wakes[player], stood[player], answers[player] = nil, nil, nil, nil
	tall[player.UserId], later[player.UserId], laid[player], ups[player], calm[player] =
		nil, nil, nil, nil, nil
	blooms[player] = nil
	local site = Home:Site(player)
	if site then
		ctx:Global().sites[site.id] = false
		trails[site.id] = nil
		ctx:DirtyGlobal("sites", site.id)
	end
end

return Home

--[[
	Nests, server: eggs, and the land in which they hatch. What the player sees and all numbers: README.md. Pure rules: shared/Rules.

	Save      eggs = { [e<n>] = egg (shape: shared/Rules) }, next, carry = false | egg on her back, tail = false | egg that hops after her,
	          lived = { ["m1 m4"] = { n, n } }: how many first times each of the two had at their last egg
	          jars = { [coat] = n }: weather in a jar, out of rings
	          dew = 0..5: showers that wait for the next egg
	          lost = nil | { [e<n>] = egg }: of a family that is not in the game just now
	Session   stray = false | { x, z, line, till }      an egg with two feet that looks at her and stops when she looks
	          place = false | { x, z, count }           where her nests stand and how many
	Global    backs = { [u<id>] = { user, line, coat, land = false | id, stage = 0..3, sky = false | coat, cap } }       what others see on her
	          back; sky = the weather it wishes for: whoever sits on a hill reads it from above
	Hears     Ring.Over, Tasks.Done, Mount.Dipped: what an egg on her back may have wished for. Dew.Shaken: it is warmer.
	          Asks Mount where she is, Big how large everybody is and Land what the sky does, once a second

	API
	  Nests:Give(player, { line, coat?, way }) -> egg id      from other ways. It always fits. way "lostEgg": it hops after her
	  Nests:Carried(player) -> egg id | nil                    on her back
	  Nests:Eggs(player) -> { [id] = egg }
	  Nests:Jar(player, coat) -> n                             she has won a weather; n = how many of it she has now
	  Nests:Cap(player, egg?) -> boolean                       it wears the knitted cap: its next wish counts twice, and the little one keeps
	                                                           it on. nil: the egg on her back. false: there is one on it, no wish is left, or it is far away
	  Nests:Stray(player, line?) -> boolean                    a lost egg stands near her now (Hollows, the way itself)

	Cheats: laying from afar or into a full nest, somebody else's friends, an egg without anything new, opening too early or in a land one has only heard of,
	a stuff or a jar one does not have, warming while asleep, wishes that nobody made. Each has a spec. Warmth is counted here, by the server's clock.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Toys = require(ReplicatedStorage.Content.Toys)
local Ways = require(ReplicatedStorage.Content.Ways)
local Config = require(ReplicatedStorage.Systems.Nests.Config)
local Rules = require(ReplicatedStorage.Systems.Nests.Rules)

type Any = any

local Nests = {
	Name = "Nests",
	Dependencies = { "Big", "Friends", "Home", "Land", "Mount", "Bag" },
	OptionalDependencies = { "Wild", "Ring", "Tasks", "Story", "Dew", "Clouds" },
	Profile = {
		Version = 2,
		Default = function()
			return { eggs = {}, next = 1, carry = false, tail = false, lived = {}, jars = {}, dew = 0 }
		end,
		-- 2: no nest rests, eggs make wishes and wear the weather
		Migrate = function(save)
			save.laid, save.lived, save.jars = nil, {}, {}
			for _, egg in save.eggs do
				egg.wish = if type(egg.wish) == "number" then { kind = "sit", size = egg.wish } else false
				egg.granted, egg.seen, egg.sky, egg.dyed, egg.under = 0, {}, {}, false, false
				egg.ask = egg.ask or 0
			end
			return save
		end,
	},
}

local ctx: Any
local Big: Any, Friends: Any, Home: Any, Land: Any, Mount: Any, Bag: Any
local rest: { [Any]: Any } = {} -- [player] = { x, z, since }: where she last moved from
local sitting: { [Any]: number } = {} -- [player] = since when she has the right size for the egg behind her
local spots: { [string]: { Any } } = {} -- [land kind] = the places that belong to a wish
local quiet: { [Any]: number } = {} -- [player] = until when the egg behind her asks for nothing: she has just come in
local alone: { [Any]: number } = {} -- [player] = since when the wish of her egg can come from nobody here
local stood: { [Any]: Any } = {} -- [player] = where her nests were at the last look
local heard: { [Any]: { [number]: number } } = {} -- [player] = { [size] = when a body of it was last beside her }

-- ─── Small things ────────────────────────────────────────────────────────────────────

local count = Rules.count

-- In a dream, beyond the last land, or over one that is still folded, there is no land that an egg could hear.
local function landOf(at: Any): string?
	if not at or math.max(math.abs(at.x), math.abs(at.z)) > Lands.HALF then
		return nil
	end
	local land = Lands.at(at.x, at.z)
	return if Lands.open(land) then land else nil
end

local function nestOf(player: Any): (number?, number?)
	return Home:Spot(player, Config.PLACE.x, Config.PLACE.z) -- on its hill, on his back, or in another land
end

local function atNest(player: Any): boolean
	local x, z = nestOf(player)
	return x ~= nil and Mount:Near(player, x, z, Config.NEAR)
end

local function mine(player: Any, id: string): Any
	local egg = ctx:Section(player).eggs[id]
	if not egg then
		ctx:Fail("There is no such egg.")
	end
	return egg
end

local function places(land: string, wish: string): { Any }
	local key = land .. " " .. wish
	if not spots[key] then
		local list = {}
		for _, kind in Config.WISH.spots[wish] or {} do
			for _, spot in Land:Spots(land, kind) or {} do
				table.insert(list, { x = spot.x, z = spot.z, kind = kind })
			end
		end
		spots[key] = list
	end
	return spots[key]
end

-- Her nests, for her own screen: a home moves, and grows.
local function stand(player: Any)
	local session = ctx:Session(player)
	local x, z = nestOf(player)
	local count = if x then Rules.nests(Home:Step(player)) else 0
	local was = session.place
	-- While he walks with it nothing is laid and nothing opened: the nests are tucked in, and stand again where he lies down.
	local still = stood[player]
	stood[player] = x and { x = x, z = z }
	if x and still and (still.x - x) ^ 2 + (still.z - z) ^ 2 > 1 then
		x, z = nil, nil
	end
	if (was and was.x) ~= x or (was and (was.z ~= z or was.count ~= count)) then
		session.place = if x then { x = x, z = z, count = count } else false
		ctx:DirtySession(player)
	end
end

-- What everybody sees on her back.
local function show(player: Any)
	local save = ctx:Section(player)
	local egg = save.carry and save.eggs[save.carry]
	local backs, key = ctx:Global().backs, "u" .. player.UserId
	local now = nil
	if egg then
		local land, share = Rules.leading(egg)
		now = {
			user = player.UserId,
			line = egg.line,
			coat = egg.coat,
			land = land or false,
			stage = Rules.stage(share),
			sky = egg.wish and egg.wish.coat or false,
			cap = egg.cap ~= nil and egg.cap ~= false,
		}
	end
	local was = backs[key]
	if
		(was == nil) ~= (now == nil)
		or now
			and (was.line ~= now.line or was.coat ~= now.coat or was.land ~= now.land or was.stage ~= now.stage or was.sky ~= now.sky or was.cap ~= now.cap)
	then
		backs[key] = now
		ctx:DirtyGlobal("backs", key)
	end
end

-- ─── Eggs ────────────────────────────────────────────────────────────────────────────

local function add(player: Any, new: Any): string
	assert(Lines.ById[new.line], "no such line: " .. tostring(new.line))
	assert(not new.coat or Coats.ById[new.coat], "no such coat: " .. tostring(new.coat))
	local save = ctx:Section(player)
	local id = "e" .. save.next
	save.next += 1
	save.eggs[id] = {
		line = new.line,
		coat = new.coat or false,
		way = new.way,
		at = ctx:Now(),
		seed = ctx.Rng:Int(1, 1e9),
		warm = {},
		likes = {},
		bed = false,
		till = 0,
		of = new.of,
		ask = ctx:Now() + Config.WISH.first,
		wish = false,
		granted = 0,
		seen = {},
		sky = {},
		dyed = false,
		under = false,
	}
	if new.way == "lostEgg" then
		local egg = save.eggs[id]
		egg.sits, egg.ask = 0, ctx:Now() + Config.LOST.first
		if not save.tail then
			save.tail = id
		end
	end
	ctx:Dirty(player)
	ctx:RequestSave(player)
	ctx.Bus:Publish("Laid", player, { egg = id, line = new.line, way = new.way })
	return id
end

function Nests:Give(player: Any, new: Any): string?
	return if ctx:IsReady(player) then add(player, new) else nil
end

function Nests:Carried(player: Any): string?
	return ctx:Section(player).carry or nil
end

function Nests:Jar(player: Any, coat: string): number
	assert(Coats.ById[coat], "no such coat: " .. tostring(coat))
	local jars = ctx:Section(player).jars
	jars[coat] = (jars[coat] or 0) + 1
	ctx:Dirty(player, "jars")
	ctx:RequestSave(player)
	return jars[coat]
end

function Nests:Cap(player: Any, id: string?): boolean
	local save = ctx:Section(player)
	local which = id or save.carry
	local egg = which and save.eggs[which]
	if not egg or not Rules.capped(egg) then
		return false
	elseif save.carry ~= which and save.tail ~= which and not atNest(player) then
		return false
	end
	egg.cap = "new"
	ctx:Dirty(player, "eggs", which)
	ctx:RequestSave(player)
	show(player)
	return true
end

function Nests:Eggs(player: Any): { [string]: Any }
	return ctx:Section(player).eggs
end

local function lay(player: Any, args: Any): Any
	local save = ctx:Section(player)
	local a, b = Friends:Get(player, args.a), Friends:Get(player, args.b)
	if not a or not b or args.a == args.b then
		ctx:Fail("You need two friends for that.")
	elseif not atNest(player) then
		ctx:Fail("Only at your own nest.")
	elseif Big:Pool(player) < Config.LIGHTS then
		ctx:Fail("Make friends with your first Hill, then they will nest.")
	elseif Rules.shared(a, b) < Config.SHARED then
		ctx:Fail("They need more memories together.")
	elseif Rules.lying(save) >= Rules.nests(Home:Step(player)) then
		ctx:Fail("Your nests are full.")
	end
	local pair = Rules.pair(args.a, args.b)
	local one, two = a, b
	if args.b < args.a then
		one, two = b, a
	end
	if not Rules.news(one, two, save.lived[pair]) then
		ctx:Fail("They want to see something new together first.")
	end
	-- the first egg of a friend is a first time as well: it does not count as news for the second one
	local child = Rules.child(a, b)
	local id = add(player, { line = child.line, coat = child.coat, way = "nest", of = { args.a, args.b } })
	Friends:Remember(player, "egg", args.a)
	Friends:Remember(player, "egg", args.b)
	save.lived[pair] = { count(one.memories), count(two.memories) }
	for other in save.lived do -- who has moved away is forgotten
		local x, z = string.match(other, "^(%S+) (%S+)$")
		if not Friends:Get(player, x) or not Friends:Get(player, z) then
			save.lived[other] = nil
		end
	end
	ctx:Dirty(player, "lived")
	return { egg = id }
end

local function carry(player: Any, args: Any): Any
	local save = ctx:Section(player)
	if args.egg == "none" then
		save.carry = false -- it hops home by itself, wherever she is
	else
		local egg = mine(player, args.egg)
		if egg.sits then
			ctx:Fail("This one walks by itself.")
		elseif save.carry == args.egg then
			return { egg = args.egg }
		elseif not atNest(player) then
			ctx:Fail("Only at your own nest.")
		end
		if egg.bed then
			-- Out of its bed again: what it lay in goes back into the bag, all of it, or it stays in bed.
			local got = Bag:Add(player, "stuff", egg.bed, Config.BED.stuff, "bed")
			if got < Config.BED.stuff then
				if got > 0 then
					Bag:Take(player, "stuff", egg.bed, got, "bed")
				end
				ctx:Fail("Your bag is full.")
			end
			egg.bed, egg.till = false, 0
			ctx:Dirty(player, "eggs", args.egg)
		end
		save.carry = args.egg
	end
	ctx:Dirty(player, "carry")
	show(player)
	return { egg = save.carry or "none" }
end

-- All bodies whose fur might reach a place: riders, and those that friends have set down.
local function bodies(x: number, z: number, own: Any?, owner: Any?): { Any }
	local list, near = {}, Mount:Within(x, z, Config.REACH[4])
	if owner and not table.find(near, owner) then
		table.insert(near, owner) -- what she has set down at home sleeps there while she is away
	end
	for _, other in near do
		local at, lead = Mount:Where(other), Mount:Lead(other)
		if at and lead then
			local away = if other == own then 0 else math.sqrt((at.x - x) ^ 2 + (at.z - z) ^ 2)
			table.insert(list, { size = Big:Size(lead), away = away })
		end
		for _, out in if Friends.Out then Friends:Out(other) else {} do
			table.insert(list, { size = out.size, away = math.sqrt((out.x - x) ^ 2 + (out.z - z) ^ 2) })
		end
	end
	return list
end

-- Who lies warmest tonight? What the last look has seen counts for the night, also when she has gone.
local function sleep(player: Any, now: number)
	local eggs = ctx:Section(player).eggs
	local x, z = nestOf(player)
	if x and z then
		for index, id in Rules.cots(eggs) do
			local cot = Config.COTS[index]
			if cot then
				eggs[id].lap = Rules.lap(bodies(x + cot[1], z + cot[2], nil, player))
			end
		end
	end
	for _, id in Rules.nights(eggs, now) do
		ctx:Dirty(player, "eggs", id)
	end
end

local function bed(player: Any, args: Any): Any
	local save = ctx:Section(player)
	local egg = mine(player, args.egg)
	if egg.sits then
		ctx:Fail("This one walks by itself.")
	elseif egg.bed then
		ctx:Fail("It is in bed already.")
	elseif not atNest(player) then
		ctx:Fail("Only at your own nest.")
	end
	local beds = 0
	for _, other in save.eggs do
		beds += if other.bed then 1 else 0
	end
	if beds >= Rules.nests(Home:Step(player)) then
		ctx:Fail("Every nest has an egg in it.")
	elseif not Bag:Take(player, "stuff", args.stuff, Config.BED.stuff, "bed") then
		ctx:Fail("You need more of that.")
	end
	egg.bed, egg.till, egg.lap = args.stuff, math.huge, 0
	if save.carry == args.egg then
		save.carry = false
		ctx:Dirty(player, "carry")
	end
	sleep(player, ctx:Now())
	ctx:Dirty(player, "eggs", args.egg)
	ctx:RequestSave(player)
	show(player)
	return { till = egg.till }
end

-- A weather or a way that is no more in the game stays written down, but does not count: the egg opens as any other one, once. When it
-- comes back before that, so does the coat.
local function known(egg: Any)
	for name, list in { coat = Coats.ById, way = Ways.ById } :: { [string]: any } do
		local gone = "gone" .. name
		if egg[gone] and list[egg[gone]] then
			egg[name], egg[gone] = egg[gone], nil
		elseif egg[name] and not list[egg[name]] then
			egg[name], egg[gone] = if name == "way" then "nest" else false, egg[name]
		end
	end
end

local function open(player: Any, args: Any): Any
	local save = ctx:Section(player)
	local egg = mine(player, args.egg)
	local at = Mount:Where(player)
	local land = landOf(at)
	if egg.bed then
		if not atNest(player) then
			ctx:Fail("Only at your own nest.")
		end
	elseif save.carry ~= args.egg and save.tail ~= args.egg then
		ctx:Fail("It is at home.")
	end
	local stuff = Rules.ready(egg, land, ctx:Now())
	if not stuff then
		ctx:Fail("It is not ready yet.")
	end
	known(egg)
	local hat = if egg.cap and Toys.HatById[Config.HAT] then Config.HAT else nil
	-- What it has seen out of its hole it remembers; the rest it grows up by, with you
	local id = Friends:Join(player, {
		line = egg.line,
		stuff = stuff,
		coat = egg.coat,
		hat = hat,
		way = egg.way,
		start = math.min(Config.WISH.most, egg.granted),
	})
	if not id then
		ctx:Fail("Not just now.")
	end
	save.eggs[args.egg] = nil
	if save.carry == args.egg then
		save.carry = false
	end
	if egg.way == "lostEgg" then
		local Wild = ctx:GetSystem("Wild")
		if Wild then
			Wild:Rest(player, "lostEgg")
		end
	end
	if save.tail == args.egg then
		save.tail = false
		for other, row in save.eggs do -- another one has been waiting at home
			if row.sits then
				save.tail = other
				break
			end
		end
	end
	Friends:Remember(player, "egg")
	local Story = ctx:GetSystem("Story")
	if Story and Story.Sew and land and egg.under == land and not egg.bed then
		Story:Sew(player, land, "native") -- hatched here, in the weather of this land
	end
	ctx:Dirty(player)
	ctx:RequestSave(player)
	show(player)
	local cap = egg.cap ~= nil and egg.cap ~= false
	local born = { id = id, line = egg.line, stuff = stuff, coat = egg.coat, cap = cap }
	ctx.Bus:Publish(
		"Hatched",
		player,
		{ id = id, line = egg.line, stuff = stuff, coat = egg.coat, way = egg.way }
	)
	if at then
		for _, other in Mount:Within(at.x, at.z, 300) do
			ctx.Net:Fire(other, "Born", {
				user = player.UserId,
				id = id,
				line = egg.line,
				stuff = stuff,
				coat = egg.coat,
				cap = cap,
				x = at.x,
				z = at.z,
			})
		end
	end
	return born
end

-- ─── The egg that hops ───────────────────────────────────────────────────────────────

function Nests:Stray(player: Any, line: string?): boolean
	local at = Mount:Where(player)
	if not landOf(at) or ctx:Section(player).tail or ctx:Session(player).stray then
		return false
	end
	-- behind her, where one does not look: r = the way she faces, 0 is north
	local angle = (at.r or 0) + math.pi + (ctx.Rng:Next() - 0.5)
	ctx:Session(player).stray = {
		x = at.x - math.sin(angle) * 30,
		z = at.z - math.cos(angle) * 30,
		line = line or ctx.Rng:Pick(Config.LOST.lines),
		till = ctx:Now() + 180,
	}
	ctx:DirtySession(player)
	return true
end

-- Way 5 (content/Ways): now and then one stands behind whoever has friends enough, or has played long enough.
local function wander(now: number)
	local Wild, lost = ctx:GetSystem("Wild"), Config.LOST
	for _, player in ctx:Players() do
		local session = ctx:Session(player)
		if
			(session.shy or 0) <= now
			and not Mount:Busy(player)
			and (#Friends:List(player) >= lost.friends or Wild:Played(player) >= lost.played)
			and Wild:Ready(player, "lostEgg")
			and ctx.Rng:Int(1, lost.seldom) == 1
		then
			local land = landOf(Mount:Where(player))
			local wish = land and Friends:Wish(player, lost.lines, land)
			if Nests:Stray(player, wish and wish.line) then
				session.shy = now + lost.shy
			end
		end
	end
end

local function adopt(player: Any): Any
	local session = ctx:Session(player)
	local stray = session.stray
	if not stray or not Mount:Near(player, stray.x, stray.z, 24) then
		ctx:Fail("Nobody is there.")
	end
	session.stray = false
	ctx:DirtySession(player)
	return { egg = add(player, { line = stray.line, way = "lostEgg" }) }
end

-- The sizes she could take now, without the one she has: that would be no wish.
local function wishes(player: Any, key: string): { number }
	local list, now = {}, Big:Size(key)
	for size = 0, 3 do
		if size ~= now and Big:May(player, key, size) then
			table.insert(list, size)
		end
	end
	return list
end

local function follow(player: Any, id: string, egg: Any)
	local lead = Mount:Lead(player)
	if not lead or Mount:Busy(player) or egg.sits >= Config.LOST.sits then
		sitting[player] = nil
		return
	end
	local now = ctx:Exact()
	if egg.wish == false then
		if now >= egg.ask and now >= (quiet[player] or 0) then
			local list = wishes(player, lead)
			if #list > 0 then
				egg.wish = { kind = "sit", size = ctx.Rng:Pick(list) }
				egg.ask = math.floor(now) + Config.LOST.wait
				ctx:Dirty(player, "eggs", id)
			end
		end
		return
	end
	-- She herself, a friend she has set down, or somebody else who stands with her: whoever sits, it is warm.
	local at, sat = Mount:Where(player), false
	for _, body in at and bodies(at.x, at.z, player) or {} do
		sat = sat or body.size == egg.wish.size and body.away <= Config.LOST.beside + 12 * body.size
	end
	if sat then
		sitting[player] = sitting[player] or now
		if now - sitting[player] >= Config.LOST.hold then
			sitting[player] = nil
			egg.sits += 1
			egg.wish, egg.ask = false, math.floor(now) + Config.LOST.every
			ctx:Dirty(player, "eggs", id)
			ctx:RequestSave(player)
			ctx.Net:Fire(player, "Sat", { egg = id, sits = egg.sits, well = true })
		end
		return
	end
	sitting[player] = nil
	if now >= egg.ask then
		egg.wish, egg.ask = false, math.floor(now) + Config.LOST.again
		ctx:Dirty(player, "eggs", id)
		ctx.Net:Fire(player, "Sat", { egg = id, sits = egg.sits, well = false })
	end
end

-- ─── Warmth ──────────────────────────────────────────────────────────────────────────

-- Has she done anything lately? Nobody warms an egg by leaving the game open.
local function awake(player: Any, at: Any, now: number): boolean
	local last = rest[player]
	if not last or math.abs(at.x - last.x) + math.abs(at.z - last.z) > Config.STILL.studs then
		rest[player] = { x = at.x, z = at.z, since = now }
		return true
	end
	return now - last.since < Config.STILL.seconds
end

-- ─── Wishes ──────────────────────────────────────────────────────────────────────────

-- Another egg on somebody's back close by.
local function company(player: Any, at: Any, reach: number): boolean
	for _, other in Mount:Within(at.x, at.z, reach) do
		if other ~= player and ctx:Section(other).carry then
			return true
		end
	end
	return false
end

-- Where it leans to; nil: this wish has no place in this land.
local function aim(egg: Any, kind: string, land: string, at: Any): Any
	local list = places(land, kind)
	local spot = if kind == "place" then Rules.like(egg, land, list) else Rules.nearest(list, at.x, at.z)
	return spot and { x = spot.x, z = spot.z } or false
end

-- Somebody in this land who can be a hill: only hills reach the clouds.
local function giant(land: string): boolean
	for _, other in ctx:Players() do
		local lead = Mount:Lead(other)
		if
			lead
			and landOf(Mount:Where(other)) == land
			and (Big:Size(lead) == 3 or Big:May(other, lead, 3))
		then
			return true
		end
	end
	return false
end

-- What can be done here and now: it never asks for something that is not there.
local function may(player: Any, land: string, at: Any): { [string]: boolean }
	local lead = Mount:Lead(player)
	local sizes = 0
	for size = 0, 3 do
		sizes += if lead and Big:May(player, lead, size) then 1 else 0
	end
	return {
		place = #places(land, "place") > 0,
		wet = #places(land, "wet") > 0,
		hole = #places(land, "hole") > 0 and ctx:GetSystem("Tasks") ~= nil,
		head = #places(land, "head") > 0 or (lead ~= nil and Big:May(player, lead, 3)),
		song = sizes >= 3,
		ring = ctx:GetSystem("Ring") ~= nil,
		egg = company(player, at, 300),
		sky = ctx:GetSystem("Clouds") ~= nil and giant(land),
	}
end

local function think(player: Any, id: string, egg: Any, land: string, at: Any)
	local kind = Rules.wish(egg, may(player, land, at))
	egg.wish = if kind then { kind = kind, land = land, at = aim(egg, kind, land, at) } else false
	if kind == "sky" then
		egg.wish.coat = Rules.weather(egg)
	end
	heard[player] = nil
	ctx:Dirty(player, "eggs", id)
	show(player)
end

local function granted(player: Any, id: string, egg: Any)
	local wish, at = egg.wish, Mount:Where(player)
	Rules.grant(egg)
	egg.seen[wish.kind] = (egg.seen[wish.kind] or 0) + 1
	if wish.kind == "place" then
		egg.likes[wish.land] = (egg.likes[wish.land] or 0) + 1
	end
	egg.wish = false
	local lead = Friends:Lead(player)
	if lead then
		Friends:Remember(player, "egg", lead)
	end
	ctx:Dirty(player, "eggs", id)
	show(player)
	local place = wish.at or at or { x = 0, z = 0 }
	ctx.Net:Fire(
		player,
		"Liked",
		{ egg = id, kind = wish.kind, granted = egg.granted, x = place.x, z = place.z }
	)
end

-- Something has happened to her. Did the egg on her back wish for it?
local function happened(player: Any, kind: string)
	local save = ctx:Section(player)
	local egg = save and save.carry and save.eggs[save.carry]
	if egg and egg.wish and egg.wish.kind == kind then
		granted(player, save.carry, egg)
	end
end

local function stroke(player: Any): Any
	local save = ctx:Section(player)
	local egg = save.carry and save.eggs[save.carry]
	local at = Mount:Where(player)
	local land = landOf(at)
	if not egg then
		ctx:Fail("There is no such egg.")
	elseif
		land
		and not egg.wish
		and egg.granted < Config.WISH.most
		and (egg.warm[land] or 0) < Rules.need(egg)
	then
		think(player, save.carry, egg, land, at)
	end
	return { wish = egg.wish }
end

-- Three sizes that sing: her own voice changed twice, or friends who stand around her.
local function sing(player: Any, at: Any, now: number): boolean
	local ears = heard[player] or {}
	heard[player] = ears
	for _, body in bodies(at.x, at.z, player) do
		if body.away <= Config.WISH.other + 20 * body.size then
			ears[body.size] = now
		end
	end
	local n = 0
	for _, when in ears do
		n += if now - when <= Config.WISH.song then 1 else 0
	end
	return n >= 3
end

local function wishing(player: Any, id: string, egg: Any, land: string, at: Any, now: number)
	local wish = egg.wish
	if not wish then
		if egg.ask > 0 and now >= egg.ask then
			egg.ask = 0 -- the first one comes by itself, the others when it is stroked
			think(player, id, egg, land, at)
		end
		return
	elseif wish.land ~= land then
		-- we have ridden on: the same wish in this land, or another one
		if #places(land, wish.kind) > 0 then
			egg.wish = { kind = wish.kind, land = land, at = aim(egg, wish.kind, land, at) }
			ctx:Dirty(player, "eggs", id)
		elseif Config.WISH.spots[wish.kind] and wish.kind ~= "head" then
			think(player, id, egg, land, at)
		else
			wish.land, wish.at = land, false
			ctx:Dirty(player, "eggs", id)
		end
		return
	end
	-- It wished for somebody, and they have gone: after a while it wishes for something else.
	if Config.WISH.gone[wish.kind] and not may(player, land, at)[wish.kind] then
		alone[player] = alone[player] or now
		if now - alone[player] >= Config.WISH.alone then
			alone[player] = nil
			think(player, id, egg, land, at)
			return
		end
	else
		alone[player] = nil
	end
	local here = wish.at and Mount:Near(player, wish.at.x, wish.at.z, Config.WISH.reach)
	local lead = Mount:Lead(player)
	if
		(wish.kind == "place" and here)
		or (wish.kind == "head" and (here or (lead and Big:Size(lead) == 3)))
		or (wish.kind == "egg" and company(player, at, Config.WISH.other))
		or (wish.kind == "song" and sing(player, at, now))
		or (wish.kind == "sky" and Land:Weather(land) == wish.coat)
	then
		granted(player, id, egg)
	end
end

local function warm(player: Any, now: number)
	local save = ctx:Section(player)
	local id = save.carry
	local egg = id and save.eggs[id]
	local at = Mount:Where(player)
	local land = landOf(at)
	if not egg or not land or not awake(player, at, now) then
		return
	end
	local before, need = egg.warm[land] or 0, Rules.need(egg)
	if before < need then
		Rules.warm(egg, land, Config.TICK, Rules.heat(bodies(at.x, at.z, player)))
		if (save.dew or 0) > 0 then -- one shower a second, so that she sees each of them
			save.dew -= 1
			Rules.warm(egg, land, Config.DEW.seconds, 1)
			ctx:Dirty(player, "dew")
			ctx.Net:Fire(player, "Dewed", { egg = id, left = save.dew })
		end
	end
	local sky = Land:Weather(land)
	local dyed = Coats.ById[sky] ~= nil and Rules.sky(egg, sky, Config.TICK, land)
	if dyed then
		ctx.Net:Fire(player, "Dyed", { egg = id, coat = egg.coat })
		ctx:RequestSave(player)
	end
	wishing(player, id, egg, land, at, now)
	local after = egg.warm[land]
	if dyed or after // Config.TELL ~= before // Config.TELL or (after >= need) ~= (before >= need) then
		ctx:Dirty(player, "eggs", id)
		show(player)
	end
end

-- A jar over the egg: the last word, whatever it wore before.
local function pour(player: Any, args: Any): Any
	local save = ctx:Section(player)
	local egg = mine(player, args.egg)
	if save.carry ~= args.egg and save.tail ~= args.egg and not atNest(player) then
		ctx:Fail("Only at your own nest.")
	elseif (save.jars[args.coat] or 0) < 1 then
		ctx:Fail("You have no such jar.")
	elseif egg.coat == args.coat then
		ctx:Fail("It wears that already.")
	end
	local left = save.jars[args.coat] - 1
	save.jars[args.coat] = if left > 0 then left else nil
	egg.coat, egg.dyed, egg.under, egg.sky = args.coat, "jar", false, {}
	ctx:Dirty(player, "jars")
	ctx:Dirty(player, "eggs", args.egg)
	ctx:RequestSave(player)
	show(player)
	return { left = left }
end

-- ─── The kernel ──────────────────────────────────────────────────────────────────────

function Nests.Init(context)
	ctx = context
	Big, Friends = ctx:GetSystem("Big"), ctx:GetSystem("Friends")
	Home, Land = ctx:GetSystem("Home"), ctx:GetSystem("Land")
	Mount, Bag = ctx:GetSystem("Mount"), ctx:GetSystem("Bag")
	ctx:Global().backs = {}
	ctx.Net:Handle("Lay", lay)
	ctx.Net:Handle("Carry", carry)
	ctx.Net:Handle("Bed", bed)
	ctx.Net:Handle("Open", open)
	ctx.Net:Handle("Adopt", adopt)
	ctx.Net:Handle("Stroke", stroke)
	ctx.Net:Handle("Pour", pour)
	ctx.Bus:Subscribe("Mount.Dipped", function(player)
		happened(player, "wet")
	end)
	-- Her first step of her own (D168): from now on the egg behind her may ask for something.
	ctx.Bus:Subscribe("Home.Up", function(player)
		quiet[player] = nil
	end)
	-- She wakes at home, and one of them is ready.
	if Home.Morning then
		Home:Morning("nests", function(player)
			local x, z = nestOf(player)
			local eggs, now = ctx:Section(player).eggs, ctx:Exact()
			for index, id in Rules.cots(eggs) do
				local cot = Config.COTS[index]
				if x and z and cot and Rules.ready(eggs[id], nil, now) then
					return { x = x + cot[1], z = z + cot[2], act = "rock" }
				end
			end
			return nil
		end)
	end
	ctx:Every(Config.TICK, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			warm(player, now)
			local save, session = ctx:Section(player), ctx:Session(player)
			if save.tail and save.eggs[save.tail] then
				follow(player, save.tail, save.eggs[save.tail])
			end
			if session.stray and session.stray.till <= now then
				session.stray = false
				ctx:DirtySession(player)
			end
		end
	end)
	ctx:Every(Config.TELL, function()
		local now = ctx:Exact()
		for _, player in ctx:Players() do
			sleep(player, now)
			stand(player)
		end
	end)
end

-- Those begin after us: asked in Init they are not there yet (core/tests/TooEarly.spec).
function Nests.Start()
	if ctx:GetSystem("Dew") then
		ctx.Bus:Subscribe("Dew.Shaken", function(player)
			local save = ctx:Section(player)
			if save then
				save.dew = math.min(Config.DEW.most, (save.dew or 0) + 1)
				ctx:Dirty(player, "dew")
			end
		end)
	end
	if ctx:GetSystem("Ring") then
		ctx.Bus:Subscribe("Ring.Over", function(player, over)
			if over.won then
				happened(player, "ring")
			end
		end)
	end
	if ctx:GetSystem("Tasks") then
		ctx.Bus:Subscribe("Tasks.Done", function(player, done)
			if done.kind == "hole" then
				happened(player, "hole")
			end
		end)
	end
	local Wild = ctx:GetSystem("Wild")
	if Wild then
		Wild:RegisterWay("lostEgg", wander)
	end
end

-- An egg of a family that is no more in the game is laid aside, not thrown away: it would stop the warmth of everybody. When the
-- family comes back, so does the egg.
local function sort(player: Any)
	local save = ctx:Section(player)
	local lost = save.lost or {}
	for id, egg in table.clone(save.eggs) do
		if not Lines.ById[egg.line] then
			lost[id], save.eggs[id] = egg, nil
		end
	end
	for id, egg in table.clone(lost) do
		if Lines.ById[egg.line] then
			save.eggs[id], lost[id] = egg, nil
		end
	end
	for _, egg in save.eggs do
		known(egg)
	end
	save.lost = if next(lost) then lost else nil
	for _, where in { "carry", "tail" } do
		if save[where] and not save.eggs[save[where]] then
			save[where] = false
		end
	end
	if not save.tail then
		for id, egg in save.eggs do
			if egg.sits then
				save.tail = id -- it was away with its family, and walks behind her again
				break
			end
		end
	end
	ctx:Dirty(player)
end

-- What the egg behind her wished for when she left is forgotten: nobody was there, so nobody has let it down. No word about it, it has
-- been sat on as often as before, and it asks anew once she is up (Home.Up; without that after as many seconds).
local function forget(player: Any)
	local save = ctx:Section(player)
	local egg = save.tail and save.eggs[save.tail]
	quiet[player] = ctx:Exact() + Config.LOST.first
	if egg and egg.wish then
		egg.wish, egg.ask = false, math.floor(ctx:Exact())
		ctx:Dirty(player, "eggs", save.tail)
	end
end

function Nests.PlayerAdded(player)
	sort(player)
	forget(player)
	ctx:Session(player).stray, ctx:Session(player).place = false, false
	stand(player)
	ctx:DirtySession(player)
	show(player)
end

function Nests.PlayerRemoving(player)
	quiet[player] = nil
	rest[player], sitting[player], heard[player], alone[player], stood[player] = nil, nil, nil, nil, nil
	local backs, key = ctx:Global().backs, "u" .. player.UserId
	if backs[key] then
		backs[key] = nil
		ctx:DirtyGlobal("backs", key)
	end
end

return Nests

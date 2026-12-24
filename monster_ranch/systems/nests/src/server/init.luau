--[[
	Nests, server: eggs, and the land in which they hatch. What the player sees and all numbers: README.md. Pure rules: shared/Rules.

	Save      eggs = { [e<n>] = egg (shape: shared/Rules) }, next, carry = false | egg on her back, tail = false | egg that hops after her,
	          laid = { unix } one for each nest
	Session   stray = false | { x, z, line, till }      an egg with two feet that looks at her and stops when she looks
	Global    backs = { [u<id>] = { user, line, coat, land = false | id, stage = 0..3 } }       what others see on her back
	Hears     nothing. Asks Mount where she is and Big how large everybody is, once a second

	API
	  Nests:Give(player, { line, coat?, way }) -> egg id      from other ways. It always fits. way "lostEgg": it hops after her
	  Nests:Carried(player) -> egg id | nil                    on her back
	  Nests:Eggs(player) -> { [id] = egg }
	  Nests:Stray(player, line?) -> boolean                    a lost egg stands near her now (Hollows, the way itself)

	Cheats: laying from afar, somebody else's friends, twice in one nest, opening too early or in a land one has only heard of,
	a stuff that is not in the bag, warming while asleep. Each has a spec. Warmth is counted here, by the server's clock.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Nests.Config)
local Rules = require(ReplicatedStorage.Systems.Nests.Rules)

type Any = any

local Nests = {
	Name = "Nests",
	Dependencies = { "Big", "Friends", "Home", "Land", "Mount", "Bag" },
	OptionalDependencies = { "Wild" },
	Profile = {
		Version = 1,
		Default = function()
			return { eggs = {}, next = 1, carry = false, tail = false, laid = {} }
		end,
	},
}

local ctx: Any
local Big: Any, Friends: Any, Home: Any, Land: Any, Mount: Any, Bag: Any
local rest: { [Any]: Any } = {} -- [player] = { x, z, since }: where she last moved from
local sitting: { [Any]: number } = {} -- [player] = since when she has the right size for the egg behind her
local spots: { [string]: { Any } } = {} -- [land] = the places an egg may like

-- ─── Small things ────────────────────────────────────────────────────────────────────

local function count(list: { [string]: Any }): number
	local n = 0
	for _ in list do
		n += 1
	end
	return n
end

-- In a dream, or beyond the last land, there is no land that an egg could hear.
local function landOf(at: Any): string?
	if not at or math.max(math.abs(at.x), math.abs(at.z)) > Lands.HALF then
		return nil
	end
	return Lands.at(at.x, at.z)
end

local function nestOf(player: Any): (number?, number?)
	local site = Home:Site(player)
	if not site then
		return nil, nil
	end
	return site.x + Config.PLACE.x, site.z + Config.PLACE.z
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

local function places(land: string): { Any }
	if not spots[land] then
		local list = {}
		for _, kind in Config.LIKES.kinds do
			for _, spot in Land:Spots(land, kind) or {} do
				table.insert(list, { x = spot.x, z = spot.z, kind = kind })
			end
		end
		spots[land] = list
	end
	return spots[land]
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
		}
	end
	local was = backs[key]
	if
		(was == nil) ~= (now == nil)
		or now
			and (was.line ~= now.line or was.coat ~= now.coat or was.land ~= now.land or was.stage ~= now.stage)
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
	}
	if new.way == "lostEgg" then
		local egg = save.eggs[id]
		egg.sits, egg.wish, egg.ask = 0, false, ctx:Now() + Config.LOST.first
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

function Nests:Eggs(player: Any): { [string]: Any }
	return ctx:Section(player).eggs
end

local function lay(player: Any, args: Any): Any
	local save = ctx:Section(player)
	local a, b = Friends:Get(player, args.a), Friends:Get(player, args.b)
	if not a or not b or args.a == args.b then
		ctx:Fail("It takes two friends.")
	elseif not atNest(player) then
		ctx:Fail("Only at your own nest.")
	elseif Big:Pool(player) < Config.LIGHTS then
		ctx:Fail("Make friends with your first Hill, then they will nest.")
	elseif Rules.shared(a, b) < Config.SHARED then
		ctx:Fail("They need more memories together.")
	elseif count(save.eggs) >= Config.MOST then
		ctx:Fail("Your nests are full.")
	end
	local free = Rules.free(save.laid, Home:Step(player), ctx:Now())
	if not free then
		ctx:Fail("The nest is still resting.")
	end
	-- a nest that was built later than the others: no holes in the list
	for index = #save.laid + 1, free do
		save.laid[index] = 0
	end
	save.laid[free] = ctx:Now()
	local child = Rules.child(a, b)
	local id = add(player, { line = child.line, coat = child.coat, way = "nest", of = { args.a, args.b } })
	Friends:Remember(player, "egg", args.a)
	Friends:Remember(player, "egg", args.b)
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
			-- out of its bed again: what it lay in goes back into the bag, all of it
			Bag:Add(player, "stuff", egg.bed, Config.BED.stuff, "bed")
			egg.bed, egg.till = false, 0
			ctx:Dirty(player, "eggs", args.egg)
		end
		save.carry = args.egg
	end
	ctx:Dirty(player, "carry")
	show(player)
	return { egg = save.carry or "none" }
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
	egg.bed, egg.till = args.stuff, ctx:Now() + Config.BED.seconds
	if save.carry == args.egg then
		save.carry = false
		ctx:Dirty(player, "carry")
	end
	ctx:Dirty(player, "eggs", args.egg)
	ctx:RequestSave(player)
	show(player)
	return { till = egg.till }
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
	-- start 0: it can hold nothing yet, it grows up by what the two of you live through
	local id =
		Friends:Join(player, { line = egg.line, stuff = stuff, coat = egg.coat, way = egg.way, start = 0 })
	if not id then
		ctx:Fail("Not just now.")
	end
	save.eggs[args.egg] = nil
	if save.carry == args.egg then
		save.carry = false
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
	ctx:Dirty(player)
	ctx:RequestSave(player)
	show(player)
	local born = { id = id, line = egg.line, stuff = stuff, coat = egg.coat }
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
		if now >= egg.ask then
			local list = wishes(player, lead)
			if #list > 0 then
				egg.wish, egg.ask = ctx.Rng:Pick(list), math.floor(now) + Config.LOST.wait
				ctx:Dirty(player, "eggs", id)
			end
		end
		return
	end
	if Big:Size(lead) == egg.wish then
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

-- All bodies whose fur might reach a place: riders, and those that friends have set down.
local function bodies(x: number, z: number, own: Any?): { Any }
	local list = {}
	for _, other in Mount:Within(x, z, Config.REACH[4]) do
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

-- Has she done anything lately? Nobody warms an egg by leaving the game open.
local function awake(player: Any, at: Any, now: number): boolean
	local last = rest[player]
	if not last or math.abs(at.x - last.x) + math.abs(at.z - last.z) > Config.STILL.studs then
		rest[player] = { x = at.x, z = at.z, since = now }
		return true
	end
	return now - last.since < Config.STILL.seconds
end

local function warm(player: Any, now: number)
	local save = ctx:Section(player)
	local egg = save.carry and save.eggs[save.carry]
	local at = Mount:Where(player)
	local land = landOf(at)
	if not egg or not land or not awake(player, at, now) then
		return
	end
	local before = egg.warm[land] or 0
	if before < Config.WARM then
		Rules.warm(egg, land, Config.TICK, Rules.heat(bodies(at.x, at.z, player)))
	end
	local like = Rules.like(egg, land, places(land))
	local found = like and Mount:Near(player, like.x, like.z, Config.LIKES.reach)
	if found then
		egg.likes[land] = (egg.likes[land] or 0) + 1
		Rules.warm(egg, land, Config.LIKES.warm, 1)
		ctx.Net:Fire(
			player,
			"Liked",
			{ egg = save.carry, land = land, n = egg.likes[land], x = like.x, z = like.z }
		)
	end
	local after = egg.warm[land]
	if
		found
		or after // Config.TELL ~= before // Config.TELL
		or (after >= Config.WARM) ~= (before >= Config.WARM)
	then
		ctx:Dirty(player, "eggs", save.carry)
		show(player)
	end
end

-- A big body beside the nests makes the time shorter there as well, while she is here.
local function beds(player: Any, now: number)
	local save = ctx:Section(player)
	local x, z = nestOf(player)
	if not x or not z then
		return
	end
	local times
	for id, egg in save.eggs do
		if egg.bed and egg.till > now then
			times = times or Rules.heat(bodies(x, z))
			if times > 1 then
				egg.till -= (times - 1) * Config.TELL
				ctx:Dirty(player, "eggs", id)
			end
		end
	end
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
			beds(player, now)
		end
	end)
end

function Nests.PlayerAdded(player)
	ctx:Session(player).stray = false
	ctx:DirtySession(player)
	show(player)
end

function Nests.PlayerRemoving(player)
	rest[player], sitting[player] = nil, nil
	local backs, key = ctx:Global().backs, "u" .. player.UserId
	if backs[key] then
		backs[key] = nil
		ctx:DirtyGlobal("backs", key)
	end
end

return Nests

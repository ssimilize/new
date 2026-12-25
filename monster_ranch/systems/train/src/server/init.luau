--[[
	Train, server: Baron Most's suction train. After every fifth gong he comes to one of the open lands and carries off the bigness of its village.

	Global    now = false | see (shared/Visit), with folk = so many of the village push along; inside = the wagons (shared/Plan)
	          left = false | { land, x, z, r, till }: his hat and his train, small as a toy, until the next sunrise
	          box = false | { land, till, rows = { { key, x, z, home } } }: nobody has stopped him; they live in matchboxes until sunrise
	Session   inside = true: she is in the train
	Save      day = the game day she was paid for last, helped = the same for holding him up, gave = { day, n }, met = pops so far

	API
	  Train:Now() -> see | nil              Train:Inside(player) -> boolean
	  Train:Come(land?, at?, kinds?, n?) -> see    scenes and specs; otherwise he comes by himself (Visit.due). Hills:Claim keeps great things apart
	  Train:Hint(player) -> { x, z, size?, key?, to?, cast? } | nil     what she could do next in there, in the world

	Cheat     nobody sends that anything is done. Where she is and how large she is says the server; a door that is shut is one also for whoever
	          walks through walls, and the light in the wagons is the same for everybody (Big:Play).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Costs = require(ReplicatedStorage.Content.Big)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Shared = ReplicatedStorage.Systems.Train
local Config = require(Shared.Config)
local Plan = require(Shared.Plan)
local Room = require(Shared.Room)
local Run = require(Shared.Run)
local Visit = require(Shared.Visit)
local Way = require(Shared.Way)

local Train = {
	Name = "Train",
	Dependencies = { "Bag", "Big", "Hills", "Land", "Mount" },
	OptionalDependencies = { "Caps", "Friends", "Powers" },
	Profile = {
		Version = 1,
		Default = function()
			return { day = 0, helped = 0, gave = { day = 0, n = 0 }, met = 0 }
		end,
	},
}

local ctx, Bag, Big, Hills, Land, Mount
local see: any = nil
local coming: any = nil -- { at, n } the time is claimed
local turn: { n: number?, due: number, ask: number } = { n = nil, due = 0, ask = 0 }
local last = math.huge -- he has to be gone by then: a wonder of the land is told
local missed = 0 -- the number of the last visit that is settled: he came, or had no room
local booked = 0 -- so long the Hills keep the time free for him
local sizes: { [number]: any } = {} -- [user] = { size, was, at }: see bodies()
local weighed = 0
local held: { [number]: number } = {} -- [user] = seconds he has stood in the way
local pushed = 0 -- seconds somebody has been holding without a break
local natural: { [string]: number } = {} -- the jars of this visit
local out: { any } = {} -- who was in there when it popped

local function tell()
	ctx:Global().now = see or false
	ctx:DirtyGlobal("now")
end

local function gameDay(now: number): number
	return (now - 6 / 24 * Lands.DAY) // Lands.DAY
end

local function sunrise(now: number): number
	return (gameDay(now) + 1) * Lands.DAY + 6 / 24 * Lands.DAY
end

function Train:Now(): any
	return see
end

function Train:Inside(player: any): boolean
	local session = ctx:Session(player)
	return session ~= nil and session.inside == true
end

-- ─── He comes ────────────────────────────────────────────────────────────────────────

local function houses(land: string): { any }
	local village, home, list = Config.Villages[land], Lands.ById[land], {}
	for _, row in Land:All(land) do
		local dx, dz = row.x - home.x - village.x, row.z - home.z - village.z
		if village.is[row.recipe] and dx * dx + dz * dz < village.r ^ 2 then
			table.insert(list, { key = row.key, x = row.x, z = row.z })
		end
	end
	return list
end

-- nth = the number that was booked: the clock may have put it off so far that the next one is due already
function Train:Come(land: string?, at: number?, kinds: { string }?, nth: number?): any
	local due, n = Visit.due(ctx:Exact())
	n = nth or n
	local open = {}
	for _, row in Lands.List do
		if Lands.open(row.id) and Config.Villages[row.id] then
			table.insert(open, row.id)
		end
	end
	local where = land or open[n % #open + 1]
	see = Visit.new(
		at or ctx:Exact(),
		n,
		where,
		Rng.seed("train", n),
		Visit.order(Way.of(where), houses(where))
	)
	see.folk, see.kinds = 0, kinds
	last = math.huge
	table.clear(held)
	table.clear(natural)
	table.clear(out)
	pushed, weighed = 0, 0
	ctx:Global().box = false
	ctx:DirtyGlobal("box")
	tell()
	ctx.Bus:Publish("Came", nil, { land = where, at = see.at })
	return see, due
end

local function clock(now: number)
	local due, n = Visit.due(now)
	if coming and coming.at - Config.TOLD <= now then
		local at, nth = coming.at, coming.n
		coming = nil
		booked = at + Config.LONG + 60
		Train:Come(nil, at, nil, nth)
	elseif coming then
		return
	end
	-- A turn that had no room yet is still his until the next one is near.
	if n ~= turn.n and n ~= missed and due - now < Config.BOOKS and Opening.open("train", due) then
		turn = { n = n, due = due, ask = 0 }
	end
	if not turn.n or now < turn.ask then
		return
	end
	-- Not into a gong or a wonder. Only a place that is near: one far off would be in the way of whoever is told long before
	-- (the giant at dusk); rather he asks again. Until he whistles he makes room for a Hill that is warmed already, and comes after her.
	local from = math.max(turn.due, now + 2 * Config.TOLD)
	local at = Hills:Claim(from, Config.LONG + 60, "train", {
		told = Config.TOLD,
		moves = function(later: number)
			if coming then
				coming.at = later
			end
		end,
	})
	if at - from < Config.GAP then
		coming = { at = at, n = turn.n }
		missed, turn = turn.n, { n = nil, due = 0, ask = 0 }
	else
		Hills:Claim(from, 0, "train") -- gives the time back
		turn.ask = now + Config.AGAIN
		if now > turn.due + Config.LATE then
			missed, turn = turn.n, { n = nil, due = 0, ask = 0 } -- this time he does not come
		end
	end
end

-- He is away, popped or home: gongs and wonders may have the rest of his time.
local function over()
	see, booked = nil, 0
	Hills:Claim(ctx:Exact(), 0, "train")
	tell()
end

-- Nobody keeps him longer than this.
local function ends(): number
	return math.min(see.at + Config.OVER, last)
end

-- With somebody in there, or in his way, he stays longer than he had said: the time goes on being his.
local function keep(now: number)
	if booked > 0 and booked - now < 30 and now < ends() then
		-- All of it at once: into steps of a minute and a half a wonder of the clock would slip. What he does not need he gives back (over).
		local rest = see.at + Config.OVER - now
		if Hills:Claim(now, rest, "train") <= now + 1 then
			booked = now + rest
		elseif Hills:Claim(now, 90, "train") <= now + 1 then
			booked = now + 90
		else
			-- Something great is told already, two minutes after what was his: he is gone before it begins. Nobody holds him any more and
			-- nobody gets in; whoever is inside may finish.
			Hills:Claim(now, 0, "train")
			last, booked = booked + 110, 0
		end
	end
end

-- ─── On the rails ────────────────────────────────────────────────────────────────────

local function weigh(now: number, dt: number)
	local way = Way.of(see.land)
	local s, v = Run.at(see.run, now)
	local nose = s + Config.NOSE
	local at = way:At(nose + 8).Position
	local lights = 0
	local function body(x: number, z: number, size: number): number
		if (x - at.X) ^ 2 + (z - at.Z) ^ 2 > 110 ^ 2 then
			return 0
		end
		local there, aside = way:Near(x, z)
		local far, r = way:Ahead(nose - 60, there) - 60, Config.REACH[size + 1]
		return if far > -4 - r
				and far < 9 + r
				and math.abs(aside) < Config.WIDE + r * 0.6
			then Costs.cost(size)
			else 0
	end
	local Friends = ctx:GetSystem("Friends")
	for _, player in ctx:Players() do
		local here, key = Mount:Where(player), Mount:Lead(player)
		if here and key and here.y > Config.LAND then
			local n = body(here.x, here.z, Big:Size(key))
			if Friends then
				for _, pal in Friends:Out(player) do
					n += body(pal.x, pal.z, pal.size)
				end
			end
			if n > 0 then
				held[player.UserId] = (held[player.UserId] or 0) + dt
				lights += n
			end
		end
	end
	-- Nobody holds him for ever, least of all a friend who has been forgotten there: in the end he pushes everybody along.
	if now > ends() - way.long / Config.FAST - 15 then
		lights = 0
	end
	-- Whoever holds him is not alone for long: every five seconds somebody of the village comes and pushes along.
	pushed = if lights > 0 then pushed + dt else 0
	local folk = if lights > 0 then math.clamp(math.floor(pushed / 5), 0, 5) else 0
	local to, tau = Visit.wants(see, now, lights + folk)
	if lights ~= see.lights or folk ~= see.folk or to ~= see.run.to then
		see.lights, see.folk = lights, folk
		if to ~= see.run.to then
			see.run = Run.bend(see.run, now, to, tau)
		end
		tell()
	end
	if v < 0.6 and to == 0 and not see.stood then
		see.stood = now
		tell()
	end
	for key, there in see.taken do
		if s >= there and not see.got[key] then
			see.got[key] = now
			local rest = sunrise(now) - now
			Big:Shake({}, key, rest)
			Big:Shake({}, key, rest)
			tell()
		end
	end
end

-- ─── In the train ────────────────────────────────────────────────────────────────────

local world = {
	size = function(key: string): number
		return Big:Size(key)
	end,
}

local function crowd(): { any }
	local list = {}
	for _, player in ctx:Players() do
		if Train:Inside(player) then
			table.insert(list, player)
		end
	end
	return list
end

local function put(player: any, right: number, ahead: number)
	local x, z = Room.out(see.land, right, ahead)
	Mount:Put(player, x, Config.UNDER, z, "train", math.pi)
end

local function enter(player: any)
	if not see.inside then
		see.inside = Plan.new(see.seed, tostring(see.n), see.kinds)
		for _, room in see.inside.rooms do
			for _, jar in room.jars or {} do
				natural[jar.key] = jar.natural
			end
		end
		tell()
	end
	ctx:Session(player).inside = true
	ctx:DirtySession(player, "inside")
	Big:Play(player, 2, "train")
	put(player, #crowd() % 3 * 4 - 4, Room.start(see.inside.room) + 3)
	ctx.Bus:Publish("In", player, { land = see.land })
end

-- Every way out: the lights are hers again, and she stands beside the train.
local function leave(player: any, stays: boolean?)
	local session = ctx:Session(player)
	if not session or not session.inside then
		return
	end
	session.inside = false
	ctx:DirtySession(player, "inside")
	Big:Play(player, nil)
	local here = Mount:Where(player)
	if not stays and see and here and here.y < Config.LAND then
		local at = Visit.place(see, ctx:Exact(), Config.CARS[4]) * CFrame.new(20, 0, 0)
		Mount:Put(player, at.X, Land:Height(at.X, at.Z), at.Z, "train")
	end
end

local function boards(now: number)
	if last < math.huge then
		return
	end
	local _, v = Run.at(see.run, now)
	local slack = v * 0.15 -- she sees him where he was a moment ago
	local tail, hole = Visit.place(see, now, Config.TAIL + slack), Visit.place(see, now, Config.HOLE + slack)
	local n = #crowd()
	for _, player in ctx:Players() do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if n < Config.PLACES and at and key and at.y > Config.LAND and not Mount:Busy(player) then
			local size = Big:Size(key)
			local door = if size == 0 then hole else tail
			if
				size <= 1
				and (at.x - door.X) ^ 2 + (at.z - door.Z) ^ 2 < (Config.BOARD[size + 1] + slack) ^ 2
				and math.abs(at.y - door.Y) < 14
				and now - (ctx:Session(player).left or 0) > 4
			then
				n += 1
				enter(player)
			end
		end
	end
end

local function bodies(): { any }
	local list = {}
	for _, player in crowd() do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if not at or not key or at.y > Config.LAND or Mount:Busy(player) == "dream" then
			leave(player, true) -- home, asleep, somewhere else
		else
			local x, z = Room.into(see.land, at.x, at.z)
			-- Her size is here at once, her place only five times a second: for half a second both sizes are right.
			local size, last = Big:Size(key), sizes[player.UserId]
			if not last or last.size ~= size then
				last = { size = size, was = last and last.size or size, at = ctx:Exact() }
				sizes[player.UserId] = last
			end
			table.insert(list, {
				id = "u" .. player.UserId,
				user = player.UserId,
				x = x,
				z = z,
				size = size,
				was = if ctx:Exact() - last.at < 0.5 then last.was else nil,
				player = player,
			})
		end
	end
	return list
end

local function fact(what: any)
	for _, player in crowd() do
		ctx.Net:Fire(player, "Fact", what)
	end
end

local function pop(now: number)
	see.phase, see.since = "popped", now
	see.run = Run.bend(see.run, now, 0, 0.5)
	for _, player in crowd() do
		table.insert(out, player)
	end
	tell()
end

local function ride(now: number)
	local list = bodies()
	if #list == 0 then
		return
	end
	local gate = Plan.gate(see.inside)
	for _, body in list do
		if body.z > gate + 1 then
			body.z = gate - 3
			put(body.player, 0, body.z)
		end
	end
	local before = see.inside.room
	local facts = Plan.step(see.inside, list, now, world)
	for _, one in facts do
		fact(one)
	end
	if #facts > 0 or before ~= see.inside.room then
		tell()
	end
end

function Train:Hint(player: any): any
	local at, key = Mount:Where(player), Mount:Lead(player)
	if not see or not see.inside or not at or not key or not Train:Inside(player) then
		return nil
	end
	local x, z = Room.into(see.land, at.x, at.z)
	local hint =
		Plan.hint(see.inside, { id = "u" .. player.UserId, x = x, z = z, size = Big:Size(key) }, world)
	if hint and hint.x then
		hint.x, hint.z = Room.out(see.land, hint.x, hint.z)
	end
	return hint
end

-- ─── How it ends ─────────────────────────────────────────────────────────────────────

local function pay(player: any, stars: number, inside: boolean)
	local save, day = ctx:Section(player), gameDay(ctx:Exact())
	if not save then
		return
	end
	local name = if inside then "day" else "helped"
	if inside then
		save.met += 1
		ctx:Dirty(player, "met")
	end
	if save[name] ~= day and (inside or save.day ~= day) then
		save[name] = day
		ctx:Dirty(player, name)
		stars = Bag:Add(player, "star", "all", stars, "train")
	else
		stars = 0
	end
	ctx.Net:Fire(player, "Thanks", { stars = stars, inside = inside })
	ctx:RequestSave(player)
end

local function free(now: number)
	local crew = table.clone(out)
	table.clear(out)
	see.freed = now
	for i, player in crew do
		if ctx:Session(player) and Train:Inside(player) then
			local side = if i % 2 == 1 then 1 else -1
			local at = Visit.place(see, now, (i - 1) // 2 * 46 + 6) * CFrame.new(side * 42, 0, 0)
			local x, z = at.X, at.Z
			local here = Mount:Where(player)
			leave(player, true)
			if here and here.y < Config.LAND and Mount:Busy(player) ~= "dream" then -- or she has just gone home by herself
				local away = at.RightVector * -side
				Mount:Put(player, x, Land:Height(x, z), z, "train", math.atan2(-away.X, -away.Z))
			end
			Big:Shine(player, 8, "train", Config.SHINE)
			local key = Mount:Lead(player)
			if key then
				Big:SetSize(player, key, 3) -- everybody on board is a hill now
			end
			pay(player, Config.STARS, true)
			ctx.Bus:Publish("Popped", player, { land = see.land, alone = #crew == 1 })
		end
	end
	for _, player in ctx:Players() do
		if (held[player.UserId] or 0) >= 6 and not table.find(crew, player) then
			pay(player, Config.HELPED, false)
		end
	end
	tell()
end

local function popped(now: number)
	local t = now - see.since
	if not see.freed and t >= Config.POP.hold then
		free(now)
	end
	local list = {}
	for key in see.got do
		table.insert(list, key)
	end
	table.sort(list, function(a, b)
		return see.got[a] < see.got[b]
	end)
	see.home = see.home or {}
	for i, key in list do
		if not see.home[key] and t >= Config.POP.hold + Config.POP.fly + (i - 1) * Config.POP.gap then
			see.home[key] = true
			Big:Forget(key)
			tell()
		end
	end
	if t >= Config.GONE then
		over()
	elseif not see.lost and see.freed then
		see.lost = true
		local at = Visit.place(see, now, 0) * CFrame.new(16, 0, 0)
		ctx:Global().left = {
			land = see.land,
			x = at.X,
			z = at.Z,
			r = math.atan2(-at.LookVector.X, -at.LookVector.Z),
			till = sunrise(now),
		}
		ctx:DirtyGlobal("left")
	end
end

-- He goes, and what he only wanted for its bigness he spits out again: the folk hold up their houses to whoever has a light.
local function away(now: number)
	for _, player in crowd() do
		leave(player)
	end
	see.phase, see.since = "away", now
	see.run = Run.bend(see.run, now, Config.FAST, 1.2)
	local rows = {}
	for key in see.got do
		local house = Land:Thing(key)
		if house and Big:Size(key) == 0 then
			table.insert(rows, { key = key, x = house.x, z = house.z, home = false })
		end
	end
	table.sort(rows, function(a, b)
		return a.key < b.key
	end)
	if #rows > 0 then
		ctx:Global().box = { land = see.land, at = now, till = sunrise(now), rows = rows }
		ctx:DirtyGlobal("box")
	end
	tell()
end

local function boxes(now: number)
	local box = ctx:Global().box
	if box and now >= box.till then
		for n in box.rows do
			Big:Forget("r_box_" .. n)
		end
		ctx:Global().box = false
		ctx:DirtyGlobal("box")
	end
	local left = ctx:Global().left
	if left and now >= left.till then
		ctx:Global().left = false
		ctx:DirtyGlobal("left")
	end
end

-- Somebody has given a light for a matchbox: the house is a house again, and the light is hers again.
local function given(player: any, n: number)
	local box = ctx:Global().box
	local row = box and box.rows[n]
	if not row or row.home then
		return
	end
	row.home = true
	ctx:DirtyGlobal("box")
	Big:Forget("r_box_" .. n)
	Big:Forget(row.key)
	local save, day = ctx:Section(player), gameDay(ctx:Exact())
	if save then
		if save.gave.day ~= day then
			save.gave = { day = day, n = 0 }
		end
		save.gave.n += 1
		ctx:Dirty(player, "gave")
		if save.gave.n <= 3 then
			Bag:Add(player, "star", "all", Config.GIFT, "train")
		end
	end
	ctx.Bus:Publish("Gave", player, { land = box.land })
end

local function step()
	local now = ctx:Exact()
	boxes(now)
	if not see then
		clock(now)
		return
	elseif now < see.at then
		return
	elseif see.phase == "popped" then
		popped(now)
		return
	elseif see.phase == "away" then
		if now - see.since > 14 then
			over()
		end
		return
	end
	local dt = now - math.max(weighed, see.at)
	if dt >= Config.STEP then
		weighed = now
		weigh(now, math.min(dt, 1))
	end
	boards(now)
	if see.inside then
		ride(now)
	end
	if see.phase ~= "rides" then
		return
	elseif
		now > see.at + Config.OVER
		or now > last and #crowd() == 0
		or see.lights == 0 and Visit.leaves(see, now) and #crowd() == 0
	then
		away(now)
	else
		keep(now)
	end
end

local function look(key: string): any
	local n = string.match(key, "^r_box_(%d+)$")
	if n then
		local box = ctx:Global().box
		local row = box and box.rows[tonumber(n)]
		return row
				and not row.home
				and { natural = 0, cap = 1, owner = false, may = true, x = row.x, z = row.z }
			or nil
	elseif natural[key] and see and see.inside then
		return { natural = natural[key], cap = Plan.KINDS.jars.CAP, owner = false, may = true }
	end
	return nil
end

function Train.Init(context)
	ctx = context
	Bag, Big, Hills, Land, Mount =
		ctx:GetSystem("Bag"),
		ctx:GetSystem("Big"),
		ctx:GetSystem("Hills"),
		ctx:GetSystem("Land"),
		ctx:GetSystem("Mount")
	see, coming, missed, booked = nil, nil, 0, 0
	turn = { n = nil, due = 0, ask = 0 }
	table.clear(sizes)
	table.clear(held)
	table.clear(natural)
	table.clear(out)
	local global = ctx:Global()
	global.now, global.left, global.box = false, false, false
	Big:RegisterKind("r", { Look = look })
	ctx.Net:Handle("Leave", function(player)
		if Train:Inside(player) and see and see.phase == "rides" then
			ctx:Session(player).left = ctx:Exact()
			leave(player)
		end
		return true
	end)
	ctx.Bus:Subscribe("Powers.Cast", function(player, cast)
		if
			player
			and see
			and see.inside
			and see.phase == "rides"
			and Train:Inside(player)
			and not cast.meet
		then
			local at, key = Mount:Where(player), Mount:Lead(player)
			local x, z = Room.into(see.land, at.x, at.z)
			local now = ctx:Exact()
			local one =
				Plan.cast(see.inside, { id = "u" .. player.UserId, x = x, z = z, size = Big:Size(key) }, now)
			if one then
				fact(one)
				if see.inside.engine.open then
					pop(now)
				else
					tell()
				end
			end
		end
	end)
	ctx.Bus:Subscribe("Big.Sized", function(player, news)
		local n = string.match(news.key, "^r_box_(%d+)$")
		if n and player and news.size > 0 then
			given(player, tonumber(n) :: number)
		end
	end)
end

function Train.Start()
	local Caps = ctx:GetSystem("Caps")
	if Caps and Firsts.ById.train then
		Caps:Register("train", function(_player, land)
			if see and see.phase == "rides" and see.land == land then
				local at = Visit.place(see, ctx:Exact(), 0)
				return { x = at.X, z = at.Z }
			end
			return nil
		end)
	end
	ctx:Every(0.2, step)
end

function Train.PlayerAdded(player)
	ctx:Session(player).inside = false
end

function Train.PlayerRemoving(player)
	leave(player, true)
	held[player.UserId] = nil
	sizes[player.UserId] = nil
end

return Train

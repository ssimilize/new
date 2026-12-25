--[[
	Wild, server: monsters nobody owns. The herds and what they do are numbers (Life, Scenes, Notice); this file puts them on the
	land, tells every player of those near him, and lets other systems take one.

	Save      marks = { { way, land, x, z, at } }       what you left out there, three at most
	          bowl = false | { lights, away, left }     what waits at the gate of her home (Bowl)
	          rests = { [way] = seconds of play }       until then this way rests for her
	          woke = { [line] = true }                  families whose blanket has come off for her (Blankets)
	Session   blankets = { [line] = { x, z, r, knots } }  who still lies under one, and for how many days
	Hears     Big.Sized

	API
	  Wild:Get(key) -> row | nil                { key, id, line, stuff, coat, size, x, z, r, act, land, way = false | id, only = false | user id,
	                                              guest = its family visits this land for three days (content/Calendar) }
	  Wild:Near(x, z, reach) -> { row }         the nearest first
	  Wild:Spawn({ line, stuff, coat?, size, x, z, r?, way?, life? = seconds, only? = user id }) -> key | nil
	  Wild:Herd({ line, x, z, r, n = { kittens, horses, houses, hills }, stuff?, from?, till?, life? }) -> { key }
	                                            a herd that stays; with life = seconds it is gone after them, when nobody looks
	  Wild:Remove(key, why)
	  Wild:Hold(key, why) -> boolean            it stands still for a fight or in somebody's hands; false = somebody else has it
	  Wild:Free(key)
	  Wild:Meet(player, key) -> boolean         true the first time today: only then it pays and trusts
	  Wild:Waits(player, key) -> boolean        its family lies under a blanket for her: she does not see it
	  Wild:Tell(key, act, seconds, x?, z?)      goes there if a place is given, then does an act of shared/Herd; nobody
	                                            it notices disturbs it meanwhile. For ways, tasks and stories
	  Wild:Follow(key, player | { x, z, size } | nil, seconds?)      trots after her, or stays at a body that stands there
	  Wild:RegisterWay(id, fn(now))             called every 5 seconds; the system that owns a way (content/Ways) spawns by it
	                                            one that came with a way is led by it alone: it takes no notice of anybody and never bows
	  Wild:Ready(player, way) -> boolean        Wild:Rest(player, way)       it gave a friend: two hours of play until the next
	  Wild:Face(key, x, z)          it turns there        Wild:Give(player, way, { line, stuff, known? }, size)          the end of a way: into her hands (Hold:Offer), or it comes along
	                                            at once. known = her book has it all: then it leaves one heart
	  Wild:Played(player) -> seconds
	  Wild:Mark(player, way, x, z) -> boolean   Wild:Marks(player) -> { mark }        Wild:Unmark(player, mark)
	  Wild:Clearing(x, z, reach) -> { { x, z, bad, fromX?, fromZ? } }      three open level places at most, the best first, and from
	                                            where on a road one sees them whole (Glade)
	  Wild:Stats() -> { all, awake, herds, ms }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Rules = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Wild.Config)
local Herd = require(ReplicatedStorage.Systems.Wild.Herd)
local Herds = require(ReplicatedStorage.Systems.Wild.Herds)
local Perches = require(ReplicatedStorage.Systems.Wild.Perches)
local Life = require(script.Life)
local Glade = require(script.Glade)
local LostBaby = require(script.LostBaby)
local Blankets = require(script.Blankets)
local Bowl = require(script.Bowl)
local Notice = require(script.Notice)

local Wild = {
	Name = "Wild",
	Dependencies = { "Big", "Land", "Mount", "Friends" },
	OptionalDependencies = { "Clouds", "Hold", "Home", "Nests" },
	Profile = {
		Version = 1,
		Default = function()
			return {
				marks = {},
				rests = {},
				bowl = false,
				gate = false,
				met = { day = 0, n = {} },
				woke = {},
				brought = { week = 0, lines = {} },
			}
		end,
	},
}

local ctx, Big, Land, Mount
local life: any
local clearing: any
local lost: any
local bowl: any
local blankets: any
local ways: { [string]: (number) -> () } = {}
local players: { any } = {} -- what Life knows of them, by turn
local byUser: { [number]: any } = {}
local met: { [number]: { [any]: boolean } } = {} -- [user][member]: whom she has met today
local day = 0
local spent = 0 -- milliseconds a step, evened out

local MARGIN = Lands.SIDE / 2 - 24
local STEEP = 1.1
local HELD = Herd.CODE.held

-- ─── The ground under their feet ─────────────────────────────────────────────────────

local function good(x: number, z: number, land: string, swims: boolean?): boolean
	local home = Lands.ById[land]
	if math.abs(x - home.x) > MARGIN or math.abs(z - home.z) > MARGIN then
		return false
	end
	local y = Land:Height(x, z)
	if y < -0.5 and not swims then
		return false
	end
	return math.abs(Land:Height(x + 3, z) - y) < 3 * STEEP and math.abs(Land:Height(x, z + 3) - y) < 3 * STEEP
end

local function blocks(x: number, z: number, reach: number): { any }
	local list = {}
	for _, thing in Land:Things(x, z, reach) do
		if thing.wide > 2 and thing.tall > 1 and not thing.up and not thing.on then
			table.insert(list, { x = thing.x, z = thing.z, r = 0.42 * thing.wide })
		end
	end
	return list
end

-- ─── Rows for others ─────────────────────────────────────────────────────────────────

-- What it wears now: its own look, else that of the great weather where it stands. In a fight or in her hands it stays as it was.
local function wears(m): string | false
	if m.coat then
		return m.coat
	elseif m.held then
		return m.sky or false
	end
	local now = Land:WeatherAt(m.x, m.z)
	return if now and now ~= "clear" then now else false
end

local function row(m): any
	return {
		key = m.key,
		id = m.id,
		line = m.line,
		stuff = m.stuff,
		coat = wears(m),
		size = m.size,
		studs = m.studs,
		x = m.x,
		z = m.z,
		r = m.r,
		act = Herd.ACTS[m.act].name,
		land = m.herd.land,
		way = m.way,
		guest = m.herd.guest ~= false,
		only = m.only,
		held = m.held,
	}
end

local function find(key: any): any
	local digits = if type(key) == "string" then string.match(key, "^w_(%d+)$") else nil
	local id = tonumber(digits)
	-- One body, one key: w_007 is nobody.
	return if id and tostring(id) == digits then life:Get(id) else nil
end

function Wild:Get(key: string): any
	local m = find(key)
	return m and row(m)
end

function Wild:Near(x: number, z: number, reach: number): { any }
	local found = {}
	for _, h in life.herds do
		local also, far = h.also, (reach + h.r + 260) ^ 2
		if (h.x - x) ^ 2 + (h.z - z) ^ 2 < far or also and (also.x - x) ^ 2 + (also.z - z) ^ 2 < far then
			for _, m in h.list do
				local d = (m.x - x) ^ 2 + (m.z - z) ^ 2
				if d < reach * reach then
					table.insert(found, { d, m })
				end
			end
		end
	end
	table.sort(found, function(a, b)
		return a[1] < b[1]
	end)
	for i, one in found do
		found[i] = row(one[2])
	end
	return found
end

-- ─── Coming and going ────────────────────────────────────────────────────────────────

local function came(m)
	ctx.Bus:Publish("Came", nil, { key = m.key, line = m.line, way = m.way })
end

function Wild:Spawn(want): string?
	if life.count >= Config.CEILING then
		return nil
	end
	local herd = life:Herd({
		line = want.line,
		stuff = want.stuff,
		land = Land:At(want.x, want.z),
		x = want.x,
		z = want.z,
		r = 10 + 2 * Rules.SIZES[want.size + 1].studs,
		alone = true,
		own = true,
	})
	local m = life:Add(herd, want.size, {
		coat = want.coat,
		way = want.way,
		only = want.only,
		x = want.x,
		z = want.z,
		r = want.r,
		dies = want.life and ctx:Exact() + want.life,
	})
	Life.Say(m, "arrive")
	m.after = "arrive"
	m.till = ctx:Exact() + 2
	came(m)
	return m.key
end

function Wild:Clearing(x: number, z: number, reach: number): { any }
	return clearing(x, z, reach, Land:At(x, z))
end

function Wild:Remove(key: string, why: string)
	local m = find(key)
	if not m then
		return
	end
	local herd = m.herd
	life:Drop(m)
	if not herd.alone and not herd.leaves then
		table.insert(herd.lost, { size = m.natural, at = ctx:Exact() + Config.GROW })
	end
	for _, p in byUser do
		if p.knows[m.id] then
			p.knows[m.id] = nil
			ctx.Net:Fire(p.player, "Gone", { ids = { m.id }, joined = why == "joined" or nil })
		end
	end
	Big:Forget(key)
	ctx.Bus:Publish("Left", nil, { key = key, why = why })
end

function Wild:Hold(key: string, why: string): boolean
	local m = find(key)
	if not m or m.held then
		return false
	end
	m.sky = wears(m)
	m.held, m.notice, m.v = why, nil, 0
	life:Alone(m)
	Life.Halt(m)
	m.act, m.tell = HELD, 4
	return true
end

function Wild:Free(key: string)
	local m = find(key)
	if m and m.held then
		m.held = false
		m.act, m.tell = Herd.CODE.shake, 4
		m.after, m.till = "shake", ctx:Exact() + 2
	end
end

function Wild:Tell(key: string, act: string, seconds: number, x: number?, z: number?)
	local m = find(key)
	if not m or m.held then
		return
	end
	life:Alone(m)
	m.notice = nil
	local way = if x and z then math.sqrt((x - m.x) ^ 2 + (z - m.z) ^ 2) / Life.Walks(m) else 0
	m.told = ctx:Exact() + seconds + way
	if x and z then
		Life.Go(m, x, z, Life.Walks(m) * 1.6, act, nil, seconds)
	else
		Life.Halt(m)
		m.after, m.till = act, ctx:Exact() + seconds
	end
end

function Wild:Face(key: string, x: number, z: number)
	local m = find(key)
	if m and not m.held then
		Life.Say(m, "stand") -- nobody turns round lying down
		m.face = Life.To(m.x, m.z, x, z)
	end
end

function Wild:Follow(key: string, player: any?, seconds: number?)
	local m = find(key)
	local p
	-- A real Player has no .size to ask for: that is an error, not nil.
	if type(player) == "table" and player.UserId == nil then
		p = {
			user = 0,
			x = player.x,
			z = player.z,
			r = 0,
			vx = 0,
			vz = 0,
			speed = 0,
			size = player.size,
			studs = Rules.SIZES[player.size + 1].studs,
		}
	else
		p = player and byUser[player.UserId]
	end
	if m and not m.held then
		m.notice = nil
		if p then
			Notice.Begin(m, "follow", p, ctx:Exact(), seconds or 60)
		end
	end
end

-- ─── Today, ways, marks ──────────────────────────────────────────────────────────────

function Wild:Meet(player: any, key: string): boolean
	local m = find(key)
	if not m then
		return false
	end
	-- Once a game day (NUMBERS.md 17.4), by her number: leaving and coming back does not make it a stranger. On another server
	-- everybody is one, so her save counts as well, by kind.
	local today = ctx:Now() // Lands.DAY
	if today ~= day then
		day = today
		table.clear(met)
	end
	local mine, saved = met[player.UserId] or {}, ctx:Section(player)
	met[player.UserId] = mine
	if saved.met.day ~= today then
		saved.met = { day = today, n = {} }
	end
	local kind = m.line .. m.size
	local count = saved.met.n[kind] or 0
	if mine[m] or count >= Config.MEETS then
		return false
	end
	mine[m] = true
	saved.met.n[kind] = count + 1
	local Clouds = ctx:GetSystem("Clouds")
	if Clouds and life:Lent(m.herd, Land:Hour()) then
		Clouds:Use(player, "shadow")
	end
	return true
end

function Wild:RegisterWay(id: string, fn: (number) -> ())
	assert(ways[id] == nil, "way registered twice: " .. id)
	ways[id] = fn
end

-- How long she has played, this visit included.
function Wild:Played(player: any): number
	local p = byUser[player.UserId]
	return ctx:Meta(player).playSeconds + (if p then ctx:Now() - p.came else 0)
end

function Wild:Ready(player: any, way: string): boolean
	return Wild:Played(player) >= (ctx:Section(player).rests[way] or 0)
end

function Wild:Rest(player: any, way: string)
	ctx:Section(player).rests[way] = math.floor(Wild:Played(player)) + Config.REST
	ctx:Dirty(player, "rests", way)
end

function Wild:Give(player: any, way: string, who: any, size: number)
	local Hold, Friends = ctx:GetSystem("Hold"), ctx:GetSystem("Friends")
	local at = Mount:Where(player)
	local sky = if at then Land:WeatherAt(at.x, at.z) else "clear"
	if who.known then
		-- She has them all: its egg, in the weather of the moment (D165). A heart would be lost on a family that trusts her fully.
		local Nests, coat = ctx:GetSystem("Nests"), if sky ~= "clear" then sky else nil
		if not (Nests and Nests:Give(player, { line = who.line, coat = coat, way = way })) then
			Friends:Trust(player, who.line, 1)
		end
		return
	end
	if Friends:Full(player) then
		-- Nothing is taken: the way is open again at once.
		ctx:Section(player).rests[way] = nil
		ctx:Dirty(player, "rests", way)
		ctx:Notify(player, "Your ranch is full of friends.")
		return
	end
	-- Whoever is won while the weather hangs keeps its look, on a way as in the ring.
	local coat = who.coat or if sky ~= "clear" then sky else nil
	local row = { line = who.line, stuff = who.stuff, coat = coat, size = size, way = way, hearts = 9 }
	if not (Hold and Hold:Offer(player, row)) then
		Friends:Trust(player, who.line, 9)
		Friends:Join(
			player,
			{ line = who.line, stuff = who.stuff, coat = coat, way = way, start = size, tell = true }
		)
	end
end

function Wild:Marks(player: any): { any }
	return ctx:Section(player).marks
end

function Wild:Mark(player: any, way: string, x: number, z: number): boolean
	local marks = ctx:Section(player).marks
	if #marks >= Config.MARKS then
		return false
	end
	table.insert(marks, { way = way, land = Land:At(x, z), x = x, z = z, at = ctx:Exact() })
	ctx:Dirty(player, "marks")
	return true
end

-- It lies under a blanket for her: not due yet, or she has not been there on its day.
function Wild:Waits(player: any, key: string): boolean
	local m, p = find(key), byUser[player.UserId]
	return m ~= nil and p ~= nil and m.herd.guest ~= false and p.waits ~= nil and p.waits[m.line] ~= nil
end

function Wild:Unmark(player: any, mark: any)
	local marks = ctx:Section(player).marks
	local i = table.find(marks, mark)
	if i then
		table.remove(marks, i)
		ctx:Dirty(player, "marks")
	end
end

function Wild:Stats(): any
	local awake = 0
	for _, h in life.herds do
		awake += if h.awake then #h.list else 0
	end
	return { all = life.count, awake = awake, herds = #life.herds, ms = spent }
end

-- ─── Every tenth of a second ─────────────────────────────────────────────────────────

-- Where everybody is, from the mount or, on foot, from the body the engine moves.
local function look(p, now: number)
	local at = Mount:Where(p.player)
	local x, z, r
	if at then
		x, z, r = at.x, at.z, at.r
	else
		local body = p.player.Character
		local root = body and body:FindFirstChild("HumanoidRootPart")
		if not root then
			p.x = nil
			return
		end
		local place = root.CFrame
		x, z = place.X, place.Z
		r = math.atan2(-place.LookVector.X, -place.LookVector.Z)
	end
	local dt = now - p.at
	if p.x and dt > 0 and dt < 1 and math.abs(x - p.x) + math.abs(z - p.z) < 60 then
		local k = math.min(1, dt * 6)
		p.vx += ((x - p.x) / dt - p.vx) * k
		p.vz += ((z - p.z) / dt - p.vz) * k
	else
		p.vx, p.vz = 0, 0
	end
	p.x, p.z, p.r, p.at = x, z, r, now
	p.speed = math.sqrt(p.vx * p.vx + p.vz * p.vz)
	local lead = Mount:Lead(p.player)
	p.size = if lead then Big:Size(lead) else 0
	p.studs = Rules.SIZES[p.size + 1].studs
	p.pool = Big:Pool(p.player)
	-- Among sheep nobody sees a sheep: who is a cloud is let much nearer.
	p.unseen = if Mount.Noticed then Mount:Noticed(p.player) else 1
	p.busy = Mount:Busy(p.player) ~= nil
end

local rows = buffer.create(Config.CEILING * Herd.ROW)

local function stream(p)
	p.turn += 1
	local count = 0
	for _, h in life.herds do
		if not h.awake then
			continue
		end
		local wide = h.seen + h.r + 180
		if (h.x - p.x) ^ 2 + (h.z - p.z) ^ 2 > wide * wide then
			continue
		end
		for _, m in h.list do
			local seen = Config.SEEN[m.size + 1]
			if (m.x - p.x) ^ 2 + (m.z - p.z) ^ 2 > seen * seen or m.only and m.only ~= p.user then
				p.knows[m.id] = nil
			elseif m.tell > 0 or not p.knows[m.id] or (p.turn + m.id) % Config.IDLE == 0 then
				p.knows[m.id] = true
				Herd.write(rows, count * Herd.ROW, m.id, m.x, m.z, m.r, m.size, m.act)
				count += 1
			end
		end
	end
	if count > 0 then
		local data = buffer.create(count * Herd.ROW)
		buffer.copy(data, 0, rows, 0, count * Herd.ROW)
		ctx.Net:Stream(p.player, "Herd", data, Herd.ROW)
	end
end

local part = 0
local function step()
	local began = os.clock()
	local now = ctx:Exact()
	part = part % Config.PARTS + 1
	if part == 1 then
		table.clear(players)
		for _, p in byUser do
			look(p, now)
			if p.x then
				table.insert(players, p)
			end
		end
	end
	life:Step(now, Land:Hour(), players, part, Config.PARTS)
	if part == Config.PARTS then
		for _, p in players do
			stream(p)
		end
		for _, h in life.herds do
			if h.awake then
				for _, m in h.list do
					if m.tell > 0 then
						m.tell -= 1
					end
				end
			end
		end
	end
	spent += ((os.clock() - began) * 1000 - spent) * 0.05
end

-- Nobody vanishes before somebody's eyes.
local function watched(m): boolean
	local seen = Config.SEEN[m.size + 1]
	for _, p in players do
		if (p.x - m.x) ^ 2 + (p.z - m.z) ^ 2 < seen * seen and not (m.only and m.only ~= p.user) then
			return true
		end
	end
	return false
end

-- A kitten walks about on a hill, and it is none.
local function tickle()
	local now = ctx:Exact()
	for _, h in life.herds do
		local m = h.still and h.awake and h.list[1]
		if m and not m.held and not m.wake then
			local on, fx, fz = false, -math.sin(h.still), -math.cos(h.still)
			for _, p in players do
				local top = if p.size == 0 then Perches.top(Land, h.land, p.x, p.z) else nil
				on = on or top ~= nil and now > (m.rested or 0)
				local dx, dz = p.x - m.x, p.z - m.z
				local far = math.sqrt(dx * dx + dz * dz)
				if p.size < 2 and far < 1.3 * m.studs and dx * fx + dz * fz > 0.8 * far then
					m.peek = now + 1.5
				end
			end
			m.trod = if on then (m.trod or 0) + 0.5 else 0
			if m.trod > 5 then
				m.wake, m.trod, m.rested = now, 0, now + 50
			end
		end
	end
end

-- Once a second: who came for a while goes, a herd that lost one grows when nobody looks.
-- The first golden friend comes by herself (NUMBERS.md 19.4): when a great weather has run over somebody whose book has no look yet,
-- the nearest one that she lacks and could win now runs to her and asks. Once for each weather.
local function golden()
	local Friends = ctx:GetSystem("Friends")
	for _, p in players do
		local coat = if p.x then Land:WeatherAt(p.x, p.z) else "clear"
		if coat == "clear" then
			p.golden = nil
		elseif not p.golden and not p.busy then
			if next(Friends:Looks(p.player)) then
				p.golden = true
				continue
			end
			local most = if p.pool < Config.ASKS then 0 else Rules.sizeOf(p.pool)
			local best, near = nil, Config.GOLDEN ^ 2
			for _, h in life.herds do
				if
					h.awake
					and not Friends:Has(p.player, h.line)
					and not (h.guest and p.waits and p.waits[h.line])
				then
					for _, m in h.list do
						local d = (m.x - p.x) ^ 2 + (m.z - p.z) ^ 2
						if
							d < near
							and m.size <= most
							and not m.held
							and not m.way
							and not m.only
							and wears(m)
						then
							best, near = m, d
						end
					end
				end
			end
			if best then
				p.golden = true
				Notice.Begin(best, "come", p, ctx:Exact(), 40)
			end
		end
	end
end

local sweep = 0
local function tidy()
	sweep += 1
	golden()
	for _, p in players do
		if not p.gone then
			blankets:Step(p)
		end
	end
	local now = ctx:Exact()
	for i = #life.herds, 1, -1 do
		local h = life.herds[i]
		if not h.awake and (sweep + i) % 5 ~= 0 then
			continue
		end
		for j = #h.list, 1, -1 do
			local m = h.list[j]
			if m.dies and now > m.dies and not m.held and not watched(m) then
				Wild:Remove(m.key, "time")
			end
		end
		local lost = h.lost and h.lost[1]
		if lost and now > lost.at and life.count < Config.CEILING then
			local near = false
			for _, p in players do
				near = near or (p.x - h.homeX) ^ 2 + (p.z - h.homeZ) ^ 2 < (h.seen + h.r) ^ 2
			end
			if not near then
				table.remove(h.lost, 1)
				came(life:Add(h, lost.size))
			end
		end
	end
end

function Wild:Herd(set): { string }
	local land = Lands.ById[Land:At(set.x, set.z)]
	local herd = life:Herd({
		line = set.line,
		stuff = set.stuff or land.stuff,
		land = land.id,
		x = set.x,
		z = set.z,
		r = set.r,
		from = set.from,
		till = set.till,
		alone = set.life ~= nil,
		guest = set.guest,
		still = set.still,
	})
	herd.lost = {}
	local keys = {}
	for size, count in set.n do
		for _ = 1, count do
			if life.count < Config.CEILING then
				local m = life:Add(herd, size - 1, { dies = set.life and ctx:Exact() + set.life })
				table.insert(keys, m.key)
			end
		end
	end
	return keys
end

local function settle()
	for _, land in Lands.List do
		for _, set in if Lands.open(land.id) then Herds[land.id] else {} do -- nobody lives in a land that is still folded up
			local here = table.clone(set)
			here.x, here.z = land.x + set.x, land.z + set.z
			local mound = if set.n[4] > 0 then Perches.mound(land.id) else nil
			if mound and mound.line == set.line and mound.x == here.x and mound.z == here.z then
				here.still = mound.r
			end
			Wild:Herd(here)
		end
	end
end

-- ─── Guests ──────────────────────────────────────────────────────────────────────────

local hours: { [string]: { number } } = {} -- [family] = when it is awake at home
for _, sets in Herds do
	for _, set in sets do
		hours[set.line] = hours[set.line] or { set.from, set.till }
	end
end

-- The open places in a land for whoever visits it, the same on every server: level, dry, and nobody else's.
local function places(land): { any }
	local found, r = {}, Config.GUESTS.r
	for turn = 1, 200 do
		local a, d = turn * 2.4, 150 + turn * 97 % 380
		local x, z = land.x + math.sin(a) * d, land.z + math.cos(a) * d
		local fine = good(x, z, land.id)
		for side = 0, 7 do
			local b = side * math.pi / 4
			fine = fine and good(x + math.sin(b) * r, z + math.cos(b) * r, land.id)
		end
		for _, set in if fine then Herds[land.id] else {} do
			fine = fine and (set.x + land.x - x) ^ 2 + (set.z + land.z - z) ^ 2 > (set.r + r) ^ 2
		end
		for _, other in if fine then found else {} do
			fine = fine and (other.x - x) ^ 2 + (other.z - z) ^ 2 > (3 * r) ^ 2
		end
		if fine then
			table.insert(found, { x = x, z = z })
			if #found == Config.GUESTS.places then
				break
			end
		end
	end
	return found
end

-- Every morning six families come and as many go, each when nobody looks (tidy).
local today = -1
local free: { [string]: { any } } = {}
local function welcome()
	local day = Calendar.day(ctx:Now())
	if day == today then
		return
	end
	today = day
	local here = {}
	for _, h in life.herds do
		if h.guest and not h.leaves then
			if Calendar.visits(day, h.line) == h.land then
				here[h.line] = true
			else
				h.leaves, h.lost = true, {}
				for _, m in h.list do
					m.dies = 0
				end
			end
		end
	end
	for _, land in Lands.List do
		if not Lands.open(land.id) then
			continue
		end
		free[land.id] = free[land.id] or places(land)
		local list = free[land.id]
		for slot, line in Calendar.guests(day, land.id) do
			if not here[line] and #list > 0 then
				-- Another place every time; where somebody already is, the next one.
				local _, first = Calendar.visits(day, line)
				local at, turn = list[1], (first or day) + slot
				for step = 0, #list - 1 do
					local one = list[(turn + step) % #list + 1]
					local taken = false
					for _, h in life.herds do
						taken = taken
							or h.guest
								and not h.leaves
								and (h.homeX - one.x) ^ 2 + (h.homeZ - one.z) ^ 2 < 1
					end
					if not taken then
						at = one
						break
					end
				end
				-- Who creeps out early is up all day: she may come at any hour of its day.
				local open = if Calendar.creeps(line) then { 0, 24 } else hours[line] or { 0, 24 }
				Wild:Herd({
					line = line,
					x = at.x,
					z = at.z,
					r = Config.GUESTS.r,
					n = Config.GUESTS.n,
					from = open[1],
					till = open[2],
					guest = first or day,
				})
			end
		end
	end
end

function Wild.Init(context)
	ctx = context
	Big, Land, Mount = ctx:GetSystem("Big"), ctx:GetSystem("Land"), ctx:GetSystem("Mount")
	table.clear(ways)
	table.clear(met)
	table.clear(byUser)
	table.clear(players)
	part, spent = 0, 0
	clearing = Glade.new(Land, good)
	life = Life.new({
		rng = ctx.Rng,
		Height = function(x, z)
			return Land:Height(x, z)
		end,
		Good = good,
		Blocks = blocks,
		Glades = clearing,
		Perches = function(h)
			return Perches.of(Land, {
				line = h.line,
				land = h.land,
				homeX = h.homeX,
				homeZ = h.homeZ,
				r = h.r,
				guest = h.guest,
				own = h.own,
				alone = h.alone,
				good = function(x, z)
					return good(x, z, h.land, h.habit.swims)
				end,
			})
		end,
		Thunder = function(land)
			return Land:Weather(land) == "thunder"
		end,
		-- A roof that somebody has shrunk or carries about holds nobody.
		Gone = function(key)
			local thing = Land:Thing(key)
			return not thing or thing.natural and Big:Size(key) ~= thing.natural or false
		end,
		Dark = function(x, z)
			return Land:WeatherAt(x, z) == "shadow"
		end,
	})
	settle()
	today = -1
	table.clear(free)
	welcome()
	Big:RegisterKind("w", {
		Look = function(key)
			local m = find(key)
			if m then
				-- Lights are taken out of one that sleeps, or in a fight (Big:Shake). Nobody makes them smaller by looking.
				local calm = not m.held and m.herd.asleep
				return { natural = m.natural, cap = 3, owner = false, may = calm, x = m.x, z = m.z }
			end
			return nil
		end,
	})
	ctx.Bus:Subscribe("Big.Sized", function(_, sized)
		local m = find(sized.key)
		if m then
			life:Size(m, sized.size)
		end
	end)
	local Friends = ctx:GetSystem("Friends")
	ctx.Net:Handle("Who", function(player, args)
		local found = {}
		for _, id in args.ids do
			local m = life:Get(id)
			if m and (not m.only or m.only == player.UserId) then
				-- Out from under the cloud: whoever has none of its family yet sees a bit of cloud on its head.
				local under = m.herd.guest and not Lands.open(Lines.ById[m.line].world)
				local cloud = under and not Friends:Has(player, m.line) or nil
				table.insert(found, {
					id = m.id,
					line = m.line,
					stuff = m.stuff,
					coat = m.coat,
					way = m.way,
					cloud = cloud,
					guest = if m.herd.guest then true else nil,
				})
			end
		end
		return { rows = found }
	end)
	ctx:Every(1 / (Config.RATE * Config.PARTS), step)
	ctx:Every(1, tidy)
	ctx:Every(0.5, tickle)
	for _, land in Lands.List do
		local mound = Lands.open(land.id) and Perches.mound(land.id)
		if mound then
			Land:RegisterTop("mound_" .. land.id, function(x, z)
				return Perches.top(Land, land.id, x, z)
			end, mound.x, mound.z, mound.reach)
		end
	end
	ctx:Every(60, welcome)
	lost = LostBaby.new({
		ctx = ctx,
		Wild = Wild,
		Big = Big,
		Land = Land,
		Mount = Mount,
		Friends = Friends,
	})
	blankets = Blankets.new({
		ctx = ctx,
		Friends = Friends,
		Notice = Notice,
		herds = function()
			return life.herds
		end,
		glades = function(h)
			h.glades = h.glades or clearing(h.homeX, h.homeZ, h.r, h.land, h.habit.swims)
			return h.glades
		end,
	})
	bowl = Bowl.new({
		ctx = ctx,
		Wild = Wild,
		Big = Big,
		Mount = Mount,
		Friends = Friends,
		Home = function()
			return ctx:GetSystem("Home")
		end,
	})
	ctx:Every(1, function()
		bowl:Step()
	end)
	ctx.Net:Handle("Bowl", function(player, args)
		local why = bowl:Put(player, args.lights)
		if why then
			ctx:Fail(why)
		end
		return {}
	end)
	Wild:RegisterWay("lostBaby", function()
		lost:Look()
	end)
	ctx:Every(0.5, function()
		lost:Step(ctx:Exact())
	end)
	ctx:Every(Config.WAYS, function()
		local now = ctx:Exact()
		for _, fn in ways do
			fn(now)
		end
	end)
end

function Wild.PlayerAdded(player, info)
	byUser[player.UserId] = {
		user = player.UserId,
		player = player,
		came = ctx:Now(),
		knows = {},
		turn = 0,
		at = 0,
		x = nil,
		z = 0,
		r = 0,
		vx = 0,
		vz = 0,
		speed = 0,
		size = 0,
		studs = 2,
		pool = 1,
		unseen = 1,
		busy = false,
	}
	bowl:Came(player, info and info.lastSeen)
end

function Wild.PlayerRemoving(player)
	bowl:Left(player)
	local p = byUser[player.UserId]
	if p then
		p.gone = true
		byUser[player.UserId] = nil
	end
	for i = #life.herds, 1, -1 do -- who came only for him goes with him
		local m = life.herds[i].list[1]
		if m and m.only == player.UserId then
			Wild:Remove(m.key, "left")
		end
	end
end

return Wild

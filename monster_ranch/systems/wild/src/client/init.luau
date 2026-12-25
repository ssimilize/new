--[[
	Wild, client: the herds as one sees them. The server says ten times a second where who is and what it does (shared/Herd); Track
	makes a way of it, the largest in the picture are critters (Body), all others a few balls (Far).

	Get it with ctx:Get("Wild").

	API
	  Wild:Row(key) -> row | nil        { key, id, line, stuff, coat, size, studs, x, y, z, r, act = name, way = false | id }
	  Wild:Near(position, reach) -> { row }      the nearest first
	  Wild:Body(key) -> critter | nil   while it is held (a fight, somebody's hands) whoever holds it moves it; it always gets one then
	  Wild:At(key) -> CFrame | nil      where its feet stand
	  Wild:Bulks(x, z, reach) -> { { key, x, z, r } }      the round feet of the houses and hills that stand on the ground here: whoever
	                                    is smaller slides off them (mount)
	  Wild:Veil(id, fn(row) -> boolean | nil)      while fn says true this one is not shown here, neither as a body nor as a shape: its
	                                    row lives on. row = { key, x, y, z, studs, size, act }; nil = over. One that is held keeps its body
	                                    (Wild:Body), whoever holds it may move that
	  Wild:Soon(x, z, seconds?)         she will be there in a moment (a film, a flight): the bodies of the herds round this place are
	                                    made first, the nearest before all others. Ends by itself when she is there, or after 90 s
	  Wild:Meets() -> key | nil, whole  whom she is about to meet (Nearing); whole = its bodies of all four sizes are here
	  Wild:Wear(critter, stuff) -> off(shake?)      the piece that says "wild" on a critter of your own (Mark): the other one in a ring,
	                                    whoever sits on her lap. off() = away, off(true) = it has become a friend and shakes it off
	  Wild:Stats() -> { all, bodies, shapes, leaves, aloft, pictures, scarves, ms }      leaves = so many still sleep under
	                                    a leaf, without a body; aloft = so many hang, float or look out of a pocket (Perch)
	Cues
	  Bowed { key, id, line, stuff, size }      this one asks YOU to play        Rested { key }      it has given up asking
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lands = require(ReplicatedStorage.Content.Lands)
local Air = require(ReplicatedStorage.Systems.Land.Air)
local Sizes = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Wild.Config)
local Habits = require(ReplicatedStorage.Systems.Wild.Habits)
local Herd = require(ReplicatedStorage.Systems.Wild.Herd)
local Perches = require(ReplicatedStorage.Systems.Wild.Perches)
local Blanket = require(script.Blanket)
local Body = require(script.Body)
local Bowl = require(script.Bowl)
local Far = require(script.Far)
local Mark = require(script.Mark)
local Nearing = require(script.Nearing)
local Perch = require(script.Perch)
local Track = require(script.Track)
local Tuft = require(script.Tuft)

local Wild = { Name = "Wild", Dependencies = { "Big", "Land" } }

local ctx: any
local Land: any
local far: any
local blanket: any
local tuft: any
local marks: any
local perch: any
local nearing: any
local meets: any -- the row she is about to meet
local whole = false -- are its four bodies here?
local soon: any -- { x, z, till }: where she will be in a moment
local veils: { [string]: (any) -> boolean } = {}
local rows: { [number]: any } = {}
local list: { any } = {}
local bodies = 0
local spent = 0
local newest = 0 -- server time of the last packet about anybody
local asked: { [number]: number } = {} -- [id] = when the server was asked who that is

local SILENT = 2.5 -- seconds without a word while others are told: it is far away
local STILL = 9 -- seconds without a word about anybody. Before that the server only stutters, and nobody vanishes for it
local BOWS = 46 -- studs: so far one can be asked to play
local HELD, BOW = Herd.CODE.held, Herd.CODE.bow
local BARE = 24 -- pixels: larger than this nobody may see a mere shape; it sits under a leaf until its body is there
local CLOSE = 150 -- studs: nearer than this neither, however small, nor who gets no body at all because there are too many
local BULK = 0.38 -- of its height: so wide is a large one where it stands
local ACTS = Herd.ACTS
local atan2, max, clamp, exp = math.atan2, math.max, math.clamp, math.exp

local function find(key: any): any
	local id = if type(key) == "string" then tonumber(string.match(key, "^w_(%d+)$")) else nil
	local row = id and rows[id]
	return if row and row.line then row else nil
end

local function face(row): any
	return {
		key = row.key,
		id = row.id,
		line = row.line,
		stuff = row.stuff,
		coat = row.coat or row.sky,
		way = row.way,
		size = row.size,
		studs = row.studs,
		x = row.x,
		y = row.y,
		z = row.z,
		r = row.r,
		act = ACTS[row.act].name,
	}
end

function Wild:Row(key: string): any
	local row = find(key)
	return row and face(row)
end

function Wild:At(key: string): CFrame?
	local row = find(key)
	return row and (row.at or CFrame.new(row.x, row.y, row.z) * CFrame.Angles(0, row.r, 0))
end

function Wild:Body(key: string): any
	local row = find(key)
	return row and row.body and row.body.shown and row.body.critter or nil
end

function Wild:Near(at: Vector3, reach: number): { any }
	local found = {}
	for _, row in list do
		local d = (row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2
		if row.line and not row.hidden and d < reach * reach then
			table.insert(found, { d, row })
		end
	end
	table.sort(found, function(a, b)
		return a[1] < b[1]
	end)
	for i, one in found do
		found[i] = face(one[2])
	end
	return found
end

local bulks: { any } = {}
function Wild:Bulks(x: number, z: number, reach: number): { any }
	local n = 0
	for _, row in list do
		if row.size >= 2 and row.line and row.act ~= HELD and not row.hidden and not row.veiled then
			local r = BULK * row.studs
			local far = reach + r
			if
				(row.x - x) ^ 2 + (row.z - z) ^ 2 < far * far
				and not row.aloft
				and not (row.size == 3 and perch:Under(row))
			then
				n += 1
				local one = bulks[n] or {}
				bulks[n] = one
				one.key, one.x, one.z, one.r = row.key, row.x, row.z, r
			end
		end
	end
	for i = #bulks, n + 1, -1 do
		bulks[i] = nil
	end
	return bulks -- the same table every time: read it at once
end

function Wild:Veil(id: string, fn: ((any) -> boolean)?)
	veils[id] = fn :: any
end

function Wild:Soon(x: number, z: number, seconds: number?)
	soon = { x = x, z = z, till = ctx:Now() + (seconds or 90) }
end

function Wild:Wear(critter: any, stuff: string?): (boolean?) -> ()
	return marks:Put(critter, stuff)
end

function Wild:Meets(): (string?, boolean)
	return meets and meets.key, whole
end

function Wild:Stats(): any
	local shapes = 0
	for _, row in list do
		shapes += if row.shape then 1 else 0
	end
	local up = perch:Stats()
	local worn, flying = marks:Count()
	return {
		all = #list,
		bodies = bodies,
		shapes = shapes,
		leaves = tuft:Count(),
		marks = worn, -- so many wear the piece that says they are wild; flying = so many have just been shaken off
		flying = flying,
		aloft = up.aloft,
		pictures = up.pictures,
		scarves = up.scarves,
		ms = spent,
	}
end

-- ─── Who is there ────────────────────────────────────────────────────────────────────

local function drop(row, joined: boolean?)
	if row.body then
		row.body:Destroy(joined)
		row.body = nil
		bodies -= 1
	end
	far:Hide(row)
	tuft:Hide(row)
	perch:Hide(row)
	if row.bowed then
		row.bowed = false
		ctx.Cue:Publish("Rested", { key = row.key })
	end
	rows[row.id], asked[row.id] = nil, nil
	if row == meets then
		meets, whole = nil, false
	end
	local i = table.find(list, row)
	if i then
		list[i] = list[#list]
		list[#list] = nil
	end
end

-- Whoever stands nearest to it.
local function viewer(row): (Vector3?, any)
	local best, near, who = nil, math.huge, nil
	for _, player in Players:GetPlayers() do
		local body = player.Character
		local root = body and body.PrimaryPart
		if root then
			local at = root.Position
			local d = (at.X - row.x) ^ 2 + (at.Z - row.z) ^ 2
			if d < near then
				best, near, who = at + Vector3.new(0, 1.5, 0), d, player
			end
		end
	end
	return best, who
end

local function told(data: buffer, at: number)
	newest = max(newest, at)
	for from = 0, buffer.len(data) - Herd.ROW, Herd.ROW do
		local id, x, z, r, size, act = Herd.read(data, from)
		local row = rows[id]
		if not row then
			row = {
				id = id,
				key = "w_" .. id,
				size = size,
				studs = Herd.studs(id, size),
				track = Track.new(),
				x = x,
				y = 0,
				z = z,
				r = r,
				act = act,
				slope = 0,
				pixels = 0,
				away = 1e9,
			}
			row.sees = function()
				return (viewer(row))
			end
			rows[id] = row
			table.insert(list, row)
		end
		if not ACTS[act] then
			act = 1
		end
		row.track:Told(at, x, z, r, act, ACTS[act].moves == true)
		if row.size ~= size then
			row.size, row.studs = size, Herd.studs(id, size)
			if row.body then
				row.body:Size()
			end
		end
	end
end

local function ask()
	local now = ctx:Now()
	local ids = {}
	for _, row in list do
		if not row.line and now - (asked[row.id] or 0) > 2 and #ids < 40 then
			asked[row.id] = now
			table.insert(ids, row.id)
		end
	end
	if #ids == 0 then
		return
	end
	task.spawn(function()
		local ok, answer = ctx.Net:Request("Who", { ids = ids })
		for _, id in ids do
			asked[id] = if ok then nil else asked[id]
		end
		for _, one in if ok then answer.rows else {} do
			local row = rows[one.id]
			if row then
				row.line, row.stuff, row.coat, row.way = one.line, one.stuff, one.coat, one.way
				row.cloud, row.guest = one.cloud, one.guest
				row.swims = Habits[one.line].swims
			end
		end
	end)
end

-- ─── The weather on them ──────────────────────────────────────────────────────────────

-- A great weather dresses the wild ones: its front runs over the land, and whoever it has passed wears it, one after the other. Both
-- sides work it out from the front (Land:WeatherAt), nothing is sent. In a fight or in somebody's hands it stays as it was.
local skies: { [string]: string } = {}
local function dress()
	local now = ctx:Now()
	table.clear(skies)
	for _, row in list do
		if row.line and not row.coat and row.act ~= HELD then
			-- One look at the weather of a land for all who are in it. Its front is asked for only by who has not got its look yet.
			local land = Lands.at(row.x, row.z)
			local sky = skies[land]
			if not sky then
				sky = Land:Weather(land)
				skies[land] = sky
			end
			if sky ~= "clear" and sky ~= row.sky then
				sky = Land:WeatherAt(row.x, row.z)
			end
			local want = if sky ~= "clear" then sky else nil
			if want == row.sky then
				row.turns = nil
			elseif not row.turns and row.body then
				row.turns = now + (row.id * 0.37 % 1) * 0.3
			elseif not row.body or now >= row.turns then
				row.sky, row.turns = want, nil
				if row.body then
					row.body:Coat(want)
				end
			end
		end
	end
end

-- What is coming is painted before it is here: the weather of this land, also ten seconds ahead.
local ahead: { [string]: number } = {}
local function paint()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local land, now = Lands.at(camera.CFrame.Position.X, camera.CFrame.Position.Z), ctx:Now()
	-- Only one can be painted at a time: the one that is here, else the one that comes.
	local coat = Land:Weather(land)
	if coat == "clear" then
		coat = Air.weather(land, now + 12)
	end
	if coat ~= "clear" and now > (ahead[coat] or 0) then
		ahead[coat] = now + 60
		ctx.Critters.Ahead(coat, 20)
	end
end

-- ─── Who gets a body ─────────────────────────────────────────────────────────────────

local wanted: { any } = {} -- who gets a body next

-- A body costs about 10 ms: one in a frame and never two in a row (engine measured 22 ms when a herd woke).
-- On a weak phone it is six times that: three a second there, but whoever is right before her never waits (the leaf covers the others).
local made = 0 -- when the last one was made
local PAUSE, BESIDE = 0.3, 40
local function embody()
	local row, now = wanted[1], ctx:Now()
	if
		row
		and ctx.Prefs.Quality() <= 1
		and now - made < PAUSE
		and now >= made
		and (row.away or 0) > BESIDE
	then
		return
	end
	table.remove(wanted, 1)
	if row and not row.body and rows[row.id] == row then
		made = now
		bodies += 1
		row.body = Body.new(ctx, row, marks)
		row.calm = false
	end
end

-- Where she will be in a moment: the bodies of whoever lives there, the nearest first. Asked again, one that is ready stays.
local AHEAD = 8
local function prepare()
	if not soon then
		return
	end
	local body = ctx.Player.Character
	local root = body and body.PrimaryPart
	local here = root and (root.Position.X - soon.x) ^ 2 + (root.Position.Z - soon.z) ^ 2 < 40 ^ 2
	local camera = Workspace.CurrentCamera
	local seen = camera
		and (camera.CFrame.Position - Vector3.new(soon.x, camera.CFrame.Position.Y, soon.z)).Magnitude
			< 60
	if ctx:Now() > soon.till or (here and seen) then
		soon = nil
		return
	end
	local near = {}
	for _, row in list do
		if row.line then
			table.insert(near, { (row.x - soon.x) ^ 2 + (row.z - soon.z) ^ 2 - row.studs ^ 2, row })
		end
	end
	table.sort(near, function(a, b)
		return a[1] < b[1]
	end)
	local done, count = {}, 0
	for _, one in near do
		local row = one[2]
		local name = row.line .. row.size .. row.stuff
		if not done[name] and count < AHEAD then
			done[name] = true
			count += 1
			ctx.Critters.Preload(row.line, row.size + 1, row.stuff)
		end
	end
end

local function rank()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local place = camera.CFrame
	local eye, look = place.Position, place.LookVector
	local focal = camera.ViewportSize.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2)
	local now = ctx:Now()
	for i = #list, 1, -1 do
		local row = list[i]
		if newest - row.track.last > SILENT or now - row.track.last > STILL then
			drop(row)
			continue
		end
		local high = if row.aloft and row.at then row.at.Position.Y else row.y
		local to = Vector3.new(row.x, high + row.studs / 2, row.z) - eye
		local away = to.Magnitude
		local pixels = row.studs * focal / max(1, away - row.studs * 0.5)
		local behind = away > row.studs * 2 and to:Dot(look) < -row.studs
		if behind then
			pixels *= 0.3 -- one may turn round
		end
		row.behind = behind
		row.veiled = false
		for _, fn in veils do
			row.veiled = row.veiled or fn(row)
		end
		-- Whoever holds one shows it itself: it keeps its place in the line for a body, but neither a shape nor a leaf stands about.
		if row.act == HELD then
			pixels += 1e5
		elseif row.veiled then
			pixels = 0
		end
		row.pixels, row.away = pixels, away
		row.calm = false
	end
	table.sort(list, function(a, b)
		if a.pixels == b.pixels then
			return a.id < b.id
		end
		return a.pixels > b.pixels
	end)
	local most = Config.BODIES[clamp(ctx.Prefs.Quality(), 1, 3)]
	for _, critter in ctx.Critters.List() do
		if not critter.wildHome and not critter.portrait then
			most -= 1
		end
	end
	table.clear(wanted)
	for i, row in list do
		local body = row.body
		row.due = i <= most and row.pixels > Config.TINY
		if body then
			if row ~= meets and (i > most + 4 or row.pixels < Config.TINY * 0.7) then
				body:Destroy()
				row.body = nil
				bodies -= 1
			end
		elseif
			row.line
			and #wanted < 2
			and i <= most
			and bodies + #wanted < most
			and row.pixels > Config.TINY
		then
			table.insert(wanted, row)
		end
	end
	-- Whom she meets is the first to get a critter, however small it still is in the picture, or hidden behind her.
	if meets and meets.line and not meets.body and rows[meets.id] == meets and wanted[1] ~= meets then
		table.insert(wanted, 1, meets)
	end
end

-- ─── Every picture ───────────────────────────────────────────────────────────────────

-- The ground under it, and how much it leans along the slope.
local function stand(row, dt: number, moved: boolean)
	if not moved and row.stands then
		return
	end
	local x, z = row.x, row.z
	-- Whoever lies under the grass of a hill does not lie on it.
	local y = if row.size == 3 and perch:Under(row) then Land:Floor(x, z) else Land:Height(x, z)
	local slope = 0
	if row.swims and y < 0 then
		y = max(y, -0.3 * row.studs) -- it swims: what is over the water is its back and head
	elseif row.pixels > 24 then
		local reach = 0.4 * row.studs
		local sx, sz = -math.sin(row.r) * reach, -math.cos(row.r) * reach
		local ahead, behind = Land:Height(x + sx, z + sz), Land:Height(x - sx, z - sz)
		slope = clamp(atan2(ahead - behind, 2 * reach) * 0.8, -0.45, 0.45)
	end
	if not row.stands then
		row.y, row.slope = y, slope
	else
		local k = 1 - exp(-dt * 12)
		row.y += (y - row.y) * k
		row.slope += (slope - row.slope) * k
	end
	row.stands = math.abs(y - row.y) < 0.02 and math.abs(slope - row.slope) < 0.005 or nil
	if row.stands then
		row.y = y
	end
end

local function bows(row)
	local on = row.act == BOW
	if on and not row.bowed and not row.tuft then -- under its leaf it asks nobody
		local _, who = viewer(row)
		local root = who == ctx.Player and ctx.Player.Character.PrimaryPart
		if
			root
			and (root.Position.X - row.x) ^ 2 + (root.Position.Z - row.z) ^ 2 < (BOWS + 2 * row.studs) ^ 2
		then
			row.bowed = true
			ctx.Cue:Publish(
				"Bowed",
				{ key = row.key, id = row.id, line = row.line, stuff = row.stuff, size = row.size }
			)
		end
	elseif not on and row.bowed then
		row.bowed = false
		ctx.Cue:Publish("Rested", { key = row.key })
	end
end

-- The one she may fight next: its bodies come right after her own, before those of every herd, so that no egg steps into the ring.
-- Whom she walks or looks towards, asleep or awake (Nearing), from four seconds of her run away.
local function foe()
	local Ring, Mount = ctx:Get("Ring"), ctx:Get("Mount")
	if Ring and Ring.Fight and Ring:Fight() ~= nil then
		nearing:Forget()
		meets, whole = nil, false
		return -- the ring has its own rival ready
	end
	local camera = Workspace.CurrentCamera
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	local from = if root then root.Position elseif camera then camera.CFrame.Position else nil
	if not from then
		return
	end
	local eye = if camera then camera.CFrame.LookVector else Vector3.zAxis
	local size = if Mount and Mount.Size then Mount:Size() else 1
	meets = nearing:Pick(list, {
		x = from.X,
		z = from.Z,
		run = Sizes.SIZES[size + 1].speed,
		eyeX = eye.X,
		eyeZ = eye.Z,
	}, ctx:Now())
	if meets then
		whole = ctx.Critters.Foe(meets.line, meets.stuff, meets.size + 1)
	else
		whole = false
		ctx.Critters.Foe(nil)
	end
end

local function calm(row, moved: boolean): boolean
	return not moved and row.stands and not row.body and not row.guest and not row.aloft and row.act ~= BOW
end

local function step(dt: number)
	local began = os.clock()
	local now = ctx:Now()
	for _, row in list do
		local x, z, r, act, speed, turn = row.track:At(now)
		local moved = x ~= row.x or z ~= row.z
		if row.calm and not moved and r == row.r and act == row.act then
			continue -- far away and standing: nothing to do until it moves or `rank` has looked again
		end
		row.calm = false
		row.x, row.z, row.r, row.act = x, z, r, act
		if not row.line then
			continue
		end
		row.hidden = row.guest and act ~= HELD and blanket:Hides(row.line)
		if row.hidden or row.veiled then
			far:Hide(row)
			tuft:Hide(row)
			perch:Hide(row)
			if row.body and (row.hidden or act ~= HELD) then
				row.body:Hide(true)
			end
			if row.hidden then
				continue
			end
		end
		local ox, oz, orient, haste
		if row.guest then
			ox, oz, orient, haste = blanket:Out(row, now)
		end
		if ox then
			x, z, r, act, speed, turn = ox, oz, orient, Herd.CODE.run, haste, 0
			row.stands = nil
			local wasX, wasZ = row.x, row.z
			row.x, row.z = x, z
			stand(row, dt, true)
			row.x, row.z = wasX, wasZ
		else
			stand(row, dt, moved)
		end
		bows(row)
		if row.veiled and act ~= HELD then
			continue
		end
		if act == HELD then
			perch:Hide(row) -- string, button and flowers do not stay behind when somebody has it in a ring
		end
		-- Not on the ground: it hangs, floats, flies or looks out of a pocket.
		local place = if act ~= HELD and not ox
			then perch:Pose(row, x, row.y, z, r, act, speed, now, dt)
			else nil
		local y = if place then place.Position.Y else row.y
		row.at = place or CFrame.new(x, y, z) * CFrame.Angles(0, r, 0)
		local body = row.body
		if body then
			body:Hide(false)
			if act == HELD then
				body:Take()
			else
				body:Back()
			end
			-- Under its grass it sneezes lying: standing up it would burst its hill.
			local does = if act == Herd.CODE.sneeze
					and row.size == 3
					and perch:Under(row)
				then Herd.CODE.lie
				else act
			body:Step(now, x, y, z, r, does, speed, turn, row.slope, place)
			if does ~= act and perch:Sneezed(now) then
				body.critter:Squash(0.3)
			end
		end
		if row.veiled then
			continue -- held: its body belongs to whoever shows it
		elseif body and body.shown and body.critter.level ~= "off" then
			far:Hide(row)
			if row.tuft then
				tuft:Lift(row, now)
				body.critter:Squash(0.3)
			end
			row.seen = true
		elseif body and body.shown and row.behind then
			tuft:Hide(row) -- it only rests, nobody sees it: else a leaf would fly off everybody when she turns round
			far:Hide(row)
		elseif act ~= HELD and (row.away < CLOSE or row.pixels > (if row.tuft then 0.7 * BARE else BARE)) then
			far:Hide(row)
			row.seen = true
			tuft:Show(row, x, y, z, r, speed, now)
		elseif row.pixels > 3 then
			tuft:Hide(row)
			row.calm = far:Show(row, x, y, z, r, act, speed, now) and calm(row, moved)
		else
			far:Hide(row)
			tuft:Hide(row)
			row.calm = calm(row, moved)
		end
	end
	marks:Step(dt)
	tuft:Step(now)
	perch:Step(list, now)
	far:Flush()
	spent += ((os.clock() - began) * 1000 - spent) * 0.05
end

function Wild.Init(context)
	ctx = context
	Land = ctx:Get("Land")
	table.clear(rows)
	table.clear(list)
	table.clear(asked)
	table.clear(wanted)
	table.clear(ahead)
	bodies, newest = 0, 0
	far = Far.new(ctx)
	Bowl.start(ctx)
	table.clear(veils)
	blanket = Blanket.start(ctx)
	tuft, soon, marks = Tuft.new(ctx), nil, Mark.new(ctx)
	nearing, meets, whole = Nearing.new(), nil, false
	perch = Perch.new(ctx, Land)
	for _, land in Lands.List do
		local mound = Lands.open(land.id) and Perches.mound(land.id)
		if mound then
			Land:RegisterTop("mound_" .. land.id, function(x, z)
				return Perches.top(Land, land.id, x, z)
			end, mound.x, mound.z, mound.reach)
		end
	end
	ctx.Net:On("Herd", told)
	ctx.Net:On("Gone", function(gone)
		for _, id in gone.ids do
			if rows[id] then
				drop(rows[id], gone.joined)
			end
		end
	end)
	ctx:OnStep(rank, { hz = 5, name = "rank" })
	ctx:OnStep(prepare, { hz = 1, name = "prepare" })
	ctx:OnStep(embody, { hz = 10, name = "embody" })
	ctx:OnStep(ask, { hz = 4, name = "ask" })
	ctx:OnStep(dress, { hz = 10, name = "dress" })
	ctx:OnStep(paint, { hz = 1, name = "paint" })
	ctx:OnStep(foe, { hz = 3, name = "foe" })
	ctx:OnStep(step, { name = "step" })
	ctx.Bin:Add(function()
		for i = #list, 1, -1 do
			local row = list[i]
			if row.body then
				row.body:Destroy()
			end
			list[i] = nil
		end
	end)
end

return Wild

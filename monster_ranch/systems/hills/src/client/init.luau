--[[
	Hills, client: the old ones asleep as landscape, and the one that is awake.

	API
	  Hills:Awake() -> any             the row awake (global.Hills.awake), or nil
	  Hills:Where() -> Vector3 | nil   where it is just now
	  Hills:Bed(key) -> bed | nil      it as it lies there (Bed): .root, .body, .form, .At(x, z, up)
	  Hills:Moods(name, fn | nil)      fn(key, now, dt) -> nil | { up, nod, look, roll, ear = { left, right }, paw1, paw2, face }: added to how it
	                                   sleeps (Bed:Pose), face instead of its own; asked only for those near enough to breathe
	  Hills:Pull(on)                   somebody holds or lets go: hud's button, a key, a finger on the meadow

	Everybody who holds while it laughs has a ribbon in his hand in the same frame; the server counts the seconds. Where it itches one
	only has to be there with the right body; a tap scratches harder. No word, no arrow: fur that stands up, a laugh, a ribbon.
]]

local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Touch = require(Players.LocalPlayer.PlayerScripts.Core.UI.Touch)
local Shared = game:GetService("ReplicatedStorage").Systems.Hills
local Clock = require(Shared.Clock)
local Config = require(Shared.Config)
local Cords = require(Shared.Cords)
local Calendar = require(game:GetService("ReplicatedStorage").Content.Calendar)
local Hearts = require(game:GetService("ReplicatedStorage").Content.Hearts)
local Event = require(Shared.Event)
local Lie = require(Shared.Lie)
local Round = require(Shared.Round)
local Actor = require(script.Actor)
local Bed = require(script.Bed)
local Cave = require(script.Cave)
local Chord = require(script.Chord)
local Cord = require(script.Cord)
local Doodle = require(script.Doodle)
local Fellow = require(script.Fellow)
local Gulp = require(script.Gulp)
local Worlds = require(game:GetService("ReplicatedStorage").Content.Worlds)
local Paws = require(script.Paws)
local Pillar = require(script.Pillar)
local Rounder = require(script.Rounder)
local Omen = require(script.Omen)

local Hills = {
	Name = "Hills",
	Asks = 0.25, -- seconds between two looks into the store; labs/hollow/bench sets 0
	Dependencies = { "Big", "Land" },
	OptionalDependencies = { "Dew", "Friends", "Mount", "Story", "Hud" },
}

local FAR, NEAR = 1700, 700 -- a bed is there; it breathes thirty times a second
local KEYS = { Enum.KeyCode.E, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonR2 }

local ctx: any
local beds: { [string]: any } = {}
local moods: { [string]: any } = {} -- what other systems add to how one sleeps
local actor: any = nil
local pillar: any = nil
local place: Vector3? = nil -- where it is, also when it is too far away for a body
local wanted: number? = nil
local cave: any = nil
local omen: any
local chords: { any } = {}
local cords: { any } = {}
local turned: any = nil -- { at, since }: the pulled wonder towards which my light has flown
-- What I know, asked for four times a second (`ask`).
local known: any = { at = -math.huge, hills = {}, chords = {}, cords = {}, waits = {}, next = 0, free = 0 }
local holding, sent, tapped = false, 0, 0
local keys = false -- E, X and R2 are mine: while one pulls, no prompt, power or nudge hears them

function Hills:Awake(): any
	return ctx.Store:Get("global.Hills.awake") or nil
end

function Hills:Bed(key: string): any
	return beds[key]
end

function Hills:Moods(name: string, fn: any)
	moods[name] = fn
end

-- For the scenes of preview/.
function Hills:Actor(): any
	return actor
end

function Hills:Where(): Vector3?
	return if actor then actor:Where() else place
end

-- ─── My hand ─────────────────────────────────────────────────────────────────────────

local function me(): Vector3?
	local Mount = ctx:Get("Mount")
	local at = Mount and Mount:Place()
	if at then
		return at.Position
	end
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root and root.Position
end

local function size(): number
	local Mount = ctx:Get("Mount")
	return Mount and Mount:Size() or 1
end

-- The spot under my feet that wants a body like mine.
local function spot(see: any, at: Vector3): number?
	local row = Config.ByKey[see.key]
	for i, one in row.spots do
		local x, z = Event.world(row, one.x, one.z)
		if see.spots[i] and see.spots[i] < 100 and (at.X - x) ^ 2 + (at.Z - z) ^ 2 <= one.r * one.r then
			if one.kind == "light" or one.size == size() then
				return i
			end
		end
	end
	return nil
end

local function tap()
	local see, at = Hills:Awake(), me()
	if not see or not at or see.mood ~= "itch" then
		return
	end
	local i = spot(see, at)
	if i then
		ctx.Stage.Fx:Burst("dust", at, { size = 0.6 + size() })
		ctx.Stage.Sound:Play("rustle", { at = at, pitch = 1.4 - size() * 0.2 })
		if os.clock() - tapped > 0.5 then
			tapped = os.clock()
			task.spawn(function()
				ctx.Net:Request("Itch", { spot = i })
			end)
		end
	end
end

function Hills:Pull(on: boolean)
	if on and not holding then
		sent = os.clock()
		tap()
	end
	holding = on
end

local function pulls(see: any): boolean
	return holding and (see.mood == "laugh" or see.mood == "feast")
end

-- As long as there is something to pull and I am there, the keys pull and do nothing else.
local function grab(on: boolean)
	if on == keys then
		return
	end
	keys = on
	if on then
		ContextActionService:BindActionAtPriority("HillsPull", function(_, state)
			if state == Enum.UserInputState.Begin then
				Hills:Pull(true)
			elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
				Hills:Pull(false)
			end
			return Enum.ContextActionResult.Sink
		end, false, 3000, table.unpack(KEYS))
	else
		ContextActionService:UnbindAction("HillsPull")
		Hills:Pull(false)
	end
end

local function pull(see: any)
	local here = me()
	grab(
		here ~= nil
			and place ~= nil
			and (see.mood == "laugh" or see.mood == "feast")
			and ((here - place) * Vector3.new(1, 0, 1)).Magnitude < Config.NEAR
	)
	local gone = os.clock() - sent
	if pulls(see) and gone >= 0.5 then
		sent = os.clock()
		task.spawn(function()
			ctx.Net:Request("Pull", { ms = math.clamp(math.floor(gone * 1000), 1, 1000) })
		end)
		local at = me()
		if at then
			ctx.Stage.Sound:Play("hill.pull", { at = at, count = 1 + math.floor(see.pulled / 9) })
			ctx.Stage.Buzz("light")
		end
	end
end

-- Friends who were set down where it itches scratch for themselves.
local puffed = 0
local function pals(see: any)
	if see.mood ~= "itch" or os.clock() - puffed < 0.45 then
		return
	end
	puffed = os.clock()
	local row, Land = Config.ByKey[see.key], ctx:Get("Land")
	for key, one in ctx.Store:Get("global.Friends.out") or {} do
		for i, itch in row.spots do
			local x, z = Event.world(row, itch.x, itch.z)
			local large = ctx:Get("Big"):Size(key)
			if
				itch.kind == "stay"
				and see.spots[i]
				and see.spots[i] < 100
				and large == itch.size
				and (one.x - x) ^ 2 + (one.z - z) ^ 2 <= itch.r * itch.r
			then
				local at = Vector3.new(one.x, Land:Height(one.x, one.z), one.z)
				ctx.Stage.Fx:Burst("dust", at, { size = 0.5 + large })
				ctx.Stage.Sound:Play("rustle", { at = at, pitch = 1.4 - large * 0.2 })
			end
		end
	end
end

-- Dew lies round the one that wakes next, as long as I have helped nobody today.
local dew: { key: string, dry: () -> () }? = nil
local function wet()
	local Dew, key = ctx:Get("Dew"), known.coming
	if not Dew or not key or dew and dew.key == key then
		return
	elseif dew then
		dew.dry()
	end
	local row = Config.ByKey[key]
	local x, z = Event.world(row, row.spots[1].x, row.spots[1].z)
	dew = { key = key, dry = Dew:Drops(Vector3.new(x, ctx:Get("Land"):Height(x, z), z), "hill", 16) }
end

-- ─── All hands ───────────────────────────────────────────────────────────────────────

local function hand(user: number): Vector3?
	local Mount = ctx:Get("Mount")
	local body = Mount and Mount:Body(user)
	if body and body.place then
		return body.place.Position + Vector3.new(0, body.height * 0.7, 0)
	end
	local player = Players:GetPlayerByUserId(user)
	local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root and root.Position
end

local function riders(see: any): { [number]: Vector3 }
	local list = {}
	for id in see.hands or {} do
		local user = tonumber(string.sub(id, 2))
		local at = user and user ~= Players.LocalPlayer.UserId and hand(user)
		if at then
			list[user] = at
		end
	end
	if pulls(see) then
		list[Players.LocalPlayer.UserId] = hand(Players.LocalPlayer.UserId) or me()
	end
	return list
end

-- ─── What I know ────────────────────────────────────────────────────────────────────
-- What changes every few minutes is asked for four times a second, not in every frame.

local function ask(now: number)
	if now - known.at < Hills.Asks and now >= known.at then
		return
	end
	known.at = now
	local Store, Story, day = ctx.Store, ctx:Get("Story"), Calendar.day(now)
	local mine = Store:Get("profile.Hills") or {}
	local all = Store:Get("global.Hills") or {}
	known.coming, known.next, known.free = all.coming, all.next or 0, all.free or 0
	known.waits, known.drawn, known.wonder = all.waits or {}, all.drawn or {}, all.wonder or nil
	known.helped = mine.helped or {}
	for key in beds do
		known.hills[key] = {
			knows = mine.beat and mine.beat[key] or mine.helped and mine.helped[key],
			paws = mine.paws and mine.paws[key],
		}
	end
	local sewn = Store:Get("profile.Story.sewn") or {}
	for _, one in chords do
		local land = one.row.land
		local hearts = if Story then Story:Hearts(land) else 0
		local needs = if Story and Story.Needed then Story:Needed(land) else Config.CHORD
		known.chords[land] = {
			share = hearts / needs,
			hums = hearts >= needs and not (mine.friends and mine.friends[land]),
		}
	end
	for _, one in cords do
		local land = one.row.land
		local function of(name: string): any
			return all[name] and all[name][land]
		end
		local hearts = if Story then Story:Hearts(land) else 0
		local full, hands = hearts >= Hearts.ENOUGH, of("hands") or {}
		local grown = if full and Story.Cord then Story:Cord(land) elseif full then 1 else 0
		-- After my tenth heart the light climbs the threads first (Story): until it is up there only the hearts that are whole of themselves show.
		known.cords[land] = {
			shows = Story ~= nil
				and (grown > 0 or not full and hearts >= Story:Needed(land) or hands[1] ~= nil),
			down = grown >= 1 or hands[1] ~= nil or not full and of("reach") == true,
			grown = grown,
			lit = if full then (if grown >= 1 then Cords.ALL else 0) else Cords.lit(sewn[land] or 0),
			all = of("threads") or 0,
			could = of("could"),
			where = hand,
			spent = mine.pulls ~= nil and mine.pulls[land] == day,
			wonder = known.wonder,
			flowers = of("flowers"),
			hands = hands,
			mine = table.find(hands, ctx.Player.UserId) ~= nil,
			free = of("cords"),
		}
	end
end

-- ─── What lies there ─────────────────────────────────────────────────────────────────

local rested = 0
local blown: { [string]: number } = {} -- [key] = when it has sneezed somebody out
local paws: { [string]: any } = {}
local rounds: { [string]: any } = {} -- [key of a friend Hill] = its walk at sunset
local meets: { [string]: any } = {} -- { since, look }: a Hill that knows me, and I am before it
local pricks: { [string]: number } = {} -- 0 to 1: how far its ears are up
local function walks(key: string): boolean
	return rounds[key] ~= nil and rounds[key]:On(ctx:Now())
end

local MOVES = { "up", "nod", "look", "roll", "paw1", "paw2" }
local GREETS, LEAVES = 210, 290 -- studs
local SIDE = 15 -- degrees its nose goes to the side

-- Whom I have helped, or beaten in the ring, knows me: it opens an eye, turns its nose to me and bows, once each time I come by.
-- -> look, nod, does it peek
local function greets(bed: any, key: string, dt: number, now: number): (number, number, boolean)
	local at, one = me(), meets[key]
	local far = if at then ((at - bed.root.Position) * Vector3.new(1, 0, 1)).Magnitude else math.huge
	if not one then
		if far > GREETS or not (known.hills[key] and known.hills[key].knows) then
			return 0, 0, false
		end
		one = { since = now, look = 0 }
		meets[key] = one
	elseif far > LEAVES and math.abs(one.look) < 0.3 then
		meets[key] = nil
		return 0, 0, false
	end
	local want = 0
	if at and far <= LEAVES then
		local x, z = Lie.into(bed.row, at.X, at.Z)
		local head = bed.form.head
		local yaw = math.deg(math.atan2(x - head[1], z - head[3])) - (head[5] or 0)
		want = math.clamp((yaw + 180) % 360 - 180, -SIDE, SIDE)
	end
	one.look += (want - one.look) * math.min(1, dt * 1.8)
	local s = now - one.since
	if s > 1.3 and not one.said then
		one.said = true
		ctx.Stage.Sound:Voice(bed.row.line, "happy", { kg = 5000, volume = 0.4, at = bed.root.Position })
	end
	local bow = if s > 1.3 and s < 3.7 then math.sin((s - 1.3) / 2.4 * math.pi) ^ 2 * 9 else 0
	return one.look, bow, s > 0.4 and s < 5.5
end

local function moved(key: string, now: number, dt: number, pose: any): any
	for _, fn in moods do
		local mood = fn(key, now, dt)
		if mood then
			pose.face = mood.face or pose.face
			for _, name in MOVES do
				pose[name] = (pose[name] or 0) + (mood[name] or 0)
			end
			if mood.ear then
				pose.ear = { pose.ear[1] + (mood.ear[1] or 0), pose.ear[2] + (mood.ear[2] or 0) }
			end
		end
	end
	return pose
end

local function asleep(dt: number, now: number, see: any)
	local camera = workspace.CurrentCamera.CFrame.Position
	local comes, next, waits = known.coming, known.next, known.waits
	rested += 1
	for key, bed in beds do
		-- A minute before the gong they hear it coming, all of them: first the one it will wake, then the others, the nearest first.
		-- Whoever has been called and waits listens all the time.
		local ear = if table.find(waits, key) or Clock.pricks(Config.ByKey[comes], bed.row, next - now)
			then 1
			else 0
		local was = pricks[key] or 0
		local up = was + (ear - was) * math.min(1, dt * (if ear > was then 7 else 1.5))
		pricks[key] = if math.abs(up - ear) < 0.01 then ear else up
		if see and see.key == key or walks(key) then
			continue
		end
		local far = (bed.root.Position - camera).Magnitude
		if far > FAR then
			bed:Show(false)
			paws[key]:Step(nil, false)
		elseif bed.on or ctx.World.Kit:Expect(bed:Names()) then
			bed:Show(true)
			paws[key]:Step(known.hills[key] and known.hills[key].paws, far < NEAR)
			local look, bow, peeks = 0, 0, false
			if far < NEAR then
				look, bow, peeks = greets(bed, key, dt, now)
			end
			if far < NEAR or rested % 10 == 0 or up ~= ear then
				-- And the one whose turn it is sleeps badly from then on.
				local soon = if comes == key and next > now
					then math.clamp(1 - (next - now) / Config.WARN, 0, 1)
					else 0
				local breath = Lie.breath(now)
				local s = now - (blown[key] or -99)
				local jolt = if s < 3 then math.exp(-s * 2.2) * math.cos(s * 13) * 3.4 else 0 -- bless you
				local quick = math.sin(now * 23 + bed.root.X) * math.sin(now * 1.9 + bed.root.Z) ^ 8
				local pose = {
					now = now,
					face = if peeks then "peek" else "asleep",
					look = look,
					up = breath + jolt + soon * math.sin(now * 31) * 0.4,
					nod = breath * 0.7 - up * 2.5 + jolt * 1.6 + bow,
					ear = {
						math.max(0, math.sin(now * 0.31)) ^ 30 * 14 * math.sin(now * 20)
							+ up * (24 + 5 * quick)
							+ soon * 6,
						up * (17 - 5 * quick) + soon * 4,
					},
				}
				bed:Pose(if far < NEAR then moved(key, now, dt, pose) else pose)
			end
		end
	end
end

-- ─── The Hollow ──────────────────────────────────────────────────────────────────────

local gulp: any = nil -- its mouth, on my screen

local function enter()
	task.spawn(function()
		ctx.Net:Request("Enter")
	end)
end

local function under(now: number)
	local open = ctx.Store:Get("global.Hills.hollow")
	local mine = ctx.Store:Get("session.Hills.hollow")
	local key = mine or open and open.key
	gulp:Step(now, mine and true or false)
	if cave and cave.inside and mine ~= cave.row.key and not gulp:Busy() then
		gulp:Blow(cave.row) -- it shuts, and out goes everybody
	end
	if cave and cave.row.key ~= key then
		cave:Destroy()
		cave = nil
	end
	if not key then
		return
	elseif not cave then
		cave = Cave.new(ctx, Config.ByKey[key])
	end
	cave:Door(open and open.key == key, now)
	cave:Go(mine == key)
	local at = me()
	if mine then
		if at and cave:Leaves(at) then -- before anything in there moves: whatever goes wrong in a room, one gets out of it
			gulp:Out(cave.row, enter)
		end
		cave:Step(now, ctx.Store:Get("session.Hills.shy"), if open then open.till - now else 0)
	elseif at and cave:Near(at, size()) then
		gulp:In(cave.row, enter)
	end
end

local doodles: { [string]: any } = {} -- [u<id>]: what somebody has brought out of a Hollow: a drawing of Blot's, a cloud of Mizzle's, a bun

local function drawn(now: number, dt: number)
	local all, Mount, Land = known.drawn or {}, ctx:Get("Mount"), ctx:Get("Land")
	for id, one in doodles do
		if not all[id] or all[id].kind ~= one.kind then
			one:Away()
			doodles[id] = nil
		end
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	for id, row in all do
		local seen = Mount and Mount:Seen(tonumber(string.sub(id, 2)))
		local at = seen and seen.at
		local near = at and (at - eye).Magnitude < 260 and not (cave and cave.inside)
		local one = doodles[id]
		if near and not one then
			one = (if Fellow.KINDS[row.kind] then Fellow else Doodle).new(
				ctx,
				row.kind,
				CFrame.new(at + Vector3.new(4, 0, 4)),
				now
			)
			doodles[id] = one
		elseif not near and one then
			one:Destroy()
			doodles[id] = nil
			continue
		end
		if one and near then
			one:Follow(now, dt, at, function(x, z)
				return math.max(
					Land:Height(x, z),
					if math.abs(at.Y - Land:Height(at.X, at.Z)) > 6 then at.Y else -math.huge
				)
			end)
		end
	end
end

local pin: any = nil -- { key, till, off }: over whoever has been called and waits

local function waiting(now: number, key: string?)
	local till = known.free
	if pin and (pin.key ~= key or math.abs(pin.till - till) > 2) then
		pin.off()
		pin = nil
	end
	local Hud, row = ctx:Get("Hud"), key and Config.ByKey[key]
	if not pin and Hud and row and till > now then
		pin = {
			key = key,
			till = till,
			off = Hud:Mark("called", {
				icon = "star",
				x = row.x,
				z = row.z,
				till = till,
				order = 4,
				colour = Worlds.ById[row.land].colours.accent,
			}),
		}
	end
end

-- It may be called: it is not up itself, and its land trusts me. With fewer hearts I have some of its notes.
local function chord(now: number, see: any)
	waiting(now, known.waits[1])
	for _, one in chords do
		local mine = known.chords[one.row.land]
		local up = see ~= nil and see.key == one.row.key
		local hums = up and not see.called and mine.hums -- a gong has woken it, and it could be my friend
		one:Step(
			now,
			if up and not hums then 0 else math.floor(math.clamp(mine.share, 0, 1) * #Config.STONES),
			table.find(known.waits, one.row.key) ~= nil,
			hums
		)
	end
end

-- Its chord was played somewhere else (Config, song): it hears it there too. Whoever has not all its hearts yet hears it stir: that was its song.
local function sung(row: any)
	local mine = known.chords[row.land]
	if mine and mine.share >= 1 then
		task.spawn(function()
			ctx.Net:Request("Call", { land = row.land })
		end)
	else
		ctx.Stage.Sound:Voice(
			row.line,
			"yawn",
			{ kg = 4000, at = Vector3.new(row.x, row.y + 40, row.z), volume = 1 }
		)
		ctx.Stage.Camera:Shake(0.12)
	end
end

-- The cords of the lands, and my light when somebody has pulled one.
local function threads(now: number, dt: number)
	local wonder, at, large = known.wonder, me(), size()
	for _, one in cords do
		one:Step(now, dt, at, large, known.cords[one.row.land])
	end
	if wonder and wonder.by and now < wonder.at and (not turned or turned.at ~= wonder.at) then
		turned = { at = wonder.at, since = now, next = 0 }
	end
	if turned and at and now - turned.since < 3 and now >= turned.next then
		turned.next = now + 0.12
		Cord.lights(ctx, at, if wonder then wonder.land else "toon", now - turned.since)
	end
end

local function step(dt: number)
	local now, see = ctx:Now(), Hills:Awake()
	ask(now)
	omen:Step(now, known.wonder or false)
	chord(now, see)
	threads(now, dt)
	under(now)
	drawn(now, dt)
	for _, one in rounds do
		one:Step(now)
	end
	asleep(dt, now, see)
	wet()
	if see then
		-- Its body only where one can see it; from farther away it is a pillar of light and a gong (one more person building three lands away
		-- must not feel it). Actor may begin in any phase.
		local x, z = Event.at(see.leg, now)
		local camera = workspace.CurrentCamera.CFrame.Position
		local far = Vector3.new(camera.X - x, 0, camera.Z - z).Magnitude
		if actor and (actor.row.key ~= see.key or far > FAR + 200) then
			actor:Destroy()
			actor = nil
			beds[see.key]:Show(false)
		end
		if not pillar then
			-- Until she has helped once it is gold for her, whoever it is.
			local been = next(known.helped or {}) ~= nil
			pillar, wanted = Pillar.new(workspace, if been then Config.ByKey[see.key].coat else nil), nil
			if far > FAR and now - see.at < 3 and see.mood == "wake" then
				ctx.Stage.Sound:Play("hill.gong", { at = beds[see.key].root.Position })
			end
		end
		if not actor and far < FAR then
			wanted = wanted or now
			-- Its pieces first, two seconds at most: then nothing stops for it.
			if ctx.World.Kit:Expect(beds[see.key]:Names()) or beds[see.key].on or now - wanted > 2 then
				actor = Actor.new(ctx, beds[see.key], function(ax, az)
					return ctx:Get("Land"):Height(ax, az)
				end)
				wanted = nil
			end
		end
		if actor then
			actor:Step(dt, now, see, riders(see))
			place = actor.at
		else
			place = Vector3.new(x, ctx:Get("Land"):Height(x, z), z)
		end
		pillar:Step(place, now, see)
		pull(see)
		pals(see)
	elseif pillar then
		ctx.Stage.Band:Still(Clock.QUIET) -- after something so great nothing starts, the music neither
		if actor then
			actor:Destroy()
		end
		pillar:Destroy()
		actor, pillar, place = nil, nil, nil
		grab(false)
	end
end

function Hills.Init(context)
	ctx = context
	ctx.Net:On("Fact", function(fact)
		if fact.what == "sneeze" then
			blown[fact.key] = ctx:Now()
			if fact.user ~= ctx.Player.UserId then -- a kitten comes flying out of the mountain
				local x, z = Config.ByKey[fact.key].door[1], Config.ByKey[fact.key].door[2]
				local at = Vector3.new(x, ctx:Get("Land"):Floor(x, z) + 5, z)
				ctx.Stage.Sound:Voice(Config.ByKey[fact.key].line, "sneeze", { kg = 6000, at = at })
				ctx.Stage.Fx:Burst("poof", at, { size = 5, ground = at.Y - 5 })
			end
		elseif fact.what == "cloud" then
			ctx.Critters.Ahead(fact.coat, Config.RAIN.ahead + 10)
		elseif actor then
			actor:Fact(fact)
		end
	end)
	ctx.Net:On("Thanks", function()
		ctx.Stage.Sound:Play("cheer")
		ctx.Stage.Fx:Confetti()
	end)
	-- Any finger holds, and she lets go with the last of them; only the thumb that walks does nothing here. Keys: `grab`.
	local fingers: { [any]: boolean } = {}
	local MOUSE, TOUCH = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch
	ctx.Bin:Add(function()
		grab(false)
	end)
	-- The nearest button on the glass keeps quiet meanwhile.
	for _, name in { "E", "ButtonX" } do
		ctx.Bin:Add(Touch.Keep(name, function()
			return keys
		end))
	end
	ctx.Bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		local kind, Mount = input.UserInputType, ctx:Get("Mount")
		local eye = Mount and Mount.Eye and Mount:Eye()
		if taken or kind ~= MOUSE and kind ~= TOUCH then
			return
		elseif kind == TOUCH and eye and eye.Walks and eye.Walks(input.Position) then
			return
		end
		fingers[if kind == MOUSE then MOUSE else input] = true
		Hills:Pull(true)
	end))
	ctx.Bin:Add(UserInputService.InputEnded:Connect(function(input)
		local one = if input.UserInputType == MOUSE then MOUSE else input
		if fingers[one] then
			fingers[one] = nil
			if not next(fingers) then
				Hills:Pull(false)
			end
		end
	end))
end

function Hills.Start()
	ctx.Store:WhenReady(function()
		for _, row in Config.Rows do
			row.y = ctx:Get("Land"):Floor(row.x, row.z)
			beds[row.key] = Bed.new(ctx, row)
			paws[row.key] = Paws.new(ctx, row)
			if row.friend and Lands.open(row.land) then
				table.insert(chords, Chord.new(ctx, row))
				if row.song then
					ctx.Cue:Subscribe(row.song.cue, function()
						sung(row)
					end)
				end
			end
		end
		for _, row in Config.Rows do
			ctx:Get("Land"):RegisterTop("hill_" .. row.key, function(x, z)
				return Lie.over(row, Hills:Awake(), ctx:Now(), x, z, walks)
			end, row.x, row.z, Lie.FAR)
		end
		for _, row in Cords.List do
			if Lands.open(row.land) then
				table.insert(cords, Cord.new(ctx, row))
			end
		end
		for _, row in Round.List do
			if Lands.open(row.land) then
				rounds[row.key] = Rounder.new(ctx, row, beds[row.key], function(x, z)
					local Land = ctx:Get("Land")
					return math.max(Land:Height(x, z), Land:Water(x, z))
				end)
			end
		end
		omen, gulp = Omen.new(ctx), Gulp.new(ctx)
		ctx:OnStep(step, { name = "Hills" })
		ctx.Bin:Add(function()
			if dew then
				dew.dry()
				dew = nil
			end
			omen:Destroy()
			for _, list in { cords, rounds } do
				for _, one in list do
					one:Destroy()
				end
			end
			gulp:Destroy()
			for _, one in paws do
				one:Destroy()
			end
			waiting(0, nil)
			for _, one in doodles do
				one:Destroy()
			end
			table.clear(doodles)
		end)
	end)
end

return Hills

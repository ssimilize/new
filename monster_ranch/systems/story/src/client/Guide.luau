--[[
	Guide: where the light on her shoulder wants to go, and what it does when she has followed it. One goal at a time (shared/Lead):
	  1. a new one: the light flies ahead once, and again whenever she stands about; out of the picture the hud points there (Hud:Goal)
	  2. she is there: it leaves her shoulder and stands over the thing, hopping
	  3. nothing comes of it: it stands where she has to stand, or flies from her into what wants her light (action How, from Tasks:Hint)
	  4. still nothing: a finger, on the silhouette she needs or on the thing
	  5. done: it dances around her in gold and goes home. Only then the next one
	No arrow over anybody's head, and nobody has to go. The one line that says it in words while the beginning lasts is client/Path.

		local guide = Guide.new(ctx, Story, spark, { Feet = fn() -> Vector3?, tall, Blooms = { [land] = bloom }, Save = fn(path),
		                                            Pour = fn() -> phase | false })
		guide:Second(told, eye)               once a second: what is where asks half the save. told = the first minute is over
		guide:Step(dt, free, row, at, idle)   every frame. free = her hands are; row = the step of the first evening; idle = seconds since the last
		guide:Mark(minute)                    the two marks for later: today's cap, this week's blanket
		guide:Lead(x, z, y?) -> boolean       somebody else sends the light ahead (Story:Lead)
		guide:Finger() -> nil | "size" | "spot", size | fn, name      what a finger should show now
		guide:Destroy()                       guide.lead = shared/Lead, for specs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local BigRules = require(ReplicatedStorage.Content.Big)
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Firsts = require(ReplicatedStorage.Content.Firsts)
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local First = require(ReplicatedStorage.Systems.Story.First)
local Grows = require(ReplicatedStorage.Systems.Story.Grows)
local Lead = require(ReplicatedStorage.Systems.Story.Lead)
local Pull = require(ReplicatedStorage.Systems.Story.Pull)
local Sews = require(ReplicatedStorage.Systems.Story.Sews)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)
local Call = require(script.Parent.Call)

local V = Vector3.new
local ASKS = 2 -- seconds between two questions how it goes
local TURNS, WIDE = 0.9, math.rad(50) -- the eye turns to the thing within so many seconds, if it is so far out of the picture
local HERE = 9 -- studs, and her own height: she stands where the hint wants her

-- These have a show of their own, larger than a small light.
local BARE: { [string]: boolean } = { hill = true, cap = true, came = true, cloud = true }

local Guide = {}
Guide.__index = Guide

function Guide.new(ctx: any, Story: any, spark: any, env: any): any
	local self = setmetatable({
		ctx = ctx,
		Story = Story,
		spark = spark,
		env = env,
		lead = Lead.new(),
		free = false,
		stood = 0, -- seconds she has stood still
		led = 0, -- since the light last flew ahead
		met = {}, -- what waits at her ranch and what she has already come home to in this visit
		-- So often the light has flown there: it asks, it does not nag. After LEAD.forget seconds it may ask again.
		shown = { home = 0, came = 0, cloud = 0, cap = 0 },
		forgets = 0,
		capped = nil, -- the cap these are counted for
		tall = 0, -- seconds she has been a hill
		known = 0, -- how many things she knows (Pull.known), and seconds since that number has changed
		quiet = 0,
		-- Of today: the guests and new families the light has flown to, and with how many hearts the day began (SIM.md: one of them a
		-- day, the next one after a heart). cords = the lands whose cord it has shown her.
		today = { day = -1, company = {}, hearts = 0, cords = {} },
		pins = {},
		hint = nil, -- what the server says about the place she stands before
		asked = 0,
		turn = nil, -- { left, t }: the eye is on its way
		lost = false, -- a fight, since the last second
	}, Guide) :: any
	ctx.Cue:Subscribe("Ring.Ended", function(won: boolean?)
		self.lost = won == false
	end)
	return self
end

-- The cloud she could play with, as long as she is a hill. None any more when she stands beside one or holds one.
function Guide:_wool(at: Vector3): any
	local ctx = self.ctx
	local Clouds = ctx:Get("Clouds")
	if
		self.tall <= 0
		or not Clouds
		or self.shown.cloud >= Config.LEAD.most
		or Clouds:Near()
		or Clouds:Held()
	then
		return nil
	end
	local best, least = nil, Config.LEAD.wool
	for id in ctx.Store:Get("global.Clouds.clouds") or {} do
		local spot = Clouds:Where(id)
		local far = if spot then math.sqrt((spot.X - at.X) ^ 2 + (spot.Z - at.Z) ^ 2) else math.huge
		if spot and far < least then
			best, least = { x = spot.X, y = spot.Y, z = spot.Z }, far
		end
	end
	return best
end

-- The nearest cord she may pull today and has not been shown today (Hills.Cords): with ten hearts of her own, or because all who are
-- here just now have the ten between them.
function Guide:_tassel(at: Vector3, day: number): any
	local Store = self.ctx.Store
	local best, least = nil, math.huge
	for land, bloom in self.env.Blooms do
		local down = bloom.cord >= 1 or Store:Get("global.Hills.reach." .. land) == true
		local top = down and not self.today.cords[land] and bloom:Top()
		local far = top and (top.X - at.X) ^ 2 + (top.Z - at.Z) ^ 2
		if far and far < least and Store:Get("profile.Hills.pulls." .. land) ~= day then
			best, least = { x = top.X, z = top.Z }, far
		end
	end
	return best
end

-- The state shared/Pull asks for, as this player's own machine knows it.
function Guide:State(at: Vector3): any
	local ctx, Story, save = self.ctx, self.Story, self.env.Save
	local Store, shown, met = ctx.Store, self.shown, self.met
	local Hills = ctx:Get("Hills")
	local old = Hills and Hills:Where()
	-- Her ranch, wherever he has carried it.
	local Home = ctx:Get("Home")
	local spot = Home and Home:Where()
	local sign = Home and Home.Sign and Home:Sign() -- of its next step, before his face
	local home = spot and { x = spot.X, z = spot.Z }
	if not home then
		local id = Store:Get("session.Home.site")
		for _, site in Lands.SITES do
			if site.id == id then
				home = site
			end
		end
	end
	local door, egged = Pull.door(Store:Get("global.Hills.hollow"), Store:Get("profile.Hills.egg"), ctx:Now())
	local waits: any, there = false, home and (at.X - home.x) ^ 2 + (at.Z - home.z) ^ 2 < Config.LEAD.home ^ 2
	for name in
		Pull.waits({
			eggs = Store:Get("profile.Nests.eggs"),
			morning = Store:Get("session.Work.morning"),
			guests = Store:Get("profile.Home.guests"),
			sack = Store:Get("profile.Folk.sack"),
		}, ctx:Now())
	do
		if there then
			met[name] = true
		elseif not met[name] and waits ~= true then -- a guest with a present is company, everything else is hers
			waits = if string.sub(name, 1, 5) == "gift " then name else true
		end
	end
	local cap = Store:Get("profile.Caps.up")
	if cap and cap.id ~= self.capped then
		self.capped, shown.cap = cap.id, 0
	end
	local Big, Mount = ctx:Get("Big"), ctx:Get("Mount")
	local came, day, hearts = {}, Calendar.day(ctx:Now()), 0
	for land in Config.BEDS do
		hearts += Story:Hearts(land)
	end
	if day ~= self.today.day then
		for id in shown do
			shown[id] = 0
		end
		self.today = { day = day, company = {}, hearts = hearts, cords = {} }
	end
	if shown.came < Config.LEAD.most then
		for _, row in Calendar.came(day) do
			table.insert(came, row.land)
		end
	end
	local able, Friends = {}, ctx:Get("Friends")
	for id, one in Store:Get("profile.Friends.monsters") or {} do
		if Friends and type(one) == "table" and one.line then
			table.insert(able, { line = one.line, holds = Friends:Holds(id) })
		end
	end
	local body: number?, left: number? = nil, nil
	if Big and Mount then
		body, left = Pull.borrowed(Store:Get("session.Big.loans"), Big:Free(), Mount:Size(), ctx:Now())
	end
	local coats, fetched = Sews({
		save = Store:Get("profile.HeroStudio"),
		bag = Store:Get("profile.Bag"),
		now = ctx:Now(),
		at = { x = at.X, z = at.Z },
	})
	local state: any = {
		cloud = self:_wool(at),
		cap = cap and shown.cap < Config.LEAD.most and cap or nil,
		caps = Store:Get("profile.Caps"),
		body = body,
		left = left,
		hands = Store:Get("session.Story.hands"),
		sewn = save(".sewn") or {},
		need = Story:Needed(Lands.at(at.X, at.Z) or "toon"),
		friends = Store:Get("profile.Hills.friends"),
		pulled = Store:Get("profile.Hills.pulls"),
		heard = Store:Get("global.Hills.waits") or {},
		up = (Store:Get("global.Hills.awake") or {}).key,
		shown = shown,
		lamps = {
			lit = Store:Get("session.Home.lights") or 0,
			giant = Store:Get("profile.Home.giant.at") or 0,
		},
		wild = ctx:Get("Wild") and ctx:Get("Wild"):Near(at, Config.LEAD.wild) or {},
		book = Store:Get("profile.Friends.book"),
		waits = waits and shown.home < Config.LEAD.most,
		came = came,
		company = self.today.company,
		got = hearts - self.today.hearts,
		shows = Pull.shows(
			Store:Get("global.Hills.wonder"),
			Store:Get("profile.Hills.wonders"),
			Store:Get("global.Dusk.now"),
			Store:Get("profile.Dusk.met")
		),
		house = Store:Get("profile.Home.step"),
		grows = Home and Grows({
			step = Store:Get("profile.Home.step"),
			held = Store:Get("session.Home.held"),
			bag = Store:Get("profile.Bag"),
			stones = Store:Get("session.Home.stones"),
		}) or nil,
		sign = sign and { x = sign.X, z = sign.Z } or nil,
		door = door,
		egged = egged,
		gapes = Pull.gapes(Store:Get("global.Hills.hollow"), ctx:Now()),
		under = Store:Get("session.Hills.hollow"),
		seen = save(".seen") or {},
		pour = self.env.Pour and self.env.Pour() or false,
		minutes = Story:Minutes(),
		hearts = Story:Hearts("toon"),
		step = Story:Land("toon").step,
		did = Story:Land("toon").done,
		pants = Big and Big:Size("s_pants", 3) or 3,
		wind = Pull.blows(able),
		print = save(".prints.toon") == true,
		at = { x = at.X, z = at.Z },
		open = Store:Get("global.Tasks.open"),
		paid = Store:Get("profile.Tasks.done"),
		ponds = Store:Get("profile.Tasks.ponds"),
		day = math.floor(ctx:Now() / Lands.DAY),
		site = home,
		hill = old and { x = old.X, z = old.Z },
		errand = Home and Home.Errand and Home:Errand() or nil,
		cord = self:_tassel(at, day),
		first = table.move(Store:Get("session.Story.first") or {}, 1, 99, #coats + 1, coats),
		fetched = fetched,
		owned = Store:Get("profile.HeroStudio.owned"),
		sun = Firsts.sun(ctx:Now()),
	}
	local n = Pull.known(state)
	if n ~= self.known then
		self.known, self.quiet = n, 0
		Lead.forget(shown, true)
	end
	state.quiet = self.quiet
	return state
end

-- The cap for today, the hem or a blanket for this week. Hud takes one of each kind; the one for now is the light itself.
function Guide:Mark(minute: boolean)
	local Hud, at = self.ctx:Get("Hud"), self.env.Feet()
	if not Hud or not at then
		return
	end
	local Store, pins = self.ctx.Store, self.pins
	local want = if minute
		then {}
		else Pull.marks({
			seen = self.env.Save(".seen") or {},
			at = { x = at.X, z = at.Z },
			cap = Store:Get("profile.Caps.up"),
			blankets = Store:Get("session.Wild.blankets"),
		})
	for _, when in { "today", "week" } do
		local old, new = pins[when], want[when]
		local far = old and new and (old.x - new.x) ^ 2 + (old.z - new.z) ^ 2 or 0
		if old and (not new or old.icon ~= new.icon or far > 60 ^ 2) then
			old.gone()
			pins[when], old = nil, nil
		end
		if new and not old then
			new.gone =
				Hud:Mark("story." .. when, { icon = new.icon, x = new.x, z = new.z, order = 5, when = when })
			pins[when] = new
		end
	end
end

-- "Now" (NUMBERS.md 21.5) is the light on her shoulder. The hud shows the same goal at the edge of the screen as long as she cannot see it.
function Guide:Second(told: boolean, eye: boolean)
	local Hud, at = self.ctx:Get("Hud"), self.env.Feet()
	local lead = self.lead
	local said = nil
	if at and told and not eye then
		local state = self:State(at)
		said = lead:Step(1, state, self.free)
		if self.lost and lead.goal and (lead.goal.line or lead.goal.id == "champion") and lead.there then
			said = lead:Pass(state) -- it is not stubborn: later again, and something else now
		end
		self.lost = false
	elseif not told then
		lead:Drop()
	end
	local spark = self.spark
	if said == "new" then
		-- Once at once, so that she knows what the ball at the edge is; then only when she stands about.
		self.led, self.stood, self.hint = Config.LEAD.again, Config.LEAD.stands, nil
		spark:Home()
		if Hud and Hud.Goal then
			Hud:Goal(nil) -- the hud holds on to the last one by itself: this one is meant
		end
	elseif said == "there" then
		local goal = lead.goal
		self.asked = 0
		self.hint = if goal.size or goal.most
			then { x = goal.x, z = goal.z, size = goal.size, most = goal.most }
			else nil
		self:_look()
	elseif said == "left" or said == "gone" then
		self.hint, self.turn = nil, nil
		spark:Home()
	elseif said == "done" then
		self.hint, self.turn = nil, nil
		spark:Thank()
	end
	if said == "gone" or said == "done" then
		local was = lead.was
		if was.id == "cord" then
			self.today.cords[was.land or ""] = true
		end
	end
	if Hud and Hud.Goal then
		local goal = if at and told and not eye then lead.goal else nil
		if goal then
			goal.icon = Pull.icon(goal)
		end
		Hud:Goal(goal)
	end
end

function Guide:Lead(x: number, z: number, y: number?): boolean
	return self.spark:Lead(x, z, y)
end

-- ─── On the way ──────────────────────────────────────────────────────────────────────

-- She stands about, or nothing has come of anything for a while: the light on her shoulder gets up and looks ahead.
function Guide:_ahead(dt: number, calm: boolean, row: any, at: Vector3?, idle: number)
	local LEAD, ctx = Config.LEAD, self.ctx
	local Mount = ctx:Get("Mount")
	local pace = if First.on(self.env.Save(".seen") or {}) then LEAD.first else LEAD
	if not calm then
		self.stood, self.led = 0, math.min(self.led, pace.again / 2)
		return
	end
	-- A borrowed minute as a hill is short: then it does not wait until she stands about.
	local was, shown = self.tall, self.shown
	self.tall = if Mount and Mount:Size() == 3 then was + dt else 0
	if was < LEAD.tall and self.tall >= LEAD.tall and shown.cloud == 0 then
		self.stood, self.led = pace.stands, pace.again
	end
	local new = self.led >= pace.again and self.stood >= pace.stands
	local still = Mount and Mount.Seen and (Mount:Seen(ctx.Player.UserId) or {}).speed or 0
	if not new then
		self.stood = if still < 3 then self.stood + dt else 0
	end
	self.led += dt
	self.forgets += dt
	if self.forgets > LEAD.forget then
		self.forgets = 0
		-- What she has never done and has been shown so often she does not want just now: it calls again when something was new.
		Lead.forget(shown, false)
	end
	if self.led < pace.again or self.stood < pace.stands and idle < math.max(row and row.help or 60, 8) then
		return
	end
	local goal = self.lead.goal
	local feet = at :: Vector3
	if not goal or self.lead.there or (goal.x - feet.X) ^ 2 + (goal.z - feet.Z) ^ 2 < 30 ^ 2 then
		self.led = pace.again - 4 -- she stands before it, or there is nothing: ask again soon
	elseif self.spark:Lead(goal.x, goal.z, goal.y) then
		local what = Pull.key(goal) or goal.id
		self.led, self.stood = 0, 0
		shown[what] = (shown[what] or 0) + 1
		if goal.whom then
			self.today.company[goal.whom] = true
		end
		if goal.what and not goal.called then -- she has never done it: it calls her itself
			goal.called = true
			Call.from(ctx, goal, feet)
		end
		ctx.Cue:Publish("Lead", goal)
	end
end

-- ─── There ───────────────────────────────────────────────────────────────────────────

-- The thing is behind her back: when she stands still, the eye turns to it, once. A thumb that pushes would run somewhere else with it.
function Guide:_look()
	self.turn = if self.ctx.Prefs.Motion() then { t = 0, k = 0 } else nil
end

function Guide:_turn(dt: number, at: Vector3)
	local turn, goal = self.turn, self.lead.goal
	local Mount = self.ctx:Get("Mount")
	local eye = Mount and Mount.Eye and Mount:Eye()
	if not turn or not eye or not eye.yaw then
		return
	elseif not turn.way then
		local seen = Mount:Seen(self.ctx.Player.UserId)
		if seen and seen.speed > 2 then
			return
		end
		local to = math.atan2(at.X - goal.x, at.Z - goal.z)
		local way = (to - eye.yaw + math.pi) % (2 * math.pi) - math.pi
		if math.abs(way) < WIDE then
			self.turn = nil
			return
		end
		turn.way = way
	end
	if next(eye.fingers or {}) or eye.mouse then
		self.turn = nil -- she looks around herself
		return
	end
	turn.t = math.min(1, turn.t + dt / TURNS)
	local k = turn.t * turn.t * (3 - 2 * turn.t)
	eye:Look(turn.way * (k - turn.k), 0)
	turn.k = k
	if turn.t >= 1 then
		self.turn = nil
	end
end

local function flat(a: Vector3, x: number, z: number): number
	return math.sqrt((a.X - x) ^ 2 + (a.Z - z) ^ 2)
end

-- The top of what stands there: a light inside a thing shows nothing.
local function top(x: number, z: number): number
	local low = math.max(Ground.Floor(x, z), 0)
	local hit = Workspace:Raycast(V(x, low + 90, z), V(0, -89, 0))
	return if hit then math.max(hit.Position.Y, low) else low
end

function Guide:_ask(goal: any)
	local ctx = self.ctx
	self.asked = ASKS
	task.spawn(function()
		local ok, hint = ctx.Net:Request("How", { task = goal.task })
		if not ok or self.lead.goal ~= goal then
			return
		end
		local old = self.hint
		if old and (old.size ~= hint.size or old.key ~= hint.key or old.what ~= hint.what) then
			self.lead:Moved() -- something has come of it
		end
		self.hint = hint
	end)
end

-- Where it stands now, and whether it flies from her into the thing.
function Guide:_post(goal: any, at: Vector3, tall: number): (Vector3?, boolean?)
	local ctx, hint = self.ctx, self.hint
	local over = 3 + tall * 0.3
	local line = goal.line
	if line then
		local Wild = ctx:Get("Wild")
		local best, least = nil, 60
		for _, row in Wild and Wild:Near(V(goal.x, at.Y, goal.z), 60) or {} do
			local far = flat(V(row.x, 0, row.z), goal.x, goal.z)
			if row.line == line and (not goal.stuff or row.stuff == goal.stuff) and far < least then
				best, least = row, far
			end
		end
		return best and V(best.x, (best.y or at.Y) + (best.studs or 4) * 1.15 + over, best.z) or nil, false
	elseif hint and self.lead.idle >= Config.LEAD.shows then
		local Big = ctx:Get("Big")
		local thing = hint.key and Big and Big.Find and Big:Find(hint.key)
		if thing then
			return thing.at + V(0, (thing.tall or 2) + 1.5, 0), true
		elseif hint.x and hint.z then
			return V(hint.x, math.max(Ground.Floor(hint.x, hint.z), 0) + over, hint.z), false
		end
	end
	if not goal.top then
		goal.top = { x = goal.x, z = goal.z, y = top(goal.x, goal.z) }
	end
	return V(goal.top.x, goal.top.y + over, goal.top.z), false
end

function Guide:_there(dt: number, at: Vector3, tall: number)
	local goal = self.lead.goal
	self:_turn(dt, at)
	if goal.task then
		self.asked -= dt
		if self.asked <= 0 then
			self:_ask(goal)
		end
	end
	if BARE[goal.id] then
		return
	end
	local post, gives = self:_post(goal, at, tall)
	if post then
		self.spark:Stand(post, gives)
	end
end

function Guide:Finger(): (string?, any, string?)
	local lead, hint = self.lead, self.hint
	if not hint or not lead:Points() or not self.free then
		return nil
	end
	local ctx = self.ctx
	local Big, Mount, at = ctx:Get("Big"), ctx:Get("Mount"), self.env.Feet()
	if not Big or not Mount or not at then
		return nil
	end
	local size = Mount:Size()
	if hint.x and flat(at, hint.x, hint.z) > HERE + BigRules.SIZES[size + 1].studs then
		return nil -- first there: the light stands on the spot
	elseif hint.key then
		local thing = Big:Find(hint.key)
		if not thing then
			return nil
		end
		-- It goes up over the thing to make it larger, and down to make it smaller.
		local slide = if (hint.to or 0) > Big:Size(hint.key) then -46 else 46
		return "spot",
			function()
				local camera = Workspace.CurrentCamera
				local seen = camera and camera:WorldToScreenPoint(thing.at + V(0, (thing.tall or 2) / 2, 0))
				return if seen and seen.Z > 0
					then Vector2.new(seen.X, seen.Y + slide * (os.clock() / 1.25 % 1))
					else nil
			end,
			hint.key .. slide
	elseif hint.most and size > hint.most then
		return "size", hint.most, tostring(hint.most) -- she does not fit through
	elseif
		hint.size
		and hint.size ~= size
		and Big:Free() + BigRules.cost(size) >= BigRules.cost(hint.size)
	then
		return "size", hint.size, tostring(hint.size)
	end
	return nil
end

function Guide:Step(dt: number, free: boolean, row: any, at: Vector3?, tall: number, idle: number)
	local ctx = self.ctx
	self.quiet += dt
	self.free = free
	local calm = free and at ~= nil and not ctx.Store:Get("session.Tasks.now") and not ctx.Router:Current()
	self:_ahead(dt, calm, row, at, idle)
	local lead = self.lead
	if lead.there and lead.goal and at then
		if free and not ctx.Router:Current() then
			self:_there(dt, at, tall)
		else
			self.spark:Home() -- a fight, a film, a page: it watches from her shoulder
		end
	end
end

function Guide:Destroy()
	for _, one in self.pins do
		one.gone()
	end
	table.clear(self.pins)
end

return Guide

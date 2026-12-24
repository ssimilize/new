--!native
--[[
	Flight, client: from the bang of the seesaw until the player stands on the ranch again. The phone flies the same
	course as the server and is always right away; the server's word comes later and wins quietly (README.md).

		Flight:Flyer() -> flyer               the player's own look, ready to be posed; the character waits unseen
		Flight:Begin(start)                   course time 0 is this call
		Flight:Answer(id, ok, answer)         what Seesaw.Taps said
		Flight:Release()                      the launch was refused: everything as before
		Flight:Busy() -> boolean              Live: from Flyer until home
		Flight:Now() -> { phase, by, t, x, y, metres, frame }?     where it is
		Flight:Someone(character) -> flyer    another player, for others to pose
	The types: design/CLIENTS.md, section 5.

	Phases: ready (somebody holds the flyer), climb, rocket, ladder, dive, down (on the pad), home.

	  Leg      clock, body, catches                 World/Flyer, Doll    the body, scarf, friends on the back
	  Sender   reports and questions                World/Items, Things  what hangs in the way, beads, shelves
	  Steer    thumb, mouse, keys, stick            World/Others         the flights of the others
	  Film     cameras                              Tricks, Ladder       acts of the crew; the nests
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Content, Packages = ReplicatedStorage.Content, ReplicatedStorage.Packages
local Laws = require(Content.Laws)
local Lines = require(Content.Lines)
local Ranch = require(Content.Ranch)
local Sky = require(Content.Sky)
local TrickRows = require(Content.Tricks)
local Glow = require(ReplicatedStorage.Packages.Craft.Glow)
local Live = require(Packages.Live)
local Say = require(Packages.Text)

local Shared = ReplicatedStorage.Systems.Flight
local Config = require(Shared.Config)
local Course = require(Shared.Course)
local Rules = require(Shared.Rules)
local Scripts = require(Shared.Scripts)
local Tally = require(Shared.Tally)

local Film = require(script.Film)
local Ladder = require(script.Ladder)
local Leg = require(script.Leg)
local Sender = require(script.Sender)
local Steer = require(script.Steer)
local Tricks = require(script.Tricks)
local Flyer = require(script.World.Flyer)
local Hidden = require(script.World.Hidden)
local Items = require(script.World.Items)
local Others = require(script.World.Others)
local Smash = require(script.World.Smash)
local Tail = require(script.World.Tail)
local Things = require(script.World.Things)

local Flight = { Name = "Flight" }

local CHOICE = 4 -- seconds the ladder waits
local GIFT = 2.5 -- seconds of silence when there is nothing to choose
local GIVEN = 1.5 -- after so many of them the egg is in the arms
local TITLE = 1.4 -- seconds of the way on which the name of a new world still stands there
local AIM = { 1.5, 1.26, 1.12, 1 } -- pitch, by beats that are left
local OPENS = 2 -- seconds before the pad the scarf opens
local GRACE = 0.13 -- seconds after the pad a tap still counts
local HOME = 0.75 -- seconds on the pad until the player walks
local SOFT = 7 -- how quickly the body follows in Heavy Air
local LOUDEST = 14 -- the highest step of the star scale
local WAY = { "D", "A", "W", "S", "Left", "Right", "Up", "Down" }
local KEYS = {
	One = 1,
	Two = 2,
	Three = 3,
	Q = 1,
	E = 2,
	R = 3,
	ButtonX = 1,
	ButtonY = 2,
	ButtonB = 3,
}
local TAKE = { Space = true, ButtonA = true, Return = true }
local ICONS = {
	bolt = "bolt",
	updraft = "feather",
	copy = "copy",
	comet = "flame",
	bubble = "bubble",
	float = "ring",
	blackhole = "magnet",
	slam = "hammer",
	lasso = "lasso",
	cloud = "cloud",
	bloom = "leaf",
	echo = "twin",
}
local PLAIN = { star = "star", ring = "ring", glow = "glow", hazard = "cloud", nest = "nest", cell = "cell" }
local GOLD, WHITE = Color3.fromRGB(255, 207, 56), Color3.new(1, 1, 1)
local LIGHT = Color3.fromRGB(127, 255, 224) -- what a twin is made of
local LYING = CFrame.Angles(-math.pi / 2, 0, 0) -- head along the way, back to the camera

-- How far the body stands up in the wind: the camera always sees the back from about 54 degrees, never only the soles.
local function rise(frame: CFrame): CFrame
	local steep = math.deg(math.asin(math.clamp(frame.LookVector.Y, -1, 1)))
	return LYING * CFrame.Angles(math.rad(math.clamp(56 - math.max(26, steep - 52), 8, 30)), 0, 0)
end

local clamp, exp, floor, max, min, sin = math.clamp, math.exp, math.floor, math.max, math.min, math.sin

local ctx: any
local stage: any
local now: any = nil -- the running flight
local ready: any = nil -- the flyer, before the bang
local things: any, items: any, others: any, steer: any
local folder: any
local shows: any = {} -- Live values of the HUD
local DAY = 86400
local late = 0 -- what `pay` waits for: the flight whose Result is still to come

-- ─── Little helpers ──────────────────────────────────────────────────────────────────

local function cue(name: string, ...: any)
	ctx.Cue:Publish(name, ...)
end

-- What another system does may be missing, half built or broken: the flight goes on and what was caught is paid. It is
-- said once and not in every frame. `method` of a system by its name, or of a thing somebody else made.
local told: { [string]: boolean } = {}
local function outside(of: any, method: string, ...: any): any
	local thing = if type(of) == "string" then ctx:Get(of) else of
	local fn = thing and thing[method]
	if not fn then
		return nil
	end
	local ok, answer = pcall(fn, thing, ...)
	if ok then
		return answer
	end
	local whose = if type(of) == "string" then of else "thing"
	if not told[whose .. method] then
		told[whose .. method] = true
		warn(string.format("[Flight] %s:%s failed, the flight goes on: %s", whose, method, tostring(answer)))
	end
	return nil
end

local function reduced(): boolean
	return not ctx.Prefs.Motion()
end

local function plot(): CFrame
	return Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
end

local looks: { [number]: any } = {}
-- What things are called in a place: the worlds say it, else toon, else our own plain ones.
local function look(place: number): any
	local known = looks[place]
	if known then
		return known
	end
	local given = outside("Worlds", "Items", place) or {}
	local kit = ctx.World.Kit
	known = { colour = given.colour }
	for kind, name in PLAIN do
		local wanted = given[kind]
		known[kind] = if wanted and kit:Has(wanted)
			then wanted
			elseif kit:Has("toon/" .. name) then "toon/" .. name
			else "flight/" .. kind
	end
	looks[place] = known
	return known
end

local function person(): (any, any)
	local character = ctx.Player.Character
	return character, character and character:FindFirstChild("HumanoidRootPart")
end

-- The hero of a player where there is one, the doll of the flight where there is not. userId nil: the player's own.
local function body(options: any, userId: number?): any
	local studio = ctx:Get("HeroStudio")
	if studio then
		local ok, flyer = pcall(function()
			local all = table.clone(options)
			all.look, all.own, all.stage = studio:Look(userId), userId == nil, stage
			return (require(ctx.Player.PlayerScripts.Core.Hero) :: any).Flyer(all)
		end)
		if ok then
			return flyer
		end
		warn("[Flight] no hero, the doll flies: " .. tostring(flyer))
	end
	return Flyer.new(options)
end

-- The eyes of a hero follow `place` (nil: straight on); the doll has none that move.
local function gaze(flyer: any, place: Vector3?)
	if flyer.Hero then
		flyer.Hero:LookAt(place)
	end
end

-- Made ahead, or she would come half a second after the throw.
local function warm()
	local studio = ctx:Get("HeroStudio")
	if studio then
		pcall(function()
			(require(ctx.Player.PlayerScripts.Core.Hero) :: any).Make.warm(studio:Look())
		end)
	end
end

local function smooth(share: number): number
	share = clamp(share, 0, 1)
	return share * share * (3 - 2 * share)
end

-- ─── The character while its flyer is up ─────────────────────────────────────────────

local hidden: any = nil

local function vanish()
	local character, root = person()
	if character and not hidden then
		hidden = Hidden.new(character)
		hidden.Root = root
		hidden.Was = root and { root.Anchored, root.CFrame }
		if root then
			root.Anchored = true
		end
	end
	GuiService.TouchControlsEnabled = false
end

-- `at`: where the feet stand from now on; nil: where it was.
local function appear(at: CFrame?)
	if hidden then
		local root = hidden.Root
		if root and root.Parent then
			if at then
				local humanoid = root.Parent:FindFirstChildOfClass("Humanoid")
				local up = (if humanoid then humanoid.HipHeight else 0) + root.Size.Y / 2
				root.CFrame = at * CFrame.new(0, max(up, 2.9), 0)
			else
				root.CFrame = hidden.Was[2]
			end
			root.Anchored = hidden.Was[1]
			root.AssemblyLinearVelocity = Vector3.zero
		end
		hidden:Destroy()
		hidden = nil
	end
	GuiService.TouchControlsEnabled = true
end

-- ─── The way ─────────────────────────────────────────────────────────────────────────

local function pad(): Vector3
	return (plot() * CFrame.new(Ranch.PAD)).Position
end

local function trickOf(line: string): string
	return Lines.ById[line].trick
end

local function kilos(line: string): number
	local known = outside("Pets", "Kg", line)
	if known then
		return known
	end
	local systems = ReplicatedStorage.Systems
	local pet = (ctx.Store:Get("profile.Pets.pets") or {})[line]
	local rules = systems:FindFirstChild("Pets") and systems.Pets:FindFirstChild("Rules")
	return if pet and rules then (require(rules) :: any).kg(pet) else Laws.NEWBORN_KG
end

local function guess(start: any): any
	local crew = {}
	for _, line in start.crew or {} do
		table.insert(crew, { line = line, trick = trickOf(line), strength = Laws.form(kilos(line)) })
	end
	local source = { id = start.id, seed = start.seed, by = start.by, base = start.base, crew = crew }
	source.chain = if start.full then Config.FULL_CHAIN else 0
	for key, value in start.more or {} do
		source[key] = value
	end
	return Rules.plan(source)
end

local function climbOf(plan: any): any
	return Scripts.climb(plan) or Course.climb(plan)
end

-- What a star is worth to this player: a full page of a world makes it a little more, from the next flight on.
local function values(): (number) -> number
	local worlds = ReplicatedStorage.Systems:FindFirstChild("Worlds")
	local pages = table.clone(ctx.Store:Get("profile.Worlds.pages") or {})
	local more = if worlds and worlds:FindFirstChild("Config")
		then (require(worlds.Config) :: any).PAGE
		else 1
	return function(place)
		return Laws.starValue(place) * (if table.find(pages, place) then more else 1)
	end
end

local function shout(words: string, colour: Color3?, seconds: number?)
	if now and now.titled and now.leg.Now < now.titled then
		return -- a new world says its name: nobody talks over it
	end
	shows.word(words)
	shows.wordColour(colour or WHITE)
	shows.wordLeft = seconds or 0.8
	shows.wordSize:Set(0.3)
	shows.wordSize:To(1)
end

-- The sneeze of Fluff Peaks blows the flyer higher (Rules.sneezed); its world calls in the frame of the nose.
local function sneezing(flight: any)
	local fluff = script.Parent:FindFirstChild("WorldFluff")
	local moments = fluff and fluff:FindFirstChild("Moments")
	if moments and Rules.sneezed(flight.plan) then
		(require(moments) :: any).Lift = function(metres: number)
			if now == flight and flight.phase == "climb" then
				flight.blown = metres
				flight.punch = 1
				shout("+100 m", WHITE, 1.1)
			end
		end
	end
end

local function openWay(flight: any)
	local start, plan = flight.start, flight.plan
	flight.way = Sky.way({ from = start.from.Position, to = pad(), top = plan.top, seed = plan.seed })
	flight.pace = flight.way.Climb / plan.climb
	flight.holes, flight.first = {}, {}
	local open = if plan.opens and ctx:Get("Worlds")
		then ctx.Store:Get("profile.Worlds.open") or 1
		else math.huge
	for place = 2, Laws.WORLDS do
		local at = flight.way:Crossing(place)
		if at then
			table.insert(flight.holes, at / flight.pace)
			flight.first[#flight.holes] = place > open
		end
	end
	flight.blown = 0
	sneezing(flight)
	outside("Worlds", "Begin", flight.way, { opens = plan.opens, rule = plan.rule, by = plan.by })
end

local function upAt(t: number, studs: number): CFrame
	return now.way:Ahead(t * now.pace, studs)
end

local function downAt(t: number, studs: number): CFrame
	return now.way:Below(t * now.fall, studs)
end

-- ─── What the player sees at once ────────────────────────────────────────────────────

local function stars(): number
	local flight = now
	return floor(flight.tally.plain * flight.plan.multiplier + 1e-6)
end

-- One big word under the height. It stands on the screen: at 200 studs a second nothing else can be read.
local function shouting(dt: number)
	if shows.wordLeft > 0 then
		shows.wordLeft -= dt
		if shows.wordLeft <= 0 then
			shows.wordSize:To(0)
		end
	end
end

-- Every catch lights the flyer up for a moment; a big one opens a hoop of light around it as well. (A hoop at every star
-- stood around the flyer all the time.)
local function blink(big: boolean)
	now.shine = max(now.shine, if big then 1 else 0.55)
	if not big then
		return
	end
	local row = now.blinks[now.blinkNext]
	now.blinkNext = now.blinkNext % #now.blinks + 1
	row.age, row.on = 0, true
end

local function fever(on: boolean)
	local flight = now
	if flight.hot == on then
		return
	end
	flight.hot = on
	cue("Fever", on)
	if on then
		-- At this speed everything would be left behind at once: it rides along, and the wind takes it.
		local scarf, back = flight.flyer.Folder:FindFirstChild("Scarf"), -flight.frame.LookVector
		stage.Moment("fever", flight.flyer.Middle().Position, { ride = scarf, stream = back * 26 })
		flight.gold = stage.Light:Push("fever", nil, 0.35) -- the whole sky turns gold
		stage.Band:Energy(1)
		local world = stage.Fx:Craft()
		flight.rim = stage.Fx.FEVER[world]
		stage.Fx:Edge(flight.rim, 0.6)
		shout("FEVER!", GOLD, 1.2)
		flight.fire =
			stage.Fx:Loop("fever." .. world, scarf, { count = 1.2, ride = true, stream = back * 34 })
	else
		stage.Fx:Edge(GOLD, 0)
		stage.Fx:Lines(0)
		stage.Band:Energy(0.7)
		stage.Sound:Play("feverEnd")
		if flight.gold then
			flight.gold:Release(0.7)
			flight.gold = nil
		end
		if flight.fire then
			flight.fire:Stop()
			flight.fire = nil
		end
	end
end

local function event(row: any)
	local flight = now
	local tally, what = flight.tally, row.what
	if what == "star" then
		flight.streak += 1
		items:Caught(row)
		stage.Sound:Note(min(tally.chain + flight.streak % 8, LOUDEST), { volume = 0.8, grid = 0.25 })
		blink(false)
		shows.stars(stars())
		cue("Star", { value = row.stars, x = row.x, y = row.y, fever = row.item.t <= tally.fever })
	elseif what == "ring" or what == "fever" then
		items:Caught(row)
		blink(true)
		stage.Sound:Play("ring", { pitch = 1 + 0.045 * (tally.chain % 10) })
		stage.Sound:Note(min(tally.chain + 2, LOUDEST), { volume = 1 })
		stage.Buzz("light")
		stage.Camera:Kick({ fov = 3 })
		flight.punch = 1
		cue("Ring", { chain = tally.chain, x = row.x, y = row.y })
		if what == "fever" then
			items:Broke(tally.chain)
			fever(true)
		end
		shows.chain(tally.chain)
	elseif what == "miss" then
		flight.streak = 0
		if flight.chain > 0 then
			items:Broke(min(tally.chain, items.Beads))
			stage.Sound:Play("miss")
			cue("ChainBroke", tally.chain)
			shows.chain(tally.chain)
		end
	elseif what == "hit" then
		flight.streak = 0
		local at = flight.flyer.Middle().Position
		stage.Moment("hazard", at)
		if row.item.toss then -- the jelly wall throws: a present
			stage.Sound:Play("wobble")
		end
		shout("OOF!", nil, 0.5)
		flight.flyer:Kick(if row.x > row.item.x then -620 else 620)
		flight.wobble = Config.WOBBLE
		items:Broke(min(tally.chain, items.Beads))
		shows.chain(tally.chain)
		cue("Hit", { hazard = row.item.hazard, x = row.x, y = row.y })
		cue("ChainBroke", tally.chain)
	elseif what == "smash" or what == "swallow" then
		items:Smash(row)
		flight.tricks:Hit(what, flight.frame * Vector3.new(row.item.x, row.item.y, -4))
		stage.Sound:Play(if what == "smash" then "shatter" else "pop")
		stage.Fx:Burst("smack", flight.frame * Vector3.new(row.item.x, row.item.y, -8), { size = 1 })
		stage.Buzz("medium")
		blink(true)
		shows.stars(stars())
	elseif what == "glow" then
		items:Caught(row)
		blink(true)
		stage.Sound:Note(tally.glow + 3, { volume = 1 })
		stage.Buzz("light")
		stage.Camera:Kick({ fov = 3 })
		outside(flight.egg, "Odds", tally.glow)
		shows.chain(tally.glow)
		cue("Glow", tally.glow)
	elseif what == "cell" then
		stage.Sound:Play("weather")
		stage.Fx:Burst("floor." .. stage.Fx:Craft(), flight.flyer.Middle().Position, { size = 1.4 })
		stage.Camera:Kick({ fov = 7 })
		stage.Buzz("medium")
		outside(flight.egg, "Charge", flight.coat)
		cue("Charged", flight.coat)
	end
	flight.chain = tally.chain
end

-- ─── Tricks ──────────────────────────────────────────────────────────────────────────

function Flight._trick(slot: number)
	local flight = now
	if not flight or flight.phase ~= "climb" then
		return
	end
	local use = flight.leg:Use(slot)
	if not use then
		return
	end
	local pet = flight.plan.crew[slot]
	local act = flight.tricks:Start(use, pet.line)
	local finale = act and act.finale
	flight.waiting[slot] = true
	stage.Buzz("medium")
	shout(
		if finale then finale.name elseif use.duet then "DUET!" else TrickRows.ById[use.id].name,
		Lines.ById[pet.line].glow,
		if use.duet then 0.95 else nil
	)
	if use.id == "updraft" or (use.duet and flight.tally.chain ~= flight.chain) then
		items:Fill(flight.tally.chain, Laws.place(Laws.metres(flight.way:UpZ(flight.leg.Now * flight.pace))))
		shows.chain(flight.tally.chain)
	end
	flight.chain = flight.tally.chain
	cue("Trick", {
		slot = slot,
		line = pet.line,
		trick = use.id,
		duet = use.duet,
		seconds = if TrickRows.ById[use.id].by == "time" then use.amount else 0,
	})
end

-- Another you, made of light: Echo, and the Twin Planks of the Deep Sky.
local function twin(on: boolean, colour: Color3?)
	local flight = now
	if on and not flight.twin then
		flight.twin = Flyer.new({ parent = folder, reduced = reduced(), character = nil })
		for _, part in flight.twin.Folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Color = LIGHT
				part.Material = Enum.Material.SmoothPlastic
				part.Transparency = max(part.Transparency, 0.12)
			end
		end
		local rim = flight.twin.Rim
		rim.FillColor, rim.FillTransparency, rim.OutlineColor = LIGHT, 0.45, WHITE
		flight.twin:Pose("fly")
	end
	if on then
		flight.twin.Rim.FillColor = colour or LIGHT
	end
	flight.twins = on
	flight.view.Pair = on
	if flight.twin then
		flight.twin:Seen(on)
	end
end

-- ─── The body in the air ─────────────────────────────────────────────────────────────

local function wear(flyer: any, frame: CFrame, body: CFrame, wind: Vector3, vx: number, vy: number)
	flyer:Wind(wind, vx, vy, frame.XVector, frame.YVector)
	-- The body turns around its middle, not around its feet.
	flyer:Place(body * CFrame.new(0, -flyer.Doll.Height * 0.55, 0))
end

local function blinks(dt: number, frame: CFrame, x: number, y: number)
	local rim, shine = now.flyer.Rim, now.shine
	if shine > 0 then
		now.shine = max(0, shine - dt * 7)
		rim.FillTransparency = 1 - 0.6 * now.shine
	end
	for _, row in now.blinks do
		if row.on then
			row.age += dt
			local u = row.age / 0.24
			if u >= 1 then
				row.on = false
				things:Move(row.thing, CFrame.new(0, -5000, 0))
			else
				local open = 1 - (1 - u) ^ 2
				local spot = frame * Items.fold(x, y, items.Bend) * CFrame.new(0, 0, 1 + 2 * u)
				things:Move(row.thing, spot, 0.45 + 0.75 * open)
			end
		end
	end
end

-- The trail this player wears. On the way up it is seen from right behind, on the way down from the front.
local function tail(flight: any)
	if flight.trail then
		flight.trail:Stop()
	end
	local scarf = flight.flyer.Folder:FindFirstChild("Scarf")
	flight.trail = Tail.new(stage, things, scarf, flight.plan.trail, { near = true, size = flight.flyer.Up })
end

-- The picture of a leg at the moment `t` of its course.
local function draw(dt: number, t: number)
	local flight = now
	local leg, view, flyer = flight.leg, flight.view, flight.flyer
	local down = flight.phase == "dive"
	local at = if down then downAt else upAt
	local frame = at(t, 0)
	flight.frame = frame
	local x, y = leg.X, leg.Y
	view.VX = leg.VX

	flyer:Pass(if flight.hold > 0 then flight.real else dt) -- a world that holds its breath: the flyer does not
	if flight.wobble > 0 then
		flight.wobble -= dt
	end
	view.Roll = if flight.wobble > 0 then sin(flight.wobble * 26) * 6 * flight.wobble / Config.WOBBLE else 0
	flight.punch = max(0, flight.punch - dt * 5)

	local body, wind = nil, -frame.LookVector
	if down then
		local near = flight.near
		local calm = 1 - near -- into the middle of the pad
		x, y = x * (1 - near ^ 3), y * (1 - near ^ 3)
		view.X, view.Y = x, y
		-- On the belly; under the open scarf upright.
		local face =
			CFrame.fromMatrix(Vector3.zero, frame.XVector, Vector3.yAxis, frame.XVector:Cross(Vector3.yAxis))
		local flat = frame.Rotation * CFrame.Angles(math.rad(12), 0, 0)
		body = CFrame.new((frame * CFrame.new(x, y, 0)).Position) * flat:Lerp(face, smooth(near * 1.6))
		wind = (-frame.LookVector):Lerp(Vector3.yAxis, near).Unit
		wear(flyer, frame, body, wind, leg.VX * calm, leg.VY * calm)
	else
		local bend = items.Bend
		local spot = Items.fold(x, y, bend)
		view.X, view.Y = x * (1 - bend), y
		view.Lift = Items.Planet * bend
		view.Turn = if bend > 0 then -x / Config.PLANET * 2 * math.pi * bend else 0
		body = frame * spot * rise(frame)
		local early = smooth(t / 0.5)
		if early < 1 then -- out of the stand on the plank
			local from = flight.start.from.Rotation
			local feet = frame.Position + Vector3.new(0, flyer.Doll.Height * 0.55, 0)
			body = (CFrame.new(feet) * from):Lerp(body, early)
		end
		local turn = flight.smash:Step(t, flight.holes, flight.first, flight.hold)
		if turn then
			body *= turn
		end
		wear(flyer, frame, body, wind, leg.VX, leg.VY)
	end
	flight.body = body
	if flight.twins and flight.twin then
		local other = frame * CFrame.new(-x, y, 0) * rise(frame)
		flight.twin:Pass(dt)
		wear(flight.twin, frame, other, wind, -leg.VX, leg.VY)
	end

	view.Frame = frame
	local studs = (frame.Position - (flight.last or frame.Position)).Magnitude
	if dt > 0 and flight.last then
		view.Speed += (clamp(studs / dt / 330, 0, 1) - view.Speed) * min(1, dt * 3)
	end
	flight.last = frame.Position

	items:Step(dt, t, leg, flyer.Middle())
	if flight.trail then
		flight.trail:Step(dt, frame, body.Position)
	end
	blinks(dt, frame, x, y)
end

-- ─── The climb ───────────────────────────────────────────────────────────────────────

local function rules(flight: any, place: number)
	if place == flight.place then
		return
	end
	flight.place = place
	local rule = Rules.ruleAt(flight.plan, place)
	if rule and rule ~= flight.rule then
		stage.Sound:Play("rule")
	end
	flight.rule = rule
	flight.leg.Quick = if rule == "thick" then SOFT else flight.quick
	flight.leg.Round = rule == "planet"
	if steer.Round and rule ~= "planet" then
		steer:Reset(flight.leg:_wrap(steer.X), steer.Y)
	end
	steer.Round = rule == "planet"
	flight.lamp.Enabled = rule == "night"
	local over = rule == "mirror"
	if steer.Flip ~= over then
		steer.Flip = over
		steer:Reset(-steer.X, -steer.Y)
	end
	flight.over = over
	twin(rule == "twins")
	shows.from(Laws.floor(place))
	shows.to(Laws.floor(place + 1))
end

local rocket: () -> ()
local land: () -> ()
local home: (any?) -> ()

local function gauges(flight: any, metres: number)
	flight.tell += 1
	if flight.tell % 3 == 0 then
		shows.metres(metres)
	end
	local tally, t = flight.tally, flight.leg.Now
	for slot, pet in flight.plan.crew do
		local wait = Tally.wait(tally, slot, t)
		local fill = 1 - wait / TrickRows.COOLDOWN[pet.strength]
		if fill >= 1 or flight.tell % 4 == slot then
			flight.fills[slot](floor(fill * 50 + 1e-6) / 50)
		end
		if wait <= 0 and flight.waiting[slot] then
			flight.waiting[slot] = nil
			stage.Sound:Play("ready")
			cue("TrickReady", slot)
		end
	end
end

local function fly(real: number, dt: number)
	local flight = now
	local leg = flight.leg
	local camera = Workspace.CurrentCamera
	local hx, hy = steer:Step(real, camera.ViewportSize)
	flight.real = real
	if flight.hold > 0 then
		flight.hold -= real
	else
		leg:Step(real, hx, hy)
		for index = 1, leg.Count do
			local row = leg.Events[index]
			if row.what ~= "past" then
				event(row)
			end
		end
		if leg.Freed then -- the thread snaps, the last of the clay drops
			stage.Sound:Play("pop")
			flight.flyer:Kick(420)
			cue("Free", { hazard = leg.Freed })
		end
	end
	if flight.hot then
		if leg.Now > flight.tally.fever then
			fever(false)
		elseif flight.tell % 10 == 0 then -- moments and tricks use the rim too, and the next world has another colour
			flight.rim = stage.Fx.FEVER[stage.Fx:Craft()] or flight.rim
			stage.Fx:Edge(flight.rim, 0.42 - 0.1 * (stage.Beat() % 1))
			stage.Fx:Lines(0.45)
		end
	end
	-- A held picture stands still and then runs after the course.
	if dt <= 0 then
		flight.behind += leg.Now - leg.Before
		return
	end
	flight.behind *= exp(-real * 26)
	draw(dt, max(0, leg.Now - flight.behind))
end

-- Higher than any flight of this day (UTC), but not than all of them: a smaller cheer, no line in the sky.
local function daily(flight: any): boolean
	local today = ctx.Store:Get("profile.Worlds.today")
	return today ~= nil and today.day == floor(ctx:Now() / DAY) and flight.metres > today.metres * 1.0001
end

local function climbing(real: number, dt: number)
	local flight = now
	local leg = flight.leg
	fly(real, dt)
	local z = flight.way:UpZ(leg.Now * flight.pace)
	local metres = Laws.metres(z) + flight.blown
	rules(flight, floor(z) + 1)
	gauges(flight, metres)
	flight.view.Over += ((if flight.over then 1 else 0) - flight.view.Over) * min(1, dt * 5)
	local hole = 0
	for _, at in flight.holes do -- half a second before, a third after: that long the floor could be in between
		local beside = leg.Now - at
		hole = max(hole, 1 - (if beside < 0 then -beside / 0.55 else max(0, beside - 0.12) / 0.35))
	end
	flight.view.Hole = smooth(hole)
	local named = if flight.hold > 0 or (flight.titled and leg.Now < flight.titled) then 1 else 0
	flight.view.Named += (named - flight.view.Named) * min(1, real * (if named == 1 then 9 else 3))
	flight.view.Tide = if flight.rule == "tide"
		then sin(leg.Now / Config.TIDE.seconds * 2 * math.pi) * -5
		else 0
	local bend = if flight.rule == "planet" then 1 else 0
	items.Bend = if math.abs(items.Bend - bend) < 0.02
		then bend
		else items.Bend + (bend - items.Bend) * min(1, dt * 6)
	if dt > 0 then
		flight.tricks:Step(
			dt,
			{ now = leg.Now, leg = leg, at = upAt, frame = flight.frame, body = flight.body, real = real }
		)
	end
	things:Flush()
	flight.sender:Step(real, leg, 1)
	local hold = outside("Worlds", "Climb", leg.Now * flight.pace)
	if hold and hold > 0 then
		flight.hold = max(flight.hold, hold)
		flight.titled = leg.Now + TITLE
		if shows.wordLeft > 0 then
			shows.wordLeft = 0
			shows.wordSize:Set(0)
			shows.wordSize:To(0)
		end
	end
	if leg.Done then
		rocket()
	end
end

-- ─── The top ─────────────────────────────────────────────────────────────────────────

function rocket()
	local flight = now
	local leg, plan, tally = flight.leg, flight.plan, flight.tally
	flight.phase = "rocket"
	flight.age = 0
	fever(false)
	flight.tricks:Clear()
	twin(false)
	for _, remove in flight.removes do
		remove()
	end
	flight.removes = {}
	flight.metres = Rules.metres(plan, tally.rings)
	flight.base = Laws.metres(flight.way:UpZ(leg.Now * flight.pace)) + flight.blown
	flight.best = ctx.Store:Get("profile.Worlds.best") or 0
	flight.today = daily(flight) -- asked before the answer of the server says how high this one was
	flight.way:Rocket(Laws.z(flight.metres))
	flight.sender:Ask("Top", function()
		return leg:Packet(plan.id, { t = floor(leg.Finish * 100 + 0.5) })
	end, function(answer)
		flight.answer = answer
		if now == flight and flight.metres ~= answer.metres then
			flight.metres = answer.metres
			if flight.phase == "dive" then
				Flight._correct()
			elseif flight.phase == "ladder" or flight.phase == "gift" then
				shows.metres(answer.metres)
			end
		end
	end, function(at)
		leg:Heard(at)
	end)
	-- The beads line up under the feet: one shot for each ring, at most twelve shots.
	flight.shots = clamp(tally.rings, 0, 12)
	flight.fired = 0
	items:Course(nil, function(_, studs)
		return flight.frame * CFrame.new(0, 0, -studs)
	end)
	items:Fill(flight.shots, flight.place or 1)
	flight.flyer:Pose("float")
	stage.Fx:Lines(0)
	stage.Band:Hush({ roll = 0.5 })
	flight.topCamera = stage.Camera:Take({
		name = "FlightTop",
		priority = 40,
		blend = 0.7,
		step = Film.top(flight.view, reduced()),
	})
	flight.view.Aside = if ctx.Prefs.LeftHanded() then -1 else 1
	flight.view.Near = 0
	if ctx.UI.Hud.Current() == "flight" then
		cue("Peak", tally.rings)
	end
end

local function record()
	local flight = now
	local at = flight.frame.Position
	stage.Moment("record", at)
	shout("NEW RECORD!", GOLD, 1.8)
	-- A line painted across the sky at this height, always square to the camera.
	flight.line.Size = Vector3.new(260, 0.22, 0.22)
	flight.lined = at - Vector3.new(0, 3.6, 0)
end

local function best()
	local at = now.frame.Position
	stage.Sound:Play("perfect")
	stage.Fx:Burst("stars", at, { size = 2 })
	stage.Buzz("light")
	shout("BEST OF TODAY!", WHITE, 1.4)
end

local function ladder()
	local flight = now
	flight.phase, flight.age = "ladder", 0
	flight.recorded = flight.recorded or false
	shows.metres(flight.metres)
	shows.picking(true)
	shows.wordLeft = min(shows.wordLeft, 0.01) -- the nests need the room
	stage.Band:Hush({ chord = true })
	stage.Sound:Play("breath")
	local place = Laws.place(flight.metres)
	local places = min(place, Laws.WORLDS)
	local best = if flight.answer then flight.answer.nest else places
	flight.nestBest = best
	flight.ladder = Ladder.open(ctx, {
		places = places,
		best = min(best, places),
		size = place,
		seconds = CHOICE,
		pick = function(nest)
			flight.nest = nest
		end,
	})
	cue("NestsShown", places)
end

local function eggOf(nest: number, size: number): any
	local made = outside("Eggs", "New", nest, size)
	if made then
		return made
	end
	local thing = things:Take("egg", "flight/egg", nil, 1)
	local egg = { Studs = 3.6, grow = 0.1 }
	function egg.Place(_, cframe: CFrame)
		if thing then
			things:Move(thing, cframe, 1)
		end
	end
	function egg.Destroy()
		if thing then
			things:Give(thing)
			thing = nil
		end
	end
	return egg
end

-- Nothing to choose: silence, and the one egg floats down into the arms. more.quiet: it waits up there so much longer.
local function gift()
	local flight = now
	local quiet = clamp(flight.start.more and flight.start.more.quiet or 0, 0, 4)
	local places = min(Laws.place(flight.metres), Laws.WORLDS)
	flight.phase, flight.age = "gift", -quiet
	flight.nest = min(if flight.answer then flight.answer.nest else places, places)
	shows.metres(flight.metres)
	shows.wordLeft = min(shows.wordLeft, 0.01)
	stage.Band:Hush({ roll = GIFT + quiet })
	stage.Sound:Play("breath")
	flight.egg = eggOf(flight.nest, Laws.place(flight.metres))
	cue("EggGiven", { seconds = GIFT + quiet })
end

local function giving()
	local flight = now
	local flyer, age = flight.flyer, flight.age
	local u = clamp((age - 0.15) / GIVEN, 0, 1)
	if u < 1 then
		-- A feather's way down: from side to side, slower and slower, and turning.
		local arms, off = flyer.Arms(), 1 - smooth(u)
		local side = arms.RightVector * sin(u * 7.5) * 3.4 * off
		local cframe = CFrame.new(arms.Position + Vector3.new(0, 13 * off, 0) + side)
			* arms.Rotation
			* CFrame.Angles(0, (1 - u) * 5, sin(u * 7.5) * 0.35 * off)
		outside(flight.egg, "Place", cframe)
		-- While the egg still waits (more.quiet) she looks at whoever films her.
		gaze(flyer, if age < 0 then Workspace.CurrentCamera.CFrame.Position else cframe.Position)
		if u > 0.55 and not flight.reach then
			flight.reach = true
			flyer:Pose("reach")
		end
	elseif not flight.given then
		flight.given = true
		flyer:Hold(flight.egg)
		flyer:Pose("hug")
		flight.punch = 0.6
		stage.Sound:Play("clunk", { pitch = 1.3, volume = 0.7 })
		stage.Fx:Burst("hearts", flyer.Arms().Position, { size = 1.2 })
		stage.Fx:Burst("sparkle", flyer.Arms().Position, { size = 1.4, colour = GOLD })
		stage.Buzz("light")
	end
	if flight.given then
		gaze(flyer, flyer.Arms().Position)
	end
	flight.view.Close = smooth(age / 1.2)
	if age >= GIFT then
		if flight.answer then
			flight.nest = min(flight.answer.nest, Laws.place(flight.metres), Laws.WORLDS)
		end
		Flight._dive()
	end
end

local function topping(real: number, dt: number)
	local flight = now
	flight.age += dt
	local age, turn = flight.age, flight.plan.turn
	local rising = flight.phase == "rocket"
	local share = 1
	if rising then
		local shots, first, last = flight.shots, min(0.35, turn * 0.2), turn * 0.82
		local due = if shots == 0
			then 0
			else floor(clamp((age - first) / (last - first), 0, 1) * shots + 1e-6)
		while flight.fired < due do
			flight.fired += 1
			local rung = flight.fired
			local reached = flight.base + (flight.metres - flight.base) * rung / shots
			items:Fire()
			stage.Fx:Burst("rocket", flight.frame * CFrame.new(0, -4, 0), { size = 1.1 })
			stage.Sound:Play("rocket", { pitch = 0.8 + 0.05 * rung })
			stage.Sound:Note(rung + 1, { volume = 1 })
			stage.Buzz("light")
			stage.Camera:Shake(0.12 + 0.02 * rung)
			flight.punch = 1
			cue("RingFired", rung, reached)
		end
		flight.rise += (due / max(shots, 1) - flight.rise) * min(1, dt * 9)
		share = if shots == 0 then smooth(age / turn) else flight.rise
		shows.metres(flight.base + (flight.metres - flight.base) * share)
		if flight.plan.opens and not flight.recorded and age > last then
			if flight.metres > flight.best * 1.0001 then
				flight.recorded = true
				flight.painted = true
			elseif flight.today then
				flight.recorded = true
				best()
			end
		end
	end
	if dt > 0 then
		flight.punch = max(0, flight.punch - dt * 5)
		local peak = flight.way:Push(if rising then share else 1)
		local right = Vector3.new(peak.XVector.X, 0, peak.XVector.Z).Unit
		local up = Vector3.yAxis
		-- An upright window: x away from the tower, "ahead" is up.
		local bob = Vector3.new(0, 0.35 * sin(age * 2.2), 0)
		local offset = (1 - smooth(age / 0.8))
		if rising and offset > 0 then
			peak += peak.XVector * flight.leg.X * offset + peak.YVector * flight.leg.Y * offset
		end
		flight.frame = CFrame.fromMatrix(peak.Position + bob, right, right:Cross(up), -up)
		if flight.painted then
			flight.painted = nil
			record()
		end
		if flight.lined then
			local across = Workspace.CurrentCamera.CFrame.RightVector
			flight.line.CFrame =
				CFrame.fromMatrix(flight.lined, Vector3.new(across.X, 0, across.Z).Unit, Vector3.yAxis)
		end
		flight.view.Frame = flight.frame
		if flight.phase == "ladder" then
			flight.view.Near += (1 - flight.view.Near) * min(1, dt * 3)
		end
		-- Turned to the view, that is to the camera.
		local face = CFrame.fromMatrix(flight.frame.Position, -right, up)
		local lift = CFrame.new(0, flight.punch * 0.8, 0)
		local turned = flight.body:Lerp(face * lift, min(1, dt * 7))
		flight.body = CFrame.new((face * lift).Position) * turned.Rotation
		flight.flyer:Pass(dt)
		local wind = if rising
			then -up
			elseif flight.phase == "gift" then (-up * 0.8 - flight.body.LookVector).Unit -- not across the egg
			else (-up * 0.5 + flight.frame.XVector).Unit
		wear(flight.flyer, flight.frame, flight.body, wind, 0, 0)
		flight.leg.X, flight.leg.Y = 0, 0
		items:Step(dt, flight.leg.Now + age, flight.leg, flight.flyer.Middle())
		if flight.trail then
			flight.trail:Step(dt, flight.frame, flight.body.Position)
		end
		blinks(dt, flight.frame, 0, 0)
	end
	things:Flush()
	if rising then
		if age >= turn then
			if flight.plan.egg == false then -- there is nothing to pick up
				flight.nest = min(Laws.place(flight.metres), Laws.WORLDS)
				Flight._dive()
			elseif flight.plan.nest == false then -- one egg, nothing to choose
				gift()
			else
				ladder()
			end
		end
	elseif flight.phase == "gift" then
		giving()
	else
		flight.ladder:Step(real)
		if flight.nest then
			Flight._dive()
		end
	end
end

-- ─── The dive ────────────────────────────────────────────────────────────────────────

local function coatOver(nest: number): string?
	local eggs = ReplicatedStorage.Systems:FindFirstChild("Eggs")
	local weather = eggs and eggs:FindFirstChild("Weather")
	if not weather then
		return nil
	end
	local store = ctx.Store
	local coats = 0
	for _, pet in store:Get("profile.Pets.pets") or {} do
		if type(pet) == "table" and type(pet.coats) == "table" then
			for _ in pet.coats do
				coats += 1
			end
		end
	end
	local place = Laws.place(now.metres)
	return (require(weather) :: any).over(nest, ctx:Now(), {
		open = store:Get("profile.Worlds.open") or 1,
		hatched = store:Get("profile.Eggs.hatched") or 0,
		coats = coats,
		storm = Rules.ruleAt(now.plan, place) == "storm",
	})
end

-- The weather beside the way home is a thing of lane eggs; without it the world's own ring is shown.
local function wreath(course: any)
	local flight = now
	if flight.cell then
		outside(flight.cell, "Destroy")
		flight.cell = nil
	end
	for _, item in course.items do
		if item.kind == "cell" then
			flight.cell = outside("Eggs", "Cell", flight.coat, item.size)
		end
	end
	items.Bare = flight.cell ~= nil
end

function Flight._dive()
	local flight = now
	local plan, nest = flight.plan, flight.nest
	flight.phase, flight.age, flight.near = "dive", 0, 0
	gaze(flight.flyer, nil)
	local empty = plan.egg == false
	flight.coat = if empty then nil else coatOver(nest)
	local course = Course.dive(plan, flight.metres, flight.coat)
	local tally = flight.tally
	tally.windows, tally.lasso, tally.bubbles = {}, 0, {}
	flight.climb = flight.leg
	flight.leg = Leg.new({ plan = plan, course = course, tally = tally, down = true })
	flight.fall = flight.way.Dive / course.seconds
	flight.behind, flight.last = 0, nil
	steer.Flip = false
	steer:Reset(0, 0)
	items:Clear()
	items:Course(course, downAt)
	items.Tilt = CFrame.identity
	flight.lined, flight.line.CFrame = nil, CFrame.new(0, -5000, 0)
	shows.chain(0)
	shows.picking(false)

	local seen = flight.coat
	flight.sender:Ask("Pick", function()
		return { id = plan.id, nest = nest, coat = seen }
	end, function(answer)
		flight.picked = answer
		if now == flight and flight.phase == "dive" then
			local coat = answer.coat or nil
			if coat ~= flight.coat or answer.nest ~= nest then
				flight.coat, flight.nest = coat, answer.nest
				Flight._correct()
			end
		end
	end)

	if empty then
		flight.flyer:Pose("fall")
	else
		if not flight.egg then
			flight.egg = eggOf(nest, Laws.place(flight.metres))
			flight.nestThing = things:Take("nest", look(nest).nest, look(nest).colour, 1)
		end
		flight.flyer:Hold(flight.egg)
		flight.flyer:Pose("carry")
	end
	wreath(course)
	outside("Worlds", "Turn", flight.way, nest)
	stage.Sound:Play("whoosh")
	stage.Band:Bang()
	stage.Band:Energy(0.7)
	stage.Buzz("medium")
	flight.diveCamera = stage.Camera:Take({
		name = "FlightDive",
		priority = 30,
		blend = 0, -- it begins where the camera is
		step = Film.dive(flight.view, reduced()),
	})
	flight.view.Near = 0
	flight.climbCamera:Release()
	flight.topCamera:Release(0) -- the camera of the dive swings over from there by itself
	flight.trail:Stop()
	flight.trail = nil
	if plan.trail then
		tail(flight)
	end
	flight.climbCamera, flight.topCamera = nil, nil
	cue("DiveBegan", { nest = nest, coat = flight.coat })
end

-- The server knows better how high it was, or which weather: the same dive again on its course.
function Flight._correct()
	local flight = now
	local course = Course.dive(flight.plan, flight.metres, flight.coat)
	flight.leg:Rebase(flight.plan, course)
	flight.fall = flight.way.Dive / course.seconds
	items:Course(course, downAt)
	wreath(course)
	shows.chain(flight.tally.glow)
end

local function canopy(dt: number)
	local flight = now
	local flyer = flight.flyer
	if not flight.canopy then
		flight.canopy = things:Take("canopy", "flight/canopy", nil, 1)
		flight.target = things:Take("target", "flight/target", nil, 1)
		flight.puff = 0
		flyer:Pose("open")
		stage.Sound:Play("parachute")
		stage.Fx:Burst("feathers", flyer.Middle().Position, { size = 2 })
		stage.Camera:Kick({ fov = -10, push = -2 })
		stage.Buzz("medium")
		cue("PadNear", flight.leg.Finish - flight.leg.Now)
	end
	flight.puff += dt
	local u = min(1, flight.puff / 0.55)
	local open = 1 - (1 - u) ^ 2 * math.cos(u * 9) -- springs open, a little too far
	if flight.canopy then
		local swing = CFrame.Angles(sin(flight.age * 2.4) * 0.12, 0, sin(flight.age * 1.9) * 0.16)
		things:Move(flight.canopy, CFrame.new(flyer.Middle().Position) * swing, max(0.05, open))
	end
	if flight.target then -- closes around the middle of the pad at the very moment the feet touch it
		local left = clamp((flight.leg.Finish - flight.leg.Now) / OPENS, 0, 1)
		local flat = CFrame.new(pad() + Vector3.new(0, 0.5, 0)) * CFrame.Angles(math.pi / 2, 0, 0)
		things:Move(flight.target, flat, 0.45 + 3.2 * left)
	end
end

local function diving(real: number, dt: number)
	local flight = now
	local leg = flight.leg
	flight.age += dt
	local left = leg.Finish - leg.Now
	flight.near = 1 - clamp(left / OPENS, 0, 1)
	flight.view.Near = smooth((OPENS + 0.9 - left) / 1.1) -- the camera is down before the scarf opens
	fly(real, dt)
	if dt > 0 then
		if flight.nestThing then -- swings in front of the flyer, gives the egg, falls away
			local u = flight.age / 0.9
			local side = flight.view.Aside * 16 * (1 - smooth(u * 2.4))
			local drop = -max(0, flight.age - 0.45) ^ 2 * 90
			if u >= 0.45 and not flight.given then
				flight.given = true
				stage.Sound:Play("clunk")
				stage.Sound:Play("fall", { volume = 0.5 })
			end
			if u >= 1 then
				things:Give(flight.nestThing)
				flight.nestThing = nil
			else
				local under = CFrame.new(flight.flyer.Arms().Position)
					* CFrame.new(flight.frame.XVector * side)
				things:Move(flight.nestThing, under * CFrame.new(0, drop - 1.6, 0), 1)
			end
		end
		if flight.cell and leg.Cell then
			local item = leg.Course.items[leg.Cell]
			local wait = item.t - leg.Now
			if wait < 4 and wait > -item.stay then
				outside(
					flight.cell,
					"Place",
					downAt(leg.Now, max(0, wait * Sky.APPROACH)) * CFrame.new(item.x, item.y, 0)
				)
				outside(flight.cell, "Fill", leg.CellShare)
			elseif wait <= -item.stay then
				outside(flight.cell, "Destroy")
				flight.cell = nil
			end
		end
		if left <= OPENS then
			local beat = math.ceil(left / 0.5)
			if beat >= 1 and beat < (flight.aimed or 5) then -- four, three, two, one
				flight.aimed = beat
				stage.Sound:Play("aim", { pitch = AIM[beat] })
			end
			canopy(dt)
		end
	end
	things:Flush()
	flight.tell += 1
	if flight.tell % 3 == 0 then
		local z = max(0, flight.way:DownZ(leg.Now * flight.fall))
		shows.metres(Laws.metres(z))
		shows.from(Laws.floor(floor(z) + 1))
		shows.to(Laws.floor(floor(z) + 2))
	end
	flight.sender:Step(real, leg, 2)
	outside("Worlds", "Fall", leg.Now * flight.fall)
	if leg.Done then
		land()
	end
end

-- ─── Down ────────────────────────────────────────────────────────────────────────────

local function tapped()
	local flight = now
	if not flight or flight.tap or not flight.target then
		return
	end
	local leg = flight.leg
	local beside = if flight.phase == "down" then flight.age else leg.Now - leg.Finish
	if beside < -0.6 then
		return -- far too early: that was still steering
	end
	flight.tap = beside
	stage.Sound:Play("tap")
	if flight.phase == "down" then
		flight.check = true
	end
end

local function bullseye()
	local flight = now
	if flight.hitIt then
		local at = pad() + Vector3.new(0, 0.4, 0)
		stage.Moment("bullseye", at)
		stage.Fx:Burst("petals", at, { size = 3 })
		shout("BULLSEYE!", GOLD, 1)
		flight.flyer:Pose("cheer")
	elseif flight.tap then
		stage.Sound:Play("near")
	end
	cue("Touchdown", flight.hitIt)
end

function land()
	local flight = now
	flight.phase, flight.age = "down", 0
	-- Three quarters towards the camera: the egg is to be seen.
	local to = Workspace.CurrentCamera.CFrame.Position - pad()
	local spot = CFrame.lookAlong(pad(), Vector3.new(to.X, 0, to.Z).Unit) * CFrame.Angles(0, math.pi * 0.2, 0)
	flight.stand = spot
	flight.flyer:Wind(nil)
	flight.flyer:Pose("land")
	flight.flyer:Hold(nil)
	stage.Moment("land.light", spot.Position)
	stage.Fx:Edge(GOLD, 0)
	if flight.tap then
		flight.check = true
	end
end

-- Home: the server is asked for the sum first of all. Whatever else belongs to a landing comes after it, each for itself.
local function send(flight: any)
	local pay = outside("Pets", "Expect")
	local leg, id = flight.leg, flight.plan.id
	local tap = flight.tap and clamp(floor(flight.tap * 1000 + 0.5), -999, 999)
	local open = true
	local tell: any, answer: any = nil, nil
	local function say(result: any)
		if tell then
			local ok, why = pcall(tell, result and result.egg or nil)
			if not ok then
				warn("[Flight] the egg was not told: " .. tostring(why))
			end
		end
	end
	function flight.result(result: any?)
		if not open then
			return
		end
		open = false
		flight.sender:Stop()
		if late == id then
			late = 0
		end
		if pay then
			local _, root = person()
			local ok, why
			if result then
				ok, why = pcall(pay, root or pad(), result.stars)
			else
				ok, why = pcall(pay, pad())
			end
			if not ok then
				warn("[Flight] the stars were not shown: " .. tostring(why))
			end
		end
		answer = { result }
		say(result)
		if result then
			flight.sum(result)
			cue("Ended", result)
		end
	end
	late = id
	flight.sender:Ask(
		"Land",
		function()
			return leg:Packet(id, { tap = tap })
		end,
		flight.result,
		function(at)
			leg:Heard(at)
		end
	)
	local egg = flight.egg
	if egg and ctx:Get("Eggs") then
		flight.egg = nil
		tell = outside("Eggs", "Land", { egg = egg, at = flight.stand, bullseye = flight.hitIt })
		if not tell then -- nobody took it: it does not hang in the air
			outside(egg, "Destroy")
		elseif answer then -- the server was quicker
			say(answer[1])
		end
	end
end

local function standing(_real: number, dt: number)
	local flight = now
	flight.age += dt
	local flyer = flight.flyer
	flyer:Pass(dt)
	flyer:Place(flight.stand)
	if flight.egg then
		outside(flight.egg, "Place", flight.stand * CFrame.new(-3.4, 1.8, -0.6))
	end
	if not flight.checked and (flight.check or flight.age > GRACE) then
		flight.checked = true
		flight.hitIt = flight.tap ~= nil and math.abs(flight.tap) <= Config.BULLSEYE
		send(flight)
		bullseye()
		if not flight.hitIt then
			flyer:Pose("stand")
		end
	end
	if flight.canopy then -- sinks down behind the flyer, a scarf again
		local u = min(1, flight.age / 0.5)
		if u >= 1 then
			things:Give(flight.canopy)
			flight.canopy = nil
		else
			local fallen = CFrame.new(flight.stand.Position + Vector3.new(0, 3 - 5 * u, 0))
				* CFrame.Angles(u * 1.1, 0, 0)
			things:Move(flight.canopy, fallen * CFrame.new(0, 0, 3 * u), max(0.05, 1 - u * u))
		end
	end
	if flight.target then
		local flat = CFrame.new(pad() + Vector3.new(0, 0.5, 0)) * CFrame.Angles(math.pi / 2, 0, 0)
		things:Move(flight.target, flat, max(0.05, 0.45 * (1 - flight.age / 0.3)))
	end
	blinks(dt, flight.frame, 0, 0)
	things:Flush()
	if flight.checked and flight.age >= HOME then
		home()
	end
end

-- ─── Beginning and end ───────────────────────────────────────────────────────────────

-- Takes everything of the flight away. The Result may still be on its way.
local function clear()
	local flight = now
	now = nil
	for _, remove in flight.removes do
		remove()
	end
	if flight.ladder then
		flight.ladder:Close()
	end
	if flight.fire then
		flight.fire:Stop()
	end
	for _, name in { "climbCamera", "topCamera", "diveCamera" } do
		if flight[name] then
			flight[name]:Release(0.8)
		end
	end
	if flight.trail then
		flight.trail:Stop()
	end
	flight.stopGlass()
	if flight.stick then
		flight.stick:Disconnect()
	end
	flight.tricks:Destroy()
	if flight.egg then
		outside(flight.egg, "Destroy")
	end
	if flight.cell then
		outside(flight.cell, "Destroy")
	end
	if flight.twin then
		flight.twin:Destroy()
	end
	flight.flyer:Destroy()
	flight.extra:Destroy()
	items:Clear()
	things:Clear()
	stage.Fx:Edge(GOLD, 0)
	stage.Fx:Lines(0)
	table.clear(looks)
	steer.Flip = false
end

function home(whyNot: any?)
	local flight = now
	if not flight then
		return
	end
	local at = flight.stand or CFrame.new(pad()) * plot().Rotation
	clear()
	appear(at)
	shows.busy(false)
	ctx.UI.Hud:Mode("ranch")
	stage.Band:Resume()
	stage.Band:Energy(0.1)
	outside("Worlds", "Home")
	if whyNot then -- the flight is not one any more
		flight.sender:Stop()
		stage.Fx:Flash(WHITE, 0.4, 0.8)
		if flight.result then
			flight.result(nil)
		end
	end
end

-- Where the flight is, for companions, ghosts and names in the sky; nil on the ground. `t`: seconds of this leg, x and y in
-- the window, `frame`: the middle of the window in the world.
function Flight:Now(): any
	local flight = now
	return if flight
		then {
			phase = flight.phase,
			by = flight.plan.by,
			t = flight.leg.Now,
			x = flight.leg.X,
			y = flight.leg.Y,
			metres = shows.metres(),
			frame = flight.frame,
		}
		else nil
end

-- Another player as a flyer, to be posed and thrown away by who asks: { Place, Pose, Pass, Wind, Seen, Middle, Destroy }.
function Flight:Someone(character: Model): any
	local whose = Players:GetPlayerFromCharacter(character)
	local options = { character = character, critters = ctx.Critters, parent = folder, reduced = reduced() }
	return if whose then body(options, whose.UserId) else Flyer.new(options)
end

function Flight:Busy(): boolean
	return shows.busy()
end

function Flight:Flyer(): any
	if ready then
		return ready
	end
	if now then
		home("again")
	end
	shows.busy(true)
	local character = person()
	ready = body({
		character = character,
		critters = ctx.Critters,
		parent = folder,
		reduced = reduced(),
		kg = kilos,
	})
	vanish()
	return ready
end

function Flight:Release()
	if ready then
		ready:Destroy()
		ready = nil
		appear(nil)
		shows.busy(false)
	end
end

local function hud(flight: any)
	local UI = ctx.UI
	for slot, pet in flight.plan.crew do
		local fill = Live.Value(1)
		flight.fills[slot] = fill
		table.insert(
			flight.removes,
			UI.Hud:Add({
				id = "trick" .. slot,
				slot = "bottomRight",
				order = slot,
				modes = { "flight" },
				build = function()
					return UI.Trick({
						Name = "Trick" .. slot,
						Icon = ICONS[pet.trick],
						Text = TrickRows.ById[pet.trick].name,
						Fill = fill,
						Phase = slot * 0.2,
						Do = function()
							Flight._trick(slot)
						end,
					})
				end,
			})
		)
	end
end

function Flight:Begin(start: any)
	local flyer = self:Flyer()
	ready = nil
	local flight: any = {
		start = start,
		flyer = flyer,
		phase = "climb",
		view = {
			X = 0,
			Y = 0,
			VX = 0,
			Speed = 0.6,
			Roll = 0,
			Over = 0,
			Turn = 0,
			Lift = 0,
			Hole = 0,
			Named = 0,
			Close = 0,
			Tide = 0,
			Near = 0,
			Aside = 1,
		},
		hold = 0,
		behind = 0,
		chain = 0,
		streak = 0,
		wobble = 0,
		punch = 0,
		tell = 0,
		rise = 0,
		quick = nil,
		fills = {},
		waiting = {},
		removes = {},
		blinks = {},
		blinkNext = 1,
		shine = 0,
	}
	now = flight
	local plan = guess(start)
	flight.plan = plan
	flight.tally = Tally.new(plan, values())
	flight.chain = flight.tally.chain
	local course = climbOf(plan)
	flight.leg = Leg.new({
		plan = plan,
		course = course,
		tally = flight.tally,
	})
	flight.quick = flight.leg.Quick
	flight.sender = Sender.new(ctx.Net, plan.id, {
		Gone = function()
			if now == flight then
				home("gone")
			elseif flight.result then
				flight.result(nil)
			end
		end,
	})
	openWay(flight)
	flight.frame = upAt(0, 0)
	flight.view.Frame = flight.frame
	flight.view.Ground = start.from.Position.Y
	flight.body = start.from

	flight.extra = Instance.new("Folder")
	flight.extra.Name = "FlightLight"
	flight.extra.Parent = folder
	flight.line = Instance.new("Part")
	flight.line.Name = "Record"
	flight.line.Anchored, flight.line.CanCollide, flight.line.CanTouch, flight.line.CanQuery, flight.line.CastShadow =
		true, false, false, false, false
	flight.line.Material, flight.line.Color = Enum.Material.Neon, Glow.colour(GOLD, true)
	flight.line.CFrame = CFrame.new(0, -5000, 0)
	flight.line.Parent = flight.extra
	for index = 1, 5 do
		flight.blinks[index] = { thing = things:Take("pop", "flight/pop", nil, 5), on = false, age = 0 }
	end

	function flight.sum(result: any)
		Flight._sum(result, flight)
	end

	if #flyer.Friends ~= #plan.crew then
		flyer:Crew(start.crew or {})
	end
	flyer:Pose("fly")
	flight.smash = Smash.new(flyer, {
		stage = stage,
		seed = flight.plan.seed,
		calm = reduced(),
		shout = function(...)
			if not flight.hot then
				shout(...)
			end
		end,
	})
	flyer.Rim.FillColor = GOLD
	items:Clear()
	items.Tilt = CFrame.Angles(math.rad(-32), 0, 0)
	items:Course(course, upAt)
	items:Fill(flight.tally.chain, 1)
	flight.tricks = Tricks.new({
		stage = stage,
		things = things,
		items = items,
		flyer = flyer,
		kg = kilos,
		twin = twin,
		parent = folder,
	})
	flight.lamp = Instance.new("PointLight") -- on the scarf, for the Night Sky
	flight.lamp.Color, flight.lamp.Range, flight.lamp.Brightness = Color3.fromRGB(255, 226, 150), 46, 3
	flight.lamp.Shadows, flight.lamp.Enabled = false, false
	flight.lamp.Parent = flyer.Folder:FindFirstChild("Scarf")
	steer.Round, steer.Flip = false, false
	steer:Reset(0, 0)

	shows.stars(0)
	shows.chain(flight.tally.chain)
	shows.metres(0)
	hud(flight)
	rules(flight, 1)
	ctx.UI.Hud:Mode("flight")
	local keys = {}
	for key in KEYS do
		table.insert(keys, key)
	end
	for key in TAKE do
		table.insert(keys, key)
	end
	for _, key in WAY do
		table.insert(keys, key)
	end
	table.insert(keys, "DPadUp")
	table.insert(keys, "DPadDown")
	flight.stopGlass = ctx.UI.Glass({
		Keys = keys,
		Down = function(finger)
			local key = finger.Key
			if not key then
				steer:Down(finger)
				if flight.phase == "dive" or flight.phase == "down" then
					tapped()
				end
			elseif flight.phase == "ladder" then
				if TAKE[key] then
					flight.ladder:Take()
				elseif key == "Up" or key == "W" or key == "DPadUp" then
					flight.ladder:Walk(1)
				elseif key == "Down" or key == "S" or key == "DPadDown" then
					flight.ladder:Walk(-1)
				end
			elseif flight.phase == "climb" then
				local button = KEYS[key] and ctx.UI.Hud:Find("trick" .. KEYS[key])
				if button then
					ctx.UI.Press(button, true)
				end
			elseif TAKE[key] then
				tapped()
			end
		end,
		Move = function(finger)
			steer:Move(finger)
		end,
		Up = function(finger)
			steer:Up(finger)
			local slot = finger.Key and KEYS[finger.Key]
			local button = slot and ctx.UI.Hud:Find("trick" .. slot)
			if button then
				ctx.UI.Press(button, false)
			end
		end,
	})
	-- A stick tells its place only by an event. It is the one connection, and ends with the flight.
	flight.stick = UserInputService.InputChanged:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick1 then
			steer:Stick(input.Position.X, input.Position.Y)
		end
	end)

	tail(flight)
	flight.climbCamera = stage.Camera:Take({
		name = "FlightClimb",
		priority = 30,
		blend = 0.45,
		step = Film.climb(flight.view, reduced()),
	})
	stage.Band:Energy(0.7)
	cue("Began", plan)
end

local function same(a: any, b: any): boolean
	if
		a.base ~= b.base
		or a.climb ~= b.climb
		or a.chain ~= b.chain
		or a.rule ~= b.rule
		or a.script ~= b.script
		or #a.crew ~= #b.crew
	then
		return false
	end
	for slot, pet in a.crew do
		local other = b.crew[slot]
		if pet.line ~= other.line or pet.trick ~= other.trick or pet.strength ~= other.strength then
			return false
		end
	end
	return true
end

function Flight:Answer(id: number, ok: boolean, answer: any)
	local flight = now
	if not flight or flight.plan.id ~= id then
		return
	end
	local plan = ok and type(answer) == "table" and answer.flight
	if not plan then
		stage.Sound:Play("rewind")
		home("refused")
		return
	end
	flight.sender:Known()
	local before = flight.plan
	flight.plan = plan
	flight.tally.plan = plan
	if not same(before, plan) and flight.phase == "climb" then
		local course = climbOf(plan)
		flight.leg:Rebase(plan, course)
		flight.tally = flight.leg.Tally
		openWay(flight)
		items:Course(course, upAt)
		flight.chain = flight.tally.chain
		items:Broke(min(flight.chain, items.Beads))
		items:Fill(flight.chain, flight.place or 1)
		for _, remove in flight.removes do
			remove()
		end
		flight.removes, flight.fills = {}, {}
		hud(flight)
		shows.chain(flight.chain)
	end
	flight.leg.Plan = plan
	if plan.trail ~= before.trail and flight.phase == "climb" then
		tail(flight)
	end
	shows.stars(stars())
end

-- The small sum at the edge: height, stars. It leaves by itself and is in nobody's way.
function Flight._sum(result: any, flight: any)
	local UI = ctx.UI
	if shows.gone then
		shows.gone()
	end
	local all = result.caught >= result.of and result.of > 0
	local remove
	remove = UI.Hud:Add({
		id = "result",
		slot = "top",
		order = 9,
		modes = { "ranch", "show" },
		build = function()
			return UI.Card({
				Name = "Result",
				Size = UDim2.fromOffset(214, 92),
				Children = {
					UI.Icon("flag", { Size = 30, Position = UDim2.fromOffset(0, 2) }),
					UI.Text({
						Text = Say.height(result.metres),
						Raw = true,
						Style = "head",
						Align = "left",
						Position = UDim2.fromOffset(40, 0),
						Size = UDim2.fromOffset(150, 34),
					}),
					UI.Icon("star", { Size = 30, Position = UDim2.fromOffset(0, 38) }),
					UI.Text({
						Text = if all
							then "Every star!"
							else { "Stars %s of %s", tostring(result.caught), tostring(result.of) },
						Style = "small",
						Align = "left",
						Position = UDim2.fromOffset(40, 38),
						Size = UDim2.fromOffset(156, 32),
					}),
				},
			})
		end,
	})
	shows.gone = function()
		shows.gone = nil
		remove()
	end
	shows.goneAt = 3.6
	stage.Sound:Play("tally")
	task.delay(0.18, function()
		stage.Sound:Play(if all then "fanfare" else "tally", { pitch = if all then 1 else 1.12 })
	end)
	flight.summed = true
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

local function step(dt: number)
	local paced = dt * stage.Time()
	if hidden then
		hidden:Step(dt)
	end
	if ready then
		ready:Pass(paced)
	end
	local flight = now
	if flight then
		local phase = flight.phase
		if phase == "climb" then
			climbing(dt, paced)
		elseif phase == "rocket" or phase == "ladder" or phase == "gift" then
			topping(dt, paced)
		elseif phase == "dive" then
			diving(dt, paced)
		else
			standing(dt, paced)
		end
	end
	shouting(dt)
	if shows.gone then
		shows.goneAt -= dt
		if shows.goneAt <= 0 then
			shows.gone()
		end
	end
	others:Step(dt, flight ~= nil)
end

function Flight.Preview(...: any): any
	return require(script.Preview).new(Flight, ...)
end

-- Any line at any strength in the running flight, for specs.
function Flight._show(...: any)
	require(script.Preview).show(Flight, ...)
end

-- Another trail in the running flight, for specs and pictures.
function Flight._trail(id: string?)
	now.plan.trail = id
	tail(now)
end

-- A flyer alone, for specs.
function Flight._flyer(character: any): any
	return Flyer.new({ character = character, critters = ctx.Critters, parent = folder, reduced = false })
end

-- The running flight, for specs and pictures.
function Flight._now(): any
	return now
end

function Flight.Init(context: any)
	ctx = context
	stage = ctx.Stage
	folder = ctx.Bin:Add(Instance.new("Folder"))
	folder.Name = "Flight"
	folder.Parent = Workspace
	shows = {
		busy = Live.Value(false),
		metres = Live.Value(0),
		from = Live.Value(0),
		to = Live.Value(100),
		stars = Live.Value(0),
		chain = Live.Value(0),
		picking = Live.Value(false), -- the nests stand where the chain is
		word = Live.Value(""),
		wordColour = Live.Value(WHITE),
		wordScale = Live.Value(0),
		wordLeft = 0,
	}
	things = Things.new(ctx.World.Kit, folder)
	items = Items.new({ things = things, stage = stage, look = look })
	steer = Steer.new()
	others = Others.new(ctx, folder, things, body)

	local UI = ctx.UI
	UI.Hud:Add({
		id = "height",
		slot = "top",
		order = 1,
		modes = { "flight" },
		build = function()
			return UI.Hud.Height({ Metres = shows.metres, From = shows.from, To = shows.to })
		end,
	})
	UI.Hud:Add({
		id = "caught",
		slot = "left",
		order = 1,
		modes = { "flight" },
		build = function()
			return UI.Stars({ Value = shows.stars, Width = 112 })
		end,
	})
	UI.Hud:Add({
		id = "chain",
		slot = "topRight",
		order = 1,
		modes = { "flight" },
		build = function()
			return UI.Hud.Chain({
				Value = function()
					return if shows.picking() then 0 else shows.chain()
				end,
			})
		end,
	})
	shows.wordSize = UI.Motion.spring(0, 4, 0.42, function(size)
		shows.wordScale(max(0, size))
	end)
	UI.Hud:Add({
		id = "word",
		slot = "top",
		order = 5,
		modes = { "flight" },
		build = function()
			return UI.Make("Frame", {
				Name = "Word",
				Size = UDim2.fromOffset(340, 56),
				BackgroundTransparency = 1,
				Visible = function()
					return shows.wordScale() > 0.05
				end,
				Children = {
					UI.Make("UIScale", { Scale = shows.wordScale }),
					UI.Text({
						Text = shows.word,
						Style = "huge",
						On = "sky",
						Colour = shows.wordColour,
						Size = UDim2.fromScale(1, 1),
						Rotation = -3,
					}),
				},
			})
		end,
	})

	-- The server ended a flight by itself: what was judged is paid.
	ctx.Net:On("Settled", function(result)
		local flight = now
		if flight and flight.plan.id == result.id then
			if not flight.result then
				home("settled")
				flight.sum(result)
				cue("Ended", result)
			end
			if flight.result then
				flight.result(result)
			end
		end
	end)
	ctx:OnStep(step, { name = "Fly" })
	ctx.Cue:Subscribe("HeroStudio.Changed", warm)
end

return Flight

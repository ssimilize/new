--[[
	Worlds, client: where the player is in the sky, and what changes when that changes.

	Reads     profile.Worlds.open (what was open at the launch), session.Ranch.plot
	Hears     Medal { rule, medal }: a toast
	Actions   none
	Cues      Entered { place, art, rule }, Opened place
	Screens   Tower
	API (design/CLIENTS.md, section 7)
		Worlds:Begin(way, { opens, rule, by })   the bang: what comes when. opens = false: this height opens nothing
		Worlds:Climb(t) -> hold?                 every frame. A number: a floor breaks that was closed until now; the course
		                                         clock waits so many seconds
		Worlds:Turn(way, nest)  Worlds:Fall(t)   the way down
		Worlds:Home()                            the ranch again
		Worlds:Items(place)                      names for World.Kit; may be others on the next flight
		Worlds:Look(place) -> row                whose art stands there today: a world, or the dream it wears (content/Dreams)
		Worlds:Rule(place) -> id?                the rule of a zone of the Deep Sky

	One gate: the floor bursts, light, song and interface change, the band starts its bar, all in one frame. Four worlds a
	second (the warp under a flight into the Deep Sky): only the bursts and the light.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Sky = require(replicated.Content.Sky)
local SkyRules = require(replicated.Content.SkyRules)
local WorldList = require(replicated.Content.Worlds).List

local DAY = 86400

local Banner = require(script.Banner)
local Vista = require(script.Vista)

type Any = any

local HOLD = 2 * Laws.BEAT -- the picture almost stands before a floor that was never broken
-- How long before that floor it stands: the floor is open by then and the new world is seen through the hole. In the
-- floor itself one thing would fill the whole picture. A floor with a lid of its own (Pack.Lid, place:Dough) is left alone.
local EARLY = Laws.BEAT -- a whole beat, or the bang after it would miss the music
local STILL = 0.06 -- speed of the world meanwhile
local QUICK = 0.9 -- seconds: two gates closer than this are the warp
local BLIP = 0.33 -- seconds between two blips of the warp: more in a row is a buzz

local MEDALS = { "Bronze medal: %s!", "Silver medal: %s!", "Gold medal: %s!" }

local Worlds = { Name = "Worlds", Screens = { "Tower" } } :: Any

local ctx: Any
local vista: Any
local place = 0 -- where the player is
local open = 1 -- the highest place that was open at the launch
local way: Any
local gates: { Any } = {} -- { place, t, first } of this climb or dive, in order
local nextGate = 1
local held: Any = nil -- { gate, left } while a new world holds its breath
local falling = false
local blip = 0 -- when on the way the last blip was
local rule: string? = nil

-- Its row of content/Worlds, or of the dream it wears today.
function Worlds:Look(number: number): Any
	return ctx.World.Stack:Look(number)
end

local function artOf(number: number): string
	return Worlds:Look(number).id
end

-- What the sky dreams today, up to where this player has been. Never while somebody flies.
local function wear()
	ctx.World.Stack:Wear(ctx:Now() // DAY, ctx.Store:Get("profile.Worlds.open") or 1)
end

function Worlds:Rule(number: number): string?
	local row = SkyRules.ofZone(Laws.zone(number))
	return if row then row.id else nil
end

function Worlds:Items(number: number): Any
	return ctx.World.Stack:Items(number)
end

-- Paints the sky of a place before the player gets there: about a second of work, a little of it in every frame.
local function ahead(number: number, draft: boolean?)
	local zone = Laws.zone(number)
	local paint = if draft then ctx.Stage.Sketch else ctx.Stage.Ahead
	paint(artOf(number), if zone > 0 then zone else nil)
end

-- ─── A new place ─────────────────────────────────────────────────────────────────

-- Light, dust, music, interface. `seconds` for the light.
local function enter(number: number, seconds: number)
	if number == place then
		return
	end
	place = number
	local id, zone = artOf(number), Laws.zone(number)
	local stage = ctx.Stage
	stage.World(id, seconds)
	if zone > 0 then
		stage.Light:Look(stage.Light.deep(id, zone), seconds)
	end
	ctx.UI.Skin(id)
	ctx.Cue:Publish("Entered", { place = number, art = id, rule = rule or Worlds:Rule(number) })
end

local function burst(gate: Any)
	local cframe = if falling then way:Down(gate.t) else way:Up(gate.t)
	ctx.World.Stack:Burst(gate.place, cframe, not falling)
	return cframe.Position
end

local function through(gate: Any)
	local at = gate.at or burst(gate)
	local stage = ctx.Stage
	local to = if falling then gate.place - 1 else gate.place
	if gate.quick then
		if math.abs(gate.t - blip) >= BLIP then
			blip = gate.t
			local index = table.find(gates, gate) or 1
			stage.Sound:Play("blip", { pitch = math.min(2, 1 + 0.1 * (index - 1)) })
		end
		enter(to, 0.2)
		stage.Fx:Flash(Color3.new(1, 1, 1), 0.12, 0.25)
		return
	end
	enter(to, 0.35)
	if falling then
		stage.Sound:Play("floor", { volume = 0.6 })
		stage.Fx:Flash(Worlds:Look(to).sky.horizon, 0.25, 0.4)
	else
		stage.Band:Bang()
		stage.Moment("floor", at, { colour = Worlds:Look(to).colours.base, normal = Vector3.yAxis })
		if not gate.first then
			Banner.Small(ctx, to)
		end
	end
end

-- ─── The way ─────────────────────────────────────────────────────────────────────

local function sortGates()
	table.sort(gates, function(a, b)
		return a.t < b.t
	end)
	for index, gate in gates do
		local before, after = gates[index - 1], gates[index + 1]
		gate.quick = (before ~= nil and gate.t - before.t < QUICK)
			or (after ~= nil and after.t - gate.t < QUICK)
		gate.first = gate.first and not gate.quick
		gate.early = if gate.first and not ctx.World.Stack:Lid(gate.place) then EARLY else nil
	end
	nextGate = 1
end

function Worlds:Begin(newWay: Any, options: Any)
	local o = options or {}
	way, falling, held, rule = newWay, false, nil, o.rule
	wear()
	open = if o.opens == false then math.huge else ctx.Store:Get("profile.Worlds.open") or 1
	gates = {}
	for number = 2, math.floor(way.Top) + 1 do
		local t = way:Crossing(number)
		if t then
			table.insert(gates, { place = number, t = t, first = number > open })
		end
	end
	sortGates()
	for index, gate in gates do
		if not gate.quick or index == #gates then -- nobody sees the skies of the warp
			ahead(gate.place)
		end
	end
	enter(1, 0.3)
	vista:Leave()
	ctx.World.Stack:On(way)
	ctx.World.Stack:Show(0, 0)
end

function Worlds:Climb(t: number): number?
	if not way or falling then
		return nil
	end
	ctx.World.Stack:Show(way:UpZ(t), t)
	local gate = gates[nextGate]
	if held or not gate or t < gate.t - (gate.early or 0) then
		return nil
	end
	nextGate += 1
	if not gate.first then
		through(gate)
		return nil
	end
	-- Never seen before: silence, the name, then the bang.
	if gate.early then
		gate.at = burst(gate)
	end
	held = { gate = gate, left = HOLD }
	open = math.max(open, gate.place)
	ctx.Stage.Slow(STILL, HOLD)
	ctx.Stage.Band:Hush({ roll = HOLD })
	Banner.Big(ctx, gate.place, HOLD)
	ctx.Cue:Publish("Opened", gate.place)
	return HOLD
end

function Worlds:Turn(newWay: Any, _nest: Any)
	if held then
		local gate = held.gate
		held = nil
		through(gate)
	end
	way, falling = newWay, true
	gates = {}
	for number = 2, math.floor(way.Peak) + 1 do
		local t = way:Falling(number)
		if t then
			table.insert(gates, { place = number, t = t })
		end
	end
	sortGates()
	-- The last rings may have carried on into the next place.
	local top = math.floor(way.Peak) + 1
	if top > place then
		for number = place + 1, top do
			ctx.World.Stack:Burst(number, way:Down(0), true)
		end
		enter(top, 0.3)
	end
	ctx.World.Stack:On(way, true)
end

function Worlds:Fall(t: number)
	if not way or not falling then
		return
	end
	ctx.World.Stack:Show(way:DownZ(t), t)
	while gates[nextGate] and t >= gates[nextGate].t do
		through(gates[nextGate])
		nextGate += 1
	end
end

function Worlds:Home()
	way, held, falling, rule = nil, nil, false, nil
	gates = {}
	wear()
	ctx.World.Stack:On(nil)
	ctx.World.Stack:Show(0)
	enter(1, 0.4)
	vista:Come()
	ahead((if open < math.huge then open else ctx.Store:Get("profile.Worlds.open") or 1) + 1) -- a gift flight opens nothing
end

-- The place the player is in, for screens.
function Worlds:Here(): number
	return math.max(1, place)
end

local function step(dt: number)
	if held then
		held.left -= dt
		if held.left <= 0 then
			local gate = held.gate
			held = nil
			through(gate)
		end
	end
	vista:Step(dt)
end

function Worlds.Init(context: Any)
	ctx = context
	place = 0
	way = nil
	vista = Vista.new(ctx)
	ctx.Bin:Add(function()
		vista:Destroy()
		Banner.Clear()
	end)
	-- A medal is won at the landing; it is told on the ranch, where the player can look it up on the tower.
	ctx.Net:On("Medal", function(won)
		local row = type(won) == "table" and SkyRules.ById[won.rule]
		local text = row and MEDALS[won.medal]
		if text then
			ctx.UI.Toast({ Text = { text, ctx.UI.Say(row.name) }, Icon = "crown", Kind = "good" })
			ctx.Stage.Sound:Play("tally", { pitch = 0.9 + 0.1 * won.medal })
		end
	end)
end

function Worlds.Start()
	ctx.World.Stack:Show(0)
	enter(1, 0)
	ctx.Store:WhenReady(function()
		wear()
		vista:At(Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1))
		vista:Come()
		-- While the player looks round at home: a draft of every sky that is known and of the next one, so that none is
		-- missing however fast the flight is, then the first ones finely.
		local last = math.min((ctx.Store:Get("profile.Worlds.open") or 1) + 1, #WorldList)
		for number = 2, last do
			ahead(number, true)
		end
		for number = 2, math.min(last, 4) do
			ahead(number)
		end
	end)
	ctx:OnStep(step, { name = "Gates" })
end

return Worlds

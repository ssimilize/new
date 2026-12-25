--[[
	Jelly, client: whoever falls on jelly in the lagoon is thrown back, and flies higher when she taps in time (Bouncer). The five
	gumdrops, the harp on the bridge and the piano in the frog (Frog) are played with the whole body, so is the toe in the sock (Sock); the bubbles of the goldfish
	are a lift (Fish). Medusa's heart and the wave of the cow lift everybody.

	Hears     Mount.Landed; the jump button (JumpRequest)
	Asks      Mount: Place Seen Size Busy Fling Solids World      Land: Floor Top At Water RegisterTop RegisterTide
	Cue       Bounced { x, y, z, recipe, tapped, high, count }      Song: the harp was played from end to end in time
	API
	  Jelly:Flight() -> flight | nil      what she is in the middle of
	  Jelly:Count() -> n                  landings in time, one after the other
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BigRows = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Jelly
local Beat = require(Shared.Beat)
local Clock = require(Shared.Clock)
local Place = require(Shared.Place)
local Toys = require(Shared.Toys)
local Bouncer = require(script.Bouncer)
local Fish = require(script.Fish)
local Frog = require(script.Frog)
local Glad = require(script.Glad)
local Hall = require(script.Hall)
local Heads = require(script.Heads)
local Hics = require(script.Hics)
local Night = require(script.Night)
local Show = require(script.Show)
local Sleepers = require(script.Sleepers)
local Sock = require(script.Sock)
local Sugar = require(script.Sugar)

local Jelly = { Name = "Jelly", Dependencies = { "Mount", "Land" } }

local NEAR = 900 -- studs from her face: further away nothing moves
local LIFTS = { 9, 16, 26, 40 } -- how high her heart throws each size
local DEEP = -60 -- below this she is in a room under the land
local WAVE = 45 -- and the wave of the cow, at its splash

local ctx: any, Mount: any, Land: any
local bouncer: any, show: any, frog: any, sock: any, hall: any, hics: any, sugar: any, fish: any, heads: any, night: any, glad: any, sleepers: any
local steps, harp = Toys.steps(), Toys.harp()
local was: number? = nil -- the beat of the last frame
local lastX: number? = nil -- where I was on the bridge

function Jelly:Flight(): any
	return bouncer and bouncer.flight
end
function Jelly:Count(): number
	return if bouncer then bouncer.count else 0
end

local function stick(): (number, number)
	local character = Players.LocalPlayer.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local way = human and human.MoveDirection
	return if way then way.X else 0, if way then way.Z else 0
end

-- Water that throws her back: the lagoon, and Whale Bay for whoever has brought its sea back (story). On a deck there is none.
local function wet(x: number, z: number): boolean
	if Mount.Deck and Mount:Deck() then
		return false
	elseif Place.water(x, z) then
		return true
	end
	local Story = if Place.bay(x, z) then ctx:Get("Story") else nil
	return Story ~= nil and Story:Land("jelly").step > 0
end

-- What is under this spot: the highest skin she can stand on, or the water, or the ground.
local function under(x: number, y: number, z: number): (number?, string?)
	local tall = BigRows.SIZES[Mount:Size() + 1].studs
	local reach = y + tall * 0.3 + 0.5
	local inside, what = frog:Under(x, z, reach)
	if not inside then
		inside, what = sock:Under(x, z, reach)
	end
	if not inside then
		inside, what = fish:Under(x, z, reach)
	end
	if not inside then
		inside, what = hall:Under(x, z, reach)
	end
	if inside then
		return inside, what
	end
	local solids = Mount:Solids()
	local best, thing
	if solids then
		best, thing = solids:Floor(x, z, y + tall * 0.3 + 0.5, tall)
	end
	local top = Land:Top(x, z)
	if top and top > (best or -math.huge) and y > top - tall * 0.3 - 0.5 then
		return top, if Place.face(x, z) then "jelly/bell" else "ground"
	end
	local ground, water = Land:Floor(x, z), Land:Water(x, z)
	if best and best > ground then
		return best, thing.recipe
	elseif ground < water - tall * 0.2 then -- she swims, more or less
		return math.max(ground, water - tall * 0.55), if wet(x, z) then "water" else "ground"
	end
	return ground, "ground"
end

local function aim(what: any): any
	local up = frog:Aim(what.recipe, what.x, what.z)
		or sock:Aim(what.recipe, what.tapped)
		or hall:Aim(what)
		or glad:Aim(what)
	if up then
		return up
	end
	local n = if what.recipe == "jelly/gum" then Place.step(what.x, what.z) else nil
	if not n then
		return nil
	end
	local to = Toys.step(steps, n, what.tapped)
	if not to then
		return nil
	end
	if to == Toys.OVER then
		local gate = Place.GATE
		return { x = gate.x, y = Land:Height(gate.x, gate.z), z = gate.z, high = gate.high }
	end
	local one = Place.STEPS[to]
	local tall = BigRows.SIZES[Mount:Size() + 1].studs
	local y, thing = Mount:Solids():Floor(one.x, one.z, math.huge, tall)
	for _ = 1, 6 do -- what hangs or stands over the gumdrop is not what she is thrown at
		if not y or thing.recipe == "jelly/gum" then
			break
		end
		y, thing = Mount:Solids():Floor(one.x, one.z, y - 1, tall)
	end
	y = y or Land:Height(one.x, one.z)
	return { x = one.x, y = y, z = one.z, high = math.max(0, y - what.y) + 12 + 4 * to }
end

local function cross(at: Vector3, beat: number)
	if not Place.bridge(at.X, at.Z) then
		lastX = nil
		return
	end
	if lastX then
		for _, rib in Toys.between(Place.RIBS, lastX, at.X) do
			local got = Toys.pluck(harp, rib, beat)
			show:Pluck(rib, got)
			if got.song then
				ctx.Cue:Publish("Song")
			end
		end
	end
	lastX = at.X
end

local function step(dt: number)
	local at = Mount:Place().Position
	local beat = ctx.Stage.LandBeat()
	local before = was or beat
	was = beat
	hics:Step(at, beat, before, dt)
	local far = math.sqrt((at.X - Place.X) ^ 2 + (at.Z - Place.Z) ^ 2)
	if far > NEAR then
		show:Clear()
		frog:Clear()
		sock:Clear()
		hall:Clear()
		sugar:Clear()
		fish:Clear()
		heads:Clear()
		night:Clear()
		glad:Clear()
		sleepers:Clear()
		return
	end
	show:Step(dt, beat, before, Clock.breath(ctx:Now()))
	heads:Step(Land:Hour())
	night:Step(at, Land:Dark(), ctx:Now(), Clock.pulse(beat))
	glad:Step(beat, dt)
	sleepers:Step(at, Clock.breath(ctx:Now()), dt)
	if hall:Here(at) then -- put there out of a jar: its room lets go before the hall is hers, or no pearl would throw her
		frog:Clear()
		sock:Clear()
	end
	hall:Step(at, beat)
	if hall:In() then
		bouncer:Step(dt)
		return
	end
	if at.Y < DEEP then -- in a burrow under the lagoon: what is above her is not her water
		bouncer:Step(dt)
		return
	end
	frog:Step(at, beat, before)
	sock:Step(at, beat)
	sugar:Step(at, beat, dt)
	fish:Step(at, beat, dt)
	bouncer:Step(dt)
	cross(at, beat)
	if bouncer.flight then
		return
	end
	local y, recipe = under(at.X, at.Y, at.Z)
	if not y or at.Y - y > 1 then
		return
	end
	if recipe == "jelly/bell" and Beat.passed(before, beat, Clock.PULSE) then
		bouncer:Lift(LIFTS[Mount:Size() + 1])
	elseif recipe == "ground" and Beat.passed(before, beat, 2) and glad:Middle(at.X, at.Z) then
		local to = glad:Middle(at.X, at.Z)
		bouncer:Lift(to.high, to)
	elseif recipe == "water" then
		local cow = Place.COW
		local strong = Clock.washed(before, beat, math.sqrt((at.X - cow.x) ^ 2 + (at.Z - cow.z) ^ 2))
		if strong > 0 then
			bouncer:Lift(WAVE * strong)
		end
	end
end

function Jelly.Init(context)
	ctx = context
	Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	Land:RegisterTop("jelly_bell", Place.face)
	Land:RegisterTop("jelly_bridge", Place.deck)
	Land:RegisterTide("lagoon", Clock.breath)
	show = Show.new(ctx)
	frog, sock, hall = Frog.new(ctx), Sock.new(ctx), Hall.new(ctx)
	hics, sugar, fish = Hics.new(ctx), Sugar.new(ctx), Fish.new(ctx)
	heads, night, glad = Heads.new(ctx), Night.new(ctx), Glad.new(ctx)
	sleepers = Sleepers.new(ctx)
	bouncer = Bouncer.new({
		place = function()
			return Mount:Place().Position
		end,
		velocity = function()
			local seen = Mount:Seen(ctx.Player.UserId)
			return if seen then seen.velocity else Vector3.zero
		end,
		size = function()
			return Mount:Size()
		end,
		fling = function(vy, dvx, dvz)
			Mount:Fling(vy, dvx, dvz)
		end,
		under = under,
		free = function()
			return not Mount:Busy() and not fish:Rides() and not Mount:Deck() -- a flight counts in the world, she then lives on the deck
		end,
		sweet = function()
			local at = Mount:Place().Position
			return Land:WeatherAt(at.X, at.Z) == "candy"
		end,
		beat = function()
			return ctx.Stage.LandBeat()
		end,
		stick = stick,
		aim = aim,
		swallow = function(at, fell, beat)
			return hall:Swallow(at, fell, beat)
		end,
		bounced = function(what)
			show:Bounced(what)
			glad:Bounced(what)
			ctx.Cue:Publish("Bounced", what)
		end,
	})
	Jelly._fish, Jelly._heads, Jelly._show = fish, heads, show
	Jelly._night, Jelly._glad, Jelly._sleepers = night, glad, sleepers
	Jelly._bouncer, Jelly._frog, Jelly._sock, Jelly._hall, Jelly._sugar = bouncer, frog, sock, hall, sugar -- for specs and scenes
end

function Jelly.Start()
	ctx.Bin:Add(UserInputService.JumpRequest:Connect(function()
		if not fish:Tap() then
			bouncer:Tap()
		end
	end))
	ctx.Cue:Subscribe("Mount.Landed", function()
		local at = Mount:Place().Position
		if Land:At(at.X, at.Z) == "jelly" and (at.Y > DEEP or hall:In()) then
			frog:Landed()
			bouncer:Landed()
		end
	end)
	ctx:OnStep(step, { name = "Bounce" })
	ctx.Bin:Add(function()
		show:Clear()
		frog:Clear()
		sock:Clear()
		hall:Clear()
		hics:Clear()
		sugar:Clear()
		fish:Clear()
		heads:Clear()
		night:Clear()
		glad:Clear()
		sleepers:Clear()
	end)
end

return Jelly

--[[
	Together, client: the plaza, the Great Launch, the course of the week, companions, visits and hellos. Which file does
	what: README.md of this system.

	Hears     Flight.Ring Flight.Began Flight.Ended Seesaw.Called, its own state, global.Ranch.plots
	Asks      Pets, Flight, Seesaw, Ranch: all of them may be missing. What it borrows from inside them: Near.luau
	Cues      GreatSoon GreatGone FriendPassed Clapped

	Everything here is an invitation. Nothing opens by itself, and nothing of the own ranch waits for it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Sky = require(ReplicatedStorage.Content.Sky)
local Live = require(ReplicatedStorage.Packages.Live)
local Text = require(ReplicatedStorage.Packages.Text)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local Ask = require(script.Ask)
local Bubble = require(script.Bubble)
local Catch = require(script.Catch)
local Circle = require(script.Circle)
local Games = require(script.Games)
local Gather = require(script.Gather)
local Hello = require(script.Hello)
local Hud = require(script.Hud)
local Mates = require(script.Mates)
local Names = require(script.Names)
local Near = require(script.Near)
local Plaza = require(script.Plaza)
local Tower = require(script.Tower)
local Visit = require(script.Visit)
local Wall = require(script.Wall)
local Weekly = require(script.Weekly)

local Together = { Name = "Together", Screens = { "Plaza" } } :: any

local ctx: any
local world: any
local plaza: any, bubble: any, mates: any, gather: any, weekly: any, visit: any, hello: any, names: any
local circle: any, tower: any, catch: any, wall: any -- for those who wait
local rings: { number } = {}
local sideAt = 0
local SOON = { "toon/plaza_balloon", "toon/plaza_heart" } -- comes out where one plays
local looked = 0

-- What the HUD and the screen read.
local live = {
	Left = Live.Value(Config.GREAT_EVERY), -- seconds to the next Great Launch
	Joined = Live.Value(false),
	Close = Live.Value(nil :: number?), -- somebody near enough for a high five
	Company = Live.Value(false), -- somebody near enough to see a wave
	Away = Live.Value(false), -- not on the own ranch
	Busy = Live.Value(false),
	Plaza = Live.Value(false), -- on the plaza
}

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

local function put(value: any, now: any)
	if peek(value) ~= now then
		value(now)
	end
end

-- ─── The Great Launch ────────────────────────────────────────────────────────────────

function Together:Open(): number
	return ctx.Store:Get("profile.Worlds.open") or 1
end

local function joined(on: boolean)
	put(live.Joined, on)
	ctx.UI.Hud:Only("together_great", if on then { "together_great", "Pets.Stars" } else nil)
end

function Together:Join()
	if peek(live.Joined) or world.busy() then
		return
	end
	task.spawn(function()
		local ok, answer = Ask(ctx, "Join", {}, 4)
		if not ok then
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "clock", Kind = "bad" })
			return
		end
		if ctx.Router:IsOpen("Plaza") then
			ctx.Router:Close("Plaza")
		end
		if world.busy() then
			return
		end
		joined(true)
		local stand = Spots.PLAZA * Spots.STAND
		bubble:Ride(CFrame.lookAt(stand, Spots.PLAZA * Vector3.new(4, 0, -34)))
	end)
end

function Together:Leave()
	joined(false)
	task.spawn(function()
		Ask(ctx, "Join", { off = true }, 4)
	end)
	visit:Home()
end

function Together:Fly()
	if ctx.Router:IsOpen("Plaza") then
		ctx.Router:Close("Plaza")
	end
	weekly:Start()
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Twice a second the others hear where I am.
local function tell(now: any)
	if not now or now.plan.by ~= "great" or now.phase ~= "climb" then
		return
	end
	local clock = os.clock()
	if clock < sideAt then
		return
	end
	sideAt = clock + 0.5
	local leg = now.leg
	local args = {
		t = math.clamp(math.floor(leg.Now * 100), 0, 9000),
		x = math.clamp(math.floor(leg.X * 10 + 0.5), -250, 250),
		y = math.clamp(math.floor(leg.Y * 10 + 0.5), -120, 120),
		rings = nil :: any,
	}
	if #rings > 0 then
		args.rings = table.move(rings, 1, math.min(#rings, 12), 1, {})
		table.clear(rings)
	end
	task.spawn(function()
		ctx.Net:Request("Side", args)
	end)
end

local function look()
	local now = ctx:Now()
	local left = math.max(0, math.ceil(Rules.great(now) - now))
	put(live.Left, left)
	put(live.Busy, world.busy())
	local great = ctx.Store:Get("global.Together.great")
	if peek(live.Joined) and not gather:Busy() then
		local me = great and great.riders[world.key]
		-- The seat is gone, or the bell rang long ago and nobody called.
		if me == nil and left < Config.GREAT_JOIN - 3 or great and great.at > 0 and now > great.at + 5 then
			joined(false)
		end
	end
	local feet = world.feet()
	local close, company, best = nil, false, 14
	for _, player in Players:GetPlayers() do
		local root = player ~= ctx.Player and player.Character and player.Character.PrimaryPart
		if root then
			local far = (root.Position - feet).Magnitude
			company = company or far < 90
			if far < best then
				best, close = far, player.UserId
			end
		end
	end
	put(live.Close, close)
	put(live.Company, company)
	local home = world.plot:PointToObjectSpace(feet)
	put(live.Plaza, (Spots.PLAZA:PointToObjectSpace(feet) - Vector3.new(0, 0, 10)).Magnitude < 75)
	-- Somebody is by: a hand may go up. On the plaza a game may begin.
	if company then
		ctx.World.Kit:Expect("toon/five_glove")
	end
	if peek(live.Plaza) then
		ctx.World.Kit:Expect(SOON)
	end
	put(live.Away, math.abs(home.X) > 70 or math.abs(home.Z) > 70)
end

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	bubble:Step(real)
	plaza:Step(dt)
	gather:Step(dt)
	weekly:Step(dt)
	mates:Step(dt)
	names:Step()
	visit:Step(real)
	hello:Step(real)
	circle:Step(dt)
	tower:Step(dt)
	catch:Step(real)
	tell(Near.now(ctx))
	looked -= real
	if looked <= 0 then
		looked = 0.2
		look()
	end
end

-- ─── News ────────────────────────────────────────────────────────────────────────────

local function news()
	local UI, Stage = ctx.UI, ctx.Stage
	local on = {
		Go = function(go: any)
			bubble:Finish()
			joined(false)
			if ctx.Router:Current() then
				ctx.Router:Close()
			end
			table.clear(rings)
			gather:Go(go)
		end,
		Sides = function(sides: any)
			mates:Tell(sides)
		end,
		Together = function(sum: any)
			if sum.rings > 0 then
				UI.Toast({
					Text = { "%s rings together: +%s stars", tostring(sum.rings), Text.stars(sum.stars) },
					Icon = "ring",
				})
			end
		end,
		Cheer = function(who: any)
			local mine = who.user == ctx.Player.UserId
			if who.riders < 2 then
				return
			end
			Stage.Sound:Play("cheer", { volume = if mine then 1 else 0.6 })
			if mine and not world.busy() then
				Stage.Fx:Confetti()
				Stage.Moment("record", world.feet())
			end
			UI.Toast({
				Text = if mine
					then "Everybody waited for you. Hooray!"
					else { "Everybody is home. Hooray for %s!", who.name },
				Icon = "trophy",
			})
		end,
		CourseDone = function(detail: any)
			weekly:Done(detail)
		end,
		Waved = function(who: any)
			hello:Waved(who.user, who.kind)
		end,
		Hand = function(who: any)
			hello:Hand(who.user, who.to)
		end,
		Clap = function(two: any)
			hello:Clap(two.a, two.b)
		end,
		Stuck = function(who: any)
			UI.Toast({ Text = { "%s left you a sticker!", who.name }, Icon = who.sticker })
			if who.heart then
				Stage.Sound:Play("heart")
			end
		end,
		Aboard = function(way: any)
			local index = visit:PlotOf(way.user)
			weekly:Aboard(way.plan, if index then Sky.plot(index) else world.plot)
		end,
		Popped = function(who: any)
			catch:Popped(who)
		end,
		Helped = function(sum: any)
			if sum.mine then
				UI.Toast({
					Text = { "You helped %s: +%s stars", sum.name, Text.stars(sum.stars) },
					Icon = "star",
				})
				local Pets = ctx:Get("Pets")
				if Pets and not world.busy() then
					Stage.Fx:Fly({ from = world.feet(), to = Pets:JarTop(), count = 24, kind = "star" })
				end
			else
				UI.Toast({ Text = { "%s threw you this high!", sum.name }, Icon = "heart" })
			end
		end,
	}
	for name, fn in on do
		ctx.Net:On(name, fn)
	end
end

local function open()
	local folder = Instance.new("Folder")
	folder.Name = "Together"
	folder.Parent = Workspace
	world = {
		ctx = ctx,
		folder = folder,
		key = "u" .. ctx.Player.UserId,
		plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1),
		live = live,
	}
	function world.root(): any
		local character = ctx.Player.Character
		return character and character.PrimaryPart
	end
	function world.feet(): Vector3
		local root = world.root()
		return if root then root.Position - Vector3.new(0, 3, 0) else world.plot.Position
	end
	function world.near(at: Vector3, far: number): boolean
		return (Workspace.CurrentCamera.CFrame.Position - at).Magnitude < far + 40
			or (world.feet() - at).Magnitude < far
	end
	-- In the air, on a seesaw, on the way to either.
	function world.busy(): boolean
		local Flight = ctx:Get("Flight")
		return gather ~= nil and gather:Busy()
			or Flight ~= nil and Live.Untrack(function()
				return Flight:Busy()
			end)
			or ctx.UI.Hud.Current() ~= "ranch"
	end
	bubble = Bubble.new(world)
	plaza = Plaza.new(world)
	mates = Mates.new(world)
	names = Names.new(world)
	gather = Gather.new(world, plaza, mates)
	weekly = Weekly.new(world, plaza, mates, bubble)
	visit = Visit.new(world, bubble)
	hello = Hello.new(world)
	circle = Circle.new(world)
	tower = Tower.new(world)
	catch = Catch.new(world)
	wall = Wall.new(world)
	news()
	Hud(ctx, Together, live, { visit = visit, hello = hello, weekly = weekly })
	Games(ctx, { circle = circle, tower = tower, catch = catch, live = live })
	ctx.Store:Watch("global.Together.tower", function(now)
		tower:Sync(now)
	end)
	ctx.Store:Watch("global.Together.tag", function(now)
		catch:Sync(now)
	end)
	ctx.Cue:Subscribe("Flight.Ring", function()
		local now = Near.now(ctx)
		if now and now.plan.by == "great" then
			table.insert(rings, math.clamp(math.floor(now.leg.Now * 100), 0, 9000))
		end
	end)
	ctx.Cue:Subscribe("Seesaw.Called", function()
		visit:Make()
	end)
	local touch = ctx.UI.Touch({
		At = plaza.blossom,
		Size = 60,
		Far = 90,
		Name = "Fly the course",
		Do = function()
			if Together:Open() >= Config.WEEK_PLACE then
				weekly:Start()
			else
				ctx.UI.Toast({ Text = "The course waits for you in the fourth world.", Icon = "lock" })
			end
		end,
	})
	ctx:OnStep(step, { name = "Friends" })
	ctx.Bin:Add(function()
		touch()
		joined(false)
		bubble:Finish()
		gather:Destroy()
		weekly:Destroy()
		mates:Clear()
		names:Clear()
		visit:Destroy()
		hello:Destroy()
		circle:Destroy()
		tower:Destroy()
		catch:Destroy()
		wall:Destroy()
		plaza:Destroy()
		folder:Destroy()
	end)
end

-- A bubble carries the player there: for other places on the plaza (the stage of the band).
function Together:Carry(to: CFrame)
	if ctx.Router:IsOpen("Plaza") then
		ctx.Router:Close("Plaza")
	end
	bubble:Ride(to)
end

-- For the screen.
function Together:Live(): any
	return live
end

function Together:Visit(user: number)
	ctx.Router:Close("Plaza")
	visit:Go(user)
end

function Together:Help(user: number, on: boolean)
	visit:Help(user, on)
end

function Together:Decline(user: number)
	visit:Decline(user)
end

-- For scenes and specs.
function Together:_parts(): any
	return {
		world = world,
		plaza = plaza,
		bubble = bubble,
		mates = mates,
		gather = gather,
		weekly = weekly,
		visit = visit,
		hello = hello,
		names = names,
		circle = circle,
		tower = tower,
		catch = catch,
		wall = wall,
	}
end

function Together.Init(context: any)
	ctx = context
end

function Together.Start()
	ctx.Store:WhenReady(open)
end

return Together

--[[
	Rides, client: on the head of my own giant, beside a friend on theirs, washing lines, races. Which file does what:
	README.md of this system.

	Hears     global.Rides, Seesaw.Called, Together (busy)
	Asks      Pets (Lines Kg Body Borrow GiveBack), Flight (Busy), Ranch: all of them may be missing
]]

local replicated = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInput = game:GetService("UserInputService")
local Live = require(replicated.Packages.Live)
local Sky = require(replicated.Content.Sky)
local shared = replicated.Systems.Rides
local Rules = require(shared.Rules)
local Spots = require(shared.Spots)

local Ask = require(script.Ask)
local Hud = require(script.Hud)
local Others = require(script.Others)
local Race = require(script.Race)
local Rider = require(script.Rider)
local Washing = require(script.Washing)

local LOOK = 0.25

local Rides = { Name = "Rides", Screens = {} } :: any
Rides.Live = {
	Pet = Live.Value(nil :: string?), -- my own pet that can carry me and stands here
	Friend = Live.Value(nil :: number?), -- a friend on a giant with a free seat
	Sign = Live.Value(false), -- I stand at the start of my race
}

local ctx: any, world: any
local rider: any, others: any, washing: any, races: any
local sign: any
local lookIn = 0

local function put(value: any, now: any)
	if Live.Untrack(function()
		return value()
	end) ~= now then
		value(now)
	end
end

local function look()
	local live = Rides.Live
	local feet = world.feet()
	local busy = world.busy()
	local pet, best = nil, math.huge
	local Pets = ctx:Get("Pets")
	if Pets and not busy then
		Live.Untrack(function()
			for _, line in Pets:Lines() do
				local body = Pets:Body(line)
				if body and not body.gone and Rules.can(Pets:Kg(line)) then
					local far = (body.place.Position - feet).Magnitude
					if far < 0.6 * body.height + 9 and far < best then
						pet, best = line, far
					end
				end
			end
		end)
	end
	put(live.Pet, pet)
	put(live.Friend, if busy then nil else (others:Near(feet)))
	local sign = not busy and races.run == nil and (world.plot * Spots.SIGN - feet).Magnitude < 16
	put(live.Sign, sign)
	if sign then
		ctx.World.Kit:Expect("toon/ride_flag") -- the course stands the moment I say go
	end
end

-- Whoever is close: a friend first, there is not always one.
function Rides:Ride()
	local user, mount = others:Near(world.feet())
	if user then
		rider:With(user, mount)
		return
	end
	local line = Live.Untrack(function()
		return Rides.Live.Pet()
	end)
	if line then
		rider:Drive(line)
	end
end

function Rides:Race()
	task.spawn(function()
		local ok, answer = Ask(ctx, "Race", {}, 4)
		if not ok then
			ctx.UI.Toast({ Text = answer or "Connection problem. Try again.", Icon = "flag", Kind = "bad" })
		end
	end)
end

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	rider:Step(dt)
	others:Step(dt)
	washing:Step(dt, others:Mounts())
	races:Step(dt)
	lookIn -= real
	if lookIn <= 0 then
		lookIn = LOOK
		look()
	end
end

local function open()
	local folder = Instance.new("Folder")
	folder.Name = "Rides"
	folder.Parent = Workspace
	world = {
		ctx = ctx,
		folder = folder,
		plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1),
	}
	function world.root(): any
		local character = ctx.Player.Character
		return character and character.PrimaryPart
	end
	function world.feet(): Vector3
		local root = world.root()
		return if root then root.Position - Vector3.new(0, 3, 0) else world.plot.Position
	end
	function world.flying(): boolean
		local Flight = ctx:Get("Flight")
		return Flight ~= nil and Live.Untrack(function()
			return Flight:Busy()
		end) == true
	end
	-- Somebody else needs the player: a launch, a show.
	function world.busy(): boolean
		return world.flying() or Live.Untrack(function()
			return ctx.UI.Hud.Current()
		end) ~= "ranch"
	end
	-- Where the thumb points, in the world. Specs and scenes put their own here.
	function world.wish(): Vector3
		local character = ctx.Player.Character
		local human = character and character:FindFirstChildOfClass("Humanoid")
		return if human then human.MoveDirection else Vector3.zero
	end
	-- Does somebody live on this ranch?
	function world.taken(slot: number): boolean
		return slot == ctx.Store:Get("session.Ranch.plot")
			or (ctx.Store:Get("global.Ranch.plots") or {})["p" .. slot] ~= nil
	end
	-- My friend on my own giant.
	function world.with(): any
		local row = (ctx.Store:Get("global.Rides.riders") or {})["u" .. ctx.Player.UserId]
		return row and row.with or nil
	end
	function world.count(who: any): number
		return if who.Line == nil or world.with() then 2 else 1
	end
	function world.trick(kind: string)
		rider:Trick(kind)
	end
	rider = Rider.new(world)
	world.rider = rider
	others = Others.new(world)
	washing = Washing.new(world)
	races = Race.new(world)
	sign = ctx.World.Kit:Put(
		"toon/ride_sign",
		world.plot * CFrame.new(Spots.SIGN) * CFrame.Angles(0, 0.5, 0),
		{ parent = folder, shadow = false }
	)
	Hud(ctx, Rides, rider, races)

	local function riders(now: any)
		others:Sync(now or {})
		-- The server let me down (she plays in the band now, or I fly): so does my phone.
		local mine = (now or {})["u" .. ctx.Player.UserId]
		if mine then
			rider.known = mine.line
		elseif rider.known then
			local known = rider.known
			rider.known = nil
			if rider.Line == known then
				rider:End()
			end
		end
		if rider.host then
			local row = (now or {})["u" .. rider.host]
			local with = row and row.with
			-- My friend got off, and so do I.
			if not row or (rider.aboard and (not with or with.user ~= ctx.Player.UserId)) then
				rider.aboard = false
				rider:End()
			elseif with and with.user == ctx.Player.UserId then
				rider.aboard = true
			end
		end
	end
	ctx.Store:Watch("global.Rides.riders", riders)
	riders(ctx.Store:Get("global.Rides.riders"))
	ctx.Store:Watch("global.Rides.races", function(now)
		races:Sync(now or {})
	end)
	races:Sync(ctx.Store:Get("global.Rides.races") or {})
	ctx.Net:On("Walked", function(news)
		others:Walked(news)
	end)
	ctx.Net:On("Did", function(news)
		others:Did(news)
	end)
	-- The seesaw wants its jumpers: the one I sit on may be among them.
	ctx.Cue:Subscribe("Seesaw.Called", function()
		rider:End(true)
		races:Destroy()
	end)
	ctx.Bin:Add(UserInput.JumpRequest:Connect(function()
		rider:Trick("hop")
	end))
	ctx:OnStep(step, { name = "Rides" })
	ctx.Bin:Add(function()
		rider:End(true)
		races:Destroy()
		others:Destroy()
		washing:Destroy()
		folder:Destroy()
	end)
end

-- For scenes and specs.
function Rides:_parts(): any
	return { rider = rider, others = others, washing = washing, races = races, world = world, sign = sign }
end

function Rides.Init(context: any)
	ctx = context
end

function Rides.Start()
	ctx.Store:WhenReady(open)
end

return Rides

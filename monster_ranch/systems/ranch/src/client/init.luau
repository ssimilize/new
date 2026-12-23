--[[
	Ranch, client: the place the player lives in. Own plot, star pile, Big Mama, wishes, keepsakes, small life, morning, and the
	ranches of the neighbours. README.md of this system says what each file does.

	Hears     Flight.Touchdown, Flight.Ended, Seesaw.Called, profile.Ranch, session.Ranch, global.Ranch.plots
	Asks      Pets: Expect Body Borrow GiveBack Team React    Seesaw: Launch    Flight: Busy    all of them may be missing
	Cues      PileBurst WishShown WishGranted MamaStirred CameHome

	Everything stands in the frame of the plot (content/Ranch.luau) and is built in slices. There is one step for all of it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Sky = require(ReplicatedStorage.Content.Sky)

local Friends = require(script.World.Friends)
local Ground = require(script.World.Ground)
local Pile = require(script.World.Pile)
local Plot = require(script.World.Plot)
local Slices = require(script.World.Slices)

local WALK = 22

local Home = { Name = "Ranch", Screens = {} } :: any

local ctx: any
local plot: CFrame
local slices: any, own: any, friends: any, pile: any
local time = 0

-- ─── The player ──────────────────────────────────────────────────────────────────────

local function root(): any
	local character = ctx.Player.Character
	return character and character.PrimaryPart
end

-- Where the player stands, in the frame of the plot; nil while there is nobody or somebody flies.
local function me(): Vector3?
	local part = root()
	local Flight = ctx:Get("Flight")
	if not part or Flight and Flight:Busy() then
		return nil
	end
	return plot:PointToObjectSpace(part.Position)
end

-- The first look: over the shoulder, at the seesaw, with the tower in the picture.
function Home.View(at: CFrame): CFrame
	local eye = Ground.SPAWN + Vector3.new(0, 4.6, 0)
	local way = (Ground.LOOK - Ground.SPAWN) * Vector3.new(1, 0, 1)
	local turn = CFrame.lookAt(Vector3.zero, way) * CFrame.Angles(math.rad(-4), 0, 0)
	return at * (CFrame.new(eye) * turn * CFrame.new(0, 0, 15))
end

local function settle(character: any)
	local part = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not part or not humanoid or ctx.Player.Character ~= character then
		return
	end
	humanoid.WalkSpeed = WALK
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		-- Without a jump there is no button for it: that corner is ours.
		humanoid.UseJumpPower = false
		humanoid.JumpHeight = 0
	end
	local Flight = ctx:Get("Flight")
	if Flight and Flight:Busy() then
		return
	end
	local up = Vector3.new(0, humanoid.HipHeight + part.Size.Y / 2 + 0.2, 0)
	local way = (Ground.LOOK - Ground.SPAWN) * Vector3.new(1, 0, 1)
	part.CFrame = plot * (CFrame.new(Ground.SPAWN + up) * CFrame.lookAt(Vector3.zero, way))
	local camera = ctx.Stage.Camera:Take({
		name = "Ranch.Home",
		priority = 1,
		blend = 0,
		step = function()
			return Home.View(plot), 70
		end,
	})
	task.wait(0.05)
	camera:Release(0)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	time += dt
	slices:Step()
	local at = me()
	-- High up nobody sees whether a sock flutters.
	local seen = at ~= nil or time < 2
	own:Step(dt, seen)
	friends:Step(dt)
	pile:Step(dt, at)
end

local function wind()
	local session = ctx.Store:Get("session.Ranch")
	own:Socks(session and session.windLeft or 0)
end

local function open()
	plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	slices = Slices.new()
	friends = Friends.new(ctx)
	own = Plot.new(ctx, slices, plot)
	pile = Pile.new(ctx, plot, {
		friends = friends,
		put = function(name, cframe, options)
			return own:Put(name, cframe, options)
		end,
		drop = function(thing)
			own:Drop(thing)
		end,
	})
	wind()
	ctx.Store:Watch("session.Ranch", wind)
	ctx.Cue:Subscribe("Flight.Touchdown", function(hit)
		own:Catch(if hit then 1.6 else 1)
	end)
	ctx.Cue:Subscribe("Flight.Ended", function()
		ctx.Cue:Publish("CameHome")
	end)
	ctx.Cue:Subscribe("Seesaw.Called", function()
		friends:Clear()
	end)
	ctx:OnStep(step, { name = "World" })
	ctx.Bin:Add(function()
		friends:Clear()
		pile:Destroy()
		own:Destroy()
	end)
	ctx.Bin:Add(ctx.Player.CharacterAdded:Connect(settle))
	if ctx.Player.Character then
		task.spawn(settle, ctx.Player.Character)
	end
end

-- For scenes and specs.
function Home:_parts(): any
	return { slices = slices, own = own, friends = friends, pile = pile, plot = plot }
end

function Home.Init(context: any)
	ctx = context
end

function Home.Start()
	ctx.Store:WhenReady(open)
end

return Home

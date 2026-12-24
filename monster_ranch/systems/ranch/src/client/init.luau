--[[
	Ranch, client: the place the player lives in. Own plot, star pile, Big Mama, wishes, keepsakes, small life, morning, and the
	ranches of the neighbours. README.md of this system says what each file does.

	Hears     Flight.Touchdown, Flight.Ended, Seesaw.Called, profile.Ranch, session.Ranch, global.Ranch.plots
	Asks      Pets: Expect Body Borrow GiveBack Visit Team React    Seesaw: Launch    Flight: Busy    all of them may be missing
	API       BorrowMama(who) -> body?   MamaBack()   FlyTo(line)   Standing() -> boolean
	Cues      PileBurst WishShown WishGranted MamaStirred CameHome

	Everything stands in the frame of the plot (content/Ranch.luau) and is built in slices. There is one step for all of it.
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Sky = require(ReplicatedStorage.Content.Sky)
local Config = require(ReplicatedStorage.Systems.Ranch.Config)

local Friends = require(script.World.Friends)
local Ground = require(script.World.Ground)
local Growth = require(script.World.Growth)
local Keepsakes = require(script.World.Keepsakes)
local Mama = require(script.World.Mama)
local Morning = require(script.World.Morning)
local Neighbours = require(script.World.Neighbours)
local Odd = require(script.World.Odd)
local Pile = require(script.World.Pile)
local Plot = require(script.World.Plot)
local Air = require(script.World.Sky)
local Slices = require(script.World.Slices)
local Small = require(script.World.Small)
local Toss = require(script.World.Toss)
local Wishes = require(script.World.Wishes)

local WALK = 22

local Home = { Name = "Ranch", Screens = { "Wishes" } } :: any

local ctx: any
local plot: CFrame
-- What fills the first picture and the way there: made before the other sixty things of the ranch.
local FIRST = {
	"toon/lawn",
	"toon/turf",
	"toon/paths",
	"toon/hill",
	"toon/quilt",
	"toon/gate",
	"toon/gate_head",
	"toon/gate_ear",
	"toon/gate_lid",
	"toon/gate_pupil",
	"toon/gate_tail",
	"toon/fence",
	"toon/fence_peep",
	"toon/pad",
	"toon/petal",
	"toon/jar",
	"toon/sunflower",
	"toon/lantern",
	"toon/daisies",
	"toon/daisies_pink",
	"toon/daisies_blue",
	"toon/gnome",
	"toon/pond",
}

local slices: any, own: any, friends: any, pile: any
local toss: any, mama: any, wishes: any
local keepsakes: any, small: any, morning: any, neighbours: any, odd: any
local growth: any, air: any
local time = 0
local hello: number? -- seconds since somebody came home and nobody has greeted yet
local first = true -- nobody has seen the ranch yet
local waits: string? -- who stands ready behind the cover
local welcome = true -- the glide of the first arrival is still to come
local coming = 1 -- how far that glide is, 0 to 1; who greets waits until the picture is nearly there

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

-- Does the cover of the first seconds lie over the screen (core/client/Cover)? nil where there is none: specs, scenes.
local function covered(): boolean?
	return ReplicatedFirst:GetAttribute("Covered")
end

-- The first look: over the shoulder, at the seesaw, with the tower in the picture.
function Home.View(at: CFrame): CFrame
	local eye = Ground.SPAWN + Vector3.new(0, 4.6, 0)
	local way = (Ground.LOOK - Ground.SPAWN) * Vector3.new(1, 0, 1)
	local turn = CFrame.lookAt(Vector3.zero, way) * CFrame.Angles(math.rad(-1), 0, 0) -- so high that her ears and hat are in it
	return at * (CFrame.new(eye) * turn * CFrame.new(0, 0, 15))
end

-- The first arrival of a session: from Big Mama's sleeping face backwards over the meadow and everybody in it, to the place
-- behind the player. Whoever wants to walk just walks: the first step ends it. Later arrivals are there at once, and whoever
-- has never flown gets the opening instead.
local GLIDE = 2.6
local FROM = Vector3.new(5, 25, -3) -- the eye, before her bed and over the biggest pet that lies there
local FACE = Vector3.new(-26, 16, 20)

function Home.Glide(at: CFrame, u: number): CFrame
	local to = Home.View(CFrame.identity)
	local k = u * u * u * (u * (6 * u - 15) + 10)
	local eye = FROM:Lerp(to.Position, k) + Vector3.new(0, 9 * math.sin(math.pi * k), 0) -- over lanterns, the board and the herd
	-- The look runs a little ahead of the way, so nobody flies backwards into the unknown.
	local ahead = to.Position + to.LookVector * 60
	local look = FACE:Lerp(ahead, math.min(1, k * 1.1))
	return at * CFrame.lookAt(eye, look):Lerp(to, k * k * k)
end

local function arrive(humanoid: any)
	local seconds = 0
	local flies = welcome
		and covered() ~= nil
		and ctx.Prefs.Motion()
		and (ctx.Store:Get("profile.Worlds.best") or 0) > 0
	coming = if flies then 0 else 1
	local camera = ctx.Stage.Camera:Take({
		name = "Ranch.Home",
		priority = 1,
		blend = 0,
		step = function(dt)
			if not flies then
				return Home.View(plot), 70
			end
			if not covered() then
				if welcome then
					welcome = false
					-- The cover does not wait for ever: over a ranch that is still being built nobody flies, she is home.
					if not Home:Standing() then
						flies, coming = false, 1
						return Home.View(plot), 70
					end
				end
				seconds += dt
				coming = math.min(1, seconds / GLIDE)
			end
			return Home.Glide(plot, coming), 70
		end,
	})
	task.wait(0.05)
	while flies and seconds < GLIDE and humanoid.Parent and humanoid.MoveDirection.Magnitude < 0.1 do
		local Flight = ctx:Get("Flight")
		if Flight and Flight:Busy() then
			break
		end
		task.wait(0.05)
	end
	if not covered() then
		welcome = false -- also for whoever had none: the next time home is no first arrival
	end
	coming = 1
	camera:Release(if seconds > 0 then 0.8 else 0) -- the camera of the player stands a few studs elsewhere: no hop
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
	hello = 0
	part.CFrame = plot * (CFrame.new(Ground.SPAWN + up) * CFrame.lookAt(Vector3.zero, way))
	arrive(humanoid)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- Who comes home is met by the first of the team: she runs past the player and waves into the first picture, in front.
-- Small legs need ten seconds from the meadow, so on the first arrival she waits near by while the cover is still closed.
local NEAR = 35

-- The first of the team; when she is far off or a giant, whoever small is nearest to the pad.
local function greeter(Pets: any): string?
	local spawn = own:At(Ground.SPAWN)
	local line = Pets and Pets:Team().jump[1]
	local body = line and Pets:Body(line)
	if first or body and (body.height >= Ranch.GIANT or (body.place.Position - spawn).Magnitude <= NEAR) then
		return line
	end
	return friends:Near(spawn, NEAR, 1, 9)[1] or line
end

local function greet(dt: number, at: Vector3?)
	if not hello or not at then
		return
	end
	hello += dt
	if hello > 10 and not waits then
		hello = nil
		return
	end
	local Pets = ctx:Get("Pets")
	local line = waits or greeter(Pets)
	local body = line and Pets:Body(line)
	if not body then
		return
	elseif body.height >= Ranch.GIANT then
		hello, first = nil, false -- she is seen from everywhere
		return
	end
	local ahead = (Ground.LOOK - Ground.SPAWN) * Vector3.new(1, 0, 1)
	local way = CFrame.lookAt(Vector3.zero, ahead)
	-- To the left, where no button lies; the smaller she is, the nearer to the camera.
	local spot = Ground.SPAWN + way * Vector3.new(-2.4 - 0.55 * body.height, 0, 7.2 - 1.2 * body.height)
	if first and covered() ~= false then
		if not Pets:Borrow(line, "ranch") then
			return -- the start or the seesaw has her
		end
		first, waits = false, line
		body:Place(
			plot * CFrame.new(spot + way * Vector3.new(-1.5, 0, -8)) * way * CFrame.Angles(0, math.pi, 0)
		)
	end
	if covered() or hello < 0.5 or coming < 0.55 then
		return
	end
	hello, first = nil, false
	if waits then
		waits = nil
		Pets:GiveBack(line)
	end
	if (body.place.Position - own:At(Ground.SPAWN)).Magnitude > NEAR then
		return
	end
	local eye = own:At(Ground.SPAWN + way * Vector3.new(0, 4.6, 15))
	-- The visit makes the herd let her go for a while; where she stands is ours. Whoever wants her in between (seesaw,
	-- spoon) cuts the walk.
	Pets:Visit(line)
	body:WalkTo(own:At(spot), { speed = "run", face = eye }):Then(function(handle)
		if not handle.Cut then
			body:Face(eye)
			body:LookAt(eye)
			body:Do("wave")
			ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = math.max(0.6, body.height / 6) })
		end
	end)
end

local function step(real: number)
	local dt = real * ctx.Stage.Time()
	time += dt
	-- Behind the loading cover nobody sees a stutter: then the ranch may take most of a frame and stands sooner.
	slices:Step(if covered() == true and ReplicatedFirst:GetAttribute("Ready") == nil then 0.012 else nil)
	local at = me()
	greet(dt, at)
	-- High up nobody sees whether a sock flutters.
	local seen = at ~= nil or time < 2
	own:Step(dt, seen, at)
	friends:Step(dt)
	pile:Step(dt, at)
	toss:Step(dt)
	wishes:Step(dt)
	keepsakes:Step(dt, at)
	morning:Step(dt, at)
	odd:Step(dt, at)
	growth:Step(dt)
	air:Step(dt, at)
	if small then
		small:Step(dt, at)
	end
	if mama then
		mama:Step(dt, at)
	end
	neighbours:Step(dt, at and (plot * CFrame.new(at)).Position)
end

local function wind()
	local session = ctx.Store:Get("session.Ranch")
	morning:Wind(session and session.windLeft or 0)
end

local function count()
	local lines = 0
	for _ in ctx.Store:Get("profile.Pets.pets") or {} do
		lines += 1
	end
	growth:Count(lines, #(ctx.Store:Get("profile.Worlds.pages") or {}))
end

local function pages()
	keepsakes:Pages(ctx.Store:Get("profile.Worlds.pages") or {})
end

local function open()
	ctx.World.Kit:Expect(FIRST) -- before the first piece is put: the kit makes them in the order in which they are asked for
	plot = Sky.plot(ctx.Store:Get("session.Ranch.plot") or 1)
	slices = Slices.new()
	friends = Friends.new(ctx)
	own = Plot.new(ctx, slices, plot)
	toss = Toss.new(ctx, own.Folder)
	local tools = {
		friends = friends,
		toss = toss,
		own = own,
		folder = own.Folder,
		mama = function()
			return mama
		end,
		put = function(name, cframe, options)
			return own:Put(name, cframe, options)
		end,
		drop = function(thing)
			own:Drop(thing)
		end,
		small = function()
			return small
		end,
	}
	pile = Pile.new(ctx, plot, tools)
	slices:First(own, function()
		mama = Mama.new(ctx, plot, tools)
	end)
	keepsakes = Keepsakes.new(ctx, plot, tools)
	morning = Morning.new(ctx, plot, tools)
	slices:Add(own, function()
		small = Small.new(ctx, plot, tools)
	end)
	slices:Add(own, pages)
	odd = Odd.new(ctx, plot, slices, tools)
	growth = Growth.new(ctx, plot, slices, tools)
	air = Air.new(ctx, plot, slices, tools)
	count()
	ctx.Store:Watch("profile.Pets.pets", count)
	neighbours = Neighbours.new(ctx, slices, ctx.Store:Get("session.Ranch.plot") or 1, toss)
	wishes = Wishes.new(ctx)
	ctx.Net:On("WishGranted", function(news)
		wishes:Granted(news)
	end)
	ctx.Bin:Add(ctx.UI.Hud:Add({
		id = "ranch_wishes",
		slot = "left",
		order = 3,
		build = function()
			local eggs = ctx:Use("profile.Eggs.hatched")
			-- With air above it, for the name under the button over it.
			return ctx.UI.Make("Frame", {
				Name = "WishesPlace",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(48, 62),
				Visible = function()
					return (eggs() or 0) >= Config.WISHES_FROM
				end,
				Children = ctx.UI.Round({
					Icon = "heart",
					Name = "Wishes",
					Text = "Wishes",
					Named = true,
					Position = UDim2.fromOffset(0, 14),
					Do = function()
						ctx.Router:Open("Wishes")
					end,
				}),
			})
		end,
	}))
	wind()
	ctx.Store:Watch("session.Ranch", wind)
	ctx.Store:Watch("profile.Worlds.pages", function()
		if keepsakes.known then
			pages()
		end
		count()
	end)
	ctx.Cue:Subscribe("Flight.Touchdown", function(hit)
		own:Catch(if hit then 1.6 else 1)
	end)
	ctx.Cue:Subscribe("Flight.Ended", function()
		ctx.Cue:Publish("CameHome")
	end)
	ctx.Cue:Subscribe("Seesaw.Called", function()
		keepsakes:End()
		friends:Clear()
	end)
	ctx:OnStep(step, { name = "World" })
	ctx.Bin:Add(function()
		keepsakes:Destroy()
		morning:Destroy()
		neighbours:Destroy()
		odd:Destroy()
		air:Destroy()
		if small then
			small:Destroy()
		end
		friends:Clear()
		pile:Destroy()
		toss:Clear()
		wishes:Destroy()
		if mama then
			mama:Destroy()
		end
		own:Destroy()
	end)
	ctx.Bin:Add(ctx.Player.CharacterAdded:Connect(settle))
	if ctx.Player.Character then
		task.spawn(settle, ctx.Player.Character)
	end
end

-- For the screen: the camera goes to this pet.
function Home:FlyTo(line: string)
	if wishes then
		wishes:Fly(line)
	end
end

-- Big Mama for somebody else's show: her body, or nil while she is up, on her way home or not built yet (ask again next frame).
function Home:BorrowMama(_who: string): any
	return mama and mama:Lend()
end

function Home:MamaBack()
	if mama then
		mama:Back()
	end
end

-- Does everything stand that belongs to the first picture, and is what fills it more than a plain block? (the loading cover asks)
function Home:Standing(): boolean
	return slices ~= nil and not slices:Busy() and ctx.World.Kit:Expect(FIRST)
end

-- For scenes and specs.
function Home:_parts(): any
	return {
		slices = slices,
		kit = ctx.World.Kit,
		first = FIRST,
		own = own,
		friends = friends,
		pile = pile,
		plot = plot,
		toss = toss,
		mama = mama,
		wishes = wishes,
		keepsakes = keepsakes,
		small = small,
		morning = morning,
		neighbours = neighbours,
		odd = odd,
		growth = growth,
		air = air,
	}
end

function Home.Init(context: any)
	ctx = context
end

function Home.Start()
	ctx.Store:WhenReady(open)
end

return Home

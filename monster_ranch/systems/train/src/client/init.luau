--[[
	Train, client: Baron Most's suction train. Everything follows from global.Train and the time. Here is only what one sees and hears from
	afar: the pin, the whistle, the black smoke. The rest is made when I am near (NEAR) or in it, and gone when I am GONE away.

	  Rolling   train, rails, tunnel, his people; houses fly into the funnel; the pop and how they fly home
	  Left      what stays: his hat with the toy train on its brim, or the matchboxes
	  Inside    the wagons, one module each in Wagons, and the engine room

	API
	  Train:Now() -> see | nil        Train:Inside() -> boolean
	  Train:Part(name) -> Rolling | Left | Inside | nil      scenes      Train:_step(dt)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Train
local Config = require(Shared.Config)

local Train = {
	Name = "Train",
	Dependencies = { "Folk", "Land", "Mount" },
	OptionalDependencies = { "Big", "Hud" },
}

local NEAR, GONE = 640, 780
local WHISTLE = 13 -- seconds from one to the next while he is on his way

local ctx: any
local parts: { [string]: any } = {}
local mark: any = nil
local plume: any = nil
local whistled = 0

function Train:Now(): any
	return ctx.Store:Get("global.Train.now") or nil
end

function Train:Inside(): boolean
	return ctx.Store:Get("session.Train.inside") == true
end

function Train:Part(name: string): any
	return parts[name]
end

local function drop(name: string)
	if parts[name] then
		parts[name]:Destroy()
		parts[name] = nil
	end
end

local waits: { [string]: number } = {} -- since when a part waits for its shapes

-- patience = after so many seconds it comes with plain shapes: better than nothing at all under her feet
local function make(name: string, patience: number, ...)
	local Module = (require :: any)(script[name])
	waits[name] = waits[name] or os.clock()
	if ctx.World.Kit:Expect(Module.Names(...)) or os.clock() - waits[name] > patience then
		waits[name] = nil
		parts[name] = Module.new(ctx, ...)
	end
end

local function signs(on: boolean, see: any, at: Vector3?, far: number, now: number)
	local Hud = ctx:Get("Hud")
	if on and not mark and Hud then
		mark = Hud:Mark("train", {
			icon = "cloud",
			x = (at :: Vector3).X,
			z = (at :: Vector3).Z,
			at = function()
				local Visit = require(Shared.Visit)
				local here = Train:Now()
				return here and Visit.place(here, ctx:Now(), 0).Position or nil
			end,
			up = 40,
			till = see.at + Config.OVER, -- held, he stays longer than he wanted; `signs` takes it away
			order = 5,
		})
	elseif mark and not on then
		mark()
		mark = nil
	end
	if on and now - whistled > WHISTLE and far < 1500 then
		whistled = now
		-- Thin and far too high for so large a train.
		ctx.Stage.Sound:Play("honk", { at = at, pitch = 1.7, volume = 1.2 })
		ctx.Stage.Sound:Play("honk", { at = at, pitch = 2.1, volume = 0.9, delay = 0.24 })
	end
	local smokes = on and far > NEAR and far < 2600
	if smokes and not plume then
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency =
			"TrainSmoke", true, false, false, false, 1
		part.Size = Vector3.one
		part.Parent = workspace
		plume = {
			part = part,
			loop = ctx.Stage.Fx:Loop(
				"smoke",
				part,
				{ size = 9, colour = Color3.fromRGB(52, 36, 70), life = 2 }
			),
		}
	elseif plume and not smokes then
		plume.loop:Stop()
		plume.part:Destroy()
		plume = nil
	end
	if plume then
		plume.part.Position = (at :: Vector3) + Vector3.new(0, 34, 0)
	end
end

local function step(dt: number)
	local see, now = Train:Now(), ctx:Now()
	local inside = Train:Inside() and see and see.inside
	local eye = ctx:Get("Mount"):Place()
	local here = eye and eye.Position or workspace.CurrentCamera.CFrame.Position
	if inside and not parts.Inside then
		make("Inside", 0.6, see)
	elseif parts.Inside and (not inside or parts.Inside.of ~= see.at) then
		drop("Inside")
	end
	if see then
		local at = require(Shared.Visit).place(see, now, 0).Position
		local far = Vector2.new(at.X - here.X, at.Z - here.Z).Magnitude
		signs(not inside and see.phase == "rides", see, at, far, now)
		if parts.Rolling and (inside or parts.Rolling.of ~= see.at or far > GONE) then
			drop("Rolling")
		elseif not parts.Rolling and not inside and far < NEAR then
			make("Rolling", 20, see)
		end
	else
		signs(false, nil, nil, 0, now)
		drop("Rolling")
	end
	local left = ctx.Store:Get("global.Train.left") or ctx.Store:Get("global.Train.box") or nil
	local at = left
		and (left.x and Vector2.new(left.x, left.z) or Vector2.new(left.rows[1].x, left.rows[1].z))
	local close = at and not inside and (at - Vector2.new(here.X, here.Z)).Magnitude < NEAR
	if parts.Left and (not close or parts.Left.of ~= left.till) then
		drop("Left")
	elseif close and not parts.Left then
		make("Left", 20, left)
	end
	for _, part in parts do
		part:Step(dt, see, now)
	end
end

function Train:_step(dt: number)
	step(dt)
end

function Train.Init(context)
	ctx = context
	ctx.Net:On("Fact", function(fact)
		if parts.Inside then
			parts.Inside:Fact(fact)
		end
	end)
	ctx.Net:On("Thanks", function(thanks)
		ctx.Stage.Sound:Play("cheer")
		if thanks.inside then
			ctx.Stage.Fx:Confetti()
		end
	end)
end

function Train.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(step, { name = "Train" })
		ctx.Bin:Add(function()
			for name in parts do
				drop(name)
			end
			signs(false, nil, nil, 0, 0)
		end)
	end)
end

return Train

--[[
	Print: the first footprint, the lake (lands/toon.md 6), and the small gold light that has been sitting on your shoulder since the
	first minute. Nobody ever says what it is. From eight hearts on the lake is as smooth as glass; whoever rides into the heel sees
	somebody in it who is not there. Then the toes ring, and a light runs south. The player keeps his hands all the time.

		local print = Print.new(ctx, parent, Story, function() return hearts end, spark)
		print:Step(dt, from)
		print:Play()              once more (pictures)
		print:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local LAND = "toon"
local HEEL = V(0, 0.25, -9)
local TOES = { V(-88, 0.3, 72), V(-32, 0.3, 104), V(32, 0.3, 104), V(88, 0.3, 72) } -- west to east
local SOUTH = { V(20, 1, 205), V(10, 1, 250), V(15, 1, 305), V(-10, 1, 352), V(-36, 1, 430), V(-32, 4, 620) } -- the brook
local SEEN = 700
local STANDS, TOE, RUNS, LONG = 6.4, 0.75, 10.5, 16 -- seconds: he is there; from one toe to the next; the light leaves; all of it
local NIGHT = { 19, 6 }
local PITCH = { 0, 4, 7, 12 } -- the four toes, in half tones

local Print = {}
Print.__index = Print

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Print.new(ctx: any, parent: Instance, Story: any, hearts: () -> number, spark: any): any
	return setmetatable({
		ctx = ctx,
		parent = parent,
		Story = Story,
		hearts = hearts,
		things = {},
		spark = spark,
		time = 0,
		found = nil, -- not looked yet
	}, Print)
end

function Print:_found(): boolean
	return self.ctx.Store:Get("profile.Story.prints." .. LAND) == true
end

function Print:_put(name: string, recipe: string): any
	local thing = self.things[name]
	if not thing then
		thing = Thing.new(self.ctx.World.Kit, recipe, self.parent)
		self.things[name] = thing
	end
	return thing
end

function Print:_drop(name: string)
	local thing = self.things[name]
	if thing then
		thing:Destroy()
		self.things[name] = nil
	end
end

function Print:Play()
	local camera = Workspace.CurrentCamera
	local look = if camera then camera.CFrame.LookVector else V(0, 0, -1)
	local flat = V(look.X, 0, look.Z)
	self.play = { t = 0, way = if flat.Magnitude > 0.05 then flat.Unit else V(0, 0, -1), toes = 0 }
end

-- He stands behind her, beyond the lake and up to the clouds; the water shows him upside down, the head towards the eye.
function Print:_somebody(t: number, from: Vector3?)
	local there = smooth(t / 1.6) * (1 - smooth((t - STANDS + 1.2) / 1.2))
	if there <= 0.01 then
		self:_drop("body")
		self:_drop("head")
		return
	end
	local way = self.play.way
	-- The feet at the far shore; he bends down once he has seen what sits there.
	local bends = smooth((t - 2.2) / 1.5)
	local wave = 0.8 * math.sin(self.time * 1.7)
	local feet = HEEL + way * 46 + V(0, 0.3, 0)
	local lies = CFrame.lookAt(feet, feet + way) -- -z of the pieces are the feet: the head comes towards the eye
	local body = self:_put("body", "toon/print_body")
	body:At(lies, 0.62, V(1, 1, 1 - 0.1 * bends))
	body:Veil(1 - 0.72 * there)
	local side = 0
	if from then
		local to = from - feet
		side = math.clamp(to:Dot(lies.RightVector) / 40, -1, 1)
	end
	local head = self:_put("head", "toon/print_head")
	head:At(
		lies
			* CFrame.new(side * 9 * bends, 0.12, 57 - 7 * bends + wave)
			* CFrame.Angles(0, math.rad(-16) * side * bends + math.rad(2) * math.sin(self.time * 0.9), 0),
		0.62 * (1 + 0.14 * bends)
	)
	head:Veil(1 - 0.8 * there)
end

function Print:_sequence(dt: number, from: Vector3?)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	self:_somebody(t, from)
	if at(0.05) then
		Stage.Sound:Play("breath", { pitch = 0.5 })
		Stage.Fx:Wave(HEEL, { size = 10 })
	elseif at(3.4) then
		-- And there it is, the light nobody has ever noticed.
		self.spark:Glow()
		Stage.Sound:Play("ready", {})
	end
	for i, toe in TOES do
		local moment = STANDS + (i - 1) * TOE
		if at(moment) then
			play.toes = i
			Stage.Sound:Play("bell", { pitch = 2 ^ (PITCH[i] / 12) })
			Stage.Fx:Burst("splash", toe, { size = 4 })
			Stage.Fx:Wave(toe, { size = 6 })
		end
	end
	if at(RUNS) then
		Stage.Sound:Play("whoosh", {})
		play.runner = self:_runner()
	end
	if play.runner then
		local k = math.clamp((t - RUNS) / (LONG - RUNS - 1), 0, 1) * (#SOUTH - 1)
		local i = math.min(#SOUTH - 1, math.floor(k) + 1)
		play.runner.part.Position = SOUTH[i]:Lerp(SOUTH[i + 1], k - (i - 1))
	end
	if t >= STANDS + 3 then
		self:_put("hair", "toon/print_hair"):At(CFrame.new(0, 1 + 0.4 * math.sin(self.time * 1.2), -9), 1)
	end
	if t >= LONG then
		if play.runner then
			play.runner.trail:Stop()
			play.runner.part:Destroy()
		end
		self:_drop("hair")
		self.play = nil
	end
end

function Print:_runner(): any
	local part = self.spark.part:Clone()
	part.Name = "South"
	part.Size = Vector3.one * 5
	part.Position = SOUTH[1]
	part.Parent = self.parent
	return {
		part = part,
		trail = self.ctx.Stage.Fx:Trail(part, { width = 5, life = 1.6, colour = part.Color, glow = 1 }),
	}
end

Print.HEEL = HEEL

function Print:Step(dt: number, from: Vector3?)
	self.time += dt
	local found = self:_found()
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local far = (eye - HEEL).Magnitude
	if self.found == false and found and far < SEEN then
		self:Play()
	end
	self.found = found
	local ready = not found and self.hearts() >= Config.PRINT
	if self.play then
		self:_sequence(dt, from)
	end
	local glass = (ready or self.play ~= nil) and far < SEEN
	if glass then
		local pane = self:_put("glass", "toon/print_glass")
		pane:At(CFrame.new(HEEL), 1)
		pane:Veil(0.42, 0.35)
	else
		self:_drop("glass")
	end
	-- The toes: one after the other in the film, and at night for whoever has found it.
	local hour = 12
	local Land = self.ctx:Get("Land")
	if Land and Land.Hour then
		hour = Land:Hour()
	end
	local night = found and not self.play and (hour >= NIGHT[1] or hour < NIGHT[2])
	for i, toe in TOES do
		local lit = far < SEEN and (night or self.play and self.play.toes >= i)
		if lit then
			local thing = self:_put("toe" .. i, "toon/print_toe")
			thing:At(CFrame.new(toe), 1)
			thing:Veil((if night then 0.72 else 0.35) + 0.1 * math.sin(self.time * 1.5 + i))
		else
			self:_drop("toe" .. i)
		end
	end
end

function Print:Destroy()
	if self.play and self.play.runner then
		self.play.runner.trail:Stop()
		self.play.runner.part:Destroy()
	end
	for name in table.clone(self.things) do
		self:_drop(name)
	end
end

return Print

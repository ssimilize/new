--[[
	Print: the first footprint, the lake (lands/toon.md 6), and the small gold light that has been sitting on your shoulder since the
	first minute. Nobody ever says what it is. From eight hearts on the lake is as smooth as glass; whoever rides into the heel sees
	somebody in it who is not there. Then the toes ring, and a light runs south. The player keeps his hands all the time.

		local print = Print.new(ctx, parent, Story, function() return hearts end, spark)
		print:Step(dt, from)      where she is
		print:Play()              once more (pictures)
		print:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Face = require(script.Parent.Face)
local Giant = require(script.Parent.Giant)
local Thing = require(script.Parent.Minute.Thing)

local SIZES = require(ReplicatedStorage.Content.Big).SIZES

local V = Vector3.new
local LAND = "toon"
local HEEL = V(0, 0.25, -9)
local TOES = { V(-88, 0.3, 72), V(-32, 0.3, 104), V(32, 0.3, 104), V(88, 0.3, 72) } -- west to east
local SOUTH = { V(20, 1, 205), V(10, 1, 250), V(15, 1, 305), V(-10, 1, 352), V(-36, 1, 430), V(-32, 4, 620) } -- the brook
local SEEN = 700
local STANDS, TOE, RUNS, LONG = 6.4, 0.75, 10.5, 16 -- seconds: he is there; from one toe to the next; the light leaves; all of it
local BLINKS, GLAD = 4.1, 5.05 -- seconds into it: a slow blink, and two glad arcs
local LARGE, LONGER = 0.62, 1.28 -- its size, 1 = 76 studs across; so much longer, because one looks at it aslant
local DRIFTS = { ["toon/lily"] = true, ["toon/duck"] = true } -- what makes room for it,
local DRIFT, RIM = 2.6, V(80, 0, 45) -- in so many seconds, to this rim
local TURNS = 9.4 -- seconds into it: the ducks look round at her, one after the other. They have seen it too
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

-- A slow blink: 1 = open.
local function blink(t: number): number
	return 1 - smooth(t / 0.32) + smooth((t - 0.46) / 0.42)
end

-- It leans in from behind her, over her shoulder, as large as the lake: so the water shows it upright beyond her, as it would show herself.
-- It opens its eyes, looks to the side, down to her, at what sits on her shoulder; it blinks, slowly, and is glad.
function Print:_somebody(t: number, from: Vector3?, tall: number)
	local there = smooth(t / 1.4) * (1 - smooth((t - STANDS + 1) / 1))
	if there <= 0.01 then
		self:_leaves()
		return
	end
	local way = self.play.way
	local she = from or HEEL
	-- Before her, but wholly on the water; it follows her softly.
	local to = she + way * (28 + tall * 0.4) - HEEL
	local far = math.sqrt((to.X / 60) ^ 2 + (to.Z / 22) ^ 2)
	to = V(to.X, 0, to.Z) / math.max(1, far)
	self.middle = if self.middle then self.middle:Lerp(to, 0.04) else to
	local neck = HEEL
		+ self.middle
		- way * (30 * LARGE * LONGER + 18 * (1 - smooth(t / 1.6)))
		+ V(0, 0.3 + 0.1 * math.sin(self.time * 1.7), 0)
	local lies = Giant.lying(neck, way) * CFrame.Angles(0, math.rad(2.5) * math.sin(self.time * 0.9), 0)
	self.face = self.face or Face.new(self.ctx, self.parent)
	local eyes: any = { glad = true, tall = LONGER }
	if t < GLAD then
		local side = smooth((t - 1.7) / 0.3) * (1 - smooth((t - 2.4) / 0.3))
		eyes = {
			open = smooth((t - 1) / 0.7) * (if t > BLINKS then blink(t - BLINKS) else 1),
			x = -0.9 * side + 0.5 * smooth((t - 3.4) / 0.3),
			y = -smooth((t - 2.5) / 0.35),
			tall = LONGER,
		}
	end
	self.face:At(lies, LARGE, eyes)
	self.face:Veil(1 - 0.86 * there)
	local lean = self:_put("lean", "toon/print_lean")
	lean:At(lies * CFrame.new(0, -0.05, 0), LARGE, V(1, 1, LONGER))
	lean:Veil(1 - 0.8 * there)
end

function Print:_leaves()
	self:_drop("lean")
	if self.face then
		self.face:Destroy()
		self.face, self.middle = nil, nil
	end
end

-- From the saddle the water is a narrow stripe. The eye goes up behind her and looks down with her; she goes on riding as before.
function Print:_rises(from: Vector3?, tall: number)
	if self.camera or not from or tall > 40 then
		return -- on a hill she looks down from high above anyway
	end
	self.camera = self.ctx.Stage.Camera:Take({
		name = "Print",
		priority = 20,
		blend = 1.1,
		fov = 58,
		subject = function()
			return self.at, self.tall, nil
		end,
		step = function()
			local way = self.play and self.play.way or V(0, 0, -1)
			local over = math.max(40, self.tall * 2)
			local eye = self.at - way * over * 0.72 + V(0, over, 0)
			return self.ctx.Stage.Camera.look(eye, self.at + way * 20), 58
		end,
	})
end

function Print:_sinks(seconds: number)
	if self.camera then
		self.camera:Release(seconds)
		self.camera = nil
	end
end

-- The leaves and the ducks drift to the rim when the water becomes glass, and come back afterwards.
function Print:_clears(dt: number, open: boolean)
	local Land = self.ctx:Get("Land")
	self.open = math.clamp((self.open or 0) + (if open then dt else -dt) / DRIFT, 0, 1)
	if open and not self.pads then
		self.pads = {}
		for _, row in Land:Things(HEEL.X, HEEL.Z, 62) do
			if DRIFTS[row.recipe] then
				local x, z = row.x - HEEL.X, row.z - HEEL.Z
				local a = math.atan2(z, x) + (if row.recipe == "toon/duck" then 0.33 else 0)
				table.insert(self.pads, {
					row = row,
					by = V(math.cos(a) * RIM.X - x, 0, math.sin(a) * RIM.Z - z),
					late = (#self.pads * 7 % 9) / 30,
					duck = row.recipe == "toon/duck",
					looks = 0, -- 0 to 1: it has turned to her
				})
			end
		end
	end
	if self.pads then
		local her, t = self.at, if self.play then self.play.t else 0
		for n, pad in self.pads do
			local k = smooth((self.open - pad.late) / 0.7)
			local move = CFrame.new(pad.by * k)
			if pad.duck then
				local looks = her ~= nil and t > TURNS + pad.late * 6
				if looks and pad.looks == 0 then
					self.ctx.Stage.Sound:Play(
						"squeak",
						{
							at = V(pad.row.x, 2, pad.row.z) + pad.by,
							pitch = 1.1 + 0.15 * (n % 4),
							volume = 0.6,
						}
					)
				end
				pad.looks = math.clamp(pad.looks + (if looks then dt / 0.5 else -dt / 1.5), 0, 1)
				if pad.looks > 0 and her then
					local x, z = pad.row.x + pad.by.X * k, pad.row.z + pad.by.Z * k
					local turn = (math.atan2(her.X - x, her.Z - z) - pad.row.r + math.pi) % (2 * math.pi)
						- math.pi
					local own = CFrame.new(pad.row.x, 0, pad.row.z)
					local hop = 1.6 * math.sin(pad.looks * math.pi)
					move *= own * CFrame.Angles(0, turn * smooth(pad.looks), 0) * own:Inverse() + V(0, hop, 0)
				end
			end
			Land:Lay(pad.row, if k > 0 or pad.looks > 0 then move else nil)
		end
		if self.open == 0 then
			self.pads = nil
		end
	end
end

function Print:_sequence(dt: number, from: Vector3?, tall: number)
	local play, Stage = self.play, self.ctx.Stage
	local was = play.t
	play.t += dt
	local t = play.t
	local function at(moment: number): boolean
		return was < moment and t >= moment
	end
	self:_somebody(t, from, tall)
	if at(0.05) then
		self:_rises(from, tall)
		Stage.Sound:Play("breath", { pitch = 0.5 })
		Stage.Fx:Wave(HEEL, { size = 10 })
	elseif at(3.4) then
		-- And there it is, the light nobody has ever noticed.
		self.spark:Glow()
		Stage.Sound:Play("ready", {})
	elseif at(GLAD) then
		Stage.Sound:Play("giggle", { pitch = 0.6, volume = 0.7 })
		Stage.Fx:Wave(HEEL + (self.middle or V(0, 0, 0)), { size = 8 })
	elseif at(STANDS - 0.5) then
		self:_sinks(1.2)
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
	local Mount = self.ctx:Get("Mount")
	self.at, self.tall = from or self.at or HEEL, SIZES[(if Mount then Mount:Size() else 0) + 1].studs
	local found = self:_found()
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local far = (eye - HEEL).Magnitude
	if self.found == false and found and far < SEEN then
		self:Play()
	end
	self.found = found
	local ready = not found and self.hearts() >= Config.PRINT
	if self.play then
		self:_sequence(dt, from, self.tall)
	end
	local glass = (ready or self.play ~= nil) and far < SEEN
	if glass then
		local pane = self:_put("glass", "toon/print_glass")
		pane:At(CFrame.new(HEEL), 1)
		pane:Veil(0.42, 0.35)
	else
		self:_drop("glass")
	end
	if glass or self.pads then
		self:_clears(dt, glass)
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
	self:_sinks(0.3)
	self:_leaves()
	for _, pad in self.pads or {} do
		self.ctx:Get("Land"):Lay(pad.row, nil)
	end
	for name in table.clone(self.things) do
		self:_drop(name)
	end
end

return Print

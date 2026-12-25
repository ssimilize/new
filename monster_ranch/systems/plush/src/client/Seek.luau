--[[
	Seek: hide and seek as one sees it. Her eyes open, a pool of light lies on the quilt with a rim of small lamps that follow hill and valley, and two
	bands of light lead up to her face: so everybody sees where she looks and where she is going to look. No word, no clock.

	  Seek.new(ctx, floor) -> seek                floor(x, z) -> height
	  seek:Step(dt, now, state, me, sees)         state = global.Plush.seek; me = { at, size, moving } or nil: not in the land;
	                                              sees = her face is in sight, also from the next land
	  seek:Fact(fact, own, at: Vector3?)          giggle, found, sought
	  seek:Hidden() -> boolean                    I pass for something here
	  seek:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Plush
local Bin = require(ReplicatedStorage.Packages.Bin)
local Config = require(Shared.Config)
local Rules = require(Shared.Seek)
local Swap = require(script.Parent.Swap)
local SEEK = Config.SEEK

local LAMPS = 18
local WARM = Color3.fromRGB(255, 226, 150)

local Seek = {}
Seek.__index = Seek

function Seek.new(ctx: any, floor: (number, number) -> number): any
	return setmetatable({
		ctx = ctx,
		floor = floor,
		lamps = {},
		hidden = false,
		sit = {},
		second = 0,
		eyes = Swap.new(ctx, "plush/sleeper_nap", "plush/sleeper_wake"),
	}, Seek)
end

function Seek:Hidden(): boolean
	return self.hidden
end

local function lamp(size: number): Part
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CastShadow = false
	part.Material, part.Color = Enum.Material.Neon, WARM
	part.Size = Vector3.one * size
	return part
end

function Seek:_light()
	if self.bin then
		return
	end
	local bin = Bin.new()
	self.bin, self.spot = bin, Vector3.new(Config.LAND.x + SEEK.face.x + 120, 60, Config.LAND.z + SEEK.face.z)
	for i = 1, LAMPS do
		local part = bin:Add(lamp(2.2))
		part.Parent = workspace
		self.lamps[i] = part
	end
	local middle = bin:Add(lamp(0.4))
	middle.Transparency = 1
	middle.Parent = workspace
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Shadows = WARM, 60, 2.2, false
	glow.Parent = middle
	local down = Instance.new("Attachment")
	down.Parent = middle
	self.middle, self.glow = middle, glow
	for _, side in { -1, 1 } do
		local eye = bin:Add(lamp(0.4))
		eye.Transparency = 1
		local x, z = Config.at(SEEK.face.x + 70, SEEK.face.z + side * 34)
		eye.Position = Vector3.new(x, SEEK.eyes, z)
		local up = Instance.new("Attachment")
		up.Parent = eye
		local band = Instance.new("Beam")
		band.Attachment0, band.Attachment1 = up, down
		band.Width0, band.Width1 = 10, SEEK.wide * 1.7
		band.FaceCamera = true
		band.LightEmission, band.LightInfluence = 0.7, 0
		band.Color = ColorSequence.new(WARM)
		band.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.7),
			NumberSequenceKeypoint.new(0.8, 0.86),
			NumberSequenceKeypoint.new(1, 1),
		})
		band.Parent = eye
		eye.Parent = workspace
	end
end

function Seek:_dark()
	if self.bin then
		self.bin:Destroy()
		self.bin = nil
		table.clear(self.lamps)
	end
end

-- Her shut eyes are a thing of the land: as long as she is awake one does not see them.
function Seek:_eyes(open: boolean)
	local was = self.eyes:Other()
	self.eyes:Set(open)
	local now = self.eyes:Other()
	if now and not was then
		self.ctx.Stage.Sound:Play("pop", { at = now:GetPivot().Position, pitch = 0.6 })
	end
end

-- While she sits up (client/Slope) her eyes go with her head.
function Seek:Raise(rise: CFrame?)
	local eyes, row = self.eyes:Other(), self.eyes:Row()
	if eyes and row and (rise or self.raised) then
		eyes:PivotTo(self.ctx:Get("Land"):Place(row) * (rise or CFrame.identity))
	end
	self.raised = rise ~= nil
end

function Seek:_hides(): { any }
	if not self.hides then
		local Land = self.ctx:Get("Land")
		self.hides = Rules.hides(Land:Rows("plush"), function(row)
			return Land:Place(row).Position.Y - Land:Floor(row.x, row.z)
		end)
	end
	return self.hides
end

-- What I notice of myself: whether I pass for something, and that I am going to laugh.
function Seek:_mine(dt: number, me: any, found: boolean)
	local x, z = me.at.X - Config.LAND.x, me.at.Z - Config.LAND.z
	local hide = not found and not me.moving and Rules.passes(me.size, x, z, self:_hides())
	if (hide ~= nil and hide ~= false) ~= self.hidden then
		self.hidden = not self.hidden
		if self.hidden then
			self.ctx.Stage.Sound:Play("rustle", { at = me.at })
			self.ctx.Stage.Fx:Burst(
				"feathers",
				me.at + Vector3.new(0, 2 + me.size * 3, 0),
				{ size = 0.8 + me.size * 0.6 }
			)
			self.ctx.Stage.Buzz("light")
		end
	end
	if not found and Rules.sit(self.sit, dt, x, z) == "soon" then
		self.ctx.Stage.Buzz("medium")
		self.ctx.Stage.Sound:Play("breath", { at = me.at, pitch = 1.4 })
	end
	-- She will giggle: three rings of dust round her feet, each smaller than the one before. Whoever moves away has none.
	local left = if found then math.huge else Rules.left(self.sit)
	local ring = if left > 0 and left <= SEEK.soon then 3 - math.ceil(left / SEEK.soon * 3) + 1 else 0
	if ring ~= self.ring then
		self.ring = ring
		if ring > 0 then
			local Fx, wide = self.ctx.Stage.Fx, (4 - ring) * (0.7 + me.size * me.size * 0.7)
			Fx:Burst("ring", me.at + Vector3.new(0, 0.6, 0), { size = wide })
			Fx:Burst("dust", me.at, { size = wide * 0.7 })
			self.ctx.Stage.Buzz("light")
		end
	end
end

function Seek:Step(dt: number, now: number, state: any, me: any, sees: boolean?)
	local Stage = self.ctx.Stage
	local phase, into = "done", 0
	if state then
		phase, into = Rules.phase(state, now)
	end
	self:_eyes(
		(me ~= nil or sees == true)
			and (phase == "laugh" or phase == "slope" or phase == "seek" or phase == "over")
	)
	if not me or phase == "done" then
		self:_dark()
		self.hidden, self.sit = false, {}
		return
	end
	local found = state.found["u" .. self.ctx.Player.UserId] == true
	if phase == "count" then
		-- She counts: one hears it all over the land, and it gets faster at the end.
		local second = math.floor(into)
		if second ~= self.second then
			self.second = second
			Stage.Sound:Play("tick", { pitch = 0.8 + second * 0.03 })
		end
	end
	if phase == "count" or phase == "seek" then
		self:_mine(dt, me, found)
	else
		self.hidden = false
	end
	if phase ~= "seek" then
		self:_dark()
		return
	end
	self:_light()
	local _, light = Rules.look(into)
	local x, z = Config.at(state.x, state.z)
	local goal = Vector3.new(x, self.floor(x, z), z)
	self.spot = self.spot:Lerp(goal, 1 - math.exp(-dt * (if light == "moves" then 1.6 else 6)))
	local wide = SEEK.wide * (if light == "lies" then 1 elseif light == "moves" then 0.7 else 0.5)
	self.wide = (self.wide or wide) + (wide - (self.wide or wide)) * math.min(1, dt * 6)
	self.middle.Position = self.spot + Vector3.new(0, 14, 0)
	self.glow.Brightness = if light == "lies" then 3 else 1.6
	for i, part in self.lamps do
		local a = i / LAMPS * 2 * math.pi + now * 0.5
		local px, pz = self.spot.X + math.sin(a) * self.wide, self.spot.Z + math.cos(a) * self.wide
		part.Position = Vector3.new(px, self.floor(px, pz) + 1.4, pz)
	end
	-- It lies on me, and I hold my breath.
	local off = (me.at - self.spot) * Vector3.new(1, 0, 1)
	local second = math.floor(into * 1.6)
	if light == "lies" and not found and off.Magnitude < SEEK.wide + 20 and second ~= self.second then
		self.second = second
		Stage.Sound:Play("heart", { at = me.at })
	end
end

function Seek:Fact(fact: any, own: boolean, at: Vector3?)
	local Stage = self.ctx.Stage
	if fact.what == "sought" then
		for _, user in fact.users do
			local seen = self.ctx:Get("Mount"):Seen(user)
			if seen then
				Stage.Fx:Burst("stars", seen.at + Vector3.new(0, seen.tall, 0), { size = 2 })
			end
		end
		Stage.Sound:Play("cheer", {})
	elseif at and fact.what == "giggle" then
		Stage.Sound:Play("giggle", { at = at, pitch = 1.3 })
		Stage.Fx:Burst("ring", at + Vector3.new(0, 4, 0), { size = 2 })
	elseif at and fact.what == "found" then
		-- A kiss as large as a house.
		Stage.Fx:Burst("hearts", at + Vector3.new(0, 6, 0), { size = 4 })
		Stage.Sound:Play("squeak", { at = at, pitch = 0.6 })
		if own then
			Stage.Buzz("medium")
		end
	end
end

function Seek:Destroy()
	self:_dark()
	self:_eyes(false)
end

return Seek

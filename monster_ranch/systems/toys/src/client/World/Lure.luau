--[[
	Lure: a feather on a string, or a spot of light on the grass. It goes where the finger goes; pets creep after it, wiggle and
	pounce. A caught one slips away again. A giant bends over the fence and claps her paw on it: that shakes the ranch.
]]

local replicated = game:GetService("ReplicatedStorage")
local Glow = require(replicated.Packages.Craft.Glow)
local Rules = require(replicated.Systems.Toys.Rules)

local Lure = {}
Lure.__index = Lure

local FLAT = Vector3.new(1, 0, 1)
local JUMP, NEAR = 0.5, 9
local GIANT_EVERY = 11
local LIGHT = Color3.fromRGB(255, 226, 90)

function Lure.new(hand: any, _: any, kind: string)
	local self = setmetatable({
		hand = hand,
		ctx = hand.ctx,
		crew = hand.crew,
		spot = kind == "spot",
		at = hand.look + Vector3.new(0, 0, 6),
		swing = Vector3.zero,
		again = {},
		count = 0,
		giant = 6,
		moved = 0,
	}, Lure)
	self.goal = self.at
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Shape = Enum.PartType.Cylinder
	if self.spot then
		part.Name, part.Material = "ToysSpot", Enum.Material.Neon
		part.Color = Glow.colour(LIGHT, true)
		part.Size = Vector3.new(0.12, 4, 4)
	else
		part.Name, part.Material = "ToysString", Enum.Material.SmoothPlastic
		part.Color = Color3.fromRGB(255, 244, 224)
	end
	part.Parent = hand.folder
	self.part = part
	self.crew:Watch(function()
		return hand.plot * (self.at + Vector3.new(0, if self.spot then 0.2 else 2, 0))
	end)
	return self
end

function Lure:Down(ground: Vector3)
	self.goal = Rules.inside(ground)
	self.hand:Learned()
end
Lure.Move = Lure.Down

function Lure:Up() end

function Lure:_pounce(member: any)
	local goal = self.at * FLAT
	member:Hold(1.6)
	self.again[member.line] = self.hand.clock + 1.6 + (#member.line % 4) * 0.35
	member:Do(
		"jump",
		{ to = goal, height = 2.5 + member.body.height * 0.4, seconds = JUMP, crouch = 0.16 },
		function()
			local Stage = self.ctx.Stage
			if (self.at * FLAT - goal).Magnitude < 2.2 + member.body.height * 0.3 then
				-- Got it! And there it goes.
				self.count += 1
				Stage.Fx:Burst(
					if self.spot then "sparks" else "feathers",
					self.hand.plot * self.at,
					{ size = 1 }
				)
				Stage.Sound:Play("squeak", { at = self.hand.plot * self.at, pitch = 1.3 })
				Stage.Sound:Note(self.count)
				Stage.Buzz("medium")
				member:Do("proud")
				local away = (self.at - member:At()) * FLAT
				away = if away.Magnitude > 0.2 then away.Unit else Vector3.xAxis
				self.goal = Rules.inside(self.goal + away * 9)
				self.ctx.Cue:Publish("Fetched", member.line)
			else
				member:Do(if self.count % 2 == 0 then "shake" else "tumble")
			end
		end
	)
end

function Lure:_giant()
	local giant = self.crew:Giant(self.at)
	if not giant then
		return
	end
	giant.body:LookAt(self.crew.watched)
	giant:Do("hop", nil, function()
		local Stage = self.ctx.Stage
		Stage.Ground:Jolt(giant.body.place.Position, math.clamp(giant.body.height / 34, 0.4, 1))
		self.goal = Rules.inside(self.goal + Vector3.new(0, 0, -10))
		for _, member in self.crew:Free() do
			member:Hold(1.4)
			member:Do("tumble")
		end
		giant:Say("giggle")
		giant.guest.Give()
	end)
end

function Lure:Step(dt: number): CFrame?
	local hand = self.hand
	local before = self.at
	self.at = self.at:Lerp(self.goal, 1 - math.exp(-11 * dt))
	local speed = (self.at - before) / math.max(dt, 0.001)
	self.swing = self.swing:Lerp(speed, 1 - math.exp(-6 * dt))
	self.moved = if speed.Magnitude > 2 then 0 else self.moved + dt
	local home = self.home or hand.want
	self.home = home
	hand.want = home:Lerp(self.at * FLAT, 0.35)
	-- One after the other they creep up and pounce.
	for _, member in self.crew:Free() do
		local off = (self.at - member:At()) * FLAT
		if off.Magnitude > NEAR + member.body.height * 0.3 then
			member:Hold(0.45)
			member:Run(member:At() + off - off.Unit * (4 + member.body.height * 0.3))
		elseif (self.again[member.line] or 0) < hand.clock then
			self:_pounce(member)
		end
	end
	self.giant -= dt
	if self.giant <= 0 then
		self.giant = GIANT_EVERY
		self:_giant()
	end
	local still = if self.ctx.Prefs.Motion() then 1 else 0.3
	if self.spot then
		local wide = 4 + 0.3 * math.sin(hand.clock * 5) * still
		self.part.Size = Vector3.new(0.12, wide, wide)
		self.part.CFrame = hand.plot
			* (CFrame.new(self.at * FLAT + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2))
		-- The lamp in the hand points there.
		local from = hand:Rest()
		return CFrame.lookAt(from, self.at) * CFrame.Angles(math.pi / 2, 0, 0)
	end
	-- The feather hangs over the place and swings behind.
	local lean = Vector3.new(math.clamp(self.swing.X, -30, 30), 0, math.clamp(self.swing.Z, -30, 30)) / 30
	local top = self.at * FLAT + Vector3.new(0, 4.6 + 0.4 * math.sin(hand.clock * 3) * still, 0)
	local place = CFrame.new(top)
		* CFrame.Angles(lean.Z * 0.9, math.pi + math.sin(hand.clock * 2.3) * 0.5 * still, -lean.X * 0.9)
	local from = hand:Rest() + Vector3.new(0, 1, 0)
	local way = top - from
	self.part.Size = Vector3.new(way.Magnitude, 0.09, 0.09)
	self.part.CFrame = hand.plot * (CFrame.lookAt(from + way / 2, top) * CFrame.Angles(0, math.pi / 2, 0))
	return place
end

function Lure:Clear()
	self.crew:Watch(nil)
	self.part:Destroy()
	self.hand.want = self.home or self.hand.want
end

return Lure

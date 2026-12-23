--[[
	Circle: cushions around a small fire on the plaza, open towards the clock. Whoever sits down makes the fire bigger, and
	the smallest pet at home comes and lies beside them.

		local circle = Circle.new(world)
		circle.Sitting    Live: I sit          circle.Free    Live: a cushion beside me nobody sits on, or nil
		circle:Sit()      circle:Stand()       circle:Step(dt)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Live = require(ReplicatedStorage.Packages.Live)
local Spring = require(ReplicatedStorage.Packages.Spring)
local shared = ReplicatedStorage.Systems.Together
local Config = require(shared.Config)
local Spots = require(shared.Spots)

local TOP = 1.15 -- of a cushion
local HIP = 1.1 -- from there to the middle of a sitting body
local REACH = 7
local COLOURS = { 0xFF8FA3, 0xFFC94F, 0x7ADB6A, 0x5FC8FF, 0xB08CFF, 0xFF9D5C, 0x6FE0C8 }
local SMALL = 7 -- studs: a bigger pet does not fit between two cushions

local Circle = {}
Circle.__index = Circle

local function peek(value: any): any
	return Live.Untrack(function()
		return value()
	end)
end

local function plate(name: string, at: CFrame, size: Vector3, folder: any): any
	local part = Instance.new("Part")
	part.Name = name
	part.Size, part.CFrame, part.Transparency = size, at, 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
		true, false, false, false, false
	part.Parent = folder
	return part
end

function Circle.new(world: any)
	local ctx = world.ctx
	local Kit = ctx.World.Kit
	local self = setmetatable({
		world = world,
		Sitting = Live.Value(false),
		Free = Live.Value(nil :: number?),
		seats = {},
		things = {},
		count = 0,
		hop = Spring.new(0, 4, 0.35),
		glow = 0,
		t = 0,
		lookIn = 0,
		pet = nil :: any,
	}, Circle)
	local middle = Spots.PLAZA * CFrame.new(Spots.CIRCLE)
	self.middle = middle.Position
	-- Their fronts are +z: the flame's face looks at the cushion in the middle.
	self.flameAt = middle * CFrame.new(0, 0.9, 0)
	table.insert(self.things, Kit:Put("toon/plaza_fire", middle, { parent = world.folder, shadow = false }))
	self:_flame(1)
	-- Its light on everybody around it.
	local lamp = plate("Lamp", self.flameAt * CFrame.new(0, 1.6, 0), Vector3.one * 0.2, world.folder)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 170, 84), 20, 1.6
	light.Shadows = false
	light.Parent = lamp
	self.light = light
	table.insert(self.things, lamp)
	for index = 1, Config.CUSHIONS do
		local at = Spots.cushion(index, Config.CUSHIONS)
		self.seats[index] = at
		table.insert(
			self.things,
			Kit:Put("toon/plaza_cushion", at, {
				parent = world.folder,
				shadow = false,
				colour = Color3.fromHex(string.format("%06X", COLOURS[(index - 1) % #COLOURS + 1])),
			})
		)
		-- Something to sit on that holds: the body stays with the physics, so everybody sees it there.
		local hold = plate("Hold", at * CFrame.new(0, TOP / 2, 0), Vector3.new(3.4, TOP, 3.4), world.folder)
		hold.CanCollide = true
		table.insert(self.things, hold)
	end
	return self
end

-- Bigger with everybody who sits there: another flame of the same kind.
function Circle:_flame(scale: number)
	local Kit = self.world.ctx.World.Kit
	if self.flame then
		Kit:Drop(self.flame)
	end
	self.flame = Kit:Put(
		"toon/plaza_flame",
		self.flameAt,
		{ parent = self.world.folder, shadow = false, scale = scale }
	)
end

function Circle:_human(): any
	local character = self.world.ctx.Player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

function Circle:Sit()
	local world = self.world
	local index, root, human = peek(self.Free), world.root(), self:_human()
	if not index or not root or not human or peek(self.Sitting) or world.busy() then
		return
	end
	local seat = self.seats[index]
	root.CFrame = seat * CFrame.new(0, TOP + HIP, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	human.Sit = true
	self.seat = seat
	self.since = 0
	self.Sitting(true)
	local Stage = world.ctx.Stage
	Stage.Sound:Play("bounce", { at = seat.Position, pitch = 1.2 })
	Stage.Fx:Burst("dust", seat.Position + Vector3.yAxis * TOP, { size = 0.6 })
	self:_call(seat)
end

-- The smallest one at home that has nothing to do.
function Circle:_call(seat: CFrame)
	local Pets = self.world.ctx:Get("Pets")
	if not Pets then
		return
	end
	local team = Live.Untrack(function()
		return Pets:Team()
	end)
	local free = {}
	for line in self.world.ctx.Store:Get("profile.Pets.pets") or {} do
		local body = Pets:Body(line)
		if
			body
			and body.place
			and body.height < SMALL
			and not table.find(team.jump, line)
			and not table.find(team.fly, line)
		then
			table.insert(free, { line = line, small = body.height })
		end
	end
	table.sort(free, function(a, b)
		return a.small < b.small or a.small == b.small and a.line < b.line
	end)
	if #free == 0 then
		return
	end
	local line, small, body = free[1].line, free[1].small, nil
	for _, row in free do
		body = Pets:Borrow(row.line, "Together")
		if body then
			line, small = row.line, row.small
			break
		end
	end
	local own = body == nil
	if own then
		-- All of them are busy at home. Nobody sits here alone: then the smallest is in two places, as in the band.
		body = self.world.ctx.Critters.New({
			line = line,
			kg = math.max(1, Pets:Kg(line)),
			size = small,
			own = true,
			still = true,
			quiet = true,
			parent = self.world.folder,
		})
	end
	local at = seat * CFrame.new(1.9 + small * 0.4, 0, -0.6)
	body:Place(at)
	body:Do("lie")
	body:Mood("happy")
	body:LookAt(self.flameAt.Position)
	self.pet = { line = line, body = body, purr = 3, copy = own }
	self.world.ctx.Stage.Sound:Play("poof", { at = at.Position, volume = 0.6 })
	self.world.ctx.Stage.Fx:Burst("dust", at.Position, { size = 1 })
end

function Circle:_letGo()
	local pet = self.pet
	self.pet = nil
	if not pet then
		return
	elseif pet.copy then
		if not pet.body.gone then
			self.world.ctx.Stage.Fx:Burst("dust", pet.body.place.Position, { size = 0.8 })
			pet.body:Destroy()
		end
		return
	end
	if not pet.body.gone then
		pet.body:LookAt(nil)
		pet.body:Stop()
	end
	local Pets = self.world.ctx:Get("Pets")
	if Pets then
		Pets:GiveBack(pet.line)
	end
end

function Circle:Stand()
	if not peek(self.Sitting) then
		return
	end
	self.Sitting(false)
	self:_letGo()
	local human = self:_human()
	if human then
		human.Sit = false
	end
end

-- Who sits where: seen, not told. Bodies of others come from their own phones.
function Circle:_look()
	local world = self.world
	local taken, count = {}, 0
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character.PrimaryPart
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if root and human and human.Sit and (root.Position - self.middle).Magnitude < 14 then
			for index, seat in self.seats do
				if (root.Position - seat.Position).Magnitude < 3.2 then
					taken[index] = true
					count += 1
					break
				end
			end
		end
	end
	if count > self.count then
		self.hop:Kick(9)
		world.ctx.Stage.Sound:Play("heart", { at = self.middle, pitch = 0.9 + 0.1 * count })
		world.ctx.Stage.Fx:Burst(
			"hearts",
			self.middle + Vector3.yAxis * 4,
			{ size = 0.8 + 0.12 * count, count = 2 * count }
		)
	end
	if count ~= self.count then
		self:_flame(1 + 0.2 * count)
	end
	self.count = count
	local feet, near, best = world.feet(), nil, REACH
	if not world.busy() then
		for index, seat in self.seats do
			local far = (seat.Position - feet).Magnitude
			if not taken[index] and far < best then
				near, best = index, far
			end
		end
	end
	if peek(self.Free) ~= near then
		self.Free(near)
	end
end

function Circle:Step(dt: number)
	local world = self.world
	if peek(self.Sitting) then
		self.since += dt
		local human, root = self:_human(), world.root()
		local gone = not root or (root.Position - self.seat.Position).Magnitude > 6
		-- Up again by a jump, a launch or a bubble.
		if not human or gone or world.busy() or (self.since > 0.3 and not human.Sit) then
			self:Stand()
		end
		local pet = self.pet
		if pet then
			pet.purr -= dt
			if pet.purr <= 0 and not pet.body.gone then
				pet.purr = 7
				world.ctx.Stage.Sound:Play("purr", { at = pet.body.place.Position, volume = 0.6 })
				world.ctx.Stage.Fx:Burst("hearts", pet.body:Anchor("head"), { size = 0.6, count = 1 })
			end
		end
	end
	if not world.near(self.middle, 150) then
		return
	end
	self.lookIn -= dt
	if self.lookIn <= 0 then
		self.lookIn = 0.25
		self:_look()
	end
	self.t += dt
	self.hop:Step(dt)
	local s = 1 + 0.2 * self.count
	-- It dances.
	self.flame:PivotTo(
		self.flameAt
			* CFrame.new(0, math.max(0, self.hop.Position) + 0.06 * math.sin(self.t * 7.1), 0)
			* CFrame.Angles(
				0.05 * math.sin(self.t * 5.3),
				0.25 * math.sin(self.t * 0.7),
				0.07 * math.sin(self.t * 4.1)
			)
	)
	self.light.Brightness = 1.2 + 0.35 * s + 0.25 * math.sin(self.t * 11) * math.sin(self.t * 3.7)
	self.glow -= dt
	if self.glow <= 0 then
		self.glow = 1.1
		world.ctx.Stage.Fx:Burst("embers", self.middle + Vector3.yAxis * (2 + s), { size = 0.6 * s })
	end
end

function Circle:Destroy()
	self:Stand()
	for _, thing in self.things do
		if thing.Name == "Hold" or thing.Name == "Lamp" then
			thing:Destroy()
		else
			self.world.ctx.World.Kit:Drop(thing)
		end
	end
	table.clear(self.things)
	self.world.ctx.World.Kit:Drop(self.flame)
end

return Circle

--[[
	Group: the pets around the player, all of them looking into the camera.

		local group = Group.new(ctx, plot, eye)     eye() -> Vector3: where the camera is
		group:Pose(row)        a row of Config.POSES; also for whoever still comes running
		group:Step(dt)         group.Middle, group.Wide, group.Tall     what the camera has to show
		group:Destroy()        everybody goes back to their day

	The team comes first, then who is nearest. Somebody who is busy elsewhere does not come.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Ranch = require(ReplicatedStorage.Content.Ranch)
local shared = ReplicatedStorage.Systems.Postcards
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local WHO = "Postcards"
local FLAT = 5.6 -- studs over the ground: higher up the player stands on something
local EDGE = 50
local COMES = 9 -- studs they still have to run

local Group = {}
Group.__index = Group

function Group.new(ctx: any, plot: CFrame, eye: () -> Vector3): any
	local character = ctx.Player.Character
	local root = character and character.PrimaryPart
	if not root then
		return nil
	end
	local self = setmetatable({ ctx = ctx, eye = eye, root = root, pets = {}, time = 0 }, Group) :: any
	-- Where the player stands, if that is a place for a picture; else the meadow.
	local at = plot:PointToObjectSpace(root.Position)
	local high = at.Y
	local hill = (Vector3.new(at.X, 0, at.Z) - Ranch.HILL).Magnitude < Ranch.HILL_RADIUS
	if high > FLAT or high < 0 or hill or math.abs(at.X) > EDGE or math.abs(at.Z) > EDGE then
		at = Ranch.MEADOW + Vector3.new(0, 3, 0)
	end
	local ground = plot * CFrame.new(at.X, 0, at.Z)
	-- The camera stands on the side away from the tower, so the tower is in the picture.
	local out = (ground.Position - Vector3.zero) * Vector3.new(1, 0, 1)
	out = if out.Magnitude < 1 then Vector3.zAxis else out.Unit
	self.base = CFrame.lookAlong(ground.Position, -out) -- its +z is where the camera is
	-- The sun stands where it stands: a soft lamp from the front keeps faces out of the shade.
	local lamp = Instance.new("Attachment")
	lamp.Name = "PhotoLamp"
	lamp.WorldPosition = (self.base * CFrame.new(3, 9, 12)).Position
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Color = 34, 1.1, Color3.fromRGB(255, 240, 214)
	light.Parent = lamp
	lamp.Parent = workspace.Terrain
	self.lamp = lamp
	self.held = root.Anchored
	root.Anchored = true
	root.CFrame = CFrame.lookAlong(ground.Position + Vector3.new(0, math.min(at.Y, 3), 0), out)

	local list = self:_who(ground.Position)
	local places, wide, tall = Rules.group(list)
	self.Middle, self.Wide, self.Tall = ground.Position, wide, tall
	for _, place in places do
		self:_call(place)
	end
	return self
end

-- Whose turn it is: { line, studs }.
function Group:_who(middle: Vector3): { any }
	local Pets = self.ctx:Get("Pets")
	if not Pets then
		return {}
	end
	local list, seen = {}, {}
	local function add(line: string)
		if not seen[line] and #list < Config.MOST_PETS then
			seen[line] = true
			table.insert(list, { line = line, studs = Laws.bodyStuds(Pets:Kg(line)) })
		end
	end
	local team = Pets:Team()
	for _, line in team.jump do
		add(line)
	end
	for _, line in team.fly do
		add(line)
	end
	local others = {}
	for line in self.ctx.Store:Get("profile.Pets.pets") or {} do
		local body = Pets:Body(line)
		if body and body.place then
			table.insert(others, { line = line, far = (body.place.Position - middle).Magnitude })
		end
	end
	table.sort(others, function(a, b)
		return if a.far ~= b.far then a.far < b.far else a.line < b.line
	end)
	for _, row in others do
		add(row.line)
	end
	return list
end

function Group:_call(place: any)
	local Pets = self.ctx:Get("Pets")
	local body = Pets:Borrow(place.line, WHO)
	if not body then
		return
	end
	local spot = (self.base * CFrame.new(place.x, 0, place.z)).Position
	local pet = { line = place.line, body = body, spot = spot, next = 0 } :: any
	table.insert(self.pets, pet)
	-- From the other end of the ranch it would take too long: the last steps are enough.
	local way = body.place.Position - spot
	if way.Magnitude > COMES then
		body:Place(CFrame.lookAt(spot + way.Unit * COMES * Vector3.new(1, 0, 1), spot))
	end
	body:Mood("happy")
	body:WalkTo(spot, { speed = "run" }):Then(function(walk)
		if not walk.Cut and not self.gone and not body.gone then
			pet.there = true
			body:Place(CFrame.lookAt(spot, self:_flat(spot)))
			self:_strike(pet)
		end
	end)
end

function Group:_flat(from: Vector3): Vector3
	local eye = self.eye()
	return Vector3.new(eye.X, from.Y, eye.Z)
end

function Group:_strike(pet: any)
	if pet.act then
		pet.act:Stop()
		pet.act = nil
	end
	pet.body:LookAt(self.eye())
	local row = self.pose
	if row and row.act then
		pet.act = pet.body:Do(row.act)
		pet.next = row.again or math.huge
	else
		pet.next = math.huge
	end
end

-- From where nothing stands in front of them: degrees around the group, straight on if that is free.
function Group:Free(far: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { self.ctx.Player.Character, workspace:FindFirstChild("Critters") }
	local best, fewest = 0, math.huge
	for _, yaw in Config.LOOK_FROM do
		local turn = self.base * CFrame.Angles(0, math.rad(yaw), 0)
		local eye = (turn * CFrame.new(0, 3 + far * 0.16, far)).Position
		local hits = 0
		for _, share in { -0.8, -0.3, 0.3, 0.8 } do
			for _, high in { 1.2, 4 } do
				local at = (turn * CFrame.new(share * self.Wide, high, 3)).Position
				hits += if workspace:Raycast(eye, at - eye, params) then 1 else 0
			end
		end
		if hits < fewest then
			best, fewest = yaw, hits
		end
	end
	return best
end

-- The hero of the player, where there is one, takes the pose with them and looks into the camera.
function Group:_hero(name: string?)
	local Hero = self.ctx:Get("Hero")
	local mine = Hero and Hero:Of()
	if mine then
		mine:Pose(name, math.huge)
		mine.Mind:Notice(self.eye, if name then 3600 else 0, 1)
	end
end

function Group:Pose(row: any)
	self.pose = row
	self:_hero(row.hero)
	for index, pet in self.pets do
		if pet.there then
			pet.wait = 0.07 * index
		end
	end
	self.ctx.Stage.Sound:Play("squeak", { at = self.Middle, volume = 0.7 })
end

-- Is the player still where the picture is taken?
function Group:Here(): boolean
	return self.root.Parent ~= nil
		and self.root.Parent.Parent ~= nil
		and self.ctx.Player.Character == self.root.Parent
end

function Group:Step(dt: number)
	self.time += dt
	local look = self.time > 0.3
	if look then
		self.time = 0
	end
	for _, pet in self.pets do
		if pet.there then
			if pet.wait then
				pet.wait -= dt
				if pet.wait <= 0 then
					pet.wait = nil
					self:_strike(pet)
				end
			else
				pet.next -= dt
				if pet.next <= 0 then
					self:_strike(pet)
				elseif look then
					pet.body:LookAt(self.eye())
				end
			end
		end
	end
end

function Group:Destroy()
	if self.gone then
		return
	end
	self.gone = true
	self:_hero(nil)
	self.lamp:Destroy()
	local Pets = self.ctx:Get("Pets")
	for _, pet in self.pets do
		if pet.act then
			pet.act:Stop()
		end
		if not pet.body.gone then
			pet.body:LookAt(nil)
			pet.body:Mood("calm")
		end
		if Pets then
			Pets:GiveBack(pet.line)
		end
	end
	if self.root.Parent then
		self.root.Anchored = self.held
	end
end

return Group

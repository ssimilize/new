--[[
	Rider: the player's own figure for a film: the hero he will play, on her head, in the air, on his seat in the grass.

		local rider = Rider.new(ctx, parent)
		rider:Place(cframe)     feet, looks along -Z        rider:Pose(name, more?)     poses of packages/Wear, and degrees over it
		rider:Size(k)           1 = as he is                rider:Look(point?)      rider:Face(name?)
		rider:Hold(name?, critter)                          she is in his arms: a hold of packages/Wear/Holds, nil = no longer
		rider:Cradle() -> CFrame?                           where her feet are in his arms, in the world; put her there every frame
		rider:Head() -> Vector3                             the middle of his head
		rider:Step(dt)          rider:Destroy()

	The character of Roblox waits unseen meanwhile, and a walker the hero system has made of it too.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rider = {}
Rider.__index = Rider

local function clothes(ctx: any): any
	local studio = ctx:Get("HeroStudio")
	if studio then
		return studio:Look()
	end
	local Look = require(ReplicatedStorage.Systems.HeroStudio.Look) :: any
	return Look.dress(Look.first(ctx.Player.UserId % 3 + 1))
end

function Rider.new(ctx: any, parent: Instance): any
	local Hero = require(ctx.Player.PlayerScripts.Core.Hero) :: any
	local self = setmetatable({ ctx = ctx, place = CFrame.identity, hidden = {} }, Rider) :: any
	self.hero = Hero.New({ look = clothes(ctx), own = true, parent = parent })
	self.hero.Laid = true
	self:_hide()
	return self
end

-- The one of Roblox and the one that stands on his feet: out of sight as long as the film runs.
function Rider:_hide()
	local character = self.ctx.Player.Character
	if character and character ~= self.character then
		self.character = character
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") or part:IsA("Decal") then
				self.hidden[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
	end
	local system = self.ctx:Get("Hero")
	if system and not self.system then
		self.system = system
		system:Lend(true)
	end
end

function Rider:Place(cframe: CFrame)
	self.place = cframe
	self.hero:Place(cframe)
end

function Rider:Pose(name: string, more: any?)
	self.hero.More = more
	self.hero:Pose(name)
end

function Rider:Size(k: number)
	self.k = k
	self.hero:Size(k)
end

function Rider:Look(point: Vector3?)
	self.hero:LookAt(point)
end

function Rider:Face(name: string?)
	self.hero:Face(name)
end

function Rider:Hold(name: string?, critter: any?)
	self.hero:Do(name, if name then { critter = critter } else nil)
end

function Rider:Cradle(): CFrame?
	return self.hero:Cradle()
end

function Rider:Head(): Vector3
	return self.hero:At("neck").Position + Vector3.new(0, 0.9 * (self.k or 1), 0)
end

function Rider:Step(dt: number)
	self:_hide()
	self.hero:Step(dt)
end

function Rider:Destroy()
	self.hero:Destroy()
	if self.system then
		self.system:Lend(false) -- it knows whether one sees the character of Roblox or not
		return
	end
	for part, was in self.hidden do
		part.LocalTransparencyModifier = was
	end
end

return Rider

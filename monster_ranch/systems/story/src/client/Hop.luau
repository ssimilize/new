--[[
	Hop: what the Baron's bag lost besides the gold, on the way to the bridge (Config.HOP). The short row of gold goes over a bale: who
	comes at it on a horse is thrown over by herself, and who taps while she rises goes through the ring above it. The long row
	goes through a puddle. Only this player sees them; whoever is slow or small finds a bale one can stand on.

		local hop = Hop.new(ctx, parent)
		hop:Lay("bale" | "ring" | "puddle")      it has just fallen there          hop:All()      somebody comes back later
		hop:Step(dt, seen?)                      seen = Mount:Seen of this player
		hop.Rings                                how often she went through
		hop:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Over = require(ReplicatedStorage.Systems.Story.Over)
local Thing = require(script.Parent.Minute.Thing)

local V = Vector3.new
local GOLD = Color3.fromRGB(255, 205, 60)
local SOLID = "story_bale"
local RECIPES = { bale = "toon/bale", ring = "toon/ring", puddle = "toon/puddle" }

local Hop = {}
Hop.__index = Hop

function Hop.new(ctx: any, parent: Instance): any
	local self =
		setmetatable({ ctx = ctx, parent = parent, things = {}, over = Over.new(), time = 0, Rings = 0 }, Hop)
	self.tap = UserInputService.JumpRequest:Connect(function()
		self.tapped = true
	end)
	return self
end

function Hop:_ground(x: number, z: number): number
	local Land = self.ctx:Get("Land")
	return if Land then Land:Height(x, z) else 9
end

function Hop:Lay(name: string)
	if self.things[name] or self.gone then
		return
	end
	local at = Config.HOP[name]
	local place = CFrame.new(at.x, self:_ground(at.x, at.z) + at.up, at.z)
		* (
			if name == "ring"
				then CFrame.lookAt(Vector3.zero, Over.WAY)
				else CFrame.Angles(0, math.rad(at.turn or 0), 0)
		)
	self.things[name] = {
		thing = Thing.new(self.ctx.World.Kit, RECIPES[name], self.parent, { shadow = name == "bale" }),
		place = place,
		scale = at.scale,
		born = self.time,
	}
	local Mount = self.ctx:Get("Mount")
	if name == "bale" and Mount then
		Mount:Solid(SOLID, RECIPES.bale, place, at.scale)
	end
end

function Hop:All()
	for name in RECIPES do
		self:Lay(name)
	end
end

function Hop:Step(dt: number, seen: any)
	self.time += dt
	self.rest -= dt
	local Stage, C = self.ctx.Stage, Config.HOP
	for name, one in self.things do
		local k = math.min(1, (self.time - one.born) / 0.35)
		local grown = 1 + 2.7 * (k - 1) ^ 3 + 1.7 * (k - 1) ^ 2 -- a little too large, and back
		local place = one.place
		if name == "ring" then
			-- It waits: a slow turn of its stripes, and it breathes.
			place *= CFrame.Angles(0, 0, self.time * 0.7)
			grown *= 1 + 0.03 * math.sin(self.time * 4) + 0.4 * math.max(
				0,
				1 - (self.time - (one.hit or -9)) / 0.4
			)
		end
		one.thing:At(place, one.scale * math.max(0.02, grown))
	end
	if not seen or not self.things.bale then
		return
	end
	local Mount = self.ctx:Get("Mount")
	local character = self.ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local jumps = human ~= nil and human.Jump == true
	if jumps and not self.jumped then
		self.tapped = true
	end
	self.jumped = jumps

	local ring = self.things.ring
	local tapped = self.tapped == true
	self.tapped = false
	if ring and Mount:Size() <= 1 and not Mount:Busy() then
		local up = ring.place.Y
		local what, vy = self.over:Step(dt, seen.at, seen.tall, seen.velocity.X, seen.velocity.Z, tapped, up)
		if vy then
			Mount:Fling(vy)
		end
		if what == "throw" then
			Stage.Sound:Play("bounce", { at = seen.at })
			Stage.Fx:Burst("dust", seen.at, { size = 3 })
		elseif what == "tap" then
			Stage.Sound:Play("whoosh", { at = seen.at, pitch = 1.2 })
		elseif what == "ring" then
			self.Rings += 1
			ring.hit = self.time
			Stage.Fx:Burst("stars", ring.place.Position, { colour = GOLD, size = 3 })
			for i = 1, 3 do
				Stage.Sound:Play("light", { count = 6 + self.Rings + i, at = ring.place.Position })
			end
		end
	end

	-- The puddle: every few studs a wall of water, both sides.
	local pool = self.things.puddle
	if pool then
		local far = (V(seen.at.X, 0, seen.at.Z) - V(C.puddle.x, 0, C.puddle.z)).Magnitude
		self.wet = (self.wet or 0) - dt
		if far < C.puddle.r and seen.speed > 6 and seen.at.Y < pool.place.Y + 2 and self.wet <= 0 then
			self.wet = 0.12
			Stage.Fx:Burst(
				"splash",
				seen.at,
				{ size = 1 + seen.speed / 14, colour = Color3.fromRGB(120, 214, 255) }
			)
			Stage.Sound:Play(
				"splash",
				{ at = seen.at, pitch = 1 + 0.2 * math.sin(self.time * 7), volume = 0.7 }
			)
		end
	end
end

function Hop:Destroy()
	self.gone = true
	self.tap:Disconnect()
	local Mount = self.ctx:Get("Mount")
	if self.things.bale and Mount then
		Mount:Solid(SOLID)
	end
	for _, one in self.things do
		self.ctx.Stage.Fx:Burst("smoke", one.place.Position, { size = 3 })
		one.thing:Destroy()
	end
	table.clear(self.things)
end

return Hop

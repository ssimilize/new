--[[
	Racer: whoever wants to race me (way "race"; what it does and when: shared/Kinds/Rival). Beside the snail it scrapes a line into the
	ground and looks at me; then it runs beside me, always a size ahead of my thoughts. When it has won it laughs, and waits again.

		local racer = Racer.new(shelf, place, frame)        frame = the start, looking down the course
		racer:Step(time, gates, this)     every frame; this = session.now while I run here, else nil
		racer:Destroy()
]]
local Rival = require(game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Rival)
local Thing = require(script.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local ASIDE = 7 -- studs beside the middle of the way: that one is mine
local LAUGHS = 4 -- seconds after a race it has won
local FLOWER = "toon/sunflower"

local Racer = {}
Racer.__index = Racer

function Racer.new(shelf: any, place: any, frame: CFrame)
	return setmetatable({ shelf = shelf, place = place, frame = frame, beat = 0, laughs = -1 }, Racer) :: any
end

function Racer:_line()
	if not self.line then
		local line = Instance.new("Part")
		line.Name, line.Anchored, line.CanCollide, line.CanQuery, line.CanTouch =
			"StartLine", true, false, false, false
		line.Material, line.Color, line.CastShadow =
			Enum.Material.SmoothPlastic, Color3.fromRGB(150, 103, 74), false
		line.Size = V(0.2, 0.12, 0.8)
		line.Parent = workspace
		self.line, self.long = line, 0
	end
end

function Racer:_gone(poof: boolean?)
	if self.thing then
		if poof and self.thing.cframe then
			self.shelf.Stage.Fx:Burst("poof", self.thing.cframe.Position + V(0, 3, 0), { size = 1.2 })
		end
		self.thing:Destroy()
		self.thing, self.row = nil, nil
	end
	for _, name in { "line", "flower" } do
		if self[name] then
			if name == "line" then
				self.line:Destroy()
			else
				self.shelf.Kit:Drop(self.flower)
			end
			self[name] = nil
		end
	end
	self.state = nil
end

-- What it does every now and then.
function Racer:_beat(time: number, every: number, fn: () -> ())
	if time >= self.beat then
		self.beat = time + every
		fn()
	end
end

function Racer:_wait(time: number)
	local shelf, body = self.shelf, self.thing.model
	local at = self.frame * CF(ASIDE, 0, 0)
	local since = 1 - math.clamp(self.beat - time, 0, 1)
	-- its chest goes down, one foot goes back
	self.thing:Place(at * TURN(-0.12 * math.sin(since * math.pi), 0, 0), self.thing:Grow(1))
	body = self.thing.model
	body:Drive(nil)
	body:LookAt(shelf.Mount:Place().Position + V(0, 3, 0))
	self:_line()
	self:_beat(time, 1.7, function()
		local foot = (at * CF(1.5, 0.2, 1)).Position
		shelf.Stage.Fx:Burst("step", foot, { size = 1.4 })
		shelf.Stage.Sound:Play("rustle", { at = foot, pitch = 0.8 })
		body:Squash(0.12)
		self.long = math.min(16, self.long + 4)
		self.line.Size = V(self.long, 0.12, 0.8)
		self.line.CFrame = self.frame * CF(0, 0.05, -5.5)
	end)
end

function Racer:_run(time: number, gates: { any }, this: any)
	local shelf, stage = self.shelf, self.shelf.Stage
	local now = Rival.at(self.place, gates, this.rival.tries, shelf.Now() - this.at)
	local x, z = now.x + math.cos(now.turn) * ASIDE, now.z - math.sin(now.turn) * ASIDE
	local at = V(x, shelf.Ground(x, z), z)
	local new = now.state ~= self.state
	self.state = now.state
	if now.state == "there" then
		now.turn += math.pi -- it looks back at me
	end
	self.turn = now.turn
	self.thing:Place(CF(at) * TURN(0, now.turn, 0), self.thing:Grow(now.size))
	local body = self.thing.model
	body:Drive(now.speed, 0)
	if now.state == "runs" then
		body:LookAt(nil)
		self:_beat(time, 0.22, function()
			stage.Fx:Burst("dust", at, { size = 0.5 + now.size * 0.6 })
		end)
	elseif now.state == "smells" then
		local spot = CF(at) * TURN(0, now.turn, 0) * CF(0, 0, -6)
		if new then
			self.flower = shelf.Kit:Put(FLOWER, spot)
			stage.Sound:Voice(this.rival.line, "surprised", { at = at, body = 1 })
		end
		body:LookAt(spot.Position + V(0, 3, 0))
		self:_beat(time, 1.6, function()
			stage.Fx:Burst("hearts", spot.Position + V(0, 5, 0), { size = 0.8 })
			body:Squash(-0.1)
		end)
	elseif now.state == "there" then
		body:LookAt(shelf.Mount:Place().Position + V(0, 3, 0))
		self:_laugh(time, at)
	end
end

function Racer:_laugh(time: number, at: Vector3)
	self:_beat(time, 1.5, function()
		self.thing.model:Do("cheer", { seconds = 1.2 })
		self.shelf.Stage.Sound:Play("giggle", { at = at, pitch = 1.1 })
	end)
end

function Racer:Step(time: number, gates: { any }, this: any)
	local ways = self.shelf.ctx.Store:Get("session.Tasks.ways")
	local waits = ways and ways.race
	local row = this and this.rival or not this and waits or nil
	if this then
		self.laughs = time + LAUGHS
	end
	if not row then
		self:_gone(self.thing ~= nil and not this) -- it has jumped into my hands, or is not for me
		return
	end
	if not self.thing or self.row.line ~= row.line or self.row.stuff ~= row.stuff then
		self:_gone()
		self.thing = Thing.new(
			self.shelf,
			{ line = row.line, stuff = row.stuff, form = 2, size = 8, own = false, still = true },
			1
		)
		self.row = row
	end
	if this then
		self:_run(time, gates, this)
	elseif self.state == "there" and time < self.laughs and self.thing.cframe then
		self:_laugh(time, self.thing.cframe.Position)
	else
		if self.state then
			-- back at the start, for the next one
			self.shelf.Stage.Fx:Burst("poof", self.thing.cframe.Position + V(0, 3, 0), { size = 1.2 })
			if self.flower then
				self.shelf.Kit:Drop(self.flower)
				self.flower = nil
			end
			self.state = nil
		end
		self:_wait(time)
	end
end

function Racer:Destroy()
	self:_gone()
end

return Racer

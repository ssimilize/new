--[[
	Whale: she is a tunnel since the sea is back. One swims or bounces into her mouth, runs along her tongue past twelve ribs, each lights up
	with a note of its own, her tail goes up like a lid, and she throws one out at the back, into a bay that bounces. Her back is ground as
	well, for whoever comes down on it. Where she is, everybody's screen knows from the clock (shared/Belly).

		local whale = Whale.new(ctx, parent, middle)
		whale:Step(dt, eye) -> CFrame, lid        lid 0..1: how far her tail is up
		whale:Lit() -> 0..12                      so many ribs are alight, for the specs
		whale:Clear()                             she lies on dry sand again, or nobody is near
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Belly = require(ReplicatedStorage.Systems.Story.Belly) :: any
local Bits = require(script.Parent.Bits)

local V = Vector3.new
local DECK, BACK = "story_whale", "story_whale_back"
local SEEN = 330 -- studs from her in which she has ribs at all
local THROW = { up = 92, back = 26 } -- out at the back door
local REST = 5 -- seconds after which the ribs go out again

local Whale = {}
Whale.__index = Whale

function Whale.new(ctx: any, parent: Instance, middle: Vector3): any
	return setmetatable({
		ctx = ctx,
		middle = middle,
		things = Bits.things(ctx.World.Kit, parent),
		lit = {},
		lid = 0,
		away = REST,
		still = 0,
	}, Whale)
end

function Whale:_opens()
	local Mount = self.ctx:Get("Mount")
	if self.open or not (Mount and Mount.Frames) then
		return
	end
	self.open = true
	local function where(up: number, along: number): (number) -> CFrame
		return function(now: number): CFrame
			return Belly.at(now, self.middle) * CFrame.new(0, up, along)
		end
	end
	local room = table.clone(Belly.IN)
	room.ground = function(x: number, z: number): number?
		return Belly.ground(x, z + room.mid)
	end
	Mount:Frames(DECK, where(Belly.DECK, room.mid), room)
	local top = table.clone(Belly.OUT)
	top.ground = Belly.back
	Mount:Frames(BACK, where(0, 0), top)
end

function Whale:Lit(): number
	local n = 0
	for _ in self.lit do
		n += 1
	end
	return n
end

function Whale:_rib(n: number)
	local Stage = self.ctx.Stage
	self.lit[n] = true
	Stage.Sound:Note(n - 1)
	if n == #Belly.RIBS then
		Stage.Sound:Play("fanfare", {})
	end
end

-- She is inside: the ribs she passes, the walls that throw her back, the door.
function Whale:_rides(dt: number, at: CFrame, feet: Vector3)
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	local spot = at:PointToObjectSpace(feet)
	for _, n in if self.was then Belly.passed(self.was, spot.Z) else {} do
		if not self.lit[n] then
			self:_rib(n)
		end
	end
	self.was, self.away = spot.Z, 0
	self.still -= dt
	if self.still > 0 then
		return
	elseif spot.Z < -89 then
		self.still = 1.2
		local out = at:VectorToWorldSpace(V(0, 0, -THROW.back))
		Mount:Fling(THROW.up, out.X, out.Z)
		Stage.Sound:Play("pop", { at = feet, pitch = 0.6 })
		Stage.Sound:Play("splash", { at = feet })
		for side = -1, 1, 2 do
			local rim = (at * CFrame.new(side * 26, Belly.DECK + 4, -98)).Position
			Stage.Fx:Burst("splash", rim, { size = 4, colour = Color3.fromRGB(47, 221, 224) })
		end
		return
	end
	local side = Belly.beside(spot.X, spot.Z)
	if side ~= 0 then -- she is made of jelly
		self.still = 0.35
		local push = at:VectorToWorldSpace(V(-side * 46, 0, 0))
		Mount:Fling(30, push.X, push.Z)
		Stage.Sound:Play("bounce", { at = feet, pitch = 1.2 })
	end
end

function Whale:Step(dt: number, eye: Vector3): (CFrame, number)
	local Mount = self.ctx:Get("Mount")
	local at = Belly.at(self.ctx:Now(), self.middle)
	self:_opens()
	local seen = if Mount then Mount:Seen(self.ctx.Player.UserId) else nil
	local inside = Mount and Mount.Deck and Mount:Deck() == DECK and seen ~= nil
	local z = 200
	if inside then
		z = at:PointToObjectSpace(seen.at).Z
		self:_rides(dt, at, seen.at)
	else
		self.was = nil
		self.away += dt
		if self.away > REST and next(self.lit) then
			table.clear(self.lit)
		end
	end
	-- Her tail is up before one gets there, and stays up until one has seen it from outside.
	local want = if inside and z < 10 or self.away < 1.6 and self:Lit() > 9 then 1 else 0
	self.lid += math.clamp(want - self.lid, -dt * 1.3, dt * 2.2)

	local near = (eye - at.Position).Magnitude < SEEN
	if near then
		self.things:Put("path", "jelly/whale_path"):At(at, 1)
		for n, along in Belly.RIBS do
			local lit = self.lit[n] == true
			self.things:Drop((if lit then "rib" else "lit") .. n)
			self.things
				:Put((if lit then "lit" else "rib") .. n, if lit then "jelly/rib_lit" else "jelly/rib")
				:At(at * CFrame.new(0, 0, along), (Belly.inner(along) - 4) / 50) -- any wider and they stick out of her skin
		end
	elseif self.near then
		self.things:Clear()
	end
	self.near = near
	return at, self.lid
end

function Whale:Clear()
	self.things:Clear()
	table.clear(self.lit)
	self.was, self.near, self.lid, self.away = nil, false, 0, REST
	local Mount = self.ctx:Get("Mount")
	if self.open and Mount then
		Mount:Frames(DECK, nil)
		Mount:Frames(BACK, nil)
	end
	self.open = false
end

return Whale

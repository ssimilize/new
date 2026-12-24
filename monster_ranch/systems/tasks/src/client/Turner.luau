--[[
	Turner: among nine ducks walks one that is no duck (way "herd"). When the herd is at home it turns round, comes back to me and waits: I have
	led it as somebody larger, now it would like somebody of its own size. Each helper sees her own.

		local one = Turner.new(shelf, size, way?)      size of the herd; way = "herd" (the house that breathes uses it, too)
		one:Step(dt, x, z, turn, moving)         every frame: its place in the crowd, until it has turned round
		one:Destroy()
]]
local Thing = require(script.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local EVERY = 1.6 -- seconds between two things it does

local Turner = {}
Turner.__index = Turner

function Turner.new(shelf: any, size: number, way: string?)
	local self = { shelf = shelf, size = size, way = way or "herd", time = 0, beat = 0, step = 0 }
	return setmetatable(self, Turner) :: any
end

function Turner:_gone(poof: boolean?)
	if self.thing then
		if poof and self.x then
			local at = V(self.x, self.shelf.Ground(self.x, self.z) + self.thing.studs * 0.5, self.z)
			self.shelf.Stage.Fx:Burst("poof", at, { size = 0.8 + self.size * 0.5 })
		end
		self.thing:Destroy()
		self.thing, self.row, self.x, self.turned = nil, nil, nil, nil
	end
end

function Turner:_beat(me: Vector3, at: Vector3, sits: boolean)
	if self.time < self.beat then
		return
	end
	self.beat = self.time + EVERY
	local stage, body = self.shelf.Stage, self.thing.model
	local near = (V(me.X, at.Y, me.Z) - at).Magnitude < 40
	if sits then
		body:Do("sit", { seconds = EVERY })
		stage.Fx:Burst("hearts", at + V(0, self.thing.studs, 0), { size = 0.7 })
	elseif near and self.shelf.Size() > self.size then
		body:Do("shy", { seconds = 1.1 }) -- so large!
	elseif near and self.shelf.Size() < self.size then
		body:Do("peek", { seconds = 1.1 })
	else
		body:Do("wave", { seconds = 1.1 })
		stage.Sound:Voice(self.row.line, "happy", { at = at, body = 1 })
	end
end

function Turner:Step(dt: number, x: number, z: number, turn: number, moving: boolean)
	self.time += dt
	local shelf = self.shelf
	local ways = shelf.ctx.Store:Get("session.Tasks.ways")
	local row = ways and ways[self.way]
	if not row then
		self:_gone(true) -- into my hands
		return
	end
	if not self.thing or self.row.line ~= row.line or self.row.stuff ~= row.stuff then
		self:_gone()
		self.thing = Thing.new(
			shelf,
			{ line = row.line, stuff = row.stuff, form = 1, size = 2, own = false, still = true },
			1
		)
		self.x, self.z, self.turn = x, z, turn
	end
	self.row = row
	local me = shelf.Mount:Place().Position
	local wait = row.wait
	if wait then
		x, z = wait.x, wait.z
	end
	local dx, dz = x - self.x, z - self.z
	local far = math.sqrt(dx * dx + dz * dz)
	local goes = far > 0.6
	local want, speed = turn, 0
	if goes then
		speed = math.min(far * 2.2, if wait then 9 + 9 * self.size else 60)
		self.x += dx / far * speed * dt
		self.z += dz / far * speed * dt
		want = math.atan2(-dx, -dz) -- monsters look to -z
	elseif wait then
		want = math.atan2(self.x - me.X, self.z - me.Z)
	else
		want = turn + math.pi
	end
	self.turn += ((want - self.turn + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 7)
	local at = V(self.x, shelf.Ground(self.x, self.z), self.z)
	self.thing:Place(CF(at) * TURN(0, self.turn, 0), self.thing:Grow(self.size))
	local body = self.thing.model
	body:Drive(if goes or moving then speed else nil, 0)
	if not wait then
		self.turned = nil
		return
	end
	body:LookAt(me + V(0, 2, 0))
	if not self.turned then
		self.turned, self.beat = true, self.time + 0.8
		shelf.Stage.Sound:Voice(row.line, "surprised", { at = at, body = 1 })
		body:Squash(-0.2)
	end
	if not goes then
		local close = (V(me.X, at.Y, me.Z) - at).Magnitude < wait.near
		self:_beat(me, at, close and shelf.Size() == self.size)
	end
end

function Turner:Destroy()
	self:_gone()
end

return Turner

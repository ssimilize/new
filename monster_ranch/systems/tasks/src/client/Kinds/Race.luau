--[[
	Four-gate race, as one sees it: a snail with a flag, and while I run it, hoops with ears. The next one hops and has the mark; the one
	after it waits half as clear. A hoop is as wide as the body it wants: whoever comes in another one is shaken at.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Shared = ReplicatedStorage.Systems.Tasks
local Config = require(Shared.Config)
local Course = require(Shared.Kinds.Race)
local Racer = require(script.Parent.Parent.Racer)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local HOLE = 5 -- radius of the recipe's hole

local Race = {}
Race.__index = Race

function Race.new(shelf: any, place: any, state: any)
	local self = setmetatable({ shelf = shelf, place = place, time = 0, hoops = {} }, Race) :: any
	self:Show(state)
	local first = self.now.gates[1]
	local turn = math.atan2(first.x - place.x, first.z - place.z)
	self.frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, turn, 0)
	self.snail =
		shelf.Kit:Put("toon/task_snail", self.frame * CF(-7, 0, 0) * TURN(0, 0.5, 0), { scale = 0.8 })
	shelf.Kit:Expect("toon/task_hoop")
	self.flag = shelf.Kit:Put("toon/task_flag", self.frame * CF(-3.5, 0, 0))
	self.racer = Racer.new(shelf, place, self.frame * TURN(0, math.pi, 0))
	return self
end

function Race:Show(state: any)
	self.now = state.now
end

-- What the server keeps about my race, while I run here.
function Race:_mine(): any
	local this = self.shelf.ctx.Store:Get("session.Tasks.now")
	return if this and this.task == self.place.id then this else nil
end

-- Hoop n comes out of the ground.
function Race:_put(n: number)
	local gate = self.now.gates[n]
	if not gate or self.hoops[n] then
		return
	end
	local shelf = self.shelf
	local at = CF(gate.x, shelf.Ground(gate.x, gate.z), gate.z) * TURN(0, gate.turn + math.pi, 0)
	self.hoops[n] = {
		at = at,
		size = gate.size,
		scale = Course.INNER[gate.size + 1] / HOLE,
		model = shelf.Kit:Put("toon/task_hoop", at, { scale = Course.INNER[gate.size + 1] / HOLE }),
		born = self.time,
	}
end

function Race:_drop(n: number)
	self.shelf.Kit:Drop(self.hoops[n].model)
	self.hoops[n] = nil
end

function Race:_mark(n: number?)
	if self.unmark then
		self.unmark()
		self.unmark = nil
	end
	local gate = n and self.now.gates[n]
	if gate then
		self.unmark = self.shelf.ctx:Get("Hud"):Mark("task_race", {
			icon = "flag",
			x = gate.x,
			z = gate.z,
			up = Course.INNER[gate.size + 1] * 2.4,
			order = 60,
		})
	end
end

local function chime(stage: any, at: Vector3, n: number)
	stage.Sound:Play("pick", { at = at, pitch = 0.9 + 0.12 * n })
	stage.Fx:Burst("stars", at, { size = 1.4 })
	stage.Buzz("light")
end

function Race:Step(dt: number)
	self.time += dt
	local time, stage = self.time, self.shelf.Stage
	local this = self:_mine()
	local gate = this and this.gate
	self.racer:Step(time, self.now.gates, this)
	if gate ~= self.gate then
		local before = self.gate and self.hoops[self.gate]
		if before and gate and gate > self.gate then
			before.done = time
			chime(stage, before.at.Position + V(0, 5 * before.scale, 0), self.gate)
		end
		self.gate = gate
		self:_mark(gate)
		if gate then
			self:_put(gate)
			self:_put(gate + 1)
		end
	end
	local me = self.shelf.Mount:Place().Position
	for n, hoop in self.hoops do
		local age = time - hoop.born
		local rise = Ease.outBack(math.min(1, age / 0.5))
		local at = hoop.at * CF(0, (rise - 1) * 12 * hoop.scale, 0)
		if hoop.done then
			local t = (time - hoop.done) / 0.6
			if t >= 1 then
				self:_drop(n)
				continue
			end
			at = if hoop.lost
				then hoop.at * CF(0, -12 * hoop.scale * Ease.inQuad(t), 0) -- given up: it goes where it came from
				else hoop.at * CF(0, math.sin(t * math.pi) * 3 * hoop.scale, 0) * TURN(
					0,
					Ease.outCubic(t) * math.pi * 2,
					0
				)
		elseif not gate then
			hoop.done, hoop.lost = time, true -- the race is over; what she has won comes with Feast
		elseif n == gate then
			local beat = math.abs(math.sin(time * 4))
			at = at * CF(0, beat * 0.7 * hoop.scale, 0)
			-- in the wrong body: the head is shaken
			local near = (hoop.at.Position - me) * V(1, 0, 1)
			if near.Magnitude < Config.GATE and self.shelf.Size() ~= hoop.size then
				at = at * TURN(0, math.sin(time * 22) * 0.3, 0)
				if not hoop.no then
					hoop.no = true
					stage.Sound:Play("bounce", { at = hoop.at.Position, pitch = 0.7 })
				end
			else
				hoop.no = false
			end
		end
		hoop.model:PivotTo(at)
	end
	self.flag:PivotTo(
		self.frame * CF(-3.5, 0, 0) * TURN(0, 0, math.sin(time * 3) * (if gate then 0.06 else 0.22))
	)
	self.snail:PivotTo(self.frame * CF(-7, math.abs(math.sin(time * 3)) * 0.35, 0) * TURN(0, 0.5, 0))
end

function Race:Prompt(): string?
	return if self.shelf.ctx.Store:Get("session.Tasks.now") then nil else "flag"
end

function Race:Feast(_stars: number)
	local count = #self.now.gates
	local last, hoop = self.now.gates[count], self.hoops[count]
	if hoop then
		hoop.done, hoop.lost = self.time, nil
		chime(self.shelf.Stage, hoop.at.Position + V(0, 5 * hoop.scale, 0), count)
	end
	local at = V(last.x, self.shelf.Ground(last.x, last.z) + 8, last.z)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Race:Destroy()
	self.racer:Destroy()
	self:_mark(nil)
	for n in self.hoops do
		self:_drop(n)
	end
	self.shelf.Kit:Drop(self.snail)
	self.shelf.Kit:Drop(self.flag)
end

return Race

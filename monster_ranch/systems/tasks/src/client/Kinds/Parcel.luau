--[[
	The parcel throw, as one sees it: a seesaw with a parcel on its far end, three mats in a row, and somebody who runs from one to the
	other with open arms. Over his head hangs a thought: the parcel, small or large. Her tap: she hops onto the near end, the parcel
	flies, and he catches it, gets it on the head, or looks after it.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Tasks
local Plan = require(Shared.Kinds.Parcel)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local HIGH = 4 -- the point the plank turns on
local TOP = 1
local LEAN = 0.3 -- radians, so far one end goes down
local MATS = { 0.62, 0.62, 0.62 }
local LINES = { plush = "mochibun", jelly = "jellow" }
local HALF = 0.06 -- radians a second the plank creeps back
local THOUGHT = { 1.6, 4.4 } -- studs: the parcel he thinks of, by his wish

local Parcel = {}
Parcel.__index = Parcel

function Parcel.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, 0, place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		lean = -LEAN,
		mats = {},
		heap = {},
		glad = -9,
		sad = -9,
	}, Parcel) :: any
	self.base = self:_on(0, 0)
	self.hump = shelf.Kit:Put("toon/task_hump", self.base)
	self.plank = shelf.Kit:Put("toon/task_seesaw", self.base * CF(0, HIGH, 0))
	for n, scale in MATS do
		self.mats[n] = shelf.Kit:Put("toon/task_mat", self:_on(0, Plan.far(n)), { scale = scale })
	end
	self.who =
		Thing.new(shelf, { line = LINES[place.land], form = 2, size = 7, own = false, still = true }, 1)
	self:Show(state)
	return self
end

function Parcel:_on(x: number, z: number): CFrame
	local at = self.frame * V(x, 0, z)
	return CF(at.X, self.shelf.Ground(at.X, at.Z), at.Z) * self.frame.Rotation
end

function Parcel:_sweep()
	for _, one in self.heap do
		self.shelf.Kit:Drop(one)
	end
	self.heap = {}
	if self.box then
		self.box:Destroy()
		self.box = nil
	end
	if self.wish then
		self.shelf.Kit:Drop(self.wish)
		self.wish = nil
	end
end

function Parcel:Show(state: any)
	local now = state.now
	if self.seed ~= state.seed then
		self:_sweep()
		self.seed, self.plan, self.wished = state.seed, Plan.make(now.seed), nil
		self.box = Thing.new(self.shelf, "toon/task_parcel", 8, now.key, 0)
		self.thrown, self.landed = nil, nil
	end
	self.now, self.done = now, state.till ~= false
	-- what he has already lies in a heap beside his middle mat
	while #self.heap < now.got do
		local n = #self.heap
		local size = self.plan.wishes[n + 1]
		local at = self:_on(-15 - (n % 2) * 6, Plan.far(2) - 4 + math.floor(n / 2) * 7) * TURN(0, n * 0.7, 0)
		table.insert(self.heap, self.shelf.Kit:Put("toon/task_parcel", at, { scale = 0.35 + 0.25 * size }))
	end
end

function Parcel:_pad(): Vector3
	return self:_on(0, Plan.PAD).Position
end

function Parcel:_there(): boolean
	local me = self.shelf.Mount:Place().Position
	return ((me - self:_pad()) * V(1, 0, 1)).Magnitude < Plan.REACH
end

function Parcel:Prompt(): string?
	return if not self.done and not self.now.throw and self:_there() then "jump" else nil
end

function Parcel:Ask()
	if self:Prompt() then
		self.shelf.Act(self.place.id, "jump")
		local to = self:_pad() - self.shelf.Mount:Place().Position
		self.shelf.Mount:Fling(58, to.X / Plan.HOP, to.Z / Plan.HOP)
	end
end

function Parcel:_think(at: CFrame, band: number?)
	local wish = self.plan.wishes[self.now.n]
	if self.done or self.now.throw and self.landed == self.now.throw.at then
		if self.wish then
			self.shelf.Kit:Drop(self.wish)
			self.wish, self.wished = nil, nil
		end
		return
	end
	if self.wished ~= self.now.n then
		if self.wish then
			self.shelf.Kit:Drop(self.wish)
		end
		self.wished = self.now.n
		self.wish =
			self.shelf.Kit:Put("toon/task_parcel", at, { scale = THOUGHT[wish + 1] / 8, shadow = false })
		self.shelf.Stage.Sound:Play("bubble", { at = at.Position, pitch = if wish == 1 then 0.8 else 1.5 })
	end
	local up = 9.5 + math.sin(self.time * 2.4) * 0.4 + (if band then 0 else 0.6)
	self.wish:PivotTo(CF(at.Position + V(0, up, 0)) * TURN(0, self.time * 1.1, 0))
end

function Parcel:Step(dt: number)
	self.time += dt
	local shelf, now, time = self.shelf, self.now, self.time
	local stage, clock = shelf.Stage, shelf.Now()
	local throw = now.throw
	local size = shelf.ctx:Get("Big"):Size(now.key, 0)
	local studs = self.box:Grow(size)

	-- the plank: the parcel's end lies down, until somebody lands on the other
	local t = if throw then clock - throw.at - Plan.HOP else -1
	local goal = if t >= 0 and (throw.band > 0) then LEAN elseif t >= 0 then LEAN * 0.2 else -LEAN
	-- by its time: every news of the server brings the same throw as another table
	if throw and t >= 0 and self.thrown ~= throw.at then
		self.thrown = throw.at
		stage.Sound:Play(
			if throw.band > 0 then "bounce" else "thud",
			{ at = self:_pad(), pitch = 1.3 - throw.own * 0.25 }
		)
		stage.Fx:Burst("dust", self:_pad(), { size = 0.6 + throw.own * 0.6 })
		if throw.band > 1 then
			stage.Sound:Play("whoosh", { at = self:_pad(), pitch = 0.9 + throw.band * 0.1 })
		end
	end
	if goal > self.lean then
		self.lean = math.min(goal, self.lean + dt * 6)
	else
		self.lean = math.max(goal, self.lean - dt * (HALF + 0.5))
	end
	-- + = the near end is down: turned about x
	local hinge = self.base * CF(0, HIGH, 0) * TURN(-self.lean, 0, 0)
	self.plank:PivotTo(hinge)

	-- he
	local goal, band = Plan.at(self.plan, clock - now.at, now.mate)
	local z = self.z or goal
	z += math.clamp(goal - z, -40 * dt, 40 * dt) -- he is quicker than he ever has to be, unless a friend has called him
	self.z = z
	if math.abs(goal - z) > 1 then
		band = nil
	end
	self.aside = (self.aside or 0) + ((if now.mate then 5.5 else 0) - (self.aside or 0)) * math.min(1, dt * 6)
	local spot = self:_on(self.aside, z)
	local since = if throw then clock - Plan.lands(throw) else -1
	if throw and since >= 0 and self.landed ~= throw.at then
		self.landed = throw.at
		self:_lands(throw, spot)
	end
	local run = if band then 0 else math.abs(math.sin(time * 11)) * 1.1
	local joy = math.max(0, 1 - (time - self.glad) / 1.2)
	local hop = if self.done
		then math.abs(math.sin(time * 5)) * 2
		else joy * math.abs(math.sin(time * 9)) * 2.5
	local dizzy = math.max(0, 1 - (time - self.sad) / 1.3)
	self.who:Place(
		spot
			* CF(0, run + hop, 0)
			* TURN(0, math.sin(time * 14) * 0.25 * dizzy, math.sin(time * 9) * 0.2 * dizzy),
		7
	)
	self:_think(spot, band)

	-- the parcel
	local rest = hinge * CF(0, TOP, -Plan.PAD)
	if not throw or t < 0 then
		self.box:Place(rest, studs)
	elseif throw.band == 0 then
		local u = math.clamp(t / 0.5, 0, 1)
		self.box:Place(
			self.base
				* CF(u * 9, math.sin(u * math.pi) * 3 + (1 - u) * 2, -Plan.PAD)
				* TURN(0, 0, -u * math.pi * 2),
			studs
		)
	else
		local u = math.clamp(t / Plan.FLY, 0, 1)
		local to = self:_on(0, Plan.far(throw.band)).Position
		local at = rest.Position:Lerp(to, u) + V(0, math.sin(u * math.pi) * (14 + 9 * throw.band), 0)
		local after = math.max(0, t - Plan.FLY)
		if throw.hit == "yes" then
			at = if u >= 1 then spot.Position + V(0, 7 + hop, 0) else at
		elseif u >= 1 then
			at += V(math.min(1, after * 2) * 5, math.abs(math.sin(math.min(after * 5, math.pi))) * 2, 0)
		end
		self.box:Place(CF(at) * self.frame.Rotation * TURN(u * math.pi * 4, 0, 0), studs)
	end
end

function Parcel:_lands(throw: any, spot: CFrame)
	local stage = self.shelf.Stage
	local at = if throw.hit == "yes"
		then spot.Position + V(0, 8, 0)
		else self:_on(0, Plan.far(throw.band)).Position
	if throw.hit == "yes" then
		self.glad = self.time
		stage.Sound:Play("pick", { at = at, pitch = 1 + self.now.got * 0.12 })
		stage.Fx:Burst("hearts", at, { size = 1 })
		stage.Buzz("light")
	elseif throw.hit == "size" then
		self.sad = self.time
		stage.Sound:Play("nope", { at = at })
		stage.Fx:Burst("smack", at + V(0, 6, 0), { size = 1 })
	else
		self.sad = self.time
		stage.Sound:Play("thud", { at = at, pitch = 1.2 })
		stage.Fx:Burst("dust", at, { size = 1 + throw.size })
	end
end

function Parcel:Oops(what: string)
	if what == "flop" then
		self.shelf.Stage.Sound:Play("giggle", { at = self:_on(0, Plan.far(1)).Position, pitch = 1.3 })
	end
end

function Parcel:Feast(stars: number)
	local stage = self.shelf.Stage
	local at = self:_on(0, (Plan.at(self.plan, self.shelf.Now() - self.now.at, self.now.mate))).Position
		+ V(0, 8, 0)
	stage.Moment("bullseye", at)
	stage.Sound:Play("cheer", { at = at })
	stage.Buzz("medium")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Parcel:Destroy()
	self:_sweep()
	self.who:Destroy()
	self.shelf.Kit:Drop(self.hump)
	self.shelf.Kit:Drop(self.plank)
	for _, mat in self.mats do
		self.shelf.Kit:Drop(mat)
	end
end

return Parcel

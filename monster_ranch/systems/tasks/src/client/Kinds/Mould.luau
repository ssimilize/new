--[[
	The sliding pudding, as one sees it: a tray on a gumdrop, and on it a pudding straight out of its mould that slides from one side to the
	other and is afraid of the edge. On each handle lies a print. Whoever stands there weighs what the size weighs; level is right.
	It hums while it is level. Is it wrong for too long it goes over the edge with a scream, and hops up again.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Pair)
local Prints = require(script.Parent.Parent.Prints)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local HIGH = 6 -- of the gumdrop
local TOP = 1 -- of the tray, over the point it turns on
local SIDE = 7.5 -- studs from the middle at which the pudding weighs its two lights
local FALL = 1.8 -- seconds: over the edge and back

local Mould = {}
Mould.__index = Mould

function Mould.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		frame = frame,
		time = 0,
		angle = 0,
		speed = 0,
		x = 0,
		slide = 0,
		squash = 0,
		push = 0,
		prints = {},
		fell = -9,
	}, Mould) :: any
	self.ball = shelf.Kit:Put("jelly/task_ball", frame)
	self.tray = shelf.Kit:Put("jelly/task_tray", frame * CF(0, HIGH, 0))
	self.pudding = shelf.Kit:Put("jelly/task_wobbler", frame * CF(0, HIGH + TOP, 0))
	self.flop = state.now.flop
	self:Show(state)
	return self
end

function Mould:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	if self.seed ~= state.seed then
		self.seed, self.steps, self.n, self.flop = state.seed, Plan.make(now.seed, "mould"), now.n, now.flop
	end
	if now.n > self.n then
		self.n = now.n
		self.push = 1
		stage.Sound:Play("squeak", { at = self.pudding:GetPivot().Position, pitch = 1 + now.n * 0.1 })
		stage.Fx:Burst("stars", self.pudding:GetPivot().Position + V(0, 8, 0), { size = 1 })
	end
	if now.flop > self.flop then
		self.flop, self.fell = now.flop, self.time
		stage.Sound:Play("whoosh", { at = self.pudding:GetPivot().Position, pitch = 1.4 })
	end
	self.now, self.done = now, state.till ~= false
	local want = self.steps[self.n]
	self.want = want
	for i = 1, 2 do
		local print = self.prints[i]
		if not print then
			print = Prints.new(self.shelf, want[i])
			self.prints[i] = print
		end
		print:Want(want[i])
		if print:Right(self.done or (if i == 1 then now.a else now.b)) and not self.done then
			stage.Sound:Play("bubble", { at = self.tray:GetPivot().Position, pitch = 0.8 + i * 0.2 })
		end
	end
end

function Mould:Step(dt: number)
	self.time += dt
	local time, now, stage = self.time, self.now, self.shelf.Stage
	-- + = its first handle goes down
	local goal = if self.done then 0 else math.clamp(now.lean * 0.06, -0.2, 0.2)
	self.speed += ((goal - self.angle) * 22 - self.speed * 3.6) * math.min(dt, 0.05)
	self.angle += self.speed * math.min(dt, 0.05)
	local hinge = self.frame * CF(0, HIGH, 0) * TURN(0, 0, self.angle)
	self.tray:PivotTo(hinge)
	for i, spot in Plan.spots("mould") do
		self.prints[i]:Step(dt, hinge * CF(spot.x, TOP + 0.05, 0))
	end

	-- the pudding: load + = it weighs on the second handle
	local load = if self.done then 0 else Plan.load(self.want)
	local rest = (if load > 0 then SIDE elseif load < 0 then -SIDE else 0)
		- math.clamp(self.angle * 14, -3, 3)
	local before = self.slide
	self.slide += ((rest - self.x) * 14 - self.slide * 3.4) * math.min(dt, 0.05)
	self.x += self.slide * math.min(dt, 0.05)
	self.push = math.max(0, self.push - dt * 1.5)
	-- jelly is late: it leans against the way it goes
	self.squash += (math.clamp(-(self.slide - before) / math.max(dt, 0.01) * 0.006, -0.3, 0.3) - self.squash) * math.min(
		1,
		dt * 10
	)
	local wobble = self.squash + math.sin(time * 9) * (0.02 + self.push * 0.1)
	local at = hinge * CF(self.x, TOP, 0)
	local since = time - self.fell
	if since < FALL then
		-- over the rim in front, one bounce on the ground, and with a leap back up
		local t = since / FALL
		local side = if self.angle > 0 then -1 else 1
		local ground = self.frame * CF(self.x + side * 4, 0, 19)
		local u = if t < 0.4 then t / 0.4 elseif t < 0.65 then 1 else 1 - (t - 0.65) / 0.35
		local spot = at.Position:Lerp(ground.Position, u) + V(0, math.sin(math.min(u, 1) * math.pi) * 7, 0)
		at = CF(spot) * self.frame.Rotation * TURN(if t < 0.65 then u * math.pi * 2 else 0, 0, 0)
		if t >= 0.4 and self.landed ~= self.fell then
			self.landed = self.fell
			stage.Sound:Play("splat", { at = spot, pitch = 1.1 })
			stage.Fx:Burst("splat", spot, { size = 1.6 })
		end
	elseif self.done then
		at *= CF(0, math.abs(math.sin(time * 5)) * 1.6, 0) * TURN(0, math.sin(time * 2.5) * 0.4, 0)
	end
	self.pudding:PivotTo(at * TURN(0, 0, wobble))
	if now.at and not self.done and time - (self.hummed or -9) > 0.45 then
		self.hummed = time
		local share = math.clamp((self.shelf.Now() - now.at) / Plan.HOLD.mould, 0, 1)
		stage.Sound:Play("tap", { at = at.Position, pitch = 1 + share * 0.6, volume = 0.6 })
	end
end

function Mould:Oops(what: string)
	if what == "flies" then
		self.shelf.Stage.Sound:Play("giggle", { at = self.frame.Position, pitch = 1.3 })
	end
end

function Mould:Feast(stars: number)
	local at = self.pudding:GetPivot().Position + V(0, 8, 0)
	local stage = self.shelf.Stage
	stage.Moment("bullseye", at)
	stage.Fx:Burst("splash", at, { size = 2 })
	stage.Sound:Play("cheer", { at = at })
	stage.Buzz("medium")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Mould:Destroy()
	for _, print in self.prints do
		print:Destroy()
	end
	for _, name in { "ball", "tray", "pudding" } do
		self.shelf.Kit:Drop(self[name])
	end
end

return Mould

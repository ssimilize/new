--[[
	The turnip, as one sees it: up to its leaves in the ground, asleep, as large as a barn. Two prints beside it say who has to pull where.
	With every heave it comes up a piece, and then it flies, and so does everybody who has pulled.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Pair)
local Cord = require(script.Parent.Parent.Cord)
local Prints = require(script.Parent.Parent.Prints)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local DEEP, LAST = -18.5, -8 -- where it sits at first, and before the last heave
local TOP = 23 -- where the leaves are held
local RUN = 0.6
local FLY, HIGH = 1.1, 26
local NEAR = 60

local Turnip = {}
Turnip.__index = Turnip

function Turnip.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self =
		setmetatable({ shelf = shelf, frame = frame, time = 0, ran = -9, tug = 0, flew = -9 }, Turnip) :: any
	self.soil = shelf.Kit:Put("toon/task_turnip_soil", frame)
	self.cords, self.prints, self.spots = {}, {}, {}
	for n, spot in Plan.spots("turnip") do
		local at = frame * V(spot.x, 0, spot.z)
		self.spots[n] = CF(at.X, shelf.Ground(at.X, at.Z) + 0.05, at.Z)
			* frame.Rotation
			* TURN(0, if n == 1 then -math.pi / 2 else math.pi / 2, 0)
		self.cords[n] = Cord.new(6, Color3.fromRGB(110, 196, 84))
	end
	self:Show(state)
	return self
end

function Turnip:_goal(n: number): number
	return DEEP + (LAST - DEEP) * (n - 1) / (#self.steps - 1)
end

function Turnip:_face(awake: boolean)
	if self.awake ~= awake then
		if self.body then
			self.shelf.Kit:Drop(self.body)
		end
		self.awake = awake
		self.body =
			self.shelf.Kit:Put(if awake then "toon/task_turnip_awake" else "toon/task_turnip", self.frame)
	end
end

function Turnip:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	if self.seed ~= state.seed then
		self.seed, self.steps, self.n = state.seed, Plan.make(now.seed, "turnip"), now.n
		self.goal = self:_goal(now.n)
		self.y, self.from, self.ran, self.done, self.flew = self.goal, self.goal, -9, false, -9
		self:_face(false)
	end
	local done = state.till ~= false
	if done and not self.done then
		self.flew = self.time
		self:_face(true)
	elseif now.n > self.n then
		self.n, self.from, self.goal, self.ran = now.n, self.y, self:_goal(now.n), self.time
		local at = self.frame.Position
		stage.Sound:Play("pop", { at = at, pitch = 0.5 + now.n * 0.1 })
		stage.Fx:Burst("dust", at, { size = 2.4 })
		stage.Buzz("medium")
	end
	self.done, self.now = done, now
	local want = self.steps[self.n]
	for i = 1, 2 do
		local print = self.prints[i]
		if not print then
			print = Prints.new(self.shelf, want[i])
			self.prints[i] = print
		end
		print:Want(want[i])
		if print:Right(done or (if i == 1 then now.a else now.b)) and not done then
			stage.Sound:Play(
				"pick",
				{ at = self.spots[i].Position, pitch = if want[i] == 0 then 1.5 else 0.9 }
			)
		end
	end
end

function Turnip:Step(dt: number)
	self.time += dt
	local time, now = self.time, self.now
	for n, print in self.prints do
		print:Step(dt, self.spots[n])
	end
	self.y = self.from + (self.goal - self.from) * Ease.outBack(math.clamp((time - self.ran) / RUN, 0, 1))
	local both = now.at ~= false and not self.done
	self.tug += ((if both then 1 else 0) - self.tug) * math.min(1, dt * 7)
	local lean = ((if now.a then 1 else 0) - (if now.b then 1 else 0)) * 0.07 * (1 - self.tug)
	self.lean = (self.lean or 0) + (lean - (self.lean or 0)) * math.min(1, dt * 5)
	local breath = math.sin(time * 1.5) * 0.15
	local at = self.frame
		* CF(0, self.y + breath + self.tug * 1.6, 0)
		* TURN(0, 0, self.lean + self.tug * math.sin(time * 34) * 0.03)
	if self.done then
		-- out: up in the air, round once, and it sits there and laughs
		local t = math.clamp((time - self.flew) / FLY, 0, 1)
		local up = 4 * t * (1 - t) * HIGH
		local rock = if t < 1 then 0 else math.exp(-(time - self.flew - FLY) * 1.6) * math.sin(time * 9) * 0.3
		at = self.frame
			* CF(0, self.y + (-1 - self.y) * t + up, 0)
			* CF(0, 12, 0)
			* TURN(t * math.pi * 2, 0, rock + math.sin(time * 5) * 0.04)
			* CF(0, -12, 0)
		if t == 1 and not self.landed then
			self.landed = true
			self.shelf.Stage.Sound:Play("thud", { at = at.Position, pitch = 0.6 })
			self.shelf.Stage.Sound:Play("giggle", { at = at.Position, pitch = 0.7 })
			self.shelf.Stage.Fx:Burst("dust", at.Position, { size = 4 })
		end
	else
		self.landed = false
	end
	self.body:PivotTo(at)
	local want = self.steps[self.n]
	for n, cord in self.cords do
		local held = if n == 1 then now.a else now.b
		local spot = self.spots[n].Position
		local side = if n == 1 then -1 else 1
		local grip = at * V(side * 4.5, TOP + 2, 0)
		if self.done then
			-- they have let go
			cord:Hang(grip, grip + self.frame:VectorToWorldSpace(V(side * 2, -5, 0)), 1, 0.7)
		else
			local mouth = spot + V(0, if held then ({ 1, 3.4, 7, 14 })[want[n] + 1] else 0.5, 0)
			cord:Hang(grip, mouth, if held then 0.8 * (1 - self.tug) else 2.4, 0.7)
		end
	end
	if both and time - (self.creaked or -9) > 0.5 then
		self.creaked = time
		self.shelf.Stage.Sound:Play("creak", { at = at.Position, pitch = 0.7, volume = 0.7 })
		self.shelf.Stage.Fx:Burst("dust", self.frame.Position, { size = 1.2 })
	end
	if not both and not self.done and time - (self.snored or -4) > 5 then
		self.snored = time
		self.shelf.Stage.Fx:Burst("zzz", self.frame.Position + V(0, 9, 0), { size = 1.4 })
	end
end

function Turnip:Feast(stars: number)
	local at, stage, mount = self.frame.Position + V(0, 10, 0), self.shelf.Stage, self.shelf.Mount
	stage.Moment("bullseye", at)
	stage.Fx:Burst("petals", at, { size = 3 })
	stage.Sound:Play("rocket", { at = at, pitch = 0.8 })
	stage.Buzz("heavy")
	if (mount:Place().Position - self.frame.Position).Magnitude < NEAR then
		mount:Fling(44) -- whoever pulls that hard comes along
	end
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Turnip:Destroy()
	for _, print in self.prints do
		print:Destroy()
	end
	for _, cord in self.cords do
		cord:Destroy()
	end
	self.shelf.Kit:Drop(self.body)
	self.shelf.Kit:Drop(self.soil)
end

return Turnip

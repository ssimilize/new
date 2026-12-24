--[[
	The stuck zip, as one sees it: a cushion as large as a barn, a thread bitten fast in its teeth, a ribbon tied to its slider. Two prints
	say who is wanted where. When both stand right the thread comes out, the slider jumps on, and out of the gap comes light.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Pair)
local Cord = require(script.Parent.Parent.Cord)
local Prints = require(script.Parent.Parent.Prints)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FROM, TO = -17, 17 -- where the slider begins and ends
local HINGE = 21 -- the end of the cushion at which the two lips stay together
local OPEN = 0.17 -- radians each lip has turned away in the end
local TOP = 6.6 -- of the teeth
local RUN = 0.8 -- seconds the slider needs for one stretch

local Zip = {}
Zip.__index = Zip

function Zip.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable(
		{ shelf = shelf, frame = frame, time = 0, x = FROM, from = FROM, ran = -9, tug = 0 },
		Zip
	) :: any
	local kit = shelf.Kit
	self.front, self.back = kit:Put("plush/task_ziplip", frame), kit:Put("plush/task_ziplip", frame)
	self.light = kit:Put("plush/task_ziplight", frame * CF(0, 1.4, 0))
	self.slider = kit:Put("plush/task_slider", frame)
	self.knot = kit:Put("plush/task_knot", frame)
	self.thread = Cord.new(5, Color3.fromRGB(232, 71, 106))
	self.ribbon = Cord.new(7, Color3.fromRGB(255, 157, 184))
	self.prints, self.spots = {}, {}
	for n, spot in Plan.spots("zip") do
		local at = frame * V(spot.x, 0, spot.z)
		self.spots[n] = CF(at.X, shelf.Ground(at.X, at.Z) + 0.05, at.Z)
			* frame.Rotation
			* TURN(0, if n == 1 then math.pi else -math.pi / 2, 0)
	end
	self:Show(state)
	return self
end

function Zip:_goal(n: number): number
	return FROM + (TO - FROM) * n / #self.steps
end

function Zip:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	if self.seed ~= state.seed then
		self.seed, self.steps, self.n = state.seed, Plan.make(now.seed, "zip"), now.n
		self.from, self.goal, self.ran = self:_goal(now.n - 1), self:_goal(now.n - 1), -9
		self.done = false
	end
	local n = if state.till ~= false then #self.steps + 1 else now.n
	if n > self.n then
		self.n, self.from, self.goal, self.ran = n, self.x, self:_goal(n - 1), self.time
		stage.Sound:Play("ratchet", { at = self.slider:GetPivot().Position, pitch = 1 + n * 0.12 })
		stage.Fx:Burst("stars", self.knot:GetPivot().Position, { size = 1.2 })
		stage.Buzz("medium")
	end
	self.done, self.now = state.till ~= false, now
	local want = self.steps[math.min(self.n, #self.steps)]
	for i = 1, 2 do
		local print = self.prints[i]
		if not print then
			print = Prints.new(self.shelf, want[i])
			self.prints[i] = print
		end
		print:Want(want[i])
		if print:Right(self.done or (if i == 1 then now.a else now.b)) and not self.done then
			stage.Sound:Play(
				"pick",
				{ at = self.spots[i].Position, pitch = if want[i] == 0 then 1.5 else 0.8 }
			)
		end
	end
end

-- Where the rope is held: as high as a body of this size carries its mouth.
local function mouth(at: CFrame, right: boolean, size: number): Vector3
	return at.Position + V(0, if right then ({ 1, 3.4, 7, 14 })[size + 1] else 0.5, 0)
end

function Zip:Step(dt: number)
	self.time += dt
	local time, now = self.time, self.now
	for n, print in self.prints do
		print:Step(dt, self.spots[n])
	end
	local t = math.clamp((time - self.ran) / RUN, 0, 1)
	self.x = self.from + (self.goal - self.from) * Ease.outBack(t)
	local open = OPEN * math.clamp((self.x - FROM) / (TO - FROM), 0, 1.05)
	-- both pull: it strains until it gives way
	local both = now.at ~= false and not self.done
	self.tug += ((if both then 1 else 0) - self.tug) * math.min(1, dt * 7)
	local shake = self.tug * math.sin(time * 38) * 0.16
	local breath = 1 + math.sin(time * 1.4) * 0.004
	local hinge = self.frame * CF(HINGE, 0, 0)
	self.front:PivotTo(hinge * TURN(0, open * breath, 0) * CF(-HINGE, 0, shake * 0.3))
	self.back:PivotTo(hinge * TURN(0, math.pi - open * breath, 0) * CF(HINGE, 0, shake * 0.3))
	self.light:PivotTo(self.frame * CF(-2, if open > 0.01 then 1.2 + math.sin(time * 2) * 0.2 else -3, 0))
	local slider = self.frame * CF(self.x + shake + self.tug * 0.6, TOP + 0.9, 0) * TURN(0, 0, shake * 0.3)
	self.slider:PivotTo(slider)
	local want = self.steps[math.min(self.n, #self.steps)]
	local grip = mouth(self.spots[2], now.b, want[2])
	self.ribbon:Hang(slider * V(5.4, 1.8, 0), grip, if now.b then 0.6 * (1 - self.tug) else 2.5, 0.6)
	-- the thread: it sits before the slider, and with the last stretch it is out
	local knot = self.frame * CF(self.x + 4.6, TOP + 1.2, 1.2)
	if self.done then
		local out = Ease.outBack(math.min(1, (time - self.ran) / 0.5))
		knot = CF(knot.Position:Lerp(self.spots[1].Position + V(0, 1.4, 0), out)) * self.frame.Rotation
	end
	self.knot:PivotTo(knot * TURN(0, 0, shake * 2 + math.sin(time * 2.3) * 0.08))
	self.thread:Hang(
		knot.Position,
		if self.done then self.spots[1].Position + V(1, 0.4, 0) else mouth(self.spots[1], now.a, want[1]),
		if now.a then 0.4 else 1.8,
		0.35
	)
	if both and time - (self.creaked or -9) > 0.6 then
		self.creaked = time
		self.shelf.Stage.Sound:Play("creak", { at = slider.Position, pitch = 1.4, volume = 0.6 })
		self.shelf.Stage.Fx:Burst("dust", slider.Position, { size = 0.6 })
	end
end

function Zip:Feast(stars: number)
	local at = self.frame * V(-8, 8, 0)
	local stage = self.shelf.Stage
	stage.Moment("bullseye", at)
	stage.Fx:Burst("feathers", at, { size = 3 }) -- all the lint of last summer
	stage.Fx:Burst("fireflies", at + V(0, 3, 0), { size = 2 })
	stage.Sound:Play("cheer", { at = at })
	stage.Buzz("medium")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Zip:Destroy()
	for _, print in self.prints do
		print:Destroy()
	end
	for _, name in { "front", "back", "light", "slider", "knot" } do
		self.shelf.Kit:Drop(self[name])
	end
	self.thread:Destroy()
	self.ribbon:Destroy()
end

return Zip

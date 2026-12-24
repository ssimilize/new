--[[
	The snorer, as one sees it: somebody like a house on its belly across the path, and out of its nose a bubble that swallows whoever
	stands there small. It squeaks higher the wider it gets, and when it can get no wider it trembles and turns gold: now. With every bang
	the sleeper opens one eye a little further, until it is up and hops off.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Big = require(ReplicatedStorage.Content.Big)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Bubble)
local Thing = require(script.Parent.Parent.Thing)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local WIDE = { 13, 18 } -- studs of a small and a large bubble
local BLUE, GOLD, RED =
	Color3.fromRGB(150, 226, 255), Color3.fromRGB(255, 214, 82), Color3.fromRGB(255, 150, 190)

local Bubble = {}
Bubble.__index = Bubble

function Bubble.new(shelf: any, place: any, state: any)
	local base = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local spot = base * V(0, 0, Plan.NOSE)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		base = base,
		spot = V(spot.X, shelf.Ground(spot.X, spot.Z), spot.Z),
		tries = 0,
		hops = 0,
	}, Bubble) :: any
	local ball = Instance.new("Part")
	ball.Name, ball.Shape, ball.Material = "TaskSnore", Enum.PartType.Ball, Enum.Material.Glass
	ball.Color, ball.Transparency = BLUE, 0.55
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch = true, false, false, false
	ball.CastShadow, ball.Parent = false, Workspace
	self.ball = ball
	self:Show(state)
	return self
end

function Bubble:_clear()
	if self.thing then
		self.thing:Destroy()
		self.thing = nil
	end
	if self.wall then
		self.wall:Destroy()
		self.wall = nil
	end
end

function Bubble:Show(state: any)
	local now, shelf = state.now, self.shelf
	local stage = shelf.Stage
	if self.seed ~= now.seed then
		self:_clear()
		self.seed, self.plan, self.ended = now.seed, Plan.make(now.seed), now.ends and now.ends.at
		self.thing = Thing.new(
			shelf,
			{ line = self.plan.line, form = 3, size = Big.SIZES[3].studs, own = false, still = true },
			1
		)
		self.sleeps, self.gone = nil, nil
		self.wall = Walls.new(self.base * TURN(0, math.pi, 0), { { -8, 8, 0, 14, -9, 9 } })
	end
	local ends = now.ends
	if ends and ends.at ~= self.ended then
		self.ended = ends.at
		local body = self.thing.model
		if ends.what == "bang" then
			local at = self.ball.Position
			stage.Sound:Play("pop", { at = at, pitch = if ends.loud == 2 then 0.55 else 0.85, volume = 1 })
			stage.Sound:Play("splat", { at = at, pitch = 1.2 })
			stage.Fx:Burst("splash", at, { size = 1.5 + ends.loud })
			stage.Fx:Burst("impact", at, { size = 1 + ends.loud })
			stage.Buzz("medium")
			body:Squash(0.18 * ends.loud)
			stage.Sound:Voice(self.plan.line, "surprised", { at = at, body = 2 })
		elseif ends.what == "pff" then
			stage.Sound:Play("bounce", { at = self.ball.Position, pitch = 1.5, volume = 0.6 })
			body:Squash(-0.06)
		elseif ends.what == "sneeze" then
			stage.Sound:Play("whoosh", { at = self.spot, pitch = 0.7 })
			stage.Fx:Burst("splash", self.spot + V(0, 4, 0), { size = 2.4 })
			body:Squash(0.3)
		end
	end
	self.now, self.done = now, state.till ~= false
end

function Bubble:_breathe()
	local now, stage = self.now, self.shelf.Stage
	local age = self.shelf.Now() - now.since
	local wide, phase = 0, "rest"
	if age > 0 and not self.done then
		wide, phase = Plan.at(self.plan, now.n, now.loud, age)
	end
	if phase == "over" then
		-- nobody has said yet what came of it: a last tremble
		wide = 1
	end
	local nose = self.thing.model:Anchor("mouth").WorldPosition
	if phase ~= self.phase then
		self.phase = phase
		if phase == "up" then
			stage.Sound:Voice(self.plan.line, "snore", { at = nose, body = 2 })
			self.thing.model:Squash(-0.08)
		elseif phase == "full" then
			stage.Sound:Play("creak", { at = self.spot, pitch = 2 })
		end
	end
	local top = Plan.breath(self.plan, now.n).top
	local studs = math.max(0.3, WIDE[top] * wide)
	-- it squeaks higher the wider it gets, a step at a time
	local step = math.floor(wide * 6)
	if step > (self.step or 0) and phase == "up" then
		stage.Sound:Play("bubble", { at = self.spot, pitch = 0.7 + step * 0.13 - top * 0.1, volume = 0.6 })
	end
	self.step = step
	local shake = if phase == "full" or phase == "over" then math.sin(self.time * 55) * 0.35 else 0
	self.ball.Size = V(studs + shake, studs - shake, studs + shake)
	self.ball.Position = nose:Lerp(self.spot + V(0, studs * 0.42, 0), math.min(1, wide * 2.2))
	self.ball.Color = if phase == "full" or phase == "over" then GOLD elseif top == 2 then RED else BLUE
	self.ball.Transparency = if wide < 0.02 then 1 elseif phase == "full" then 0.35 else 0.55
	return phase, top
end

-- A finger for whoever has not found it out: small it waits, and it taps when the bubble is gold.
function Bubble:_hand(phase: string, top: number)
	local size, want = self.shelf.Size(), nil :: number?
	local me = self.shelf.Mount:Place().Position
	local near = ((me - self.spot) * V(1, 0, 1)).Magnitude < Plan.REACH
	if near and not self.done and self.now.loud < 2 then
		if phase == "full" and size == 0 then
			want = if top == 2 and self.shelf.ctx:Get("Big"):Pool() >= 3 then 2 else 1
		elseif phase == "rest" and size > 0 then
			want = 0
		elseif phase == "up" then
			want = self.wants
		end
	end
	if want ~= self.wants then
		self.wants = want
		if self.points then
			self.points()
			self.points = nil
		end
		local Hud = want and self.shelf.ctx:Get("Hud")
		if Hud then
			self.points = Hud:Finger("tap", want, 0)
		end
	end
end

function Bubble:Step(dt: number)
	self.time += dt
	local thing, away = self.thing, 0
	if self.done then
		self.gone = self.gone or self.time
		away = math.min(26, math.max(0, self.time - self.gone - 1.2) * 12)
	end
	-- its front is -z, the place looks to +z; awake it hops aside, off the path
	local at = self.base * CF(-away, 0, 0) * TURN(0, math.pi, 0)
	local y = self.shelf.Ground(at.X, at.Z)
	local hop = if away > 0 and away < 26 then math.abs(math.sin(self.time * 7)) * 4 else 0
	thing:Place(CF(at.X, y + hop, at.Z) * at.Rotation, thing:Grow(2))
	if self.sleeps == nil or self.sleeps == self.done then
		self.sleeps = not self.done
		thing.model:Do(if self.sleeps then "sleep" else "wake")
		thing.model:Mood(if self.sleeps then "sleepy" else "happy")
		if self.done and self.wall then
			self.wall:Destroy()
			self.wall = nil
		end
	end
	local phase, top = self:_breathe()
	self:_hand(phase, top)
end

function Bubble:Oops(what: string)
	local shelf = self.shelf
	local stage, me = shelf.Stage, shelf.Mount:Place().Position
	if what == "sneeze" then
		local way = (me - self.base.Position) * V(1, 0, 1)
		way = if way.Magnitude > 1 then way.Unit else self.base.LookVector * -1
		shelf.Mount:Fling(34, way.X * 32, way.Z * 32)
		stage.Sound:Play("giggle", { at = me })
		stage.Buzz("medium")
	elseif what == "pff" then
		stage.Fx:Burst("bubbles", me + V(0, 3, 0), { size = 1 })
		stage.Buzz("light")
	end
end

function Bubble:Feast(stars: number)
	local at = self.base.Position + V(0, 16, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Sound:Voice(self.plan.line, "happy", { at = at, body = 2 })
	self.shelf.Stage.Buzz("medium")
end

function Bubble:Destroy()
	self:_clear()
	if self.points then
		self.points()
	end
	self.ball:Destroy()
end

return Bubble

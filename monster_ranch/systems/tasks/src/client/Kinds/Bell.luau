--[[
	The bell that hangs too high, as one sees it: a sleepy bell between two reels, people who have overslept around it, and in front a
	pillow with a snout. Whoever grows on the mat blows; the bell swings as the wind sends it. Every sound of it wakes one of them.
	Whoever overdoes it sends it right over the beam.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Bell)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local BEAM = 40 -- studs high
local LOOP = 1.1 -- seconds it takes over the beam
local BEDS = { V(-11, 0, -9), V(10, 0, -12), V(-15, 0, 8), V(15, 0, 6) }

local Bell = {}
Bell.__index = Bell

function Bell.new(shelf: any, place: any, state: any)
	local base = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		base = base,
		air = 1,
		looped = -9,
		nudge = 0,
		people = {},
		woke = 0,
		tries = 0,
	}, Bell) :: any
	self.gate = shelf.Kit:Put("toon/task_gate", base)
	self.beam = base * CF(0, BEAM, 0)
	self.bell = shelf.Kit:Put("toon/task_bell", self.beam)
	self.matAt = self:_ground(V(0, 0, Plan.PILLOW))
	self.mat = shelf.Kit:Put("toon/task_mat", self.matAt)
	self.blowerAt = self:_ground(V(0, 0, Plan.PILLOW - 12)) * TURN(0, math.pi, 0)
	self.blower = shelf.Kit:Put("toon/task_blower", self.blowerAt)
	self:Show(state)
	return self
end

function Bell:_ground(at: Vector3): CFrame
	local spot = self.base * at
	return CF(spot.X, self.shelf.Ground(spot.X, spot.Z), spot.Z) * self.base.Rotation
end

function Bell:_clear()
	for _, one in self.people do
		one.thing:Destroy()
	end
	self.people = {}
end

function Bell:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	if self.seed ~= now.seed then
		self:_clear()
		self.seed, self.plan, self.rang, self.over = now.seed, Plan.make(now.seed), now.rang, now.over
		self.woke = now.woke
		for n, line in self.plan.sleepers do
			self.people[n] = {
				at = self:_ground(BEDS[n]) * TURN(0, n * 1.7, 0),
				thing = Thing.new(
					self.shelf,
					{ line = line, form = 1, size = 5, own = false, still = true },
					1
				),
				since = -9,
			}
		end
	end
	if self.rang ~= now.rang then
		self.rang = now.rang
		if now.woke > self.woke then
			local at = self:_mouth()
			-- it climbs with every one who is awake
			stage.Sound:Play(
				"bell",
				{ at = at, pitch = 0.8 + now.woke * 0.12 + (3.4 - self.plan.beat) * 0.12 }
			)
			stage.Fx:Burst("ring", at, { size = 3 })
			stage.Buzz("light")
		end
		local one = self.people[math.max(now.woke, self.woke)]
		if one then
			one.since = self.time
			local spot = one.at.Position + V(0, 5, 0)
			if now.woke > self.woke then
				stage.Sound:Voice(
					self.plan.sleepers[math.max(1, now.woke)],
					"surprised",
					{ at = spot, body = 0 }
				)
				stage.Fx:Burst("stars", spot, { size = 0.7 })
			else
				stage.Fx:Burst("zzz", spot, { size = 0.7 })
			end
		end
		self.woke = now.woke
	end
	if self.over ~= now.over then
		self.over, self.looped = now.over, self.time
	end
	self.now, self.done = now, state.till ~= false
end

-- Where the bell hangs just now.
function Bell:_mouth(): Vector3
	return (self.swung or self.beam) * V(0, -20, 0)
end

function Bell:_swing(dt: number)
	local angle = Plan.at(self.now.swing, self.shelf.Now())
	-- the news of a puff is a moment old: it catches up instead of jumping
	self.angle = if self.angle then self.angle + (angle - self.angle) * math.min(1, dt * 14) else angle
	local t = (self.time - self.looped) / LOOP
	local loop = if t < 1 then Ease.inOutQuad(t) * math.pi * 2 else 0
	self.swung = self.beam * TURN(self.angle + loop, 0, 0)
	self.bell:PivotTo(self.swung)
end

-- What my own pillow says: the same rule as on the server, only sooner.
function Bell:_blow(dt: number)
	local shelf, me = self.shelf, self.shelf.Mount:Place().Position
	local on = ((me - self.matAt.Position) * V(1, 0, 1)).Magnitude < Plan.WIDE
	local size = if on then shelf.Size() else 0
	local stage = shelf.Stage
	self.on = on
	if size > 0 and self.air > 0.25 and not self.done then
		local at = self.blowerAt * V(0, 6, 7)
		stage.Sound:Play("whoosh", { at = at, pitch = 1.3 - size * 0.2, volume = 0.5 + self.air * 0.5 })
		stage.Fx:Burst("feathers", at, { size = 0.6 + size * 0.5 })
		stage.Fx:Burst("wave", at, { size = 0.6 + size * 0.4 })
		stage.Buzz("light")
		self.tries += 1
	end
	self.air = Plan.fill(self.air, size, dt)
	-- fat when it is full: in steps, for every step is another scale of the same thing
	local fat = 0.55 + math.ceil(self.air * 5) / 5 * 0.45
	if fat ~= self.fat then
		self.fat = fat
		shelf.Kit:Drop(self.blower)
		self.blower = shelf.Kit:Put("toon/task_blower", self.blowerAt, { scale = fat })
		if self.air >= 1 and on then
			stage.Sound:Play("pop", { at = self.blowerAt.Position, pitch = 1.8, volume = 0.4 })
		end
	end
end

-- A finger for whoever has not found it out: it taps when the bell begins to go away, and lets go when it has blown.
function Bell:_hand()
	local want: number? = nil
	if self.on and not self.done and self.now.woke == 0 and self.tries < 5 then
		local angle, speed = Plan.at(self.now.swing, self.shelf.Now())
		if self.shelf.Size() > 0 then
			want = 0
		elseif self.air >= 1 and speed > 0 and math.abs(angle) < speed then
			want = 1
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

function Bell:_folk()
	local time = self.time
	for n, one in self.people do
		local awake = self.done or n <= self.now.woke
		local hop = if awake then math.abs(math.sin(time * (if self.done then 8 else 4) + n)) else 0
		one.thing:Place(one.at * CF(0, hop * (if self.done then 2.4 else 0.7), 0), 5)
		if awake ~= one.awake then
			one.awake = awake
			one.thing.model:Do(if awake then "wake" else "sleep")
			one.thing.model:Mood(if awake then "happy" else "sleepy")
		end
		if not awake and time > (one.snore or n * 0.8) then
			one.snore = time + 3.4
			self.shelf.Stage.Fx:Burst("zzz", one.at.Position + V(0, 5, 0), { size = 0.5 })
		end
	end
end

function Bell:Step(dt: number)
	self.time += dt
	self:_swing(dt)
	self:_blow(dt)
	self:_hand()
	self:_folk()
end

function Bell:Oops(what: string)
	if what ~= "over" then
		return
	end
	local stage, at = self.shelf.Stage, self.beam.Position
	stage.Sound:Play("creak", { at = at, pitch = 0.7 })
	stage.Sound:Play("giggle", { at = self.matAt.Position })
	stage.Fx:Burst("dizzy", at, { size = 2 })
	stage.Buzz("medium")
end

function Bell:Feast(stars: number)
	local at = self.beam.Position
	self.shelf.Stage.Moment("bullseye", at - V(0, 20, 0))
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Sound:Play("cheer", { at = self.base.Position })
	self.shelf.Stage.Buzz("medium")
end

function Bell:Destroy()
	self:_clear()
	if self.points then
		self.points()
	end
	for _, one in { self.gate, self.bell, self.mat, self.blower } do
		self.shelf.Kit:Drop(one)
	end
end

return Bell

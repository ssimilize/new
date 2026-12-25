--[[
	Snore organ, as one sees it: four monsters asleep in a half circle, heads to the middle, and before each a low stump with a bubble painted
	on it. One after the other they snore: it swells, its mouth goes round, a bubble grows out of its nose as large as its note, and pops.
	Right: it hums in tune, its bubble is gold and a gold ring lies on its stump. Wrong: it squeaks and the bubble shivers. All right: the
	whole tune once, the four bubbles rise and pop one after the other, the sleepers roll over, smile and sleep on.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Organ)
local Ghost = require(script.Parent.Parent.Ghost)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local TILT = math.rad(18) -- the slant of a stump
local TOP = V(0, 1.6 * math.cos(TILT), 1.6 * math.sin(TILT)) -- the middle of its slanted top
local VIEWED = 16 -- studs ahead of the middle: the stumps look to somebody standing there
local GRAB = 7 -- studs: a kitten is no harder to take than this
local HINT = 70 -- studs from which the white hand shows how
local HEARD = 100 -- studs from which the hum of a right one is heard
local NOTES = { 9, 6, 2 } -- the step of the ladder of notes by size: small sings high
local PALE, SUNNY = Color3.fromRGB(190, 236, 255), Color3.fromRGB(255, 208, 52)
local TUNE = Plan.BEATS * Plan.BEAT -- seconds
local POP = 0.3 -- seconds between two bubbles of the last chord
local ROLLS = TUNE + 0.2 + Plan.MANY * POP + 0.2 -- when they turn over
local ROLL = 1.3

local Organ = {}
Organ.__index = Organ

local function ball(name: string, colour: Color3, see: number): any
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Material = name, Enum.PartType.Ball, Enum.Material.SmoothPlastic
	part.Color, part.Transparency, part.CastShadow = colour, see, false
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Size = Vector3.one * 0.05
	part.Parent = workspace
	return part
end

function Organ.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self =
		setmetatable({ shelf = shelf, place = place, frame = frame, time = 0, sleepers = {} }, Organ) :: any
	self:Show(state)
	return self
end

function Organ:_ground(right: number, ahead: number): Vector3
	local at = self.frame * V(right, 0, ahead)
	return V(at.X, self.shelf.Ground(at.X, at.Z), at.Z)
end

function Organ:_clear()
	for _, one in self.sleepers do
		one.thing:Destroy()
		one.bubble:Destroy()
		one.mouth:Destroy()
		for _, name in { "stump", "print", "gold" } do
			self.shelf.Kit:Drop(one[name])
		end
	end
	self.sleepers = {}
	if self.ghost then
		self.ghost:Hide()
	end
end

function Organ:_build(state: any)
	local shelf, plan = self.shelf, Plan.make(state.now.seed, self.place.land)
	self.plan, self.done, self.blown, self.beat, self.tried = plan, nil, nil, nil, false
	local middle, viewed = self:_ground(0, 0), self:_ground(0, VIEWED)
	for n = 1, Plan.MANY do
		local spot = self:_ground(Plan.spot(n))
		local stumped = self:_ground(Plan.stump(n))
		local stump = CF(stumped) * TURN(0, math.atan2(viewed.X - stumped.X, viewed.Z - stumped.Z), 0)
		local top = stump * CF(TOP) * TURN(TILT, 0, 0)
		local wanted = Plan.BUBBLE[plan.wanted[n] + 1]
		self.sleepers[n] = {
			key = state.now.keys[n],
			at = CFrame.lookAt(spot, V(middle.X, spot.Y, middle.Z)),
			thing = Thing.new(shelf, {
				line = plan.lines[n],
				form = plan.forms[n],
				stuff = Lands.ById[self.place.land].stuff,
				size = Big.SIZES[plan.start[n] + 1].studs,
				own = false,
				still = true,
				quiet = true,
			}, 1, state.now.keys[n], plan.start[n]),
			stump = shelf.Kit:Put("toon/task_organ_stump", stump),
			print = shelf.Kit:Put("toon/task_organ_bubble", top, { scale = wanted / 10 }),
			gold = shelf.Kit:Put("toon/task_organ_gold", top * CF(0, -30, 0), { scale = wanted / 10 }),
			top = top,
			bubble = ball("OrganBubble", PALE, 1),
			mouth = ball("OrganMouth", Color3.fromRGB(96, 32, 48), 1),
			size = plan.start[n],
			right = false,
		}
	end
end

function Organ:Show(state: any)
	if self.seed ~= state.seed then
		self:_clear()
		self.seed = state.seed
		self:_build(state)
		if state.till then
			self.done = self.time - 60 -- it was over before I came: they only sleep
		end
	elseif state.till and not self.done then
		self.done = self.time
		self.blown, self.sung, self.popped, self.rolled = nil, 0, 0, false
	end
end

function Organ:_nose(one: any): Vector3
	return one.thing.model:Anchor("mouth").WorldPosition
end

-- How far she is from the middle of the four.
function Organ:_far(): number
	local at = self.shelf.Mount:Place().Position
	return math.sqrt((at.X - self.place.x) ^ 2 + (at.Z - self.place.z) ^ 2)
end

function Organ:_voice(n: number, volume: number)
	local one, stage = self.sleepers[n], self.shelf.Stage
	local right = one.size == self.plan.wanted[n]
	stage.Sound:Voice(
		self.plan.lines[n],
		if right then "snore" else "squeak",
		{ at = self:_nose(one), body = one.size, volume = volume }
	)
	if right and self:_far() < HEARD then
		stage.Sound:Note(NOTES[one.size + 1], { volume = volume * 0.45 })
	end
	one.thing.model:Squash(-0.1)
end

function Organ:_pop(one: any, size: number)
	if one.bubble.Transparency < 1 then
		self.shelf.Stage.Fx:Burst("sparkle", one.bubble.Position, { size = 0.3 + size * 0.4 })
		one.bubble.Transparency = 1
	end
end

-- The bubble of one sleeper: `across` studs, so far up from its nose.
function Organ:_blow(one: any, across: number, up: number, gold: boolean, shiver: number)
	local bubble = one.bubble
	bubble.Size = Vector3.one * math.max(0.1, across)
	bubble.Position = self:_nose(one)
		+ one.at.LookVector * (across * 0.55)
		+ V(0, across * 0.2 + up, 0)
		+ one.at.RightVector * (math.sin(self.time * 34) * shiver)
	bubble.Color = if gold then SUNNY else PALE
	bubble.Material = if gold then Enum.Material.Neon else Enum.Material.Glass
	bubble.Transparency = if gold then 0.3 else 0.4
end

function Organ:_mouth(one: any, open: number)
	local mouth = one.mouth
	if open <= 0.02 then
		mouth.Transparency = 1
		return
	end
	mouth.Size = Vector3.one * math.max(0.35, one.thing.studs * 0.11 * open)
	mouth.Position = self:_nose(one)
	mouth.Transparency = 0
end

-- One after the other, by the clock of the server: everybody hears the same.
function Organ:_loop(volume: number)
	local now = self.shelf.Now()
	local n, _, share = Plan.beat(self.plan, now)
	local beat = math.floor(now / Plan.BEAT)
	if beat ~= self.beat then
		local before = self.blown and self.sleepers[self.blown]
		if before and self.blown ~= n then
			self:_pop(before, before.size)
		end
		self.beat, self.blown = beat, n
		self:_voice(n, volume)
	end
	for m, one in self.sleepers do
		if m ~= n then
			one.bubble.Transparency = 1
			self:_mouth(one, 0)
		elseif share < 0.86 then
			local right = one.size == self.plan.wanted[m]
			local across = Plan.BUBBLE[one.size + 1] * Ease.outBack(math.min(1, share / 0.55))
			self:_blow(one, across, 0, right, if right then 0 else across * 0.09)
			self:_mouth(one, math.sin(math.min(1, share / 0.8) * math.pi))
		else
			self:_pop(one, one.size)
			self:_mouth(one, 0)
		end
	end
end

-- The whole tune, full; then the four bubbles go up and pop one after the other; then they turn over.
function Organ:_finale(since: number)
	local stage, plan = self.shelf.Stage, self.plan
	if since < TUNE then
		local i = math.floor(since / Plan.BEAT) + 1
		if i > self.sung then
			self.sung = i
			self:_voice(plan.tune[i], 1)
		end
		for n, one in self.sleepers do
			local sings = plan.tune[i] == n
			local share = since / Plan.BEAT % 1
			local across = Plan.BUBBLE[one.size + 1]
				* Ease.outBack(math.min(1, since / 0.6))
				* (if sings then 1.2 - 0.2 * share else 1)
			self:_blow(one, across, since / TUNE * 7, true, 0)
			self:_mouth(one, if sings then math.sin(share * math.pi) else 0)
		end
		return
	end
	local gone = math.min(Plan.MANY, math.floor((since - TUNE - 0.2) / POP) + 1)
	while self.popped < gone do
		self.popped += 1
		local one = self.sleepers[self.popped]
		self:_pop(one, one.size)
		self:_mouth(one, 0)
		stage.Sound:Note(self.popped * 3, { volume = 0.8 })
	end
	if since >= ROLLS and not self.rolled then
		self.rolled = true
		for n, one in self.sleepers do
			stage.Sound:Voice(plan.lines[n], "purr", { at = self:_nose(one), body = one.size, volume = 0.7 })
			one.thing.model:Mood("happy")
		end
	end
end

-- The white hand on one that is too large: light has to come out of one before it can go into another.
function Organ:_show(dt: number)
	local at = self.shelf.Mount:Place().Position
	local wanting = nil
	if not self.done and not self.tried and self:_far() < HINT then
		for n, one in self.sleepers do
			if one.size > self.plan.wanted[n] and (one.thing.cframe.Position - at).Magnitude < 60 then
				wanting = one
				break
			end
		end
	end
	if wanting then
		self.ghost = self.ghost or Ghost.new(self.shelf.ctx)
		wanting.thing:Show(self.ghost, -1)
	elseif self.ghost then
		self.ghost:Hide()
	end
	if self.ghost then
		self.ghost:Step(dt)
	end
end

function Organ:Step(dt: number)
	self.time += dt
	local ledger = self.shelf.ctx:Get("Big")
	local since = self.done and self.time - self.done
	for n, one in self.sleepers do
		-- once it is solved the lights fly home; here they stay as they were when it was right
		local size = if self.done then self.plan.wanted[n] else ledger:Size(one.key, self.plan.start[n])
		one.size = size
		self.tried = self.tried or size ~= self.plan.start[n]
		local studs = one.thing:Grow(size)
		local cf = one.at
		local roll = since and (since - ROLLS - n * 0.08) / ROLL
		if roll and roll > 0 and roll < 1 then
			local half = studs * 0.35
			cf = cf
				* CF(0, half + math.sin(roll * math.pi) * studs * 0.3, 0)
				* TURN(0, 0, Ease.inOutSine(roll) * math.pi * 2)
				* CF(0, -half, 0)
		end
		one.thing:Place(cf, studs)
		local wide = math.max(studs, GRAB)
		one.thing.hit.Size = Vector3.one * wide
		one.thing.hit.CFrame = one.at * CF(0, wide / 2, 0)
		one.thing.hit.CanQuery = not self.done
		if not one.asleep then
			one.asleep = true
			one.thing.model:Do("sleep")
			one.thing.model:Mood("sleepy")
		end
		local right = size == self.plan.wanted[n]
		if right ~= one.right then
			one.right = right
			one.gold:PivotTo(one.top * CF(0, if right then 0 else -30, 0))
			if right and since == nil then
				self.shelf.Stage.Fx:Burst("stars", one.top.Position + V(0, 2, 0), { size = 1 })
			end
		end
	end
	if not since then
		self:_loop(0.9)
	elseif since < ROLLS + ROLL + 0.6 then
		self:_finale(since)
	else
		self:_loop(0.35) -- they sleep on, all in tune
	end
	self:_show(dt)
end

function Organ:Prompt(): string?
	return nil
end

function Organ:Feast(_stars: number)
	local at = self:_ground(0, -18) + V(0, 14, 0)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Organ:Destroy()
	self:_clear()
	if self.ghost then
		self.ghost:Destroy()
	end
end

return Organ

--[[
	The night light, as one sees it: a warm nest, before it five mushrooms that only glimmer, and out of the dusk small shy shadows come on
	tiptoe. Each mushroom lays a round of warm light on the ground as wide as it reaches. What comes into it stops, yawns, turns round
	once and sleeps in its nightcap. What gets into the nest pulls the blanket over its head, giggles and is put out again.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Shared = ReplicatedStorage.Systems.Tasks
local Plan = require(Shared.Kinds.Night)
local Ghost = require(script.Parent.Parent.Ghost)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local CREEP = 2 -- hops a second

local Night = {}
Night.__index = Night

function Night.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, 0, place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		frame = frame,
		time = 0,
		caps = {},
		rounds = {},
		shades = {},
		pulled = -9,
		glad = nil,
	}, Night) :: any
	self.nest = shelf.Kit:Put("toon/task_nest", self:_on(0, 0))
	for n in Plan.LANES do
		local round = Instance.new("Part")
		round.Name, round.Shape, round.Material = "NightLight", Enum.PartType.Cylinder, Enum.Material.Neon
		round.Color, round.Transparency = Color3.fromRGB(255, 226, 130), 0.72
		round.Anchored, round.CastShadow = true, false
		round.CanCollide, round.CanQuery, round.CanTouch = false, false, false
		round.Parent = workspace
		self.rounds[n] = { part = round, wide = 0 }
	end
	self:Show(state)
	return self
end

function Night:_on(x: number, z: number): CFrame
	local at = self.frame * V(x, 0, z)
	return CF(at.X, self.shelf.Ground(at.X, at.Z), at.Z) * self.frame.Rotation
end

function Night:_drop(one: any)
	if one.model then
		self.shelf.Kit:Drop(one.model)
		one.model, one.name = nil, nil
	end
end

function Night:_clear()
	for _, cap in self.caps do
		cap:Destroy()
	end
	for _, one in self.shades do
		self:_drop(one)
	end
	self.caps, self.shades = {}, {}
end

function Night:Show(state: any)
	local now = state.now
	if self.seed ~= state.seed then
		self.seed, self.plan, self.glad = state.seed, Plan.make(now.seed), nil
		self:_clear()
		for n in Plan.LANES do
			self.caps[n] = Thing.new(self.shelf, "toon/task_glowcap", 8, now.keys[n], 0)
		end
		for n in self.plan.shades do
			self.shades[n] = {}
		end
	end
	for n, one in self.shades do
		local yawns = now.yawn["s" .. n] ~= nil
		if yawns and not one.yawns then
			self.shelf.Stage.Sound:Play("yawn", {
				at = self:_on(0, Plan.ROW).Position,
				pitch = 1.5 + n * 0.04,
				volume = 0.7,
			})
		end
		one.yawns = yawns
	end
	self.now, self.done = now, state.till ~= false
end

function Night:_put(one: any, name: string, at: CFrame)
	if one.name ~= name then
		self:_drop(one)
		one.name, one.model = name, self.shelf.Kit:Put(name, at)
	else
		one.model:PivotTo(at)
	end
end

-- The next slide that helps, shown until she has done two by herself.
function Night:_teach(dt: number, sizes: { number })
	local changed = 0
	for n, size in sizes do
		changed += if self.last and self.last[n] ~= size then 1 else 0
	end
	self.last, self.slides = sizes, (self.slides or 0) + changed
	local near = (self.shelf.Mount:Place().Position - self.frame.Position).Magnitude < 60
	if self.slides < 2 and near and not self.done and not self.now.at then
		self.ghost = self.ghost or Ghost.new(self.shelf.ctx)
		self.caps[self.plan.shades[1].lane]:Show(self.ghost, 1)
	elseif self.ghost then
		self.ghost:Hide()
	end
	if self.ghost then
		self.ghost:Step(dt)
	end
end

function Night:Step(dt: number)
	self.time += dt
	local time, now, shelf = self.time, self.now, self.shelf
	local Big, stage = shelf.ctx:Get("Big"), shelf.Stage
	local clock = shelf.Now()
	local sizes = {}
	for n, lane in Plan.LANES do
		local size = Big:Size(now.keys[n], 0)
		sizes[n] = size
		local cap, round = self.caps[n], self.rounds[n]
		local at = self:_on(lane, Plan.ROW)
		cap:Place(
			at * TURN(math.sin(time * 1.3 + n) * 0.03, 0, math.sin(time * 1.7 + n * 2) * 0.03),
			cap:Grow(size)
		)
		round.wide += (Plan.reach(size) - round.wide) * math.min(1, dt * 9)
		local wide = round.wide * (1 + math.sin(time * 3 + n) * 0.015)
		round.part.Size = V(0.3, wide * 2, wide * 2)
		round.part.CFrame = CF(at.Position + V(0, if wide > 0.5 then 0.12 else -3, 0))
			* TURN(0, 0, math.pi / 2)
	end
	self:_teach(dt, sizes)

	for n, shade in self.plan.shades do
		local one, id = self.shades[n], "s" .. n
		local rest = now.sleep[id]
		if rest then
			local at = self:_on(rest.x, rest.z) * TURN(0, math.pi + n, 0)
			if one.name and one.name ~= "toon/task_shadesleeps" then
				stage.Fx:Burst("poof", at.Position + V(0, 1, 0), { size = 0.6 })
			end
			self:_put(one, "toon/task_shadesleeps", at * CF(0, math.sin(time * 1.6 + n) * 0.12, 0))
			if (time + n * 1.1) % 4 < dt then
				stage.Fx:Burst("zzz", at.Position + V(0, 3.5, 0), { size = 0.6 })
			end
			continue
		end
		local from = now.wave[id] or now.at and now.at + shade.from
		local yawn = now.yawn[id]
		local x, z, state = Plan.at(shade, if from then (yawn or clock) - from else -1)
		if state ~= "walks" then
			self:_drop(one)
		elseif yawn then
			-- it stops, sinks, and turns round once like a cat
			local t = math.clamp((clock - yawn) / Plan.YAWN, 0, 1)
			local at = self:_on(x, z) * TURN(0, math.pi + (math.pi * 2 + n) * Ease.inOutSine(t), 0)
			self:_put(
				one,
				"toon/task_shade",
				at * CF(0, -1.4 * t, 0) * TURN(math.sin(t * math.pi) * -0.3, 0, 0)
			)
		else
			-- on tiptoe: a hop, a stop, a look to both sides
			local step = (clock * CREEP + n * 0.37) % 1
			local hop = math.abs(math.sin(step * math.pi)) * 1.1
			local out = math.clamp((Plan.FAR - z) / 10, 0, 1)
			local at = self:_on(x, z) * TURN(0, math.pi + math.sin(clock * 1.7 + n) * 0.35, 0)
			self:_put(one, "toon/task_shade", at * CF(0, hop - (1 - out) * 5, 0) * TURN(-0.12, 0, 0))
		end
	end

	-- somebody in it: the whole nest giggles
	local shake = math.max(0, 1 - (time - self.pulled) / 1.6)
	local nest = self:_on(0, 0)
	if self.glad then
		shake = math.max(shake, 0.25)
	end
	self.nest:PivotTo(nest * TURN(math.sin(time * 26) * 0.06 * shake, 0, math.sin(time * 21) * 0.08 * shake))
end

function Night:Oops(what: string)
	if what == "bump" then
		self.pulled = self.time
		local at = self:_on(0, 0).Position + V(0, 4, 0)
		self.shelf.Stage.Sound:Play("giggle", { at = at, pitch = 1.5 })
		self.shelf.Stage.Fx:Burst("feathers", at, { size = 1 })
	end
end

function Night:Feast(stars: number)
	local stage, at = self.shelf.Stage, self:_on(0, Plan.ROW).Position + V(0, 8, 0)
	self.glad = true
	stage.Moment("bullseye", at)
	stage.Fx:Burst("fireflies", at, { size = 3 })
	stage.Sound:Play("cheer", { at = at, pitch = 0.8, volume = 0.6 }) -- softly: they sleep
	stage.Buzz("medium")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function Night:Destroy()
	self:_clear()
	if self.ghost then
		self.ghost:Destroy()
	end
	self.shelf.Kit:Drop(self.nest)
	for _, round in self.rounds do
		round.part:Destroy()
	end
end

return Night

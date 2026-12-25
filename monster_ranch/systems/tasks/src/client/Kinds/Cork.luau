--[[
	The cork, as one sees it: a huge bottom sticks out of a burrow and paddles with its legs; behind the hill a pink nose looks out. The
	hill blows dust when he breathes out: pull. He swells when he breathes in: let go, or he pulls everybody back against himself. With
	the fifth notch he comes out like a cork, flies over whoever pulled, and with him everything he had been lying on for a week.
	Rules: shared/Kinds/Cork. My own finger counts here at once.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Cork)
local Ghost = require(script.Parent.Parent.Ghost)
local Thing = require(script.Parent.Parent.Thing)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local STUDS = Big.SIZES[3].studs
local FLY, LANDS = 1.15, 70 -- seconds in the air, and how far out he comes down
local LOST = { "toon/food_apple", "toon/duck", "toon/food_carrot", "toon/food_honey", "toon/food_apple" }
local ROPE = Color3.fromRGB(255, 226, 150)

local Cork = {}
Cork.__index = Cork

function Cork.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		out = 0,
		bump = 0,
		lean = 0,
		creak = 0,
		wriggle = 0,
		ropes = {},
		lost = {},
	}, Cork) :: any
	local hill = frame * V(0, 0, Plan.HILL)
	local floor = shelf.Ground(hill.X, hill.Z) - frame.Position.Y
	self.hill = shelf.Kit:Put("toon/task_burrow_hill", frame * CF(0, floor - 0.6, Plan.HILL))
	local behind = frame * V(0, 0, Plan.HILL - 23.5)
	self.nose = frame
		* CF(0, shelf.Ground(behind.X, behind.Z) - frame.Position.Y, Plan.HILL - 23.5)
		* TURN(0, math.pi, 0)
	self.snout = shelf.Kit:Put("toon/task_nose", self.nose)
	self.walls = Walls.new(frame, {
		{ -21, 21, 0, 26, Plan.HILL - 19, Plan.HILL + 19 },
		{ -10, 10, 0, 22, Plan.MOUTH, Plan.MOUTH + 18 },
	})
	self:Show(state)
	return self
end

function Cork:_giant()
	if self.thing then
		self.thing:Destroy()
	end
	self.thing = Thing.new(self.shelf, {
		line = Lands.ById[self.place.land].homes[3],
		stuff = Lands.ById[self.place.land].stuff,
		form = 3,
		size = STUDS,
		own = false,
		still = true,
	}, 1)
end

function Cork:_sweep()
	for _, one in self.lost do
		self.shelf.Kit:Drop(one.model)
	end
	self.lost = {}
end

function Cork:Show(state: any)
	if self.seed ~= state.seed then
		self.seed = state.seed
		self.plan = Plan.make(state.now.seed)
		self.flew, self.out = nil, 0
		self:_giant()
		self:_sweep()
		self.walls.parts[2].CanCollide = true
	end
	local before = self.now
	self.now = state.now
	local mine = state.now.rope["u" .. self.shelf.Me]
	if mine and not self.mine then
		self.slot = mine.slot
		self:_take()
	elseif self.mine and not mine then
		self:_give()
	end
	self.mine = mine ~= nil
	if before and before.seed == state.now.seed and state.now.out > before.out then
		self:_notch(state.now.out)
	end
	if state.till and not self.done then
		self:_pop()
	end
	self.done = state.till ~= false
end

-- ─── I have the rope ─────────────────────────────────────────────────────────────────

function Cork:_hold(on: boolean)
	if self.finger ~= on then
		self.finger = on
		self.shelf.Act(self.place.id, if on then "hold" else "loose")
	end
end

function Cork:_take()
	self.tried = 0
	local ctx, frame = self.shelf.ctx, self.frame
	self.shelf.Mount:Take("task")
	self.finger = false
	self.stop = ctx.UI.Glass({
		Down = function()
			self:_hold(true)
		end,
		Up = function()
			self:_hold(false)
		end,
		Keys = { "Space", "ButtonA" },
	})
	self.ghost = self.ghost or Ghost.new(ctx)
	-- The ladder works on the rope too: that is the answer when he does not move.
	ctx:Get("Big"):OnTap("cork", function(size: number)
		local key = self.shelf.Mount:Lead()
		if key then
			ctx:Get("Big"):Wish(key, size)
		end
		return key ~= nil
	end)
	local from, at = frame * V(-62, 27, 44), frame * V(0, 10, 13)
	self.film = self.shelf.Stage.Camera:Take({
		name = "Tasks.Cork",
		priority = 18,
		blend = 0.7,
		step = function()
			return CFrame.lookAt(from, at), 54, at
		end,
	})
end

function Cork:_give()
	if self.stop then
		self.stop()
		self.stop = nil
	end
	if self.film then
		self.film:Release(0.9)
		self.film = nil
	end
	if self.ghost then
		self.ghost:Hide()
	end
	self.shelf.ctx:Get("Big"):OnTap("cork", nil)
	self:_bigger(false)
	self.finger = false
	self.shelf.Mount:Carry(nil)
	self.shelf.Mount:Give("task")
end

-- ─── What happens to him ─────────────────────────────────────────────────────────────

function Cork:_rim(): Vector3
	return self.frame * V(0, 10, Plan.MOUTH + 2)
end

function Cork:_notch(out: number)
	local stage = self.shelf.Stage
	stage.Sound:Play("pop", { at = self:_rim(), pitch = 0.6 + out * 0.08 })
	stage.Fx:Burst("dust", self:_rim(), { size = 4 })
	if self.thing.model then
		self.thing.model:Squash(-0.15)
	end
	if self.mine then
		stage.Camera:Shake(0.2)
		stage.Buzz("medium")
	end
end

function Cork:_breath(out: boolean)
	local stage = self.shelf.Stage
	if out then
		stage.Sound:Play("whoosh", { at = self:_rim(), pitch = 0.55 })
		for _, side in { -11, 11 } do
			stage.Fx:Burst("dust", self.frame * V(side, 8, Plan.MOUTH + 2), { size = 2.6 })
		end
		stage.Fx:Burst("smoke", self.nose * V(0, 3, 4), { size = 1.4 })
	else
		stage.Sound:Play("whoosh", { at = self:_rim(), pitch = 0.9, volume = 0.6 })
	end
end

function Cork:_pop()
	local stage = self.shelf.Stage
	self.flew, self.fell = self.time, false
	self.walls.parts[2].CanCollide = false
	stage.Sound:Play("pop", { at = self:_rim(), pitch = 0.45 })
	stage.Sound:Play("cheer", { at = self:_rim(), delay = 0.2 })
	stage.Fx:Burst("impact", self:_rim(), { size = 6 })
	stage.Fx:Burst("stars", self:_rim(), { size = 4 })
	for n, name in LOST do
		local right = (n - 3) * 9
		local to = self.frame * V(right, 0, 14 + (n % 2) * 9)
		self.lost[n] = {
			model = self.shelf.Kit:Put(name, CF(self:_rim())),
			from = self:_rim(),
			to = V(to.X, self.shelf.Ground(to.X, to.Z), to.Z),
			wait = 0.12 + n * 0.09,
		}
	end
end

function Cork:_flight(): CFrame
	local since = self.time - self.flew
	local t = math.min(1, since / FLY)
	local from = Plan.MOUTH + Plan.out(Plan.NOTCHES)
	local land = self.frame * V(0, 0, LANDS)
	local down = self.shelf.Ground(land.X, land.Z) - self.frame.Position.Y
	local z, y = from + (LANDS - from) * t, down * t + math.sin(t * math.pi) * 52
	if t < 1 then
		return self.frame
			* CF(0, y + STUDS / 2, z)
			* TURN(t * 2 * math.pi, 0, 0) -- over backwards
			* CF(0, -STUDS / 2, 0)
	end
	if not self.fell then
		self.fell = true
		local stage, body = self.shelf.Stage, self.thing.model
		stage.Fx:Burst("land", land, { size = 6 })
		stage.Fx:Wave(land, { size = 5 })
		stage.Sound:Play("land", { at = land, pitch = 0.6 })
		stage.Camera:Shake(0.4)
		body:Squash(0.4)
		body:Do("cheer", { seconds = 4 })
	end
	return self.frame * CF(0, down, LANDS)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

local function rope(self: any, name: string): any
	local part = self.ropes[name]
	if not part then
		part = Instance.new("Part")
		part.Name, part.Shape, part.Material, part.Color =
			"Rope", Enum.PartType.Cylinder, Enum.Material.SmoothPlastic, ROPE
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		part.Parent = workspace
		self.ropes[name] = part
	end
	return part
end

-- Where somebody at the rope stands: small ones hang on it and swing.
function Cork:_puller(one: any, on: boolean, lean: number, bump: number): (CFrame, Vector3)
	local studs = Big.SIZES[one.size + 1].studs
	local right, ahead = Plan.slot(one.slot)
	local time = self.time
	if one.size == 0 then
		local swing = if on then math.sin(time * 5) else 0
		local up = if on then 6 else 0
		local at = CF(right + swing * 3, up, ahead - 12) * TURN(0, 0, swing * 0.5)
		return self.frame * at, self.frame * (at * V(0, studs, -studs * 0.4))
	end
	local skid = if one.size == 1 and on then math.abs(math.sin(time * 6)) * 5 else 0
	local z = ahead + lean * studs * 0.16 - skid - bump * (ahead - 22)
	local at = CF(right, bump * 5 * math.sin(bump * math.pi), z)
		* TURN(lean * 0.2 - bump * 0.3, right * 0.01, 0)
	return self.frame * at, self.frame * (at * V(0, studs * 0.5, -studs * 0.42))
end

function Cork:_ropes(rump: Vector3, dt: number)
	local seen: { [string]: boolean } = {}
	for name, one in self.now.rope do
		seen[name] = true
		local me = self.mine and name == "u" .. self.shelf.Me
		local on = if me then self.finger == true else one.on
		local size = if me then self.shelf.Size() else one.size
		local row = { size = size, slot = one.slot }
		if me then
			self.lean += ((if on then 1 else 0) - self.lean) * math.min(1, dt * 7)
			self.bump = math.max(0, self.bump - dt * 1.7)
		end
		local body, mouth =
			self:_puller(row, on, if me then self.lean elseif on then 1 else 0, if me then self.bump else 0)
		if me then
			local hero = self.frame * CF((Plan.slot(one.slot)) - 11, 0, Plan.STAND - 9 + self.lean * 1.5)
			self.shelf.Mount:Carry({
				body = body,
				hero = hero * TURN(self.lean * 0.3, 0, 0),
				studs = Big.SIZES[size + 1].studs,
			})
		end
		local part, way = rope(self, name), mouth - rump
		local thick = if on then 0.9 else 1.15
		part.Size = V(math.max(0.5, way.Magnitude), thick, thick)
		part.CFrame = CFrame.lookAt(rump + way / 2 - V(0, if on then 0 else 1.2, 0), mouth)
			* TURN(0, math.pi / 2, 0)
	end
	for name, part in self.ropes do
		if not seen[name] then
			part:Destroy()
			self.ropes[name] = nil
		end
	end
end

function Cork:Step(dt: number)
	self.time += dt
	local time, now, stage = self.time, self.now, self.shelf.Stage
	for _, one in self.lost do
		local t = math.clamp((time - self.flew - one.wait) / 0.8, 0, 1)
		one.model:PivotTo(
			CF(one.from:Lerp(one.to, t) + V(0, math.sin(t * math.pi) * 16, 0)) * TURN(t * 6.28, t * 4, 0)
		)
	end
	if self.flew then
		self.thing:Place(self:_flight(), self.thing:Grow(2))
		self.thing.model:Drive(nil)
		self:_ropes(self:_rim(), dt)
		return
	end

	local since = self.shelf.Now() - now.at
	local n, out = Plan.at(self.plan, since)
	if out ~= self.thin then
		self.thin = out
		self:_breath(out)
	end
	local fat = Plan.fat(self.plan, since)
	self.out += (Plan.out(now.out) - self.out) * math.min(1, dt * 9)
	local mine = self.mine and now.rope["u" .. self.shelf.Me]
	local pulls = self.mine and self.finger and mine and Big.cost(self.shelf.Size()) >= Plan.LIGHTS
	local strain = if pulls and out then math.sin(time * 34) * 0.12 else 0
	local ahead = Plan.MOUTH + self.out + (if pulls and out then 0.8 else 0) + strain
	local kick = math.sin(time * 9) * (if out then 0.02 else 0.06)
	local studs = STUDS * (0.93 + 0.11 * fat)
	self.thing:Place(self.frame * CF(0, 0, ahead) * TURN(0, kick, kick * 0.7), studs)
	local body = self.thing.model
	body:Drive(if out then 7 else 24, 0) -- his legs paddle, more so with his chest full
	self:_ropes((self.frame * CF(0, studs * 0.45, ahead + studs * 0.36)).Position, dt)

	if pulls and out then
		self.creak -= dt
		if self.creak <= 0 then
			self.creak = 0.35
			stage.Sound:Play("creak", { at = self:_rim(), pitch = 0.9 + (n % 3) * 0.1 })
			stage.Fx:Burst("dust", self.frame * V(0, 1, Plan.STAND + 8), { size = 2 })
		end
	end

	-- the nose sniffs; a kitten in front of it is more than it can bear
	local sniff = math.sin(time * (if now.tickled then 26 else 3)) * (if now.tickled then 0.14 else 0.05)
	self.snout:PivotTo(self.nose * CF(0, 0, 0.4 * (1 - fat)) * TURN(sniff * 0.6, sniff, 0))
	self.wriggle -= dt
	if now.tickled and self.wriggle <= 0 then
		self.wriggle = 1.5
		stage.Sound:Play("giggle", { at = self.nose.Position, pitch = 0.6 })
		stage.Fx:Burst("hearts", self.nose * V(0, 6, 3), { size = 1.2 })
	end
	if self.mine and self.ghost then
		self:_show(out, dt)
	end
end

-- All who pull together are too small: a finger of light taps the house on the ladder.
function Cork:_bigger(on: boolean)
	if on and not self.points then
		self.points = self.shelf.ctx:Get("Hud"):Finger("tap", 2, 0)
	elseif not on and self.points then
		self.points()
		self.points = nil
	end
end

function Cork:_weak(): boolean
	local lights = 0
	for name, one in self.now.rope do
		local me = name == "u" .. self.shelf.Me
		if me or one.on then
			lights += Big.cost(if me then self.shelf.Size() else one.size)
		end
	end
	return lights < Plan.LIGHTS
end

-- Until he has moved twice, the white hand breathes with him.
function Cork:_show(out: boolean, dt: number)
	local ghost, view = self.ghost, workspace.CurrentCamera.ViewportSize
	local function where()
		return Vector2.new(view.X * 0.78, view.Y * 0.7)
	end
	local learns = self.now.out < 2 or self.bump > 0
	-- one breath of trying first: that he does not even creak is the question, the house is the answer
	self.tried = if self.finger and out then self.tried + dt else self.tried
	local weak = self.tried > 0.8 and self:_weak()
	self:_bigger(weak)
	local shows = if weak or not learns or out == self.finger then nil elseif out then "hold" else "lift"
	if shows then
		ghost:Show(shows, where)
	else
		ghost:Hide()
	end
	ghost:Step(dt)
end

-- ─── The shelf asks ──────────────────────────────────────────────────────────────────

function Cork:Prompt(): string?
	return if self.done or self.mine then nil else "paw"
end

function Cork:Oops(_what: string)
	local stage = self.shelf.Stage
	self.finger = false
	self.bump = 1
	stage.Sound:Play("bounce", { at = self:_rim(), pitch = 0.6 })
	stage.Sound:Play("giggle", { at = self:_rim(), pitch = 0.7, delay = 0.25 })
	stage.Fx:Burst("poof", self.frame * V(0, 10, 20), { size = 2.4 })
	stage.Buzz("medium")
end

function Cork:Feast(stars: number)
	local at = self.frame * V(0, 24, 20)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Buzz("medium")
end

function Cork:Destroy()
	if self.mine then
		self:_give()
	end
	for _, part in self.ropes do
		part:Destroy()
	end
	table.clear(self.ropes)
	self:_sweep()
	self.walls:Destroy()
	self.thing:Destroy()
	self.shelf.Kit:Drop(self.hill)
	self.shelf.Kit:Drop(self.snout)
	if self.ghost then
		self.ghost:Destroy()
	end
end

return Cork

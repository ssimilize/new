--[[
	The flower that shuts, as one sees it: a bud as large as a hut, somebody asleep in it, three cushions around. The one that glows wants
	weight; the bud opens, and closes again as soon as nobody lies there. Whoever slips in tickles the sleeper and is sneezed out again
	in a cloud of pollen; the third time it is awake, and the flower stays open.
]]
local Workspace = game:GetService("Workspace")
local Plan = require(game:GetService("ReplicatedStorage").Systems.Tasks.Kinds.Flower)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local PETALS = 7
local GLOW = Color3.fromRGB(255, 224, 110)

local Flower = {}
Flower.__index = Flower

function Flower.new(shelf: any, place: any, state: any)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		petals = {},
		mats = {},
		shown = 0,
		bumped = -9,
		tries = 0,
	}, Flower) :: any
	self.base = CF(place.x, shelf.Ground(place.x, place.z), place.z)
	self.calyx = shelf.Kit:Put("toon/task_calyx", self.base)
	for n = 1, PETALS do
		self.petals[n] = shelf.Kit:Put("toon/task_petal", self.base)
	end
	local ring = Instance.new("Part")
	ring.Name, ring.Shape, ring.Material = "TaskGlow", Enum.PartType.Cylinder, Enum.Material.Neon
	ring.Color, ring.Anchored, ring.CastShadow = GLOW, true, false
	ring.CanCollide, ring.CanQuery, ring.CanTouch = false, false, false
	ring.Size, ring.Transparency, ring.Parent = V(0.2, 1, 1), 0.4, Workspace
	self.ring = ring
	self:Show(state)
	return self
end

function Flower:_clear()
	for _, mat in self.mats do
		self.shelf.Kit:Drop(mat.model)
	end
	self.mats = {}
	if self.sleeper then
		self.sleeper:Destroy()
		self.sleeper = nil
	end
end

function Flower:Show(state: any)
	local now, shelf = state.now, self.shelf
	local stage = shelf.Stage
	if self.seed ~= now.seed then
		self:_clear()
		self.seed, self.plan, self.inn = now.seed, Plan.make(now.seed), now.inn
		for n, row in self.plan.cushions do
			local x, z = self.place.x + row.x, self.place.z + row.z
			local at = CF(x, shelf.Ground(x, z), z)
			self.mats[n] = { at = at, model = shelf.Kit:Put("toon/task_mat", at, { scale = 0.8 }) }
		end
		self.sleeper =
			Thing.new(shelf, { line = self.plan.line, form = 1, size = 3, own = false, still = true }, 1)
		self.awake = nil
	end
	if now.inn ~= self.inn then
		self.inn = now.inn
		local at = self.base.Position + V(0, 4, 0)
		stage.Fx:Burst("petals", at, { size = 2 })
		stage.Fx:Burst("sparkle", at, { size = 2 })
		stage.Sound:Voice(self.plan.line, "surprised", { at = at, body = 0 })
		stage.Sound:Play("pop", { at = at, pitch = 0.8 + now.round * 0.15 })
		-- whoever is in it comes out again, up and over the petals, to where it goes on
		local me = shelf.Mount:Place().Position
		if ((me - self.base.Position) * V(1, 0, 1)).Magnitude < Plan.HEART + 2 and state.till == false then
			local to = self.plan.cushions[now.round]
			local far = math.sqrt(to.x * to.x + to.z * to.z)
			shelf.Mount:Fling(46, to.x / far * 16, to.z / far * 16)
			stage.Buzz("medium")
			self.bumped = self.time
		end
	end
	if self.now and now.lights > self.now.lights then
		stage.Sound:Play("bounce", { at = self.mats[now.round].at.Position, pitch = 1.1 - now.lights * 0.05 })
	end
	self.now, self.done = now, state.till ~= false
end

function Flower:_petals(dt: number)
	local now = self.now
	local open = Plan.open(now.open, now.lights, math.max(0, self.shelf.Now() - now.at), now.round)
	if self.done then
		open = 1
	elseif self.shelf.Now() - now.inn < 0.5 then
		open = 0.6
	end
	local was = self.shown
	self.shown += (open - self.shown) * math.min(1, dt * 12)
	if was > 0.12 and self.shown <= 0.12 then
		self.shelf.Stage.Sound:Play("land", { at = self.base.Position, pitch = 1.4 })
	end
	-- shut it is a bud that leans inwards, open it lies in the grass
	local lean = -0.42 + self.shown * 1.75
	for n, petal in self.petals do
		local a = n * 2 * math.pi / PETALS
		local sway = math.sin(self.time * 1.6 + n) * 0.03
		petal:PivotTo(self.base * TURN(0, a, 0) * CF(0, 0.4, 3.9) * TURN(lean + sway, 0, 0))
	end
	return open
end

-- One cannot walk through petals.
function Flower:_shutOut(open: number)
	local shelf = self.shelf
	local me = (shelf.Mount:Place().Position - self.base.Position)
	local flat = me * V(1, 0, 1)
	local size = shelf.Size()
	if
		not self.done
		and flat.Magnitude < Plan.HEART + (if size > 0 then 2 + size * 3 else -1)
		and me.Y < 8
		and (open <= Plan.GAP or size > 0)
		and self.time - self.bumped > 0.8
		and self.shelf.Now() - self.now.inn > 0.6
		and not shelf.Mount:Busy()
	then
		self.bumped = self.time
		local way = if flat.Magnitude > 0.5 then flat.Unit else V(0, 0, 1)
		shelf.Mount:Fling(24, way.X * 26, way.Z * 26)
		shelf.Stage.Sound:Play("bounce", { at = self.base.Position, pitch = if size > 0 then 0.8 else 1.5 })
	end
end

function Flower:_hand(open: number)
	local shelf, want = self.shelf, nil :: number?
	if self.now.round == 1 and not self.done and self.tries < 12 then
		local me, size = shelf.Mount:Place().Position, shelf.Size()
		local mat = self.mats[1].at.Position
		if ((me - mat) * V(1, 0, 1)).Magnitude < Plan.CUSHION and size == 0 and open < 0.5 then
			want = 1
		elseif ((me - self.base.Position) * V(1, 0, 1)).Magnitude < 18 and size > 0 and open > Plan.GAP then
			want = 0
		end
	end
	if want ~= self.wants then
		self.wants = want
		self.tries += 1
		if self.points then
			self.points()
			self.points = nil
		end
		local Hud = want and shelf.ctx:Get("Hud")
		if Hud then
			self.points = Hud:Finger("tap", want, 0)
		end
	end
end

function Flower:Step(dt: number)
	self.time += dt
	local open = self:_petals(dt)
	self:_shutOut(open)
	self:_hand(open)
	local mat = self.mats[self.now.round].at
	local wide = Plan.CUSHION * 2 + 1.5 + math.sin(self.time * 4) * 0.8
	self.ring.Size = V(0.2, wide, wide)
	self.ring.CFrame = mat * CF(0, 0.25, 0) * TURN(0, 0, math.pi / 2)
	self.ring.Transparency = if self.done then 1 elseif self.now.lights > 0 then 0.65 else 0.35
	local awake = self.done
	local hop = if awake then math.abs(math.sin(self.time * 7)) * 2 else 0
	self.sleeper:Place(self.base * CF(0, 1 + hop, 0) * TURN(0, self.time * (if awake then 2 else 0), 0), 3)
	if awake ~= self.awake then
		self.awake = awake
		self.sleeper.model:Do(if awake then "wake" else "sleep")
		self.sleeper.model:Mood(if awake then "happy" else "sleepy")
	end
end

function Flower:Feast(stars: number)
	local at = self.base.Position + V(0, 7, 0)
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Fx:Burst("petals", at, { size = 4 })
	self.shelf.Stage.Sound:Voice(self.plan.line, "happy", { at = at, body = 0 })
	self.shelf.Stage.Buzz("medium")
end

function Flower:Destroy()
	self:_clear()
	if self.points then
		self.points()
	end
	self.shelf.Kit:Drop(self.calyx)
	for _, petal in self.petals do
		self.shelf.Kit:Drop(petal)
	end
	self.ring:Destroy()
end

return Flower

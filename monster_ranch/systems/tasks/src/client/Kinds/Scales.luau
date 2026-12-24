--[[
	Honest scales, as one sees them: a plank over a stone with a face. A snail has laid down golden balls on the left; on the right things
	lie that weigh what their size weighs. The stone looks to the heavier side. No prompt: one slides things until the plank is level.
	Sometimes somebody shy sits there instead of the balls (way "plank"): once it is level it tries another size, then it slides over.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Tasks
local Plan = require(Shared.Kinds.Scales)
local Thing = require(script.Parent.Parent.Thing)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local BALL = 3.4 -- studs of a light that lies there
local TOP = 1 -- of the plank, over the point it turns on

local Scales = {}
Scales.__index = Scales

local function ball(name: string, colour: Color3, material: Enum.Material): any
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Material, part.Color = name, Enum.PartType.Ball, material, colour
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Parent = workspace
	return part
end

function Scales.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		frame = frame,
		time = 0,
		angle = 0,
		speed = 0,
		balls = {},
		things = {},
		glad = -99,
	}, Scales) :: any
	self.stone = shelf.Kit:Put("toon/task_stone", frame)
	self.plank = shelf.Kit:Put("toon/task_plank", frame)
	self.snail = shelf.Kit:Put("toon/task_snail", frame, { scale = 0.9 })
	self.bird = shelf.Kit:Put("toon/duck", frame, { scale = 0.7 })
	self.eyes = {}
	for side = 1, 2 do
		self.eyes[side] = {
			white = ball("ScaleEye", Color3.new(1, 1, 1), Enum.Material.SmoothPlastic),
			black = ball("ScaleEye", Color3.fromRGB(40, 30, 50), Enum.Material.SmoothPlastic),
		}
	end
	self:Show(state)
	return self
end

function Scales:_clear()
	for _, thing in self.things do
		thing:Destroy()
	end
	if self.shy then
		self.shy:Destroy()
		self.shy = nil
	end
	for _, one in self.balls do
		one:Destroy()
	end
	self.things, self.balls = {}, {}
end

function Scales:Show(state: any)
	local now = state.now
	if self.seed ~= state.seed then
		self.seed = state.seed
		self:_clear()
		self.plan = Plan.make(now.seed, now.shy ~= nil)
		if now.shy then
			self.shy = Thing.new(self.shelf, {
				line = now.shy.line,
				stuff = now.shy.stuff,
				form = 2,
				size = 8,
				own = false,
				still = true,
			}, 1)
			self.hides, self.slid = 0, nil
		end
		for n, row in self.plan.things do
			self.things[n] = Thing.new(self.shelf, row.recipe, row.high, now.keys[n], row.natural)
		end
		for n = 1, if now.shy then 0 else self.plan.want do
			self.balls[n] = ball("ScaleLight", Color3.fromRGB(255, 206, 70), Enum.Material.Neon)
		end
		self.birdAt = nil
	end
	if now.bird and not self.birdAt then
		self.birdAt = self.time
	end
	self.now, self.done = now, state.till ~= false
end

-- It looks away while the plank leans, peeps when it is nearly level, and slides over to me in the end.
function Scales:_shy(dt: number, hinge: CFrame)
	local time, shelf, one = self.time, self.shelf, self.shy
	if self.done and not self.slid then
		self.slid = time
		shelf.Stage.Sound:Play("whoosh", { at = hinge.Position, pitch = 1.2 })
		shelf.Stage.Sound:Voice(self.now.shy.line, "happy", { at = hinge.Position, body = 1 })
	end
	local t = if self.slid then math.min(1, (time - self.slid) / 0.9) else 0
	local studs = one:Grow(if self.done then 1 else self.plan.big[self.now.turn])
	local x = -20 + 56 * t * t
	one:Place(
		hinge
			* CF(x, TOP + math.sin(t * math.pi) * 5, 0)
			* TURN(0, -math.pi / 2, -0.25 * math.sin(t * math.pi)),
		studs
	)
	if t >= 1 and self.slid then
		shelf.Stage.Fx:Burst("hearts", (hinge * CF(x, 5, 0)).Position, { size = 1.4 })
		one:Destroy()
		self.shy = nil
		return
	end
	local me = shelf.Mount:Place().Position
	local level = math.abs(self.angle) < 0.03
	one.model:LookAt(if level then me + V(0, 4, 0) else (hinge * CF(-60, 4, 30)).Position)
	self.hides -= dt
	if self.hides <= 0 and not self.done then
		self.hides = 3.2
		one.model:Do(if level then "peek" else "shy", { seconds = 2 })
	end
end

function Scales:Step(dt: number)
	self.time += dt
	local time, shelf, stage = self.time, self.shelf, self.shelf.Stage
	local Big = shelf.ctx:Get("Big")
	local sizes = {}
	for n, row in self.plan.things do
		sizes[n] = Big:Size(self.now.keys[n], row.natural)
	end
	-- What I have just slid weighs at once; those who stand on it, when the server says so.
	local want = self.now.want
	local goal = if self.done then 0 else Plan.tilt(want, math.max(Plan.weigh(sizes), self.now.right))
	if not self.done and Plan.weigh(sizes) < self.now.right then
		goal = Plan.tilt(want, self.now.right)
	end
	-- a heavy plank: it swings and settles
	self.speed += ((goal - self.angle) * 26 - self.speed * 4.2) * math.min(dt, 0.05)
	self.angle += self.speed * math.min(dt, 0.05)
	if math.abs(goal) < 0.001 and self.goal ~= goal then
		stage.Sound:Play("toggle", { at = self.frame.Position, pitch = 1.3 })
	end
	self.goal = goal

	local hinge = self.frame * CF(0, 6, 0) * TURN(0, 0, self.angle)
	self.plank:PivotTo(hinge)
	for n, x in Plan.pack(sizes) do
		local thing = self.things[n]
		local studs = thing:Grow(sizes[n])
		thing:Place(hinge * CF(x, TOP, 0) * TURN(0, n * 0.7, 0), studs)
	end
	for n, one in self.balls do
		-- three below, two on top
		local row = (n - 1) // 3
		local x = -14 - ((n - 1) % 3) * BALL - row * BALL / 2
		one.Size = V(BALL, BALL, BALL)
		one.CFrame = hinge * CF(x, TOP + BALL * (0.5 + row * 0.82), 0)
	end
	local glad = time - self.glad < 8
	local hop = math.abs(math.sin(time * (if glad then 6 else 2.2))) * (if glad then 2.4 else 0.25)
	if self.shy then
		self:_shy(dt, hinge)
		self.snail:PivotTo(self.frame * CF(-12, hop, 20) * TURN(0, math.pi + math.sin(time * 0.9) * 0.2, 0))
	else
		self.snail:PivotTo(
			hinge * CF(-30, TOP + hop, 0) * TURN(0, math.pi / 2 + math.sin(time * 0.9) * 0.2, 0)
		)
	end

	-- The bird: circles above until it has a reason to sit down.
	local a = time * 0.8
	local up = self.frame
		* CF(math.sin(a) * 26, 34 + math.sin(time * 2) * 2, math.cos(a) * 26)
		* TURN(0, a + math.pi / 2, 0)
	if self.birdAt then
		local t = math.min(1, (time - self.birdAt) / 0.8)
		self.bird:PivotTo(up:Lerp(hinge * CF(-20, TOP + BALL * 1.9, 0) * TURN(0, -0.6, 0), t * t))
		if t >= 1 and not self.sat then
			self.sat = true
			stage.Sound:Play("giggle", { at = self.bird:GetPivot().Position, pitch = 1.6 })
			stage.Fx:Burst("poof", self.bird:GetPivot().Position, { size = 0.6 })
		end
	else
		self.sat = false
		self.bird:PivotTo(up)
	end

	-- The stone looks where it is heavier; when it is level, at whoever did it.
	local look = math.clamp(-self.angle * 6, -1, 1)
	for side, eye in self.eyes do
		local x = if side == 1 then -1.7 else 1.7
		local blink = if time % 3.7 < 0.12 then 0.15 else 1
		eye.white.Size, eye.black.Size = V(2.3, 2.3 * blink, 1.2), V(1.1, 1.1 * blink, 0.8)
		eye.white.CFrame = self.frame * CF(x, 3.3, 3.9)
		eye.black.CFrame = self.frame * CF(x + look * 0.5, 3.2 + (if self.done then 0.35 else 0), 4.4)
	end
end

function Scales:Feast(_stars: number)
	self.glad = self.time
	local at = (self.frame * CF(0, 14, 0)).Position
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("stars", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Scales:Destroy()
	self:_clear()
	for _, model in { self.stone, self.plank, self.snail, self.bird } do
		self.shelf.Kit:Drop(model)
	end
	for _, eye in self.eyes do
		eye.white:Destroy()
		eye.black:Destroy()
	end
end

return Scales

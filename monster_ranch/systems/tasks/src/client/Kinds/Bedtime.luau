--[[
	Bedtime, as one sees it: a monster like a house asleep across the road, a goose and a snail who cannot get by, and a bubble at its nose:
	it grows while it breathes in, and only then the sleeper lets itself be slid. Small it sleeps on, on my back. Whoever pops there throws
	it off. In its bed it wants to be large again; then the blanket comes.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Ease = require(ReplicatedStorage.Packages.Ease)
local Shared = ReplicatedStorage.Systems.Tasks
local Plan = require(Shared.Kinds.Bedtime)
local Ghost = require(script.Parent.Parent.Ghost)
local Thing = require(script.Parent.Parent.Thing)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FLY = 0.5 -- seconds from one place to the next
local HINT = 70 -- studs from which the white hand shows how
local HIGH = 6 -- studs of the mattress
-- who cannot get by, and its scale
local WAITS: { [string]: { any } } = {
	toon = { { "toon/task_goose", 1 }, { "toon/task_snail", 1 }, { "toon/duck", 1 } },
	plush = { { "plush/elephant", 0.55 }, { "plush/mouse", 0.4 }, { "plush/duck", 0.5 } },
	jelly = { { "jelly/decor_slime", 0.7 }, { "jelly/decor_bear2", 0.9 }, { "jelly/decor_bear4", 1.2 } },
}
local STANDS = { CF(-6, 0, 24), CF(5, 0, 29), CF(-1, 0, 33) }
local TUCKED = CF(0, 7, 11) * TURN(0, math.pi, 0) * TURN(1.3, 0, 0) -- on its back, its head on the pillow

local Bedtime = {}
Bedtime.__index = Bedtime

function Bedtime.new(shelf: any, place: any, state: any)
	local self =
		setmetatable({ shelf = shelf, place = place, time = 0, flown = -9, glad = -99 }, Bedtime) :: any
	self.road = CF(place.x, shelf.Ground(place.x, place.z), place.z)
	self.waits = {}
	for n, who in WAITS[place.land] or WAITS.toon do
		self.waits[n] = { model = shelf.Kit:Put(who[1], self.road, { scale = who[2] }), at = STANDS[n] }
	end
	local bubble = Instance.new("Part")
	bubble.Name, bubble.Shape, bubble.Material = "TaskBubble", Enum.PartType.Ball, Enum.Material.Glass
	bubble.Color, bubble.Transparency = Color3.fromRGB(190, 236, 255), 0.35
	bubble.Anchored, bubble.CanCollide, bubble.CanQuery, bubble.CanTouch = true, false, false, false
	bubble.CastShadow, bubble.Parent = false, workspace
	self.bubble = bubble
	shelf.Kit:Expect("toon/task_blanket")
	self:Show(state)
	return self
end

function Bedtime:_clear()
	if self.thing then
		self.thing:Destroy()
		self.shelf.Kit:Drop(self.bed)
		self.thing = nil
	end
	if self.blanket then
		self.shelf.Kit:Drop(self.blanket)
		self.blanket = nil
	end
	if self.wall then
		self.wall:Destroy()
		self.wall = nil
	end
end

function Bedtime:Show(state: any)
	local shelf, now = self.shelf, state.now
	if self.seed ~= state.seed then
		self:_clear()
		self.seed = state.seed
		local plan = Plan.make(now.seed, self.place)
		self.plan, self.at, self.size, self.sleeps = plan, now.at, nil, nil
		self.thing = Thing.new(
			shelf,
			{ line = plan.line, form = 3, size = Big.SIZES[3].studs, own = false, still = true },
			1,
			now.key,
			Plan.NATURAL
		)
		self.lies = CF(plan.bed.x, shelf.Ground(plan.bed.x, plan.bed.z), plan.bed.z)
			* TURN(0, plan.bed.turn, 0)
		self.bed = shelf.Kit:Put("toon/task_bed", self.lies)
	end
	if self.at ~= now.at and self.thing.cframe then
		self.from, self.flown = self.thing.cframe, self.time
		local spot = self.from.Position
		if now.at == "back" then
			shelf.Stage.Sound:Play("pick", { at = spot, pitch = 0.8 })
			shelf.Stage.Buzz("light")
		elseif now.at == "bed" then
			shelf.Stage.Fx:Burst("poof", self.lies.Position + V(0, HIGH, 0), { size = 1 })
		end
	end
	self.at, self.user, self.x, self.z, self.key = now.at, now.user, now.x, now.z, now.key
	self.done = state.till ~= false
end

-- Where it lies now.
function Bedtime:_home(): CFrame
	if self.at == "back" then
		local body = self.shelf.Mount:Body(self.user)
		if body then
			return body:Anchor("head").WorldCFrame * TURN(0, math.pi / 2, math.sin(self.time * 5) * 0.05)
		end
	elseif self.at == "bed" or self.at == "home" then
		return self.lies * CF(0, HIGH, 0) * TUCKED
	end
	return CF(self.x, self.shelf.Ground(self.x, self.z), self.z) * TURN(0, self.plan.turn, 0)
end

function Bedtime:_breathe(studs: number)
	local full, inside = Plan.breath(self.plan, self.shelf.Now())
	local stage, body = self.shelf.Stage, self.thing.model
	local nose = body:Anchor("mouth").WorldPosition
	if inside ~= self.inside then
		self.inside = inside
		body:Squash(if inside then -0.09 else 0.07)
		if not inside then
			stage.Sound:Voice(self.plan.line, "snore", { at = nose, body = if studs > 14 then 2 else 0 })
			stage.Fx:Burst("zzz", nose + V(0, studs * 0.3, 0), { size = 0.3 + studs * 0.05 })
		end
	end
	local size = studs * (0.06 + 0.3 * full)
	self.bubble.Size = V(size, size, size)
	self.bubble.Position = nose + V(0, -size * 0.2, 0) + self.thing.cframe.LookVector * size * 0.55
	self.bubble.Color = if inside then Color3.fromRGB(255, 226, 120) else Color3.fromRGB(190, 236, 255)
	return inside
end

function Bedtime:Step(dt: number)
	self.time += dt
	local time, thing = self.time, self.thing
	local size = self.shelf.ctx:Get("Big"):Size(self.key, Plan.NATURAL)
	local goal, t = self:_home(), (time - self.flown) / FLY
	if t < 1 then
		goal = self.from:Lerp(goal, Ease.outCubic(math.max(0, t))) + V(0, math.sin(t * math.pi) * 4, 0)
	end
	thing:Place(goal, thing:Grow(size))
	if not self.sleeps then
		self.sleeps = true
		thing.model:Do("sleep")
		thing.model:Mood("sleepy")
	end
	local inside = self:_breathe(thing.studs)

	-- One cannot walk through a house, asleep or not.
	local lies = size == Plan.NATURAL and (self.at == "road" or self.at == "home") and t >= 1
	if lies and not self.wall then
		self.wall = Walls.new(goal, { { -8, 8, 0, 14, -9, 9 } })
	elseif not lies and self.wall then
		self.wall:Destroy()
		self.wall = nil
	end
	if self.done and not self.blanket then
		self.blanket = self.shelf.Kit:Put("toon/task_blanket", self.lies)
		self.glad = time
	end
	if self.blanket then
		local down = Ease.outBack(math.min(1, (time - self.glad) / 0.7))
		self.blanket:PivotTo(self.lies * CF(0, HIGH + 26 * (1 - down), 5))
	end
	self:_queue(size)
	self:_show(dt, size, inside)
end

-- They tread on the spot; when the road is free they march off, one after the other.
function Bedtime:_queue(size: number)
	local free = size < Plan.NATURAL or self.at ~= "road"
	self.walked = math.clamp((self.walked or 0) + (if free then 1 else -2) / 60, 0, 12)
	for n, one in self.waits do
		local far = math.max(0, self.walked - n * 0.5) * 9
		local at = self.road * one.at * CF(0, 0, -far)
		local hop = math.abs(math.sin(self.time * (if free then 9 else 3) + n * 1.3))
			* (if free then 0.9 else 0.35)
		local y = self.shelf.Ground(at.X, at.Z)
		one.model:PivotTo(
			CF(at.X, y + hop, at.Z)
				* TURN(0, math.pi + math.sin(self.time * 1.1 + n) * (if free then 0 else 0.3), 0)
		)
	end
end

-- Only while it breathes in the hand slides, as mine should.
function Bedtime:_show(dt: number, size: number, inside: boolean)
	local down = self.at == "road" and size > 0
	local up = self.at == "bed" and size < Plan.NATURAL
	local near = (self.thing.cframe.Position - self.shelf.Mount:Place().Position).Magnitude < HINT
	if (down or up) and near and inside then
		self.ghost = self.ghost or Ghost.new(self.shelf.ctx)
		self.thing:Show(self.ghost, if up then 1 else -1)
	elseif self.ghost then
		self.ghost:Hide()
	end
	if self.ghost then
		self.ghost:Step(dt)
	end
	-- where to, while I carry it
	local mine = self.at == "back" and self.user == self.shelf.Me
	if mine and not self.unmark then
		self.unmark = self.shelf.ctx:Get("Hud"):Mark("task_bed", {
			icon = "moon",
			x = self.plan.bed.x,
			z = self.plan.bed.z,
			up = 20,
			order = 60,
		})
	elseif not mine and self.unmark then
		self.unmark()
		self.unmark = nil
	end
end

function Bedtime:Oops(_what: string)
	local stage, at = self.shelf.Stage, self.thing.cframe.Position
	stage.Sound:Play("bounce", { at = at, pitch = 1.3 })
	stage.Fx:Burst("poof", at, { size = 1 })
	stage.Buzz("light")
	self.thing.model:Squash(0.4)
end

function Bedtime:Feast(_stars: number)
	local at = self.lies.Position + V(0, 22, 0)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("hearts", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Bedtime:Destroy()
	if self.unmark then
		self.unmark()
	end
	if self.ghost then
		self.ghost:Destroy()
	end
	self:_clear()
	self.bubble:Destroy()
	for _, one in self.waits do
		self.shelf.Kit:Drop(one.model)
	end
end

return Bedtime

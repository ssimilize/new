--[[
	Through: the inside of a mouse hole that leads through (shared/Kinds/Through), only while I am in it. Fur, cloth or jelly all round,
	rolls that lean in with every breath, a heart one hears and feels, and light from the other side that grows with every hollow.

		local way = Through.new(shelf, place, now)      way:Show(now)      way:Step(dt)      way:Destroy()
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Tasks
local Config = require(Shared.Config)
local Hole = require(Shared.Kinds.Hole)
local Plan = require(Shared.Kinds.Through)
local Egg = require(script.Parent.Egg)
local Walls = require(script.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local L, W, T = Hole.LONG, Hole.WIDE, Hole.TALL
local PIECES = 4
-- what one hears when it leans in, and the light from the other side
local LOOK = {
	belly = { sound = "snore", pitch = 0.55, light = Color3.fromRGB(255, 190, 110) },
	lining = { sound = "rustle", pitch = 0.6, light = Color3.fromRGB(255, 150, 130) },
	straw = { sound = "gulp", pitch = 0.6, light = Color3.fromRGB(190, 255, 236) },
}

local Through = {}
Through.__index = Through

local function lamp(cframe: CFrame, colour: Color3, range: number, size: number): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch =
		"TaskLamp", true, false, false, false
	part.Material, part.Color, part.Shape = Enum.Material.Neon, colour, Enum.PartType.Ball
	part.Size, part.CFrame, part.CastShadow = V(size, size, size), cframe, false
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = colour, range, 1
	light.Parent = part
	part.Parent = workspace
	return part
end

function Through.new(shelf: any, place: any, now: any)
	local self =
		setmetatable({ shelf = shelf, place = place, now = now, kind = place.through }, Through) :: any
	local base = CF(place.x, Config.UNDER, place.z) * TURN(0, place.turn or 0, 0)
	self.base, self.look, self.things, self.rolls, self.lamps = base, LOOK[place.through], {}, {}, {}
	local kit, long = shelf.Kit, Plan.LONG
	local side = W / 2 - 3.5
	self.walls = Walls.new(base, {
		{ -W / 2, W / 2, -4, 0, -3, long },
		{ -W / 2, W / 2, T, T + 3, -3, long },
		{ -W / 2 - 3, -side, 0, T, -3, long },
		{ side, W / 2 + 3, 0, T, -3, long },
		{ -W / 2, W / 2, 0, T, -3, 2 },
		{ -W / 2, W / 2, 0, T, long - 2, long },
	})
	for n = 1, PIECES do
		local at = base * V(0, 0, (n - 0.5) * L)
		shelf.ctx:Get("Land"):Roof(`task_{place.id}_{n}`, {
			x = at.X,
			z = at.Z,
			r = L * 0.62,
			low = Config.UNDER - 1,
			high = Config.UNDER + T,
		})
		table.insert(self.things, kit:Put("toon/task_pass", base * CF(0, 0, (n - 1) * L)))
	end
	table.insert(self.things, kit:Put("toon/task_pass_end", base * CF(0, 0, 1)))
	table.insert(self.things, kit:Put("toon/task_pass_end", base * CF(0, 0, long + 1)))
	for n, fold in Plan.FOLDS do
		local z = (fold[1] + fold[2]) / 2
		self.rolls[n] = {
			z = z,
			left = kit:Put("toon/task_pass_fold", base * CF(-20, 0, z)),
			right = kit:Put("toon/task_pass_fold", base * CF(20, 0, z) * TURN(0, math.pi, 0)),
			lean = 0,
			-- thin, one at each end: whoever stands before a shut fold stays outside
			gates = Walls.new(base, {
				{ -W / 2, W / 2, 0, T, fold[1], fold[1] + 0.8 },
				{ -W / 2, W / 2, 0, T, fold[2] - 0.8, fold[2] },
			}),
		}
		table.insert(
			self.lamps,
			lamp(
				base * CF(if n % 2 == 0 then 7 else -7, T * 0.72, Plan.hollow(n - 1)),
				self.look.light,
				24,
				0.5
			)
		)
	end
	self.sun = lamp(base * CF(0, T * 0.45, long - 5), self.look.light, 46, 5)
	self.egg = Egg.new(shelf, place, base * CF(3, 0, Plan.END - 3))
	self.dark = shelf.Stage.Light:Push("task_hole", { exposure = -0.35, vignette = 0.4 }, 0.05)
	shelf.Stage.Sound:Play("pop", { pitch = 0.6 })
	shelf.Stage.Buzz("light")
	return self
end

function Through:Show(now: any)
	if now.tickled ~= self.now.tickled and self.shelf.Now() - now.tickled < Plan.TICKLE then
		self.shelf.Stage.Sound:Play("giggle", { pitch = if self.kind == "belly" then 0.55 else 1 })
		self.shelf.Stage.Buzz("medium")
	end
	self.now = now
end

-- Lub, dub. Everything in there goes with it.
function Through:_beat(time: number): number
	local t = time % Plan.BEAT
	for n, at in { 0, 0.27 } do
		local count = math.floor((time - at) / Plan.BEAT)
		if count ~= self["beat" .. n] then
			self["beat" .. n] = count
			self.shelf.Stage.Sound:Play(
				"thud",
				{ pitch = if n == 1 then 0.45 else 0.55, volume = if n == 1 then 0.8 else 0.5 }
			)
			if n == 1 then
				self.shelf.Stage.Buzz("light")
			end
		end
	end
	return math.exp(-t * 9) + 0.6 * math.exp(-((t - 0.27) % Plan.BEAT) * 9)
end

function Through:_squeeze(z: number)
	local time = self.shelf.Now()
	if time < (self.again or 0) then
		return
	end
	self.again = time + 0.4
	local mount, stage = self.shelf.Mount, self.shelf.Stage
	local way = self.base:VectorToWorldSpace(V(0, 0, if Plan.near(z) > z then 1 else -1))
	mount:Fling(9, way.X * 22, way.Z * 22)
	local body = mount:Body()
	if body then
		body:Squash(0.4)
	end
	local at = mount:Place().Position
	stage.Sound:Play("squeak", { at = at, pitch = 1.2 })
	stage.Fx:Burst("poof", at, { size = 0.8 })
	stage.Buzz("medium")
end

function Through:_find(dt: number)
	local lost, this = self.now.lost, self.shelf.ctx.Store:Get("session.Tasks.now")
	local kit = self.shelf.Kit
	if not self.item then
		self.item = kit:Put(lost.recipe, self.base * CF(lost.x, 0, lost.z), { scale = lost.scale })
		self.turn = 0
	end
	if this and this.found then
		if not self.found then
			self.found = true
			local at = self.shelf.Mount:Place().Position
			self.shelf.Stage.Sound:Play("star", { at = at })
			self.shelf.Stage.Fx:Burst("stars", at, { size = 1 })
			self.shelf.Stage.Buzz("light")
		end
		-- it rides along, over her head
		self.turn += dt * 2.4
		local at = self.shelf.Mount:Place().Position + V(0, 4.4 + 0.3 * math.sin(self.turn * 2), 0)
		self.item:PivotTo(CF(at) * TURN(0, self.turn, 0))
	else
		self.turn += dt
		self.item:PivotTo(
			self.base * CF(lost.x, 0.5 + 0.25 * math.sin(self.turn * 3), lost.z) * TURN(0, self.turn, 0.25)
		)
	end
end

function Through:Step(dt: number)
	local time = self.shelf.Now()
	local beat = self:_beat(time)
	if self.egg then
		self.egg:Step(dt)
	end
	local tickled = time - self.now.tickled < Plan.TICKLE
	local z = self.base:PointToObjectSpace(self.shelf.Mount:Place().Position).Z
	local mine = Plan.fold(z)
	local loud = false
	for n, roll in self.rolls do
		local goal = if tickled then 0 else Plan.lean(self.kind, n, time)
		loud = loud or goal > 0 and roll.lean == 0 and math.abs(roll.z - z) < 40
		roll.lean = if tickled then math.max(0, roll.lean - dt * 5) else goal
		local out = Plan.wide(roll.lean) + 6.5 - 0.25 * beat
		local shake = if tickled then math.sin(time * 26 + n) * 0.4 else 0
		roll.left:PivotTo(self.base * CF(-out + shake, 0, roll.z) * TURN(0, 0, -0.06 * roll.lean))
		roll.right:PivotTo(
			self.base * CF(out + shake, 0, roll.z) * TURN(0, math.pi, 0) * TURN(0, 0, -0.06 * roll.lean)
		)
		local shut = roll.lean > Plan.SHUT
		if shut and mine == n then
			self:_squeeze(z)
		end
		for _, gate in roll.gates.parts do
			gate.CanCollide = shut and mine ~= n
		end
	end
	if loud and time - (self.breathed or 0) > 1 then
		self.breathed = time
		self.shelf.Stage.Sound:Play(self.look.sound, { pitch = self.look.pitch, volume = 0.7 })
	end
	for _, one in self.lamps do
		one.PointLight.Brightness = 0.7 + 0.8 * beat
	end
	self.sun.PointLight.Brightness = 1.4 + 1.6 * math.clamp(z / Plan.LONG, 0, 1) + 0.5 * beat
	self:_find(dt)
end

function Through:Destroy()
	local kit = self.shelf.Kit
	for n = 1, PIECES do
		self.shelf.ctx:Get("Land"):Roof(`task_{self.place.id}_{n}`, nil)
	end
	for _, thing in self.things do
		kit:Drop(thing)
	end
	for _, roll in self.rolls do
		kit:Drop(roll.left)
		kit:Drop(roll.right)
		roll.gates:Destroy()
	end
	if self.egg then
		self.egg:Destroy()
	end
	if self.item then
		kit:Drop(self.item)
	end
	for _, one in self.lamps do
		one:Destroy()
	end
	self.sun:Destroy()
	self.walls:Destroy()
	self.dark:Release(0.8)
end

return Through

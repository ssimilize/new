--[[
	Wet run, as one sees it: chicks of chalk sit along a way that begins at the bath, the beak open to the sky, one small, one as large as a
	horse, one as large as a house. Splashes that have dried show where somebody has run. Whoever is wet has five drops going round the head,
	and leaves a wet track; each time a fifth of the water has gone, one of them falls. A chick that has drunk has the colour of the bath.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.WetRun)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local WATER = { ink = 0x3D7BFF, plush = 0xFF7FA8, jelly = 0x2FD9A6 }
local HIGH = 6 -- studs of the recipe
local SPLASHES = 7 -- dried ones between the bath and the first chick
local BLINK = 10 -- seconds before it is thirsty again it begins to tremble

local WetRun = {}
WetRun.__index = WetRun

local function disc(colour: Color3, wide: number, see: number): Part
	local part = Instance.new("Part")
	part.Name, part.Shape, part.Material = "TaskSplash", Enum.PartType.Cylinder, Enum.Material.SmoothPlastic
	part.Color, part.Transparency, part.CastShadow = colour, see, false
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Size = V(0.12, wide, wide)
	part.Parent = workspace
	return part
end

local function ball(colour: Color3): Part
	local part = disc(colour, 1, 0.1)
	part.Name, part.Shape = "TaskDrop", Enum.PartType.Ball
	part.Size = V(1, 1, 1)
	return part
end

function WetRun.new(shelf: any, place: any, state: any)
	local bx, bz, r, stuff = Plan.bath(place)
	local self = setmetatable({
		shelf = shelf,
		place = place,
		time = 0,
		chicks = {},
		marks = {},
		balls = {},
		shown = 0,
		track = 0,
		seen = {},
		colour = Color3.fromHex(string.format("%06X", WATER[stuff])),
		full = "toon/task_quenched_" .. stuff,
	}, WetRun) :: any
	shelf.Kit:Expect({ "toon/task_thirsty", self.full })
	-- the dried splashes: from the rim of the bath to the first chick, smaller and smaller
	local dx, dz = place.x - bx, place.z - bz
	local far = math.sqrt(dx * dx + dz * dz)
	for n = 1, SPLASHES do
		local at = r + 3 + (far - r - 9) * (n - 1) / (SPLASHES - 1)
		local side = (if n % 2 == 0 then 1 else -1) * 1.6
		local x, z = bx + dx / far * at + dz / far * side, bz + dz / far * at - dx / far * side
		local part = disc(self.colour, 4.6 - n * 0.35, 0.35)
		part.CFrame = CF(x, shelf.Ground(x, z) + 0.05, z) * TURN(0, 0, math.pi / 2)
		table.insert(self.marks, part)
	end
	self:Show(state)
	return self
end

function WetRun:_seat(n: number, chick: any)
	local at = V(chick.x, self.shelf.Ground(chick.x, chick.z), chick.z)
	self.chicks[n] = {
		size = chick.size,
		scale = Plan.TALL[chick.size + 1] / HIGH,
		at = CF(at) * TURN(0, chick.turn, 0),
		born = self.time,
		jump = -9,
		no = -9,
	}
end

-- The model it wears now: of chalk or full of water.
function WetRun:_wear(one: any, wet: boolean)
	if one.model and one.wet == wet then
		return
	end
	if one.model then
		self.shelf.Kit:Drop(one.model)
	end
	one.wet = wet
	one.model =
		self.shelf.Kit:Put(if wet then self.full else "toon/task_thirsty", one.at, { scale = one.scale })
end

function WetRun:_clear()
	for _, one in self.chicks do
		self.shelf.Kit:Drop(one.model)
	end
	self.chicks = {}
end

function WetRun:Show(state: any)
	local now, stage = state.now, self.shelf.Stage
	local fresh = self.seed ~= now.seed
	if fresh then
		self.seed = now.seed
		self:_clear()
		for n, chick in now.chicks do
			self:_seat(n, chick)
		end
	end
	self.now, self.done = now, state.till ~= false
	for n, one in self.chicks do
		local wet = now.wet[n] ~= false
		if wet and not one.wet and not fresh then
			one.jump = self.time
			stage.Sound:Play("gulp", { at = one.at.Position, pitch = 1.5 - one.size * 0.35 })
			stage.Fx:Burst(
				"stars",
				one.at.Position + V(0, HIGH * one.scale, 0),
				{ size = 1 + one.size * 1.5 }
			)
		elseif not wet and one.wet then
			stage.Fx:Burst("dust", one.at.Position + V(0, 2, 0), { size = 1 + one.size * 1.5 })
		end
		self:_wear(one, wet)
	end
	for user, shook in now.shook do
		if self.seen[user] == shook.at then
			continue
		end
		self.seen[user] = shook.at
		if not fresh and self.shelf.Now() - shook.at < 3 then
			self:_shake(user, shook)
		end
	end
end

function WetRun:_shake(user: string, shook: any)
	local stage = self.shelf.Stage
	local at = V(shook.x, self.shelf.Ground(shook.x, shook.z), shook.z)
	local wide = Plan.reach(shook.size)
	stage.Fx:Burst("splash", at + V(0, wide * 0.35, 0), { colour = self.colour, size = wide / 6 })
	stage.Fx:Burst("splat", at + V(0, 0.3, 0), { colour = self.colour, size = wide / 6 })
	stage.Sound:Play("splash", { at = at, pitch = 1.35 - shook.size * 0.25 })
	if user == "u" .. self.shelf.Me then
		stage.Buzz(if shook.n then "medium" else "light")
	end
	local wrong = shook.no and self.chicks[shook.no]
	if wrong then
		wrong.no = self.time
		stage.Sound:Play("bounce", { at = wrong.at.Position, pitch = 0.7 })
	end
end

-- The drops round my head: as many as the server says there are.
function WetRun:_drops(dt: number)
	local want = if self.done then 0 else self.now.drops["u" .. self.shelf.Me] or 0
	local at = self.shelf.Mount:Place()
	local studs = Plan.TALL[self.shelf.Size() + 1] or 60
	local base = at.Position
	while #self.balls < want do
		table.insert(self.balls, ball(self.colour))
	end
	while #self.balls > want do
		local last = table.remove(self.balls)
		self.shelf.Stage.Fx:Burst("splash", last.Position, { colour = self.colour, size = 0.8 })
		self.shelf.Stage.Sound:Play("drop", { at = last.Position, pitch = 1.3, volume = 0.6 })
		last:Destroy()
	end
	if want == 0 then
		return
	end
	local wide, round = 0.7 + studs * 0.05, 1.6 + studs * 0.42
	for n, part in self.balls do
		local a = self.time * 1.9 + n / want * math.pi * 2
		part.Size = V(wide, wide, wide) * (1 + 0.12 * math.sin(self.time * 6 + n))
		part.CFrame = CF(
			base
				+ V(
					math.sin(a) * round,
					studs * 1.45 + 1.6 + math.sin(self.time * 3 + n * 2) * 0.3,
					math.cos(a) * round
				)
		)
	end
	self.track += (base - (self.last or base)).Magnitude
	self.last = base
	if self.track > 9 + studs * 0.4 then
		self.track = 0
		self.shelf.Stage.Fx:Burst(
			"splat",
			V(base.X, self.shelf.Ground(base.X, base.Z) + 0.2, base.Z),
			{ colour = self.colour, size = 0.35 + studs * 0.04 }
		)
	end
end

function WetRun:Step(dt: number)
	self.time += dt
	local time, now = self.time, self.shelf.Now()
	local me = self.shelf.Mount:Place().Position
	local mine = (self.now.drops["u" .. self.shelf.Me] or 0) > 0
	for n, one in self.chicks do
		local at, high = one.at, HIGH * one.scale
		at *= CF(0, (Ease.outBack(math.min(1, (time - one.born) / 0.5)) - 1) * high, 0)
		local leaps = time - one.jump
		if leaps < 0.7 then
			at *= CF(0, math.sin(leaps / 0.7 * math.pi) * high * 0.6, 0) * TURN(
				0,
				Ease.outCubic(leaps / 0.7) * math.pi * 2,
				0
			)
		elseif self.done then
			at *= CF(0, math.abs(math.sin(time * 6 + n)) * high * 0.3, 0)
		elseif one.wet then
			local left = self.now.wet[n] - now
			at *= if left < BLINK
				then TURN(0, 0, math.sin(time * 26) * 0.05) -- it dries
				else TURN(0, 0, math.sin(time * 2.4 + n) * 0.09)
		else
			-- gulp, gulp: it asks for water, and quicker when somebody wet is near
			local near = mine and ((one.at.Position - me) * V(1, 0, 1)).Magnitude < 40
			local beat = math.max(0, math.sin(time * (if near then 9 else 3) + n * 1.7))
			at *= CF(0, beat * high * (if near then 0.1 else 0.03), 0) * TURN(-0.08 * beat, 0, 0)
		end
		local shakes = time - one.no
		if shakes < 0.7 then
			at *= TURN(0, math.sin(shakes * 28) * 0.35 * (1 - shakes / 0.7), 0)
		end
		one.model:PivotTo(at)
	end
	self:_drops(dt)
end

function WetRun:Oops(what: string)
	if what == "dry" then
		local shelf, at = self.shelf, self.shelf.Mount:Place().Position
		local body = shelf.Mount:Body()
		if body then
			body:Do("shake", {})
		end
		shelf.Stage.Fx:Burst("dust", at, { size = 1.5 })
		shelf.Stage.Sound:Play("puff", { at = at })
	end
end

function WetRun:Feast(stars: number)
	local stage, at = self.shelf.Stage, self.shelf.Mount:Place().Position
	stage.Moment("bullseye", at + V(0, 8, 0))
	stage.Sound:Play("cheer", { at = at, volume = 0.7 })
	stage.Buzz("medium")
	if stars > 0 then
		stage.Fx:Confetti()
	end
end

function WetRun:Destroy()
	self:_clear()
	for _, list in { self.marks, self.balls } do
		for _, part in list do
			part:Destroy()
		end
	end
end

return WetRun

--[[
	Footprint trail, as one sees it: a warm print glows in the grass, as large as the foot that made it, and its toes point on. Stood in with
	the same body it rings, small steps run off towards the next one, and far away a column of light goes up.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Tasks
local Plan = require(Shared.Kinds.Trail)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local STEPS, APART = 9, 9 -- small steps that run off, and studs between two of them
local COLUMN = 90 -- studs high

local Trail = {}
Trail.__index = Trail

function Trail.new(shelf: any, place: any, state: any)
	local self =
		setmetatable({ shelf = shelf, place = place, time = 0, prints = {}, steps = {} }, Trail) :: any
	local column = Instance.new("Part")
	column.Name, column.Shape, column.Material = "TrailLight", Enum.PartType.Cylinder, Enum.Material.Neon
	column.Color, column.Transparency = Color3.fromRGB(255, 214, 110), 0.6
	column.Anchored, column.CanCollide, column.CanQuery, column.CanTouch = true, false, false, false
	column.CastShadow, column.Parent = false, workspace
	self.column = column
	self:Show(state)
	return self
end

function Trail:_flat(print: any): CFrame
	local ground = self.shelf.Ground
	local wide = Plan.wide(print.size)
	local top = ground(print.x, print.z)
	for _, off in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		top = math.max(top, ground(print.x + off[1] * wide * 0.4, print.z + off[2] * wide * 0.4))
	end
	return CF(print.x, top + 0.05, print.z) * TURN(0, print.turn, 0)
end

function Trail:_put(n: number)
	local print = self.plan.prints[n]
	if print and not self.prints[n] then
		local at, scale = self:_flat(print), Plan.wide(print.size) / 10
		self.prints[n] = {
			at = at,
			scale = scale,
			paw = self.shelf.Kit:Put("toon/task_paw", at, { scale = scale, shadow = false }),
			glow = self.shelf.Kit:Put("toon/task_pawglow", at, { scale = scale, shadow = false }),
		}
	end
end

function Trail:_drop(n: number)
	local one = self.prints[n]
	self.shelf.Kit:Drop(one.paw)
	self.shelf.Kit:Drop(one.glow)
	self.prints[n] = nil
end

function Trail:_sweep()
	for _, step in self.steps do
		if step.model then -- the last of them may not have been trodden yet
			self.shelf.Kit:Drop(step.model)
		end
	end
	self.steps = {}
end

function Trail:_clear()
	for n in self.prints do
		self:_drop(n)
	end
	self:_sweep()
end

function Trail:Show(state: any)
	local now = state.now
	if self.seed ~= state.seed then
		self:_clear()
		self.seed, self.plan, self.n = state.seed, Plan.make(now.seed, self.place), nil
	end
	if self.n and now.n > self.n then
		self:_opened(self.n)
	end
	if self.n ~= now.n then
		self.n, self.since = now.n, self.time
		self:_put(now.n)
		for n in self.prints do
			if n < now.n - 1 then
				self:_drop(n)
			end
		end
	end
	self.done = state.till ~= false
end

-- Somebody stood in print n: it rings, and small steps run off to where its toes point.
function Trail:_opened(n: number)
	local one = self.prints[n]
	if not one then
		return
	end
	local stage = self.shelf.Stage
	stage.Sound:Play("pick", { at = one.at.Position, pitch = 0.8 + n * 0.07 })
	stage.Fx:Burst("stars", one.at.Position + V(0, 2, 0), { size = 0.8 + one.scale })
	stage.Buzz("light")
	one.opened = self.time
	self:_sweep()
	local scale = math.max(0.16, one.scale * 0.35)
	local apart = math.max(APART, one.scale * 7)
	for i = 1, STEPS do
		local side = if i % 2 == 0 then 1 else -1
		local at = one.at * V(side * scale * 4, 0, one.scale * 8 + i * apart)
		self.steps[i] = {
			at = CF(at.X, self.shelf.Ground(at.X, at.Z) + 0.1, at.Z) * one.at.Rotation,
			from = self.time + i * 0.16,
			scale = scale,
		}
	end
end

function Trail:Step(dt: number)
	self.time += dt
	local time = self.time
	for n, one in self.prints do
		-- it breathes light; one that has been opened goes out
		local up = if n == self.n and not self.done then 0.06 + 0.1 * math.sin(time * 2.6) else -0.4
		one.glow:PivotTo(one.at * CF(0, up, 0))
	end
	for _, step in self.steps do
		if not step.model and time >= step.from then
			step.model =
				self.shelf.Kit:Put("toon/task_pawglow", step.at, { scale = step.scale, shadow = false })
			self.shelf.Stage.Sound:Play("pop", { at = step.at.Position, pitch = 1.8, volume = 0.3 })
		end
	end
	local print = self.plan.prints[self.n]
	local me = self.shelf.Mount:Place().Position
	local far = math.sqrt((me.X - print.x) ^ 2 + (me.Z - print.z) ^ 2)
	-- the column shows from afar and is gone when one stands before the print: then its size has to be read
	local seen = if self.done then 0 else math.clamp((far - 40) / 60, 0, 1) * math.min(1, time - self.since)
	local wide = 2 + Plan.wide(print.size) * 0.25
	self.column.Size = V(COLUMN, wide, wide)
	self.column.CFrame = CF(print.x, self.shelf.Ground(print.x, print.z) + COLUMN / 2, print.z)
		* TURN(0, 0, math.pi / 2)
	self.column.Transparency = 1 - 0.4 * seen * (0.8 + 0.2 * math.sin(time * 2))
	-- in the wrong body it tickles
	local mine = self.shelf.Size()
	if far < Plan.wide(print.size) * 0.5 + 3 and mine ~= print.size and not self.done then
		if time - (self.told or -9) > 2.5 then
			self.told = time
			local body = self.shelf.Mount:Body()
			if body then
				body:Do(if mine > print.size then "peek" else "sneeze")
			end
			self.shelf.Stage.Sound:Play(
				"bounce",
				{ at = me, pitch = 0.8 + Big.SIZES[print.size + 1].studs * 0.004 }
			)
		end
	end
end

function Trail:Feast(_stars: number)
	local last = self.plan.prints[self.n]
	local at = V(last.x, self.shelf.Ground(last.x, last.z) + 8, last.z)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("confetti", at, { size = 3 })
	self.shelf.Stage.Buzz("medium")
end

function Trail:Destroy()
	self:_clear()
	self.column:Destroy()
end

return Trail

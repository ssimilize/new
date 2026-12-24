--[[
	The footprint pond, as one sees it: a round of soft ground. Whoever stamps on it leaves a paw as large as she is just now. It stays, on every
	server; water rises in it, and one day two eyes look out of it. They like nobody who is large and wobbles. A kitten that sits
	still sees rings come nearer and nearer.
	What is in the ground is mine alone: P.ponds. Rules: shared/Kinds/Pond.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ease = require(ReplicatedStorage.Packages.Ease)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Pond)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local MUD = 0.34 -- studs of the soft ground over the grass
local PRINT = 10 -- studs of the recipes at scale 1
local OLD = 0.55 -- a print somebody left long ago, as a sign: dry, small, at the edge

local Pond = {}
Pond.__index = Pond

function Pond.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable(
		{ shelf = shelf, place = place, frame = frame, time = 0, still = 0, rings = 0 },
		Pond
	) :: any
	self.mud = shelf.Kit:Put("toon/task_mud", frame)
	self.old = shelf.Kit:Put("toon/task_pondprint", frame * CF(11, MUD, 9) * TURN(0, 0.5, 0), { scale = OLD })
	self:Show(state)
	return self
end

function Pond:Show(state: any)
	self.done = state.till ~= false
end

function Pond:_row(): any
	local ponds = self.shelf.ctx.Store:Get("profile.Tasks.ponds")
	return ponds and ponds[self.place.id]
end

function Pond:_strip()
	for _, name in { "print", "water", "eyes" } do
		if self[name] then
			self.shelf.Kit:Drop(self[name])
			self[name] = nil
		end
	end
	self.size = nil
end

-- A new print goes into the ground with a smack.
function Pond:_stamp(size: number, mine: boolean)
	self:_strip()
	local shelf, scale = self.shelf, Plan.wide(size) / PRINT
	self.size, self.scale, self.born = size, scale, if mine then self.time else -9
	self.print = shelf.Kit:Put("toon/task_pondprint", self.frame * CF(0, MUD, 0), { scale = scale })
	self.water = shelf.Kit:Put("toon/task_pondwater", self.frame, { scale = scale })
	self.level = 0
	if mine then
		local at, stage = self.frame.Position, shelf.Stage
		stage.Sound:Play("splat", { at = at, pitch = 1.3 - size * 0.25 })
		stage.Fx:Burst(
			"splat",
			at + V(0, 1, 0),
			{ size = 1 + size * 1.2, colour = Color3.fromRGB(140, 92, 60) }
		)
		stage.Fx:Wave(at, { size = 1 + size * 1.5 })
		stage.Camera:Shake(0.1 + size * 0.12)
		stage.Buzz(if size > 1 then "medium" else "light")
		local body = shelf.Mount:Body()
		if body then
			body:Squash(0.35)
		end
	end
end

function Pond:_rings(every: number, size: number, dt: number)
	self.rings -= dt
	if self.rings <= 0 then
		self.rings = every
		self.shelf.Stage.Fx:Burst("ring", self.frame * V(0, 0.8, -1.4 * self.scale), { size = size })
	end
end

-- Whether somebody looks out, and how far.
function Pond:_lives(dt: number)
	local shelf, scale = self.shelf, self.scale
	local at, me = self.frame.Position, shelf.Mount:Place().Position
	local far = ((me - at) * V(1, 0, 1)).Magnitude
	local near = far < Plan.wide(self.size) / 2 + Plan.SIT
	local moved = self.was and (me - self.was).Magnitude > Plan.MOVED * dt / 0.2 + 0.02
	self.was = me
	if near and shelf.Size() > 0 then
		self.dives, self.still = self.time + Plan.DIVES, 0
	elseif not near or moved or self.time < (self.dives or 0) then
		self.still = 0
	else
		self.still += dt
	end
	if not self.eyes then
		self.eyes = shelf.Kit:Put("toon/task_peek", self.frame, { scale = 0.4 + scale * 0.62 })
		self.up = 0
	end
	local share = math.min(1, self.still / Plan.STILL)
	local want = if self.time < (self.dives or 0) then 0 else 0.45 + 0.75 * share
	self.up += (want - self.up) * math.min(1, dt * (if want < self.up then 14 else 2.5))
	local look = math.atan2(me.X - at.X, me.Z - at.Z)
	local tall = 2.4 * (0.4 + scale * 0.62)
	self.eyes:PivotTo(
		CF(at + self.frame:VectorToWorldSpace(V(0, 0, -1.4 * scale)))
			* CF(0, MUD + (self.up - 0.62) * tall + math.sin(self.time * 1.7) * 0.12, 0)
			* TURN(0, look + math.sin(self.time * 0.7) * 0.5 * (1 - share), 0)
	)
	self:_rings(1.5 - 1.1 * share, scale * (0.8 + share), dt)
	if share > 0 and self.still - dt <= 0 then
		shelf.Stage.Sound:Play("bubble", { at = at, pitch = 1.2 })
	end
end

function Pond:Step(dt: number)
	self.time += dt
	local row = self:_row()
	if not row then
		if self.size then
			self:_strip()
		end
		return
	end
	if row.size ~= self.size then
		self:_stamp(row.size, self.asked ~= nil and self.time - self.asked < 3)
	end
	local press = math.min(1, (self.time - self.born) / 0.25)
	self.print:PivotTo(self.frame * CF(0, MUD - 0.5 * self.scale * (1 - Ease.outBack(press)), 0))
	local full = row.full / 10
	self.level += (full - self.level) * math.min(1, dt * 0.8)
	local bob = math.sin(self.time * 1.3) * 0.02
	self.water:PivotTo(self.frame * CF(0, MUD + (-0.25 + 0.6 * self.level + bob) * self.scale, 0))
	if full >= 1 then
		self:_lives(dt)
	elseif full > 0 then
		self:_rings(5, self.scale * 0.6, dt)
	end
end

-- ─── The shelf asks ──────────────────────────────────────────────────────────────────

function Pond:Prompt(): string?
	local row, size = self:_row(), self.shelf.Size()
	if row and (size == 0 or size == row.size or row.full >= 10) then
		return nil
	end
	return "paw"
end

function Pond:Ask()
	self.asked = self.time
	self.shelf.Begin(self.place.id)
end

function Pond:Oops(what: string)
	local stage, at = self.shelf.Stage, self.frame.Position + V(0, 1, 0)
	if what == "dot" then
		stage.Sound:Play("tap", { at = at, pitch = 1.8 })
		stage.Fx:Burst("splat", self.shelf.Mount:Place().Position, { size = 0.4 })
		return
	end
	stage.Sound:Play("splash", { at = at, pitch = 1 })
	stage.Fx:Burst("splash", at, { size = 1.4 + self.shelf.Size() })
	stage.Buzz("light")
end

function Pond:Feast(stars: number)
	local at = self.frame.Position + V(0, 5, 0)
	self.shelf.Stage.Fx:Burst("splash", at, { size = 3 })
	self.shelf.Stage.Sound:Play("splash", { at = at, pitch = 1.2 })
	self.shelf.Stage.Moment("bullseye", at)
	if stars > 0 then
		self.shelf.Stage.Fx:Confetti()
	end
	self.shelf.Stage.Buzz("medium")
end

function Pond:Destroy()
	self:_strip()
	self.shelf.Kit:Drop(self.mud)
	self.shelf.Kit:Drop(self.old)
end

return Pond

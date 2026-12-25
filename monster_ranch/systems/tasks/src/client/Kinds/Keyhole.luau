--[[
	Through the keyhole, as one sees it: a cottage that gapes, a door for kittens, and a mouse who stands before a wardrobe that will never
	fit through it. Inside, a pale idea of every thing shows where it belongs. No prompt: one slides things and runs.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Shared = ReplicatedStorage.Systems.Tasks
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Keyhole)
local Ghost = require(script.Parent.Parent.Ghost)
local Thing = require(script.Parent.Parent.Thing)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local FLY = 0.45 -- seconds
local HINT = 60 -- studs from which the white hand shows how
local SEEN = 120 -- studs from which the ideas breathe

local Keyhole = {}
Keyhole.__index = Keyhole

-- The floor lies on the highest spot the house stands on: no meadow in the parlour.
local function level(shelf: any, place: any): number
	local high = shelf.Ground(place.x, place.z)
	for right = -24, 24, 6 do
		for ahead = -21, 21, 6 do
			high = math.max(high, shelf.Ground(Fit.out(place, right, ahead)))
		end
	end
	return high + 0.2
end

function Keyhole.new(shelf: any, place: any, state: any)
	local frame = CF(place.x, level(shelf, place), place.z) * TURN(0, place.turn or 0, 0)
	local self = setmetatable(
		{ shelf = shelf, place = place, frame = frame, time = 0, glad = -100, rows = {} },
		Keyhole
	) :: any
	self.den = shelf.Kit:Put("toon/task_den", frame)
	self.mouse = shelf.Kit:Put("toon/task_guest", frame)
	self.stand = frame * CF(7, 0, Plan.DEEP / 2 + 8)
	shelf.ctx:Get("Land"):Roof("task_" .. place.id, {
		x = place.x,
		z = place.z,
		r = 30, -- as far as the corners
		low = frame.Y - 1,
		high = frame.Y + Plan.TALL,
	})
	local lamp = Instance.new("Part")
	lamp.Name, lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.Transparency =
		"DenLamp", true, false, false, 1
	lamp.Size, lamp.CFrame = V(1, 1, 1), frame * CF(0, 14, 0)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 214, 150), 40, 1.6
	light.Parent, lamp.Parent = lamp, workspace
	self.lamp = lamp
	local x, z, wall = Plan.WIDE / 2, Plan.DEEP / 2, 2.4
	self.walls = Walls.new(frame, {
		{ -x - wall, x + wall, -4, 0.15, -z - wall, z + wall },
		{ -2.6, 2.6, -4, 0, z + wall, z + wall + 3 }, -- the doorstep
		{ -x - wall, x + wall, Plan.TALL, Plan.TALL + 14, -z - wall, z + wall },
		{ -x - wall, -x, 0, Plan.TALL, -z - wall, z + wall },
		{ x, x + wall, 0, Plan.TALL, -z - wall, z + wall },
		{ -x, x, 0, Plan.TALL, -z - wall, -z },
		{ -x, -Plan.DOOR / 2, 0, Plan.TALL, z, z + wall },
		{ Plan.DOOR / 2, x, 0, Plan.TALL, z, z + wall },
		{ -Plan.DOOR / 2, Plan.DOOR / 2, Plan.DOOR, Plan.TALL, z, z + wall },
	})
	self:Show(state)
	return self
end

function Keyhole:_floor(right: number, ahead: number, turn: number): CFrame
	if Plan.inside(right, ahead) then
		return self.frame * CF(right, 0.15, ahead) * TURN(0, turn, 0)
	end
	local x, z = Fit.out(self.place, right, ahead)
	return CF(x, self.shelf.Ground(x, z), z) * TURN(0, (self.place.turn or 0) + turn, 0)
end

function Keyhole:_clear()
	for _, row in self.rows do
		row.thing:Destroy()
		if row.idea then
			row.idea:Destroy()
		end
	end
	self.rows = {}
end

function Keyhole:Show(state: any)
	if self.seed ~= state.seed then
		self.seed = state.seed
		self:_clear()
		for n, plan in Plan.make(state.now.seed).things do
			local now = state.now.things["a" .. n]
			local row = {
				plan = plan,
				thing = Thing.new(self.shelf, plan.recipe, plan.high, now.key, plan.natural),
				idea = Thing.new(self.shelf, plan.recipe, plan.high),
				spot = self:_floor(plan.spot[1], plan.spot[2], plan.spot[3]),
				out = self:_floor(plan.out[1], plan.out[2], plan.out[3]),
				big = plan.natural,
				flown = -100,
			} :: any
			row.idea:Place(row.spot, Big.SIZES[plan.natural + 1].studs)
			self.rows[n] = row
		end
	end
	for n, row in self.rows do
		local now = state.now.things["a" .. n]
		if row.at and row.at ~= now.at and row.thing.cframe then
			self:_went(row, now.at)
		end
		row.at, row.user, row.x, row.z, row.key = now.at, now.user, now.x, now.z, now.key
	end
	self.done = state.till ~= false
end

-- It has just hopped onto a back, off again, or home.
function Keyhole:_went(row: any, at: string)
	local stage, spot = self.shelf.Stage, row.thing.cframe.Position
	row.from, row.flown = row.thing.cframe, self.time
	if at == "back" then
		stage.Sound:Play("pick", { at = spot, pitch = 1.2 })
		stage.Buzz("light")
	elseif at == "in" then
		stage.Sound:Play("pop", { at = spot, pitch = 1.3 })
		stage.Fx:Burst("poof", row.spot.Position, { size = 0.7 })
	elseif at == "done" then
		stage.Sound:Play("cheer", { at = spot })
		stage.Fx:Burst("stars", row.spot.Position + V(0, 6, 0), { size = 2 })
	end
end

function Keyhole:_home(row: any): CFrame
	if row.at == "back" then
		local body = self.shelf.Mount:Body(row.user)
		if body then
			local sway = math.sin(self.time * 9) * 0.09
			return body:Anchor("back").WorldCFrame * TURN(0, 0, sway)
		end
	elseif row.at == "in" or row.at == "done" then
		return row.spot
	end
	local x, z = row.x, row.z
	return CF(x, self.shelf.Ground(x, z), z) * row.out.Rotation
end

function Keyhole:Step(dt: number)
	self.time += dt
	local sizes = self.shelf.ctx:Get("Big")
	local carried = nil
	-- the ideas breathe ten times a second, and only for whoever stands near
	self.veil = (self.veil or 0) - dt
	local veils = self.veil <= 0
		and (self.shelf.Mount:Place().Position - self.stand.Position).Magnitude < SEEN
	if veils then
		self.veil = 0.1
	end
	for _, row in self.rows do
		local size = sizes:Size(row.key, row.plan.natural)
		row.big = size
		local studs = row.thing:Grow(size)
		local goal, t = self:_home(row), (self.time - row.flown) / FLY
		if t < 1 then
			goal = row.from:Lerp(goal, t) + V(0, math.sin(t * math.pi) * 3, 0)
		end
		row.thing:Place(goal, studs)
		if veils then
			row.idea:Veil(if row.at == "done" then 1 else 0.7 + 0.14 * math.sin(self.time * 3))
		end
		if row.at == "back" then
			carried = row
		end
	end
	self:_mouse(carried, dt)
	self:_show(dt)
end

-- She wrings her hands at the thing; runs ahead through the door when somebody carries it; sits on it when it stands.
function Keyhole:_mouse(carried: any, dt: number)
	local time = self.time
	local goal, hop, roll = self.stand, 0, 0
	if self.done then
		local row = self.rows[1]
		local bounce = math.abs(math.sin(time * 4)) * (if time - self.glad < 6 then 3 else 0.2)
		goal = row.spot * CF(0, Big.SIZES[row.plan.natural + 1].studs * 0.55 + bounce, 1.5)
	elseif carried then
		hop = math.abs(math.sin(time * 9)) * 0.8
		goal = carried.spot * CF(4, 0, 4)
	else
		roll = math.sin(time * 7) * 0.08
		goal = self.stand * TURN(0, math.sin(time * 0.7) * 0.7, 0)
	end
	local at = self.seen or goal
	local way = goal.Position - at.Position
	local most = 18 * dt
	if way.Magnitude > most and way.Magnitude < 80 then
		local flat = V(way.X, 0, way.Z)
		local next = at.Position + way.Unit * most
		self.seen = if flat.Magnitude > 0.1 then CFrame.lookAt(next, next - flat) else goal.Rotation + next
	else
		self.seen = goal
	end
	self.mouse:PivotTo(self.seen * CF(0, hop, 0) * TURN(0, 0, roll))
end

-- The hand slides down on what is too big, and up on what stands in its place.
function Keyhole:_show(dt: number)
	local me, best = self.shelf.Mount:Place().Position, nil
	if not self.done then
		for _, row in self.rows do
			local down = row.at == "out" and row.big > 0
			local up = row.at == "in" and row.big < row.plan.natural
			if (down or up) and (row.thing.cframe.Position - me).Magnitude < HINT then
				best = { row = row, sign = if down then -1 else 1 }
				break
			end
		end
	end
	if best then
		self.ghost = self.ghost or Ghost.new(self.shelf.ctx)
		best.row.thing:Show(self.ghost, best.sign)
	elseif self.ghost then
		self.ghost:Hide()
	end
	if self.ghost then
		self.ghost:Step(dt)
	end
end

-- Too large in there: out through the door like a cork.
function Keyhole:Oops(_what: string)
	local stage, door = self.shelf.Stage, (self.frame * CF(0, 3, Plan.DEEP / 2 + 3)).Position
	stage.Sound:Play("pop", { at = door, pitch = 0.6 })
	stage.Sound:Play("bounce", { at = door })
	stage.Fx:Burst("poof", door, { size = 4 })
	stage.Camera:Shake(0.3)
	stage.Buzz("medium")
	local body = self.shelf.Mount:Body()
	if body then
		body:Squash(-0.35)
	end
end

function Keyhole:Feast(_stars: number)
	self.glad = self.time
	local stage, at = self.shelf.Stage, self.rows[1].spot.Position + V(0, 8, 0)
	stage.Moment("bullseye", at)
	stage.Fx:Burst("hearts", at, { size = 2 })
	stage.Sound:Play("giggle", { at = at, pitch = 1.5 })
	stage.Buzz("medium")
end

function Keyhole:Destroy()
	self:_clear()
	if self.ghost then
		self.ghost:Destroy()
	end
	self.shelf.ctx:Get("Land"):Roof("task_" .. self.place.id, nil)
	self.shelf.Kit:Drop(self.den)
	self.shelf.Kit:Drop(self.mouse)
	self.lamp:Destroy()
	self.walls:Destroy()
end

return Keyhole

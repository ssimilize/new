--[[
	Mouse hole, as one sees it: a round black hole with a light that blinks in it. Below, only while I am in it, a burrow of three rooms;
	what shuts the way has a face or a hunger, and gives way when its size is right. A place with `through` has another inside: ../Through.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Tasks
local Config = require(Shared.Config)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Hole)
local Egg = require(script.Parent.Parent.Egg)
local Ghost = require(script.Parent.Parent.Ghost)
local Insides = require(script.Parent.Parent.Insides)
local Slide = require(script.Parent.Parent.Slide)
local Thing = require(script.Parent.Parent.Thing)
local Through = require(script.Parent.Parent.Through)
local Walls = require(script.Parent.Parent.Walls)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local L, W, T, D = Plan.LONG, Plan.WIDE, Plan.TALL, Plan.DOOR
local GLOW = { Color3.fromRGB(255, 206, 120), Color3.fromRGB(150, 230, 255), Color3.fromRGB(255, 160, 200) }
local THROWN: { [string]: any } =
	{ belly = { "sneeze", 0.55 }, lining = { "pop", 0.7 }, straw = { "burp", 0.9 } }
local HINT = 26 -- studs from which the white hand shows how

local Hole = {}
Hole.__index = Hole

local function lamp(cframe: CFrame, colour: Color3, range: number): any
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch =
		"TaskLamp", true, false, false, false
	part.Material, part.Color, part.Shape = Enum.Material.Neon, colour, Enum.PartType.Ball
	part.Size, part.CFrame, part.CastShadow = V(0.7, 0.7, 0.7), cframe, false
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = colour, range, 1.5
	light.Parent = part
	part.Parent = workspace
	return part
end

function Hole.new(shelf: any, place: any, state: any)
	local self = setmetatable({ shelf = shelf, place = place, time = 0, things = {} }, Hole) :: any
	self.frame = CF(place.x, shelf.Ground(place.x, place.z), place.z) * TURN(0, place.turn or 0, 0)
	self.hill = shelf.Kit:Put("toon/task_hole", self.frame)
	self.blink = lamp(self.frame * CF(0, 2.6, 5.1), GLOW[1], 12)
	self:Show(state)
	return self
end

function Hole:Show(state: any)
	self.now = state.now
	if self.place.through then
		if self.way then
			self.way:Show(state.now)
		end
		return
	end
	if self.seed ~= state.seed then
		self.seed, self.plan = state.seed, Plan.make(state.now.seed)
		if self.rooms then
			self:_leave()
		end
	end
	for n, room in self.rooms or {} do
		local open = state.now.rooms["r" .. n].open
		if open and not room.open then
			self:_open(room)
		end
		room.open = open
	end
end

-- ─── Below ───────────────────────────────────────────────────────────────────────────

function Hole:_enter()
	local shelf, plan = self.shelf, self.plan
	local base = CF(self.place.x, Config.UNDER, self.place.z) * TURN(0, self.place.turn or 0, 0)
	self.base, self.rooms, self.extra = base, {}, {}
	local boxes = {
		{ -W / 2 - 3, W / 2 + 3, -4, 0, -3, L * 3 + 14 },
		{ -W / 2 - 3, W / 2 + 3, T, T + 3, -3, L * 3 + 14 },
		{ -W / 2 - 3, -W / 2 + 1.5, 0, T, -3, L * 3 + 14 },
		{ W / 2 - 1.5, W / 2 + 3, 0, T, -3, L * 3 + 14 },
		{ -W / 2, W / 2, 0, T, -3, 0 },
		{ -W / 2, W / 2, 0, T, L * 3 + 11, L * 3 + 14 },
	}
	for n = 1, Plan.ROOMS do
		local z = Plan.gate(n)
		table.insert(boxes, { -W / 2, -D / 2, 0, T, z - 0.8, z + 0.8 })
		table.insert(boxes, { D / 2, W / 2, 0, T, z - 0.8, z + 0.8 })
		table.insert(boxes, { -D / 2, D / 2, D, T, z - 0.8, z + 0.8 })
	end
	self.walls = Walls.new(base, boxes)
	for n = 1, Plan.ROOMS + 1 do
		local at = base * V(0, 0, (n - 0.5) * L)
		shelf.ctx:Get("Land"):Roof(`task_{self.place.id}_{n}`, {
			x = at.X,
			z = at.Z,
			r = L * 0.62,
			low = Config.UNDER - 1,
			high = Config.UNDER + T,
		})
	end
	local inside = self.place.inside or "dig"
	local look = Insides.LOOK[inside]
	self.joke = Insides.new(shelf, inside, base, Plan.ROOMS)
	table.insert(self.extra, shelf.Kit:Put(look.wall, base))
	table.insert(self.extra, shelf.Kit:Put(look.room, Insides.at(base, Plan.ROOMS + 1)))
	self.lamps = { lamp(base * CF(0, T - 3, L * 3 + 7), Color3.fromRGB(255, 250, 220), 34) }
	for n, row in plan.rooms do
		local z = (n - 1) * L
		table.insert(self.extra, shelf.Kit:Put(look.room, Insides.at(base, n)))
		table.insert(self.extra, shelf.Kit:Put(look.wall, base * CF(0, 0, z + L)))
		table.insert(
			self.lamps,
			lamp(base * CF(row.side * -7, T * 0.62, z + L * 0.45), GLOW[(plan.glow + n) % 3 + 1], 30)
		)
		local now = self.now.rooms["r" .. n]
		local own = look.things[row.kind] or row.key -- a thing of the house, or what is stuck everywhere
		local room = {
			kind = row.kind,
			key = now.key,
			natural = row.key.natural,
			wants = row.key.wants,
			open = now.open,
			gone = if now.open then 1 else 0,
			gate = base * CF(0, 0, z + L),
			at = base * CF(row.at[1], 0, row.at[2]) * TURN(0, row.at[3], 0),
			thing = Thing.new(shelf, own.recipe, own.high, now.key, row.key.natural),
			shut = Walls.new(base, { { -D / 2, D / 2, 0, D, z + L - 1, z + L + 1 } }),
			side = row.side,
			crowd = {},
		} :: any
		room.shut.parts[1].CanCollide = not room.open
		if row.kind == "lamp" then
			room.roots = shelf.Kit:Put(look.veil, room.gate * CF(0, D, 0))
		elseif row.kind == "ants" then
			for i = 1, 4 do
				room.crowd[i] = shelf.Kit:Put("toon/task_ant", room.gate, { scale = 0.62 })
			end
		end
		self.rooms[n] = room
	end
	self.egg = Egg.new(shelf, self.place, base * CF(3.5, 0, L * 3 + 5))
	self.dark = shelf.Stage.Light:Push("task_hole", { exposure = -0.5, vignette = 0.35 }, 0.05)
	shelf.Stage.Sound:Play("pop", { pitch = 0.6 })
	shelf.Stage.Buzz("light")
end

function Hole:_leave()
	for n = 1, Plan.ROOMS + 1 do
		self.shelf.ctx:Get("Land"):Roof(`task_{self.place.id}_{n}`, nil)
	end
	for _, room in self.rooms do
		room.thing:Destroy()
		room.shut:Destroy()
		if room.roots then
			self.shelf.Kit:Drop(room.roots)
		end
		for _, ant in room.crowd do
			self.shelf.Kit:Drop(ant)
		end
	end
	for _, thing in self.extra do
		self.shelf.Kit:Drop(thing)
	end
	for _, one in self.lamps do
		one:Destroy()
	end
	self.walls:Destroy()
	if self.egg then
		self.egg:Destroy()
		self.egg = nil
	end
	self.joke:Destroy()
	self.dark:Release(0.8)
	self.rooms, self.extra, self.lamps = nil, nil, nil
	if self.ghost then
		self.ghost:Hide()
	end
end

function Hole:_open(room: any)
	local stage, at = self.shelf.Stage, room.gate.Position + V(0, 2, 0)
	room.shut.parts[1].CanCollide = false
	stage.Sound:Play(if room.kind == "mole" then "giggle" else "bounce", { at = at, pitch = 1.4 })
	stage.Fx:Burst("stars", at, { size = 1 })
	stage.Buzz("light")
end

function Hole:_room(room: any, dt: number)
	local time, big = self.time, self.shelf.ctx:Get("Big"):Size(room.key, room.natural)
	room.big = big
	room.gone = math.clamp(room.gone + (if room.open then dt else -dt) * 1.4, 0, 1)
	local gone = room.gone * room.gone * (3 - 2 * room.gone)
	local at = room.at
	if room.kind == "cork" then
		at = at * CF(room.side * 8 * gone, 0, 5 * gone) * TURN(0, 0, math.sin(time * 2) * 0.05 * (1 - gone))
	elseif room.kind == "mole" then
		-- he snores: broad and flat, tall and thin; awake he runs into the corner and peeps
		local hop = if gone > 0 and gone < 1 then math.abs(math.sin(time * 18)) * 0.8 else 0
		at = at
			* CF(room.side * 9 * gone, hop, 6 * gone)
			* TURN(0.12 * math.sin(time * 1.6) * (1 - gone), 0, 0)
		if not room.open and time - (room.snored or -9) > 3.9 then
			room.snored = time
			self.shelf.Stage.Fx:Burst("zzz", (at * CF(0, 8, 0)).Position, { size = 1.2 })
		end
	elseif room.kind == "lamp" then
		at = at * TURN(0, 0, math.sin(time * 1.3) * 0.04)
		room.roots:PivotTo(
			room.gate * CF(0, D + gone * (D + 1.5), 0) * TURN(math.sin(time * 1.1) * 0.05, 0, 0)
		)
	end
	room.thing:Place(at, room.thing:Grow(big))
	for i, ant in room.crowd do
		if room.open then
			-- round and round the great crumb
			local a = time * 1.1 + i * math.pi / 2
			local ring = 3 + big * 2.6
			ant:PivotTo(
				at
					* CF(math.sin(a) * ring, math.abs(math.sin(time * 9 + i)) * 0.5, math.cos(a) * ring)
					* TURN(0, a + math.pi / 2, 0)
			)
		else
			-- to and fro through the way, shoulder to shoulder
			local t = (time * 0.16 + i / 4) % 1
			local z = -8 + 16 * t
			ant:PivotTo(room.gate * CF(math.sin(i * 2.4) * 1.2, math.abs(math.sin(time * 11 + i)) * 0.3, z))
		end
	end
end

-- The next room that is shut, when I stand in it: what should happen with its key, or where a light could come from.
function Hole:_show(dt: number)
	local me, best, sign = self.shelf.Mount:Place().Position, nil, 1
	for n, room in self.rooms do
		if not room.open then
			if (room.at.Position - me).Magnitude < HINT then
				best, sign = room, if room.wants > room.natural then 1 else -1
				if sign == 1 and self.shelf.ctx:Get("Big"):Free() < 1 then
					best = nil
					for before = n - 1, 1, -1 do
						if self.rooms[before].big > 0 then
							best, sign = self.rooms[before], -1
							break
						end
					end
				end
			end
			break
		end
	end
	if best then
		self.ghost = self.ghost or Ghost.new(self.shelf.ctx)
		best.thing:Show(self.ghost, sign)
	elseif self.ghost then
		self.ghost:Hide()
	end
	if self.ghost then
		self.ghost:Step(dt)
	end
end

-- ─── The shelf asks ──────────────────────────────────────────────────────────────────

function Hole:Step(dt: number)
	self.time += dt
	local this = self.shelf.ctx.Store:Get("session.Tasks.now")
	local mine = this and this.task == self.place.id
	if self.place.through then
		if mine and not self.way then
			self.way = Through.new(self.shelf, self.place, self.now)
		elseif self.way and not mine then
			self.way:Destroy()
			self.way = nil
		end
		if self.way then
			self.way:Step(dt)
		end
	elseif mine and not self.rooms then
		self:_enter()
	elseif self.rooms and not mine then
		self:_leave()
	end
	if self.rooms then
		for _, room in self.rooms do
			self:_room(room, dt)
		end
		self.joke:Step(dt)
		if self.egg then
			self.egg:Step(dt)
		end
		self:_show(dt)
	end
	local pulse = math.max(0, math.sin(self.time * 2.6)) ^ 3
	if self.place.through then
		-- a heart beats in there
		local t = self.time % 1.15
		pulse = math.max(math.exp(-t * 7), 0.7 * math.exp(-((t - 0.27) % 1.15) * 7))
	end
	local size = 0.35 + 0.75 * pulse
	self.blink.Size = V(size, size, size)
	self.blink.PointLight.Brightness = 0.3 + 2 * pulse
	-- one that I came through a while ago has its light on: with six of them all six are done in one go
	local run = self.shelf.ctx.Store:Get("session.Tasks.run")
	local been = run and run[self.place.id]
	if been and self.shelf.Now() - been < Config.RUN then
		self.blink.Size = V(1.1, 1.1, 1.1)
		self.blink.PointLight.Brightness = 2.2
		self.blink.Color = GLOW[2]
	elseif self.blink.Color ~= GLOW[1] then
		self.blink.Color = GLOW[1]
	end
end

-- Somebody has just gone in to come out far away: after her.
function Hole:Ask()
	if Slide.after(self.place.id) then
		Slide.go(self.place.id)
	else
		self.shelf.Begin(self.place.id)
	end
end

function Hole:Prompt(): string?
	return if self.rooms or self.way then nil else "paw"
end

function Hole:Oops(_what: string)
	local body = self.shelf.Mount:Body()
	if body then
		body:Squash(0.35)
	end
	self.shelf.Stage.Sound:Play("bounce", { at = self.frame.Position, pitch = 0.8 })
	self.shelf.Stage.Fx:Burst("poof", (self.frame * CF(0, 2, 7)).Position, { size = 1.5 })
end

function Hole:Feast(_stars: number)
	local x, z = Fit.out(self.place, 0, 9)
	if self.place.out then
		x, z = self.place.out[1], self.place.out[2]
	end
	local at = V(x, self.shelf.Ground(x, z) + 3, z)
	self.shelf.Stage.Moment("bullseye", at)
	self.shelf.Stage.Fx:Burst("petals", at, { size = 2 })
	self.shelf.Stage.Buzz("medium")
	local thrown = THROWN[self.place.through]
	if thrown then
		-- it tickled him, or the straw is out: she comes flying
		self.shelf.Mount:Fling(38)
		self.shelf.Stage.Sound:Play(thrown[1], { at = at, pitch = thrown[2] })
		self.shelf.Stage.Fx:Burst("poof", at, { size = 2.5 })
	end
end

function Hole:Destroy()
	if self.rooms then
		self:_leave()
	end
	if self.way then
		self.way:Destroy()
	end
	self.shelf.Kit:Drop(self.hill)
	self.blink:Destroy()
	if self.ghost then
		self.ghost:Destroy()
	end
end

return Hole

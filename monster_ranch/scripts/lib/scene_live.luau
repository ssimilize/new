--[[
	scene_live: what lives between frames in a snapshot scene: the particles of every emitter and the ribbons of
	every Trail. The mock knows neither; this follows them frame by frame from their real properties.

		local live = Live.new(world, records)      world.record is set, so Emit() is remembered
		live:Step(dt)                              after every World:Frame
		live:Particles(rec) -> { particle }        at, v, age, life, seed, rot, locked   (2D: x, y instead of at)
		live:Points(rec)    -> { { a, b, age } }   newest first

	Random numbers come from the emitter's place in the scene, so a scene gives the same picture every time.
]]

local roblox = require("@lune/roblox")

local MockSpace = require("../runtime/MockSpace")

local Vector3, CFrame = roblox.Vector3, require("../runtime/FixedCFrame")

local MOST = 4000 -- particles an emitter may have alive, as a guard against a typing error in Rate

local Live = {}
Live.__index = Live

function Live.new(world, records)
	world.record = true
	return setmetatable({
		world = world,
		records = records,
		emitters = {},
		trails = {},
		count = 0,
		wind = Vector3.zero,
	}, Live)
end

local function get(rec, key: string)
	local value = rec.props[key]
	if value == nil then
		return rec.class.defaults[key]
	end
	return value
end

local FACES = {
	Top = Vector3.yAxis,
	Bottom = -Vector3.yAxis,
	Left = -Vector3.xAxis,
	Right = Vector3.xAxis,
	Front = -Vector3.zAxis,
	Back = Vector3.zAxis,
}

-- Where the emitter is: CFrame and the size of its box (zero for an attachment).
local function origin(self, rec): (any, any)
	local parent = rec.parent and self.records[rec.parent]
	if not parent then
		return nil, nil
	end
	if parent.class.isA.Attachment then
		return MockSpace.worldOf(parent, true), Vector3.zero
	elseif parent.class.isA.BasePart then
		return parent.props.CFrame or CFrame.identity, get(parent, "Size")
	end
	return nil, nil
end

local function shown(self, rec): boolean
	local cursor = rec
	while cursor do
		if cursor.class.isA.WorldRoot then
			return true
		end
		cursor = cursor.parent and self.records[cursor.parent]
	end
	return false
end

local function between(rng, range): number
	return range.Min + (range.Max - range.Min) * rng:NextNumber()
end

-- A point of the shape and the way it flies, both in the emitter's own space.
local function launch(rec, size, rng)
	local up = FACES[get(rec, "EmissionDirection").Name]
	local shape = get(rec, "Shape").Name
	local surface = get(rec, "ShapeStyle").Name == "Surface"
	local inOut = get(rec, "ShapeInOut").Name
	local partial = math.clamp(get(rec, "ShapePartial") or 1, 0, 1)
	local half = size / 2
	local side = if math.abs(up.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis:Cross(up).Unit
	local front = side:Cross(up)
	local function along(axis): number
		return math.abs(axis.X) * half.X + math.abs(axis.Y) * half.Y + math.abs(axis.Z) * half.Z
	end
	local hs, hu, hf = along(side), along(up), along(front)
	local at, way = Vector3.zero, up
	if shape == "Sphere" then
		local z = 1 - rng:NextNumber() * 2 * partial
		local angle = rng:NextNumber() * 2 * math.pi
		local r = math.sqrt(math.max(0, 1 - z * z))
		way = side * (r * math.cos(angle)) + up * z + front * (r * math.sin(angle))
		at = way * half * (if surface then 1 else rng:NextNumber() ^ (1 / 3))
	elseif shape == "Cylinder" or shape == "Disc" then
		local angle = rng:NextNumber() * 2 * math.pi
		local inner = if shape == "Disc" then partial else 0
		local r = if surface and shape == "Cylinder"
			then 1
			else math.sqrt(inner * inner + rng:NextNumber() * (1 - inner * inner))
		local h = if shape == "Disc" then 0 else rng:NextNumber() * 2 - 1
		if shape == "Cylinder" then
			r *= 1 + (partial - 1) * (h + 1) / 2 -- a cone when ShapePartial is 0
		end
		at = side * (math.cos(angle) * hs * r) + front * (math.sin(angle) * hf * r) + up * (h * hu)
		if shape == "Cylinder" then
			way = side * math.cos(angle) + front * math.sin(angle)
		end
	elseif surface then
		at = side * ((rng:NextNumber() * 2 - 1) * hs) + front * ((rng:NextNumber() * 2 - 1) * hf) + up * hu
	else
		at = half * Vector3.new(rng:NextNumber() * 2 - 1, rng:NextNumber() * 2 - 1, rng:NextNumber() * 2 - 1)
	end
	if inOut == "Inward" or (inOut == "InAndOut" and rng:NextNumber() < 0.5) then
		way = -way
	end
	local spread = get(rec, "SpreadAngle")
	if spread.X >= 180 and spread.Y >= 180 then -- every way alike: a ball
		local y, turn = rng:NextNumber() * 2 - 1, rng:NextNumber() * 2 * math.pi
		local flat = math.sqrt(1 - y * y)
		way = Vector3.new(math.cos(turn) * flat, y, math.sin(turn) * flat)
	elseif spread.X ~= 0 or spread.Y ~= 0 then
		local a = math.rad(spread.X) * (rng:NextNumber() * 2 - 1)
		local b = math.rad(spread.Y) * (rng:NextNumber() * 2 - 1)
		way = (CFrame.fromAxisAngle(front, a) * CFrame.fromAxisAngle(side, b)):VectorToWorldSpace(way)
	end
	return at, way
end

-- A seeded random number source (Lune has no Random).
local function random(seed: number)
	local state = math.max(1, seed % 2147483647)
	return {
		NextNumber = function(_): number
			state = state * 16807 % 2147483647
			return state / 2147483647
		end,
	}
end

function Live:_state(rec)
	local state = self.emitters[rec]
	if not state then
		self.count += 1
		state = { list = {}, debt = 0, rng = random(self.count * 7919 + 17) }
		self.emitters[rec] = state
	end
	if rec.extra.cleared then
		rec.extra.cleared = nil
		state.list = {}
	end
	return state
end

-- Drag halves the speed in 1 / Drag seconds.
local function keep(drag: number, dt: number): number
	return math.exp(-drag * math.log(2) * dt)
end

function Live:_move(rec, particle, cf, dt: number)
	particle.age += dt
	local drag, pull = get(rec, "Drag") or 0, get(rec, "Acceleration")
	if particle.locked and cf then
		pull = cf:VectorToObjectSpace(pull)
	end
	if drag ~= 0 then
		local wind = if get(rec, "WindAffectsDrag") then self.wind else Vector3.zero
		particle.v = wind + (particle.v - wind) * keep(drag, dt)
	end
	particle.v += pull * dt
	particle.at += particle.v * dt
	particle.rot += particle.spin * dt
end

local function age(list, move)
	for i = #list, 1, -1 do
		move(list[i])
		if list[i].age >= list[i].life then
			list[i] = list[#list]
			list[#list] = nil
		end
	end
end

-- Calls `spawn(late)` for what Emit asked for and for what Rate makes in this step.
local function due(rec, state, step: number, spawn)
	local bursts = rec.extra.bursts
	rec.extra.bursts = nil
	for _, count in bursts or {} do
		for _ = 1, math.min(count, MOST) do
			spawn(0)
		end
	end
	if get(rec, "Enabled") and step > 0 then
		state.debt += (get(rec, "Rate") or 0) * step
		local count = math.floor(state.debt)
		state.debt -= count
		for i = 1, math.min(count, MOST) do
			spawn((i - 0.5) / count)
		end
	end
end

local function born(rec, rng, more)
	more.age = 0
	more.life = math.max(0.001, between(rng, get(rec, "Lifetime")))
	more.seed = rng:NextNumber()
	more.rot = between(rng, get(rec, "Rotation"))
	more.spin = between(rng, get(rec, "RotSpeed"))
	return more
end

function Live:_emitter(rec, dt: number)
	local state = self:_state(rec)
	local step = dt * (get(rec, "TimeScale") or 1)
	local cf, size = origin(self, rec)
	age(state.list, function(particle)
		self:_move(rec, particle, cf, step)
	end)
	if not cf or not shown(self, rec) then
		state.last = nil
		rec.extra.bursts = nil
		return
	end
	local went = if state.last then cf.Position - state.last else Vector3.zero
	local locked = get(rec, "LockedToPart") == true
	due(rec, state, step, function(late: number)
		if #state.list >= MOST then
			return
		end
		local rng = state.rng
		local at, way = launch(rec, size, rng)
		local velocity = way * between(rng, get(rec, "Speed"))
		if not locked then
			-- Spread over the way the emitter went in this frame.
			at = cf * at - went * late
			velocity = cf:VectorToWorldSpace(velocity)
			if dt > 0 then
				velocity += went / dt * (get(rec, "VelocityInheritance") or 0)
			end
		end
		local particle = born(rec, rng, { at = at, v = velocity, locked = locked })
		table.insert(state.list, particle)
		self:_move(rec, particle, cf, step * late)
	end)
	state.last = cf.Position
end

function Live:_trail(rec, dt: number)
	local points = self.trails[rec]
	if not points then
		points = {}
		self.trails[rec] = points
	end
	local life = get(rec, "Lifetime") or 2
	for i = #points, 1, -1 do
		points[i].age += dt
		if points[i].age > life then
			table.remove(points, i)
		end
	end
	local a, b = get(rec, "Attachment0"), get(rec, "Attachment1")
	if not a or not b or not get(rec, "Enabled") or not shown(self, rec) then
		if points[1] then
			points[1].cut = true -- the next stretch does not join on
		end
		return
	end
	local pa = MockSpace.worldOf(self.records[a], true).Position
	local pb = MockSpace.worldOf(self.records[b], true).Position
	local head, before = points[1], points[2]
	local function far(p, q): number
		return (p.a + p.b - q.a - q.b).Magnitude / 2
	end
	if
		head
		and before
		and not head.cut
		and not before.cut
		and far(head, before) < (get(rec, "MinLength") or 0.1)
	then
		-- Too short a step: the head moves on instead.
		head.a, head.b, head.age = pa, pb, 0
	else
		table.insert(points, 1, { a = pa, b = pb, age = 0 })
	end
	local most = get(rec, "MaxLength") or 0
	if most > 0 then
		local length = 0
		for i = 2, #points do
			length += far(points[i], points[i - 1])
			if length > most then
				for k = #points, i + 1, -1 do
					points[k] = nil
				end
				break
			end
		end
	end
end

-- Emitters in the interface: pixels, y down.
function Live:_flat(rec, dt: number)
	local state = self:_state(rec)
	local step = dt * (get(rec, "TimeScale") or 1)
	local drag, pull = get(rec, "Drag") or 0, get(rec, "Acceleration")
	local function move(particle, seconds: number)
		particle.age += seconds
		local k = keep(drag, seconds)
		particle.vx = particle.vx * k + pull.X * seconds
		particle.vy = particle.vy * k + pull.Y * seconds
		particle.x += particle.vx * seconds
		particle.y += particle.vy * seconds
		particle.rot += particle.spin * seconds
	end
	age(state.list, function(particle)
		move(particle, step)
	end)
	local parent = rec.parent and self.records[rec.parent]
	if not parent or not parent.class.isA.GuiObject then
		rec.extra.bursts = nil
		return
	end
	local box = self.world.layout:Box(parent)
	local locked = get(rec, "LockedToParent") == true
	due(rec, state, step, function(late: number)
		if #state.list >= MOST then
			return
		end
		local rng = state.rng
		local spread, offset = get(rec, "EmissionSpread"), get(rec, "EmissionOffset")
		local wide = get(rec, "EmissionMode").Name == "BoundingBox"
		local x = offset.X + (rng:NextNumber() - 0.5) * (spread.X + (if wide then box.w else 0))
		local y = offset.Y + (rng:NextNumber() - 0.5) * (spread.Y + (if wide then box.h else 0))
		local angle =
			math.rad(get(rec, "EmissionAngle") + (rng:NextNumber() * 2 - 1) * get(rec, "SpreadAngle"))
		local speed = between(rng, get(rec, "Speed"))
		local particle = born(rec, rng, {
			x = x + (if locked then 0 else box.x + box.w / 2),
			y = y + (if locked then 0 else box.y + box.h / 2),
			vx = math.sin(angle) * speed,
			vy = -math.cos(angle) * speed,
			locked = locked,
		})
		table.insert(state.list, particle)
		move(particle, step * late)
	end)
end

local STEPS = { ParticleEmitter = "_emitter", Trail = "_trail", ParticleEmitter2D = "_flat" }

function Live:Step(dt: number)
	local function walk(rec)
		for _, child in rec.children do
			local c = self.records[child]
			local step = STEPS[c.class.Name]
			if step then
				self[step](self, c, dt)
			end
			if #c.children > 0 then
				walk(c)
			end
		end
	end
	local workspace = self.records[self.world.workspace]
	self.wind = get(workspace, "GlobalWind") or Vector3.zero
	walk(workspace)
	local player = self.world.localPlayer
	local gui = player and player:FindFirstChild("PlayerGui")
	if gui then
		walk(self.records[gui])
	end
	for _, known in { self.emitters, self.trails } do
		for rec in known do
			if rec.destroyed then
				known[rec] = nil
			end
		end
	end
end

function Live:Particles(rec)
	return if self.emitters[rec] then self.emitters[rec].list else {}
end

function Live:Points(rec)
	return self.trails[rec] or {}
end

return Live

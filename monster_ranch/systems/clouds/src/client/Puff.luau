--[[
	Puff: one cloud as one sees it: three storeys that take colour from below, three faces of which one is seen, a body like wool.

		local puff = Puff.new(ctx, land)
		puff:Step(dt, see)      see = { at = its middle, front = the way its face looks (flat), size = 1 | 2, speed, way = where it rolls to (flat),
		                                full = 0..1, dye = { bottom, middle, top } | nil, mood = "sleep" | "oh" | "laugh", drinks = boolean }
		puff:Rest(dt, see) -> boolean      the cheap way for one that sleeps far away: 5 times a second, and only moved; false = it still
		                                swings, Step it
		puff:Kick(how)          "bat" | "take" | "drop" | "wring": it squashes and swings back
		puff.at                 where it is on the screen now; puff.frame, .scale, .top: how it stands there, and the colour of its curls (Ears)
		puff:Destroy()
]]

local Puff = {}
Puff.__index = Puff

local WHITE = Color3.new(1, 1, 1)
local MOODS = { "sleep", "oh", "laugh" }
local BODY = { toon = "toon", plush = "plush", jelly = "jelly" }
local TAU = 2 * math.pi
local UP = Vector3.new(0, 1, 0)
local R = 28
local EVERY = 0.2 -- seconds

local sin, exp, clamp, max, abs = math.sin, math.exp, math.clamp, math.max, math.abs

local function read(one: any)
	table.clear(one.parts)
	local instance = one.instance
	local list = instance:GetDescendants()
	table.insert(list, instance)
	for _, part in list do
		if part:IsA("BasePart") then
			table.insert(
				one.parts,
				{ part = part, size = part.Size, offset = instance:GetPivot():ToObjectSpace(part.CFrame) }
			)
		end
	end
	one.colour, one.seen = nil, nil
end

local function thing(ctx: any, name: string): any
	-- tinted from the beginning: a thing that got its painted picture first would keep it over every colour
	local instance = ctx.World.Kit:Put(name, CFrame.identity, { colour = WHITE, shadow = false })
	local one: any = { instance = instance, parts = {} }
	read(one)
	one.stop = ctx.World.Kit:Watch(instance, function()
		read(one)
	end)
	return one
end

local function set(one: any, frame: CFrame, scale: Vector3)
	if one.instance:IsA("Model") then
		one.instance.WorldPivot = frame
	end
	for _, row in one.parts do
		local p = row.offset.Position
		row.part.Size = row.size * scale
		row.part.CFrame = frame * (row.offset.Rotation + p * scale)
	end
end

-- Back to the kit as it was.
local function drop(ctx: any, one: any)
	one.stop()
	for _, row in one.parts do
		row.part.Transparency = 0
		row.part.Color = WHITE
	end
	set(one, CFrame.identity, Vector3.one)
	ctx.World.Kit:Drop(one.instance)
end

Puff.Thing, Puff.Set, Puff.Drop = thing, set, drop

function Puff.new(ctx: any, land: string): any
	local body = BODY[land] or "toon"
	local self = setmetatable({
		ctx = ctx,
		storeys = {},
		faces = {},
		at = nil,
		turn = CFrame.identity,
		roll = 0,
		way = Vector3.zAxis,
		squash = 0,
		speed = 0, -- of the squash
		twist = 0,
		t = math.random() * 9,
		top = WHITE,
		waits = 0,
	}, Puff)
	for n = 1, 3 do
		self.storeys[n] = thing(ctx, body .. "/sky_" .. n)
	end
	for _, mood in MOODS do
		self.faces[mood] = thing(ctx, "toon/sky_" .. mood)
	end
	return self
end

function Puff:Kick(how: string)
	self.speed += if how == "bat" then 7 elseif how == "wring" then -3 else 3.5
	if how == "wring" then
		self.twist = 1
	end
end

function Puff:Step(dt: number, see: any)
	self.t += dt
	local t = self.t
	-- A spring for the body: up when it is hit, wide when it is let go.
	self.speed += (-160 * self.squash - 9 * self.speed) * dt
	self.squash = clamp(self.squash + self.speed * dt, -0.45, 0.45)
	self.twist = max(0, self.twist - dt / 1.2)

	if not self.at or (see.at - self.at).Magnitude > 500 then
		self.at = see.at
	else -- it is wool: it comes after, never at once
		self.at = self.at:Lerp(see.at, 1 - exp(-(if see.speed > 1 then 14 else 7) * dt))
	end
	if see.speed > 1 then
		self.way = see.way
		self.roll = (self.roll + see.speed * dt / R) % TAU
	elseif self.roll ~= 0 then -- upright again, the shorter way
		local to = if self.roll > math.pi then TAU else 0
		self.roll += (to - self.roll) * (1 - exp(-4 * dt))
		if abs(to - self.roll) < 0.01 then
			self.roll = 0
		end
	end
	local front = see.front
	if front.Magnitude > 0.1 then
		-- the face of a recipe looks to +z
		local want = CFrame.lookAt(Vector3.zero, -front.Unit)
		self.turn = self.turn:Lerp(want, 1 - exp(-5 * dt))
	end
	local axis = UP:Cross(self.way)
	local rolled = if self.roll ~= 0 and axis.Magnitude > 0.1
		then CFrame.fromAxisAngle(axis.Unit, self.roll)
		else CFrame.identity
	local shiver = if see.drinks then sin(t * 21) * 0.02 else 0
	local breath = sin(t * 1.6) * 0.018 + shiver
	local wring = sin(self.twist * math.pi)
	local flat = 1 + self.squash * 0.55 + wring * 0.45
	local wide = 1 - self.squash * 0.35 - wring * 0.42
	local size = (self.size or see.size) + (see.size - (self.size or see.size)) * (1 - exp(-3 * dt))
	self.size = size
	local scale = Vector3.new(wide + breath, flat - breath, wide + breath) * size
	local lean = CFrame.Angles(0, 0, sin(t * 0.9) * 0.04)
	local frame = CFrame.new(self.at) * rolled * self.turn * lean
	self.frame, self.scale = frame, scale
	for n, one in self.storeys do
		-- Wrung out: every storey turns against the next one.
		set(one, frame * CFrame.Angles(0, (n - 2) * wring * 1.1, 0), scale)
		local share = clamp(see.full * 3 - (n - 1), 0, 1)
		local colour = if see.dye and share > 0 then WHITE:Lerp(see.dye[n], share) else WHITE
		if one.colour ~= colour then
			one.colour = colour
			self.top = if n == 3 then colour else self.top
			for _, row in one.parts do
				row.part.Color = colour
			end
		end
	end
	for name, one in self.faces do
		local seen = name == see.mood
		if seen then
			set(one, frame, scale)
		end
		if one.seen ~= seen then
			one.seen = seen
			for _, row in one.parts do
				row.part.Transparency = if seen then 0 else 1
			end
		end
	end
end

function Puff:Rest(dt: number, see: any): boolean
	if
		not self.at
		or self.roll ~= 0
		or self.twist > 0
		or abs(self.squash) > 0.01
		or abs(self.speed) > 0.1
		or abs(self.size - see.size) > 0.01
		or not self.faces.sleep.seen
		or (see.at - self.at).Magnitude > 12
	then
		return false
	end
	self.waits += dt
	if self.waits < EVERY then
		return true
	end
	local passed = self.waits
	self.waits = 0
	self.t += passed
	self.at = self.at:Lerp(see.at, 1 - exp(-7 * passed))
	if see.front.Magnitude > 0.1 then
		self.turn = self.turn:Lerp(CFrame.lookAt(Vector3.zero, -see.front.Unit), 1 - exp(-5 * passed))
	end
	local frame = CFrame.new(self.at) * self.turn * CFrame.Angles(0, 0, sin(self.t * 0.9) * 0.04)
	local parts, frames = {}, {}
	for _, one in { self.storeys[1], self.storeys[2], self.storeys[3], self.faces.sleep } do
		for _, row in one.parts do
			table.insert(parts, row.part)
			table.insert(frames, frame * (row.offset.Rotation + row.offset.Position * see.size))
		end
	end
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	return true
end

function Puff:Destroy()
	for _, one in self.storeys do
		drop(self.ctx, one)
	end
	for _, one in self.faces do
		drop(self.ctx, one)
	end
end

return Puff

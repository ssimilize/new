--[[
	Near: Uncle Bob as one sees him from close by. He breathes, blows a bubble with his nose, leans towards whoever is heavy, gives way under a
	house, smiles when somebody sits down, and laughs. Foam stands round him, a wake runs behind; at night his belly and the wake shine.

		local near = Near.new(ctx, swim, pose)      pose is the ground under everybody's feet (shared/Body): it is written here
		near:Step(dt, now, at)      near:Fact(fact)      near:Clear()
		near.mood = "sleeps" | "smiles" | "laughs"
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Systems.Raft
local Body = require(Shared.Body)
local Config = require(Shared.Config)
local Swim = require(Shared.Swim)
local Angler = require(script.Parent.Angler)
local Shore = require(script.Parent.Shore)

local Near = {}
Near.__index = Near

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local TAU = 2 * math.pi

local BREATH = 5.6 -- seconds
local DEEP = 0.02 -- share of his height
local LAUGHS = 2.6
local STILL = 2.5 -- seconds somebody sits until he smiles
local BOWS, EVERY, LASTS = 9, 2.6, 23 -- of his wake: how many, seconds between them, seconds each is seen
local ROLLS = 6
local HEAD = CF(Body.HEAD.x, Body.HEAD.y, Body.HEAD.z) * ANG(math.rad(-49), 0, 0)
local LEAVES = { 5, 11, 26, 58 } -- studs the leaf is high in each size; made 8.3
local HUM = { 0, 2, 4, 2, 5, 4, 2, 1, 0, 1, 2, 4, 2, 1, 0 } -- steps of the scale

-- How see-through a thing is, all of its pieces.
local function veil(thing: any, share: number)
	thing.clear = thing.clear or {}
	for _, row in thing.rows do
		thing.clear[row.part] = thing.clear[row.part] or row.part.Transparency
		row.part.Transparency = share
	end
end
-- The Kit gets every piece back as it came.
local function back(thing: any)
	for part, share in thing.clear or {} do
		part.Transparency = share
	end
	thing:Destroy()
end

function Near.new(ctx: any, swim: any, pose: any): any
	local self = setmetatable({
		ctx = ctx,
		swim = swim,
		pose = pose,
		mood = "sleeps",
		things = {},
		bows = {},
		rolls = {},
		bodies = {},
		guests = {}, -- [user] = { x, z, deep, still, size, y }
		laughs = -math.huge,
		hat = 0,
		hatv = 0,
		leaf = LEAVES[1],
		side = 0,
		along = 0,
		sum = 0,
		snored = 0,
		hummed = 0,
		note = 0,
		next = 0,
	}, Near) :: any
	for _, name in
		{
			"body",
			"arms",
			"head",
			"hat",
			"eyes_shut",
			"eyes",
			"mouth",
			"mouth_smile",
			"mouth_laugh",
			"pole",
			"flag",
			"leaf",
			"foam",
			"wave",
			"bubble",
		}
	do
		self.things[name] =
			self:Thing("jelly/raft_" .. name, name ~= "foam" and name ~= "wave" and name ~= "bubble")
	end
	-- the leaf can be sized by a finger, or by the ladder of whoever stands beside it
	local touch = Instance.new("Part")
	touch.Name, touch.Anchored, touch.CanCollide, touch.CanTouch, touch.CanQuery =
		Config.LEAF, true, false, false, true
	touch.Transparency, touch.CastShadow = 1, false
	touch:SetAttribute("Body", Config.LEAF)
	touch:SetAttribute("Natural", 0)
	touch.Parent = Workspace
	self.touch = touch
	self.angler = Angler.new(self)
	self.shore = Shore.new(self)
	return self
end

function Near:Thing(recipe: string, shadow: boolean?): any
	return self.ctx:Get("Folk"):Thing(recipe, Workspace, { shadow = shadow == true })
end

function Near:Clear()
	self.angler:Clear()
	self.shore:Clear()
	for _, list in { self.things, self.bows, self.rolls } do
		for _, one in list do
			back(one.thing or one)
		end
		table.clear(list)
	end
	self.touch:Destroy()
	local pose = self.pose
	pose.breath, pose.roll, pose.pitch, pose.sag, pose.bob = 1, 0, 0, 0, 0
	table.clear(pose.dents)
end

local function sizeOf(tall: number): number
	return if tall < 5 then 0 elseif tall < 16 then 1 elseif tall < 60 then 2 else 3
end

-- ─── Who is on him ───────────────────────────────────────────────────────────────────

function Near:_guests(dt: number, now: number)
	local Mount = self.ctx:Get("Mount")
	local level = Swim.level(now)
	local bodies, guests, pose = self.bodies, self.guests, self.pose
	table.clear(bodies)
	table.clear(pose.dents)
	local calm = false
	for _, player in Players:GetPlayers() do
		local seen = Mount:Seen(player.UserId)
		local one = guests[player.UserId]
		if seen then
			local size = sizeOf(seen.tall)
			local x, z = self.swim:In(now, seen.at.X, seen.at.Z)
			local y = seen.at.Y - level
			local top = Body.top(x, z)
			local on = top ~= nil and y > top - 9 and y < top + 14 + size * 8
			if on then
				one = one or { deep = 0, still = 0, x = x, z = z }
				guests[player.UserId] = one
				local moved = math.abs(x - one.x) + math.abs(z - one.z) > 1.6 * dt + 0.02
				one.still = if moved then 0 else one.still + dt
				one.x, one.z, one.size, one.y = x, z, size, y
				one.stands = y < top + 1.2 + size
				table.insert(bodies, { x = seen.at.X, y = seen.at.Y, z = seen.at.Z, size = size })
				calm = calm or one.still > STILL
			elseif one then
				one.stands = false
			end
			if one then
				local want = if on and one.stands then Config.DENT[(one.size or 0) + 1] else 0
				one.deep += (want - one.deep) * (1 - math.exp(-dt * (if want > one.deep then 9 else 14)))
				if not on and one.deep < 0.02 then
					guests[player.UserId] = nil
				elseif one.deep > 0.01 then
					table.insert(pose.dents, { one.x, one.z, one.deep, 3 + 5.5 * (one.size or 0) })
				end
			end
		elseif one then
			guests[player.UserId] = nil
		end
	end
	self.calm = calm
	local side, along, sum = self.swim:Weighs(now, bodies)
	local k = 1 - math.exp(-dt * 1.4)
	self.side += (side - self.side) * k
	self.along += (along - self.along) * k
	local sag = 0
	for _, body in bodies do
		sag += Config.SAGS[body.size + 1]
	end
	self.sum += (math.min(sag, 4) - self.sum) * k
	return sum
end

-- ─── He ──────────────────────────────────────────────────────────────────────────────

function Near:_pose(now: number): number
	local pose = self.pose
	local laugh = math.clamp(1 - (now - self.laughs) / LAUGHS, 0, 1)
	if now < self.laughs then
		laugh = 0
	end
	local phase = now / BREATH * TAU
	-- in slowly, out quickly, a little rest
	local lung = 0.5 - 0.5 * math.cos(phase + 0.5 * math.sin(phase))
	pose.breath = 1 + DEEP * (lung - 0.5) * 2 + 0.03 * laugh * math.sin(now * 21)
	local afloat = 1 - Swim.dry(now)
	pose.bob = afloat * 0.22 * math.sin(now * 0.8) - 0.35 * laugh * math.abs(math.sin(now * 10.5))
	pose.sag = afloat * self.sum
	pose.roll = -self.side * math.rad(Config.LEAN) + afloat * 0.008 * math.sin(now * 0.6)
	pose.pitch = self.along * math.rad(Config.LEAN) * 0.5 + afloat * 0.006 * math.sin(now * 0.47 + 1)
	self.lung, self.laugh = lung, laugh
	return lung
end

function Near:_draw(dt: number, now: number, at: CFrame)
	local pose, things = self.pose, self.things
	local lung, laugh = self:_pose(now), self.laugh
	local body = at * CF(0, pose.bob - pose.sag, 0) * ANG(pose.pitch, 0, pose.roll)
	self.body = body
	local up = (pose.breath - 1) * 16
	things.body:At(body, 1, V3(1, pose.breath, 1))
	things.arms:At(body * CF(0, up, 0) * ANG(0, 0, laugh * 0.02 * math.sin(now * 19)))
	local nod = ANG(
		math.rad(-1.2 * lung + laugh * 5 * math.sin(now * 10.5)),
		0,
		math.rad(laugh * 3 * math.sin(now * 8))
	)
	local head = body * CF(0, up * 0.5, 0) * CF(0, 13, -46) * nod * CF(0, -13, 46)
	things.head:At(head)
	local face = head * HEAD

	self.mood = if laugh > 0 then "laughs" elseif self.calm then "smiles" else "sleeps"
	things.mouth:Show(self.mood == "sleeps")
	things.mouth_smile:Show(self.mood == "smiles")
	things.mouth_laugh:Show(self.mood == "laughs")
	things.mouth:At(head)
	things.mouth_smile:At(head)
	things.mouth_laugh:At(head)

	local whale = self.ctx.Store:Get("global.Raft.whale")
	local wakes = laugh > 0.15 or whale and whale ~= false and now - whale.at < 5
	things.eyes:Show(wakes == true)
	things.eyes_shut:Show(not wakes)
	things.eyes:At(face)
	things.eyes_shut:At(face)
	-- the hat hops up with a spring
	local want = if wakes then 7 else 0
	self.hatv += ((want - self.hat) * 60 - self.hatv * 7) * math.min(dt, 0.05)
	self.hat = math.max(-0.4, self.hat + self.hatv * math.min(dt, 0.05))
	local hat = Body.HAT
	things.hat:At(
		head
			* CF(hat.x, hat.y + self.hat, hat.z - self.hat * 0.5)
			* ANG(math.rad(hat.tilt - self.hat * 3), 0, math.rad(self.hat * 1.4))
	)

	-- the flag in his navel streams behind
	local speed = self.swim:Speed(now)
	local navel = body * CF(Body.NAVEL.X, Body.NAVEL.Y * pose.breath, Body.NAVEL.Z)
	things.pole:At(navel * ANG(0, 0, 0.05 * math.sin(now * 1.1)), 0.8)
	things.flag:At(
		navel
			* CF(0, 9, 0)
			* ANG(0, math.rad(-90 + 26 * math.sin(now * (0.9 + speed * 0.12))), 0.12 * math.sin(now * 1.7)),
		0.8,
		V3(1, 1 + 0.06 * math.sin(now * 5), 1)
	)

	-- the leaf at his toes
	local Big = self.ctx:Get("Big")
	local size = if Big then Big:Size(Config.LEAF, 0) else 0
	self.leaf += (LEAVES[size + 1] - self.leaf) * (1 - math.exp(-dt * 7))
	local tall = self.leaf
	local full = math.clamp(speed / 6, 0, 1)
	local stem = body
		* CF(Config.STEM)
		* ANG(-0.08 - full * 0.12 + 0.03 * math.sin(now * 1.3), 0, 0.05 * math.sin(now * 0.9))
	things.leaf:At(stem, tall / 8.3, V3(1, 1, 1 + full * 1.2 + 0.15 * math.sin(now * 2.2)))
	self.touch.Size = V3(math.max(5, tall * 0.7), tall, math.max(3, tall * 0.2))
	self.touch.CFrame = stem * CF(0, tall / 2, 0)

	self:_nose(now, head, lung)
end

-- He sleeps: everybody can see it from three hundred studs.
function Near:_nose(now: number, head: CFrame, lung: number)
	local bubble = self.things.bubble
	local at = head * CF(2.2, 26.6, -34.4)
	bubble:Show(self.mood ~= "laughs")
	local dry = Swim.dry(now)
	bubble:At(at * ANG(0.5, 0, -0.35), 0.35 + (2.1 + dry) * lung, V3(1 + 0.05 * math.sin(now * 3), 1, 1))
	local round = math.floor(now / BREATH)
	if round ~= self.snored and self.mood ~= "laughs" then
		self.snored = round
		local far = (self.ctx:Get("Mount"):Place().Position - at.Position).Magnitude
		if far < 260 then
			local Stage = self.ctx.Stage
			if round % 2 == 0 then
				Stage.Fx:Burst("zzz", at.Position + V3(0, 5, 0), { size = 3.5 })
			end
			if round % 3 == 0 or dry > 0.5 then
				Stage.Sound:Play("snore", { at = at.Position, pitch = 0.45, volume = 0.3 + 0.35 * dry })
			end
		end
	end
end

-- ─── The water ───────────────────────────────────────────────────────────────────────

function Near:_water(now: number, at: CFrame)
	local things = self.things
	local wet = Swim.dry(now) < 0.06
	local speed = self.swim:Speed(now)
	things.foam:Show(wet)
	things.wave:Show(wet and speed > 0.4)
	if wet then
		local swell = 1 + 0.012 * math.sin(now * 1.6)
		things.foam:At(at * CF(0, 0.16, 0), swell)
		local fast = math.clamp(speed / 7, 0, 1)
		things.wave:At(
			at * CF(0, 0.12, 0),
			1,
			V3(1 + 0.03 * math.sin(now * 1.1), 1, 0.55 + 0.6 * fast + 0.02 * math.sin(now * 2))
		)
		veil(things.wave, 0.62 - 0.45 * math.clamp(speed / 3.5, 0, 1))
	end
	local birth = math.floor(now / EVERY)
	if birth ~= self.next then
		self.next = birth
		if wet and speed > 0.5 then
			local n = birth % BOWS + 1
			local bow = self.bows[n]
			if not bow then
				bow = { thing = self:Thing("jelly/raft_bow") }
				self.bows[n] = bow
			end
			local from = (self.swim:Where(birth * EVERY) or at) * CF(0, 0.1, 60)
			bow.at, bow.born, bow.wide = from, birth * EVERY, 13 + math.min(speed, 8)
			bow.thing:Show(true)
		end
	end
	for _, bow in self.bows do
		local age = now - bow.born
		if age > LASTS or not wet then
			bow.thing:Show(false)
		else
			bow.thing:At(bow.at * CF(0, 0, -age * 0.4), bow.wide + age * 1.7)
			veil(bow.thing, 0.25 + 0.75 * age / LASTS)
		end
	end
end

-- Where somebody heavy stands, his skin rolls up round the feet.
function Near:_roll()
	local n = 0
	for _, one in self.guests do
		local size = one.size or 0
		if size >= 1 and one.deep > 0.2 and n < ROLLS and one.x then
			n += 1
			local thing = self.rolls[n]
			if not thing then
				thing = self:Thing("jelly/raft_roll")
				self.rolls[n] = thing
			end
			local wide = ({ 1, 3.4, 9.5, 24 })[size + 1]
			local y = Body.floor(self.pose, one.x, one.z)
			thing:Show(y ~= nil)
			if y then
				local nx = (Body.floor(self.pose, one.x + 2, one.z) or y)
					- (Body.floor(self.pose, one.x - 2, one.z) or y)
				local nz = (Body.floor(self.pose, one.x, one.z + 2) or y)
					- (Body.floor(self.pose, one.x, one.z - 2) or y)
				local at = self.at
					* CF(one.x, y + one.deep * 0.35, one.z)
					* ANG(-math.atan2(nz, 4), 0, math.atan2(nx, 4))
				thing:At(at, wide, V3(1, 1.1 * one.deep / Config.DENT[size + 1], 1))
			end
		end
	end
	for k = n + 1, #self.rolls do
		self.rolls[k]:Show(false)
	end
end

-- At night he hums, when somebody sits with him.
function Near:_hums(now: number)
	local ctx = self.ctx
	local mine = self.guests[ctx.Player.UserId]
	if ctx:Get("Land"):Dark() < 0.5 or not mine or mine.still < 4 or now < self.hummed then
		return
	end
	self.note = self.note % #HUM + 1
	self.hummed = now + (if self.note == #HUM then 6 else 0.95)
	ctx.Stage.Sound:Note(HUM[self.note], { volume = 0.28, grid = 0.5 })
end

function Near:Fact(fact: any)
	local ctx = self.ctx
	if fact.what == "laugh" then
		self.laughs = fact.at
		local nose = self.body and (self.body * CF(0, 30, -34)).Position
		if nose then
			for n = 0, 2 do
				ctx.Stage.Sound:Play(
					"giggle",
					{ at = nose, pitch = 0.5 + n * 0.05, delay = 0.25 + n * 0.45, volume = 0.9 }
				)
			end
			ctx.Stage.Fx:Burst("hearts", nose, { size = 4 })
		end
		local mine = self.guests[ctx.Player.UserId]
		if mine and ctx:Get("Mount"):Deck() == "raft" then
			local at = ctx:Get("Mount"):Place().Position
			task.delay(math.max(0, fact.at - ctx:Now()), function()
				if ctx:Get("Mount"):Deck() == "raft" then
					ctx:Get("Mount"):Fling(Config.THROWS)
					ctx.Stage.Sound:Play("bounce", { at = at, pitch = 0.7 })
				end
			end)
		end
	elseif fact.what == "catch" then
		self.angler:Fact(fact)
	elseif fact.what == "isle" then
		self.shore:Fact(fact)
	end
end

function Near:Step(dt: number, now: number, at: CFrame)
	self.at = at
	self:_guests(dt, now)
	self:_draw(dt, now, at)
	self:_water(now, at)
	self:_roll()
	self:_hums(now)
	self.angler:Step(dt, now, at)
	self.shore:Step(dt, now)
end

return Near

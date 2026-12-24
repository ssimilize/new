--[[
	Bolster: what lives in his Hollow (shared/Den, Kit/bolster). Only a picture on each screen, but for the shaft: whoever jumps in lands on
	his heart, and with two beats it throws her back up to the cushions.

		Bolster.new(cave) -> den        cave = client/Cave: frame, _put, lit (a flash on the picture)
		den:Step(now, at)               at = where I am, in the frame of the cave
		den:Destroy()

	- Ribs, walls and lights breathe together, once in five seconds. His heart is what lights the shaft, and one hears it from there.
	- Fluff goes from lamp to lamp. They go out by themselves, slowly; it knows which one is the darkest. When a kitten comes close it stops
	  and is glad. Whoever touches a lamp has lit it as well: when all of them burn at once his heart beats faster and the picture is there.
]]

local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Den = require(Hills.Den)

local Bolster = {}
Bolster.__index = Bolster

local C, A = CFrame.new, CFrame.Angles
local AWAY = C(0, -400, 0)
local TAU = 2 * math.pi
local WELL = Den.WELL
local BREATH, BEAT = 5.2, 1.25
local BURNS = 52 -- seconds until a lamp has gone out
local MOTES = 16
local HOP, STRIDE = 0.4, 3.4 -- seconds and studs of one hop
local WARM = Color3.fromRGB(255, 190, 110)
local sin, cos, clamp = math.sin, math.cos, math.clamp

local function lamp(parent: Instance, at: Vector3, range: number, colour: Color3): PointLight
	local part = Instance.new("Attachment")
	part.WorldPosition = at
	part.Parent = parent
	local light = Instance.new("PointLight")
	light.Range, light.Color, light.Brightness, light.Shadows = range, colour, 0, false
	light.Parent = part
	return light
end

function Bolster.new(cave: any): any
	local ctx, frame = cave.ctx, cave.frame
	local Life = ctx.World.Life
	local self = setmetatable({
		ctx = ctx,
		cave = cave,
		frame = frame,
		own = {},
		breath = {},
		lamps = {},
		hung = {},
		motes = {},
		knock = 0,
		quick = 0,
	}, Bolster)

	local function alive(name: string, at: CFrame, options: any?): any
		return Life:Add(cave:_put("bolster/" .. name, at, options), { far = 4000 })
	end
	for _, name in { "shell", "ribs", "spine" } do
		table.insert(self.breath, alive(name, C()))
	end
	self.lights = cave:_put("bolster/lights", C())
	table.insert(self.breath, Life:Add(self.lights, { far = 4000 }))
	for _, name in { "floor1", "floor2", "seams", "rim", "shaft", "scarf" } do
		cave:_put("bolster/" .. name, C())
	end
	self.heart = alive("heart", C(WELL.x, 3 - WELL.deep, WELL.z + 1))

	-- One part holds all the lamps: they are only light.
	local holder = Instance.new("Part")
	holder.Name = "HollowLamps"
	holder.Size, holder.CFrame, holder.Transparency = Vector3.one, frame, 1
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
	holder.CastShadow = false
	holder.Parent = workspace
	table.insert(self.own, holder)
	self.deep = {
		lamp(holder, frame * Vector3.new(WELL.x, -92, WELL.z), 60, Color3.fromRGB(255, 110, 110)),
		lamp(holder, frame * Vector3.new(WELL.x, -40, WELL.z), 60, Color3.fromRGB(255, 140, 110)),
		lamp(holder, frame * Vector3.new(WELL.x, 6, WELL.z), 60, Color3.fromRGB(255, 170, 110)),
	}

	for i, row in Den.Lost do
		local at = C(row[2], Den.height(row[2], row[3]) - 0.1, row[3])
		table.insert(self.lamps, {
			thing = cave:_put(row[1], at * A(0, math.rad(row[4]), 0), { scale = row[5] }),
			x = row[2],
			z = row[3],
			light = lamp(holder, frame * (at.Position + Vector3.new(0, 5, 0)), 26, WARM),
			level = if i % 3 == 0 then 0.8 else 0, -- some still burn when one comes in: so one sees what the others are for
			shown = -1,
		})
	end
	for _, row in Den.Crumbs do
		cave:_put(
			row[1],
			C(row[2], Den.height(row[2], row[3]) - 0.15, row[3]) * A(0, math.rad(row[4]), 0),
			{ scale = row[5] }
		)
	end
	for i, row in Den.Hung do
		local a = math.rad(row[2])
		local far = Den.wide(math.min(0, row[4])) * row[3]
		local at = C(WELL.x + cos(a) * far, row[4], WELL.z + sin(a) * far)
		local thing = cave:_put(row[1], at * A(0, a * 2, 0), { scale = row[5] })
		Life:Add(thing, { sway = 5, bob = 0.35, period = 6 + i % 3, far = 260 })
		table.insert(self.hung, { thing = thing, shown = -1, y = row[4] })
		-- Its thread, up to where one no longer sees it.
		local from, to = at.Position + Vector3.new(0, 8 * row[5], 0), Vector3.new(at.X, 44, at.Z)
		local thread = Instance.new("Part")
		thread.Name = "HollowThread"
		thread.Size = Vector3.new(0.14, to.Y - from.Y, 0.14)
		thread.CFrame = frame * C((from + to) / 2)
		thread.Color, thread.Material = Color3.fromRGB(255, 233, 200), Enum.Material.SmoothPlastic
		thread.Anchored, thread.CanCollide, thread.CanQuery, thread.CanTouch = true, false, false, false
		thread.CastShadow = false
		thread.Parent = workspace
		table.insert(self.own, thread)
	end
	for i = 1, MOTES do
		local mote = Instance.new("Part")
		mote.Name = "HollowMote"
		mote.Shape, mote.Size = Enum.PartType.Ball, Vector3.one * (0.35 + i % 4 * 0.12)
		mote.Material = Enum.Material.Neon
		mote.Color = ({
			Color3.fromRGB(255, 214, 120),
			Color3.fromRGB(255, 160, 140),
			Color3.fromRGB(255, 240, 200),
		})[i % 3 + 1]
		mote.Anchored, mote.CanCollide, mote.CanQuery, mote.CanTouch = true, false, false, false
		mote.CastShadow = false
		mote.Parent = workspace
		table.insert(self.own, mote)
		self.motes[i] = { part = mote, share = i / MOTES, a = i * 2.4, wide = 0.25 + i % 5 * 0.13 }
	end

	local home = Den.HOME
	cave:_put(
		"bolster/slipper",
		C(home.x, Den.height(home.x, home.z) - 0.5, home.z) * A(0, math.rad(home.turn), 0),
		{ scale = home.scale }
	)
	local a = math.rad(home.turn)
	self.fluff = {
		body = alive("fluff", AWAY, { scale = 1.1 }),
		glad = alive("fluff_glad", AWAY, { scale = 1.1 }),
		x = home.x + sin(a) * 12,
		z = home.z + cos(a) * 12,
		yaw = a,
		doing = "look",
		since = 0,
		met = -99,
	}
	return self
end

-- How bright the Neon of a thing is. The pieces come and go with the real mesh, so they are asked for each time; only when it changes.
local function shine(one: any, level: number)
	local step = math.floor(level * 24 + 0.5) / 24
	if one.shown == step and one.count == #one.thing:GetChildren() then
		return
	end
	one.shown, one.count = step, #one.thing:GetChildren()
	local tint = Color3.fromRGB(96, 74, 104):Lerp(Color3.new(1, 1, 1), step)
	local function on(part: Instance)
		if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
			part.Color = tint
		end
	end
	on(one.thing)
	for _, part in one.thing:GetDescendants() do
		on(part)
	end
end

function Bolster:_light(one: any, mine: boolean?)
	local Stage = self.ctx.Stage
	if one.level < 0.6 then
		local at = (self.frame * C(one.x, Den.height(one.x, one.z) + 5, one.z)).Position
		Stage.Sound:Play("light", { at = at })
		Stage.Fx:Burst("sparkle", at, { size = 1.6 })
		if mine then
			self.fluff.met = -99 -- it has seen that
		end
	end
	one.level = 1
	-- All of them at once: he feels it.
	local least = 1
	for _, other in self.lamps do
		least = math.min(least, other.level)
	end
	if least > 0.3 and self.quick <= 0 then
		self.quick = 14
		self.cave.lit = self.now
		Stage.Sound:Voice(self.cave.row.line, "purr", { kg = 4000, volume = 0.7 })
	end
end

function Bolster:_fluff(now: number, dt: number, at: Vector3)
	local one, Stage = self.fluff, self.ctx.Stage
	local s = now - one.since
	local function begin(what: string)
		one.doing, one.since = what, now
	end
	local mx, mz = at.X - one.x, at.Z - one.z
	local far = math.sqrt(mx * mx + mz * mz)
	local y, tall, look = 0, 1, nil
	if one.doing ~= "glad" and one.doing ~= "hop" and far < 11 and at.Y > -2 and now - one.met > 16 then
		one.met = now
		begin("glad")
		Stage.Sound:Play(
			"squeak",
			{ at = (self.frame * C(one.x, 3, one.z)).Position, pitch = 1.5, volume = 0.7 }
		)
		s = 0
	end
	if one.doing == "look" then
		-- Which one is the darkest? The way there counts a little.
		local best, least = nil, 0.62
		for _, lamp_ in self.lamps do
			local way = math.sqrt((lamp_.x - one.x) ^ 2 + (lamp_.z - one.z) ^ 2)
			local worth = lamp_.level + way / 400
			if worth < least then
				best, least = lamp_, worth
			end
		end
		tall = 1 + 0.05 * sin(now * 3)
		if best and s > 0.5 then
			one.goal = best
			begin("hop")
			s = 0
		end
	end
	if one.doing == "hop" then
		local goal = one.goal
		if s == 0 or s >= HOP then
			local left = math.sqrt((goal.x - one.x) ^ 2 + (goal.z - one.z) ^ 2)
			if left < 6.5 then
				begin("light")
				s = 0
			else
				local tx, tz = Den.way(one.x, one.z, goal.x, goal.z)
				local dx, dz = tx - one.x, tz - one.z
				local long = math.max(0.01, math.sqrt(dx * dx + dz * dz))
				one.fx, one.fz = one.x, one.z
				one.tx, one.tz =
					one.x + dx / long * math.min(STRIDE, long), one.z + dz / long * math.min(STRIDE, long)
				one.look = math.atan2(dx, dz)
				begin("hop")
				s = 0
			end
		end
		if one.doing == "hop" then
			local u = clamp(s / HOP, 0, 1)
			one.x, one.z = one.fx + (one.tx - one.fx) * u, one.fz + (one.tz - one.fz) * u
			y = 1.9 * 4 * u * (1 - u)
			tall = 1
				+ 0.2 * sin(u * math.pi)
				- 0.24 * math.exp(-((u - 0.02) * 9) ^ 2)
				- 0.2 * math.exp(-((u - 1) * 9) ^ 2)
			look = one.look
		end
	end
	if one.doing == "light" then
		look = math.atan2(one.goal.x - one.x, one.goal.z - one.z)
		-- Down, up on its toes with the pea held high, and there it is.
		tall = if s < 0.25 then 1 - 0.3 * s / 0.25 else 1 + 0.3 * math.exp(-(s - 0.45) ^ 2 * 40)
		y = if s > 0.3 and s < 0.6 then 1.6 * sin((s - 0.3) / 0.3 * math.pi) else 0
		if s > 0.45 and one.goal.level < 1 and not one.did then
			one.did = true
			self:_light(one.goal)
		elseif s > 0.95 then
			one.did = nil
			begin("look")
		end
	elseif one.doing == "glad" then
		look = math.atan2(mx, mz)
		local u = s / 0.34 % 1
		y = if s < 1.36 then 1.5 * 4 * u * (1 - u) else 0
		tall = if s < 1.36 then 1 + 0.16 * sin(u * TAU) else 1 + 0.04 * sin(now * 4)
		if s > 2.2 then
			begin("look")
		end
	end
	if look then
		local turn = (look - one.yaw + math.pi) % TAU - math.pi
		one.yaw += turn * math.min(1, dt * 12)
	end
	local place = self.frame * C(one.x, Den.height(one.x, one.z) + y, one.z) * A(0, one.yaw, 0)
	local size = Vector3.new(1 / math.sqrt(tall), tall, 1 / math.sqrt(tall))
	local glad = one.doing == "glad"
	one.body:Move(if glad then AWAY else place)
	one.glad:Move(if glad then place else AWAY);
	(if glad then one.glad else one.body):Stretch(size)
end

-- Down the shaft and up again.
function Bolster:_fall(now: number, at: Vector3)
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	local over = Den.over(at.X, at.Z)
	if over and at.Y < 1.5 + Den.bottom(at.X, at.Z) and now - (self.thrown or -9) > 0.6 then
		self.thrown, self.stage = now, 1
		self.kick = now
		self.cave.lit = now
		Mount:Fling(170)
		local where = (self.frame * C(at)).Position
		Stage.Sound:Play("bounce", { at = where, pitch = 0.7 })
		Stage.Sound:Play("heart", { at = where })
		Stage.Fx:Burst("sparkle", where, { size = 4 })
		Stage.Camera:Shake(0.1)
	elseif self.stage == 1 and at.Y > -50 then
		self.stage, self.kick = 2, now
		Mount:Fling(150)
		Stage.Sound:Play("whoosh", { at = (self.frame * C(at)).Position })
	elseif self.stage == 2 and at.Y > 0 then
		-- And over the rim, to the side the scarf hangs down.
		self.stage = nil
		local way = self.frame:VectorToWorldSpace(Vector3.new(-at.X, 0, 26))
		Mount:Fling(88, way.X, way.Z)
	elseif self.stage and now - self.thrown > 4 then
		self.stage = nil
	end
end

function Bolster:Step(now: number, at: Vector3)
	local Stage = self.ctx.Stage
	local dt = clamp(now - (self.now or now), 0, 0.1)
	self.now = now

	-- He breathes in quicker than out.
	local u = now / BREATH % 1
	local air = if u < 0.4 then sin(u / 0.4 * math.pi / 2) else 0.5 + 0.5 * cos((u - 0.4) / 0.6 * math.pi)
	local size = Vector3.new(1 + 0.016 * air, 1 + 0.03 * air, 1)
	for _, one in self.breath do
		one:Stretch(size)
	end
	if u < 0.4 and not self.inhaled then
		Stage.Sound:Play("breath", { volume = 0.16, pitch = 0.45 })
	end
	self.inhaled = u < 0.4

	-- Two knocks and a rest; faster for a while when all the lamps burn.
	self.quick = math.max(0, self.quick - dt)
	self.pulse = (self.pulse or 0) + dt * (if self.quick > 0 then 1.55 else 1)
	local kick = math.exp(-math.max(0, now - (self.kick or -99)) * 3)
	local beat = math.max(Den.beat(self.pulse), kick)
	local part = self.pulse % BEAT
	local knock = if part < 0.27 then 1 else 2
	if knock ~= self.knock then
		self.knock = knock
		local near = clamp(1 - Vector3.new(at.X - WELL.x, 0, at.Z - WELL.z).Magnitude / 90, 0.25, 1)
		Stage.Sound:Play(
			"thud",
			{ volume = (if knock == 1 then 0.34 else 0.22) * near, pitch = if knock == 1 then 0.55 else 0.48 }
		)
	end
	self.heart:Stretch(Vector3.new(1 + 0.12 * beat, 1 + 0.28 * beat, 1 + 0.12 * beat))
	self.deep[1].Brightness = 1.4 + 2.6 * beat
	self.deep[2].Brightness = 0.8 + 1.7 * beat
	self.deep[3].Brightness = 0.7 + 1.1 * beat
	self.string = self.string or { thing = self.lights, shown = -1 }
	shine(self.string, 0.72 + 0.28 * beat)

	for _, one in self.hung do
		-- The beat climbs the shaft: the deepest ones have it first.
		shine(one, 0.62 + 0.38 * math.max(Den.beat(self.pulse - (one.y + 100) / 500), kick))
	end
	for _, one in self.lamps do
		one.level = math.max(0, one.level - dt / BURNS)
		if (at.X - one.x) ^ 2 + (at.Z - one.z) ^ 2 < 7 * 7 and at.Y > -2 and one.level < 0.95 then
			if one.level < 0.6 then
				self:_light(one, true)
			end
			one.level = 1
		end
		local bright = math.min(1, one.level * 1.6)
		shine(one, bright)
		one.light.Enabled = bright > 0.03
		one.light.Brightness = 1.7 * bright
	end
	for _, one in self.motes do
		one.share = (one.share + dt * (if self.quick > 0 then 0.09 else 0.045)) % 1
		local y = -108 + 142 * one.share
		local a = one.a + now * 0.35
		local far = Den.wide(math.min(0, y)) * one.wide * (1 + 0.3 * sin(now * 0.7 + one.a))
		local fade = math.min(1, one.share * 12, (1 - one.share) * 7)
		one.part.CFrame = self.frame * C(WELL.x + cos(a) * far, y, WELL.z + sin(a) * far)
		one.part.Transparency = 1 - fade * (0.7 + 0.3 * beat)
	end
	self:_fluff(now, dt, at)
	self:_fall(now, at)
end

-- The things of the kit are dropped by the cave.
function Bolster:Destroy()
	for _, part in self.own do
		part:Destroy()
	end
	table.clear(self.own)
end

return Bolster

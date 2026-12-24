--[[
	Fighter: one monster of the ring with its four bodies, its stars and its lights.

		Fighter.new(ctx, { line, who = "me" | "it", colour, folder }) -> fighter
		fighter:Ready() -> bool               are all four bodies there
		fighter:Set(size, home, turn)         is that size there, at once
		fighter:Pop(size, home, turn)         pops into another body and arrives in 0.25 s; settles until 0.5 s
		fighter.pose = { at, turn, pitch, roll, spin, press, mid } | nil      a clash moves it (Clashes); nil = at home
		fighter:Act(name, seconds)            an act of its body
		fighter:Stars(count)                  how many circle its head
		fighter:Lights(count)                 how many lights circle it
		fighter:Step(dt)
		fighter.body, .size, .tall (studs right now), .at

	The four bodies are made once; three of them wait under the ground. Not with level "off": that gives the mesh back, and a
	fetched one lies at 0, 0, 0 for a frame, which is where the lens is. A pop only swaps them, so it costs nothing.
	A hill has small clouds around its shoulders: nobody else has, so nobody takes a house for a hill. They pass behind it, never over its face.
]]

local Places = require(game:GetService("ReplicatedStorage").Systems.RingLab.Places)
local Track = require(script.Parent.Track)

local at = Track.at
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, pi, sin, cos = math.rad, math.pi, math.sin, math.cos
local AWAY = CFrame.new(0, -9000, 0)
local GOLD = Color3.fromRGB(255, 196, 46)

local Fighter = {}
Fighter.__index = Fighter
Fighter.POP = 0.25
Fighter.SETTLE = 0.5

function Fighter.new(ctx, options)
	local self = setmetatable({
		ctx = ctx,
		who = options.who,
		line = options.line,
		folder = options.folder,
		bodies = {},
		fits = {},
		size = 1,
		home = Vector3.zero,
		turn = 0,
		at = Vector3.zero,
		tall = 4,
		pose = nil :: any,
		pop = nil :: any,
		t = 0,
		stars = {},
		lights = {},
		starCount = 0,
		lightCount = 0,
		going = 0,
	}, Fighter) :: any
	for form = 1, 4 do
		local body = ctx.Critters.New({
			line = options.line,
			form = form,
			size = Places.SIZES[form],
			still = true,
			own = true,
			quiet = true,
			detail = "full",
		})
		body:Place(C(20 * form, 0, -40 * form)) -- in sight: a body too far away is never fetched
		self.bodies[form] = body
		-- An old body says 1 and means it; one of the workshop says what it has: the head, everything, how high it floats.
		local kit = body.rig.kit
		local data = kit and kit.data
		self.fits[form] = if data
			then Places.fit(data.marks.crown[2], (data.high or data.bodyHigh)[2], (data.hover or 0) * kit.leg)
			else 1
	end
	-- A round patch in its own colour: who is who, and where the smallest one stands.
	local pad = Instance.new("Part")
	pad.Name = "Pad"
	pad.Shape = Enum.PartType.Cylinder
	pad.Material, pad.Color = Enum.Material.SmoothPlastic, options.colour
	pad.Anchored, pad.CanCollide, pad.CanQuery, pad.CanTouch, pad.CastShadow =
		true, false, false, false, false
	pad.Parent = options.folder
	self.pad = pad
	return self
end

-- Are all four there? Then three are put away.
function Fighter:Ready(): boolean
	if self.ready then
		return true
	end
	for _, body in self.bodies do
		if not body.mesh then
			return false
		end
	end
	for form, body in self.bodies do
		if form ~= self.size then
			self:_away(body)
		end
	end
	self.ready = true
	return true
end

function Fighter:_away(body)
	body:Stop()
	body:Place(C(0, -300, -150))
end

-- studs: as tall as it shall look.
function Fighter:_resize(body, studs: number)
	body:Resize(studs * self.fits[table.find(self.bodies, body)], 0)
end

function Fighter:_wear(size: number)
	-- The old one goes a frame later (Step), when the new one has its pose.
	if self.body and self.body ~= self.bodies[size] then
		if self.old and self.old ~= self.bodies[size] then
			self:_away(self.old)
		end
		self.old = self.body
	end
	self.body = self.bodies[size]
	self.body.press = 1
	self.body:Place(C(self.at))
	if self.rival then
		local rival = self.rival
		self.body:LookAt(function()
			return rival.at + V(0, rival.tall * 0.75, 0)
		end)
	end
end

function Fighter:Set(size: number, home: Vector3, turn: number)
	self.size, self.home, self.turn, self.at = size, home, turn, home
	self.tall = Places.SIZES[size]
	self.pop, self.pose = nil, nil
	self:_wear(size)
	self:_resize(self.body, self.tall)
end

function Fighter:Act(name: string, seconds: number?)
	return self.body:Do(name, { seconds = seconds })
end

function Fighter:Pop(size: number, home: Vector3, turn: number)
	if self.pop and not self.pop.swapped then
		self:_wear(self.pop.to)
	end
	-- The new body waits under the ground: one that was put away still has the pose of last time for one frame.
	if size ~= self.size then
		local new = self.bodies[size]
		self:_resize(new, Places.SIZES[size])
		new:Place(C(home - V(0, 300, 0)))
	end
	self.pop = {
		t = 0,
		from = self.size,
		to = size,
		start = self.at,
		turn = self.turn,
		swapped = false,
		landed = false,
	}
	self.body:Stop()
	self.pose = nil
	self.size, self.home, self.turn = size, home, turn
	local stage = self.ctx.Stage
	local bigger = size > self.pop.from
	self.pop.up = bigger
	if size ~= self.pop.from then
		stage.Sound:Play(
			if bigger then "jump" else "slide",
			{ at = self.at, pitch = if bigger then 0.9 else 1.4, volume = 0.5 }
		)
	end
end

-- The two bodies stand in different rows of the picture (Places). The new one is there at once, but only as tall as looks
-- like the old one from the lens; so on the screen it swells or shrinks on the spot, and nobody flies through the lens.
function Fighter:_popping(dt: number, eye: Vector3): any
	local pop, stage = self.pop, self.ctx.Stage
	pop.t += dt
	local t, up = pop.t, pop.up
	local h0, h1 = Places.SIZES[pop.from], Places.SIZES[pop.to]
	local ratio = (self.home - eye).Magnitude / math.max(1, (pop.start - eye).Magnitude)
	local swap = if up then 0.07 else 0.12
	if t >= swap and not pop.swapped then
		pop.swapped = true
		self:_wear(pop.to)
		if not up and pop.to ~= pop.from then
			-- The large body goes up in a cloud, and out of it falls the small one.
			stage.Fx:Burst("poof", self.home + V(0, h1 * 0.9, 0), { size = -self.home.Z * 0.035 })
			stage.Sound:Play("pop", { at = self.home, pitch = 1.7 - 0.2 * pop.to, volume = 0.9 })
		end
	end
	if t >= Fighter.POP - 0.03 and not pop.landed then
		pop.landed = true
		if up then
			stage.Fx:Burst("dust", self.home, { size = -self.home.Z * 0.022 })
			stage.Fx:Wave(self.home, { size = -self.home.Z * 0.045 })
			stage.Sound:Play(
				if pop.to >= 3 then "thud" else "land",
				{ at = self.home, pitch = 1.5 - 0.22 * pop.to }
			)
			stage.Camera:Shake(0.05 + 0.1 * pop.to)
			stage.Camera:Kick({ fov = 1 + pop.to })
			stage.Buzz(if pop.to >= 3 then "heavy" else "medium")
		else
			stage.Fx:Burst("dust", self.home, { size = -self.home.Z * 0.02 })
			stage.Sound:Play("bounce", { at = self.home, pitch = 1.8 - 0.25 * pop.to, volume = 0.7 })
			stage.Buzz("light")
		end
	end
	if t >= Fighter.SETTLE then
		self.pop = nil
		self.tall = h1
		self:_resize(self.body, h1)
		return nil
	end
	local tall, press, hop
	local spin, where = 0, if t < swap then pop.start else self.home
	if up then
		-- Up: crouch, burst out of itself, too tall, sit down heavily, settle.
		tall = if t < swap
			then h0
			else at(t, { swap, h0 * ratio, "out", 0.19, h1 * 1.12, 0.27, h1 * 0.97, 0.38, h1 })
		press = if t < swap
			then at(t, { 0, 1, "out", swap, 0.5 })
			else at(t, {
				swap,
				0.75,
				"out",
				0.15,
				1.38,
				"in",
				0.23,
				0.98,
				"out",
				0.28,
				0.68,
				0.37,
				1.12,
				0.44,
				0.96,
				0.5,
				1,
			})
		hop = 0.16 * h1 * Track.arc((t - swap) / (0.23 - swap))
	else
		-- Down: pulled long and thin, whirls into itself, then a small one falls out and bounces twice.
		tall = if t < swap then at(t, { 0, h0, "in", swap, h1 / ratio * 1.2 }) else h1
		press = if t < swap
			then at(t, { 0, 1, "out", 0.05, 1.4, swap, 1.9 })
			else at(t, { swap, 1.5, 0.22, 1.25, "out", 0.27, 0.45, 0.34, 1.3, 0.41, 0.8, 0.5, 1 })
		hop = if t < swap
			then at(t, { 0, 0, "out", swap, h1 / ratio * 1.1 })
			else at(t, { swap, h1 * 1.1, "in", 0.24, 0 }) + 0.5 * h1 * Track.arc((t - 0.27) / 0.14)
		spin = at(t, { 0, 0, "in", swap, 300, "out", 0.26, 720 })
	end
	self.tall = tall
	self:_resize(self.body, tall)
	return {
		at = V(where.X, hop, where.Z),
		turn = pop.turn + (self.turn - pop.turn) * at(t, { 0.05, 0, "both", 0.24, 1 }) + spin,
		press = press,
	}
end

-- A star as large as it has to be in this row. The kit sets the scale of a thing when its real form arrives, so another
-- size is another thing.
function Fighter:_star(one, scale: number)
	local kit = self.ctx.World.Kit
	if one.thing then
		kit:Drop(one.thing)
	end
	one.scale = scale
	one.thing = kit:Put("toon/star", AWAY, { parent = self.folder, shadow = false, scale = scale })
end

local CLOUDS = { { 0.1, 0.62, 1 }, { 2.4, 0.5, 0.75 }, { 3.9, 0.7, 0.85 }, { 5.3, 0.44, 0.6 } } -- angle, height, size

function Fighter:_clouds(where: Vector3, tall: number)
	local hill = Places.SIZES[4]
	local on = self.size == 4 and not (self.pop and not self.pop.swapped)
	if on and not self.clouds then
		self.clouds = {}
		for i, cloud in CLOUDS do
			self.clouds[i] = self.ctx.World.Kit:Put(
				"toon/puffy",
				AWAY,
				{ parent = self.folder, shadow = false, scale = hill * 0.0075 * cloud[3] }
			)
		end
	end
	for i, thing in self.clouds or {} do
		local cloud = CLOUDS[i]
		local a = cloud[1] + self.t * 0.22
		thing:PivotTo(if on then C(where + V(cos(a) * 0.56, cloud[2], -0.42) * tall) * A(0, -a, 0) else AWAY)
	end
end

function Fighter:Stars(count: number)
	self.starCount = count
	while #self.stars < count do
		table.insert(self.stars, { born = self.t })
	end
	for i, one in self.stars do
		if i > count and one.thing then
			one.thing:PivotTo(AWAY)
		elseif i == count then
			one.born = self.t
		end
	end
end

function Fighter:Lights(count: number)
	self.lightCount = count
	while #self.lights < count do
		local orb = Instance.new("Part")
		orb.Name = "Light"
		orb.Shape = Enum.PartType.Ball
		orb.Material = Enum.Material.Neon
		orb.Color = Color3.new(GOLD.R * 0.62, GOLD.G * 0.62, GOLD.B * 0.62)
		orb.Anchored, orb.CanCollide, orb.CanQuery, orb.CanTouch, orb.CastShadow =
			true, false, false, false, false
		orb.Parent = self.folder
		table.insert(self.lights, orb)
	end
	for i, orb in self.lights do
		if i > count then
			orb.CFrame = AWAY
		end
	end
end

-- The top of its head, in the world.
function Fighter:Head(): Vector3
	return (self.body.place * self.body:Local("head")).Position
end

function Fighter:Light(index: number): Vector3
	return self.lights[index].Position
end

function Fighter:Step(dt: number, eye: Vector3)
	self.t += dt
	local body = self.body
	if self.old and self.old ~= body then
		self:_away(self.old)
	end
	self.old = nil
	local pose = if self.pop then self:_popping(dt, eye) else nil
	body = self.body
	pose = pose or self.pose or { at = self.home, turn = self.turn }
	local tall = self.tall * (pose.tall or 1)
	if pose.tall or self.wasTall then
		self:_resize(body, tall)
		self.wasTall = pose.tall
	end
	self.at = pose.at
	body.press = pose.press or 1
	-- Legs run when it is carried over the ground (Critter:_walk lets the speed run out by itself).
	if pose.run then
		body.speed = pose.run
	end
	local turned = A(0, rad(pose.turn) + pi, 0)
	local tilt = CFrame.identity
	if (pose.pitch or 0) ~= 0 or (pose.roll or 0) ~= 0 then
		local mid = tall * (pose.mid or 0.45)
		tilt = C(0, mid, 0) * A(rad(pose.pitch or 0), 0, rad(pose.roll or 0)) * C(0, -mid, 0)
	end
	body:Place(C(pose.at) * turned * tilt)
	body.now = true

	local away = (eye - pose.at).Magnitude
	local wide = tall * 1.05 / math.sqrt(math.max(0.2, body.press))
	self.pad.Size = V(0.12, wide, wide)
	self.pad.CFrame = C(pose.at.X, 0.05, pose.at.Z) * A(0, 0, pi / 2)

	self:_clouds(pose.at, tall)

	local head = self:Head()
	for i = 1, self.starCount do
		local one = self.stars[i]
		local age = self.t - one.born
		local a = self.t * 3.4 + i / self.starCount * 2 * pi
		local r = math.max(0.24 * tall, away * 0.045)
		local scale = away * 0.026
		if not one.thing or math.abs(one.scale - scale) > 0.15 * scale then
			self:_star(one, scale)
		end
		local rise = at(age, { 0, -0.12, "back", 0.25, 0 }) * away
		one.thing:PivotTo(
			C(head + V(cos(a) * r, 0.2 * tall + away * 0.012 + rise + 0.25 * sin(self.t * 6 + i), sin(a) * r))
				* A(0, self.t * 4, rad(12))
		)
	end
	for i = 1, self.lightCount do
		local a = -self.t * 1.3 + i / self.lightCount * 2 * pi
		local r = tall * 0.62 + away * 0.02
		local size = away * 0.022
		local orb = self.lights[i]
		orb.Size = V(size, size, size)
		orb.CFrame =
			C(pose.at + V(cos(a) * r, tall * 0.42 + 0.06 * tall * sin(self.t * 2.6 + i * 2), sin(a) * r))
	end
end

function Fighter:Destroy()
	for _, body in self.bodies do
		body:Destroy()
	end
	for _, one in self.stars do
		if one.thing then
			self.ctx.World.Kit:Drop(one.thing)
		end
	end
	for _, orb in self.lights do
		orb:Destroy()
	end
	for _, thing in self.clouds or {} do
		self.ctx.World.Kit:Drop(thing)
	end
	self.pad:Destroy()
end

return Fighter

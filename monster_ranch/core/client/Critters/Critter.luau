--[[
	Critter: one pet. The public methods are listed in init.luau; the methods with an underscore belong to World.

	Two halves. `_move(dt)` runs every frame and says where she is: walking, following, leaping, growing. `_pose(dt)`
	runs as often as her size on the screen is worth and says what her body does: it adds up breathing, steps, acts and
	looking (Moves, Acts), lets Pose write the bones, and puts everything that hangs on her in its place.
	All parts of a pet are anchored; what moves goes through one BulkMoveTo for all pets (World).

	There are two kinds of bodies. The old ones are one uploaded mesh moved by Moves, Acts and Pose. A form that came
	from the workshop has a Puppet instead (`self.puppet`): everything about where she is stays here, how she looks doing
	it is the puppet's.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laws = require(ReplicatedStorage.Content.Laws)
local Lines = require(ReplicatedStorage.Content.Lines)
local Coats = require(ReplicatedStorage.Content.Coats)
local Spring = require(ReplicatedStorage.Packages.Spring)

local Acts = require(script.Parent.Acts)
local Handle = require(script.Parent.Handle)
local Here = require(script.Parent.Here)
local Looks = require(script.Parent.Looks)
local Moves = require(script.Parent.Moves)
local Pose = require(script.Parent.Pose)
local Puppet = require(script.Parent.Puppet)
local Rig = require(script.Parent.Rig)
local Show = require(script.Parent.Show)
local Stuffs = require(script.Parent.Stuffs)
local Wear = require(script.Parent.Wear)

local Critter = {}
Critter.__index = Critter

local v3, cf3 = Vector3.new, CFrame.new
local clamp, sqrt, max, min, abs, exp = math.clamp, math.sqrt, math.max, math.min, math.abs, math.exp
local sin, cos, atan2, pi = math.sin, math.cos, math.atan2, math.pi
local TAU, ZERO = 2 * pi, Vector3.zero
local GRAVITY = 60 -- of the leaps she decides on herself; told jumps take the time they are given

local MOODS = { -- joy: tail and little hops; droop: how low the head hangs; lids: how far they are shut
	calm = { joy = 0, droop = 0, lids = 0, quick = 1 },
	happy = { joy = 0.6, droop = -0.06, lids = 0, quick = 1.1 },
	excited = { joy = 1, droop = -0.1, lids = 0, quick = 1.3 },
	hungry = { joy = 0.3, droop = 0.05, lids = 0, quick = 1.05 },
	sleepy = { joy = 0, droop = 0.22, lids = 0.45, quick = 0.75 },
	sad = { joy = 0, droop = 0.32, lids = 0.2, quick = 0.8 },
	scared = { joy = 0, droop = 0.12, lids = 0, quick = 1.5 },
	proud = { joy = 0.35, droop = -0.16, lids = 0.12, quick = 0.9 },
	dizzy = { joy = 0, droop = 0.14, lids = 0, quick = 0.8 },
}

local function wrap(angle: number): number
	return (angle + pi) % TAU - pi
end

local function yawOf(cf: CFrame): number
	local look = cf.LookVector
	return atan2(-look.X, -look.Z)
end

local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- ─── Birth and end ───────────────────────────────────────────────────────────────────

function Critter.new(world, options)
	world.made += 1
	local line = options.line
	local kg = options.kg or (if options.form then Laws.FORMS[options.form].kg * 1.6 + 20 else 20)
	local form = options.form or Laws.form(kg)
	local rng = world.rng
	local self = setmetatable({
		world = world,
		id = world.made,
		line = line,
		row = Lines.ById[line],
		form = form,
		kg = kg,
		own = options.own ~= false,
		role = options.role, -- "close", "ridden", "tail", "hill": who counts in a crowd (World:_crowded)
		detail = options.detail, -- "full" or "light" keeps it that way
		still = options.still == true, -- no ideas of her own
		quiet = options.quiet == true, -- no sound, dust or shaking ground
		portrait = options.portrait, -- in a frame: true, then her Picture
		level = nil :: string?,
		every = 1 / 60,
		since = rng:Next() / 30,
		place = CFrame.identity,
		placed = false,
		moved = true,
		speed = 0,
		turn = 0,
		mood = MOODS.calm,
		moodName = "calm",
		acts = {},
		squashX = 0,
		squashV = 0,
		shrink = 1,
		override = options.size,
		parts = {},
		locals = {},
		count = 0,
		hitLocal = CFrame.identity,
		anchors = {},
		held = {},
		gone = false,
	}, Critter) :: any
	assert(self.row, "Critters: there is no line called " .. tostring(line))

	self.model = Instance.new("Model")
	self.model.Name = line
	-- What is touched and looked for: the body itself is left out of ray casts, they would hit its rest pose.
	local hit = Instance.new("Part")
	hit.Name = "Hit"
	hit.Transparency = 1
	hit.Anchored = true
	hit.CanCollide, hit.CanTouch = false, false
	hit.CanQuery = true
	hit.CastShadow = false
	hit.Parent = self.model
	self.model.PrimaryPart = hit
	self.hit = hit

	self.body = {
		t = rng:Next() * 40,
		seed = rng:Next(),
		wing = rng:Next() * TAU,
		flap = 0,
		phase = rng:Next(),
		run = 0,
		leap = 1,
		way = 0,
		yaw = 0,
		pitch = 0,
		tilt = 0,
		joy = 0,
		happy = 0,
		lidL = 0,
		lidR = 0,
		beat = 0,
		mouthful = 1,
		gulp = { -99, -99, -99 },
		full = false,
		force = ZERO,
		twist = 0,
		coarse = 0.004,
	}
	self.yawV, self.pitchV, self.tiltTo = 0, 0, 0
	self.nextLook = rng:Next() * 2
	self.nextBlink = rng:Next() * 3
	self.blinkAt = -9
	self.nextIdea = 4 + rng:Next() * 9
	self.gulpSlot = 1

	if self.own or self.portrait or options.detail == "full" then
		Here.want(self.line)
	end
	self:_wearForm(form)
	self.height, self.heightV = self:_wanted(), 0
	self:_scale()

	self.looks = Looks.new(self)
	self.wear = Wear.new(self)
	self.coat = options.coat and Coats.ById[options.coat]
	self.stuff = options.stuff
	self.dress = self:Clothe(self.form)
	self.rank = options.rank or 0
	self.outfit = options.outfit or {}
	-- Lamp, sparks and the small companion of a coat: for the nearest ones only (World:_shine).
	self.glow = if self.coat and (self.portrait or self.own or options.detail == "full") then 2 else 0
	self.looks:Coat(self.coat)
	self.wear:Dress()
	self.model.Parent = options.parent or world.folder
	-- A body from the workshop begins with its small copy: the step ranks her at once, and most of a herd never need the other.
	self:_level(options.detail or (if self.puppet and not self.portrait then "light" else "full"))
	if options.mood then
		self:Mood(options.mood)
	end
	return self
end

-- Everything that belongs to a form: the rig and room for its bones.
function Critter:_wearForm(form: number)
	self.form, self.next = form, nil
	self.waiting = not Here.of(self.line) -- her own bones are on their way: until then she is a blob (_arrive)
	self.name = Rig.formOf(self.line, form)
	local rig = Rig.get(self.name)
	self.rig = rig
	local b = self.body
	b.rig = rig
	local n = rig.n
	b.r, b.o = table.create(n, ZERO), table.create(n, ZERO)
	b.lastR, b.lastE = table.create(n, ZERO), table.create(n, ZERO)
	b.at = table.create(n, CFrame.identity)
	local legs = #rig.legs
	b.fz, b.fy, b.fc, b.free =
		table.create(legs, 0), table.create(legs, 0), table.create(legs, 0), table.create(legs, 0)
	b.softX, b.softV = table.create(#rig.soft, ZERO), table.create(#rig.soft, ZERO)
	b.scale, b.kWritten, b.kBuilt, b.resized = Vector3.one, 0, 1, true
	b.pivot = v3(0, rig.low.Y + rig.tall * 0.4, 0)
	b.bones = nil
	b.body = CFrame.identity
	Pose.clear(b)
	for i = 1, #rig.core do
		b.at[rig.core[i]] = cf3(rig.p[rig.core[i]])
	end
	self.lag, self.roWas = ZERO, ZERO
	self.settle = true
	self.refit = self.portrait ~= nil
	if self.puppet then
		self.puppet:Destroy()
		self.puppet = nil
	end
	self.dress = self:Clothe(form)
	if rig.kit then
		self.puppet = Puppet.new(self)
		self.walkSpeed, self.runSpeed = rig.speeds[1], rig.speeds[2]
	else
		self.walkSpeed, self.runSpeed = Moves.speeds(rig)
	end
end

-- The files of her line may have come (World:_rank asks): now she gets her own bones, and hatches as soon as her body is made.
function Critter:_arrive()
	if not Here.of(self.line) then
		return
	end
	self:_wearForm(self.form)
	self.hitK = nil
	self:_scale()
	for _, act in self.acts do
		act.stopping, act.w = true, 0
	end
	if self.level ~= "off" then
		self:_fetch()
	end
end

-- What Meshes makes her body of in this form (Stuffs): nil = as she was built. The old bodies know no stuff yet.
function Critter:Clothe(form: number, stuff: string?): any
	stuff = stuff or self.stuff
	return if stuff and Rig.get(Rig.formOf(self.line, form)).kit then Stuffs.dress(self.line, stuff) else nil
end

-- Whether she still waits for this body: Meshes makes none that nobody wants any more.
function Critter:Wants(key: string): boolean
	local Meshes = self.world.meshes
	local next = self.next
	return Meshes.key(self.name, false, self.dress) == key
		or Meshes.key(self.name, true, self.dress) == key
		or next ~= nil and (Meshes.key(next, false, self.dress) == key or Meshes.key(next, true, self.dress) == key)
		or self.bath ~= nil and self.bath.wants[key] ~= nil
end

function Critter:_wanted(): number
	return self.override or Laws.bodyStuds(self.kg)
end

function Critter:_scale()
	local h = self.height * self.shrink
	self.body.k = h * self.rig.scale / self.rig.tall
	-- Big is slow: everything that swings or steps goes with the root of the height, like real legs do.
	local pace = clamp(sqrt(3 / max(self.height, 0.1)), 0.26, 1.35)
	self.pace = pace * (if self.form == 4 then 0.85 else 1) * (if self.manner then self.manner.pace else 1)
	self.body.pace = self.pace
end

function Critter:Destroy()
	if self.gone then
		return
	end
	self.gone = true
	if self.bath then
		self.bath:Destroy(true)
	end
	for _, act in self.acts do
		act.handle:_finish(true)
	end
	table.clear(self.acts)
	if self.goal and self.goal.handle then
		self.goal.handle:_finish(true)
	end
	if self.show then
		Show.stop(self)
	end
	self.wear:Destroy()
	self.looks:Destroy()
	if self.puppet then
		self.puppet:Destroy()
	end
	self:_openEyes()
	self.world:Forget(self)
	self.world.meshes:Forget(self)
	self.model:Destroy()
	table.clear(self.parts)
	table.clear(self.held)
	self.body.bones = nil
end

-- ─── The mesh ────────────────────────────────────────────────────────────────────────

-- level: "full", "light" or "off".
function Critter:_level(level: string)
	if self.level == level then
		return
	end
	self.level = level
	self.body.full = level == "full"
	self.settle = true
	if level == "off" and self.next then
		self:_popNow(self.form) -- nobody sees it
	end
	if level == "off" or not self.puppet then
		self:_drop() -- a body from the workshop stays until the other copy is there
	end
	if level == "off" then
		self:_openEyes()
		self.model.Parent = nil
		self.away = true
	elseif self.away then
		self.away = false
		self.model.Parent = self.home or self.world.folder
	end
	self.looks:Level(level)
	self.wear:Level(level)
	if level ~= "off" then
		self:_fetch()
	end
end

function Critter:_drop()
	if self.mesh then
		if self.puppet then
			self.puppet:Strip()
		else
			self.mesh:Destroy()
		end
		self.mesh = nil
		self.body.bones = nil
	end
end

function Critter:_fetch()
	if self.waiting then
		self.egg = self.egg or Wear.egg(self)
		return
	end
	local name, light, dress = self.name, self.level == "light", self.dress
	local meshes = self.world.meshes
	-- standIn: the light copy, shown near until the full one is there.
	local function put(template, standIn: boolean?)
		if self.gone or self.name ~= name or self.dress ~= dress or self.level == "off" then
			return
		end
		if not standIn and (self.level == "light") ~= light then
			return
		end
		local copy = light or standIn == true
		if self.mesh then
			if standIn or not self.puppet or self.light == copy and self.worn == dress then
				return
			end
			self:_drop()
		end
		self.light = copy
		self.worn = dress
		self:_behave()
		local b, puppet = self.body, self.puppet
		local mesh, bones
		if puppet then
			mesh = puppet:Wear(template)
			puppet:Shadow(not light or self.height > 6)
		else
			mesh, bones = meshes:Clone(template, name, b.k)
			mesh.CastShadow = not light or self.height > 6
		end
		self.mesh = mesh
		b.bones, b.kBuilt = bones, b.k
		for i = 1, self.rig.n do
			b.lastR[i], b.lastE[i] = ZERO, ZERO
		end
		b.resized = true
		self.fresh, self.now = true, true -- as it was built all her eyes and mouths lie on her face: posed before anybody sees it
		self.looks:Paint()
		if self.egg then
			self.egg:Destroy()
			self.egg = nil
			self:Squash(-0.14) -- she hatches out of the blob with a wobble
		end
		if self.hidden then
			mesh.Transparency = 1
		end
		if not puppet then
			mesh.Parent = self.model
		end
	end
	if self.puppet and self.mesh and self.light == light and self.worn == dress then
		return
	end
	if self.puppet and not light and not self.mesh and not meshes:Has(name, false, dress) then
		local small = meshes:Get(name, true, function(template)
			put(template, true)
		end, dress, self)
		if small then
			put(small, true)
		end
	end
	local template = meshes:Get(name, light, put, dress, self)
	if template then
		put(template)
	elseif not self.egg and not self.mesh then
		self.egg = Wear.egg(self)
	end
end

-- ─── Where she is ────────────────────────────────────────────────────────────────────

function Critter:Place(cframe: CFrame)
	local far = (cframe.Position - self.place.Position).Magnitude
	if not self.placed or far > 4 * self.height + 8 then
		self.settle = true -- a jump cut: nothing swings after it
	end
	self.placed = true
	self.place = cframe
	self.moved = true
	return self
end

function Critter:_endWalk(cut: boolean)
	local goal = self.goal
	self.goal = nil
	if goal and goal.handle then
		goal.handle:_finish(cut)
	end
end

function Critter:WalkTo(position: Vector3, options)
	options = options or {}
	self:_endWalk(true)
	local handle
	handle = Handle.new(function()
		if self.goal and self.goal.handle == handle then
			self.goal = nil
		end
	end)
	self.follow = nil
	self.goal = { at = position, speed = options.speed, face = options.face, handle = handle }
	self:_calm()
	return handle
end

function Critter:Follow(target, distance: number?)
	self:_endWalk(true)
	self.follow =
		{ target = target, distance = distance or self.height * 0.8 + 4, side = self.body.seed * TAU }
	return self
end

function Critter:Stop()
	self.follow = nil
	self.facing = nil
	self:_endWalk(true)
	self:_calm()
	return self
end

-- Turns on the spot until she faces it.
function Critter:Face(target)
	local at = self.world:Where(target)
	if at then
		local d = at - self.place.Position
		self.facing = atan2(-d.X, -d.Z)
	end
	return self
end

-- Ends the acts that have no end of their own (sleep, sit, dance ...).
function Critter:_calm()
	for _, act in self.acts do
		if not act.seconds and not act.stopping then
			act.stopping = true
			act.handle:_finish(true)
		end
	end
end

-- How fast she walks and runs with the height she has now, studs a second: it grows with the root of the height.
function Critter:Speeds(): (number, number)
	local root = sqrt(3 * self.height)
	return self.walkSpeed * root, self.runSpeed * root
end

-- Somebody else moves her (Place, every frame) and says how fast she goes, so that her legs belong to the way she makes.
function Critter:Drive(speed: number?, turn: number?)
	if speed then
		if not self.driven then
			self.follow, self.facing = nil, nil
			self:_endWalk(true)
			self.driven = {}
		end
		if speed > 0.05 then
			self:_calm()
		end
		self.driven.speed, self.driven.turn = max(speed, 0), turn or 0
	elseif self.driven then
		self.driven = nil
		self.speed, self.turn = 0, 0
	end
	return self
end

-- On the ground of the world (Critters.Floor), a little along its slope; without one at the height she was given.
function Critter:_stand(x: number, y: number, z: number, yaw: number, dt: number): CFrame
	local floor = self.world.floor
	local on = floor and floor(x, z)
	if not on then
		self.slope = 0
		return cf3(x, y, z) * CFrame.Angles(0, yaw, 0)
	end
	local reach = 0.4 * self.height
	local sx, sz = -sin(yaw) * reach, -cos(yaw) * reach
	local ahead, behind = floor(x + sx, z + sz) or on, floor(x - sx, z - sz) or on
	local slope = clamp(atan2(ahead - behind, 2 * reach) * 0.8, -0.45, 0.45)
	local was = self.slope or slope
	self.slope = was + (slope - was) * (1 - exp(-dt * 8 * self.pace))
	return cf3(x, on, z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(self.slope, 0, 0)
end

function Critter:_walk(dt: number)
	local place, h = self.place, self.height
	local slow, fast = self:Speeds()
	local follow = self.follow
	local goal = self.goal
	if follow then
		local at = self.world:Where(follow.target)
		if at then
			local away = place.Position - at
			local flat = v3(away.X, 0, away.Z)
			local dist = flat.Magnitude
			if self.goal == nil and dist > follow.distance * 1.35 + 1 then
				goal = { at = at }
				self.goal = goal
				self:_calm()
			end
			if goal then
				-- A place of her own around the target, so a team does not stand inside itself.
				local side = follow.side
				goal.at = at + v3(cos(side), 0, sin(side)) * follow.distance * 0.75
				goal.speed = clamp((goal.at - place.Position).Magnitude * 1.1, slow, max(fast * 1.8, 20))
			end
		end
	end

	local yaw = yawOf(place)
	local want, diff, dist, aim = 0, 0, 0, ZERO
	if goal then
		local d = goal.at - place.Position
		aim = v3(d.X, 0, d.Z)
		dist = aim.Magnitude
		if dist < 0.01 * h + 0.005 then
			self.place = self:_stand(goal.at.X, goal.at.Y, goal.at.Z, yaw, dt)
			self.moved = true
			self.speed = 0
			if goal.face then
				self:Face(goal.face)
			end
			self:_endWalk(false)
			return
		end
		diff = wrap(atan2(-aim.X, -aim.Z) - yaw)
		local speed = goal.speed
		want = if speed == "run" then fast elseif type(speed) == "number" then speed else slow
		want *= clamp(cos(diff) * 1.6 - 0.35, 0, 1)
		want = min(want, sqrt(2 * want * 2.2 * self.pace * dist) + 0.02 * h)
	elseif self.facing then
		diff = wrap(self.facing - yaw)
		if abs(diff) < 0.02 then
			self.facing = nil
			diff = 0
		end
	end
	self.speed += (want - self.speed) * (1 - exp(-dt * (if want > self.speed then 5 else 9) * self.pace))
	local rate = clamp(diff * 5, -4.5, 4.5) * self.pace
	self.turn += (rate - self.turn) * (1 - exp(-dt * 12))
	if goal == nil and self.facing == nil and abs(self.turn) < 0.01 then
		self.turn = 0
	end
	local turned = self.turn * dt
	if abs(turned) > abs(diff) and turned * diff > 0 then
		turned = diff
	end
	local step = if goal then min(self.speed * dt, dist) else 0
	if goal == nil then
		self.speed *= exp(-dt * 12)
		if self.speed < 0.01 then
			self.speed = 0
		end
	end
	if step > 0 or turned ~= 0 then
		yaw += turned
		local position = place.Position
		if step > 0 and goal then
			-- Along her nose; close to the goal straight to it, so she arrives instead of circling.
			local near = clamp(1.4 - dist / (1.5 * h), 0, 1)
			local way = (v3(-sin(yaw), 0, -cos(yaw)):Lerp(aim / dist, near)).Unit
			position += way * step + v3(0, (goal.at.Y - position.Y) * min(1, step / dist), 0)
		end
		self.place = self:_stand(position.X, position.Y, position.Z, yaw, dt)
		self.moved = true
	end
	self:_tread(dt, step, slow, fast)
end

-- The legs for a way of `step` studs in this frame.
function Critter:_tread(dt: number, step: number, slow: number, fast: number)
	-- The step belongs to the way she makes, not to time: that is what keeps the feet where they stand.
	local b = self.body
	b.run = clamp((self.speed - slow) / max(0.01, fast - slow), 0, 1)
	b.leap = max(1, self.speed / fast)
	local before = b.phase
	local walking = clamp(self.speed / (0.25 * slow), 0, 1)
	local treading = if walking < 1
		then min(1, abs(self.turn) * 0.6 / self.pace) * (1 - walking) * 0.55
		else 0
	self.gait = max(walking, treading)
	b.way = if self.gait > 0 then walking / self.gait else 0
	if self.puppet then
		return -- its feet count for themselves
	end
	if step > 0 then
		b.phase += min(step / (Moves.stride(self.rig, b.run, b.leap) * b.k), dt * 4)
	elseif treading > 0.02 then
		b.phase += dt * 1.6 * self.pace
	end
	if b.phase ~= before then
		local falls = Moves.footfalls(self.rig.kind, before, b.phase)
		if falls > 0 and walking > 0.5 then
			self.world:Cue("step", self, 0.35 + 0.4 * b.run)
		end
		if b.phase > 1e4 then
			b.phase %= 1
		end
	end
end

-- ─── Leaping ─────────────────────────────────────────────────────────────────────────

function Critter:_startJump(act, options)
	local from = options.from or self.place.Position
	local to = options.to or (self.place * cf3(0, 0, -self.height * 1.2)).Position
	local flat = v3(to.X - from.X, 0, to.Z - from.Z)
	local up = options.height or (self.height * 0.8 + flat.Magnitude * 0.2)
	local apex = max(from.Y, to.Y) + up
	local rise, fall = sqrt(apex - from.Y), sqrt(max(0, apex - to.Y))
	local seconds = options.seconds
	local crouch = options.crouch
	if not seconds then
		crouch = crouch or 0.42 / sqrt(self.pace)
		seconds = crouch + (rise + fall) * sqrt(2 / GRAVITY)
	end
	crouch = clamp(crouch or min(seconds * 0.3, 0.42 / sqrt(self.pace)), 0, seconds * 0.8)
	local air = max(1e-3, seconds - crouch)
	self:_endWalk(true)
	self.follow, self.facing = nil, nil
	self.speed, self.turn = 0, 0
	act.seconds = seconds
	act.jump = {
		start = self.place.Position,
		from = from,
		to = to,
		apex = apex,
		crouch = crouch,
		up = max(1e-3, air * rise / max(1e-4, rise + fall)),
		down = max(1e-3, air * fall / max(1e-4, rise + fall)),
		yaw0 = yawOf(self.place),
		yaw = if options.face
			then atan2(-(options.face - from).X, -(options.face - from).Z)
			elseif flat.Magnitude > 0.05 then atan2(-flat.X, -flat.Z)
			else yawOf(self.place),
	}
	act.wait, act.rise, act.fall = 0, 0, 0
	act.nose = clamp((apex - from.Y) / (flat.Magnitude + 0.1), 0.25, 1)
end

function Critter:_leap(act, dt: number)
	local j = act.jump
	act.t += dt
	local t = act.t
	if t >= act.seconds then
		-- Lands exactly where and when she was told to; the rest of this frame is already the landing.
		self.place = cf3(j.to) * CFrame.Angles(0, j.yaw, 0)
		self.moved, self.now = true, true
		act.fall = 1
		self:_end(act, false)
		self:_landed(act.options, t - act.seconds, 2 * (j.apex - j.to.Y) / j.down)
		return
	end
	local yaw = j.yaw0 + wrap(j.yaw - j.yaw0) * smooth(t / max(1e-3, j.crouch * 0.6))
	local at
	if t < j.crouch then
		act.wait = t / j.crouch
		at = j.start:Lerp(j.from, smooth(act.wait * 1.6))
	else
		local s = t - j.crouch
		act.away = s * self.pace
		if act.wait < 1 then
			act.wait = 1
			self.now = true
			self:Squash(0.16)
			self.world:Cue("jump", self, 0.6)
		end
		local along = j.from:Lerp(j.to, s / (j.up + j.down))
		local y
		if s < j.up then
			act.rise = max(1e-3, s / j.up)
			y = j.apex - (j.apex - j.from.Y) * (1 - s / j.up) ^ 2
		else
			act.rise, act.fall = 1, (s - j.up) / j.down
			y = j.apex - (j.apex - j.to.Y) * act.fall ^ 2
		end
		at = v3(along.X, y, along.Z)
	end
	self.place = cf3(at) * CFrame.Angles(0, yaw, 0)
	self.moved = true
end

-- speed: how fast she hit the ground.
function Critter:_landed(options, late: number, speed: number)
	local force = options.force or clamp(speed / (7 * sqrt(self.height)), 0.3, 1)
	if options.land ~= false then
		local act = self:_begin("land", { force = force })
		act.t = late
	end
	self:Squash(0.52 * force)
	self.world:Cue("land", self, force, options.show)
end

-- ─── Acting ──────────────────────────────────────────────────────────────────────────

function Critter:_begin(name: string, options)
	local spec = Acts.list[name]
	assert(spec, "Critters: she cannot " .. tostring(name))
	for _, act in self.acts do
		if not act.stopping then
			act.stopping = true
			act.handle:_finish(true)
		end
	end
	local act
	act = {
		name = name,
		spec = spec,
		options = options,
		t = 0,
		w = 0,
		seconds = options.seconds or (spec.seconds and spec.seconds / self.pace ^ 0.8),
		force = options.force,
		side = options.side,
		mark = 1,
		heard = 1,
		handle = Handle.new(function()
			act.stopping = true
		end),
	}
	if name == "jump" then
		self:_startJump(act, options)
	end
	if spec.cue then
		self.world:Cue(spec.cue, self, 0.5)
	end
	table.insert(self.acts, act)
	if #self.acts > 3 then
		table.remove(self.acts, 1)
	end
	self.since = 1 -- show the first moment of it at once
	return act
end

function Critter:_end(act, cut: boolean)
	act.stopping = true
	act.handle:_finish(cut)
end

function Critter:Do(name: string, options)
	options = options or {}
	if self.goal and name ~= "eat" and name ~= "wave" then
		self:_endWalk(true)
	end
	if options.from and name == "eat" then
		self:LookAt(options.from)
		self.fed = true
	end
	return self:_begin(name, options).handle
end

-- One of the moves only her line has (Tricks lists them); without a name the next one. A body without any does a trick.
function Critter:Own(name: string?, options)
	options = options or {}
	local puppet = self.puppet
	if not puppet or not name and #puppet.tricks == 0 then
		return self:Do("trick", options)
	end
	if not name then
		self.nextOwn = (self.nextOwn or 0) % #puppet.tricks + 1
		name = puppet.tricks[self.nextOwn]
	end
	local seconds, loops = puppet:Own(name)
	if not seconds then
		return self:Do("trick", options)
	end
	if self.goal then
		self:_endWalk(true)
	end
	if not loops then
		seconds /= self.pace * self.mood.quick
	end
	local act = self:_begin("own", { seconds = options.seconds or (if loops then nil else seconds) })
	act.own = name
	return act.handle
end

function Critter:Tricks(): { string }
	return if self.puppet then table.clone(self.puppet.tricks) else {}
end

-- Is she doing this right now?
function Critter:Doing(): string?
	for i = #self.acts, 1, -1 do
		if not self.acts[i].stopping then
			return self.acts[i].name
		end
	end
	return nil
end

-- A mouthful: from the mouth down to the belly. size 1 is a normal one. still: nobody hears it (one of many).
function Critter:Gulp(size: number?, still: boolean?)
	local b = self.body
	b.gulp[self.gulpSlot] = b.t
	b.mouthful = clamp(size or 1, 0.3, 2)
	self.gulpSlot = self.gulpSlot % 3 + 1
	if not still then
		self.world:Cue("gulp", self, 0.5)
	end
	return self
end

function Critter:Role(role: string?)
	if self.role ~= role then
		self.role = role
		self.world.rankIn = 0
	end
	return self
end

-- A long tail goes behind her instead of up (whoever sits on her would have it in the face): 0 to 1, or nil.
function Critter:Trail(share: number?)
	self.trail = share and clamp(share, 0, 1) or nil
	return self
end

-- Somebody sits on this mark ("back", "head", ..): her legs run, but the place under him goes quietly. nil: nobody.
function Critter:Ridden(mark: string?)
	self.ridden = mark
	return self
end

-- Positive presses her flat, negative pulls her tall; she springs back by herself.
-- No sound, no dust, no shaking ground from her while somebody else tells the story.
function Critter:Quiet(on: boolean)
	self.quiet = on
end

function Critter:Squash(amount: number)
	if self.manner then
		self.manner:Squash(amount)
	else
		self.squashV -= amount * 3 * self.pace * TAU * 1.95
	end
	self.now = true
	return self
end

-- A finger: she gives way as what she is made of does, and it sounds like that. from: whose finger, world space.
function Critter:Poke(from: Vector3?, power: number?)
	local much = clamp(power or 1, 0.1, 2)
	local way = self.place.LookVector
	if from then
		local away = (self.place.Position - from) * v3(1, 0, 1)
		way = if away.Magnitude > 0.01 then away.Unit else way
	end
	if self.manner then
		self.manner:Poke(way, much)
	else
		self:Squash(0.12 * much)
	end
	self.now = true
	self.world:Cue("poke", self, 0.5 * much)
	return self
end

function Critter:Mood(name: string)
	self.mood = MOODS[name] or MOODS.calm
	self.moodName = if MOODS[name] then name else "calm"
	return self
end

function Critter:LookAt(target)
	self.looking = target
	self.fed = false
	self.nextLook = 0
	return self
end

-- ─── Growing ─────────────────────────────────────────────────────────────────────────

function Critter:Grow(kg: number, seconds: number?)
	if kg > self.kg * 1.02 then
		self.world:Cue("grow", self, 0.3)
	end
	self.kg = kg
	self.override = nil
	return self:_growTo(seconds)
end

-- A height of its own whatever she weighs (small on the player's back, real size for a trick); nil: the real one again.
function Critter:Resize(studs: number?, seconds: number?)
	self.override = studs
	return self:_growTo(seconds)
end

function Critter:_growTo(seconds: number?)
	seconds = seconds or 0.6
	if seconds <= 0 then
		self.height, self.heightV = self:_wanted(), 0
		self.growing = nil
	else
		self.growing = 1.15 / seconds
	end
	self:_scale()
	self.moved = true
	return self
end

-- Another form in one frame, without a show. Where its body is not made yet she keeps the one she has, at whatever height she is
-- told, and changes the moment the first copy of the other is here: never an egg in between. -> has she changed already?
function Critter:Pop(form: number): boolean
	local name = Rig.formOf(self.line, form)
	if name == self.name then
		self.form, self.next = form, nil
		return true
	end
	local meshes, dress = self.world.meshes, self.dress
	if
		self.waiting
		or not self.mesh
		or self.level == "off"
		or meshes:Has(name, true, dress)
		or meshes:Has(name, false, dress)
	then
		self:_popNow(form)
		return true
	end
	self.form, self.next = form, name
	local function here()
		if not self.gone and self.next == name then
			self:_popNow(form)
			self:Squash(-0.14)
		end
	end
	for _, light in { true, false } do
		if (light or self.level == "full") and meshes:Get(name, light, here, dress, self) then
			here() -- it was made in this very moment
			break
		end
	end
	return self.next == nil
end

function Critter:_popNow(form: number)
	self:_drop()
	self:_wearForm(form)
	self.hitK = nil
	self:_scale()
	self.wear:Dress()
	if self.level ~= "off" then
		self:_fetch()
	end
end

function Critter:Evolve(form: number, options)
	return Show.start(self, form, options or {})
end

-- ─── Things on her ───────────────────────────────────────────────────────────────────

function Critter:Anchor(name: string): Attachment
	local anchor = self.anchors[name]
	if not anchor then
		assert(self.rig.marks[name], "Critters: there is no anchor called " .. tostring(name))
		anchor = Instance.new("Attachment")
		anchor.Name = name
		anchor.Parent = self.hit
		self.anchors[name] = anchor
		self.now = true
		self:_anchor(name, anchor)
	end
	return anchor
end

-- The anchor's place, in studs from where she stands. Its -z looks the way the pet looks, its y out of the body.
function Critter:Local(name: string): CFrame
	return Pose.mark(self.body, self.rig.marks[name] or self.rig.marks.back)
end

function Critter:_anchor(name: string, anchor: Attachment)
	anchor.CFrame = self.hitLocal:ToObjectSpace(self:Local(name))
end

-- A place of one's own on one of her bones, for Local, Anchor and Attach: at = in shares of her height, as her outline has it.
-- For all who have this body from now on. false = she has no such bone.
function Critter:Mark(name: string, bone: string, at: Vector3): boolean
	local rig = self.rig
	local index = rig.index and rig.index[bone]
	if not index then
		return false
	end
	rig.marks[name] = { bones = { index }, shares = { 1 }, at = at, dir = Vector3.yAxis }
	if not table.find(rig.core, index) then
		table.insert(rig.core, index)
		self.body.at[index] = cf3(rig.p[index])
	end
	return true
end

-- Holds a part, a model or an effect at an anchor until the returned function is called. offset: from the anchor.
function Critter:Attach(instance: Instance, name: string, offset: CFrame?): () -> ()
	offset = offset or CFrame.identity
	local held = { instance = instance, name = name, parts = {}, offsets = {} }
	if instance:IsA("PVInstance") then
		local pivot = (instance :: PVInstance):GetPivot()
		local list = instance:GetDescendants()
		table.insert(list, instance)
		for _, part in list do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
				table.insert(held.parts, part)
				table.insert(held.offsets, offset * pivot:ToObjectSpace(part.CFrame))
			end
		end
		instance.Parent = self.model
	else
		instance.Parent = self:Anchor(name)
	end
	self.held[held] = true
	self.now = true
	return function()
		if self.held[held] then
			self.held[held] = nil
			instance.Parent = nil
		end
	end
end

function Critter:Bounds(): (CFrame, Vector3)
	local size = self.rig.size * self.body.k * self.body.scale
	return self.place * self.hitLocal, size
end

function Critter:Dress(outfit)
	self.outfit = outfit or {}
	self.wear:Dress()
	self.wear:Level(self.level)
	self.now = true
	self.refit = self.portrait ~= nil
	return self
end

-- show: in front of everybody, as when a weather passes over her.
function Critter:Coat(id: string?, show: boolean?)
	local coat = id and Coats.ById[id]
	if coat == self.coat then
		return self
	end
	self.coat = coat
	if not coat then
		self.glow = 0
	elseif self.own or self.portrait then
		self.glow = 2
	end
	self.looks:Coat(coat)
	self.looks:Level(self.level)
	self.wear:Level(self.level)
	self.looks:Paint()
	self.now = true
	if show and self.mesh and self.level ~= "off" then
		self:Squash(-0.22)
		self.world:Cue("coat", self, 0.5)
	end
	return self
end

-- What she is made of, an id of content/Stuffs; nil = as she was built. She keeps the body she has until the new one is there.
function Critter:Stuff(id: string?)
	self.stuff = id
	self:_redress()
	return self
end

-- The same in one second, from the feet up, in front of everybody. -> handle: Done when she is dry
function Critter:Bathe(id: string, seconds: number?)
	if self.bath then
		self.bath:Destroy(true)
	end
	if not self.puppet or self.level ~= "full" or not self.mesh or self.show then
		self:Stuff(id)
		local handle = Handle.new()
		handle:_finish(false)
		return handle
	end
	self.bath = Stuffs.Bath.new(self, id, seconds)
	return self.bath.handle
end

function Critter:_redress()
	local dress = self:Clothe(self.form)
	if dress ~= self.dress then
		self.dress = dress
		if self.level ~= "off" then
			self:_fetch()
		end
	elseif self.mesh and self.worn == dress then
		self:_behave()
	end
end

-- She moves like what she is made of from the moment she wears it.
function Critter:_behave()
	local stuff = if self.puppet then self.stuff else nil
	local manner = self.manner
	if (manner and manner.stuff) ~= stuff then
		manner = stuff and Stuffs.Manner.new(self, stuff)
		self.manner = manner
		self:_scale()
	end
end

function Critter:Rank(rank: number)
	self.rank = rank
	return self:Dress(self.outfit)
end

-- For what hangs on her: this part goes there with her from now until the next pose. In studs from her place.
function Critter:_put(part: BasePart, at: CFrame)
	local count = self.count + 1
	self.count = count
	self.parts[count], self.locals[count] = part, at
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Critter:_move(dt: number)
	local leaping = false
	for i = 1, #self.acts do
		local act = self.acts[i]
		if act and act.jump and not act.stopping then
			leaping = true
			self:_leap(act, dt)
		end
	end
	if self.show then
		Show.step(self, dt)
	elseif self.growing then
		local goal = self:_wanted()
		-- Swells a little too far and settles.
		self.height, self.heightV = Spring.solve(self.height, self.heightV, goal, self.growing, 0.55, dt)
		if abs(self.height - goal) < goal * 0.002 and abs(self.heightV) < goal * 0.01 then
			self.height, self.heightV, self.growing = goal, 0, nil
		end
		self:_scale()
		self.moved = true
	end
	if self.bath then
		self.bath:Step(dt)
	end
	if self.spin then -- a portrait on its turntable
		self.place *= CFrame.Angles(0, self.spin * dt, 0)
		self.moved = true
	end
	if not leaping then
		local driven = self.driven
		if driven then
			self.speed, self.turn = driven.speed, driven.turn
			self:_tread(dt, self.speed * dt, self:Speeds())
		elseif self.goal or self.follow or self.facing or self.speed > 0 or self.turn ~= 0 then
			self:_walk(dt)
		else
			self.gait = 0
		end
	else
		self.gait = 0
	end
end

-- Where she looks: at what she was told to, or at what is interesting right now.
function Critter:_look(dt: number, weight: number)
	local b, world = self.body, self.world
	local target = self.looking
	self.nextLook -= dt
	if not target then
		if self.nextLook <= 0 then
			self.nextLook = 1.4 + world.rng:Next() * 3 / self.mood.quick
			self.seen = world:Interest(self)
			self.tiltTo = if world.rng:Next() < 0.3 then (world.rng:Next() - 0.5) * 0.7 else 0
			if world.rng:Next() < 0.6 then
				self.blinkAt = b.t -- eyes shut while the head turns
			end
		end
		target = self.seen
	end
	local yaw, pitch, away = 0, 0, false
	local at = target and world:Where(target)
	if at then
		local d = self.place:PointToObjectSpace(at) - v3(0, self.height * 0.72, -self.rig.size.Z * b.k * 0.3)
		yaw = atan2(-d.X, -d.Z)
		pitch = atan2(d.Y, sqrt(d.X * d.X + d.Z * d.Z) + 0.3 * self.height)
		if
			abs(yaw) > 1.75
			and self.looking
			and not self.driven
			and self.gait == 0
			and #self.acts == 0
			and not self.still
		then
			self.facing = yawOf(self.place) + yaw * 0.7
		elseif abs(yaw) > 2.2 then
			yaw, away = 0, true
		end
		yaw = clamp(yaw, -1.2, 1.2)
		pitch = clamp(pitch, -0.95, 0.75)
	end
	if self.puppet then
		self.puppet:Look(if at and weight > 0.05 and not away then at else nil)
		return
	end
	-- The head of a big one arrives last.
	local quick = 1.9 * self.pace * self.mood.quick
	b.yaw, self.yawV = Spring.solve(b.yaw, self.yawV, yaw, quick, 0.72, dt)
	b.pitch, self.pitchV = Spring.solve(b.pitch, self.pitchV, pitch, quick, 0.8, dt)
	self.tilted = (self.tilted or 0) + (self.tiltTo - (self.tilted or 0)) * (1 - exp(-dt * 5 * self.pace))
	b.tilt += self.tilted * weight
	Moves.gaze(b, weight)
end

-- What the air and her own speed do to everything that hangs.
function Critter:_forces(dt: number)
	local b, h = self.body, self.height
	local at = self.place.Position
	if self.settle or dt <= 0 or not self.was then
		self.was, self.yawWas = at, yawOf(self.place)
		self.lag, self.roWas = ZERO, b.ro
		b.force, b.twist = ZERO, 0
		return
	end
	local unit = 1 / (4 * sqrt(h))
	local v = self.place:VectorToObjectSpace(at - self.was) * (unit / dt)
	v += (b.ro - self.roWas) * (0.6 * h * unit / dt)
	self.lag += (v - self.lag) * (1 - exp(-dt * 7 * self.pace))
	local force = (self.lag - v) * 0.95 - v * 0.24
	local size = force.Magnitude
	b.force = if size > 1.9 then force * (1.9 / size) else force
	local yaw = yawOf(self.place)
	b.twist = clamp(-wrap(yaw - self.yawWas) / dt * 0.16, -1, 1)
	self.was, self.yawWas, self.roWas = at, yaw, b.ro
end

function Critter:_pose(dt: number)
	local b, rig, world = self.body, self.rig, self.world
	local pace, mood = self.pace, self.mood
	b.t += dt * pace * mood.quick
	b.wing += dt * TAU * b.flap * sqrt(pace)
	b.flap = 0
	b.lidL, b.lidR, b.happy, b.tilt = mood.lids, mood.lids, 0, 0
	b.joy += (mood.joy - b.joy) * (1 - exp(-dt * 3))
	b.beat = world:Beat()
	local quality = world.quality
	b.coarse = if self.height > 12 or quality > 1 then 0.003 else 0.006
	local puppet = self.puppet
	Pose.clear(b)

	-- What the acts leave to standing, walking and looking.
	local free, gaze = 1, 1
	local acts = self.acts
	for i = #acts, 1, -1 do
		local act = acts[i]
		local spec = act.spec
		if not act.jump then
			act.t += dt
			if act.seconds and act.t >= act.seconds and not act.stopping then
				self:_end(act, false)
			end
		end
		local quick = if act.name == "land" or act.name == "jump" then 16 else 6.5 * sqrt(pace)
		act.w = clamp(act.w + (if act.stopping then -dt else dt) * quick, 0, 1)
		if act.stopping and act.w <= 0 then
			table.remove(acts, i)
		else
			local w = smooth(act.w)
			free *= 1 - (spec.own or 0) * w
			gaze *= 1 - (1 - (spec.gaze or 0)) * w
			b.joy = max(b.joy, (spec.joy or 0) * w)
		end
	end
	local clips = rig.body.clips
	local gait = self.gait or 0
	if puppet then
		clips = nil
	elseif clips and clips.idle then
		Moves.clip(b, clips.idle, b.t / clips.idle.seconds, free * (1 - gait))
	else
		Moves.life(b, max(0.12, free) * (1 - 0.75 * gait))
	end
	if gait > 0.01 and not puppet then
		local clip = clips and (if b.run > 0.5 then clips.run or clips.walk else clips.walk)
		if clip then
			Moves.clip(b, clip, b.phase, gait * free)
		else
			Moves.walk[rig.kind](b, gait * free)
		end
	end
	for i = 1, #acts do
		local act = acts[i]
		local seconds = act.seconds
		local u = if seconds then min(1, act.t / seconds) else act.t * pace
		local clip = clips and clips[act.name]
		if puppet then
			clip = nil
		elseif clip then
			Moves.clip(b, clip, if seconds then u else act.t / clip.seconds, smooth(act.w))
		else
			act.spec.pose(b, smooth(act.w), u, act.t * pace, act)
		end
		local mark = act.spec.marks and act.spec.marks[act.mark]
		if mark and u >= mark and not act.stopping then
			act.mark += 1
			self:_mark(act.name)
		end
		local every = act.spec.every
		if every and not act.stopping and act.t * pace >= act.heard * every[1] then
			act.heard += 1
			world:Cue(every[2], self, 0.35)
		end
	end
	if not puppet then
		Acts.gulps(b, 1)
	end
	if self.gone then
		return -- somebody took her away because she arrived or was done
	end
	self:_look(dt, gaze)
	if puppet then
		clips = nil
	elseif mood.droop ~= 0 then
		Moves.add(b.r, rig.neck or rig.head, -mood.droop * gaze, 0, 0)
		for _, ear in rig.ears do
			Moves.add(b.r, ear.bone, max(0, mood.droop) * 1.6, 0, 0)
		end
	end
	if self.form == 4 and not puppet then -- mega: carries the head high
		Moves.add(b.r, rig.chest, 0.06 * free, 0, 0)
		b.sq += 0.015 * free
	end

	-- The one spring of the whole body.
	if self.manner then
		self.manner:Pose(dt)
		self.stood = self.place
	else
		self.squashX, self.squashV =
			Spring.solve(self.squashX, self.squashV, 0, 3 * pace, 0.27 + 0.1 * (1 - min(1, pace)), dt)
	end
	b.sq += self.squashX
	self:_forces(dt)
	b.rr += v3(clamp(b.force.Z * 0.09, -0.16, 0.16), 0, clamp(self.turn * 0.05 * (self.gait or 0), -0.2, 0.2))
	if puppet then
		puppet:Step(dt)
		if self.gone then
			return
		end
		self.settle = false
		b.ro, b.rr = ZERO, ZERO
	else
		if self.settle then
			Pose.settle(b)
			self.settle = false
		end
		Pose.solve(b, dt)
	end
	self:_dressed(dt)

	-- Ideas of her own.
	if not self.still and #acts == 0 and gait == 0 and not self.show and not self.looking then
		self.nextIdea -= dt * mood.quick
		if self.nextIdea <= 0 then
			self.nextIdea = 5 + world.rng:Next() * 11
			local idea = world:Idea(self)
			if idea then
				self:_begin(idea, {})
			end
		end
	end
end

function Critter:_mark(name: string)
	if name == "sneeze" then
		self:Squash(0.2)
		self.world:Cue("sneeze", self, 0.5)
	elseif name == "tumble" then
		self:Squash(0.22)
		self.world:Cue("land", self, 0.3)
	elseif name == "bump" then
		self:Squash(-0.15)
		self.world:Cue("bump", self, 0.5)
	elseif name == "trick" then
		self:Squash(0.2)
		self.world:Cue("land", self, 0.4)
	end
end

-- Puts the mesh, the invisible box, eyelids, outfit and held things where the pose says.
function Critter:_dressed(dt: number)
	local b, rig = self.body, self.rig
	local k = b.k
	self.count = 0
	local at = Pose.part(b)
	if self.mesh and self.puppet then
		self.puppet:Put()
	elseif self.mesh then
		if b.resized or self.fresh then
			self.mesh.Size = rig.size * b.scale * k
			Pose.Sizes += 1
		end
		self:_put(self.mesh, at)
	elseif self.egg then
		self.egg:Step(at, k)
	end
	if b.resized or self.hitK == nil then
		if self.hitK ~= k then
			self.hitK = k
			self.hit.Size = (rig.size * k):Max(v3(0.8, 0.8, 0.8))
		end
		b.resized, self.fresh = false, false
	end
	self.hitLocal = cf3((rig.centre * b.scale + b.ro) * k)
	self:_put(self.hit, self.hitLocal)
	for name, anchor in self.anchors do
		self:_anchor(name, anchor)
	end
	for held in self.held do
		local base = self:Local(held.name)
		for i, part in held.parts do
			self:_put(part, base * held.offsets[i])
		end
	end
	if b.full and not self.puppet then
		self:_eyes(dt)
	end
	self.wear:Step(dt)
	self.looks:Step(dt)
	if self.bath then
		self.bath:Put()
	end
	self.moved = true
end

-- ─── Eyelids ─────────────────────────────────────────────────────────────────────────

function Critter:_eyes(dt: number)
	local b, rig = self.body, self.rig
	if not rig.eyes or self.hidden or not self.mesh then
		return
	end
	local rng = self.world.rng
	self.nextBlink -= dt * self.mood.quick
	if self.nextBlink <= 0 then
		self.nextBlink = 1.6 + rng:Next() * 4
		self.blinkAt = b.t
		if rng:Next() < 0.2 then
			self.nextBlink = 0.28 -- twice in a row now and then
		end
	end
	local u = (b.t - self.blinkAt) / 0.17
	local blink = if u >= 0 and u < 1 then sin(u * pi) ^ 0.6 else 0
	local left = max(blink, b.lidL, b.happy)
	local right = max(blink, b.lidR, b.happy)
	if left < 0.06 and right < 0.06 then
		if self.lids then
			self:_openEyes()
		end
		return
	end
	local lids = self.lids
	if not lids then
		lids = self.world.lids:Acquire()
		if not lids then
			return
		end
		self.lids = lids
		for _, eye in lids do
			eye.lid.Color = self.looks:Tint(rig.lid)
			eye.closed = -1
			eye.lid.Parent, eye.a.Parent, eye.b.Parent = self.model, self.model, self.model
		end
	end
	local k, scale = b.k, b.scale
	for i = 1, 2 do
		local eye, set = rig.eyes[i], lids[i]
		local closed = min(1, if i == 1 then left else right)
		if closed < 0.06 then
			closed = 0
		end
		local wide, high = eye.half.X * 1.42 * k * scale.X, eye.half.Y * 1.38 * k * scale.Y
		if abs(set.closed - closed) > 0.02 or set.k ~= k then
			set.closed, set.k = closed, k
			local hide = if closed == 0 then 1 else 0
			set.lid.Transparency, set.a.Transparency, set.b.Transparency = hide, hide, hide
			set.lid.Size = v3(wide * 2, max(0.02, high * 2 * closed), wide * 0.9)
			set.a.Size = v3(wide * 1.12, max(0.02, high * 0.17), max(0.02, wide * 0.16))
			set.b.Size = set.a.Size
		end
		if closed > 0 then
			local at = Pose.on(b, rig.marks.eyes, eye.at)
			local out = at:VectorToWorldSpace(eye.out)
			local up = at.UpVector
			at = CFrame.lookAt(at.Position * k, at.Position * k + out, up)
			-- Comes down from the top like a blind; the line is its lower edge.
			self:_put(set.lid, at * cf3(0, high * (1 - closed), wide * 0.1))
			local edge = high * (1 - 2 * closed) + high * (if closed > 0.9 then 0.62 else 0.1)
			-- Asleep the lashes hang like a smile; a happy eye is a roof.
			local bow = (if b.happy > 0.4 then -0.5 else 0.42) * closed
			local line = at * cf3(0, edge, -wide * (0.28 + 0.12 * closed))
			self:_put(set.a, line * cf3(-wide * 0.46, 0, 0) * CFrame.Angles(0, 0.18, -bow))
			self:_put(set.b, line * cf3(wide * 0.46, 0, 0) * CFrame.Angles(0, -0.18, bow))
		end
	end
end

function Critter:_openEyes()
	local lids = self.lids
	if lids then
		self.lids = nil
		self.world.lids:Release(lids)
	end
end

return Critter

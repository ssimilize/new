--[[
	Body: one of the folk: body, head, two arms, two feet, and what they carry. Everybody is built and moves the same way; what makes them
	different are the rows of shared/Looks and the mood.

		local body = Body.new(core, parent, look)      look = a row of Looks; core = kernel.Core (World.Kit)
		body:Place(cframe)          where the feet are; looks along -Z
		body:Go(studs a second)     the legs run as fast as that; 0 = stands
		body:Look(point | nil)      the head turns there, the eyes with it
		body:Mood(name)             calm wave laugh cheer sulk duck point puff sit bow hug brim juggle elggug (the other way round); from the same frame on
		body:Hop(studs)             once
		body:Carry(share)           0 to 1: how far the sack is up on the back (1), or stands beside (0); nil = no sack
		body:Wriggle(share)         what is in the sack wants out
		body:Knot(1 | 2 | 3 | nil)          body:Hold(recipe | nil)      something in the right hand; mood show holds it up
		body:Grow("hat" | "nose" | "foot", k)          one part of him k times as large as it should be (look.wears, or his feet)
		body:Pin(recipe | nil)      a patch on a rosette, where the row says `pin`; without one in the row nothing happens
		body:Tall()  body:Head()  body:Hand(1 | 2)  body:Sack()       a height, places in the world
		body:Step(dt)   body:Show(on)   body:Destroy()
]]

local Thing = require(script.Parent.Thing)

local Body = {}
Body.__index = Body

local BACK = CFrame.Angles(0, math.pi, 0) -- recipes look along +Z
local rad, sin, cos, exp, clamp, abs, max =
	math.rad, math.sin, math.cos, math.exp, math.clamp, math.abs, math.max

local function spring(row: any, goal: number, dt: number, stiff: number, damp: number)
	local step = math.min(dt, 1 / 30)
	row.v += ((goal - row.x) * stiff - row.v * damp) * step
	row.x += row.v * step
end

-- What each mood asks of the arms (forward, outward in degrees), the head (down), the body (lean, sink).
local MOODS = {
	calm = { arm = { -8, 14 }, head = 0, lean = 0, sink = 0 },
	wave = { arm = { -8, 14 }, other = { -165, 22 }, head = -4, lean = -3, sink = 0, shake = 26, beat = 13 },
	laugh = { arm = { -48, -20 }, head = -20, lean = -10, sink = 0.06, bounce = 0.13, beat = 15 },
	cheer = { arm = { -160, 24 }, head = -12, lean = -5, sink = 0, bounce = 0.32, beat = 10 },
	sulk = { arm = { -68, -34 }, head = 24, lean = 7, sink = 0.08 },
	duck = { arm = { -20, 42 }, head = 82, lean = 14, sink = 0.24 },
	point = { arm = { -12, 18 }, other = { -88, 4 }, head = 0, lean = 5, sink = 0 },
	puff = { arm = { 26, 46 }, head = -14, lean = -8, sink = -0.07 },
	sit = { arm = { -30, 24 }, head = 0, lean = -6, sink = 0.5 },
	hug = { arm = { -82, 40 }, head = -8, lean = -4, sink = 0 },
	juggle = {
		arm = { -110, 10 },
		other = { -60, 24 },
		head = -16,
		lean = -3,
		sink = 0,
		shake = 22,
		beat = 9,
	},
	elggug = {
		arm = { -60, 24 },
		other = { -110, 10 },
		head = -16,
		lean = -3,
		sink = 0,
		shake = -22,
		beat = 9,
	},
	show = { arm = { -8, 14 }, other = { -128, 20 }, head = -3, lean = -2, sink = 0, shake = 5, beat = 4 },
	brim = { arm = { -8, 14 }, other = { -150, 34 }, head = 5, lean = -4, sink = 0 }, -- one hand at a hat that will not stay up
	bow = { arm = { 20, 30 }, head = 30, lean = 34, sink = 0.05 },
}

function Body.new(core: any, parent: Instance, look: any): any
	local Kit = core.World.Kit
	local self = setmetatable({
		look = look,
		time = look.seed or 0,
		place = CFrame.identity,
		speed = 0,
		stride = 0,
		mood = "calm",
		since = 0,
		turn = Vector2.zero,
		eye = nil,
		hop = { x = 0, v = 0 },
		soft = { x = 0, v = 0 }, -- squash
		arms = {
			{ x = -8, y = 14, vx = 0, vy = 0 },
			{ x = -8, y = 14, vx = 0, vy = 0 },
		},
		lean = { x = 0, v = 0 },
		nod = { x = 0, v = 0 },
		sink = { x = 0, v = 0 },
		load = nil,
		lift = { x = 1, v = 0 },
		restless = 0,
		wild = { x = 0, v = 0 },
	}, Body) :: any
	self.body = Thing.new(Kit, look.recipe, parent, { shadow = true })
	self.head = Thing.new(Kit, look.recipe .. "_head", parent, { shadow = true })
	self.hands, self.feet = {}, {}
	for side = 1, 2 do
		self.hands[side] = Thing.new(Kit, look.recipe .. "_arm", parent)
		self.feet[side] = Thing.new(Kit, look.recipe .. "_foot", parent)
	end
	if look.holds then
		self.held, self.holds = Thing.new(Kit, look.holds, parent), look.holds
	end
	self.grown, self.worn = { foot = 1 }, {}
	for name, one in look.wears or {} do
		self.grown[name] = 1
		self.worn[name] = {
			thing = Thing.new(Kit, one.recipe, parent, { shadow = true }),
			at = one.at,
			sinks = one.sinks or 0,
			x = { x = 0, v = 0 },
			z = { x = 0, v = 0 },
		}
	end
	self._kit, self._parent = Kit, parent
	self.now =
		{ head = CFrame.identity, hands = { CFrame.identity, CFrame.identity }, sack = CFrame.identity }
	return self
end

function Body:Place(cframe: CFrame)
	self.place = cframe
end

function Body:Go(speed: number)
	self.speed = speed
end

function Body:Look(point: Vector3?)
	self.eye = point
end

function Body:Mood(mood: string)
	if mood ~= self.mood then
		self.mood, self.since = mood, self.time
	end
end

function Body:Hop(studs: number)
	if self.hop.x <= 0.02 then
		self.hop.v = math.sqrt(2 * 70 * studs)
		self.hop.x = 0.021
	end
end

function Body:Carry(share: number?)
	if share and not self.sack then
		self.sack = Thing.new(self._kit, "folk/sack", self._parent, { shadow = true })
		self.ears = Thing.new(self._kit, "folk/sack_ears", self._parent)
		self.lift.x = share
	elseif not share and self.sack then
		self.sack:Destroy()
		self.ears:Destroy()
		self.sack, self.ears = nil, nil
		self:Knot(nil)
	end
	self.load = share
end

function Body:Wriggle(share: number)
	self.restless = share
end

function Body:Knot(kind: number?)
	if kind ~= self.tied then
		self.tied = kind
		if self.knot then
			self.knot:Destroy()
			self.knot = nil
		end
		if kind then
			self.knot = Thing.new(self._kit, "folk/knot_" .. kind, self._parent)
		end
	end
end

function Body:Hold(recipe: string?)
	if self.holds == recipe then
		return
	end
	self.holds = recipe
	if self.held then
		self.held:Destroy()
	end
	self.held = recipe and Thing.new(self._kit, recipe, self._parent) or nil
end

function Body:Grow(part: string, k: number)
	self.grown[part] = k
end

function Body:Pin(recipe: string?)
	if not self.look.pin or self.pinned == recipe then
		return
	end
	self.pinned = recipe
	for _, thing in self.pins or {} do
		thing:Destroy()
	end
	self.pins = recipe
			and {
				Thing.new(self._kit, "folk/rosette", self._parent),
				Thing.new(self._kit, recipe, self._parent),
			}
		or nil
end

function Body:Tall(): number
	return self.look.tall
end

function Body:Head(): CFrame
	return self.now.head
end

function Body:Hand(side: number): CFrame
	return self.now.hands[side]
end

function Body:Sack(): CFrame
	return self.now.sack
end

function Body:Step(dt: number)
	self.time += dt
	local t, look = self.time, self.look
	local mood = MOODS[self.mood] or MOODS.calm
	local run = clamp(self.speed / 14, 0, 1.4)
	self.stride += dt * (4 + self.speed * 0.62) * (if self.speed > 0.3 then 1 else 0)
	local step = self.stride

	-- Up in the air and down again; the ground answers.
	local hop = self.hop
	if hop.x > 0 then
		hop.v -= 70 * dt
		hop.x += hop.v * dt
		if hop.x <= 0 then
			self.soft.v += clamp(hop.v * 0.22, -5, 0)
			hop.x, hop.v = 0, 0
		end
	end
	spring(self.soft, 0, dt, 260, 15)
	spring(self.lean, mood.lean + run * 13, dt, 120, 15)
	spring(self.nod, mood.head, dt, 190, 17)
	spring(self.sink, mood.sink, dt, 190, 15)

	local bounce = (mood.bounce or 0) * abs(sin((t - self.since) * (mood.beat or 10))) * look.tall * 0.3
	local trot = abs(sin(step)) * 0.34 * run
	local breath = sin(t * 2.1) * 0.012
	local squash = self.soft.x * 0.12 + breath - self.sink.x * 0.22
	local form = Vector3.new(1 - squash * 0.7, 1 + squash, 1 - squash * 0.7)
	-- On feet that are far too large he stands higher.
	local shoe = self.grown.foot
	local sole = look.foot[2] * (shoe - 1)
	local hips = look.hips * (1 - max(0, self.sink.x) * 0.95) + sole
	local base = self.place * BACK
	-- Short legs: the whole man rolls from one foot to the other.
	local seat = base
		* CFrame.new(0, hips + hop.x + bounce + trot, 0)
		* CFrame.Angles(
			rad(self.lean.x),
			rad(sin(step) * 9 * run),
			rad(cos(step) * 7 * run + sin(t * 1.3) * 1.4)
		)
	self.body:At(seat, 1, form)

	if self.pins then
		local pin = look.pin
		local at = seat
			* CFrame.new(pin.X * form.X, pin.Y * form.Y, pin.Z * form.Z)
			* CFrame.Angles(
				rad(-8),
				math.atan2(pin.X, pin.Z) * 0.6,
				rad(sin(t * 1.6) * 3 - cos(step) * 9 * run)
			)
		self.pins[1]:At(at, 0.62)
		self.pins[2]:At(at * CFrame.new(0, 0, 0.09), 0.62)
	end

	-- The head finds what it looks at; the rest of him is slower.
	local neck = seat * CFrame.new(0, look.neck * form.Y, look.fore or 0)
	local wants = Vector2.zero
	if self.eye then
		local at = neck:PointToObjectSpace(self.eye)
		wants = Vector2.new(
			clamp(math.atan2(at.X, at.Z), -1.25, 1.25),
			clamp(math.atan2(at.Y - look.eyes, math.sqrt(at.X * at.X + at.Z * at.Z)), -0.7, 0.9)
		)
	end
	self.turn += (wants - self.turn) * (1 - exp(-dt * 7))
	local laughs = if self.mood == "laugh" then sin(t * 15) * 5 else 0
	local head = neck
		* CFrame.Angles(0, self.turn.X, 0)
		* CFrame.Angles(
			-self.turn.Y + rad(self.nod.x - self.lean.x * 0.7 + laughs),
			0,
			rad(sin(t * 1.7) * 2.4 - cos(step) * 5 * run)
		)
	local soft = 1 + self.soft.x * 0.07
	self.head:At(head, 1, Vector3.new(2 - soft, soft, 2 - soft))
	self.now.head = head * CFrame.new(0, look.eyes, 0)
	-- What he wears comes after him, the larger the later.
	for name, one in self.worn do
		local k = self.grown[name]
		local late = 260 / k
		spring(one.x, self.nod.x * 0.5 + rad(self.lean.x) * 20 + sin(t * 1.9) * 2 * k, dt, late, 16 / k)
		spring(one.z, sin(t * 1.3) * 2.2 * k - cos(step) * 5 * run * k, dt, late, 16 / k)
		one.thing:At(
			head
				* CFrame.new(one.at - Vector3.new(0, one.sinks * (k - 1), 0))
				* CFrame.Angles(rad(one.x.x), 0, rad(one.z.x)),
			k
		)
	end

	-- Arms.
	local load = self.load
	for side = 1, 2 do
		local arm = self.arms[side]
		local sign = if side == 1 then -1 else 1
		local goal = if side == 2 and mood.other then mood.other else mood.arm
		local x, y = goal[1], goal[2]
		if side == 2 and mood.shake then
			y += sin((t - self.since) * mood.beat) * mood.shake
		end
		if run > 0.05 and (self.mood == "calm") then
			x += sin(step + (if side == 1 then 0 else math.pi)) * 58 * math.min(1, run)
		end
		if load and side == 1 and self.lift.x > 0.4 and self.mood ~= "cheer" then
			x, y = -152, -16 -- one hand holds the sack over the shoulder
		end
		local h = math.min(dt, 1 / 30)
		arm.vx += ((x - arm.x) * 210 - arm.vx * 17) * h
		arm.x += arm.vx * h
		arm.vy += ((y - arm.y) * 210 - arm.vy * 17) * h
		arm.y += arm.vy * h
		local shoulder = seat
			* CFrame.new(look.arm[1] * sign * form.X, look.arm[2] * form.Y, look.arm[3] or 0)
			* CFrame.Angles(rad(arm.x), 0, rad(arm.y * sign))
		self.hands[side]:At(shoulder)
		self.now.hands[side] = shoulder * CFrame.new(0, -look.reach, 0.2)
	end
	if self.held then
		local hand = self.now.hands[2]
		self.held:At(
			CFrame.new(hand.Position)
				* seat.Rotation
				* CFrame.Angles(rad(self.arms[2].x * 0.4 + 6), 0, rad(-4))
		)
	end

	-- Feet: in the air they hang, on the ground they stand; sitting they stick out in front.
	local sits = clamp(self.sink.x * 2, 0, 1)
	for side = 1, 2 do
		local sign = if side == 1 then -1 else 1
		local phase = step + (if side == 1 then 0 else math.pi)
		local up = max(0, sin(phase)) * 0.75 * run
		local fore = cos(phase) * 0.75 * run
		local foot = base
			* CFrame.new(
				look.foot[1] * sign * (1 + (shoe - 1) * 0.42),
				look.foot[2] + sole + up + (hop.x + bounce) * 0.92,
				fore + sits * look.hips * 1.2
			)
			* CFrame.Angles(rad(-fore * 22 + hop.x * 12 - sits * 62), rad(sign * 9), 0)
		self.feet[side]:At(foot, shoe)
	end

	-- The sack: heavy, and somebody in it.
	if self.sack then
		spring(self.lift, load or 0, dt, 60, 11)
		spring(self.wild, self.restless, dt, 220, 9)
		local w = self.wild.x
		local up = clamp(self.lift.x, 0, 1.1)
		local swing = sin(step) * 7 * run + sin(t * 23) * 7 * w
		local beside = base * CFrame.new(-2.7, 0, 0.9)
		local carried = seat * CFrame.new(-0.35, look.neck - 1.9, -2.05) * CFrame.Angles(rad(-16), 0, rad(9))
		local at = beside:Lerp(carried, up)
			* CFrame.Angles(rad(sin(t * 19) * 5 * w), rad(sin(t * 13) * 8 * w), rad(swing))
		local bulge = 1 + sin(t * 27) * 0.07 * w + trot * 0.12
		self.sack:At(at, 1, Vector3.new(2 - bulge, bulge, 2 - bulge))
		self.now.sack = at * CFrame.new(0, 3.9, 0)
		local peep = clamp(0.35 + w + sin(t * 0.9) * 0.4, 0, 1)
		self.ears:At(
			at
				* CFrame.new(0, 3.55 * bulge + peep * 0.75, 0)
				* CFrame.Angles(0, sin(t * 1.7) * 0.5, rad(sin(t * 31) * 9 * w)),
			1.1
		)
		if self.knot then
			self.knot:At(at * CFrame.new(0, 3.85 * bulge, 0), 1 + 0.06 * w * sin(t * 27))
		end
	end
end

function Body:Show(on: boolean)
	for _, thing in self.pins or {} do
		thing:Show(on)
	end
	for _, thing in { self.body, self.head, self.hands[1], self.hands[2], self.feet[1], self.feet[2] } do
		thing:Show(on)
	end
	for _, one in self.worn do
		one.thing:Show(on)
	end
	for _, name in { "held", "sack", "ears", "knot" } do
		if self[name] then
			self[name]:Show(on)
		end
	end
end

function Body:Destroy()
	self:Pin(nil)
	for _, thing in { self.body, self.head, self.hands[1], self.hands[2], self.feet[1], self.feet[2] } do
		thing:Destroy()
	end
	for _, one in self.worn do
		one.thing:Destroy()
	end
	self.worn = {}
	for _, name in { "held", "sack", "ears", "knot" } do
		if self[name] then
			self[name]:Destroy()
			self[name] = nil
		end
	end
end

return Body

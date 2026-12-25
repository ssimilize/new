--[[
	Hound: puts the dog of Toon Meadows together (shared/Dog.luau, Kit/dog, Kit/hound) and lets him sleep: his flanks swell and sink, an ear
	twitches, his nose smells who comes near, now and then he opens one eye to see whether everybody is still there. His back does not move:
	somebody may be riding on it.
	When the wonder is Toon's he gets up (Dog.next): five, two and one minute before his tail beats three times; he yawns, stands with
	the rump first, looks about, wags on every beat, turns round three times and lies down as before.

		Hound.new(ctx) -> hound      hound:Step(unix, beat, eye)     hound:Peep(seconds?)  he looks      hound:Destroy()
		hound.Pose: CFrame           how far he is from where he lies: whatever is on him moves with it
	Cue  Hound ("beats" | "wakes" | "stands" | "turns" | "lies" | "rolls": somebody leans on him)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dog = require(ReplicatedStorage.Systems.Land.Dog)
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local TAU = 2 * math.pi
local SEEN = 1500 -- studs from which he moves
local EYES = { at = { 38.5, 115.7, 79.3 }, turn = 24.5, tilt = -20 } -- of the head's recipe (world_toon Dog.EYES)
local AWAY = CFrame.new(0, -400, 0)
local MIDDLE = CFrame.new(Dog.X, 0, Dog.Z)
local ROOT = CFrame.new(Dog.TAIL[1][1], Dog.TAIL[1][2], Dog.TAIL[1][3])
local BEFORE = { 296, 120, 60 } -- he is told five minutes before, on the half hour two; seconds before he gets up: three beats of his tail each
local BEAT = 1.15 -- seconds from one to the next
local LEGS = 18 -- from this height on one sees that he has legs
local ANKLE = 15 -- studs over the sole
local HEARD = 700
local SWELL = 4 -- studs his flanks go out
local OUT: Vector3 -- where the outer one goes to
do
	local x, _, z = Dog.line(0.47)
	OUT = Vector3.new(x - Dog.X, 0, z - Dog.Z).Unit
end

local Hound = {}
Hound.__index = Hound

local function lying(place: { number }): CFrame
	return CFrame.new(place[1], 0, place[2]) * CFrame.Angles(0, math.rad(place[3]), 0)
end

local function soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Hound.new(ctx: any)
	local self = setmetatable({
		_ctx = ctx,
		_things = {},
		_kit = ctx.World.Kit,
		_peep = 0,
		_body = {}, -- { thing, where it lies }
		_paws = {},
		_legs = {},
		_planted = {},
		_was = nil,
		_beats = {},
		Pose = CFrame.identity,
	}, Hound)
	local function put(name: string, at: CFrame, scale: number?): any
		local thing = ctx.World.Kit:Put(name, at, { scale = scale or 1, shadow = true })
		table.insert(self._things, thing)
		return thing
	end
	local function part(name: string, at: CFrame, scale: number?)
		table.insert(self._body, { put(name, at, scale), at })
	end
	for i = 1, 3 do
		part("toon/hound_" .. i, MIDDLE)
	end
	for i = 1, 3 do
		part("toon/hound_fur_" .. i, MIDDLE)
	end
	part("toon/hound_thighs", MIDDLE)
	part("toon/hound_woods", MIDDLE)
	part("toon/express_rails", MIDDLE)
	local x, y, z = Dog.skin(0.03, 0.1)
	part(
		"toon/dog_tag",
		CFrame.lookAt(Vector3.new(x, y + 14, z), Vector3.new(0, 20, 20)) * CFrame.Angles(0, math.pi, 0),
		0.6
	)
	-- and one for whoever comes from outside
	x, y, z = Dog.skin(0.03, 0.78)
	local out = Vector3.new(x - Dog.X, 0, z - Dog.Z).Unit
	part(
		"toon/dog_tag",
		CFrame.lookAt(Vector3.new(x, y + 3, z) + out * 13, Vector3.new(x, y + 3, z) - out * 100),
		0.6
	)
	self._limbs = put("toon/hound_limbs", MIDDLE)
	self._flanks = { put("toon/hound_flank_out", MIDDLE), put("toon/hound_flank_in", MIDDLE) }
	self._tail = put("toon/hound_tail", MIDDLE)
	self._scale = Dog.HEAD[4]
	self._home = lying(Dog.HEAD)
	self._head = put("toon/dog_head", self._home, self._scale)
	self._ruff = put("toon/hound_ruff", self._home, self._scale)
	self._nose = put("toon/hound_nose", AWAY, self._scale)
	self._sniffs = 0 -- beats from which on he smells again
	self._lids = { put("toon/dog_lid", AWAY, self._scale), put("toon/dog_lid", AWAY, self._scale) }
	self._ears = { put("toon/hound_ear", AWAY, self._scale), put("toon/hound_ear", AWAY, self._scale) }
	for i, paw in { Dog.PAWS[2], Dog.PAWS[1], Dog.PAWS[3] } do -- in the order of Dog.leg
		self._paws[i] = { thing = put("toon/hound_paw", lying(paw), paw[4]), home = lying(paw) }
	end
	self:Step(0, 0, Vector3.zero)
	return self
end

function Hound:Peep(seconds: number?)
	self._peep = os.clock() + (seconds or 2)
end

-- What only a standing dog has: the fourth paw, the legs, the belly.
function Hound:_more()
	if self._belly then
		return
	end
	local function put(name: string, scale: number): any
		local thing = self._kit:Put(name, AWAY, { scale = scale, shadow = true })
		table.insert(self._things, thing)
		return thing
	end
	self._belly = put("toon/hound_belly", 1)
	for i = 1, 4 do
		self._legs[i] = put("toon/hound_leg", 1)
	end
	self._paws[4] = { thing = put("toon/hound_paw", Dog.PAWS[3][4]), home = nil }
end

function Hound:_less()
	if not self._belly then
		return
	end
	local more = { self._belly, self._paws[4].thing }
	table.move(self._legs, 1, 4, 3, more)
	for _, thing in more do
		self._kit:Drop(thing)
		table.remove(self._things, table.find(self._things, thing) :: number)
	end
	self._belly, self._paws[4] = nil, nil
	table.clear(self._legs)
end

function Hound:_feet(beat: number)
	local at = Dog.At
	local under = soft(at.lift / 26) -- the paws come under him while he rises
	for i = 1, 4 do
		local paw = self._paws[i]
		local x, z, high = Dog.leg(i, at.lift, at.turn, beat)
		local out = math.atan2(z - Dog.Z, x - Dog.X)
		local floor = math.max(Ground.Floor(x, z), -2)
		local foot = CFrame.new(x, floor + high - 1, z) * CFrame.Angles(0, math.pi - out, 0) -- his toes look the way he looks
		if paw.home then
			foot = paw.home:Lerp(foot, under)
		elseif under < 1 then
			foot *= CFrame.new(0, -40 * (1 - under), 0)
		end
		paw.thing:PivotTo(foot)
		local leg = self._legs[i]
		if at.lift > LEGS then
			local ankle = foot.Position + Vector3.new(0, ANKLE, 0)
			local a = Dog.FEET[i]
			local hx, _, hz = Dog.line(a[1])
			local f = (Dog.RADIUS + a[2]) / Dog.RADIUS
			local hip = self.Pose * Vector3.new(Dog.X + (hx - Dog.X) * f, 40, Dog.Z + (hz - Dog.Z) * f)
			local up = (hip - ankle).Unit
			local side = up:Cross(foot.LookVector).Unit
			leg:PivotTo(CFrame.fromMatrix(ankle, side, up))
		else
			leg:PivotTo(AWAY)
		end
		if high > 1 then
			self._planted[i] = false
		elseif self._planted[i] == false then
			self._planted[i] = true
			self:_thud(foot.Position, 0.45)
		end
	end
end

function Hound:_thud(at: Vector3, force: number)
	local Stage = self._ctx.Stage
	Stage.Fx:Burst("dust", at, { size = 2.6 * force + 1, ground = at.Y })
	Stage.Sound:Play("thud", { at = at, volume = force, pitch = 0.5 })
	Stage.Camera:Shake(0.6 * force, at)
end

-- Somebody leans on him: he says what he thinks of that and looks who it was.
function Hound:_grunts(eye: Vector3)
	local by = Dog.Leant
	if not by or (eye - MIDDLE.Position).Magnitude > HEARD then
		return
	end
	local at = Vector3.new(Dog.X + by.x * Dog.RADIUS, 20, Dog.Z + by.z * Dog.RADIUS)
	local Stage = self._ctx.Stage
	Stage.Sound:Play("yawn", { at = at, body = 3, pitch = 0.62, volume = 0.9 })
	Stage.Sound:Play("rustle", { at = at, pitch = 0.6 })
	Stage.Camera:Shake(0.4, at)
	self:Peep(4)
	self._ctx.Cue:Publish("Hound", "rolls")
end

-- How far his tail is up, in radians: three beats before he gets up, wagging while he stands.
function Hound:_wag(unix: number, beat: number, k: number, near: boolean): (number, number)
	local up, side = 0.3 * k, 0.42 * k * math.sin(beat * math.pi)
	if k > 0 then
		return up, side
	end
	local rises = Dog.next(unix)
	for _, before in if rises then BEFORE else {} do
		local t = unix - (rises :: number - before)
		if t >= 0 and t < 3 * BEAT then
			local n = t // BEAT
			local p = t / BEAT - n
			local id = rises :: number - before + n
			if near and p > 0.72 and self._beats.last ~= id then
				self._beats.last = id
				local tip = Dog.TAIL[4]
				self:_thud(Vector3.new(tip[1], math.max(0, tip[2] - 8), tip[3]), 1)
				if n == 0 then
					self._ctx.Cue:Publish("Hound", "beats")
				end
			end
			return 0.34 * (if p < 0.5 then soft(p / 0.5) else 1 - math.clamp((p - 0.5) / 0.22, 0, 1) ^ 2), 0
		end
	end
	return 0, 0
end

-- What he says about it, once each.
function Hound:_says(s: number?, near: boolean)
	local now = if not s
		then nil
		elseif s < 4 then "wakes"
		elseif s < Dog.TURNS[1] then "stands"
		elseif s < Dog.DOWN then "turns"
		else "lies"
	if now == self._was then
		return
	end
	local first = self._was == nil
	self._was = now
	if not now or not near or (first and now ~= "wakes") then
		return
	end
	local Stage = self._ctx.Stage
	local head = (self.Pose * self._home).Position + Vector3.new(0, 60, 0)
	if now == "wakes" then
		Stage.Sound:Play("yawn", { at = head, body = 3, pitch = 0.5 })
	elseif now == "stands" then
		Stage.Sound:Play("rustle", { at = head, pitch = 0.5 })
		Stage.Camera:Shake(0.5, head)
	elseif now == "lies" then
		Stage.Sound:Play("yawn", { at = head, body = 3, pitch = 0.42 })
	end
	self._ctx.Cue:Publish("Hound", now)
end

function Hound:Step(unix: number, beat: number, eye: Vector3)
	local at = Dog.At
	local away = (eye - self._home.Position).Magnitude > SEEN
	if away and at.lift == 0 and not self._belly then
		return
	end
	local near = (eye - MIDDLE.Position).Magnitude < HEARD
	local s = Dog.since(unix)
	self:_says(s, near)
	local lift = at.lift
	local stood = self.Pose ~= CFrame.identity
	self.Pose = if lift > 0 then Dog.frame() * MIDDLE:Inverse() else CFrame.identity
	if lift > 0 or stood then
		for _, part in self._body do
			part[1]:PivotTo(self.Pose * part[2])
		end
		if at.leant then -- all of him goes up on one side, as he lies
			if not self._leant then
				self:_grunts(eye)
			end
			self:_more()
			self._belly:PivotTo(self.Pose * MIDDLE)
			for _, paw in self._paws do
				paw.thing:PivotTo(if paw.home then self.Pose * paw.home else AWAY)
			end
		elseif lift > 0 then
			self:_more()
			self._belly:PivotTo(self.Pose * MIDDLE)
			self:_feet(beat)
		else
			self:_less()
			table.clear(self._planted)
			for _, paw in self._paws do
				paw.thing:PivotTo(paw.home)
			end
			if near then
				local x, _, z = Dog.line(0.9)
				self:_thud(Vector3.new(x, 10, z), 1)
			end
		end
	end
	self._leant = at.leant
	local k = if at.leant then 0 else soft(lift / Dog.LIFT)
	if lift > 0 or stood then -- he folds his legs under him
		self._limbs:PivotTo(
			if at.leant
				then self.Pose * MIDDLE
				elseif lift > 26 then AWAY
				else MIDDLE * CFrame.new(0, -1.7 * lift, 0)
		)
	end
	-- In and out, both sides; one sees it from the ground as well as from his neck.
	local full = Dog.breath(beat)
	for i, side in self._flanks do
		side:PivotTo(self.Pose * MIDDLE * CFrame.new(SWELL * full * (if i == 1 then OUT else -OUT)))
	end

	local up, side = self:_wag(unix, beat, k, near)
	if up > 0 or stood or self._wagged then
		self._wagged = up > 0
		self._tail:PivotTo(
			self.Pose * ROOT * CFrame.Angles(0, side, 0) * CFrame.Angles(-up, 0, 0) * ROOT:Inverse() * MIDDLE
		)
	end

	local scale = self._scale
	local head = self.Pose * self._home
	if k > 0 then
		-- He looks about, down at the small ones under him now and then, and pants on the beat.
		local look = 0.3 * math.sin(beat / 24 * TAU) * k
		local nod = (0.16 * math.sin(beat / 38 * TAU) - 0.1) * k
		head *= CFrame.new(0, (9 + 1.4 * math.abs(math.sin(beat * math.pi))) * k, 0) * CFrame.Angles(
			0,
			look,
			0
		) * CFrame.Angles(nod, 0, 0)
	else
		head *= CFrame.new(0, 0.8 * math.sin(beat / 8 * TAU), 0)
	end
	self._head:PivotTo(head)
	self._ruff:PivotTo(head)
	-- Two or three short ones, then a pause; more often when somebody stands before it.
	local nose = head * CFrame.new(0, 76 * scale, 188 * scale)
	local close = (eye - nose.Position).Magnitude < 90
	if beat > self._sniffs + 3 or beat < self._sniffs - 20 then
		self._sniffs = beat + (if close then 3 else 11) + 4 * math.noise(beat * 0.77, 2.5)
	end
	local smells = beat - self._sniffs
	if smells > 0 then
		local u = math.sin(smells * TAU) ^ 2 * (if smells < 2.5 then 1 else 0)
		local side = math.sin(smells * 2.1) * 0.05
		nose *= CFrame.new(0, 3.4 * scale * u, 1.5 * scale * u) * CFrame.Angles(-0.14 * u, side, 0)
	end
	self._nose:PivotTo(nose)
	local awake = s ~= nil and s > 1 and s < Dog.LONG - 4
	for index, lid in self._lids do
		local which = index * 2 - 3
		-- Asleep: every 40 beats one eye, never the same twice. Awake: both, and now and then a wink.
		local round = beat % 80
		local open = (round > (index - 1) * 40 + 30 and round < (index - 1) * 40 + 33)
			or os.clock() < self._peep
		if awake then
			open = beat % 11 > 0.25
		end
		lid:PivotTo(
			if open
				then AWAY
				else head * CFrame.new(
					which * EYES.at[1] * scale,
					EYES.at[2] * scale,
					EYES.at[3] * scale
				) * CFrame.Angles(0, math.rad(which * EYES.turn), 0) * CFrame.Angles(
					math.rad(EYES.tilt),
					0,
					0
				)
		)
	end
	for index, ear in self._ears do
		local which = index * 2 - 3
		local twitch = if (beat + index * 11) % 21 < 0.5 then 0.12 * math.sin(beat * 6 * TAU) else 0
		local flap = k * 0.16 * math.sin(beat * math.pi + index)
		ear:PivotTo(
			head
				* CFrame.new(which * 74 * scale, 138 * scale, -6 * scale)
				* CFrame.Angles(0, which * 1.1, 0)
				* CFrame.Angles(-0.26 - twitch - 0.2 * k - flap, 0, which * 0.1)
		)
	end
end

function Hound:Destroy()
	for _, thing in self._things do
		self._kit:Drop(thing)
	end
	table.clear(self._things)
end

return Hound

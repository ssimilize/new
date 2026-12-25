--[[
	Lap: the picture of holding it. One looks down at one's own two hands; it sits in them and looks up. Its body says how it
	wants to be held, the finger strokes it, and what it feels is seen in the same frame.

		Lap.new(ctx, now, { x, z, yaw }) -> lap         now = the row of the session (server)
		lap:Step(dt, finger)                            finger = { down, x, y } on the screen, nil = none
		lap.touch                                       the game (shared/Touch), from the moment it sits
		lap.Full = fn()                                 it is over: it is full
		lap.Heart = fn(place, n)                        so many hearts come out of it there (world)
		lap:Fed(food)                                   it eats out of the hand
		lap:Back(place, size, joined) -> seconds        its lights go home into it; it hops off, is large again, and thanks her
		lap:Keep(joined) -> seconds                     it hops down and waves
		lap:Stay() -> seconds                           the first friend: hic, one light hops back into it, the others go to her
		lap:Eye() -> CFrame, fov                        the lens
		lap:Destroy(seconds)
		Lap.Soon(ctx)                                   these hands will be seen in a moment (a fight has begun)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local BigRows = require(ReplicatedStorage.Content.Big)
local Foods = require(ReplicatedStorage.Content.Foods)
local Touch = require(ReplicatedStorage.Systems.Hold.Touch)
local Room = require(ReplicatedStorage.Systems.Ring.Room)

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
local exp, min, max, clamp, abs = math.exp, math.min, math.max, math.clamp, math.abs
local AWAY = CFrame.new(0, -9000, 0)
local LIGHT = 0.2 -- studs

local EYE, PITCH, FOV = 5, -7.5, 40 -- studs above the ground, degrees
local DEEP, WEDGE = 16, 0.8 -- studs before her in which no leaf hangs in the picture; how wide, a stud away
local SEAT = V(0, 3.42, -4.6) -- where its feet are
local TALL = 2
local SIT = 0.55 -- seconds until it sits
local HALF = TALL * 0.5
local TEACH = 2 -- seconds without a finger until a hand shows it
local HIC, STAY = 0.3, 2.9 -- the first friend: when the hiccup comes, how long the good end takes
local PATIENCE, LONGEST = 1.5, 3 -- so many seconds it waits for hands that are still being made, and for its body. Then it plays as it is

-- The hand that strokes: its face is what one looks at, never the back of a glove. Two fingers, a third as wide as it is.
local SMALL = 0.62
local FROM = 62 -- degrees: the hand comes from its own side and a little from below
local SLANT = math.tan(math.rad(90 - FROM)) -- so much lower do the fingers lie, a stud nearer to her side
local THICK = 0.24 / math.sin(math.rad(FROM)) -- half as thick as the two fingers, straight up
local EYES = 0.3 -- studs from the middle of its face to the middle of an eye
local OUT = 0.16 -- ... and from there to its outer end

-- Her hands by what they do; each is there twice, _l and _r. Real ones (hero) are written in here and nowhere else.
local HANDS = { cup = "toon/hold_cup", stroke = "toon/hold_touch", show = "toon/hold_show" }
local THINGS = {}
for _, name in HANDS do
	table.insert(THINGS, name .. "_l")
	table.insert(THINGS, name .. "_r")
end
-- A hand that has not come yet: one white shape, so that she sees at once where she strokes. How large, and where from its fingertips.
local MITTENS = {
	cup = { size = V(1.15, 0.42, 1.5), at = C(0, -0.2, 0.2) },
	stroke = { size = V(0.42, 0.95, 0.3), at = C(0, -0.42, 0.12) },
}
local GLOVE = Color3.fromRGB(255, 252, 244)

local BLISS = { rub = true, scratch = true, still = true, rock = true } -- eyes shut, it leans into the hand

local Lap = { MIDDLE = SEAT + V(0, HALF * 0.84, 0), THINGS = THINGS }
Lap.__index = Lap

local function soft(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Lap.Soon(ctx): boolean
	return ctx.World.Kit:Expect(THINGS)
end

function Lap.new(ctx, now, at)
	local land = if at.y then nil else ctx:Get("Land") -- in a hollow under a Hill there is no land, only its floor
	local y = at.y or Room.floor(land, at.x, at.z)
	local self = setmetatable({
		ctx = ctx,
		now = now,
		land = land,
		base = CFrame.new(at.x, y, at.z) * A(0, at.yaw or 0, 0),
		touch = Touch.new(now.game, now.seed, if now.eager then 0.5 else 0),
		t = 0,
		phase = "sit", -- "play" "wait" "back" "keep"
		since = 0,
		idle = 0, -- seconds without a finger
		wrong = 0, -- 1 to 0: it wriggles
		hop = 0, -- 1 to 0: a giggle, a thump
		seen = { wrong = 0, hit = 0 },
		side = 1, -- which hand strokes: 1 the right one, -1 the left one
		lights = {},
		calm = not ctx.Prefs.Motion(),
	}, Lap) :: any
	self.room = Room.new(land, self.base)
	self.room:Clear(DEEP, WEDGE)
	self.body = ctx.Critters.New({
		line = now.line,
		form = 1,
		size = TALL,
		stuff = now.stuff,
		coat = now.coat or nil,
		still = true,
		own = true,
		quiet = true,
		detail = "full",
	})
	self.body:LookAt(function()
		return (self:Eye()).Position
	end)
	local Kit = ctx.World.Kit
	Lap.Soon(ctx)
	self.hands = {} -- [side] = { cup, stroke, show = the mitten that shows her how, at = where its fingertips are, out = how much it strokes instead of carrying }
	for _, side in { -1, 1 } do
		local name = if side < 0 then "l" else "r"
		self.hands[side] = {
			cup = Kit:Put(HANDS.cup .. "_" .. name, AWAY, { shadow = false }),
			stroke = Kit:Put(HANDS.stroke .. "_" .. name, AWAY, { shadow = false, scale = SMALL }),
			show = Kit:Put(HANDS.show .. "_" .. name, AWAY, { shadow = false, scale = SMALL }),
			at = V(side * 1.7, 2.4, -3.4),
			out = 0,
			bend = 0, -- how firmly its fingertips lie on it
		}
	end
	self.mittens = {}
	if not Lap.Soon(ctx) then
		for _, hand in self.hands do
			self:_mitten(hand.cup, MITTENS.cup)
			self:_mitten(hand.stroke, MITTENS.stroke)
			self:_mitten(hand.show, MITTENS.stroke)
		end
	end

	local Big = ctx:Get("Big") -- THE LIGHT is drawn by it, everywhere the same
	for n = 1, min(now.lights, 8) do
		self.lights[n] = { glow = Big and Big.Glow and Big:Glow(LIGHT), gone = 0 }
	end

	self.take = ctx.Stage.Camera:Take({
		name = "Hold",
		priority = 50,
		blend = 0.35,
		step = function()
			return self:Eye()
		end,
		subject = function(): (Vector3?, number, any)
			local body = self.body
			local tall = body.height or TALL
			return if self.follows and self.seenAt
				then self.seenAt
				else body.place.Position + V(0, tall / 2, 0),
				tall,
				body
		end,
		through = function(): boolean
			return true -- whatever is in the way has made room (Room)
		end,
	})

	self:_mood()
	if now.eager then
		self:_say("happy")
	end
	return self
end

-- Would a body of so many studs stand in the way of the lens? It lies low over the hands, and goes far back when a house or a hill
-- gets its Big again: whoever stood there was a black picture for as long as it lasted.
local BACK = { 0, 0, 0.7, 2.6 } -- by the size it gets again
function Lap:Passes(where: Vector3, studs: number): boolean
	local p, wide = self.base:PointToObjectSpace(where), studs * 0.6 + 1.5
	return math.abs(p.X) < wide and p.Z > -wide and p.Z < BACK[self.now.size + 1] * 26 + wide
end

function Lap:Eye(): (CFrame, number)
	local s = self.touch
	local far = self.far or 0 -- it is large again: the lens goes back and up
	local bob = if self.calm then 0 else sin(self.t * 1.5) * 0.02
	local eye = V(0, EYE + s.lift * 0.35 + bob + far * 9, far * 26)
	local view = C(eye) * A(rad(PITCH + s.lift * 3), 0, 0)
	if self.follows and self.seenAt then -- and looks after it, all the way
		view = view:Lerp(CFrame.lookAt(eye, self.base:PointToObjectSpace(self.seenAt)), self.follows)
	end
	return self.base * view, FOV + far * 14
end

-- Where a point of the screen lies on its body: 0, 0 its belly, y = 1 the top of its head.
function Lap:On(x: number, y: number): (number, number)
	local ray = Workspace.CurrentCamera:ViewportPointToRay(x, y)
	local middle = self.base * (SEAT + V(0, HALF * 0.84, 0))
	local across, up = self.base.RightVector, Vector3.yAxis
	local face = across:Cross(up)
	local down = ray.Direction:Dot(face)
	if abs(down) < 1e-4 then
		return 0, 0
	end
	local hit = ray.Origin + ray.Direction * ((middle - ray.Origin):Dot(face) / down)
	return (hit - middle):Dot(across) / HALF, (hit - middle):Dot(up) / HALF
end

local MOOD = { still = "scared", look = "scared", rock = "calm", hum = "calm" }
function Lap:_mood()
	local s = self.touch
	self.bliss = self.phase == "play" and BLISS[s.game] and s.right > (if self.bliss then 0.3 else 0.55)
	local mood
	if self.phase ~= "play" then
		mood = if self.phase == "sit" then "calm" else "excited"
	elseif s.right > (if self.moodName == "happy" then 0.12 else 0.3) or s.full > 0.45 then
		mood = "happy" -- roughly right is right enough to smile: a plain face looks cross from so near
	else
		mood = MOOD[s.game] or "calm"
	end
	if mood ~= self.moodName then
		self.moodName = mood
		self.body:Mood(mood)
	end
	-- It sits; and when it is held right it shuts its eyes and leans into the hand. A leap of joy goes first.
	local does = self.body:Doing()
	local want = if self.bliss then "pet" else "sit"
	if not self.leaving and does ~= want and (does == nil or does == "sit" or does == "pet") then
		self.body:Do(want, { side = self.side })
	end
end

function Lap:_say(what: string, volume: number?)
	local at = self.base * (SEAT + V(0, TALL, 0))
	self.ctx.Stage.Sound:Voice(
		self.now.line,
		what,
		{ body = 0, stuff = self.now.stuff, at = at, volume = volume }
	)
end

function Lap:_go(phase: string)
	self.phase, self.since = phase, 0
	self:_mood()
end

-- ─── While she plays ─────────────────────────────────────────────────────────────────

function Lap:_play(dt: number, finger: any)
	local s, stage = self.touch, self.ctx.Stage
	local touch = { down = false, x = 0, y = 0 }
	if finger and finger.down then
		local x, y = self:On(finger.x, finger.y)
		touch = { down = true, x = x, y = y }
		self.idle = 0
	else
		self.idle += dt
	end
	if touch.down and not self.finger then
		self.body:Squash(0.12)
	end
	self.finger = if touch.down then touch else nil
	local was = s.right
	Touch.step(s, dt, touch)
	if s.wrong > self.seen.wrong then
		self.seen.wrong = s.wrong
		self.wrong = 1
		self:_say("surprised", 0.7)
		stage.Buzz("light")
	end
	if s.hit > self.seen.hit then
		self.seen.hit = s.hit
		self.hop = 1
		if s.game == "tickle" or s.game == "scratch" then
			self:_say("giggle")
		elseif s.game == "lift" then
			self:_say(if s.ask.y == 1 then "happy" else "giggle", 0.8)
		end
		stage.Buzz("light")
	end
	if was < 0.6 and s.right >= 0.6 and s.t > (self.said or 0) then
		self.said = s.t + 1.6
		self:_say(if s.game == "hum" then "happy" else "purr")
	end
	if s.right > 0.6 and s.t > (self.puff or 0) then
		self.puff = s.t + 0.9
		self:_hearts(1)
	end
	self:_mood()
	if s.full >= 1 then
		self:_go("wait")
		self.hop = 1
		self:_say("happy")
		self.body:Do("cheer", { seconds = 1.2 })
		self:_hearts(6)
		stage.Buzz("medium")
		if self.Full then
			self.Full()
		end
	end
end

-- What its body does while it is held: x, y, z, pitch, yaw, roll (degrees), tall.
function Lap:_ask(): (number, number, number, number, number, number, number)
	local s, t = self.touch, self.t
	local x, y, z, pitch, yaw, roll, tall = s.tilt * 0.62, s.lift * 0.75, 0, 0, 0, s.tilt * -17, 1
	if self.phase ~= "play" then
		return x, y, z, pitch, yaw, roll, tall
	end
	local wants = 1 - soft(s.right * 1.4) -- it asks louder while nobody listens
	local free = self.finger == nil
	if s.game == "rub" then
		pitch = 17 + sin(t * 3) * 2 * wants -- belly up
		y += abs(sin(t * 4)) * 0.05 * wants
	elseif s.game == "scratch" then
		roll += -s.ask.x * 34 * (0.75 + 0.25 * sin(t * 7) * wants)
		pitch = if s.ask.x == 0 then 15 else 0
		y += if s.right > 0.4 then abs(sin(t * 26)) * 0.03 else 0 -- its leg drums
	elseif s.game == "rock" then
		local by = if free then sin(t * 2.9) * 0.34 else 0
		x += by
		roll += by * -26
	elseif s.game == "lift" then
		if s.ask.y == 1 and s.lift < 0.7 then
			y += abs(sin(t * 7)) * 0.16
			pitch = 9
		elseif s.ask.y == 0 and s.lift > 0.3 then
			pitch = -14
		end
		roll += if s.lift > 0.7 then sin(t * 5) * 7 else 0
	elseif s.game == "still" then
		local shiver = (1 - s.full) * (1 - soft(s.right * 1.3))
		x += sin(t * 31) * 0.05 * shiver
		yaw = sin(t * 9) * 16 * shiver
	elseif s.game == "tickle" then
		roll += s.ask.x * -30 + sin(t * 8) * 4 * wants -- this is where it wriggles
		pitch = if s.ask.y < -0.4 then 14 else 0
	elseif s.game == "hum" then
		local on = s.ask.on
		self.breath = (self.breath or 0) + ((if on then 1 else 0) - (self.breath or 0)) * 0.12
		tall = 1 + self.breath * 0.07
		roll += if on then sin(t * 4.2) * 7 else 0
	elseif s.game == "look" then
		local goal = if s.ask.on then 140 else 0
		self.shy = (self.shy or 0) + (goal - (self.shy or 0)) * 0.16
		yaw = self.shy
	end
	return x, y, z, pitch, yaw, roll, tall
end

function Lap:_hearts(n: number)
	if self.Heart then
		self.Heart(self.base * (SEAT + V(-0.3 * self.side, TALL * 0.8, 0.4)), n)
	end
end

-- Where the fingertips lie when she touches x, y (from the middle of its belly, in studs): on the skin, never on its eyes or
-- its mouth. A finger that is there strokes its cheek or its chin.
function Lap:_skin(x: number, y: number, side: number): Vector3
	local seat = self.base * C(SEAT)
	local z = 0.5
	if self.put and self.body.mesh then
		local function mark(name: string): Vector3
			return seat:PointToObjectSpace(self.put * self.body:Local(name).Position)
		end
		local mouth, head, neck = mark("mouth"), mark("head"), mark("neck")
		-- The fingers lie from their tips outwards and down: its mouth and both eyes, as far as they are on that side of the tips, stay
		-- free along the whole line. Over them, under them or beside them, whichever is nearest.
		local Y, brow = y + HALF * 0.84, head.Y - mouth.Y
		local over, under, out, hit = 0, 0, 0, false
		for eye = -1, 1 do
			local half = if eye == 0 then 0.08 else 0.22 * brow
			local ahead = (mouth.X + eye * EYES - x) * side + OUT
			if ahead > 0 then
				local at = Y
					- SLANT * max(0, ahead - OUT)
					- (if eye == 0 then mouth.Y else mouth.Y + 0.4 * brow)
				local need = THICK + half
				hit = hit or abs(at) < need
				over, under, out = max(over, need - at), max(under, need + at), max(out, ahead)
			end
		end
		if hit then
			if under <= out and under <= over then
				y -= under
			elseif over < out then
				y += over
			else
				x += side * out
			end
		end

		-- The belly lies behind the chin, and everything goes back towards the sides.
		local up = clamp((y + HALF * 0.84 - neck.Y) / max(0.2, mouth.Y - neck.Y), 0, 1)
		z = (neck.Z + 0.24) * (1 - up) + (mouth.Z - 0.02) * up
		z -= 0.42 * min(1, abs(x - mouth.X) / 0.75) ^ 2
	end
	return V(x, HALF * 0.84 + y, max(0.2, z))
end

function Lap:_mitten(thing: any, how: any)
	local part, round = Instance.new("Part"), Instance.new("SpecialMesh")
	part.Name, part.Material, part.Color, part.Size = "Mitten", Enum.Material.SmoothPlastic, GLOVE, how.size
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.CFrame = AWAY
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = part
	part.Parent = Workspace
	self.mittens[thing] = { part = part, at = how.at }
	self.ctx.World.Kit:Watch(thing, function()
		self:_bare(thing)
	end)
end

function Lap:_bare(thing: any)
	local mitten = self.mittens[thing]
	if mitten then
		self.mittens[thing] = nil
		mitten.part:Destroy()
	end
end

local CARRIED = { lift = true, rock = true, hum = true } -- both hands stay under it

function Lap:_hands(dt: number, seat: CFrame, spread: number)
	local s = self.touch
	if (self.far or 0) > 0.08 then -- seen from behind she has hands of her own
		for _, hand in self.hands do
			hand.cup:PivotTo(AWAY)
			hand.stroke:PivotTo(AWAY)
			hand.show:PivotTo(AWAY)
		end
		return
	end
	-- One hand strokes: under the finger, or by itself when she waits too long.
	local at, shows, up = nil, false, false
	if self.phase == "play" and not CARRIED[s.game] then
		if self.finger then
			at = self.finger
		elseif self.idle > TEACH then
			at, shows = Touch.auto(s), true
			up = not at.down
		end
	end
	-- The left ear is the left hand's: no arm lies across its face.
	if at and (s.game == "scratch" or s.game == "tickle") and abs(at.x) > 0.22 then
		self.side = if at.x < 0 then -1 else 1
	end
	local low = -0.02 + sin(self.t * 1.6) * 0.02
	for side, hand in self.hands do
		local strokes = at ~= nil and side == self.side
		hand.out += ((if strokes then 1 else 0) - hand.out) * (1 - exp(-dt * 22))
		local place = SEAT + V(side * 1.9, -0.9, 1.4)
		if strokes then
			place = SEAT + self:_skin(clamp(at.x, -1.6, 1.6) * HALF, clamp(at.y, -1.4, 1.6) * HALF, side)
			if up then
				place += V(side * 0.35, -0.25, 0.4)
			end
		end
		local was = hand.at
		hand.at += (place - hand.at) * (1 - exp(-dt * (if shows then 12 else 40)))
		-- The fingers bend round the place where they lie, more when they move; it gives way there.
		local pace = if dt > 0 then min(1, (hand.at - was).Magnitude / dt / 5) else 0
		local firm = if strokes and not up then 0.6 + 0.4 * pace else 0
		hand.bend += (firm - hand.bend) * (1 - exp(-dt * 14))
		if strokes then
			hand.shows = shows -- it leaves as what it came
		end
		local seen, other = hand.stroke, hand.show
		if hand.shows then
			seen, other = other, seen
		end
		other:PivotTo(AWAY)
		seen:PivotTo(
			if hand.out > 0.04
				then self.base * C(hand.at) * A(0, 0, rad(side * FROM)) * A(
					rad(
						-8 - 24 * hand.bend + (if s.game == "scratch" then sin(self.t * 24) * 9 * pace else 0)
					),
					0,
					0
				)
				else AWAY
		)
		hand.cup:PivotTo(
			seat
				* C(side * (0.52 + spread + hand.out * 1.3), low - hand.out * 2, 0.1 + hand.out * 0.6) -- the one that strokes has left: no fingertips at the edge
				* A(rad(8), rad(side * 24), rad(side * 10))
		)
	end
end

local function out(light)
	if light.glow then
		light.glow:Stop()
		light.glow = nil
	end
end

-- Its lights circle over it until it is decided.
function Lap:_circle(dt: number)
	local n = #self.lights
	for index, light in self.lights do
		local a = self.t * 1.3 + index / n * 2 * pi
		local at = self.base
			* (SEAT + V(cos(a) * 1.45, TALL * 0.86 + sin(self.t * 2 + index) * 0.1, sin(a) * 0.75 + 0.1))
		if self.phase == "back" then
			light.gone = min(1, light.gone + dt / 0.28 * (if self.since > (index - 1) * 0.09 then 1 else 0))
			local into = self.base * (SEAT + V(0, TALL * 0.45, 0))
			at = at:Lerp(into, light.gone * light.gone)
			if light.gone >= 1 and not light.done then
				light.done = true
				out(light)
				self.ctx.Stage.Sound:Play("light", { count = index })
				self.body:Gulp(0.4)
			end
		end
		if self.phase == "stay" and self.since > HIC then
			-- The first one was swallowed with the hiccup; the others are hers: to her, under the lens.
			local mine = index > 1
			light.gone = min(1, light.gone + dt / 0.45 * (if self.since > HIC + index * 0.24 then 1 else 0))
			local to = if mine then self.base * V(0, 3.1, -0.9) else self.base * (SEAT + V(0, TALL * 0.5, 0))
			at = at:Lerp(to, light.gone * light.gone) + V(0, sin(light.gone * pi) * 0.5, 0)
			if light.gone >= 1 and not light.done then
				light.done = true
				out(light)
				self.ctx.Stage.Sound:Play("light", { count = index })
				if not mine then
					self.body:Gulp(0.4)
				end
			end
		end
		if light.glow and not light.done then
			light.glow:Tail(light.gone > 0)
			light.glow:Put(at)
		end
	end
end

-- Its body and the hands are really there, or have been waited for long enough.
function Lap:_here(): boolean
	local body = self.body.mesh ~= nil or self.since > SIT + LONGEST
	return body and (self.since > SIT + PATIENCE or Lap.Soon(self.ctx))
end

function Lap:Step(dt: number, finger: any)
	self.t += dt
	self.since += dt
	self.room:Step(dt)
	self.wrong = max(0, self.wrong - dt * 1.9)
	self.hop = max(0, self.hop - dt * 3.2)
	if self.phase == "sit" and self.since >= SIT and self:_here() then
		self:_go("play")
	elseif self.phase == "play" then
		self:_play(dt, finger)
	elseif self.phase == "stay" then
		self:_stay()
	end
	if self.leaving then
		self:_leave(dt)
	else
		local x, y, z, pitch, yaw, roll, tall = self:_ask()
		local drop = 1 - soft(self.since / SIT)
		if self.phase == "sit" and self.now.eager then
			-- By itself: out of the grass, one somersault, into her hands.
			local u = min(1, self.since / SIT)
			y += -3.2 * (1 - u) + sin(u * pi) * 2.4
			z -= 5 * (1 - u)
			pitch -= 360 * (1 - soft(u))
		elseif self.phase == "sit" then
			y += drop * 2.6 - sin(min(1, self.since / SIT) * pi) * 0.1
		end
		if self.phase == "stay" then
			pitch += 17 * (1 - soft((self.since - 1.1) / 0.3)) -- belly up, until it has all of it
		end
		y += sin(self.hop * pi) * 0.22
		roll += sin(self.wrong * 26) * 15 * self.wrong
		yaw += sin(self.wrong * 21) * 12 * self.wrong
		-- Where a finger lies its fur gives way, and it leans against it.
		local press = self.hands[self.side].bend * self.hands[self.side].out
		x -= self.side * 0.035 * press
		z -= 0.05 * press
		local seat = self.base * C(SEAT + V(x, y, z))
		-- It looks at her: her side is +z.
		self.put = seat * A(0, pi + rad(yaw), 0) * A(rad(pitch), 0, rad(roll))
		self.body:Place(self.put)
		if abs(tall - (self.tall or 1)) > 0.004 then
			self.tall = tall
			self.body:Resize(TALL * tall, 0)
		end
		self:_hands(dt, seat * A(0, 0, rad(roll * 0.35)), 0)
	end
	self:_circle(dt)
	for thing, mitten in self.mittens do
		mitten.part.CFrame = thing:GetPivot() * mitten.at
	end
end

-- ─── What becomes of it ──────────────────────────────────────────────────────────────

function Lap:Fed(food: string)
	local thing = self.ctx.World.Kit:Put(
		Foods.ById[food].world .. "/food_" .. food,
		self.base * C(SEAT + V(0, TALL * 0.55, 0.9)),
		{ scale = 0.5 }
	)
	self.body:Do("eat", { seconds = 0.9 })
	self.body:Gulp(1)
	task.delay(0.7, function()
		self.ctx.World.Kit:Drop(thing)
	end)
end

-- place = where it goes (world), size = how large it is there again
function Lap:Back(place: Vector3, size: number, joined: boolean): number
	self:_go("back")
	self.leaving = {
		from = 0.2 + #self.lights * 0.09 + 0.28,
		to = place,
		size = size,
		joined = joined,
		pop = false,
	}
	self.ctx.Stage.Sound:Play("hold.back", { body = size, stuff = self.now.stuff, line = self.now.line })
	return self.leaving.from + 0.75 + (if joined then 3.4 else 1.7)
end

function Lap:Keep(joined: boolean): number
	self:_go("keep")
	self.leaving = { from = 0.25, to = nil, size = 0, joined = joined, pop = true }
	self.ctx.Stage.Sound:Play("hold.keep")
	return if joined then 0.9 else 1.7
end

function Lap:Stay(): number
	self:_go("stay")
	return STAY
end

function Lap:_stay()
	local was, t = self.stayed or 0, self.since
	self.stayed = t
	if was < HIC and t >= HIC then
		self.hop = 1
		self.body:Squash(0.3)
		self:_say("surprised")
	elseif was < 1.3 and t >= 1.3 then
		self.hop = 1
		self:_say("happy")
		self.body:Do("cheer", { seconds = 1.2 })
		self:_hearts(8)
	end
end

function Lap:_leave(dt: number)
	local go, t = self.leaving, self.since
	local seat = self.base * SEAT
	local facing = pi
	if self.phase == "keep" then
		if go.joined then -- it stays: up to her cheek
			local u = soft(t / 0.5)
			self.body:Place(self.base * C(SEAT + V(0.35 * u, 0.55 * u, 1.3 * u)) * A(0, pi, rad(-14 * u)))
		else
			-- Down it hops, waves, and is off between the flowers.
			local down = self:_ground(self.base * V(0.6, 0, -9))
			local u = clamp((t - go.from) / 0.5, 0, 1)
			local at = seat:Lerp(down, u) + V(0, sin(u * pi) * 1.2, 0)
			if u >= 1 and not go.waves then
				go.waves = true
				self.body:Do("wave", { seconds = 0.8 })
			end
			self.body:Place(CFrame.new(at) * self.base.Rotation * A(0, facing, 0))
		end
	else
		local u = clamp((t - go.from) / 0.75, 0, 1)
		local down = self:_ground(go.to)
		local at = seat:Lerp(down, u) + V(0, sin(u * pi) * (4 + (down - seat).Magnitude * 0.18), 0)
		if u >= 1 and not go.pop then
			go.pop = true
			local studs = BigRows.SIZES[go.size + 1].studs
			self.body:Resize(studs, 0.3)
			self.ctx.Stage.Moment("size", down, {
				body = go.size,
				was = 0,
				stuff = self.now.stuff,
				line = self.now.line,
			})
			self.body:Do("cheer", { seconds = 1.2 })
			self.far = 0
		end
		if go.pop then
			-- The lens goes back so that all of it is in the picture.
			self.far += (BACK[go.size + 1] - self.far) * (1 - exp(-dt * 5))
		end
		local back = t - go.from - 0.75 - 1.4
		if go.joined and back > 0 then
			-- And small again, into her hands: it comes along.
			if not go.home then
				go.home = true
				self.body:Resize(TALL, 0.18)
				self:_say("happy")
			end
			local w = clamp((back - 0.15) / 0.6, 0, 1)
			at = down:Lerp(seat, soft(w)) + V(0, sin(w * pi) * 5, 0)
			self.far *= exp(-dt * 9)
			if w >= 1 and not go.hearts then
				go.hearts = true
				self:_hearts(8)
				self.body:Do("cheer", { seconds = 1.1 })
			end
		end
		-- The lens goes with it: up in the leap, over all of it when it is large, and down again into her hands.
		local tall = if go.pop and not go.home then BigRows.SIZES[go.size + 1].studs else TALL
		local middle = at + V(0, tall * 0.45, 0)
		self.seenAt = if self.seenAt then self.seenAt:Lerp(middle, 1 - exp(-dt * 12)) else middle
		local goal = if t < go.from or go.hearts then 0 else 1
		self.follows = (self.follows or 0) + (goal - (self.follows or 0)) * (1 - exp(-dt * 6))
		if self.calm then -- two cuts instead of a flight: all of it when it is large again, and her hands when it is back
			local large = go.pop and not go.home
			if large ~= (self.cut or false) then
				self.cut = large
				if self.ctx.Stage.Camera.Soften then
					self.ctx.Stage.Camera.Soften()
				end
			end
			self.far, self.follows = if large then BACK[go.size + 1] else 0, if large then 1 else 0
			self.seenAt = down + V(0, tall * 0.45, 0)
		end
		local to = self.base.Position - down
		facing = if u > 0.9 and to.Magnitude > 1 then math.atan2(-to.X, -to.Z) else nil
		local turn = if facing then A(0, facing, 0) else self.base.Rotation * A(0, pi, 0)
		self.body:Place(CFrame.new(at) * turn)
	end
	self:_hands(
		dt,
		self.base * C(SEAT + V(0, -0.12 * sin(min(1, t * 3) * pi), 0)),
		if go.home then 0 else 0.12
	)
end

function Lap:_ground(at: Vector3): Vector3
	return V(at.X, if self.land then Room.floor(self.land, at.X, at.Z) else self.base.Y, at.Z)
end

function Lap:Destroy(seconds: number?)
	self.take:Release(seconds or 0.5)
	if seconds then
		self.room:Back() -- whoever says how long goes on stepping it (Hold)
	else
		self.room:Destroy()
	end
	self.body:Destroy()
	for thing in table.clone(self.mittens) do
		self:_bare(thing)
	end
	for _, hand in self.hands do
		self.ctx.World.Kit:Drop(hand.cup)
		self.ctx.World.Kit:Drop(hand.stroke)
		self.ctx.World.Kit:Drop(hand.show)
	end
	for _, light in self.lights do
		out(light)
	end
end

return Lap

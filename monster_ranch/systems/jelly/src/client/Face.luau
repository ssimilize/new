--[[
	Face: Medusa is looked at, and looks back. Her eyes follow whoever flies highest over the lagoon, each eye for itself, and jump to the
	spot where somebody lands; she squints when it was her nose, shuts the eye one lands on, makes an O for her bubble and laughs when it
	bursts. The laugh runs round her hem. Rules: shared/Face.

		local face = Face.new(ctx)
		face:Step(dt, beat, gum, held)     near the lagoon; gum = how large her bubble is, held = the lagoon is in her cheeks (Clock.breath)
		face:Laugh(seconds)
		face:Bounced(what)                 see Bouncer
		face:Clear()
]]

local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage").Systems.Jelly
local Clock = require(Shared.Clock)
local Rules = require(Shared.Face)
local Thing = require(script.Parent.Thing)

local Face = {}
Face.__index = Face

local V, CF, ANGLES = Vector3.new, CFrame.new, CFrame.Angles
local MIDDLE = V(Rules.X, 0, Rules.Z)
local AWAY = CF(0, -900, 0)
local HARD = 37.7 -- how wide jelly/gum is: a ball the bodies know (mount/Shapes), so it stands in for her eyes
local TURN = 7 -- how quickly she looks somewhere else
local LOOK = 0.25 -- seconds until she thinks again about whom to look at
local HIGH = 40 -- who is so high up makes her open her eyes wide

function Face.new(ctx: any): any
	return setmetatable({
		ctx = ctx,
		eyes = nil,
		laugh = 0, -- seconds
		squint = 0,
		spot = nil, -- where somebody has just landed: { at, left }
		poked = { 0, 0 },
		mouth = 0, -- 0 an O, 1 laughs
		shake = 0, -- how much of the giggle is in her hem
		think = 0,
		riders = {},
	}, Face)
end

function Face:_build()
	local ctx, Mount = self.ctx, self.ctx:Get("Mount")
	self.eyes, self.cheeks, self.hem = {}, {}, {}
	for n, at in Rules.EYES do
		local here = CF(MIDDLE + at)
		self.eyes[n] = {
			ball = Thing.new(ctx, "jelly/face_eye", here),
			lid = Thing.new(ctx, "jelly/face_lid", here),
			hood = Thing.new(ctx, "jelly/face_hood", here),
			yaw = math.pi,
			pitch = 0,
			open = 0.7,
		}
		Mount:Solid(
			"jelly_eye_" .. n,
			"jelly/gum",
			CF(MIDDLE + at - V(0, Rules.R, 0)),
			Rules.R * 2 / HARD,
			self.eyes[n].ball.instance
		)
	end
	for n, at in Rules.CHEEKS do
		self.cheeks[n] = Thing.new(ctx, "jelly/face_cheek", CF(MIDDLE + at))
	end
	for n = 1, Rules.HEM.count do
		self.hem[n] = Thing.new(ctx, "jelly/face_hem", CF(MIDDLE))
	end
	self.nose = Thing.new(ctx, "jelly/face_nose", CF(MIDDLE + Rules.NOSE))
	self.o = Thing.new(ctx, "jelly/face_o", CF(MIDDLE + Rules.MOUTH))
	self.grin = Thing.new(ctx, "jelly/face_laugh", CF(MIDDLE + Rules.MOUTH))
end

-- What she looks at, from her middle.
function Face:_seen(dt: number): Vector3?
	local spot = self.spot
	if spot then
		spot.left -= dt
		if spot.left > 0 then
			return spot.at
		end
		self.spot = nil
	end
	local Mount = self.ctx:Get("Mount")
	self.think -= dt
	if self.think <= 0 then
		self.think = LOOK
		table.clear(self.riders)
		for _, player in Players:GetPlayers() do
			local seen = Mount:Seen(player.UserId)
			if seen then
				local at = seen.at - MIDDLE
				table.insert(self.riders, {
					user = player.UserId,
					x = at.X,
					z = at.Z,
					up = at.Y > Rules.skin(at.X, at.Z) + 6,
				})
			end
		end
		self.user = Rules.pick(self.riders, self.user)
	end
	local seen = self.user and Mount:Seen(self.user)
	return if seen then seen.at + V(0, seen.tall * 0.6, 0) - MIDDLE else nil
end

local function toward(from: number, to: number, share: number): number
	return from + ((to - from + math.pi) % (2 * math.pi) - math.pi) * share
end

function Face:_eyes(dt: number, beat: number, held: number, beats: number)
	local seen = self:_seen(dt)
	local awake = Rules.awake(self.ctx:Get("Land"):Hour())
	local wide = held > 0.5 or seen ~= nil and seen.Y > Rules.EYES[1].Y + HIGH
	-- Nobody there: she dreams into the sky.
	local target = seen or V(math.sin(beat / 16) * 200, 170, -300 + math.cos(beat / 11) * 60)
	for n, eye in self.eyes do
		self.poked[n] = math.max(0, self.poked[n] - dt)
		local at = Rules.EYES[n] + V(0, 1.6 * beats, 0)
		local yaw, pitch = Rules.gaze(at, target)
		local share = 1 - math.exp(-TURN * dt)
		eye.yaw = toward(eye.yaw, yaw, share)
		eye.pitch += (pitch - eye.pitch) * share
		local open = if wide then 1 else awake
		if self.squint > 0 or self.poked[n] > 0 then
			open = 0
		elseif self.poked[3 - n] > 0 then
			open = 1
		elseif self.laugh > 0 then
			open = 0.66 -- lower, and a laugh looks cross
		end
		open = math.min(open, 1 - Rules.blink(beat, n))
		eye.open += (open - eye.open) * (1 - math.exp(-22 * dt))
		local look = CF(MIDDLE + at) * ANGLES(0, eye.yaw, 0)
		local gaze = look * ANGLES(-eye.pitch, 0, 0)
		eye.ball:Set(gaze, 1)
		eye.lid:Set(gaze * ANGLES(-math.rad(Rules.lid(eye.open) - 90), 0, 0), 1)
		eye.hood:Set(look * ANGLES(math.rad(-62), 0, 0), 1)
	end
end

function Face:Step(dt: number, beat: number, gum: number, held: number)
	if not self.eyes then
		self:_build()
	end
	self.laugh = math.max(0, self.laugh - dt)
	self.squint = math.max(0, self.squint - dt)
	local beats = Clock.pulse(beat)
	self:_eyes(dt, beat, held, beats)

	-- Two mouths, one goes flat while the other comes up.
	local _, laughs = Rules.mouth(gum, if self.laugh > 0 then 1 else 0)
	self.mouth += (laughs - self.mouth) * (1 - math.exp(-14 * dt))
	local grin, o = self.mouth, 1 - self.mouth
	local gay = if self.laugh > 0 then math.abs(math.sin(beat * math.pi * 1.5)) else 0
	local lips = CF(MIDDLE + Rules.MOUTH)
	local blows = (1 + 0.05 * math.sin(beat * math.pi) * gum) * (0.7 + 0.3 * o)
	self.o:Set(if o > 0.04 then lips else AWAY, V(blows, math.max(0.05, o) * (1 + 0.4 * gum), blows))
	self.grin:Set(
		if grin > 0.04 then lips else AWAY,
		V(0.6 + 0.4 * grin, math.max(0.05, grin), (0.6 + 0.4 * grin) * (1 + 0.06 * gay))
	)

	-- Her cheeks glow more when she laughs, and most with the lagoon in them.
	local puff = 1 + 0.08 * beats + 0.18 * math.max(grin, if self.laugh > 0 then 0.8 else 0) + 0.35 * held
	for n, cheek in self.cheeks do
		cheek:Set(
			CF(MIDDLE + Rules.CHEEKS[n]) * (if n == 1 then ANGLES(0, math.pi, 0) else CFrame.identity),
			V(puff, 1, puff)
		)
	end
	local flat = if self.squint > 0 then 0.55 + 0.45 * math.abs(math.cos(self.squint * 12)) else 1
	self.nose:Set(CF(MIDDLE + Rules.NOSE + V(0, 1.2 * beats, 0)), V(2 - flat, flat, 2 - flat))

	-- The hem breathes; a giggle runs round it from her chin.
	self.shake += ((if self.laugh > 0 then 1 else 0) - self.shake) * (1 - math.exp(-5 * dt))
	for n, lobe in self.hem do
		local at, swell = Rules.hem(n, beat, self.shake)
		lobe:Set(CF(MIDDLE) * at, V(swell, swell * swell, swell))
	end
end

function Face:Laugh(seconds: number)
	self.laugh = math.max(self.laugh, seconds)
end

function Face:Bounced(what: any)
	local at = V(what.x, what.y, what.z)
	local mine = at - MIDDLE
	local far = math.sqrt(mine.X ^ 2 + mine.Z ^ 2)
	if far > Rules.SEE or not self.eyes then
		return
	end
	self.spot = { at = mine, left = 0.6 }
	if far > 130 then
		return
	end
	local Stage = self.ctx.Stage
	local part = Rules.part(mine.X, mine.Y, mine.Z)
	if part == "nose" then
		self.squint, self.spot.left = 0.8, 1
		self:Laugh(2.4)
		Stage.Fx:Burst("stars", at, { size = 5 })
		Stage.Sound:Play("wobble", { at = at, pitch = 0.6 })
		Stage.Sound:Play("hill.laugh", { at = at, volume = 0.6, pitch = 1.3 })
	elseif part then
		self.poked[if part == "left" then 1 else 2] = 0.9
		Stage.Fx:Burst("dizzy", at, { size = 5 })
		Stage.Sound:Play("wobble", { at = at, pitch = 0.45 })
	elseif what.tapped and what.count >= 4 then
		self:Laugh(1.6) -- it tickles
	end
end

function Face:Clear()
	if not self.eyes then
		return
	end
	local Mount = self.ctx:Get("Mount")
	for n, eye in self.eyes do
		Mount:Solid("jelly_eye_" .. n, nil)
		for _, name in { "ball", "lid", "hood" } do
			eye[name]:Drop()
		end
	end
	for _, list in { self.cheeks, self.hem, { self.nose, self.o, self.grin } } do
		for _, one in list do
			one:Drop()
		end
	end
	self.eyes, self.user, self.spot = nil, nil, nil
end

return Face

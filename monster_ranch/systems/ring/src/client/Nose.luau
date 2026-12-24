--[[
		Nose: a tie. The two stand nose to nose and push; a ring closes on another one that lies around their two faces, and never crosses an
	eye. When it touches, whoever taps pushes the other one over. It needs no word: the first ones are slow, four notes climb to the touch,
	and the touch itself thumps. White, as every clock of a fight: gold is Big and nothing else.

		Nose.new(stand, folder) -> nose
		nose:Begin(event, place, size)     event = Nose of the server; place = between the noses, size = studs of the larger one
		nose:Tap(now) -> seconds beside the touch | nil     nil: not now, or she has tapped already
		nose:Lean(now) -> x, press         how the two push, in shares of their height
		nose:Step(now, eye)                nose:End()       nose.event = the one that runs
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Ring.Config)
local Places = require(ReplicatedStorage.Systems.Ring.Places)

local C, A, V = CFrame.new, CFrame.Angles, Vector3.new
local pi, sin, cos, exp, clamp = math.pi, math.sin, math.cos, math.exp, math.clamp
local AWAY = C(0, -9000, 0)
local CHALK = Color3.fromRGB(255, 250, 236)
local CLOSING, GOAL = 32, 20 -- pieces of each ring: the one that closes is a smooth round, the one it closes on a line of dots
local NEAR = 0.55 -- so much nearer to the lens than the noses, and so much smaller: nobody stands in front of it
local TOUCH, OPEN = 0.5, 2 -- radius of the ring around the faces, of the larger one's height; the other one begins so many times as wide
local WIDEST = 0.86 -- ... the first one never more of half the picture than this

local NOTES = 4

local Nose = {}
Nose.__index = Nose

local function piece(folder, shape: Enum.PartType)
	local part = Instance.new("Part")
	part.Shape = shape
	part.Name, part.Material, part.Color = "Chalk", Enum.Material.Neon, CHALK
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.CFrame = AWAY
	part.Parent = folder
	return part
end

function Nose.new(stand, folder)
	local self = setmetatable({ stand = stand, closing = {}, goal = {}, event = nil }, Nose) :: any
	for i = 1, CLOSING do
		self.closing[i] = piece(folder, Enum.PartType.Cylinder)
	end
	for i = 1, GOAL do
		self.goal[i] = piece(folder, Enum.PartType.Ball)
	end
	return self
end

function Nose:Begin(event, place: Vector3, size: number)
	self.event, self.place, self.size = event, place, size
	self.tapped, self.note = nil, 0
end

-- A tap so early that it cannot count is none: the thumb was still on the ladder.
function Nose:Tap(now: number): number?
	local event = self.event
	if not event or self.tapped then
		return nil
	end
	local off = now - event.at
	if off < -Config.WIDE or off > Config.WIDE then
		return nil
	end
	self.tapped = now
	local sound = self.stand.stage.Sound
	sound:Play("bounce", { at = self.place, pitch = 1.5, volume = 0.8 })
	self.stand.stage.Buzz("medium")
	return off
end

function Nose:Lean(now: number): (number, number)
	local event = self.event
	local tight = clamp(1 - (event.at - now) / event.long, 0, 1)
	return sin(now * 8.5) * (0.02 + 0.045 * tight), 1 - 0.1 * tight + 0.03 * sin(now * 23)
end

function Nose:_draw(list, r: number, thick: number, see: number, turn: number, eye: Vector3)
	local mid = eye:Lerp(self.place, NEAR)
	r, thick = r * NEAR, thick * NEAR
	local long = if list == self.goal then thick else 2 * pi * r / #list * 1.08

	turn %= 2 * pi -- `now` is the clock of the server: an angle that long has no room for the pieces in a CFrame
	for i, part in list do
		local a = i / #list * 2 * pi + turn
		part.Size = V(long, thick, thick)
		part.Transparency = see
		part.CFrame = self.stand:Frame(C(mid + V(cos(a) * r, sin(a) * r, 0)) * A(0, 0, a + pi / 2))
	end
end

function Nose:Step(now: number, eye: Vector3)
	local event = self.event
	if not event then
		return
	end
	local left = event.at - (self.tapped or now)
	local wide = math.tan(math.rad(Places.FOV / 2)) * (eye - self.place).Magnitude
	local touch = math.min(self.size * TOUCH, wide * WIDEST)
	local open = touch * OPEN
	local thick = touch * 0.045 + wide * 0.01

	local since = now - event.at
	-- The touch: both rings are one, and swell with it.
	local beat = if since >= 0 then exp(-since * 7) else 0
	local gone = clamp((since - Config.WIDE) / 0.2, 0, 1)
	self:_draw(self.goal, touch * (1 + 0.12 * beat), thick * (1.5 + beat), 0.1 + 0.9 * gone, -now * 0.4, eye)
	if left <= event.long then
		local share = clamp(left / event.long, 0, 1)
		local late = if left < 0 then -left / Config.WIDE else 0
		local r = touch + (open - touch) * share - touch * 0.08 * math.min(1, late)

		local see = if self.tapped then 0 else 0.35 * share
		self:_draw(self.closing, r * (1 + 0.08 * beat), thick, see + (1 - see) * gone, now * 0.6, eye)
		local note = math.floor((1 - clamp((event.at - now) / event.long, 0, 1)) * NOTES)
		if note > self.note then
			self.note = note
			local stage = self.stand.stage
			stage.Sound:Play("aim", { at = self.place, pitch = 0.9 + 0.15 * note, volume = 0.7 })
			if note == NOTES then
				stage.Sound:Play("thud", { at = self.place, volume = 0.9 })
				stage.Camera:Kick({ fov = -2 })
			end
		end
	end
end

function Nose:End()
	if self.event then
		self.event = nil
		for _, list in { self.closing, self.goal } do
			for _, part in list do
				part.CFrame = AWAY
			end
		end
	end
end

return Nose

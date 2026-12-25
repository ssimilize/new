--[[
	Touch: put a finger on a thing and slide. Up: it grows, down: it shrinks. The same with the left mouse button; R and F on a
	keyboard and the triggers of a pad change the thing with the rim.

		local touch = Touch.new(ctx, Big, rim)
		touch:Step(dt)
		touch.thing           the one with the rim now | nil

	How a finger that slides is told from one that looks around: only a finger that came down ON a thing one can reach can slide it.
	It slides when it goes up or down first, or has rested on the thing for a moment; sideways first is looking around, and the
	picture turns as if nothing had been there. While it slides the picture stands still. Scenery without a rim (thing.rim = false)
	wants a longer rest and nothing else: up and down over it is looking up and down. The thumb that walks (left, below) takes nothing.
	On a friend (thing.friend = user id) every step up is a light into his hand, and a tap is thing.tap(): up behind him (true: it answers itself, no nod).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Content.Big)

local SLIDE = 46 -- points for one size; on a small phone a thumb goes three of them without lifting
local FIRST = 16 -- points until it is clear what the finger wants
local REST = 0.16 -- seconds on a thing, and it has it
local PLAIN = 0.35 -- the same on scenery
local STILL = 9 -- points a resting finger may tremble
local REACH = 60 -- as the server has it (mount, Config.REACH)
local LOOK = 0.12 -- seconds between two looks for the nearest thing

local Touch = {}
Touch.__index = Touch

local function mouse(input: any): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

function Touch.new(ctx: any, Big: any, rim: any): any
	local self = setmetatable(
		{ ctx = ctx, Big = Big, rim = rim, holds = {}, thing = nil, wait = 0, hover = false },
		Touch
	) :: any
	local bin = ctx.Bin
	bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		if taken then
			return
		elseif input.UserInputType == Enum.UserInputType.Touch or mouse(input) then
			self:_down(input)
		elseif input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonR2 then
			self:Nudge(1)
		elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonL2 then
			self:Nudge(-1)
		end
	end))
	bin:Add(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			self:_move(self.holds[input], input)
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			self.hover = true
			self:_move(self.holds.mouse, input)
		end
	end))
	bin:Add(UserInputService.InputEnded:Connect(function(input)
		self:_up(if mouse(input) then "mouse" else input)
	end))
	return self
end

function Touch:_eye(): any
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Eye()
end

-- Within reach of a light, as the server measures it.
function Touch:_reaches(thing: any): boolean
	local Mount = self.ctx:Get("Mount")
	if not Mount or not thing or Mount:Busy() then
		return false
	end
	local at = Mount:Place().Position
	local dx, dz = at.X - thing.at.X, at.Z - thing.at.Z
	local size = self.Big:Size(thing.key, thing.natural)
	local far = REACH + (Rules.SIZES[Mount:Size() + 1].studs + Rules.SIZES[size + 1].studs) / 2 - 2
	return dx * dx + dz * dz < far * far
end

function Touch:At(point: Vector2 | Vector3): any
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	-- a finger is thick: when there is nothing exactly under it, a little beside it counts as well
	local thing = self.Big:Under(ray.Origin, ray.Direction)
	if thing and self:_reaches(thing) then
		return thing
	end
	for _, off in { { 0, -18 }, { 18, 0 }, { -18, 0 }, { 0, 18 } } do
		ray = camera:ViewportPointToRay(point.X + off[1], point.Y + off[2])
		thing = self.Big:Under(ray.Origin, ray.Direction)
		if thing and self:_reaches(thing) then
			return thing
		end
	end
	return nil
end

function Touch:_down(input: any)
	if self.Big:_taken(input) then
		return
	end
	-- input.Position has the bar on top left out, the ray of the camera wants it: ViewportPointToRay is the one with it
	local inset = game:GetService("GuiService"):GetGuiInset()
	local at = Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
	local eye = self:_eye()
	local walks = not mouse(input) and eye and eye.Walks and eye.Walks(input.Position)
	local thing = not walks and self:At(at)
	if not thing then
		return
	end
	local id: any = if mouse(input) then "mouse" else input
	local size = self.Big:Size(thing.key, thing.natural)
	self.holds[id] = {
		input = input,
		thing = thing,
		x = input.Position.X,
		y = input.Position.Y,
		t = 0,
		from = size,
		size = size,
		has = false,
	}
	if eye and not mouse(input) then
		eye:Claim(input)
	end
end

-- Whoever draws the rider lets her reach for it (hero).
function Touch:_tell(hold: any, want: number?)
	local told = if want then math.floor(want * 8 + 0.5) / 8 else nil
	if told == hold.told then
		return
	end
	hold.told = told
	local thing = hold.thing
	if told then
		self.ctx.Cue:Publish("Held", thing.key, thing.at, thing.tall, told)
	else
		self.ctx.Cue:Publish("Held", false)
	end
end

function Touch:_grab(hold: any, x: number, y: number)
	hold.has = true
	self:_tell(hold, 0)
	hold.x, hold.y = x, y
	local Stage = self.ctx.Stage
	Stage.Sound:Play("light", { count = hold.size + 1, volume = 0.5 })
	Stage.Buzz("light")
	self.Big:Nod(hold.thing, "hold")
end

function Touch:_move(hold: any, input: any)
	if not hold then
		return
	end
	local x, y = input.Position.X, input.Position.Y
	hold.nowX, hold.nowY = x, y
	local dx, dy = x - hold.x, y - hold.y
	if not hold.has then
		if dx * dx + dy * dy < FIRST * FIRST then
			return
		elseif math.abs(dy) > math.abs(dx) * 1.25 and hold.thing.rim ~= false then
			self:_grab(hold, x, hold.y) -- what it went so far counts, also a flick that is one event long
		else
			self:_let(hold)
			return
		end
	end
	if hold.thing.friend then
		if hold.y - y > SLIDE * 0.7 then
			hold.y = y
			self.Big:Lend(hold.thing.friend, 1)
		end
		self:_tell(hold, math.clamp((hold.y - y) / (SLIDE * 0.7), 0, 1))
		return
	end
	local steps = (hold.y - y) / SLIDE
	self:_tell(hold, math.min(math.abs(hold.from + steps - hold.size), 1))
	-- a step is taken at two thirds of the way and given back only at one third: no flicker on the border
	local want = hold.from + math.round(steps)
	if math.abs(hold.from + steps - hold.size) > 0.62 then
		want = math.clamp(want, 0, 3)
		if want ~= hold.size then
			if self.Big:Wish(hold.thing.key, want, hold.thing.natural) then
				hold.size = want
			else
				-- no: the finger starts again from here, so one hears it once and not in every frame
				hold.from, hold.y = hold.size, y
			end
		end
	end
end

-- It is a look after all.
function Touch:_let(hold: any)
	local eye = self:_eye()
	if eye and not mouse(hold.input) then
		eye:Unclaim(hold.input)
	end
	for id, other in self.holds do
		if other == hold then
			self.holds[id] = nil
		end
	end
end

function Touch:_up(id: any)
	local hold = self.holds[id]
	if hold then
		self.holds[id] = nil
		self:_tell(hold)
		if hold.t < 0.35 and not (hold.has and hold.size ~= hold.from) then
			if not (hold.thing.tap and hold.thing.tap() == true) then
				self.Big:Nod(hold.thing, "tap") -- touched, and it answers: here one can do something
			end
		end
	end
end

-- Keys and pad: the thing with the rim one size up or down.
function Touch:Nudge(by: number)
	if self.Big:_taken(nil, by) then
		return
	end
	local thing = self.thing
	if thing and thing.friend then
		if by > 0 then
			self.Big:Lend(thing.friend, 1)
		end
	elseif thing and self:_reaches(thing) then
		local size = self.Big:Size(thing.key, thing.natural) + by
		if size >= 0 and size <= 3 then
			self.Big:Wish(thing.key, size, thing.natural)
		else
			self.Big:Nod(thing, "no")
		end
	end
end

function Touch:Step(dt: number)
	local held = nil
	for _, hold in self.holds do
		hold.t += dt
		held = hold
		if not self:_reaches(hold.thing) then
			self:_tell(hold) -- a fight begins, or she is too far away by now
			self:_let(hold)
			held = nil
		elseif not hold.has and hold.t > (if hold.thing.rim == false then PLAIN else REST) then
			local x, y = hold.nowX or hold.x, hold.nowY or hold.y
			if hold.thing.rim == false and (x - hold.x) ^ 2 + (y - hold.y) ^ 2 > STILL * STILL then
				self:_let(hold) -- it looks around, slowly
				held = nil
			else
				self:_grab(hold, x, y)
			end
		end
	end
	if held then
		self.thing = held.thing
		self.rim:Show(self.Big:Root(held.thing), true)
		return
	end
	self.wait -= dt
	if self.wait > 0 then
		return
	end
	self.wait = LOOK
	local kind = UserInputService:GetLastInputType()
	local thing = nil
	if kind == Enum.UserInputType.MouseMovement or kind == Enum.UserInputType.MouseButton1 then
		local at = UserInputService:GetMouseLocation()
		thing = self:At(at)
	end
	self.thing = thing or self:Nearest()
	local asks = self.thing and self.thing.rim ~= false
	self.rim:Show(if asks then self.Big:Root(self.thing) else nil, false)
end

-- The one in front of her: near counts, and that it is in the middle of the picture.
function Touch:Nearest(): any
	local Mount, camera = self.ctx:Get("Mount"), Workspace.CurrentCamera
	if not Mount or not camera or Mount:Busy() then
		return nil
	end
	local at, size = Mount:Place().Position, Mount:Size()
	local tall = Rules.SIZES[size + 1].studs
	local look = camera.CFrame.LookVector
	local best, most = nil, -1
	for _, thing in self.Big:Near(at.X, at.Z, math.min(REACH, 14 + tall * 1.2)) do
		local way = thing.at - at
		local flat = Vector3.new(way.X, 0, way.Z)
		local far = flat.Magnitude
		local ahead = if far > 0.1 then flat.Unit:Dot(Vector3.new(look.X, 0, look.Z).Unit) else 1
		if thing.rim ~= false and ahead > 0.2 and self:_reaches(thing) then
			local worth = ahead * 1.4 - far / (20 + tall * 1.5) + (if thing == self.thing then 0.15 else 0)
			if best == nil or worth > most then
				best, most = thing, worth
			end
		end
	end
	return best
end

return Touch

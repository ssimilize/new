--[[
	Pour: the sentence of the game, by minute six (design/wild/NUMBERS.md 21.11): whoever is large is whoever I want to be large.
	Her first new friend has just come along, and three lights with it. They fly into Big Mama, she is a house. The friend sits before
	her, tiny, looks up and asks for it with paws and voice; a finger of light shows on it. One tap: all the light goes over into it, she
	jumps across (mount), and Mama lands on its head as a kitten. The picture waits two seconds. Whoever does something else instead is not kept from it, and after a while it does it alone.

		local pour = Pour.new(ctx, done)          done(): over, whatever became of it
		pour:Step(dt, free, at) -> over           free = nobody has her hands; at = where she stands
		pour:Destroy()
	The hands are taken for HOLDS seconds.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Big = require(ReplicatedStorage.Content.Big)

local V = Vector3.new
local CALM = 1.2 -- seconds after the hands are free again
local GROWS = 1.7 -- so long Mama is a house before the finger shows
local ASKS = 2.9 -- seconds from one plea to the next
local ALONE = 9 -- seconds the finger waits, then it happens by itself
local GIVEN = 40 -- seconds after which she is busy with something else: then not at all
local HOLDS, LANDS = 4.1, 1.4 -- the picture; within it Mama is up there, the eye comes close, and two seconds are left
local COMES = 0.7 -- so long the eye takes from all of it to the two faces
local HOUSE = 2
local NEAR = 70 -- points around the friend that a finger may miss it by

local Pour = {}
Pour.__index = Pour

function Pour.new(ctx: any, done: () -> ()): any
	local self = setmetatable({ ctx = ctx, done = done, phase = "calm", time = 0, all = 0 }, Pour) :: any
	local Hands = ctx:Get("Big")
	if Hands and Hands.Fingers then
		Hands:Fingers("pour", function(input, by)
			return self:_finger(input, by)
		end)
	end
	return self
end

-- Whom she rides and who has come along: their names in the save, the body of the second on this screen.
function Pour:_who(): (string?, string?, any)
	local Friends = self.ctx:Get("Friends")
	local team = Friends and Friends:Team() or {}
	return team[1], team[2], team[2] and Friends:Body(Friends:Key(team[2]))
end

-- A little over its head, on the glass.
function Pour:_seen(): Vector2?
	local _, _, pal = self:_who()
	local camera = Workspace.CurrentCamera
	if not pal or not pal.place or not camera then
		return nil
	end
	local at = camera:WorldToScreenPoint(pal.place.Position + V(0, (pal.height or 2) * 0.6, 0))
	return if at.Z > 0 then Vector2.new(at.X, at.Y) else nil
end

-- A finger near it, or the key and the trigger that make things larger.
function Pour:_finger(input: any, by: number?): boolean
	if not input then
		if self.phase == "asks" and (by or 0) > 0 then
			self:_go()
			return true
		end
		return false
	end
	local at = if self.phase == "asks" and input.Position then self:_seen() else nil
	if at and (Vector2.new(input.Position.X, input.Position.Y) - at).Magnitude < NEAR then
		self:_go()
		return true
	end
	return false
end

function Pour:_hide()
	if self.hand then
		self.hand()
		self.hand = nil
	end
end

function Pour:_to(phase: string)
	self.phase, self.time = phase, 0
	self:_hide()
	if phase == "asks" then
		local Hud = self.ctx:Get("Hud")
		self.hand = Hud and Hud:Finger("tap", function()
			return self:_seen()
		end)
	end
end

-- Up to the large one, both paws, and a squeak: so nobody wonders who wants what when it gets it.
function Pour:_asks(dt: number)
	local _, _, pal = self:_who()
	self.plea = (self.plea or 0) - dt
	if self.plea > 0 or not pal or not pal.place then
		return
	end
	self.plea = ASKS
	local at, tall = self:_large()
	pal:LookAt(at + V(0, tall * 0.8, 0))
	pal:Do("cheer", { seconds = 1.1 })
	self.ctx.Stage.Sound:Play("squeak", { at = pal.place.Position, pitch = 1.15 + 0.1 * self.time / ALONE })
end

-- The server moves the light, and tells both of them who they are now.
function Pour:_go()
	local _, new, pal = self:_who()
	if self.phase == "over" or self.phase == "goes" or not new then
		return
	end
	local from = pal and pal.place and pal.place.Position
	self:_to("goes")
	task.spawn(function()
		if not self.ctx.Net:Request("Pour") then
			self:_end()
			return
		end
		if self.phase ~= "goes" then
			return
		end
		local Mount, Friends, Hud = self.ctx:Get("Mount"), self.ctx:Get("Friends"), self.ctx:Get("Hud")
		self:_to("shows")
		self.old = Friends:Team()[2]
		if pal and pal.LookAt then
			pal:LookAt(nil)
		end
		local Stage = self.ctx.Stage
		self.still = not self.ctx.Prefs.Motion()
		if from then
			Stage.Fx:Burst("stars", from + V(0, 3, 0), { size = 3 })
		end
		-- While the server answered a fight or a lap may have begun: then it happens without a picture.
		if Mount and (Mount:Busy() or Mount:Take("pour", function()
			self:_give()
		end) == false) then
			return
		end
		if Hud then
			Hud:Quiet("pour", true)
		end
		self.camera = Stage.Camera:Take({
			name = "Pour",
			priority = 60,
			blend = 0.45,
			fov = 50,
			film = true,
			step = function()
				return self:_picture()
			end,
			subject = function()
				local at, tall, who = self:_large()
				return at + V(0, tall * 0.55, 0), tall, who
			end,
		})
	end)
end

function Pour:_large(): (Vector3, number, any)
	local Mount = self.ctx:Get("Mount")
	local body = Mount and Mount:Body()
	local at = if body and body.place then body.place.Position else self.at or Vector3.zero
	return at, body and body.height or Big.SIZES[HOUSE + 1].studs, body
end

-- From before and from below: this is how large it is now. Then up to its eyes, and to who sits on top: a kitten is a thirteenth of it,
-- in a picture of the whole body nobody would see her face. With reduced motion two pictures and a cut.
function Pour:_picture(): CFrame
	local at, _, body = self:_large()
	local tall = Big.SIZES[HOUSE + 1].studs
	local look = if body and body.place then body.place.LookVector else V(0, 0, -1)
	local yaw = math.atan2(-look.X, -look.Z)
	local k, u = math.clamp(self.time / HOLDS, 0, 1), math.clamp((self.time - LANDS) / COMES, 0, 1)
	if self.still then
		k, u = 0, if self.landed then 1 else 0
	end
	local close = u * u * (3 - 2 * u)
	local function to(whole: number, faces: number): number
		return tall * (whole + (faces - whole) * close)
	end
	local way = CFrame.Angles(0, yaw + math.rad(152 - 10 * k), 0):VectorToWorldSpace(V(0, 0, 1))
	local from = at + way * to(1.9 - 0.25 * k, 0.9 - 0.04 * k) + V(0, to(0.42 + 0.3 * k, 0.92), 0)
	return CFrame.lookAt(from, at + V(0, to(0.6 + 0.18 * k, 0.8), 0))
end

function Pour:_give()
	if self.camera then
		self.camera:Release(0.6)
		self.camera = nil
		local Mount, Hud = self.ctx:Get("Mount"), self.ctx:Get("Hud")
		if Mount then
			Mount:Give("pour")
		end
		if Hud then
			Hud:Quiet("pour", false)
		end
	end
end

function Pour:_end()
	if self.phase ~= "over" then
		self:_to("over")
		self:_give()
		self.done()
	end
end

function Pour:Step(dt: number, free: boolean, at: Vector3?): boolean
	self.time += dt
	self.all += dt
	self.at = at or self.at
	local Hands, phase = self.ctx:Get("Big"), self.phase
	if phase == "shows" then
		if self.time >= 0.35 and self.old then
			local Friends = self.ctx:Get("Friends")
			if Friends and Friends.Perch then
				Friends:Perch(self.old, HOLDS + 6)
			end
			self.old = nil
		end
		if self.time >= LANDS and not self.landed then
			self.landed = true
			if self.still and self.camera and self.ctx.Stage.Camera.Soften then
				self.ctx.Stage.Camera.Soften()
			end
			local feet, tall = self:_large()
			self.ctx.Stage.Fx:Burst("hearts", feet + V(0, tall, 0), { size = 2 })
			self.ctx.Stage.Sound:Play("ready", { at = feet })
		end
		if self.time >= HOLDS then
			self:_end()
		end
	elseif phase == "over" then
		return true
	elseif self.all > GIVEN or not Hands then
		self:_end()
	elseif not free then
		if phase ~= "goes" then
			self:_to("calm")
		end
	elseif phase == "calm" and self.time >= CALM then
		local lead, new, pal = self:_who()
		if lead and new and pal then
			local key = self.ctx:Get("Friends"):Key(lead)
			if Hands:Size(key) < HOUSE then
				if Hands:Free() < Big.cost(HOUSE) - Big.cost(Hands:Size(key)) then
					return false -- her lights are elsewhere just now
				end
				Hands:Wish(key, HOUSE)
			end
			self:_to("grows")
		end
	elseif phase == "grows" and self.time >= GROWS then
		self:_to("asks")
	elseif phase == "asks" then
		self:_asks(dt)
		if self.time >= ALONE then
			self:_go()
		end
	end
	return self.phase == "over"
end

function Pour:Destroy()
	self:_hide()
	self:_give()
	local Hands = self.ctx:Get("Big")
	if Hands and Hands.Fingers then
		Hands:Fingers("pour", function()
			return false
		end)
	end
	self.phase = "over"
end

return Pour

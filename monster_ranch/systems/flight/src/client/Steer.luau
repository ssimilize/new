--[[
	Steer: whatever the player holds, turned into one point of the window: the hand. The body goes there by itself.

		thumb    relative: where it touches down does not matter, only how far it goes. At the rim the hand waits, so
		         the way back answers at once
		mouse    no button needed: the flyer is under the pointer
		keys     W A S D or arrows: the hand walks
		stick    leaning it is the place; let go, and the flyer comes back to the middle

		local steer = Steer.new()
		steer:Down(finger) steer:Move(finger) steer:Up(finger)       from UI.Glass
		steer:Stick(x, y)                                            -1 to 1
		steer:Step(dt, view) -> x, y                                 view = size of the screen in pixels
		steer.Flip = true                                            the picture stands on its head: the hand still goes
		                                                             where the thumb goes on the screen
		steer:Reset(x, y)
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Flight.Config)

local GAIN = 0.17 -- studs a thumb pixel: 165 of them go from rim to rim
local WALK = 40 -- studs a second with keys
local MOUSE = 0.62 -- the pointer reaches the rim at this share of half a screen
local ACROSS, UP = Config.ACROSS, Config.UP

local KEYS = {
	{ Enum.KeyCode.A, -1, 0 },
	{ Enum.KeyCode.Left, -1, 0 },
	{ Enum.KeyCode.D, 1, 0 },
	{ Enum.KeyCode.Right, 1, 0 },
	{ Enum.KeyCode.W, 0, 1 },
	{ Enum.KeyCode.Up, 0, 1 },
	{ Enum.KeyCode.S, 0, -1 },
	{ Enum.KeyCode.Down, 0, -1 },
}

local clamp = math.clamp

local Steer = {}
Steer.__index = Steer

function Steer.new()
	return setmetatable({
		X = 0, -- on the screen: right and up
		Y = 0,
		Flip = false,
		Round = false,
		_finger = nil,
		_fromX = 0,
		_fromY = 0,
		_mouse = nil,
		_by = "thumb",
		_stickX = 0,
		_stickY = 0,
	}, Steer)
end

function Steer:Reset(x: number, y: number)
	self.X, self.Y = x, y
	self._fromX, self._fromY = x, y
	if self._finger then
		self:Down(self._finger)
	end
end

function Steer:Down(finger: any)
	if finger.Key then
		return
	end
	self._finger = finger
	self._by = "thumb"
	self._fromX, self._fromY = self.X - finger.Moved.X * GAIN, self.Y + finger.Moved.Y * GAIN
end

function Steer:Move(finger: any)
	if finger ~= self._finger then
		return
	end
	local x, y = self._fromX + finger.Moved.X * GAIN, self._fromY - finger.Moved.Y * GAIN
	self.X = if self.Round then x else clamp(x, -ACROSS, ACROSS)
	self.Y = clamp(y, -UP, UP)
	self._fromX += self.X - x
	self._fromY += self.Y - y
end

function Steer:Up(finger: any)
	if finger == self._finger then
		self._finger = nil
	end
end

function Steer:Stick(x: number, y: number)
	self._stickX, self._stickY = x, y
	if x * x + y * y > 0.03 then
		self._by = "stick"
	end
end

function Steer:Step(dt: number, view: Vector2): (number, number)
	if self._finger then
		return self:Hand()
	end
	-- A pointer that lies still says nothing: only from its first move on is the flyer under it.
	local kind, mouse = UserInputService:GetLastInputType(), UserInputService:GetMouseLocation()
	if mouse ~= self._mouse then
		if self._mouse and kind == Enum.UserInputType.MouseMovement then
			self._by = "mouse"
		end
		self._mouse = mouse
	end
	local wx, wy = 0, 0
	for _, key in KEYS do
		if UserInputService:IsKeyDown(key[1]) then
			wx += key[2]
			wy += key[3]
		end
	end
	if wx ~= 0 or wy ~= 0 then
		self._by = "keys"
		local far = math.sqrt(wx * wx + wy * wy)
		self.X += clamp(wx, -1, 1) / far * WALK * dt
		self.Y += clamp(wy, -1, 1) / far * WALK * dt
	elseif self._by == "stick" then
		self.X, self.Y = self._stickX * ACROSS, self._stickY * UP
	elseif self._by == "mouse" and view.X > 0 then
		self.X = (mouse.X / view.X * 2 - 1) / MOUSE * ACROSS
		self.Y = -(mouse.Y / view.Y * 2 - 1.24) / MOUSE * UP
	end
	if not self.Round then
		self.X = clamp(self.X, -ACROSS, ACROSS)
	end
	self.Y = clamp(self.Y, -UP, UP)
	return self:Hand()
end

-- The hand in the window of the way.
function Steer:Hand(): (number, number)
	if self.Flip then
		return -self.X, -self.Y
	end
	return self.X, self.Y
end

return Steer

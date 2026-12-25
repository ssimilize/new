--[[
	Skip: the way past the first minute, for those who know it: Hud's ribbon in the upper right corner. Pulled for HOLD seconds it
	ends the film. One tap by accident ends nothing, but it answers: the ribbon stays pulled half way down for RESTS seconds and
	swings there, and a second tap ends the film. Also: Back / B, in the same way.

		local skip = Skip.new(ctx, fn)      skip:Step(dt)      skip:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Live = require(ReplicatedStorage.Packages.Live)

local HOLD = 0.7
local RESTS = 3
local HALF = 0.5 -- of the way
local AFTER = 1.5 -- seconds until it is there: the first picture belongs to her

local Skip = {}
Skip.__index = Skip

function Skip.new(ctx: any, fn: () -> ()): any
	local self = setmetatable(
		{ ctx = ctx, fn = fn, time = 0, held = 0, rests = 0, down = false, pulled = Live.Value(0) },
		Skip
	) :: any
	local function key(input: any, on: boolean)
		if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Backspace then
			self:_press(on)
		end
	end
	self.links = {
		UserInputService.InputBegan:Connect(function(input, taken)
			if not taken then -- somebody corrects a word in the chat
				key(input, true)
			end
		end),
		UserInputService.InputEnded:Connect(function(input)
			key(input, false)
		end),
	}
	return self
end

function Skip:_press(on: boolean)
	if on and not self.down and self.rests > 0 then
		self.held = HOLD
	elseif not on and self.down then
		self.rests = RESTS
	end
	self.down = on
end

function Skip:_hang()
	local Hud = self.ctx:Get("Hud")
	if not Hud or not Hud.Kit then
		return
	end
	self.off = Hud:Put("skip", function()
		return Hud.Kit.Ribbon({
			Name = "Skip",
			Icon = "skip",
			Pull = self.pulled,
			Down = function()
				self:_press(true)
			end,
			Up = function()
				self:_press(false)
			end,
		})
	end)
end

function Skip:Step(dt: number)
	self.time += dt
	if self.time >= AFTER and not self.hung then
		self.hung = true
		self:_hang()
	end
	self.rests = math.max(0, self.rests - dt)
	if self.down then
		self.held = math.min(HOLD, self.held + dt)
	else
		local to = if self.rests > 0 then HOLD * (HALF + 0.08 * math.sin(self.rests * 9)) else 0
		self.held += math.clamp(to - self.held, -dt * 3, dt * 3)
	end
	local k = self.held / HOLD
	if k ~= self.shown then
		self.shown = k
		self.pulled(k)
	end
	if k >= 1 and not self.done then
		self.done = true
		self.fn()
	end
end

function Skip:Destroy()
	for _, link in self.links do
		link:Disconnect()
	end
	if self.off then
		self.off()
		self.off = nil
	end
end

return Skip

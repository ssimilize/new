--[[
	Skip: the way past the first minute, for those who know it: Hud's ribbon in the upper right corner. Pulled for HOLD seconds it
	ends the film: one tap by accident ends nothing, the ribbon slips back up. Also: hold Back / B.

		local skip = Skip.new(ctx, fn)      skip:Step(dt)      skip:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Live = require(ReplicatedStorage.Packages.Live)

local HOLD = 0.7
local AFTER = 1.5 -- seconds until it is there: the first picture belongs to her

local Skip = {}
Skip.__index = Skip

function Skip.new(ctx: any, fn: () -> ()): any
	local self = setmetatable(
		{ ctx = ctx, fn = fn, time = 0, held = 0, down = false, pulled = Live.Value(0) },
		Skip
	) :: any
	local function key(input: any, on: boolean)
		if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Backspace then
			self.down = on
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
				self.down = true
			end,
			Up = function()
				self.down = false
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
	self.held = math.clamp(self.held + (if self.down then dt else -dt * 3), 0, HOLD)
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

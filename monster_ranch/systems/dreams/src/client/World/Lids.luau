--[[
	Lids: my own eyelids. Between two floors one blinks: two dark arcs meet in the middle, and what one saw before is another place.

	  Lids.new(ctx) -> lids        lids:Shut(fn)     closes in 0.18 s, calls fn in the dark, opens again in 0.35 s
	  lids:Heavy(share)            0 awake .. 1: how far they hang into the picture (the sleeper will wake soon)
]]

local Players = game:GetService("Players")

local Lids = {}
Lids.__index = Lids

local DARK = Color3.fromRGB(42, 24, 58)
local CLOSE, DARKNESS, OPEN = 0.18, 0.12, 0.35

function Lids.new(ctx: any): any
	local gui = Instance.new("ScreenGui")
	gui.Name = "DreamLids"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 90
	gui.Enabled = false
	local halves = {}
	for index = 1, 2 do
		local half: any = Instance.new("Frame")
		half.Name = if index == 1 then "Upper" else "Lower"
		half.AnchorPoint = Vector2.new(0.5, if index == 1 then 1 else 0)
		half.BackgroundColor3 = DARK
		half.BorderSizePixel = 0
		half.Size = UDim2.fromScale(1.7, 1.3)
		half.Parent = gui
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = half
		halves[index] = half
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	ctx.Bin:Add(gui)
	local self =
		setmetatable({ _gui = gui, _halves = halves, _at = nil, _fn = nil, _heavy = 0, _hang = 0 }, Lids)
	ctx:OnStep(function(dt)
		self:_step(dt)
	end, { name = "Dreams.Lids" })
	return self
end

function Lids:Shut(fn: () -> ())
	if self._fn then
		self._fn() -- two in one blink
	end
	self._at, self._fn = self._at and math.min(self._at, CLOSE) or 0, fn
end

function Lids:Heavy(share: number)
	self._heavy = share
end

function Lids:_step(dt: number)
	local shut = 0
	if self._at then
		self._at += dt
		local t = self._at
		if t < CLOSE then
			shut = (t / CLOSE) ^ 2
		elseif t < CLOSE + DARKNESS then
			shut = 1
			if self._fn then
				local fn = self._fn
				self._fn = nil
				fn()
			end
		elseif t < CLOSE + DARKNESS + OPEN then
			shut = (1 - (t - CLOSE - DARKNESS) / OPEN) ^ 2
		else
			if self._fn then -- one long frame
				local fn = self._fn
				self._fn = nil
				fn()
			end
			self._at = nil
		end
	end
	self._hang += (self._heavy * 0.16 - self._hang) * math.min(1, dt * 3)
	local all = math.max(shut, self._hang)
	self._gui.Enabled = all > 0.002
	if self._gui.Enabled then
		self._halves[1].Position = UDim2.fromScale(0.5, all * 0.62 - 0.1)
		self._halves[2].Position = UDim2.fromScale(0.5, 1.1 - all * 0.62)
	end
end

return Lids

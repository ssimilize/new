--[[
	Thumb: the four bodies at the right thumb, the only control. Tap, keys 1 to 4, wheel (one body up or down), the cross of a
	gamepad (left kitten, down horse, right house, up hill). Large = large. Grey = too few lights; flat with a dot = what I am
	now. For somebody who has not yet beaten this body the right one breathes (Fight.learnt).
]]

local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local RS = game:GetService("ReplicatedStorage")
local Rules = require(RS.Systems.RingLab.Rules)

local WIDE = { 50, 56, 64, 76 }
-- How large the picture is in its button and where its lower edge lies, in shares of the button.
local FILL, FOOT = { 0.8, 1.15, 1.55, 2.1 }, { 0.98, 1.1, 1.3, 1.62 }
local GAP, EDGE = 7, 10
local CREAM, INK = Color3.fromRGB(255, 246, 226), Color3.fromRGB(52, 34, 74)
local SUN, GREY = Color3.fromRGB(255, 205, 64), Color3.fromRGB(120, 122, 138)
local PADS = {
	Enum.KeyCode.DPadLeft,
	Enum.KeyCode.DPadDown,
	Enum.KeyCode.DPadRight,
	Enum.KeyCode.DPadUp,
}
local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }

local Thumb = {}
Thumb.__index = Thumb

function Thumb.new(ctx, fight, line: string)
	local self = setmetatable({ ctx = ctx, fight = fight, buttons = {}, t = 0, links = {} }, Thumb) :: any
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "RingThumb", true, false, 60
	gui.Parent = (Players.LocalPlayer :: any):WaitForChild("PlayerGui")
	self.gui = gui
	-- By hand and not with a UIScale: that one moves what hangs on the right and lower edge.
	local scale = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 320, 1, 2)
	self.scale = scale
	local y = -EDGE * scale
	for size = 1, 4 do
		local wide = WIDE[size] * scale
		local button = Instance.new("TextButton")
		button.Name, button.Text, button.AutoButtonColor = Rules.NAMES[size], "", false
		button.AnchorPoint = Vector2.new(0.5, 0.5)
		button.Size = UDim2.fromOffset(wide, wide)
		button.Position = UDim2.new(1, -(EDGE + WIDE[4] / 2) * scale, 1, y - wide / 2)
		button.BackgroundColor3 = CREAM
		button.ClipsDescendants = true
		button.Parent = gui
		y -= wide + GAP * scale
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.36, 0)
		round.Parent = button
		local rim = Instance.new("UIStroke")
		rim.Thickness, rim.Color = 3, INK
		rim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rim.Parent = button
		local picture = ctx.Critters.Portrait(line, size, {})
		-- The kitten is small in its button, the hill fills it and is cut off by it.
		picture.AnchorPoint, picture.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, FOOT[size])
		picture.Size = UDim2.fromScale(FILL[size], FILL[size])
		picture.Parent = button
		table.insert(
			self.links,
			button.Activated:Connect(function()
				fight:Tap(size)
			end)
		)
		self.buttons[size] = { root = button, rim = rim, picture = picture, pop = 0 }
	end
	ContextActionService:BindActionAtPriority("RingSize", function(_, state, input)
		if state == Enum.UserInputState.Begin then
			local size = table.find(KEYS, input.KeyCode) or table.find(PADS, input.KeyCode)
			if size then
				fight:Tap(size)
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, KEYS[1], KEYS[2], KEYS[3], KEYS[4], PADS[1], PADS[2], PADS[3], PADS[4])
	table.insert(
		self.links,
		UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				self:_wheel(if input.Position.Z > 0 then 1 else -1)
			end
		end)
	)
	self:Refresh()
	return self
end

-- The next body in that direction that I may have.
function Thumb:_wheel(way: number)
	local size = self.fight.a + way
	while size >= 1 and size <= 4 do
		if self.fight:May(size) then
			self.fight:Tap(size)
			return
		end
		size += way
	end
end

function Thumb:Refresh()
	local fight = self.fight
	for size, one in self.buttons do
		local still = fight.phase == "still" or fight.phase == "meet"
		local enough = still or fight.rules.me.lights >= Rules.HOLDS[size]
		local now = fight.a == size
		one.enough, one.now = enough, now
		one.may = still or fight:May(size)
		one.root.BackgroundColor3 = if not enough then GREY elseif now then SUN else CREAM
		one.picture.ImageColor3 = if enough then Color3.new(1, 1, 1) else Color3.fromRGB(30, 30, 40)
		one.picture.ImageTransparency = if enough then 0 else 0.45
		one.rim.Color = if now then Color3.fromRGB(200, 110, 20) else INK
		one.rim.Thickness = if now then 4 else 3
		if now and self.was ~= size then
			self.was = size
			one.pop = 1
		end
	end
end

function Thumb:Step(dt: number)
	self.t += dt
	local fight = self.fight
	for size, one in self.buttons do
		one.pop = math.max(0, one.pop - dt * 4)
		local grow = 1 + 0.22 * math.sin(one.pop * math.pi) - (if one.may or one.now then 0 else 0.08)
		local help = fight.phase == "round"
			and fight.changed
			and one.may
			and not fight.answer
			and not fight.learnt[fight.wild]
		if help and fight:Wins(size) then
			grow += 0.09 + 0.09 * math.sin(self.t * 2 * math.pi / 0.6)
			one.rim.Color = Color3.fromRGB(255, 150, 20)
		end
		grow *= self.scale
		one.root.Size = UDim2.fromOffset(WIDE[size] * grow, WIDE[size] * grow)
	end
end

function Thumb:Destroy()
	ContextActionService:UnbindAction("RingSize")
	for _, link in self.links do
		link:Disconnect()
	end
	self.gui:Destroy()
end

return Thumb

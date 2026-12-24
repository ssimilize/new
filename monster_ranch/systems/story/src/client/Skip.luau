--[[
	Skip: a small button in the upper right corner while the first minute runs, for those who know it. Held for HOLD seconds it
	ends the film: one tap by accident ends nothing. The ring around it closes meanwhile. Also: hold Back / B.

		local skip = Skip.new(ctx, fn)      skip:Step(dt)      skip:Destroy()
]]

local UserInputService = game:GetService("UserInputService")

local HOLD = 0.7
local AFTER = 1.5 -- seconds until it is there: the first picture belongs to her
local SIZE = 44

local Skip = {}
Skip.__index = Skip

function Skip.new(ctx: any, fn: () -> ()): any
	local self = setmetatable({ fn = fn, time = 0, held = 0, down = false, links = {} }, Skip) :: any
	local gui = Instance.new("ScreenGui")
	gui.Name = "StorySkip"
	gui.DisplayOrder = 30
	gui.ResetOnSpawn = false
	gui.Parent = ctx.Player:WaitForChild("PlayerGui")
	local button = Instance.new("TextButton")
	button.Name = "Skip"
	button.Text = ""
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -14, 0, 12)
	button.Size = UDim2.fromOffset(SIZE, SIZE)
	button.BackgroundColor3 = Color3.fromRGB(34, 28, 60)
	button.BackgroundTransparency = 1
	local corner, stroke = Instance.new("UICorner"), Instance.new("UIStroke")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = button
	stroke.Color = Color3.fromRGB(255, 211, 80)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 0
	stroke.Parent = button
	button.Parent = gui
	local art = Instance.new("CanvasGroup")
	art.Name = "Art"
	art.BackgroundTransparency = 1
	art.GroupTransparency = 1
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.5)
	art.Size = UDim2.fromScale(0.62, 0.62)
	art.Parent = button
	self.stop = ctx.UI.Mount(art, function()
		return ctx.UI.Icon("skip", { Size = UDim2.fromScale(1, 1) })
	end)
	self.gui, self.button, self.art, self.stroke = gui, button, art, stroke
	local function link(signal: any, does: (...any) -> ())
		table.insert(self.links, signal:Connect(does))
	end
	link(button.MouseButton1Down, function()
		self.down = true
	end)
	link(button.MouseButton1Up, function()
		self.down = false
	end)
	link(button.MouseLeave, function()
		self.down = false
	end)
	local function key(input: any, on: boolean)
		if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Backspace then
			self.down = on
		end
	end
	link(UserInputService.InputBegan, function(input)
		key(input, true)
	end)
	link(UserInputService.InputEnded, function(input)
		key(input, false)
	end)
	return self
end

function Skip:Step(dt: number)
	self.time += dt
	self.held = math.clamp(self.held + (if self.down then dt else -dt * 3), 0, HOLD)
	local seen = math.clamp((self.time - AFTER) * 2, 0, 1)
	local k = self.held / HOLD
	self.button.BackgroundTransparency = 1 - seen * (0.3 + 0.4 * k)
	self.art.GroupTransparency = 1 - seen * (0.6 + 0.4 * k)
	self.stroke.Thickness = 7 * k
	if k >= 1 and not self.done then
		self.done = true
		self.fn()
	end
end

function Skip:Destroy()
	for _, link in self.links do
		link:Disconnect()
	end
	self.stop()
	self.gui:Destroy()
end

return Skip

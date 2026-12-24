--[[
	Thumb: a white hand that shows what a finger could do now, for somebody who does nothing. No word, and it is gone in the
	frame a finger, key or stick moves.

		local thumb = Thumb.new(ctx)
		thumb:Show("tap" | "hold", where)      where() -> Vector2?  the middle in pixels of the safe area; nil: nothing there now
		thumb:Hide()      thumb:Step(dt)      thumb:Shown()
		Thumb.control(find) -> where           the middle of a control: find() -> gui?
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Ease = require(ReplicatedStorage.Packages.Ease)

local SIZE = 0.17 -- of the height of the screen
local TIP = Vector2.new(0.3, 0.04) -- where the finger ends in the picture

local Thumb = {}
Thumb.__index = Thumb

function Thumb.new(ctx: any): any
	local gui = ctx.Bin:Add(Instance.new("ScreenGui"))
	gui.Name = "StoryThumb"
	gui.DisplayOrder = 28
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.Parent = ctx.Player:WaitForChild("PlayerGui")
	local ring = Instance.new("Frame")
	ring.Name = "Ring"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.BackgroundTransparency = 1
	local corner, stroke = Instance.new("UICorner"), Instance.new("UIStroke")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = ring
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Parent = ring
	ring.Parent = gui
	local hand = Instance.new("CanvasGroup")
	hand.Name = "Hand"
	hand.AnchorPoint = TIP
	hand.BackgroundTransparency = 1
	hand.ZIndex = 2
	hand.Parent = gui
	ctx.Bin:Add(ctx.UI.Mount(hand, function()
		return ctx.UI.Icon("hand", { Size = UDim2.fromScale(1, 1) })
	end))
	return setmetatable({ gui = gui, ring = ring, stroke = stroke, hand = hand, time = 0, seen = 0 }, Thumb)
end

function Thumb.control(find: () -> any): () -> Vector2?
	return function()
		local gui = find()
		return if gui and gui.Parent then gui.AbsolutePosition + gui.AbsoluteSize / 2 else nil
	end
end

function Thumb:Show(kind: string, where: () -> Vector2?)
	if self.kind ~= kind then
		self.kind, self.time, self.seen = kind, 0, 0
	end
	self.where = where
end

function Thumb:Hide()
	if self.kind then
		self.kind, self.where = nil, nil
		self.gui.Enabled = false
	end
end

function Thumb:Shown(): boolean
	return self.gui.Enabled
end

function Thumb:Step(dt: number)
	local at = self.where and self.where()
	if not at then
		self.gui.Enabled = false
		return
	end
	at -= self.gui.AbsolutePosition
	self.time += dt
	self.seen = math.min(1, self.seen + dt * 3)
	local size = Workspace.CurrentCamera.ViewportSize.Y * SIZE
	local up, press = 0, 0 -- how far the finger is over the glass; how wide the ring under it is open
	if self.kind == "tap" then
		local u = self.time % 1.1 / 1.1
		up = if u < 0.35
			then 1 - Ease.inQuad(u / 0.35)
			elseif u < 0.5 then 0
			else Ease.outCubic((u - 0.5) / 0.5)
		press = if u >= 0.35 then (u - 0.35) / 0.5 else 0
	else
		local u = self.time % 3.2
		up = if u < 0.4 then 1 - Ease.inQuad(u / 0.4) elseif u < 2.6 then 0 else Ease.outCubic((u - 2.6) / 0.6)
		press = if u >= 0.4 and u < 2.6 then (u - 0.4) % 0.55 / 0.55 else 0
	end
	self.hand.Size = UDim2.fromOffset(size, size)
	self.hand.Position = UDim2.fromOffset(at.X + up * size * 0.22, at.Y + up * size * 0.3)
	self.hand.GroupTransparency = 1 - 0.95 * self.seen
	local wide = size * (0.35 + 1.1 * Ease.outCubic(math.clamp(press, 0, 1)))
	self.ring.Position = UDim2.fromOffset(at.X, at.Y)
	self.ring.Size = UDim2.fromOffset(wide, wide)
	self.stroke.Thickness = math.max(1, size * 0.07 * (1 - press))
	self.stroke.Transparency = if press > 0 and press < 1 then press * self.seen else 1
	self.gui.Enabled = true
end

return Thumb

--[[
	Ghost: a white hand that shows what a finger could do now. No word, and never in the way. (As in systems/opening, plus "lift".)

		local ghost = Ghost.new(ctx)
		ghost:Show("tap", where)     tap: comes down again and again    hold: comes down and stays    drag: glides along `where`
		                             lift: goes up and stays there
		    where() -> Vector2?      in pixels of the whole glass; nil: nothing to point at now
		ghost:Hide()   ghost:Step(dt)
		ghost:Destroy()              gives the hand back: the next Ghost.new takes it (a view comes and goes, its hand must not stay)
		Ghost.control(gui) -> fn     the middle of a button          Ghost.world(fn) -> fn     a place of the world
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Ease = require(ReplicatedStorage.Packages.Ease)

local SIZE = 0.17 -- of the height of the screen
local TIP = Vector2.new(0.3, 0.04) -- where the finger ends in the picture

local AT = Vector2.new(0.76, 0.36) -- where it touches a button: over the picture, so that the word stays readable

local Ghost = {}
Ghost.__index = Ghost

local free: { [any]: { any } } = setmetatable({}, { __mode = "k" }) :: any -- [ctx] = hands that nobody uses now

function Ghost.new(ctx: any)
	local old = free[ctx] and table.remove(free[ctx])
	if old then
		return old
	end
	local UI = ctx.UI
	local self = setmetatable({ ctx = ctx, time = 0, seen = 0, kind = nil, where = nil }, Ghost) :: any
	local gui = ctx.Bin:Add(Instance.new("ScreenGui"))
	gui.Name = "TaskGhost"
	gui.DisplayOrder = 28
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.Parent = ctx.Player:WaitForChild("PlayerGui")
	self.gui = gui
	local function ring(name: string): any
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundTransparency = 1
		local corner, stroke = Instance.new("UICorner"), Instance.new("UIStroke")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = frame
		stroke.Color = Color3.new(1, 1, 1)
		stroke.Parent = frame
		frame.Parent = gui
		return { frame = frame, stroke = stroke }
	end
	self.ring = ring("Ring")
	local hand = Instance.new("CanvasGroup")
	hand.Name = "Hand"
	hand.AnchorPoint = TIP
	hand.BackgroundTransparency = 1
	hand.ZIndex = 2
	hand.Parent = gui
	self.hand = hand
	ctx.Bin:Add(UI.Mount(hand, function()
		return UI.Icon("hand", { Size = UDim2.fromScale(1, 1) })
	end))
	return self
end

function Ghost.control(gui: any): () -> Vector2?
	return function()
		if not gui or not gui.Parent then
			return nil
		end
		return gui.AbsolutePosition + gui.AbsoluteSize * AT
	end
end

function Ghost.world(where: () -> Vector3?): () -> any
	return function()
		local at = where()
		if not at then
			return nil
		end
		local point, on = Workspace.CurrentCamera:WorldToViewportPoint(at)
		return if on then Vector2.new(point.X, point.Y) else nil, true
	end
end

function Ghost:Show(kind: string, where: () -> any)
	if self.kind ~= kind then
		self.kind, self.time = kind, 0
	end
	self.where = where
end

function Ghost:Hide()
	self.kind, self.where, self.seen = nil, nil, 0
	self.gui.Enabled = false
end

-- Once only: whoever has given it back does not touch it any more.
function Ghost:Destroy()
	self:Hide()
	local list = free[self.ctx] or {}
	free[self.ctx] = list
	table.insert(list, self)
end

function Ghost:Shown(): boolean
	return self.gui.Enabled
end

function Ghost:Step(dt: number)
	local where = self.where
	local at, glass
	if where then
		at, glass = where()
	end
	if not at then
		self.gui.Enabled = false
		return
	end
	-- A control counts from the corner of the safe area, the camera and this gui from the corner of the glass.
	local corner = if glass then Vector2.zero else self.gui.AbsolutePosition
	at -= corner
	self.time += dt
	self.seen = math.min(1, self.seen + dt * 3)
	local tall = Workspace.CurrentCamera.ViewportSize.Y
	local size = tall * SIZE
	local t, kind = self.time, self.kind
	local up, press = 0, 0 -- how far the finger is over the glass; how wide the ring under it is open
	if kind == "tap" then
		local u = t % 1.1 / 1.1
		up = if u < 0.35
			then 1 - Ease.inQuad(u / 0.35)
			elseif u < 0.5 then 0
			else Ease.outCubic((u - 0.5) / 0.5)
		press = if u >= 0.35 then (u - 0.35) / 0.5 else 0
	elseif kind == "hold" then
		local u = t % 3.2
		up = if u < 0.4 then 1 - Ease.inQuad(u / 0.4) elseif u < 2.6 then 0 else Ease.outCubic((u - 2.6) / 0.6)
		press = if u >= 0.4 and u < 2.6 then (u - 0.4) % 0.55 / 0.55 else 0
	elseif kind == "lift" then
		up = 1.6 * Ease.outCubic(math.min(1, t / 0.18)) + 0.25 * math.sin(t * 22)
	end
	self.hand.Size = UDim2.fromOffset(size, size)
	self.hand.Position = UDim2.fromOffset(at.X + up * size * 0.22, at.Y + up * size * 0.3)
	self.hand.GroupTransparency = 1 - 0.95 * self.seen
	local ring = self.ring
	local wide = size * (0.35 + 1.1 * Ease.outCubic(math.clamp(press, 0, 1)))
	ring.frame.Position = UDim2.fromOffset(at.X, at.Y)
	ring.frame.Size = UDim2.fromOffset(wide, wide)
	ring.stroke.Thickness = math.max(1, size * 0.07 * (1 - press))
	ring.stroke.Transparency = if kind == "drag"
		then 0.45
		elseif press > 0 and press < 1 then press * self.seen
		else 1
	self.gui.Enabled = true
end

return Ghost

--[[
	Pull: the one gesture of the night. A finger on something that glows, and pull: the light sticks to the finger like honey. Let go on another
	thing and it flies there, one size for each third of a second one stays on it; on the grass or on oneself it goes into the hand.
	From oneself to a thing: out of the hand. The mouse does the same; F and R, or the triggers, do it with the thing in the middle of the picture.

		local pull = Pull.new(ctx, ask)        ask = { Show = fn() -> show | nil, Draw = fn(from, to, size), Shrink = fn(id) }
		pull:Step(dt)      pull:Mine(input) -> boolean: this finger is at work here       pull:Busy() -> boolean
		pull:Takes(input) -> boolean     the same for a finger that has just come down: whoever hears of it first
		pull:Try(from, to) -> size | nil       the most it can become (specs, keys)        pull:Destroy()
]]

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Table = require(ReplicatedStorage.Content.Big)
local Light = require(ReplicatedStorage.Systems.Night.Light)

local Pull = {}
Pull.__index = Pull

local NEAR = 46 -- points around a ring that still count as the ring
local FAR = 16 -- points until it is a pull
local MORE = 0.34 -- seconds on a thing for one size more
local BEADS = 7
local OVER = { [Enum.UserInputState.End] = true, [Enum.UserInputState.Cancel] = true }
local sqrt, max, min = math.sqrt, math.max, math.min

function Pull.new(ctx: any, ask: any): any
	local self: any = setmetatable({ ctx = ctx, ask = ask, hold = nil, beads = {}, bins = {} }, Pull)
	local function mouse(input: any): boolean
		return input.UserInputType == Enum.UserInputType.MouseButton1
	end
	table.insert(
		self.bins,
		UserInputService.InputBegan:Connect(function(input, taken)
			if taken then
				return
			elseif input.UserInputType == Enum.UserInputType.Touch or mouse(input) then
				self:_down(input)
			elseif input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonR2 then
				self:Key(1)
			elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonL2 then
				self:Key(-1)
			end
		end)
	)
	table.insert(
		self.bins,
		UserInputService.InputChanged:Connect(function(input)
			local hold = self.hold
			if
				hold
				and (
					hold.input == input
					or hold.mouse and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			then
				hold.x, hold.y = input.Position.X, input.Position.Y
			end
		end)
	)
	table.insert(
		self.bins,
		UserInputService.InputEnded:Connect(function(input)
			local hold = self.hold
			if hold and (hold.input == input or hold.mouse and mouse(input)) then
				self:_up()
			end
		end)
	)
	-- The phone rings, or she looks at another window: the end of the finger never comes. The light stays where it was.
	table.insert(
		self.bins,
		UserInputService.WindowFocusReleased:Connect(function()
			self:_drop()
		end)
	)
	return self
end

function Pull:_drop()
	self.hold = nil
	self:_beads(0)
end

function Pull:Mine(input: any): boolean
	return self.hold ~= nil and (input == nil or self.hold.input == input)
end

-- Somebody else heard of this finger first and asks: if there is light under it, it is mine from now on.
function Pull:Takes(input: any): boolean
	if not self.hold then
		self:_down(input)
	end
	return self:Mine(input)
end

function Pull:Busy(): boolean
	return self.hold ~= nil and self.hold.pulls == true
end

-- ─── What lies under the finger ──────────────────────────────────────────────────────

local function seen(at: Vector3): (number?, number?, number?)
	local camera = Workspace.CurrentCamera
	local point, on = camera:WorldToViewportPoint(at)
	if not on and point.Z <= 0 then
		return nil
	end
	return point.X, point.Y, point.Z
end

-- `full`: only what has light in it. -> id | "me" | nil
function Pull:_at(x: number, y: number, full: boolean): any
	local show = self.ask.Show()
	if not show then
		return nil
	end
	local inset = GuiService:GetGuiInset()
	x, y = x + inset.X, y + inset.Y
	local camera = Workspace.CurrentCamera
	local tall = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2))
	local best, least = nil, math.huge
	local function look(id: any, at: Vector3, r: number, high: number)
		local px, py, z = seen(at + Vector3.new(0, high * 0.4, 0))
		if px and py and z then
			local d = sqrt((px - x) ^ 2 + (py - y) ^ 2) - max(r, high * 0.4) * tall / max(z, 1)
			if d < NEAR and d < least then
				best, least = id, d
			end
		end
	end
	for id, thing in show.things do
		if full and thing.lights > 0 or not full and thing.cap > -1 then
			look(id, show:Where(id))
		end
	end
	local Mount = self.ctx:Get("Mount")
	local hand = show.hands[self.ctx.Player.UserId] or 0
	if Mount and (not full or hand > 0) then
		local size = Mount:Size()
		local studs = Table.SIZES[size + 1].studs
		look("me", Mount:Place().Position, studs * 0.4, studs * 0.7)
	end
	return best
end

-- How large `to` can get with what is there. The server counts again.
function Pull:Try(from: any, to: any): number?
	local show = self.ask.Show()
	local thing = show and show.things[to]
	if not thing then
		return nil
	end
	local me = self.ctx.Player.UserId
	local giver = show.things[from]
	local have = (show.hands[me] or 0) + (if giver and giver.by == me then giver.lights else 0)
	local own = if thing.by == me or not thing.by then thing.lights + thing.coming else 0
	local best = nil
	for size = 0, thing.cap do
		local need = Light.price(thing.natural, size) - own
		if need > 0 and need <= have then
			best = size
		end
	end
	return best
end

-- The first size it gets: one more than it has, and never one that costs nothing.
function Pull:_first(to: any): number
	local thing = self.ask.Show().things[to]
	if thing.lights + thing.coming == 0 then
		return if thing.natural == 0 then 0 else 1
	end
	return min(thing.size + 1, 3)
end

-- ─── The finger ──────────────────────────────────────────────────────────────────────

function Pull:_down(input: any)
	local mouse = input.UserInputType == Enum.UserInputType.MouseButton1
	local old = self.hold
	if old and (old.mouse and mouse or OVER[old.input.UserInputState]) then
		self:_drop() -- the finger before this one has long been gone, only nobody said so
	end
	if self.hold or not self.ask.Show() then
		return
	end
	local x, y = input.Position.X, input.Position.Y
	local Mount = self.ctx:Get("Mount")
	local eye = Mount and Mount:Eye()
	if not mouse and eye and eye.Walks and eye.Walks(input.Position) then
		return
	end
	local id = self:_at(x, y, true)
	if not id then
		return
	end
	self.hold = {
		input = input,
		mouse = mouse,
		from = id,
		x = x,
		y = y,
		x0 = x,
		y0 = y,
		pulls = false,
		over = nil,
		t = 0,
		size = 0,
	}
	if eye and not mouse then
		eye:Claim(input)
	end
end

function Pull:_up()
	local hold = self.hold
	self.hold = nil
	self:_beads(0)
	if not hold.pulls then
		return
	end
	local over = hold.over
	if over == nil or over == "me" then
		if hold.from ~= "me" then
			self.ask.Draw(hold.from, "me", 0)
		end
	elseif over ~= hold.from then
		if hold.most then
			self.ask.Draw(hold.from, over, min(hold.size, hold.most))
		else
			self.ctx.Stage.Sound:Play("size.no", { body = 0 })
		end
	end
end

function Pull:_beads(count: number)
	for i = #self.beads, count + 1, -1 do
		self.beads[i]:Stop()
		self.beads[i] = nil
	end
	while #self.beads < count do
		local bead = self.ctx:Get("Big"):Glow(0.5)
		if not bead then
			break
		end
		table.insert(self.beads, bead)
	end
end

function Pull:Step(dt: number)
	local hold, show = self.hold, self.ask.Show()
	if not hold then
		return
	elseif not show then
		self.hold = nil
		self:_beads(0)
		return
	end
	if not hold.pulls then
		if (hold.x - hold.x0) ^ 2 + (hold.y - hold.y0) ^ 2 < FAR * FAR then
			return
		end
		hold.pulls = true
		self.ctx.Stage.Sound:Play("light", { count = 1 })
		self.ctx.Stage.Buzz("light")
	end
	local over = self:_at(hold.x, hold.y, false)
	if over == hold.from then
		over = nil
	end
	if over ~= hold.over then
		hold.over, hold.t, hold.most = over, 0, nil
		if over and over ~= "me" then
			hold.most = self:Try(hold.from, over)
			hold.size = self:_first(over)
			if hold.most then
				self.ctx.Stage.Sound:Play("light", { count = 2 })
				self.ctx.Stage.Buzz("light")
			end
		end
	elseif over and over ~= "me" and hold.most then
		-- Stay, and it is one more: pop, pop.
		hold.t += dt
		if hold.t > MORE and hold.size < hold.most then
			hold.t = 0
			hold.size += 1
			self.ctx.Stage.Sound:Play("light", { count = hold.size + 2 })
			self.ctx.Stage.Buzz("medium")
		end
	end

	-- The bow of honey: beads from the thing to the finger, thicker the larger it will be.
	local camera = Workspace.CurrentCamera
	local start = if hold.from == "me"
		then self.ctx:Get("Mount"):Place().Position + Vector3.new(0, 3, 0)
		else show:Where(hold.from) + Vector3.new(0, 2, 0)
	local stop: Vector3
	if over and over ~= "me" then
		local at, _, tall = show:Where(over)
		stop = at + Vector3.new(0, tall * 0.6, 0)
	else
		local inset = GuiService:GetGuiInset()
		local ray = camera:ViewportPointToRay(hold.x + inset.X, hold.y + inset.Y)
		local down = if ray.Direction.Y < -0.03 then (start.Y - ray.Origin.Y) / ray.Direction.Y else 60
		stop = ray.Origin + ray.Direction * math.clamp(down, 5, 220)
	end
	self:_beads(BEADS)
	local far = (camera.CFrame.Position - start).Magnitude
	local thick = max(0.5, far / 70) * (if hold.most and over then 1 + hold.size * 0.3 else 0.8)
	for i, bead in self.beads do
		local share = i / BEADS
		local at = start:Lerp(stop, share)
			+ Vector3.new(0, math.sin(share * math.pi) * (stop - start).Magnitude * 0.16, 0)
		bead:Put(at, thick * (0.55 + 0.45 * share))
	end
end

-- ─── Keys and pad ────────────────────────────────────────────────────────────────────

function Pull:Key(by: number)
	local show = self.ask.Show()
	if not show then
		return
	end
	local view = Workspace.CurrentCamera.ViewportSize
	local inset = GuiService:GetGuiInset()
	local at = if self.pointer and UserInputService.MouseEnabled
		then UserInputService:GetMouseLocation() - inset
		else view * 0.5 - inset
	local id = self:_at(at.X, at.Y, by < 0)
	if not id or id == "me" then
		return
	elseif by < 0 then
		self.ask.Draw(id, "me", 0)
	else
		local most = self:Try("me", id)
		if most then
			self.ask.Draw("me", id, min(self:_first(id), most))
		else
			self.ctx.Stage.Sound:Play("size.no", { body = 0 })
		end
	end
end

function Pull:Destroy()
	self:_beads(0)
	for _, one in self.bins do
		one:Disconnect()
	end
end

return Pull

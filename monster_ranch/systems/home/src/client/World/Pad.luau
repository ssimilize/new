--[[
	Pad: a gamepad while she builds (design/wild/HANDS.md 4). The right stick pushes the thing in front of her over the grid, the left one moves the
	picture across the lawn. A sets it down, or picks up what lies in the middle; X turns, Y makes a second one, B puts it back into the bag, or, with
	nothing in her hand, ends building; LB and RB go to the thing beside it. The cross goes to the cards on the tray and walks over them, A takes
	one, B goes back to the lawn. On her ranch the cross held to the right begins it (a short press is the map as everywhere), on keys it is B.

		Pad.begin(free, build, map) -> stop    those two, for as long as the button with the house is there; map() = the short press
		local pad = Pad.new(build)      Build does it on opening      pad:Step(dt)      pad:Press("X")      pad.push, pad.pan = Vector2      pad:Destroy()
]]

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local replicated = game:GetService("ReplicatedStorage")
local Rules = require(replicated.Systems.Home.Rules)

local Pad = {}
Pad.__index = Pad

local FIRST = 2600 -- before powers, friends and the prompts, behind the pull of a Hill
local PUSH, PAN = 15, 30 -- studs a second at zoom 1
local REST = 0.3 -- seconds the stick rests: now it stands there
local DEAD = 0.18
local KEYS: { [string]: string } = { -- by name: two of the same key are not always the same thing in a table
	ButtonA = "A",
	ButtonB = "B",
	ButtonX = "X",
	ButtonY = "Y",
	ButtonL1 = "LB",
	ButtonR1 = "RB",
	DPadUp = "cross",
	DPadDown = "cross",
	DPadLeft = "cross",
	DPadRight = "cross",
}
local HOLD = 0.35 -- seconds the cross is held to begin
local LAST: { [string]: boolean } = { HomeMake = true, HomeAway = true, HomeDone = true, HomeBack = true } -- not the first one the cross goes to

local function seen(gui: any, root: any): boolean
	while gui and gui ~= root do
		if gui:IsA("GuiObject") and not gui.Visible then
			return false
		end
		gui = gui.Parent
	end
	return gui == root
end

-- free() = nothing else has her just now: no page, no film, no game.
function Pad.begin(free: () -> boolean, build: () -> (), map: () -> ()): () -> ()
	local held: any = nil
	ContextActionService:BindActionAtPriority("HomeBegin", function(_, state, input)
		local ends = state ~= Enum.UserInputState.Begin
		if not held and (ends or GuiService.SelectedObject or not free()) then
			return Enum.ContextActionResult.Pass
		elseif input.KeyCode == Enum.KeyCode.B then
			if not ends then
				task.defer(build)
			end
		elseif ends then
			held = nil
			if state == Enum.UserInputState.End then
				map()
			end
		else
			local mine = {}
			held = mine
			task.delay(HOLD, function()
				if held == mine then
					held = nil
					build()
				end
			end)
		end
		return Enum.ContextActionResult.Sink
	end, false, FIRST, Enum.KeyCode.DPadRight, Enum.KeyCode.B)
	return function()
		held = nil
		ContextActionService:UnbindAction("HomeBegin")
	end
end

function Pad.new(build: any): any
	local self = setmetatable({ build = build, push = Vector2.zero, pan = Vector2.zero, moving = nil }, Pad)
	local codes = {}
	for code in KEYS do
		table.insert(codes, (Enum.KeyCode :: any)[code])
	end
	ContextActionService:BindActionAtPriority("HomePad", function(_, state, input)
		local name = KEYS[input.KeyCode.Name]
		local card = GuiService.SelectedObject
		if card and (name == "A" or name == "cross") then
			return Enum.ContextActionResult.Pass -- the cross stands on a card
		elseif card and name == "B" then
			if state == Enum.UserInputState.Begin then
				GuiService.SelectedObject = nil -- back to the lawn
			end
		elseif state == Enum.UserInputState.Begin then
			self:Press(name)
		end
		return Enum.ContextActionResult.Sink
	end, false, FIRST, table.unpack(codes))
	ContextActionService:BindActionAtPriority("HomePadSticks", function(_, state, input)
		local at = Vector2.new(input.Position.X, input.Position.Y)
		if at.Magnitude < DEAD or state == Enum.UserInputState.End then
			at = Vector2.zero
		end
		self[if input.KeyCode == Enum.KeyCode.Thumbstick2 then "push" else "pan"] = at
		return Enum.ContextActionResult.Sink
	end, false, FIRST, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2)
	self.gone = UserInputService.GamepadDisconnected:Connect(function()
		self.push, self.pan = Vector2.zero, Vector2.zero -- of a stick that is gone the engine says nothing more
	end)
	return self
end

-- From the lawn to the tray: the first card, or the size it has now.
function Pad:_cross()
	local root, it = self.build.bar, self.build.it
	local size = it and root and root:FindFirstChild("HomeSize" .. it.spot.size, true)
	local best, least = if size and seen(size, root) then size else nil, math.huge
	for _, gui in if root and not best then root:GetDescendants() else {} do
		if gui:IsA("GuiButton") and gui.Selectable and seen(gui, root) then
			local at = gui.AbsolutePosition.X + (if LAST[gui.Name] then 1e4 else 0)
			if at < least then
				best, least = gui, at
			end
		end
	end
	GuiService.SelectedObject = best
end

-- The thing that lies nearest: to the middle of the picture, or on one side of the chosen one (-1 left, 1 right).
function Pad:_next(side: number?): string?
	local build = self.build
	local from, mine = build.look, build.it and build.it.slot
	local best, slot = math.huge, nil
	for key, spot in build.yard.want do
		if key ~= mine and not spot.on then
			local x, z = spot.x - from.X, spot.z - from.Z
			local far = math.sqrt(x * x + 2.5 * z * z) -- along a row first
			if (not side or x * side > 0.5) and far < best then
				best, slot = far, key
			end
		end
	end
	return slot
end

function Pad:_rest()
	local moving, build = self.moving, self.build
	self.moving = nil
	if moving and build.it == moving.it then
		build:_moved(moving.was)
	end
end

function Pad:Press(name: string)
	local build = self.build
	local it = build.it
	self:_rest()
	if name == "cross" then
		self:_cross()
	elseif name == "A" then
		build:Choose(if it then nil else self:_next())
	elseif name == "B" then
		if it then
			build:Away()
		else
			build:Close()
		end
	elseif name == "X" then
		build:Turn()
	elseif name == "Y" then
		if it and it.slot then
			build:Copy(it.slot)
		end
	else
		local slot = self:_next(if name == "LB" then -1 else 1)
		if slot then
			build:Choose(slot)
		end
	end
end

function Pad:Step(dt: number)
	local build = self.build
	local it = build.it
	local card = GuiService.SelectedObject
	if card then
		local root = build.bar
		if root and card:IsDescendantOf(root) and not seen(card, root) then
			GuiService.SelectedObject = nil -- taken from the shelf: the thing is on the lawn now, and so is A
		end
	end
	if self.pan.Magnitude > 0 then
		build:_pan(Vector3.new(self.pan.X, 0, -self.pan.Y) * PAN * build.zoom * dt)
	end
	if it and not build.finger and self.push.Magnitude > 0 then
		local moving = self.moving
		if not moving or moving.it ~= it then
			local spot = build:_foot(it.piece)
			moving = { it = it, was = build:_state(), x = spot.X, z = spot.Z }
			self.moving = moving
		end
		local far = PUSH * build.zoom * dt
		local reach = Rules.EDGE
		moving.x = math.clamp(moving.x + self.push.X * far, -reach, reach)
		moving.z = math.clamp(moving.z - self.push.Y * far, -reach, reach)
		moving.rest = REST
		build:_aim(moving.x, moving.z)
	elseif self.moving then
		self.moving.rest -= dt
		if self.moving.rest <= 0 then
			self:_rest()
		end
	end
end

function Pad:Destroy()
	self:_rest()
	self.gone:Disconnect()
	ContextActionService:UnbindAction("HomePad")
	ContextActionService:UnbindAction("HomePadSticks")
end

return Pad

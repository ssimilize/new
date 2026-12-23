--[[
	Overlay: what comes and goes over everything: screens opening and closing, questions, toasts, tips, bubbles in the
	world, and the frame that shows a pad where it is.
]]

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Blocks = require(script.Parent.Blocks)
local Buttons = require(script.Parent.Buttons)
local Env = require(script.Parent.Env)
local Label = require(script.Parent.Label)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Skins = require(script.Parent.Skins)
local Sticker = require(script.Parent.Sticker)

local Overlay = {}

local CENTRE = Vector2.new(0.5, 0.5)
local MIDDLE = UDim2.fromScale(0.5, 0.5)

local function scaleOf(layer: any): number
	return layer.UIScale.Scale
end

-- The middle of a control, as a share of the layer: where something grows out of.
local function originIn(layer: any): Vector2?
	local origin = Env.Origin
	if not origin or os.clock() - origin.at > 1.5 or not origin.gui or not origin.gui.Parent then
		return nil
	end
	local gui = origin.gui
	local middle = gui.AbsolutePosition + gui.AbsoluteSize / 2 - layer.AbsolutePosition
	local size = layer.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return nil
	end
	return Vector2.new(math.clamp(middle.X / size.X, 0, 1), math.clamp(middle.Y / size.Y, 0, 1))
end

-- ─── The world steps back ───────────────────────────────────────────────────────────

local OUT_OF_FOCUS = { focus = 2, sharp = 2, blurFar = 0.7 } -- the names of Stage/Looks
local dims = 0
local dimmer: any = nil
local softened: any = nil

local function dim(on: boolean)
	dims = math.max(0, dims + (if on then 1 else -1))
	local deep = dims > 0
	if dimmer then
		dimmer(deep)
	end
	local stage = Env.stage()
	local lights = stage and stage.Light
	if deep and not softened and lights and lights.Push then
		local ok, handle = pcall(lights.Push, lights, "screen", OUT_OF_FOCUS, 0.25)
		softened = ok and handle or nil
	elseif not deep and softened then
		pcall(function()
			softened:Release(0.2)
		end)
		softened = nil
	end
end

local function buildDim(gui: any)
	local veil = Make("TextButton", {
		Name = "Dim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = function()
			return Env.Skin().dim
		end,
		BackgroundTransparency = 1,
		Visible = false,
		Selectable = false,
		Parent = gui,
		On = {
			Activated = function()
				if Env.kernel then
					Env.kernel.Router:Close()
				end
			end,
		},
	})
	local spring = Motion.spring(0, 4, 1, function(share)
		veil.BackgroundTransparency = 1 - 0.46 * math.clamp(share, 0, 1)
		veil.Visible = share > 0.01
	end)
	dimmer = function(deep: boolean)
		if Env.calm() then
			local from = 1 - veil.BackgroundTransparency
			veil.Visible = true
			Motion.tween(0.12, function(u)
				veil.BackgroundTransparency = 1 - (from + ((if deep then 0.46 else 0) - from) * u)
			end, function()
				spring:Set(if deep then 1 else 0)
			end)
		else
			spring:To(if deep then 1 else 0)
		end
		veil.Active = deep
	end
end

-- ─── Screens ────────────────────────────────────────────────────────────────────────

local OPEN, SHUT = 0.42, 0.18
local stands: { [any]: any } = {}

-- The frame a screen's root stands in: growing and flying is done to it, never to the screen's own properties.
local function stand(root: any): any
	local known = stands[root]
	if known then
		return known
	end
	local frame = Make("Frame", {
		Name = "Stand",
		BackgroundTransparency = 1,
		AnchorPoint = CENTRE,
		Position = MIDDLE,
		Size = UDim2.fromScale(1, 1),
		Parent = root.Parent,
	})
	local scale = Make("UIScale", { Parent = frame })
	root.Parent = frame
	local made = { frame = frame, scale = scale, from = CENTRE, stop = nil :: any }
	stands[root] = made
	root.Destroying:Connect(function()
		stands[root] = nil
		task.defer(function()
			frame:Destroy()
		end)
	end)
	return made
end

local function selectFirst(root: any)
	if not Env.Pad() then
		return
	end
	local best, bestAt = nil, math.huge
	for _, gui in root:GetDescendants() do
		if gui:IsA("GuiButton") and gui.Selectable and gui.Name ~= "Close" and gui.Visible then
			local at = gui.AbsolutePosition.Y * 3 + gui.AbsolutePosition.X
			if at < bestAt then
				best, bestAt = gui, at
			end
		end
	end
	GuiService.SelectedObject = best
end

local presenter = {}

function presenter.Show(root: any, info: any)
	local made = stand(root)
	made.shown = true
	if info.modal and not made.dims then -- shown again while it is open: the veil counts once
		dim(true)
	end
	made.dims = info.modal
	if made.stop then
		made.stop()
	end
	made.frame.Visible = true
	made.frame.ZIndex = if info.modal then 5 else 3
	if not info.swap then
		Env.sound("open")
	end
	if Env.calm() then
		made.scale.Scale = 1
		made.frame.Position = MIDDLE
	else
		local from = originIn(made.frame.Parent) or Vector2.new(0.5, 0.62)
		made.from = from
		made.stop = Motion.tween(OPEN, function(u)
			-- Out of the control, a little too big, then right; it arrives before it stops growing. It never
			-- turns: a turned ScrollingFrame does not cut off what stands out of it.
			local grown = 1 + 2.2 * (u - 1) ^ 3 + 1.2 * (u - 1) ^ 2
			local way = 1 - (1 - math.min(1, u * 1.45)) ^ 3
			made.scale.Scale = math.max(0.04, 0.08 + 0.92 * grown)
			made.frame.Position =
				UDim2.fromScale(from.X + (0.5 - from.X) * way, from.Y + (0.5 - from.Y) * way)
		end)
	end
	Motion.after(0.05, function()
		if made.shown then
			selectFirst(root)
		end
	end)
end

function presenter.Hide(root: any, info: any, done: () -> ())
	local made = stand(root)
	made.shown = false
	if made.dims then
		made.dims = false
		dim(false)
	end
	if made.stop then
		made.stop()
	end
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(root) then
		GuiService.SelectedObject = nil
	end
	if not info.swap then
		Env.sound("close")
	end
	if info.swap then
		done() -- the next one is already growing over it
		return
	elseif Env.calm() then
		made.stop = Motion.after(0.06, done)
		return
	end
	local from = made.from
	made.stop = Motion.tween(SHUT, function(u)
		local way = u * u
		made.scale.Scale = math.max(0.04, 1 - 0.94 * way)
		made.frame.Position = UDim2.fromScale(0.5 + (from.X - 0.5) * way, 0.5 + (from.Y - 0.5) * way)
	end, done)
end

Overlay.presenter = presenter

-- ─── Toasts and tips ────────────────────────────────────────────────────────────────

local TOASTS = {
	info = { icon = "bubble", kind = "dark" },
	good = { icon = "star", kind = "dark" },
	gift = { icon = "gift", kind = "dark" },
	bad = { icon = "cross", kind = "dark" },
}
local waiting: { any } = {}
local showing = 0
local MOST_TOASTS = 2

local nextToast: () -> ()

local function toast(t: any)
	showing += 1
	local look = TOASTS[t.Kind or "info"] or TOASTS.info
	local slot = 1
	while Overlay["_slot" .. slot] do
		slot += 1
	end
	Overlay["_slot" .. slot] = true
	local destroy, root
	local spring
	destroy = Make.mount(Env.Layer.Top, function()
		local width = Live.Value(200)
		root = Make("Frame", {
			Name = "Toast",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			ZIndex = 20,
			Size = function()
				return UDim2.fromOffset(width(), 48)
			end,
			Children = {
				(Sticker({
					Kind = look.kind,
					Shape = "tag",
					Size = UDim2.fromScale(1, 1),
					Children = Label.Text({
						Text = t.Text,
						Style = "body",
						On = look.kind,
						Align = "left",
						Position = UDim2.fromOffset(48, 0),
						Size = UDim2.fromOffset(0, 44),
						AutomaticSize = Enum.AutomaticSize.X,
						Ref = function(label)
							Label.measure(label, 44, function(wide)
								width(wide + 70)
							end)
						end,
					}),
				})),
				Label.Icon(t.Icon or look.icon, {
					Size = 50,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, 20, 0.5, -3),
					Rotation = -8,
					ZIndex = 4,
				}),
			},
		})
		spring = Motion.spring(0, 2.8, 0.55, function(p)
			root.Position = UDim2.new(0.5, 0, 0, -60 + p * (126 + (slot - 1) * 52))
			root.Rotation = (1 - p) * 9
		end)
		return root
	end)
	Env.sound(if (t.Kind or "info") == "bad" then "error" else "toast")
	spring:To(1)
	Motion.after(t.Seconds or 2.8, function()
		spring.Body.Damping = 1
		spring:To(-0.2)
		Motion.after(0.35, function()
			destroy()
			Overlay["_slot" .. slot] = nil
			showing -= 1
			nextToast()
		end)
	end)
end

function nextToast()
	while showing < MOST_TOASTS and #waiting > 0 do
		toast(table.remove(waiting, 1))
	end
end

function Overlay.Toast(t: any)
	if type(t) == "string" then
		t = { Text = t }
	end
	-- The same words again are not news.
	local last = waiting[#waiting]
	if last and last.Text == t.Text then
		return
	end
	if #waiting < 6 then
		table.insert(waiting, t)
	end
	nextToast()
end

local endTip: (() -> ())? = nil

-- A few words over a control, for a moment: why it cannot be pressed.
function Overlay.Tip(gui: any, content: any)
	if endTip then
		endTip()
	end
	local layer = Env.Layer.Top
	local scale = scaleOf(layer)
	local middle = (gui.AbsolutePosition - layer.AbsolutePosition + Vector2.new(gui.AbsoluteSize.X / 2, 0))
		/ scale
	local wide = layer.AbsoluteSize.X / scale
	local below = middle.Y < 70
	local destroy
	destroy = Make.mount(layer, function()
		local width = Live.Value(160)
		local root, sticker = Sticker({
			Kind = "dark",
			Shape = "card",
			Name = "Tip",
			ZIndex = 30,
			AnchorPoint = Vector2.new(0.5, if below then 0 else 1),
			Position = function()
				local half = width() / 2 + 8
				return UDim2.fromOffset(
					math.clamp(middle.X, half, math.max(half, wide - half)),
					if below then middle.Y + gui.AbsoluteSize.Y / scale + 8 else middle.Y - 8
				)
			end,
			Size = function()
				return UDim2.fromOffset(width(), 46)
			end,
			Children = Label.Text({
				Text = content,
				Style = "body",
				On = "dark",
				AnchorPoint = CENTRE,
				Position = MIDDLE,
				Size = UDim2.fromOffset(0, 36),
				AutomaticSize = Enum.AutomaticSize.X,
				Ref = function(label)
					Label.measure(label, 36, function(wide_)
						width(wide_ + 32)
					end)
				end,
			}),
		})
		local spring = Motion.spring(0.3, 4, 0.4, function(s)
			sticker.swell(s)
		end)
		spring:To(1)
		return root
	end)
	local stop
	local function finish()
		if endTip == finish then
			endTip = nil
		end
		stop()
		destroy()
	end
	stop = Motion.after(2, finish)
	endTip = finish
end

-- ─── A question ─────────────────────────────────────────────────────────────────────

--[[
	Ask{ Title = "Let her go?", Text = "...", Icon = "question", Choices = { { id = "yes", text = "Yes", kind = "main",
	icon = "check" }, { id = "no", text = "No" } }, Children = ? } -> the chosen id, nil when it was closed.
	Yields. The first choice sits under the thumb.
]]
function Overlay.Ask(q: any): any
	local thread = coroutine.running()
	assert(not Live.IsOwned(), "UI.Ask waits for an answer: call it from a handler, not while building")
	local choices = q.Choices or { { id = true, text = "OK", kind = "main" } }
	local answered = false
	local destroy, frame, scale
	local layer = Env.Layer.Top
	local from = originIn(layer) or Vector2.new(0.5, 0.7)
	local before = GuiService.SelectedObject

	local function answer(id: any)
		if answered then
			return
		end
		answered = true
		Env.sound("close")
		local function done()
			destroy()
			if before and before.Parent then
				GuiService.SelectedObject = before
			end
		end
		if Env.calm() then
			done()
		else
			Motion.tween(SHUT, function(u)
				scale.Scale = math.max(0.04, 1 - u * u)
				frame.Position = UDim2.fromScale(0.5 + (from.X - 0.5) * u * u, 0.5 + (from.Y - 0.5) * u * u)
			end, done)
		end
		task.spawn(thread, id)
	end
	Overlay.cancel = function()
		answer(nil)
	end

	destroy = Make.mount(layer, function()
		local buttons = {}
		for index, choice in choices do
			buttons[index] = Buttons.Button({
				Text = choice.text,
				Icon = choice.icon,
				Kind = choice.kind or (if index == 1 then "main" else "soft"),
				Big = "medium",
				Width = math.min(170, 330 / #choices),
				LayoutOrder = -index,
				Name = "Choice_" .. tostring(choice.id),
				Do = function()
					answer(choice.id)
				end,
			})
		end
		local veil = Make("TextButton", {
			Name = "Veil",
			Size = UDim2.fromScale(1.2, 1.4),
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Selectable = false,
			BackgroundColor3 = function()
				return Env.Skin().dim
			end,
			BackgroundTransparency = 0.5,
			ZIndex = 9,
			On = {
				Activated = function()
					answer(nil)
				end,
			},
		})
		scale = Make("UIScale", {})
		frame = Make("Frame", {
			Name = "Ask",
			BackgroundTransparency = 1,
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Size = UDim2.fromOffset(390, 196),
			ZIndex = 10,
			SelectionGroup = true,
			SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
			SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			Children = {
				scale,
				(Sticker({
					Kind = "paper",
					Shape = "panel",
					Size = UDim2.fromScale(1, 1),
					Children = {
						Label.Text({
							Text = q.Title,
							Style = "title",
							On = "paper",
							Position = UDim2.fromOffset(30, 34),
							Size = UDim2.new(1, -60, 0, 34),
							Wrap = false,
						}),
						q.Text ~= nil and Label.Text({
							Text = q.Text,
							Style = "body",
							On = "paper",
							Muted = true,
							Position = UDim2.fromOffset(32, 68),
							Size = UDim2.new(1, -64, 0, 48),
						}),
						q.Children,
					},
					Over = {
						Label.Icon(q.Icon or "question", {
							Size = 72,
							AnchorPoint = CENTRE,
							Position = UDim2.fromScale(0.5, 0),
							Rotation = -6,
							ZIndex = 6,
						}),
						Blocks.Row({
							Gap = 14,
							Position = UDim2.new(0, 0, 1, -66),
							Size = UDim2.new(1, 0, 0, 60),
							ZIndex = 6,
							Children = buttons,
						}),
					},
				})),
			},
		})
		return { veil, frame }
	end)
	Env.sound("open")
	if not Env.calm() then
		Motion.tween(0.34, function(u)
			local way = 1 - (1 - math.min(1, u * 1.5)) ^ 3
			scale.Scale = math.max(0.04, 1 + 2.2 * (u - 1) ^ 3 + 1.2 * (u - 1) ^ 2)
			frame.Position = UDim2.fromScale(from.X + (0.5 - from.X) * way, from.Y + (0.5 - from.Y) * way)
		end)
	end
	if Env.Pad() then
		GuiService.SelectedObject = frame:FindFirstChild("Choice_" .. tostring(choices[1].id), true)
	end
	return coroutine.yield()
end

-- ─── Beside things of the world ─────────────────────────────────────────────────────

--[[
	Bubble{ At = part, attachment or model, Side = "top"|"left"|"right", Up = 2 (studs), Size = UDim2 or Vector2 pixels,
	Children = {...}, Kind = "dark", String = true? }: a speech bubble (or, with String, a tag on a string) that
	stays with a thing of the world. Returns the BillboardGui; it ends with the scope.
]]
function Overlay.Bubble(props: any): any
	local size = props.Size or Vector2.new(76, 72)
	if typeof(size) == "UDim2" then
		size = Vector2.new(size.X.Offset, size.Y.Offset)
	end
	local side = props.Side or "top"
	local kind = props.Kind or "dark"
	local tail = 14
	local room = 12 -- a BillboardGui cuts off what stands out of it: outlines, shadows, the bounce
	local whole = size + (if side == "top" then Vector2.new(0, tail) else Vector2.new(tail + 6, 0))
	local at = props.At
	local anchor = at
	if typeof(at) == "Vector3" then
		anchor = Instance.new("Attachment");
		(anchor :: any).WorldPosition = at
		anchor.Parent = Workspace.Terrain
		Live.Cleanup(function()
			anchor:Destroy()
		end)
	end
	local body, sticker = Sticker({
		Kind = kind,
		Shape = "card",
		AnchorPoint = if side == "top"
			then Vector2.new(0.5, 0)
			elseif side == "left" then Vector2.new(0, 0.5)
			else Vector2.new(1, 0.5),
		Position = if side == "top"
			then UDim2.fromScale(0.5, 0)
			elseif side == "left" then UDim2.fromScale(0, 0.5)
			else UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(size.X, size.Y),
		ZIndex = 2,
		Children = props.Children,
	})
	local function tone(): any
		return Env.Skin().tones[kind]
	end
	local pointer
	if props.String then
		pointer = Make("Frame", {
			Name = "String",
			AnchorPoint = Vector2.new(if side == "left" then 1 else 0, 0.5),
			Position = UDim2.fromScale(if side == "left" then 1 else 0, 0.5),
			Size = UDim2.fromOffset(tail + 12, 3),
			BackgroundColor3 = function()
				return tone().side
			end,
			Rotation = if side == "left" then 14 else -14,
		})
	else
		pointer = Make("Frame", {
			Name = "Tail",
			AnchorPoint = CENTRE,
			Position = if side == "top"
				then UDim2.new(0.5, 0, 1, -tail - 1)
				elseif side == "left" then UDim2.new(1, -tail - 7, 0.5, 0)
				else UDim2.new(0, tail + 7, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			Rotation = 45,
			BackgroundColor3 = function()
				return tone().side
			end,
			Children = {
				Make("UICorner", { CornerRadius = UDim.new(0, 5) }),
				function()
					local skin = Env.Skin()
					return skin.line > 0 and Skins.stroke(tone().rim, skin.line * 0.75) or nil
				end,
			},
		})
	end
	local root = Make("Frame", {
		Name = "Bubble",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -2 * room, 1, -2 * room),
		Position = UDim2.fromOffset(room, room),
		Children = { pointer, body },
	})
	local spring = Motion.spring(0.05, 3.2, 0.45, function(s)
		sticker.swell(s)
	end)
	spring:To(1)
	if props.Wants then
		local phase = (props.Phase or 0) * 6
		Motion.run(function()
			if not Env.calm() then
				root.Position = UDim2.fromOffset(room, room + math.sin(Env.beat() * math.pi / 2 + phase) * 3)
			end
			return true
		end)
	end
	return Make("BillboardGui", {
		Name = "Bubble",
		Adornee = anchor,
		AlwaysOnTop = props.OnTop ~= false,
		Active = true,
		ResetOnSpawn = false,
		ClipsDescendants = false,
		MaxDistance = props.Far or 160,
		Size = UDim2.fromOffset(whole.X + 2 * room, whole.Y + 2 * room),
		StudsOffsetWorldSpace = Vector3.new(0, props.Up or 0, 0),
		SizeOffset = if side == "top"
			then Vector2.new(0, 0.5)
			elseif side == "left" then Vector2.new(-0.5, 0)
			else Vector2.new(0.5, 0),
		Children = { root },
		Parent = Env.Layer.World,
	})
end

--[[
	Beside{ Gui, At = part, attachment, model or function -> Vector3, Side = "right", Gap = 30 }: keeps a control or a
	whole card on the screen beside a thing of the world, never outside the safe area. For what must stay readable and
	touchable, like the card of a pet. Changes sides when there is no room.
]]
function Overlay.Beside(gui: any, props: any)
	local at = props.At
	local function where(): Vector3
		if type(at) == "function" then
			return at()
		elseif at:IsA("Model") then
			return at:GetPivot().Position
		elseif at:IsA("Attachment") then
			return at.WorldPosition
		end
		return at.Position
	end
	local gap = props.Gap or 30
	local shown = Motion.spring(Vector2.zero, 3, 1, function() end)
	local placed = false
	gui.AnchorPoint = CENTRE
	Motion.run(function(dt)
		local parent = gui.Parent
		local camera = Workspace.CurrentCamera
		if not parent or not camera or not parent:IsA("GuiObject") then
			return true
		end
		local point = camera:WorldToViewportPoint(where())
		local scale = scaleOf(Env.Layer.Screens)
		local area = Env.Layer.Screens.AbsoluteSize / scale
		local half = gui.AbsoluteSize / scale / 2
		-- The camera counts from the corner of the glass, the layer from inside the safe area.
		local corner = Env.Layer.Glass.AbsolutePosition - Env.Layer.Screens.AbsolutePosition
		local x, y = (point.X + corner.X) / scale, (point.Y + corner.Y) / scale
		local right = props.Side ~= "left"
		if right and x + gap + half.X * 2 > area.X - 8 then
			right = false
		elseif not right and x - gap - half.X * 2 < 8 then
			right = true
		end
		local goal = Vector2.new(
			math.clamp(
				x + (gap + half.X) * (if right then 1 else -1),
				half.X + 8,
				math.max(half.X + 8, area.X - half.X - 8)
			),
			math.clamp(y, half.Y + 8, math.max(half.Y + 8, area.Y - half.Y - 8))
		)
		if placed and not Env.calm() then
			shown.Body.Goal = goal
			shown.Body:Step(dt)
		else
			shown.Body:Set(goal)
			placed = half.X > 0
		end
		local p = shown.Body.Position
		gui.Position = UDim2.fromOffset(p.X, p.Y)
		return true
	end)
end

-- ─── Where the pad is ───────────────────────────────────────────────────────────────

local function buildSelection(layer: any)
	local hidden = Make("Frame", { Name = "NoSelection", BackgroundTransparency = 1, Size = UDim2.new() })
	hidden.Parent = layer
	hidden.Visible = false
	local frame = Make("Frame", {
		Name = "Selection",
		BackgroundTransparency = 1,
		AnchorPoint = CENTRE,
		Visible = false,
		ZIndex = 50,
		Parent = layer,
		Children = {
			Make("UICorner", { CornerRadius = UDim.new(0, 24) }),
			Make("UIStroke", {
				Thickness = 9,
				Color = function()
					return Env.Skin().ink
				end,
				ZIndex = 1,
			}),
			Make("UIStroke", {
				Thickness = 5,
				BorderOffset = UDim.new(0, 2),
				Color = function()
					return Env.Skin().accent
				end,
				ZIndex = 2,
			}),
		},
	})
	local place = Motion.spring(Vector2.zero, 5, 0.7, function() end)
	local size = Motion.spring(Vector2.zero, 5, 0.55, function() end)
	Live.Effect(function()
		if not Env.Pad() then
			frame.Visible = false
			return
		end
		local last: any = nil
		Motion.run(function(dt)
			local gui = GuiService.SelectedObject
			if not gui or not gui.Parent then
				frame.Visible = false
				last = nil
				return true
			end
			gui.SelectionImageObject = hidden
			local scale = scaleOf(layer)
			local middle = (gui.AbsolutePosition + gui.AbsoluteSize / 2 - layer.AbsolutePosition) / scale
			local goal = gui.AbsoluteSize / scale + Vector2.new(8, 8)
			if last == nil or Env.calm() then
				place.Body:Set(middle)
				size.Body:Set(goal)
			else
				if last ~= gui then
					Env.sound("tap")
				end
				place.Body.Goal, size.Body.Goal = middle, goal
				place.Body:Step(dt)
				size.Body:Step(dt)
			end
			last = gui
			local p, s = place.Body.Position, size.Body.Position
			local breath = if Env.calm() then 0 else 3 * math.sin(Env.beat() * math.pi)
			frame.Position = UDim2.fromOffset(p.X, p.Y)
			frame.Size = UDim2.fromOffset(s.X + breath, s.Y + breath)
			frame.Visible = true
			return true
		end)
	end)
end

function Overlay.attach(dimGui: any)
	Env.tip = Overlay.Tip
	buildDim(dimGui)
	buildSelection(Env.Layer.Top)

	local function read(kind: any)
		local name = kind.Name
		if string.sub(name, 1, 7) == "Gamepad" then
			Env.Pad(true)
		elseif name == "Touch" or string.sub(name, 1, 5) == "Mouse" then
			Env.Pad(false)
		end
	end
	read(UserInputService:GetLastInputType())
	UserInputService.LastInputTypeChanged:Connect(function(kind)
		local before = Env.Pad()
		read(kind)
		if Env.Pad() and not before then
			-- A pad was picked up while a screen is open: start on its first control.
			local current = Env.kernel.Router:Current()
			local root = current and Env.kernel.Router:Root(current)
			if root then
				selectFirst(root)
			end
		end
	end)
	-- B, Backspace: one step back. A question first, then the open screen.
	UserInputService.InputBegan:Connect(function(input: InputObject, used: boolean)
		if input.KeyCode ~= Enum.KeyCode.ButtonB and (used or input.KeyCode ~= Enum.KeyCode.Backspace) then
			return
		end
		if Env.Layer.Top:FindFirstChild("Ask") and Overlay.cancel then
			Overlay.cancel()
		else
			Env.kernel.Router:Back()
		end
	end)
end

return Overlay

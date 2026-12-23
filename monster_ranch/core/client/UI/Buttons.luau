--[[
	Buttons: everything that is pressed. A press is answered in the frame it begins (squash, sound, buzz) and acts
	when the finger lifts.

	All of them take: Do = fn(button), Off = reason (Live; false or nil = usable; a text = shown when tapped),
	Busy (Live), Wants (Live: breathes, "press me next"), New (Live: wobbles once when it turns true),
	Badge (Live: number, true for a mark, nothing),
	Down / Up = fn (for what is held, like feeding), and the place: Size, Position, AnchorPoint, LayoutOrder, ZIndex.
]]

local UserInputService = game:GetService("UserInputService")

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Env = require(script.Parent.Env)
local Label = require(script.Parent.Label)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Skins = require(script.Parent.Skins)
local Sticker = require(script.Parent.Sticker)

local Buttons = {}

local hands: { [any]: (boolean) -> () } = {} -- by button, until its scope ends

local CENTRE = Vector2.new(0.5, 0.5)
local MIDDLE = UDim2.fromScale(0.5, 0.5)

local read = Env.read

local function place(props: any, extra: any): any
	for _, key in { "Position", "AnchorPoint", "LayoutOrder", "ZIndex", "Visible", "Name" } do
		if extra[key] == nil then
			extra[key] = props[key]
		end
	end
	return extra
end

-- A mark on the corner of a control; lands with a wobble whenever it changes.
function Buttons.Badge(props: any): any
	return Make(
		"Frame",
		place(props, {
			Name = "Badge",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(28, 28),
			AnchorPoint = props.AnchorPoint or CENTRE,
			Position = props.Position or UDim2.new(1, -5, 0, 5),
			ZIndex = props.ZIndex or 8,
			Children = {
				function()
					local value = read(props.Value)
					if not value or value == 0 then
						return nil
					end
					local text = if type(value) == "number"
						then (if value > 99 then "99+" else tostring(value))
						else (if value == true then "!" else value)
					local root, sticker = Sticker({
						Kind = props.Kind or "bad",
						Shape = "round",
						Depth = 3,
						AnchorPoint = CENTRE,
						Position = MIDDLE,
						Size = UDim2.fromOffset(if #text > 2 then 38 else 28, 28),
						Children = Label.Text({
							Text = text,
							Raw = true,
							Style = "small",
							On = props.Kind or "bad",
							Size = UDim2.new(1, -2, 1, 0),
							Wrap = false,
						}),
					})
					local spring = Motion.spring(0.2, 3.4, 0.32, function(s)
						sticker.swell(s, (1 - s) * 40)
					end)
					spring:To(1)
					return root
				end,
			},
		})
	)
end

--[[
	The behaviour of a press. `make(On, state)` builds the sticker with TextButton as its class and returns root and
	sticker; state.Off() and state.Busy() are Live.
]]
local function pressable(props: any, make: (any, any) -> (any, any)): any
	local state = {
		Off = function(): any
			return read(props.Off) or false
		end,
		Busy = function(): boolean
			return read(props.Busy) == true
		end,
		Wants = function(): boolean
			return read(props.Wants) == true
		end,
	}
	local root, sticker
	local down = false
	local hover, breath, shake, turn = 1, 1, 0, 0

	local function look()
		if sticker then
			sticker.swell(hover * breath, turn + shake)
		end
	end
	local press = Motion.spring(0, 5, 0.4, function(p)
		if sticker then
			sticker.pose(p)
		end
	end)
	local grow = Motion.spring(1, 4, 0.5, function(s)
		hover = s
		look()
	end)
	local wobble = Motion.spring(0, 5, 0.18, function(degrees)
		shake = degrees
		look()
	end)

	local function tune()
		local spring = Env.Skin().spring
		press.Body.Speed, press.Body.Damping = spring[1], spring[2]
	end
	local function begin()
		if down then
			return
		end
		down = true
		tune()
		Env.Origin = { gui = root, at = os.clock() }
		press:Jump(0.8)
		press:To(1)
		if state.Off() or state.Busy() then
			Env.sound("error")
			return
		end
		Env.sound(props.Sound or "press", { pitch = props.Pitch or Env.Skin().pitch })
		Env.buzz(if props.Heavy then "medium" else "light")
		if props.Down then
			props.Down(root)
		end
	end
	local function finish()
		if not down then
			return
		end
		down = false
		press:To(0)
		press:Kick(-6)
		if props.Up then
			props.Up(root)
		end
	end

	local function act()
		Env.Origin = { gui = root, at = os.clock() }
		local off = state.Off()
		if off then
			wobble:Kick(140)
			if off ~= true and Env.tip then
				Env.tip(root, off)
			end
		elseif not state.Busy() and props.Do then
			props.Do(root)
		end
	end

	root, sticker = make({
		MouseButton1Down = begin,
		MouseButton1Up = finish,
		InputBegan = function(input: InputObject)
			local kind = input.UserInputType
			if
				kind == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
				or input.KeyCode == Enum.KeyCode.Return
			then
				begin()
			end
		end,
		InputEnded = function(input: InputObject)
			local kind = input.UserInputType
			if
				kind == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
				or input.KeyCode == Enum.KeyCode.Return
			then
				finish()
			end
		end,
		MouseEnter = function()
			grow:To(1.035)
		end,
		MouseLeave = function()
			grow:To(1)
			finish()
		end,
		Activated = function()
			act()
		end,
	}, state)
	hands[root] = function(on: boolean)
		if on then
			begin()
		elseif down then
			finish()
			act()
		end
	end
	Live.Cleanup(function()
		hands[root] = nil
	end)

	-- Something new behind it: one wobble, no red dot.
	if props.New ~= nil then
		Live.Effect(function()
			if read(props.New) and Env.moving() then
				wobble:Kick(170)
			end
		end)
	end

	-- Breathing on the beat: in and out over two beats, with a lazy tilt.
	Live.Effect(function()
		if state.Wants() and not state.Off() and Env.moving() then
			local phase = props.Phase or 0
			Motion.run(function()
				local beat = Env.beat() / 2 + phase
				local swing = math.sin(beat * math.pi * 2)
				breath = 1 + 0.05 * math.max(0, swing) ^ 0.7 * (if swing > 0 then 1 else 0)
				turn = 1.8 * math.sin(beat * math.pi)
				look()
				return true
			end)
			Live.Cleanup(function()
				breath, turn = 1, 0
				look()
			end)
		end
	end)
	Live.Cleanup(function()
		if down and props.Up then
			props.Up(root)
		end
	end)
	return root
end

-- Presses a button from elsewhere, for a key of the keyboard: Press(gui, true) when it goes down, Press(gui, false)
-- when it comes up and acts.
function Buttons.Press(gui: any, down: boolean)
	local hand = hands[gui]
	if hand then
		hand(down)
	end
end

-- Three dots that hop one after the other: wait a moment.
local function dots(on: any): any
	local list = {}
	for index = 1, 3 do
		list[index] = Make("Frame", {
			Size = UDim2.fromOffset(9, 9),
			AnchorPoint = CENTRE,
			Position = UDim2.new(0.5, (index - 2) * 16, 0.5, 0),
			BackgroundColor3 = function()
				return Env.Skin().tones[read(on)].text
			end,
			Children = { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) },
		})
	end
	local clock = 0
	Motion.run(function(dt)
		clock += dt
		for index, dot in list do
			local hop = math.max(0, math.sin(clock * 7 - index * 0.9))
			dot.Position = UDim2.new(0.5, (index - 2) * 16, 0.5, -7 * hop)
		end
		return true
	end)
	return Make(
		"Frame",
		{ Name = "Busy", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Children = list }
	)
end

local HEIGHT = { small = 44, medium = 54, large = 66 }
local LETTERS = { small = "body", medium = "head", large = "title" }

--[[
	Button{ Text = "Feed", Kind = "main"|"soft"|"plain"|"good"|"bad", Big = "small"|"medium"|"large", Icon = "bowl",
	Width = 180, Do = fn, ... }. Size may be given instead of Width.
]]
function Buttons.Button(props: any): any
	local big = props.Big or "medium"
	local height = HEIGHT[big] or error("UI.Button: no size " .. tostring(big), 2)
	local base = props.Kind or "soft"
	return pressable(props, function(on, state)
		local function kind(): string
			return if state.Off() then "off" else read(base)
		end
		local icon = props.Icon
		local art = math.floor(height * 0.66)
		local lead = if icon then art + 7 else 0
		local pad = if big == "small" then 10 else 14
		local iconFrame
		local text = props.Text ~= nil
			and Label.Text({
				Text = props.Text,
				Style = LETTERS[big],
				Scale = if big == "large" then 0.9 else nil,
				On = kind,
				Position = UDim2.fromOffset(pad + lead, 2),
				Size = UDim2.new(1, -2 * pad - lead, 1, -4),
				Visible = function()
					return not state.Busy()
				end,
			})
		if icon then
			iconFrame = Label.Icon(icon, {
				Size = art,
				AnchorPoint = Vector2.new(if text then 1 else 0.5, 0.5),
				Position = MIDDLE,
				Rotation = -5,
				ZIndex = 3,
				Faded = state.Off,
				Visible = function()
					return not state.Busy()
				end,
			})
		end
		if text and iconFrame then
			-- The pair is centred: the label sits in what the icon leaves, the icon goes right before its first letter.
			local function follow()
				-- As a part of the width, so it holds under every UIScale.
				local width = math.max(1, text.AbsoluteSize.X)
				local free = (1 - math.min(1, text.TextBounds.X / width)) / 2
				iconFrame.Position = UDim2.new(free, pad + lead - free * (2 * pad + lead) - 8, 0.5, 0)
			end
			text:GetPropertyChangedSignal("TextBounds"):Connect(follow)
			text:GetPropertyChangedSignal("AbsoluteSize"):Connect(follow)
			follow()
		end
		return Sticker(place(props, {
			Class = "TextButton",
			Name = props.Name or "Button",
			Kind = kind,
			Shape = "button",
			Size = props.Size or UDim2.fromOffset(props.Width or 180, height),
			On = on,
			Children = {
				text,
				iconFrame,
				function()
					return state.Busy() and dots(kind) or nil
				end,
				props.Children,
			},
			Over = { props.Badge ~= nil and Buttons.Badge({ Value = props.Badge }) },
		}))
	end)
end

--[[
	Round{ Icon = "book", Size = 48, Kind = "soft", Text = "Book"? }: a round button; Text becomes its name for
	readers and shows under it when Named is true.
]]
function Buttons.Round(props: any): any
	local size = props.Size or 48
	return pressable(props, function(on, state)
		local function kind(): string
			return if state.Off() then "off" else read(props.Kind) or "soft"
		end
		return Sticker(place(props, {
			Class = "TextButton",
			Name = props.Name or "Round",
			Kind = kind,
			Shape = if size >= 70 then "thumb" else "round",
			Size = UDim2.fromOffset(size, size + (if size >= 70 then 6 else 3)),
			On = on,
			Children = {
				function()
					if state.Busy() then
						return dots(kind)
					end
					return Label.Icon(props.Icon, {
						Size = math.floor(size * (if size >= 70 then 0.7 else 0.68)),
						AnchorPoint = CENTRE,
						Position = if props.Named then UDim2.fromScale(0.5, 0.45) else MIDDLE,
						ZIndex = 3,
						Shadow = props.Shadow,
						Colour = props.Tint,
						Faded = state.Off,
					})
				end,
				props.Children,
			},
			Over = {
				props.Named and Label.Text({
					Text = props.Text,
					Style = if size >= 70 then "head" else "small",
					On = "sky",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, if size >= 70 then 5 else 14),
					Size = UDim2.new(1, 14, 0, if size >= 70 then 27 else 19),
					ZIndex = 6,
					Wrap = false,
				}),
				props.Badge ~= nil and Buttons.Badge({ Value = props.Badge }),
			},
		}))
	end)
end

-- Thumb{ Icon = "jump", Text = "Jump", Kind = "main", Size = 96 }: the big ones in the corner, with their name.
function Buttons.Thumb(props: any): any
	local all = table.clone(props)
	all.Size = props.Size or 96
	all.Kind = props.Kind or "main"
	all.Named = true
	all.Heavy = true
	return Buttons.Round(all)
end

--[[
	Trick{ Icon = "bolt", Text = "Thunder", Fill = live 0..1, Do = fn }: a glass that fills; full, it turns into the
	button to press and breathes. Tapped before that it only wobbles.
]]
function Buttons.Trick(props: any): any
	local size = props.Size or 76
	local fill = Motion.follow(props.Fill, { speed = 2.2, damping = 0.55 })
	local full = Live.Map(function()
		return read(props.Fill) >= 1
	end)
	local all = table.clone(props)
	all.Wants = full
	all.Off = function()
		return if not full() then true else read(props.Off)
	end
	all.Heavy = true
	return pressable(all, function(on)
		local gradient = Make("UIGradient", {
			Rotation = -90,
			-- The level is a hard edge in the transparency; only the offset moves.
			Transparency = Skins.numbers(0, 0, 0.5, 0, 0.503, 1, 1, 1),
			Color = function()
				local skin = Env.Skin()
				return ColorSequence.new(skin.tones.main.bottom, skin.tones.main.top)
			end,
			Offset = function()
				return Vector2.new(0, 0.5 - math.clamp(fill(), 0, 1))
			end,
		})
		return Sticker(place(props, {
			Class = "TextButton",
			Name = props.Name or "Trick",
			Kind = function()
				return if full() then "main" else "well"
			end,
			Shape = "thumb",
			Size = UDim2.fromOffset(size, size + 6),
			On = on,
			Children = {
				Make("Frame", {
					Name = "Liquid",
					AnchorPoint = CENTRE,
					Position = MIDDLE,
					Size = UDim2.new(1, -6, 1, -6),
					Visible = function()
						return not full()
					end,
					Children = { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }), gradient },
				}),
				-- The surface of the liquid: as wide as the glass is there.
				Make("Frame", {
					Name = "Surface",
					AnchorPoint = Vector2.new(0.5, 0),
					Position = function()
						local level = math.clamp(fill(), 0.04, 0.97)
						return UDim2.new(0.5, 0, 1 - level, (level - 0.5) * 6 - 1)
					end,
					Size = function()
						local level = math.clamp(fill(), 0.04, 0.97)
						return UDim2.new(2 * math.sqrt(level * (1 - level)), -10, 0, 7)
					end,
					BackgroundColor3 = function()
						return Env.Skin().tones.main.top:Lerp(Color3.new(1, 1, 1), 0.45)
					end,
					BackgroundTransparency = 0.2,
					ZIndex = 2,
					Visible = function()
						return not full() and fill() > 0.03
					end,
					Children = { Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) },
				}),
				Label.Icon(props.Icon, {
					Size = math.floor(size * 0.64),
					AnchorPoint = CENTRE,
					Position = MIDDLE,
					ZIndex = 4,
				}),
			},
			Over = {
				props.Text ~= nil and Label.Text({
					Text = props.Text,
					Style = "body",
					On = "sky",
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, 6),
					Size = UDim2.new(1, 22, 0, 22),
					ZIndex = 6,
					Wrap = false,
				}),
			},
		}))
	end)
end

-- Toggle{ Value = Live.Value(true), Changed = fn? }: a switch.
function Buttons.Toggle(props: any): any
	local value = props.Value
	local at = Motion.follow(function()
		return if value() then 1 else 0
	end, { speed = 4, damping = 0.6 })
	local all = table.clone(props)
	all.Sound = "toggle"
	all.Do = function()
		value(not value())
		if props.Changed then
			props.Changed(value())
		end
	end
	return pressable(all, function(on, state)
		local root = Make(
			"TextButton",
			place(props, {
				Name = props.Name or "Toggle",
				Size = UDim2.fromOffset(84, 46),
				On = on,
				Children = {
					(Sticker({
						Kind = function()
							return if state.Off() then "off" elseif value() then "good" else "well"
						end,
						Shape = "well",
						AnchorPoint = CENTRE,
						Position = MIDDLE,
						Size = UDim2.new(1, -4, 0, 32),
					})),
				},
			})
		)
		local knob, sticker = Sticker({
			Kind = "card",
			Shape = "round",
			AnchorPoint = CENTRE,
			Size = UDim2.fromOffset(42, 45),
			Position = function()
				return UDim2.new(0, 23 + 38 * at(), 0.5, 0)
			end,
			ZIndex = 2,
			Children = function()
				return Label.Icon(if value() then "check" else "cross", {
					Size = 26,
					AnchorPoint = CENTRE,
					Position = MIDDLE,
					ZIndex = 3,
				})
			end,
		})
		knob.Parent = root
		return root, sticker
	end)
end

--[[
	Slider{ Value = Live.Value(0.6), Icon = "music", Steps = 10?, Changed = fn? }: 0 to 1. Drag it, or tap where it
	should be; with a pad, A takes it a quarter further.
]]
function Buttons.Slider(props: any): any
	local value = props.Value
	local root, sticker
	local dragging: InputObject? = nil
	local moved: any = nil

	local function set(share: number)
		share = math.clamp(share, 0, 1)
		if props.Steps then
			share = math.floor(share * props.Steps + 0.5) / props.Steps
		end
		if share ~= value() then
			value(share)
			if props.Steps then
				Env.sound("tick", { pitch = 0.8 + share * 0.5 })
			end
			if props.Changed then
				props.Changed(share)
			end
		end
	end
	local function at(x: number)
		set((x - root.AbsolutePosition.X - 23) / math.max(1, root.AbsoluteSize.X - 46))
	end
	local squash = Motion.spring(0, 5, 0.4, function(p)
		if sticker then
			sticker.pose(p)
		end
	end)
	local function stop()
		if dragging then
			dragging = nil
			squash:To(0)
		end
		if moved then
			moved:Disconnect()
			moved = nil
		end
	end
	Live.Cleanup(stop)

	root = Make(
		"TextButton",
		place(props, {
			Name = props.Name or "Slider",
			Size = props.Size or UDim2.fromOffset(220, 46),
			On = {
				InputBegan = function(input: InputObject)
					local kind = input.UserInputType
					if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
						stop()
						dragging = input
						squash:Jump(0.8)
						squash:To(1)
						Env.sound("press")
						at(input.Position.X)
						moved = UserInputService.InputChanged:Connect(function(change: InputObject)
							if
								change == input
								or change.UserInputType == Enum.UserInputType.MouseMovement
							then
								at(change.Position.X)
							end
						end)
					end
				end,
				InputEnded = function(input: InputObject)
					if input == dragging then
						stop()
					end
				end,
				Activated = function(input: InputObject?)
					if input and input.KeyCode == Enum.KeyCode.ButtonA then
						set(if value() >= 0.99 then 0 else math.floor(value() * 4 + 1.01) / 4)
					end
				end,
			},
			Children = {
				(Sticker({
					Kind = "well",
					Shape = "well",
					AnchorPoint = CENTRE,
					Position = MIDDLE,
					Size = UDim2.new(1, -6, 0, 24),
					Children = Make("Frame", {
						Name = "Fill",
						Position = UDim2.fromOffset(2, 2),
						Size = function()
							return UDim2.new(value(), 20 - 23 * value(), 1, -4)
						end,
						Children = {
							Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
							Make("UIGradient", {
								Rotation = 90,
								Color = function()
									local tone = Env.Skin().tones.main
									return ColorSequence.new(tone.top, tone.bottom)
								end,
							}),
						},
					}),
				})),
			},
		})
	)
	local knob
	knob, sticker = Sticker({
		Kind = "card",
		Shape = "round",
		AnchorPoint = CENTRE,
		Size = UDim2.fromOffset(42, 45),
		Position = function()
			return UDim2.new(value(), 23 - 46 * value(), 0.5, 0)
		end,
		ZIndex = 2,
		Children = props.Icon
			and Label.Icon(props.Icon, { Size = 28, AnchorPoint = CENTRE, Position = MIDDLE, ZIndex = 3 }),
	})
	knob.Parent = root
	return root
end

--[[
	Tabs{ Tabs = { { id = "crew", text = "Crew", icon = "paw" }, ... }, Value = Live.Value("crew") }: the chosen one
	is a sticker that slides to its place.
]]
function Buttons.Tabs(props: any): any
	local list, value = props.Tabs, props.Value
	local count = #list
	local function index(): number
		for i, tab in list do
			if tab.id == value() then
				return i
			end
		end
		return 1
	end
	local at = Motion.follow(index, { speed = 3.4, damping = 0.62 })
	local chosen = Sticker({
		Kind = "main",
		Shape = "button",
		Depth = 5,
		Name = "Chosen",
		Size = UDim2.new(1 / count, -6, 1, 0),
		Position = function()
			return UDim2.new((at() - 1) / count, 3, 0, -1)
		end,
		ZIndex = 2,
	})
	local labels = {}
	for i, tab in list do
		local function kind(): string
			return if value() == tab.id then "main" else "well"
		end
		local lead = if tab.icon then 30 else 0
		local alone = tab.text == nil
		labels[i] = Make("TextButton", {
			Name = "Tab_" .. tab.id,
			Size = UDim2.fromScale(1 / count, 1),
			Position = UDim2.fromScale((i - 1) / count, 0),
			ZIndex = 3,
			On = {
				MouseButton1Down = function()
					Env.sound("tab")
					Env.buzz("light")
				end,
				Activated = function()
					value(tab.id)
				end,
			},
			Children = {
				tab.icon and Label.Icon(tab.icon, {
					Size = 30,
					AnchorPoint = Vector2.new(if alone then 0.5 else 0, 0.5),
					Position = if alone then MIDDLE else UDim2.new(0, 8, 0.5, -3),
				}),
				not alone and Label.Text({
					Text = tab.text,
					Style = "body",
					On = kind,
					Align = if tab.icon then "left" else "center",
					Position = UDim2.fromOffset(12 + lead, 0),
					Size = UDim2.new(1, -16 - lead, 1, -5),
				}),
				tab.badge ~= nil and Buttons.Badge({ Value = tab.badge }),
			},
		})
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Tabs",
			BackgroundTransparency = 1,
			Size = props.Size or UDim2.new(1, 0, 0, 48),
			Children = {
				(Sticker({
					Kind = "well",
					Shape = "well",
					Size = UDim2.new(1, 0, 1, -4),
					Position = UDim2.fromOffset(0, 1),
				})),
				chosen,
				labels,
			},
		})
	)
end

Buttons.pressable = pressable
Buttons.dots = dots

return Buttons

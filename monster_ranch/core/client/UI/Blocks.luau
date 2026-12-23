--[[
	Blocks: what holds and shows things.

		Card{ Children }                                    a sheet of the craft; with Do it can be pressed
		Panel{ Title, Icon, Tabs, Tab, Close, Main, Children }   a whole screen (see below)
		Bar{ Value = live 0..1, Ghost = live, Icon, Text }  Ring{ Value = live 0..1, Size, Children }
		Stars{ Value = live, Icon = "star" }                the small tag of a currency or a weight
		Portrait{ Pet = { line, form, coat, rank }, Size }  a pet in a frame, breathing
		Row / Column{ Gap, Children }                       things side by side or below each other
		Field{ Value = Live.Value, Clean = fn?, Start = fn?, Done = fn?, Size }   where one types. It is not seen: whoever makes
		                                                    it shows Value in a Text below it, in the letters of the game
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Buttons = require(script.Parent.Buttons)
local Env = require(script.Parent.Env)
local Label = require(script.Parent.Label)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Skins = require(script.Parent.Skins)
local Sticker = require(script.Parent.Sticker)

local Blocks = {}

local CENTRE = Vector2.new(0.5, 0.5)
local MIDDLE = UDim2.fromScale(0.5, 0.5)

local read = Env.read

local function place(props: any, extra: any): any
	for _, key in { "Position", "AnchorPoint", "LayoutOrder", "ZIndex", "Visible", "Name", "Rotation" } do
		if extra[key] == nil then
			extra[key] = props[key]
		end
	end
	return extra
end

local function line(direction: Enum.FillDirection, props: any): any
	local across = direction == Enum.FillDirection.Horizontal
	local align = props.Align or "center"
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or (if across then "Row" else "Column"),
			BackgroundTransparency = 1,
			Size = props.Size or (if across then UDim2.fromScale(1, 0) else UDim2.fromScale(1, 0)),
			AutomaticSize = props.AutomaticSize
				or (if props.Size then Enum.AutomaticSize.None else Enum.AutomaticSize.Y),
			Children = {
				Make("UIListLayout", {
					FillDirection = direction,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, props.Gap or 10),
					Wraps = props.Wraps == true,
					VerticalAlignment = if across
						then Enum.VerticalAlignment.Center
						elseif align == "bottom" then Enum.VerticalAlignment.Bottom
						elseif align == "middle" then Enum.VerticalAlignment.Center
						else Enum.VerticalAlignment.Top,
					HorizontalAlignment = if align == "left"
						then Enum.HorizontalAlignment.Left
						elseif align == "right" then Enum.HorizontalAlignment.Right
						else Enum.HorizontalAlignment.Center,
				}),
				props.Children,
			},
		})
	)
end

function Blocks.Row(props: any): any
	return line(Enum.FillDirection.Horizontal, props)
end

-- Value holds what is typed, after Clean; what somebody else puts into Value stands in the box too. With Start the box is a
-- name one changes: Value is nil until a finger comes, then Start() is in it; Done(text) hears how it ended.
function Blocks.Field(props: any): any
	local value, clean = props.Value, props.Clean or function(text: string)
		return text
	end
	local box: any
	local typing = props.Start == nil
	box = Make(
		"TextBox",
		place(props, {
			BackgroundTransparency = 1,
			TextTransparency = 1,
			Text = Live.Untrack(function()
				return value() or ""
			end),
			ClearTextOnFocus = false,
			Size = props.Size or UDim2.fromScale(1, 1),
			ZIndex = props.ZIndex or 5,
			On = {
				Focused = function()
					if props.Start then
						typing = true
						box.Text = props.Start()
						value(clean(box.Text))
					end
				end,
				FocusLost = function()
					typing = props.Start == nil
					if props.Done then
						props.Done(clean(box.Text))
					end
				end,
			},
			Changed = {
				Text = function()
					if box and typing then -- not while it is made
						value(clean(box.Text))
					end
				end,
			},
		})
	)
	Make.adopt(box, function()
		local now = value()
		if now ~= nil and now ~= clean(box.Text) then
			box.Text = now
		end
		return nil
	end)
	return box
end

function Blocks.Column(props: any): any
	return line(Enum.FillDirection.Vertical, props)
end

-- Card{ Size, Kind = "card", Pad = 10, Children, Do = fn?, Off, Wants, Badge }
function Blocks.Card(props: any): any
	local pad = props.Pad or 10
	local inner = {
		Make("Frame", {
			Name = "Inside",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(pad, pad),
			Size = UDim2.new(1, -2 * pad, 1, -2 * pad),
			ZIndex = 2,
			Children = props.Children,
		}),
	}
	local over = { props.Badge ~= nil and Buttons.Badge({ Value = props.Badge }) }
	if not props.Do then
		return (
			Sticker(place(props, {
				Name = props.Name or "Card",
				Kind = props.Kind or "card",
				Shape = "card",
				Size = props.Size or UDim2.new(1, 0, 0, 80),
				Children = inner,
				Over = over,
			}))
		)
	end
	return Buttons.pressable(props, function(on, state)
		return Sticker(place(props, {
			Class = "TextButton",
			Name = props.Name or "Card",
			Kind = function()
				return if state.Off() then "off" else read(props.Kind) or "card"
			end,
			Shape = "card",
			Size = props.Size or UDim2.new(1, 0, 0, 80),
			On = on,
			Children = inner,
			Over = over,
		}))
	end)
end

--[[
	Panel: one picture with one job. The title is a label stuck over the upper edge, tabs are ears on the left side,
	the main action pokes out at the bottom right, under the thumb.

		Panel{
			Title = "Team", Icon = "friends",
			Tabs = { { id = "crew", icon = "paw", text = "Crew" }, ... }, Tab = Live.Value("crew"),
			Close = function() ctx.Router:Close() end,       default: closes the open screen
			Main = { UI.Button{...} },                        bottom right, first one in the corner
			Note = UI.Text{...}?,                             bottom left, beside Main
			Scroll = false?,                                  the content scrolls unless this is false
			Size = UDim2, Most = Vector2.new(760, 480),
			Children = {...},
		}
]]
function Blocks.Panel(props: any): any
	local tabs = props.Tabs
	local ear = if tabs then 58 else 0
	local foot = if props.Main or props.Note then 40 else 0
	local top = 48

	local function chosen(): any
		for _, tab in tabs do
			if tab.id == props.Tab() then
				return tab
			end
		end
		return tabs[1]
	end

	local function side(): number
		return Env.Skin().inner or 16
	end
	local content
	if props.Scroll == false then
		content = Make("Frame", {
			Name = "Content",
			BackgroundTransparency = 1,
			Position = function()
				return UDim2.fromOffset(side(), top)
			end,
			Size = function()
				return UDim2.new(1, -2 * side(), 1, -top - 14 - foot)
			end,
			ZIndex = 2,
			Children = props.Children,
		})
	else
		content = Make("ScrollingFrame", {
			Name = "Content",
			Position = function()
				return UDim2.fromOffset(side() - 8, top - 6)
			end,
			Size = function()
				return UDim2.new(1, -2 * side() + 16, 1, -top - 4 - foot)
			end,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
			ScrollBarImageColor3 = function()
				return Env.Skin().tones.main.side
			end,
			ScrollBarImageTransparency = 0.45,
			ZIndex = 2,
			Children = {
				Make("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 10),
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 14),
				}),
				props.Children,
			},
		})
	end

	local titleWidth = Live.Value(120)
	local title = props.Title
		and Sticker({
			Kind = "main",
			Shape = "button",
			Depth = 6,
			Name = "Title",
			Position = UDim2.fromOffset(14, -10),
			Rotation = -2,
			ZIndex = 5,
			Size = function()
				return UDim2.fromOffset(titleWidth(), 50)
			end,
			Children = {
				props.Icon and Label.Icon(props.Icon, {
					Size = 44,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, 20, 0.5, -3),
					Rotation = -8,
					ZIndex = 4,
				}),
				Label.Text({
					Text = function()
						return if tabs and chosen().text then chosen().text else read(props.Title)
					end,
					Style = "title",
					On = "main",
					Align = "left",
					Wrap = false,
					Position = UDim2.fromOffset(if props.Icon then 46 else 18, 2),
					Size = UDim2.fromOffset(0, 40),
					AutomaticSize = Enum.AutomaticSize.X,
					Ref = function(label)
						Label.measure(label, 40, function(width)
							titleWidth(width + (if props.Icon then 66 else 38))
						end)
					end,
				}),
			},
		})

	local ears = {}
	for index, tab in tabs or {} do
		local out = Motion.follow(function()
			return if props.Tab() == tab.id then 1 else 0
		end, { speed = 4, damping = 0.55 })
		ears[index] = Buttons.pressable({
			Sound = "tab",
			Do = function()
				props.Tab(tab.id)
			end,
		}, function(on)
			return Sticker({
				Class = "TextButton",
				Name = "Tab_" .. tab.id,
				Kind = function()
					return if props.Tab() == tab.id then "paper" else "soft"
				end,
				Shape = "button",
				Depth = 5,
				Size = UDim2.fromOffset(82, 54),
				Position = function()
					return UDim2.fromOffset(12 - 12 * out(), 46 + (index - 1) * 59)
				end,
				ZIndex = 0,
				On = on,
				Children = Label.Icon(tab.icon, {
					Size = 38,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, 31, 0.5, 0),
					ZIndex = 3,
				}),
				Over = {
					tab.badge ~= nil
						and Buttons.Badge({ Value = tab.badge, Position = UDim2.fromOffset(12, 8) }),
				},
			})
		end)
	end

	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Panel",
			BackgroundTransparency = 1,
			AnchorPoint = props.AnchorPoint or CENTRE,
			Position = props.Position or MIDDLE,
			Size = props.Size or UDim2.new(1, -36, 1, -34),
			Active = true,
			Children = {
				Make("UISizeConstraint", { MaxSize = props.Most or Vector2.new(760, 480) }),
				ears,
				(Sticker({
					Name = "Sheet",
					Kind = props.Kind or "paper",
					Shape = "panel",
					Position = UDim2.fromOffset(ear, 0),
					Size = UDim2.new(1, -ear, 1, 0),
					ZIndex = 1,
					Children = { content },
					Over = {
						title,
						Buttons.Round({
							Name = "Close",
							Icon = "cross",
							Kind = "bad",
							Tint = Color3.new(1, 1, 1),
							Size = 46,
							AnchorPoint = CENTRE,
							Position = UDim2.new(1, -16, 0, 14),
							ZIndex = 6,
							Sound = "back",
							Do = props.Close or function()
								if Env.kernel then
									Env.kernel.Router:Close()
								end
							end,
						}),
						props.Main and Make("Frame", {
							Name = "Main",
							BackgroundTransparency = 1,
							AnchorPoint = Vector2.new(1, 1),
							Position = UDim2.new(1, -18, 1, 6),
							Size = UDim2.new(1, -36, 0, 66),
							ZIndex = 5,
							Children = {
								Make("UIListLayout", {
									FillDirection = Enum.FillDirection.Horizontal,
									SortOrder = Enum.SortOrder.LayoutOrder,
									HorizontalAlignment = Enum.HorizontalAlignment.Right,
									VerticalAlignment = Enum.VerticalAlignment.Bottom,
									Padding = UDim.new(0, 12),
								}),
								props.Main,
							},
						}),
						props.Note and Make("Frame", {
							Name = "Note",
							BackgroundTransparency = 1,
							AnchorPoint = Vector2.new(0, 1),
							Position = UDim2.new(0, 22, 1, -16),
							Size = UDim2.new(0.5, -20, 0, 36),
							ZIndex = 4,
							Children = props.Note,
						}),
					},
				})),
			},
		})
	)
end

--[[
	Bar{ Value = live 0..1, Ghost = live 0..1?, Kind = "main", Text = ?, Icon = ?, Size }: Ghost is where it would be.
]]
function Blocks.Bar(props: any): any
	local value = Motion.follow(props.Value, { speed = 2.4, damping = 0.6 })
	local kind = props.Kind or "main"
	local tall = props.Tall or 24
	local lead = if props.Icon then tall * 0.7 else 0
	local function fill(name: string, share: () -> number, alpha: number, z: number)
		return Make("Frame", {
			Name = name,
			Position = UDim2.fromOffset(3, 3),
			ClipsDescendants = false,
			Size = function()
				local s = math.clamp(share(), 0, 1)
				return UDim2.new(s, (tall - 6) * (1 - s) - 6 * s, 1, -6)
			end,
			Visible = function()
				return share() > 0.004
			end,
			BackgroundTransparency = alpha,
			ZIndex = z,
			Children = {
				Make("UICorner", {
					CornerRadius = function()
						return if Env.Skin().craft == "film" then UDim.new(0, 3) else UDim.new(0.5, 0)
					end,
				}),
				Make("UIGradient", {
					Rotation = 90,
					Color = function()
						local tone = Env.Skin().tones[read(kind)]
						return Skins.colours(
							0,
							tone.top:Lerp(Color3.new(1, 1, 1), 0.35),
							0.4,
							tone.top,
							1,
							tone.bottom
						)
					end,
				}),
			},
		})
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Bar",
			BackgroundTransparency = 1,
			Size = props.Size or UDim2.new(1, 0, 0, tall),
			Children = {
				(Sticker({
					Kind = "well",
					Shape = "well",
					Position = UDim2.fromOffset(lead, 0),
					Size = UDim2.new(1, -lead, 1, 0),
					Children = {
						props.Ghost and fill("Ghost", function()
							return read(props.Ghost)
						end, 0.62, 1),
						fill("Fill", value, 0, 2),
						props.Text ~= nil and Label.Text({
							Text = props.Text,
							Raw = props.Raw,
							Style = "small",
							On = "sky",
							Size = UDim2.new(1, -12, 1, 0),
							Position = UDim2.fromOffset(6, 0),
							ZIndex = 3,
							Wrap = false,
						}),
					},
				})),
				props.Icon and Label.Icon(props.Icon, {
					Size = tall * 1.7,
					AnchorPoint = CENTRE,
					Position = UDim2.new(0, lead, 0.5, 0),
					ZIndex = 4,
				}),
			},
		})
	)
end

--[[
	Ring{ Value = live 0..1, Size = 64, Thick = 9, Kind = "main", Children }: a round meter, clockwise from the top.
	Three strokes and no rebuilding: the first half is fixed; the second half turns, painted full above one half
	and like the track below it.
]]
function Blocks.Ring(props: any): any
	local size, thick = props.Size or 64, props.Thick or 10
	local value = if props.Direct
		then props.Value
		else Motion.follow(props.Value, { speed = 2.4, damping = 0.8 })
	local HALF = Skins.numbers(0, 0, 0.5, 0, 0.502, 1, 1, 1)
	local function tones(): (Color3, Color3)
		local skin = Env.Skin()
		return skin.tones[read(props.Kind) or "main"].bottom, skin.tones.well.bottom
	end
	local function circle(name: string, colour: any, z: number, gradient: any, extra: number, visible: any?)
		return Make("Frame", {
			Name = name,
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Size = UDim2.new(1, -2 * thick + 2 * extra, 1, -2 * thick + 2 * extra),
			BackgroundTransparency = 1,
			Visible = visible,
			ZIndex = z,
			Children = {
				Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
				Make("UIStroke", {
					Color = colour,
					Thickness = thick - 2 * extra,
					BorderStrokePosition = Enum.BorderStrokePosition.Outer,
					Children = { gradient },
				}),
			},
		})
	end
	local function half(turn: any)
		return Make("UIGradient", { Type = Enum.GradientType.Conical, Transparency = HALF, Rotation = turn })
	end
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Ring",
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Children = {
				circle("Rim", function()
					local skin = Env.Skin()
					return if skin.line > 0 then skin.ink else skin.tones.well.side
				end, 1, nil, 0),
				circle("Track", function()
					return (select(2, tones()))
				end, 2, nil, 2),
				circle(
					"First",
					function()
						return (tones())
					end,
					3,
					half(-90),
					2,
					function()
						return value() > 0.002
					end
				),
				circle(
					"Second",
					function()
						local full, track = tones()
						return if value() >= 0.5 then full else track
					end,
					4,
					half(function()
						local v = math.clamp(value(), 0, 1)
						return -90 + 360 * (if v >= 0.5 then v - 0.5 else v)
					end),
					2,
					function()
						return value() > 0.002
					end
				),
				Make("Frame", {
					Name = "Inside",
					AnchorPoint = CENTRE,
					Position = MIDDLE,
					Size = UDim2.new(1, -2 * thick - 4, 1, -2 * thick - 4),
					BackgroundTransparency = 1,
					ZIndex = 5,
					Children = props.Children,
				}),
			},
		})
	)
end

--[[
	Stars{ Value = live, Icon = "star", Format = Text.stars, Style = "head", Width = 120 }: a small tag whose
	picture is bigger than the tag and hops when the number grows.
]]
function Blocks.Stars(props: any): any
	local tall = props.Tall or 40
	local art = math.floor(tall * 1.25)
	local icon = Label.Icon(props.Icon or "star", {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = CENTRE,
		Position = MIDDLE,
	})
	local hop = Motion.spring(0, 4, 0.3, function(h)
		icon.Position = UDim2.new(0.5, 0, 0.5, -h)
		icon.Rotation = h * 1.5
	end)
	local last = Live.Untrack(function()
		return read(props.Value)
	end)
	Live.Effect(function()
		local now = read(props.Value)
		if now > last then
			hop:Kick(120)
		end
		last = now
	end)
	-- As wide as asked, and wider when the number needs it; in steps, so rolling digits do not make it tremble.
	local style = props.Style or "head"
	local height = math.ceil(Label.Styles[style].size * 1.2)
	local count = Label.Count({
		Value = props.Value,
		Format = props.Format,
		Style = style,
		On = props.Kind or "dark",
		Size = UDim2.fromOffset(0, height),
		AutomaticSize = Enum.AutomaticSize.X,
		Align = "left",
		Position = UDim2.new(0, art * 0.62, 0.5, 1),
		AnchorPoint = Vector2.new(0, 0.5),
	})
	local width = Live.Value(props.Width or 128)
	Label.measure(count, height, function(wide)
		width(math.max(props.Width or 128, math.ceil((wide + art * 1.04 + 16) / 12) * 12))
	end)
	return Make(
		"Frame",
		place(props, {
			Name = props.Name or "Stars",
			BackgroundTransparency = 1,
			Size = function()
				return UDim2.fromOffset(width(), tall + 4)
			end,
			Children = {
				(Sticker({
					Kind = props.Kind or "dark",
					Shape = "tag",
					Position = UDim2.fromOffset(art * 0.42, 0),
					Size = UDim2.new(1, -art * 0.42, 1, 0),
					Children = count,
				})),
				Make("Frame", {
					Name = "Picture",
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(art, art),
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 0, 0.5, -2),
					ZIndex = 3,
					Children = { icon },
				}),
			},
		})
	)
end

-- ─── Pets in frames ─────────────────────────────────────────────────────────────────

-- The pet of core/client/Critters in her own ViewportFrame, which ends her when it goes; false when there is none.
local function pet(parent: any, who: any, shadow: any): boolean
	local critters = Env.kernel and Env.kernel.Core.Critters
	if not critters or not critters.Portrait then
		return false
	end
	local ok, view = pcall(critters.Portrait, who.line, who.form or 1, who)
	if not ok or typeof(view) ~= "Instance" then
		return false
	end
	view.Size = UDim2.fromScale(1, 1)
	Live.Effect(function()
		local dark = read(shadow)
		view.ImageColor3 = if dark then Env.Skin().ink else Color3.new(1, 1, 1)
		view.ImageTransparency = if dark then 0.45 else 0
	end)
	view.Parent = parent
	Live.Cleanup(function()
		view:Destroy()
	end)
	return true
end

--[[
	Portrait{ Pet = { line = "staticat", form = 2, coat = nil } or Live (nil = an empty place), Size = 84, Do = fn?,
	Kind = "card", Shadow = Live?, Text = ?, Badge = ?, Icon = "paw" }: a pet in a frame that breathes.
]]
function Blocks.Portrait(props: any): any
	local size = props.Size or 84
	local breath = Make("Frame", {
		Name = "Breath",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	})
	Live.Effect(function()
		if props.Still or not Env.moving() then
			breath.Size = UDim2.fromScale(1, 1)
			return
		end
		local phase = (props.LayoutOrder or 1) * 0.37
		Motion.run(function()
			local b = math.sin((Env.beat() / 4 + phase) * math.pi * 2) * 0.025
			breath.Size = UDim2.fromScale(1 - b, 1 + b)
			return true
		end)
	end)
	Make.adopt(breath, function()
		local who = read(props.Pet)
		if who and pet(breath, who, props.Shadow) then
			return nil
		end
		return Label.Icon(if who then props.Icon or "paw" else "plus", {
			Size = UDim2.fromScale(0.72, 0.72),
			AnchorPoint = CENTRE,
			Position = MIDDLE,
			Shadow = who == nil or props.Shadow,
		})
	end)
	local card: any = table.clone(props)
	card.Name = props.Name or "Portrait"
	card.Size = UDim2.fromOffset(size, size + 4)
	card.Pad = 5
	card.Kind = props.Kind or "card"
	card.Children = {
		breath,
		props.Text ~= nil and Label.Text({
			Text = props.Text,
			Raw = props.Raw,
			Style = "small",
			On = "sky",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 5),
			Size = UDim2.new(1, 14, 0, 19),
			Wrap = false,
			ZIndex = 5,
		}),
		props.Children,
	}
	return Blocks.Card(card)
end

return Blocks

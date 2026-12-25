--[[
	Choice: what one sets and what stays set.

		Kit.Slide{ Value = Live 0 to 1, Width, Steps = 10, Changed }      a button on a thread: sewn as far as it is
		Kit.Switch{ Value = Live yes or no, Changed }                     a button beside its hole, or through it
		Kit.Pick{ Value = Live id, Width, Rows = { { id, text, raw?, colour? } }, Changed }   patches in a row; the chosen one is sewn
		    on. colour (a Color3 or a function): a dot of it stands there instead of the word, for what needs no reading

	Value is written here. All three work with a finger, a mouse, keys and a pad (A goes on by one step).
]]

local UserInputService = game:GetService("UserInputService")

local Letters = require(script.Parent.Letters) :: any

local CENTRE = Vector2.new(0.5, 0.5)
local HIGH = 44

return function(Kit: any, Live: any, Make: any, Env: any, Motion: any, place: any)
	local Choice = {}

	function Choice.Slide(props: any): any
		local wide, steps = props.Width or 180, props.Steps or 10
		local value = props.Value
		local run = wide - 34 -- of the button
		local root
		local held: InputObject? = nil
		local moved: any = nil

		local function set(share: number)
			share = math.floor(math.clamp(share, 0, 1) * steps + 0.5) / steps
			if math.abs(share - value()) > 0.001 then
				value(share)
				Env.sound("tick", { pitch = 0.8 + share * 0.5 })
				if props.Changed then
					props.Changed(share)
				end
			end
		end
		local function at(x: number)
			local scale = root.AbsoluteSize.X / wide
			set((x - root.AbsolutePosition.X - 17 * scale) / math.max(1, run * scale))
		end
		local function stop()
			held = nil
			if moved then
				moved:Disconnect()
				moved = nil
			end
		end
		Live.Cleanup(stop)
		local far = Motion.follow(function()
			return value()
		end, { speed = 5, damping = 0.6 })

		local art
		root = Make(
			"TextButton",
			place(props, {
				Name = props.Name or "Slide",
				BackgroundTransparency = 1,
				Text = "",
				Size = UDim2.fromOffset(wide, HIGH),
				SelectionImageObject = Env.ClothRing,
				On = {
					InputBegan = function(input: InputObject)
						local kind = input.UserInputType
						if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
							return
						end
						stop()
						held = input
						Env.sound("press")
						at(input.Position.X)
						moved = UserInputService.InputChanged:Connect(function(change: InputObject)
							if
								change == held
								or (
									kind == Enum.UserInputType.MouseButton1
									and change.UserInputType == Enum.UserInputType.MouseMovement
								)
							then
								at(change.Position.X)
							end
						end)
					end,
					InputEnded = function(input: InputObject)
						if input == held then
							stop()
						end
					end,
					Activated = function(input: InputObject?)
						if
							input
							and input.UserInputType ~= Enum.UserInputType.MouseButton1
							and input.UserInputType ~= Enum.UserInputType.Touch
						then
							set(if value() > 0.99 then 0 else value() + 0.2)
						end
					end,
				},
				Children = {
					Kit.Thread({
						Value = function()
							return far()
						end,
						Needle = false,
						Width = run,
						Position = UDim2.fromOffset(17, HIGH / 2 - 8),
						ZIndex = 1,
					}),
				},
			})
		)
		art = Kit.Disc({
			Size = 34,
			Tone = "main",
			AnchorPoint = CENTRE,
			ZIndex = 3,
			Position = function()
				return UDim2.new(0, 17 + math.clamp(far(), -0.03, 1.03) * run, 0.5, 0)
			end,
			Rotation = function()
				return if Env.moving() then (far() - 0.5) * 220 else 0 -- it rolls along
			end,
		})
		art.Parent = root
		return root
	end

	function Choice.Switch(props: any): any
		local value = props.Value
		local far = Motion.follow(function()
			return if value() then 1 else 0
		end, { speed = 5, damping = 0.55 })
		return Kit.Pressable({
			Do = function()
				value(not Env.peek(value))
				if props.Changed then
					props.Changed(Env.peek(value))
				end
			end,
		}, function(on)
			local art = Make("Frame", {
				Name = "Art",
				BackgroundTransparency = 1,
				AnchorPoint = CENTRE,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(72, 38),
				Children = {
					Kit.Patch({
						Tone = "page",
						Round = 15,
						Seed = 6,
						Position = UDim2.fromOffset(2, 4),
						Size = UDim2.fromOffset(68, 30),
						Sewn = false,
					}),
					Kit.Line({ -- the hole
						From = Vector2.new(44, 19),
						To = Vector2.new(62, 19),
						Pitch = 5,
						Sewn = true,
						ZIndex = 2,
					}),
					Kit.Disc({
						Size = 34,
						Tone = function()
							return if value() then "main" else "no"
						end,
						AnchorPoint = CENTRE,
						Position = function()
							return UDim2.new(0, 19 + far() * 34, 0.5, 0)
						end,
						ZIndex = 3,
					}),
				},
			})
			return Make(
				"TextButton",
				place(props, {
					Name = props.Name or "Switch",
					Size = UDim2.fromOffset(72, HIGH),
					Text = "",
					SelectionImageObject = Env.ClothRing,
					On = on,
					Children = { art },
				})
			),
				art
		end)
	end

	function Choice.Pick(props: any): any
		local value, rows = props.Value, props.Rows
		local children = {}
		-- a long word gets more of the row than a short one: { from, wide } of each patch
		local spans = Live.Map(function()
			local room = (props.Width or 320) - 6 * (#rows - 1)
			local want, all = {}, 0
			for index, row in rows do
				want[index] = if row.colour
					then 44
					else Letters.width(Kit.Say({ Text = row.text, Raw = row.raw }), 12) + 28
				all += want[index]
			end
			local list, from = {}, 0
			for index in rows do
				local wide = if all > room
					then math.floor(want[index] * room / all)
					else math.floor(want[index] + (room - all) / #rows)
				list[index] = { from, wide }
				from += wide + 6
			end
			return list
		end)
		for index, row in rows do
			local function wide(): number
				return spans()[index][2]
			end
			local function chosen(): boolean
				return value() == row.id
			end
			children[index] = Kit.Pressable({
				Do = function()
					value(row.id)
					if props.Changed then
						props.Changed(row.id)
					end
				end,
			}, function(on)
				local art = Make("Frame", {
					Name = "Art",
					BackgroundTransparency = 1,
					AnchorPoint = CENTRE,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = function()
						return UDim2.fromOffset(wide(), 36)
					end,
					Children = {
						function()
							return Kit.Patch({
								Tone = if chosen() then "main" else "page",
								Sewn = chosen(),
								Plain = chosen(), -- its word is light: it cannot wait for the cloth
								Round = 9,
								Seed = index,
								Size = UDim2.fromOffset(wide(), 36),
							})
						end,
						if row.colour
							then Make("Frame", {
								Name = "Dot",
								Size = UDim2.fromOffset(22, 22),
								AnchorPoint = CENTRE,
								Position = UDim2.fromScale(0.5, 0.5),
								BackgroundColor3 = row.colour,
								ZIndex = 3,
								Children = {
									Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
									Make("UIStroke", {
										Color = function()
											return Kit.Stuff().page.text
										end,
										Thickness = 2.5,
									}),
								},
							})
							else Kit.Letters({
								Text = row.text,
								Raw = row.raw,
								Tall = 12,
								On = function()
									return if chosen() then "main" else "page"
								end,
								Most = function()
									return wide() - 18
								end,
								AnchorPoint = CENTRE,
								Position = UDim2.fromScale(0.5, 0.5),
								ZIndex = 3,
							}),
					},
				})
				return Make("TextButton", {
					Name = "Pick_" .. row.id,
					Position = function()
						return UDim2.fromOffset(spans()[index][1], 0)
					end,
					Size = function()
						return UDim2.fromOffset(wide(), HIGH)
					end,
					Text = "",
					SelectionImageObject = Env.ClothRing,
					On = on,
					Children = { art },
				}),
					art
			end)
		end
		return Make(
			"Frame",
			place(props, {
				Name = props.Name or "Pick",
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(props.Width or 320, HIGH),
				Children = children,
			})
		)
	end

	return Choice
end

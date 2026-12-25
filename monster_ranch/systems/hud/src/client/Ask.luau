--[[
	Ask: a question on a small sewn page. It stands in for ctx.UI.Ask, which about every system calls, so nobody has to know:
		UI.Ask{ Title, Text?, Icon?, Choices = { { id, text, icon?, kind = "main"|"soft"|? } }, Children? } -> the chosen id or nil
	Yields. Nil: the ribbon, a tap beside the page, B, Backspace, or a fight or a film that begins.
	Children lie on the paper from its upper left corner; a strip of 54 points at y = 74 has room below one line of words.
	Up to four choices. Each button is as wide as its words; what does not fit in one row goes on in a second one.
	A second question waits until the first is answered.

	The names are those of the old one (Ask, Veil, Choice_<id>, Overlay.cancel): B and the specs find it as before.
]]

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local CENTRE = Vector2.new(0.5, 0.5)
local HIGH, GAP, TALL, SMALL = 46, 10, 14, 12
local LEAST, WORDS, EDGE = 330, 440, 14 -- points: the narrowest page, the narrowest one with a line of words, beside it
local ARROWS = {
	[Enum.KeyCode.Left] = true,
	[Enum.KeyCode.Right] = true,
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Down] = true,
}

return function(tools: any): any
	local Kit, Env, Make, Motion, Overlay = tools.Kit, tools.Env, tools.Make, tools.Motion, tools.Overlay
	local Ask = {}
	local open: any = nil -- closes it with an answer
	local waiting: { thread } = {}

	-- The buttons in rows: { { choice, wide }, .., wide = all of it }
	local function rows(choices: { any }, room: number, tall: number): { any }
		local list, row = {}, nil
		for index, choice in choices do
			local lead = if choice.icon and Kit.Has(choice.icon) then HIGH * 0.72 else 0
			local wide = math.ceil(Kit.Wide(Kit.Say({ Text = choice.text }), tall) + 40 + lead)
			wide = math.clamp(wide, 96, room)
			if not row or row.wide + GAP + wide > room then
				row = { wide = -GAP }
				table.insert(list, row)
			end
			row.wide += GAP + wide
			table.insert(row, { choice = choice, wide = wide, first = index == 1 })
		end
		return list
	end

	-- How far down reaches what the asker lays on the paper.
	local function low(children: any): number
		if typeof(children) == "Instance" and children:IsA("GuiObject") then
			return children.Position.Y.Offset + children.Size.Y.Offset
		elseif type(children) == "table" then
			local most = 0
			for _, one in children do
				most = math.max(most, low(one))
			end
			return most
		end
		return if children then 128 else 0
	end

	local function page(q: any, choices: { any }, answer: (any) -> ()): any
		local icon = if q.Icon and Kit.Has(q.Icon) then q.Icon else "question"
		local size = tools.size()
		local most = math.min(540, size.X - EDGE * 2)
		local lines = rows(choices, most - 40, TALL)
		if #lines > 1 then -- a little smaller, when they then stand in one row
			local small = rows(choices, most - 40, SMALL)
			lines = if #small < #lines then small else lines
		end
		local wide = if q.Text then WORDS else LEAST
		for _, row in lines do
			wide = math.max(wide, row.wide + 40)
		end
		wide = math.min(math.max(wide, Kit.Wide(Kit.Say({ Text = q.Title }), 20) + 150), most)
		-- words and what the asker lays on the paper
		local line = wide - 52 - (if q.Children then 72 else 0)
		local words = if q.Text then Kit.Say({ Text = q.Text }) else ""
		local deep = if q.Text
			then math.clamp(math.ceil((utf8.len(words) or #words) * 8.8 / line), 1, 3) * 21
			else 0
		local inner = math.max(62, if q.Text then 55 + deep + 8 else 0, low(q.Children) + 8)
		local high = math.min(inner + #lines * (HIGH + 6) + 14, size.Y - 8)

		local buttons = {}
		for n, row in lines do
			local x = (wide - row.wide) / 2
			for _, one in ipairs(row) do
				local choice = one.choice
				table.insert(
					buttons,
					Kit.Button({
						Name = "Choice_" .. tostring(choice.id),
						Text = choice.text,
						Icon = if choice.icon and Kit.Has(choice.icon) then choice.icon else nil,
						Tone = if (choice.kind or (one.first and not q.Marked and "main")) == "main"
							then "main"
							else "soft",
						Size = HIGH,
						Width = one.wide,
						Do = function()
							answer(choice.id)
						end,
						Position = UDim2.fromOffset(x, high - 14 - (#lines - n + 1) * (HIGH + 6) + 3),
						ZIndex = 6,
					})
				)
				x += one.wide + GAP
			end
		end
		return Kit.Patch({
			Name = "Ask",
			Size = UDim2.fromOffset(wide, high),
			Round = 20,
			Seed = 7,
			Active = true,
			AnchorPoint = CENTRE,
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 10,
			Children = {
				Kit.Icon(icon, {
					Name = "Sign",
					Size = 34,
					On = "page",
					AnchorPoint = CENTRE,
					Position = UDim2.fromOffset(40, 32),
					ZIndex = 3,
				}),
				Kit.Letters({
					Name = "Title",
					Text = q.Title,
					Tall = 20,
					Most = wide - 126 - (if q.Children then 54 else 0),
					On = "page",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromOffset(64, 32),
					ZIndex = 3,
				}),
				if q.Text
					then Kit.Text({
						Name = "Words",
						Text = q.Text,
						Style = "small",
						Align = "left",
						Top = true,
						Position = UDim2.fromOffset(26, 55),
						Size = UDim2.fromOffset(line, deep),
						ZIndex = 3,
					})
					else nil,
				Make("Frame", {
					Name = "Paper",
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(wide - 56, inner), -- left of the ribbon
					ZIndex = 4,
					Children = q.Children,
				}),
				buttons,
				Kit.Ribbon({
					Do = function()
						answer(nil)
					end,
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(1, -36, 0, -8),
					ZIndex = 9,
				}),
			},
		})
	end

	function Ask.Open(): boolean
		return open ~= nil
	end

	function Ask.Cancel()
		if open then
			open(nil)
		end
	end

	function Ask.Ask(q: any): any
		assert(
			not tools.Live.IsOwned(),
			"UI.Ask waits for an answer: call it from a handler, not while building"
		)
		local thread = coroutine.running()
		while open do
			table.insert(waiting, thread)
			coroutine.yield()
		end
		local choices = table.clone(q.Choices or { { id = true, text = "OK", kind = "main" } })
		assert(#choices <= 4, "UI.Ask: four choices at most")
		q = table.clone(q)
		for _, one in choices do -- one is chosen already ("Who may come in?"): then the first is no better than the others
			q.Marked = q.Marked or one.kind == "main"
		end
		local layer, before = Env.Layer.Top, GuiService.SelectedObject
		local destroy, frame, veil, keys
		local done = false

		local function finish(id: any)
			if done then
				return
			end
			done = true
			open = nil
			if keys then
				keys:Disconnect()
			end
			Env.sound("close")
			destroy()
			GuiService.SelectedObject = if before and before.Parent then before else nil
			local after = table.remove(waiting, 1)
			if after then
				task.defer(after)
			end
			task.spawn(thread, id)
		end
		open = finish
		Overlay.cancel = function()
			finish(nil)
		end

		local ok, err = xpcall(function()
			destroy = Make.mount(layer, function()
				veil = Make("TextButton", {
					Name = "Veil",
					Text = "",
					AutoButtonColor = false,
					Size = UDim2.fromScale(1.4, 1.6),
					AnchorPoint = CENTRE,
					Position = UDim2.fromScale(0.5, 0.5),
					Selectable = false,
					BackgroundColor3 = Color3.fromRGB(28, 16, 40),
					BackgroundTransparency = 0.55,
					ZIndex = 9,
					On = {
						Activated = function()
							finish(nil)
						end,
					},
				})
				frame = page(q, choices, finish)
				frame.SelectionGroup = true
				for _, side in { "Up", "Down", "Left", "Right" } do
					frame["SelectionBehavior" .. side] = Enum.SelectionBehavior.Stop
				end
				local scale = Make("UIScale", { Parent = frame })
				if not Env.calm() then
					Motion.spring(0.6, 3.4, 0.55, function(p)
						scale.Scale = math.max(0.01, p)
					end):To(1)
				end
				return { veil, frame }
			end)
		end, debug.traceback)
		if not ok then -- a question nobody can see must not hold up the next one
			open = nil
			local after = table.remove(waiting, 1)
			if after then
				task.defer(after)
			end
			error(err, 0)
		end
		Env.sound("open")

		local function choose()
			local first = frame:FindFirstChild("Choice_" .. tostring(choices[1].id), true)
			for _, one in choices do
				if one.kind == "main" then
					first = frame:FindFirstChild("Choice_" .. tostring(one.id), true)
				end
			end
			GuiService.SelectedObject = first
		end
		if Env.Pad() then
			choose()
		else
			keys = UserInputService.InputBegan:Connect(function(input: InputObject)
				local at = GuiService.SelectedObject
				if ARROWS[input.KeyCode] and not (at and at:IsDescendantOf(frame)) then
					choose()
				end
			end)
		end
		return coroutine.yield()
	end

	return Ask
end

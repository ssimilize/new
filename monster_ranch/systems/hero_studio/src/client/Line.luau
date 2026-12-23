--[[
	Line: a clothes line. Things hang on ropes by a peg and swing when the line is pulled; two or three ropes, one finger.
	Only what is seen exists, so a hundred hats cost as much as eight.

		Line({ UI, Items = live list, Key = fn(item), Cell = Vector2 or live, Rows = live number, Height = live number, Width = live number,
		       Build = fn(item, kick, cell) -> GuiObject,     what hangs there; it ends when it leaves the screen
		       Peg = fn(item) -> Color3 or Live, Name, Rope = Color3, Again = live anything: from the beginning when it changes })
]]

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local PEG = 8 -- pixels a thing hangs below its rope
local AHEAD = 40

return function(props: any): any
	local UI = props.UI
	local Make, Motion = UI.Make, UI.Motion
	local size = if typeof(props.Cell) == "Vector2"
		then function()
			return props.Cell
		end
		else props.Cell
	local cell = Vector2.new(78, 92)
	local items, rows, width = props.Items, props.Rows, props.Width
	local cells: { [any]: any } = {}
	local swing, pull, last, lean = 0, 0, 0, 0
	local scroller: any
	local sleeping = true

	local function hang(entry: any)
		-- Around the peg: a frame turns about its middle, so the middle goes round too.
		local angle = math.rad(lean * entry.loose + entry.kick)
		local half = cell.Y / 2
		entry.holder.Rotation = math.deg(angle)
		entry.holder.Position = UDim2.fromOffset(
			entry.x + cell.X / 2 - math.sin(angle) * half,
			entry.y + PEG + math.cos(angle) * half
		)
	end

	local function swinging(dt: number): boolean
		pull += (-swing * 130 - pull * 5.5) * dt
		swing += pull * dt
		lean = math.clamp(swing, -16, 16)
		local moving = math.abs(swing) + math.abs(pull) > 0.15
		for _, entry in cells do
			if entry.kick ~= 0 or entry.speed ~= 0 then
				entry.speed += (-entry.kick * 160 - entry.speed * 6) * dt
				entry.kick += entry.speed * dt
				if math.abs(entry.kick) + math.abs(entry.speed) * 0.1 < 0.1 then
					entry.kick, entry.speed = 0, 0
				else
					moving = true
				end
			end
			hang(entry)
		end
		sleeping = not moving
		return moving
	end
	local function wake()
		if sleeping then
			sleeping = false
			Motion.run(swinging)
		end
	end

	local function fill()
		local list, across = items(), rows()
		if size() ~= cell then -- all of them again, larger or smaller
			cell = size()
			for key, entry in cells do
				entry.stop()
				cells[key] = nil
			end
		end
		local left = scroller.CanvasPosition.X - AHEAD
		local right = scroller.CanvasPosition.X + width() + AHEAD
		local seen = {}
		for index, item in list do
			local column = (index - 1) // across
			local row = (index - 1) % across
			local x = column * cell.X
			if x + cell.X < left or x > right then
				continue
			end
			local key = props.Key(item)
			seen[key] = true
			local entry = cells[key]
			if not entry then
				entry = { kick = 0, speed = 0, loose = 0.75 + (index * 37 % 10) / 18 }
				cells[key] = entry
				entry.stop = UI.Mount(scroller, function()
					entry.holder = Make("Frame", {
						Name = "Hangs",
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Size = UDim2.fromOffset(cell.X, cell.Y),
						Children = {
							props.Build(item, function(speed: number)
								entry.speed = speed
								wake()
							end, cell),
							Make("Frame", {
								Name = "Peg",
								Size = UDim2.fromOffset(9, 20),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromOffset(cell.X / 2, 0),
								BackgroundColor3 = props.Peg(item),
								ZIndex = 6,
								Children = {
									Make("UICorner", { CornerRadius = UDim.new(0, 4) }),
									Make("UIStroke", { Color = UI.Colours().ink, Thickness = 2 }),
								},
							}),
						},
					})
					return entry.holder
				end)
			end
			entry.x, entry.y = x, row * (props.Height() / across)
			hang(entry)
		end
		for key, entry in cells do
			if not seen[key] then
				entry.stop()
				cells[key] = nil
			end
		end
	end

	Live.Cleanup(function()
		for _, entry in cells do
			entry.stop()
		end
		table.clear(cells)
	end)

	local ropes = Make("Frame", {
		Name = "Ropes",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Children = function()
			local list = {}
			for row = 0, rows() - 1 do
				list[row + 1] = Make("Frame", {
					Name = "Rope",
					Size = UDim2.new(1, 12, 0, 5),
					Position = UDim2.fromOffset(-6, row * (props.Height() / rows()) + PEG - 4),
					BackgroundColor3 = props.Rope,
					Children = {
						Make("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
						Make("UIStroke", { Color = UI.Colours().ink, Thickness = 2 }),
					},
				})
			end
			return list
		end,
	})
	scroller = Make("ScrollingFrame", {
		Name = props.Name or "Line",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
		ScrollingDirection = Enum.ScrollingDirection.X,
		ScrollBarThickness = 0,
		ClipsDescendants = true,
	})
	Motion.watch(function()
		return props.Again and props.Again()
	end, function()
		scroller.CanvasPosition = Vector2.zero
		last = 0
		pull += 90
		wake()
	end)
	Motion.watch(function()
		items()
		rows()
		width()
		props.Height()
		size()
	end, function()
		fill()
		scroller.CanvasSize = UDim2.fromOffset(math.ceil(#items() / rows()) * cell.X, 0)
	end)
	scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		local x = scroller.CanvasPosition.X
		pull += math.clamp((x - last) * 3.2, -60, 60)
		last = x
		fill()
		wake()
	end)
	return Make("Frame", {
		Name = "Washing",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Children = { ropes, scroller },
	})
end

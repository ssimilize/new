-- All icons, big and at 24 pixels, in three crafts.      python tools/shot.py ui_icons --size 1136x640
return function(s)
	local UI = s.Core.UI
	UI.Hud:Mode("off")
	local names = {}
	for name in UI.Icons do
		table.insert(names, name)
	end
	table.sort(names)
	for _, world in { "toon", "film", "moon" } do
		UI.Skin(world)
		local stop = UI.Mount(s.kernel.Router.Layer, function()
			local children = {}
			for index, name in names do
				local column, row = (index - 1) % 11, (index - 1) // 11
				local x, y = 14 + column * 77, 12 + row * 94
				table.insert(children, UI.Icon(name, { Size = 50, Position = UDim2.fromOffset(x, y) }))
				table.insert(
					children,
					UI.Icon(name, { Size = 24, Position = UDim2.fromOffset(x + 48, y + 26) })
				)
				table.insert(
					children,
					UI.Text({
						Text = name,
						Raw = true,
						Style = "small",
						Align = "left",
						Position = UDim2.fromOffset(x, y + 54),
						Size = UDim2.fromOffset(76, 20),
					})
				)
			end
			return UI.Make("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = function()
					return UI.Colours().paper
				end,
				Children = children,
			})
		end)
		s:Step(0.6)
		s:Shot(world)
		stop()
	end
end

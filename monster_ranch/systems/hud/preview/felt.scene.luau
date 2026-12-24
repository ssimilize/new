-- Every monster in felt, all forms, with its glass eyes: python labs/hud/dry.py felt --size 1280x960 --strip 0
return function(s)
	s:Play({ systems = {}, clients = { "hud" } }, function(c, _h, _player)
		local Kit = c.kernel:Get("Hud").Kit
		local UI = s.Core.UI
		Kit.Loom.Share = 5
		local lines = {}
		for _, module in game:GetService("ReplicatedStorage").Systems.Hud.Outlines:GetChildren() do
			table.insert(lines, module.Name)
		end
		table.sort(lines)
		UI.Skin("toon")
		UI.Mount(s.gui, function()
			local all = {}
			for i, line in lines do
				for form = 1, 4 do
					local at = (i - 1) * 4 + form - 1
					all[at + 1] = Kit.Outline({
						Line = line,
						Form = form,
						Size = 78,
						State = "thread",
						Position = UDim2.fromOffset(6 + (at % 16) * 79, 6 + (at // 16) * 94),
					})
				end
			end
			return UI.Make("ScreenGui", {
				DisplayOrder = 80,
				Children = {
					UI.Make("Frame", {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.fromRGB(112, 168, 120),
						Children = all,
					}),
				},
			})
		end)
		s:Step(6)
		s:Shot("felt")
	end)
end

-- One press of the big button, frame by frame, in the craft that wobbles most.
--   python tools/shot.py ui_press --size 300x200 --strip 9
return function(s)
	local UI = s.Core.UI
	UI.Hud:Mode("off")
	for _, world in { "toon", "jelly", "clay" } do
		UI.Skin(world)
		local stop = UI.Mount(s.kernel.Router.Layer, function()
			return UI.Make("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = s.Content.Worlds.ById[world].sky.horizon,
				Children = {
					UI.Thumb({
						Name = "Big",
						Icon = "jump",
						Text = "Jump",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}),
				},
			})
		end)
		s:Step(0.5)
		s:Shot("rest")
		local button = s.kernel.Router.Layer:FindFirstChild("Big", true)
		UI.Press(button, true)
		s:Shot("same frame")
		s:Step(1 / 30)
		s:Shot("held")
		UI.Press(button, false)
		for index = 1, 6 do
			s:Step(1 / 24)
			s:Shot("+" .. index * 42 .. " ms")
		end
		stop()
	end
end

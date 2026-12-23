-- Critters.Portrait of all 36 lines, each in a square card: adult, then baby, teen and mega.
return function(s)
	s:Camera(CFrame.lookAt(Vector3.new(0, 8, 24), Vector3.new(0, 6, 0)), 60)
	local Instance = s.c.Instance
	local names = { "baby", "teen", "adult", "mega" }
	for _, form in { 3, 1, 2, 4 } do
		local gui = Instance.new("ScreenGui")
		gui.Name = "Portraits"
		gui.IgnoreGuiInset = true
		gui.Parent = s.c.playerGui
		for i, row in s.Content.Lines.List do
			local card = Instance.new("Frame")
			card.Size = UDim2.new(1 / 9, -4, 1 / 4, -4)
			card.Position = UDim2.new((i - 1) % 9 / 9, 2, (i - 1) // 9 / 4, 2)
			card.BackgroundColor3 = Color3.fromRGB(255, 244, 226)
			card.BorderSizePixel = 0
			card.Parent = gui
			local view = s.Core.Critters.Portrait(row.id, form)
			view.Parent = card
		end
		s:Step(1)
		s:Shot(names[form])
		gui:Destroy()
	end
end

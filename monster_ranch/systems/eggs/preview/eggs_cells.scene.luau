-- Ten clouds, ten coats: from the back of the flyer, and one that fills.  python tools/shot.py eggs_cells --size 1136x640 --strip 2
return function(s)
	local Eggs
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c)
		Eggs = c.kernel:Get("Eggs")
		c.kernel.Core.UI.Hud:Mode("off")
	end)
	local COATS =
		{ "thunder", "frost", "rainbow", "golden", "shadow", "candy", "comet", "aurora", "ember", "prism" }
	local names = { "toon/egg" }
	for _, coat in COATS do
		table.insert(names, "toon/cloud_" .. coat)
	end
	s.Core.World.Kit:Ready(names, 60)
	local UP = CFrame.new(0, 500, 0)
	s:Camera(UP * CFrame.new(0, 0, 46), 50)
	local cells = {}
	for index, coat in COATS do
		local cell = Eggs:Cell(coat, 5)
		cell:Place(UP * CFrame.new(((index - 1) % 5 - 2) * 14.5, if index > 5 then -8 else 7.5, 0))
		cells[index] = cell
	end
	s:Step(0.6)
	s:Shot("not filled")
	for step = 1, 30 do
		for _, cell in cells do
			cell:Fill(step / 48)
		end
		s:Step(1 / 30)
	end
	s:Shot("five of eight")
	for index, cell in cells do
		if index ~= 2 then
			cell:Destroy()
		end
	end
	s:Camera(UP * CFrame.new(-14.5, 7.5, 22) * CFrame.Angles(0.1, 0.1, 0), 60)
	for step = 31, 48 do
		cells[2]:Fill(step / 48)
		s:Step(1 / 30)
	end
	s:Step(0.12)
	s:Shot("full")
	s:Step(0.2)
	s:Shot("into the egg")
end

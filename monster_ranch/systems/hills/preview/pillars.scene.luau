-- The light over a woken Hill in the colour of the weather that comes after it: her first gong, Uncle Floe's, Burble's, Aunt Pancake's.
-- python tools/shot.py hills/pillars --strip 1 --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = { "hills" } })
	local Client = game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hills
	local Pillar = require(Client.Pillar)
	local list = {}
	for i, coat in { false, "aurora", "candy", "comet" } do
		list[i] = Pillar.new(s.workspace, coat or nil)
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 30, 900), Vector3.new(0, 250, 0)), 60)
	for _ = 1, 90 do
		for i, pillar in list do
			pillar:Step(Vector3.new((i - 2.5) * 300, 0, 0), 1, { mood = "run", size = 3 })
		end
	end
	s:Step(1 / 60)
	s:Shot("gold for the first, then: northern lights, candy, comet")
end

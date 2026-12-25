-- How the large things call her, each when it is there: letters before her eye, lights in the sky over Toon Meadow. One picture each.
--   python tools/shot.py caps/calls --strip 3 --size 568x320
return function(s)
	local c = s:Play({ systems = {}, clients = { "big", "land", "folk", "caps" } })
	local game, workspace = s.game, s.workspace
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local storage = game:GetService("ReplicatedStorage")
	local Opening = c:require(storage.Content.Opening)
	local Calls = c:require(storage.Systems.Caps.Calls)
	local Land, Kit = c.kernel:Get("Land"), c.kernel.Core.World.Kit
	Land:Ask(17.5, "clear")
	s:PaintedSky()
	local Far = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	for tx = -1, 1 do
		for tz = -2, 2 do
			Far.tile(tx * 256, tz * 256, 256, 16).Parent = workspace
		end
	end
	-- As she looks in the game, a little downward; behind her the dog.
	local eye = Vector3.new(0, Land:Height(0, -330) + 16, -330)
	s:Camera(CFrame.lookAt(eye, Vector3.new(0, eye.Y - 26.8, -430)), 64) -- 15 degrees down, as Mount's Config has it
	for _, id in Opening.Calls do
		local call = Calls.of(id)
		Kit:Ready(Calls.names(call), 20)
		c.kernel.Store:ApplyPatches({ { "profile.Caps.call", { id = id, day = 5, x = 30, z = -1000 } } })
		s:Step(5.2, 1 / 10) -- first the cap has its moment
		if call.way == "letter" and call.wrap then
			s:Step(1.6, 1 / 20)
			if id == "shops" then
				s:Shot("a letter comes")
			end
			s:Step(2.4, 1 / 20)
		else
			s:Step(4.4, 1 / 20)
		end
		s:Shot(id)
		c.kernel.Store:ApplyPatches({ { "profile.Caps.call", false } })
		s:Step(10, 1 / 5)
	end
end

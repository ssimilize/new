-- The forecast on the ranch: from the pad, close, a cloud that was touched, the sun.
--   python tools/shot.py eggs_forecast --strip 3 --size 1136x640
return function(s)
	local client, Eggs
	local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)
	local plot = require(game:GetService("ReplicatedStorage").Content.Sky).plot(1)
	s:Play({ systems = { "eggs", "pets", "worlds" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		Eggs = c.kernel:Get("Eggs")
		h:Section(player, "Worlds").open = 7
		h.kernel.State:Dirty(player, { "profile", "Worlds", "open" })
		h.kernel.State:FlushAll()
		c:Advance(0.3)
	end)
	local names = { "toon/forecast", "toon/forecast_coil", "toon/forecast_sun", "toon/cradle" }
	for _, coat in require(game:GetService("ReplicatedStorage").Content.Coats).List do
		table.insert(names, "toon/cloud_" .. coat.id)
	end
	s.Core.World.Kit:Ready(names, 60)
	client.kernel.Core.UI.Hud:Mode("off")
	local at = Vector3.new(33, 0, 19)
	local lookAt = client.globals.CFrame.lookAt
	local function look(from: Vector3, to: Vector3, fov: number)
		s:Camera(plot * lookAt(from, to), fov)
	end
	look(Ranch.PAD + Vector3.new(3, 8, -14), at + Vector3.new(-3, 3, 0), 60)
	s:Step(1.5)
	s:Shot("from the pad")
	look(at + Vector3.new(-1, 6.5, -13), at + Vector3.new(0, 5, 0), 55)
	s:Step(0.8)
	s:Shot("close")
	Eggs.Forecast():Poke(2)
	s:Step(0.12)
	s:Shot("poked")
	s:Step(0.2)
	s:Shot("poked 0.3 s")
	Eggs.Forecast():Ahead()
	s:Step(0.15)
	s:Shot("the sun")
	Eggs.Forecast():Ahead()
	s:Step(1)
	s:Shot("two skies ahead")
end

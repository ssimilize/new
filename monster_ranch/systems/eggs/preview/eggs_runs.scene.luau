-- Ten coats run over ten newborns.  python tools/shot.py eggs_runs --strip 2 --size 1136x640
return function(s)
	local film, client
	s:Play({ systems = { "pets", "worlds", "eggs" }, clients = { "eggs" } }, function(c, h, player)
		client = c
		film = c.kernel:Get("Eggs").Preview(s, c, h, player, {})
		c.kernel.Core.UI.Hud:Mode("off")
	end)
	local COATS =
		{ "thunder", "frost", "rainbow", "golden", "shadow", "candy", "comet", "aurora", "ember", "prism" }
	local plot = film.Plot
	local CFrame, V = client.globals.CFrame, Vector3.new
	local bodies = {}
	for index, _ in COATS do
		local body = client.kernel.Core.Critters.New({ line = "bubblin", kg = 20, own = true, still = true })
		local at = plot * CFrame.new(((index - 1) % 5 - 2) * 3.4, 0, if index > 5 then -3 else 3)
		body:Place(at)
		bodies[index] = body
	end
	s:Camera(plot * CFrame.lookAt(V(0, 7.5, -15), V(0, 0.6, 0)), 50)
	s:Step(0.6)
	local runs = {}
	for index, coat in COATS do
		runs[index] = film.Run(bodies[index], coat)
	end
	local labels = { [4] = "0.27", [7] = "0.47", [10] = "0.67", [13] = "0.87", [17] = "1.13", [26] = "worn" }
	for step = 1, 26 do
		for index, run in runs do
			if run and not run:Step(1 / 15) then
				runs[index] = false
			end
		end
		s:Step(1 / 15)
		if labels[step] then
			s:Shot(labels[step])
		end
	end
end

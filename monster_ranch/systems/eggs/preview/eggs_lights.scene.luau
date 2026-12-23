-- Next door somebody rare hatches: a light over that ranch.  python tools/shot.py eggs_lights --strip 2 --size 1136x640
return function(s)
	local film, client
	s:Play(
		{ systems = { "pets", "worlds", "eggs" }, clients = { "eggs", "worlds", "world_toon" } },
		function(c, h, player)
			client = c
			film = c.kernel:Get("Eggs").Preview(s, c, h, player, {})
		end
	)
	s:Step(1)
	local lights = client.kernel:Get("Eggs").Lights()
	local function plots(more: any)
		local function row(user: number, name: string, pets: any)
			return { user = user, name = name, pets = pets }
		end
		local two, three = { bubblin = { twins = 0 } }, { bubblin = { twins = 0 } }
		if more then
			two.brassling, three.dawnling = { twins = 0 }, { twins = 0 }
		end
		return { p2 = row(2, "Mia", two), p3 = row(3, "Leo", three) }
	end
	lights:_read(plots(false))
	lights:_read(plots(true))
	local Sky = require(game:GetService("ReplicatedStorage").Content.Sky)
	local lookAt = client.globals.CFrame.lookAt
	local from = (film.Plot * client.globals.CFrame.new(0, 9, -30)).Position
	local to = Sky.plot(2).Position:Lerp(Sky.plot(3).Position, 0.5)
	s:Camera(lookAt(from, to + Vector3.new(0, 30, 0)), 70)
	s:Step(4.6)
	s:Shot("up")
	s:Step(0.8)
	s:Shot("blue and gold")
	s:Step(4.8)
	s:Shot("the blue one goes")
end

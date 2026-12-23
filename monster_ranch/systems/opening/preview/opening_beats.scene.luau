-- The steps after the first minute: the second pet asks for the seat, a pet shows the empty place, the jelly rain.
return function(s)
	local Laws, Ranch, Sky = s.Content.Laws, s.Content.Ranch, s.Content.Sky
	local function play(options): any
		local c = s:Play({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" },
			clients = { "pets", "eggs", "flight", "seesaw", "ranch", "opening" },
			startTime = 86400 * 20000 + 3600,
			save = function(h, player)
				local Pets = h:System("Pets")
				local save = h:Section(player, "Pets")
				for _, row in options.pets do
					Pets:Welcome(player, row[1])
					save.pets[row[1]].eaten = Laws.eatenFor(row[2])
				end
				save.team, save.jar =
					{ jump = { options.pets[1][1] }, fly = options.fly or {} }, options.jar or 0
				h:Section(player, "Worlds").open = options.open or 1
				h:Section(player, "Flight").last = 100
				local opening = h:Section(player, "Opening")
				opening.thrown, opening.done, opening.seen = true, true, options.seen or {}
			end,
		})
		local pad = Sky.plot(1) * CFrame.new(Ranch.PAD + Vector3.new(0, 3, 0))
		c.character:PivotTo(pad)
		s:Step(0.3)
		s:Avatar(pad * CFrame.lookAt(Vector3.new(0, -3, 0), Vector3.new(-28, -3, -30)))
		return c
	end
	play({ pets = { { "staticat", 40 }, { "budling", 20 } } })
	s:Step(2.2)
	s:Shot("the second pet runs")
	s:Step(4)
	s:Shot("she asks for the seat")
	play({
		pets = { { "staticat", 60 }, { "budling", 20 }, { "cometkit", 30 } },
		fly = { "budling" },
		jar = 320,
		open = 2,
		seen = { friend = true, jelly = true },
	})
	s:Step(4.4)
	s:Shot("a place for one more")
	play({
		pets = { { "staticat", 90 }, { "budling", 20 } },
		fly = { "budling" },
		open = 2,
		seen = { friend = true },
	})
	s:Step(5)
	s:Shot("jelly rain")
end

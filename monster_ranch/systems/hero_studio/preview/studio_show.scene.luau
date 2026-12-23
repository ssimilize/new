-- The stage on the plaza: a hero turns in the light, somebody gives a heart, and then the awakening.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroStudio
	local Look = require(shared.Look)
	local star = Look.first(2)
	star.wear.wings, star.wear.awakening, star.wear.pose = "starfeather", "starstorm", "star"
	local players = {}
	local c, h = s:Play({
		systems = {
			"pets",
			"worlds",
			"eggs",
			"flight",
			"seesaw",
			"ranch",
			"decor",
			"together",
			"hero_studio",
		},
		clients = { "pets", "flight", "seesaw", "ranch", "worlds", "world_toon", "together", "hero_studio" },
		startTime = 1798891200 - 600,
	}, function(_, h, player)
		players = { player, h:Join() }
		for _, p in players do
			h:System("Pets"):Welcome(p, "staticat")
		end
	end)
	local Spots = c:require(s.game:GetService("ReplicatedStorage").Systems.HeroStudio.Spots)
	local CFrame, Vector3 = c.globals.CFrame, c.globals.Vector3
	local own = h:Section(players[1], "HeroStudio")
	for slot, id in star.wear do
		own.owned[slot .. "/" .. id] = true
	end
	own.first = true
	local at = Spots.STAGE * CFrame.new(0, 0, 11)
	c.character:PivotTo(at * CFrame.new(3, 3, 0))
	h:Call(players[1], "HeroStudio.Save", { outfit = 1, code = Look.code(star) })
	h:Call(players[1], "HeroStudio.Show", { on = true })
	s:Camera(CFrame.lookAt(Spots.STAGE * Vector3.new(4, 6, 17), Spots.STAGE * Vector3.new(0, 3.4, 0)), 50)
	s:Step(1.6)
	s:Shot("in the light")
	h:Call(players[2], "HeroStudio.Love", { user = players[1].UserId })
	s:Step(0.5)
	s:Shot("a heart")
	s:Camera(CFrame.lookAt(Spots.STAGE * Vector3.new(22, 14, 46), Spots.STAGE * Vector3.new(0, 5, 0)), 60)
	s:Step(0.3)
	s:Shot("on the plaza")
end

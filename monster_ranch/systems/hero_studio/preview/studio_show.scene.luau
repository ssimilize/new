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
	local Room = c:require(c.kernel:Get("HeroStudio").Portrait.Parent.Room)
	local view = { Vector3.new(7, 7, 27), Vector3.new(0, 5.4, 0), 50 }
	c.world:Run(function()
		c.kernel.Core.Stage.Camera:Take({
			name = "Preview",
			priority = 99,
			blend = 0,
			step = function()
				return CFrame.lookAt(Spots.STAGE * view[1], Spots.STAGE * view[2]), view[3]
			end,
		})
	end)
	for _ = 1, 80 do
		s:Step(0.1)
		local ready = false
		c.world:Run(function()
			ready = Room.ready(c.kernel:Get("HeroStudio").Context)
		end)
		if ready then
			break
		end
	end
	s:Step(0.6)
	s:Shot("in the light")
	h:Call(players[2], "HeroStudio.Love", { user = players[1].UserId })
	s:Step(0.6)
	s:Shot("a heart")
	view[1], view[2], view[3] = Vector3.new(30, 17, 62), Vector3.new(4, 7, 0), 55
	s:Step(0.4)
	s:Shot("on the plaza")
end

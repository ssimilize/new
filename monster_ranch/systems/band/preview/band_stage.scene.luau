-- The stage of the band: empty and inviting, pets hop up, a lullaby, wild, the bloom.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.Band
	local Cast, Spots = require(shared.Cast), require(shared.Spots)
	local players = {}
	local c, h = s:Play({
		systems = Cast.SYSTEMS,
		clients = { "pets", "flight", "seesaw", "ranch", "worlds", "world_toon", "together", "band" },
		startTime = 1798891200 + 60,
	}, function(c, h, player)
		players[1] = player
		players[2] = h:Join()
		for index, p in players do
			Cast.fill(h, p, index, s.Content.Laws)
		end
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local parts = c.kernel:Get("Band"):_parts()
	local function stand(z: number)
		c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, z))
	end
	stand(38)
	s:Avatar(Spots.STAGE * CFrame.new(3, 0, 36))
	s:Camera(CFrame.lookAt(Spots.STAGE * Vector3.new(-12, 12, 46), Spots.STAGE * Vector3.new(0, 7, 0)), 56)
	s:Step(1.5)
	s:Shot("empty")
	for index, line in Cast.LINES[1] do
		if index <= 6 then
			h:Call(players[1], "Band.Sit", { line = line })
		end
		if index == 5 then
			s:Step(0.55)
			s:Shot("they come")
		end
		h:Advance(0.6)
	end
	for _, line in Cast.LINES[2] do
		h:Call(players[2], "Band.Sit", { line = line })
	end
	s:Step(3)
	s:Shot("eight")
	c.world:Run(function()
		parts.lead:Begin()
	end)
	s:Step(1.6)
	s:Shot("conduct")
	c.world:Run(function()
		parts.lead:_put(10)
	end)
	s:Step(1.2)
	for _ = 1, 8 do
		local beat = c.kernel.Core.Stage.Beat()
		s:Step((math.ceil(beat) - beat) / 2 + 0.005)
		c.world:Run(function()
			parts.lead:_tap()
		end)
		s:Step(0.06)
	end
	s:Step(0.2)
	s:Shot("wild")
	s:Step(0.35)
	s:Shot("bloom")
	s:Step(0.7)
	s:Shot("and on")
end

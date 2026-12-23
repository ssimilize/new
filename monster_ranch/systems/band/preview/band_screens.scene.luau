-- The screen of the band, and what a conductor sees, on a phone.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.Band
	local Cast, Spots = require(shared.Cast), require(shared.Spots)
	local player
	local c, h = s:Play({
		systems = Cast.SYSTEMS,
		clients = { "pets", "flight", "ranch", "together", "band" },
		startTime = 1798891200 + 60,
	}, function(c, h, one)
		player = one
		Cast.fill(h, one, 1, s.Content.Laws)
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local Band = c.kernel:Get("Band")
	for index, line in Cast.LINES[1] do
		if index <= 5 then
			h:Call(player, "Band.Sit", { line = line })
		end
		h:Advance(0.6)
	end
	c.character:PivotTo(Spots.STAGE * CFrame.new(0, 3, 34))
	c:Open("Band.Stage")
	Band.Chosen("tune")
	s:Step(1.5)
	s:Shot("stage")
	Band.Tab("songs")
	s:Step(0.7)
	s:Shot("songs")
	local tape = { song = "jelly", way = string.rep("50", 32), seats = {} }
	for part, seat in h.kernel.State:GlobalRoot("Band").seats do
		tape.seats[part] = { line = seat.line, kg = seat.kg }
	end
	h:Section(player, "Band").tape = tape
	h.kernel.State:Dirty(player, { "profile", "Band", "tape" })
	h:Advance(0.3)
	Band.Tab("tape")
	s:Step(0.7)
	s:Shot("recording")
	c.world:Run(function()
		Band:_parts().lead:Begin()
	end)
	s:Step(2)
	c.world:Run(function()
		Band:_parts().lead:_put(8)
		Band:_parts().lead.Row(5)
		Band:_parts().lead:Record()
	end)
	s:Step(0.6)
	s:Shot("conducting")
end

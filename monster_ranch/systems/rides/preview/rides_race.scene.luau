-- The small ones run: at the start, on the way, prizes. On a phone.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.Rides
	local Cast, Spots = require(shared.Cast), require(shared.Spots)
	local Sky = require(game:GetService("ReplicatedStorage").Content.Sky)
	local c, h, player = s:Play({
		systems = Cast.SYSTEMS,
		clients = Cast.CLIENTS,
		startTime = 1798891200 + 60,
	}, function(c, h, one)
		Cast.fill(h, one, 1, s.Content.Laws)
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	local plot = Sky.plot(h:System("Ranch"):PlotOf(player))
	c.character:PivotTo(plot * CFrame.new(Spots.SIGN + Vector3.new(4, 3, 3)))
	local function camera(at: Vector3, from: Vector3)
		s:Camera(c.globals.CFrame.lookAt(plot * (at + from), plot * at), 62)
	end
	camera(Spots.START + Vector3.new(4, 3, 0), Vector3.new(10, 9, 22))
	s:Step(1, 0.05)
	s:Shot("sign")
	c.kernel:Get("Rides"):Race()
	s:Step(2.2, 0.05)
	s:Shot("ready")
	s:Step(3.4, 0.05)
	c.world:Run(function()
		c.kernel:Get("Rides"):_parts().races:Cheer(2)
	end)
	camera(Vector3.new(-4, 2, -15), Vector3.new(6, 11, 22))
	s:Step(0.1)
	s:Shot("running")
	s:Step(3.5, 0.05)
	camera(Vector3.new(12, 2, -15), Vector3.new(8, 11, 22))
	s:Step(0.1)
	s:Shot("nearly")
	s:Step(6, 0.05)
	camera(Vector3.new(27, 4, -15), Vector3.new(24, 9, 6))
	s:Step(0.1)
	s:Shot("prizes")
end
